"""Outils partagés : palette, textes en police pixel, médaillons, et SVG animés à partir de planches d'images."""
import base64
import io
import re
from functools import lru_cache
from html import escape
from pathlib import Path

from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen
from fontTools.ttLib import TTFont
from PIL import Image

ICI = Path(__file__).resolve().parent
SORTIE = ICI.parent / "assets"
NOIR, OR0, OR1, BLANC, ROUGE0, ROUGE1 = "#08080A", "#5C4624", "#C8AA6E", "#F0E6D2", "#5C0E16", "#D3202C"
PALETTE = (NOIR, OR0, OR1, BLANC, ROUGE0, ROUGE1)
PIXEL = 2          # un pixel de scène = 2 unités SVG
IMAGES_PAR_S = 12
# police : (fichier, unités de police par pixel dessiné)
POLICES = {"titre": ("Jacquard24-Regular.ttf", None), "texte": ("Jersey10-Regular.ttf", 75)}
# Le O capital de Jacquard se lit comme un D : le nôtre, dessiné sur la même grille (16 pixels de haut, posé sur la ligne).
O_TITRE = """
.....###.....
...#######...
.####..#####.
####....####.
###..#...####
###..#....###
###..#....###
###..#....###
###..#....###
###..#....###
###..#....###
####.#....###
.####....####
.#####..####.
...#######...
.....###.....""".split()


@lru_cache
def police(nom):
    fichier, pixel = POLICES[nom]
    tt = TTFont(ICI / "polices" / fichier)
    return tt.getGlyphSet(), tt.getBestCmap(), pixel or tt["head"].unitsPerEm / 24


def largeur(texte, grain, nom="texte"):
    glyphes, cmap, pixel = police(nom)
    return sum((len(O_TITRE[0]) + 1) * grain if (nom, c) == ("titre", "O") else glyphes[cmap[ord(c)]].width * grain / pixel
               for c in texte)


def trace(texte, x, y, grain, couleur=BLANC, nom="texte", contour=0):
    """Texte en tracés calé sur la grille ; grain = taille d'un pixel de la police, y = ligne de base."""
    glyphes, cmap, pixel = police(nom)
    e, stylo = grain / pixel, SVGPathPen(None, ntos=lambda v: f"{v:.1f}".rstrip("0").rstrip("."))
    for c in texte:
        if (nom, c) == ("titre", "O"):
            for j, rang in enumerate(O_TITRE):
                for m in re.finditer("#+", rang):
                    a, b, h = x + m.start() * grain, x + m.end() * grain, y + (j - len(O_TITRE)) * grain
                    for ordre, point in (("moveTo", (a, h)), ("lineTo", (b, h)), ("lineTo", (b, h + grain)), ("lineTo", (a, h + grain))):
                        getattr(stylo, ordre)(point)
                    stylo.closePath()
            x += (len(O_TITRE[0]) + 1) * grain
            continue
        g = glyphes[cmap[ord(c)]]
        g.draw(TransformPen(stylo, (e, 0, 0, -e, x, y)))
        x += g.width * e
    d = stylo.getCommands()
    bord = f'<path d="{d}" fill="none" stroke="{NOIR}" stroke-width="{2 * contour:g}" stroke-linejoin="miter"/>' if contour else ""
    return f'{bord}<path d="{d}" fill="{couleur}"/>'


def coupe(texte, place, grain):
    """Découpe en aussi peu de lignes que possible, de longueurs proches : pas de mot seul à la fin."""
    def remplit(large):
        lignes = [""]
        for mot in texte.split(" "):
            essai = f"{lignes[-1]} {mot}".strip()
            if largeur(essai, grain) <= large or not lignes[-1]:
                lignes[-1] = essai
            else:
                lignes.append(mot)
        return lignes

    mieux = remplit(place)
    while len(mieux) > 1:
        place -= 4
        essai = remplit(place)
        if len(essai) > len(mieux) or max(largeur(x, grain) for x in essai) > place:
            break
        mieux = essai
    return mieux


def png(image):
    tampon = io.BytesIO()
    im = image.convert("RGB")
    couleurs = im.getcolors(256)
    pal = im.quantize(colors=len(couleurs), dither=0)
    if pal.convert("RGB").tobytes() != im.tobytes():
        raise ValueError("la planche dépasse la palette")
    pal.save(tampon, "PNG", optimize=True, bits=3)
    return base64.b64encode(tampon.getvalue()).decode()


class Planche:
    """Les vues d'une scène, rangées en grille. recadre() garde une tranche verticale de chaque vue."""

    def __init__(self, image, w, h, images, colonnes):
        self.image, self.w, self.h, self.images, self.colonnes = image, w, h, images, colonnes

    def recadre(self, x0, w):
        im = Image.new("RGB", (w * self.colonnes, self.image.height))
        for c in range(self.colonnes):
            im.paste(self.image.crop((c * self.w + x0, 0, c * self.w + x0 + w, self.image.height)), (c * w, 0))
        return Planche(im, w, self.h, self.images, self.colonnes)


def svg_anime(vues, W, H, nom, description, dessus="", pose=0):
    """vues : [(planche, x, y, largeur affichée)]. Une image clé par vue, sans interpolation.
    pose : la vue de départ, et la seule montrée si les animations sont réduites."""
    style, corps = "", ""
    for k, (p, x, y, large) in enumerate(vues):
        place = lambda i: f"translate({-(i % p.colonnes) * p.w}px,{-(i // p.colonnes) * p.h}px)"
        cles = "".join(f"{i * 100 / p.images:.3f}%{{transform:{place(i)}}}" for i in range(p.images))
        style += (f".v{k}{{transform:{place(pose)};animation:v{k} {p.images / IMAGES_PAR_S:g}s step-end "
                  f"{-pose / IMAGES_PAR_S:.3f}s infinite}}@keyframes v{k}{{{cles}}}")
        corps += (f'<svg x="{x:g}" y="{y:g}" width="{large:g}" height="{large * p.h / p.w:g}" viewBox="0 0 {p.w} {p.h}">'
                  f'<image class="v{k}" width="{p.image.width}" height="{p.image.height}" preserveAspectRatio="none" '
                  f'xlink:href="data:image/png;base64,{png(p.image)}"/></svg>')
    return (f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="{W:g}" height="{H:g}" '
            f'viewBox="0 0 {W:g} {H:g}" role="img" aria-labelledby="t d"><title id="t">{escape(nom)}</title>'
            f'<desc id="d">{escape(description)}</desc><style>image{{image-rendering:-moz-crisp-edges;image-rendering:pixelated}}'
            f"{style}@media (prefers-reduced-motion:reduce){{image{{animation:none!important}}}}</style>"
            f'<rect width="{W:g}" height="{H:g}" fill="{NOIR}"/>{corps}{dessus}</svg>\n')


def ecrit(nom, contenu):
    (SORTIE / nom).parent.mkdir(parents=True, exist_ok=True)
    (SORTIE / nom).write_text(contenu, encoding="utf-8", newline="\n")
    print(f"{nom} : {len(contenu.encode()) // 1024} Ko")
