"""Médaillons ronds en pixels : un par techno, découpé dans la planche « outils », et deux d'état (code public, code privé)."""
import json
import math

from PIL import Image, ImageDraw

from commun import BLANC, ICI, ROUGE0, ROUGE1

NOMS = list(json.loads((ICI / "icones.json").read_text(encoding="utf-8")))
R = 20  # rayon


def rond(carre):
    masque = Image.new("L", carre.size)
    ImageDraw.Draw(masque).ellipse((0, 0, 2 * R - 1, 2 * R - 1), fill=255)
    carre.putalpha(masque)
    return carre


def technos():
    s = json.loads((ICI / "scenes.json").read_text(encoding="utf-8"))["outils"]
    planche = Image.open(ICI / "planches" / "outils.png").convert("RGB")

    def angle(i, col, lig):
        t = (i / s["images"] - col / 12 - lig * .08) % 1
        x = min(t / .3, 1)
        return abs(math.sin(math.tau * x * x * (3 - 2 * x) / 2)) + abs(.16 * math.sin(math.tau * i / s["images"] + col))

    sortie = {}
    for k, nom in enumerate(NOMS):
        col, lig = k % 9, k // 9
        i = min(range(s["images"]), key=lambda v: angle(v, col, lig))  # la vue la plus de face
        ox, oy = i % s["colonnes"] * s["w"], i // s["colonnes"] * s["h"]
        pas = 13.3 / 14 * s["h"] / 2
        cx, cy = round(ox + s["w"] / 2 + (col - 4) * pas), round(oy + s["h"] / 2 - (.5 - lig) * 1.04 * pas)
        sortie[nom] = rond(planche.crop((cx - R, cy - R, cx + R, cy + R)).convert("RGBA"))
    return sortie


def etats():
    # Disque rouge au bord tramé, pictogramme blanc : public (GitHub), prive (cadenas), linkedin.
    sortie = {}
    icones = Image.open(ICI / "art" / "etats.png").convert("L")
    for k, nom in enumerate(json.loads((ICI / "etats.json").read_text(encoding="utf-8"))):
        im = Image.new("RGBA", (2 * R, 2 * R), ROUGE1)
        for y in range(2 * R):
            for x in range(2 * R):
                d = math.hypot(x - R + .5, y - R + .5)
                if d > R - 3 or (d > R - 6 and (x + y) % 2) or (x + y > 2.5 * R and (x + y) % 2 and x % 2):
                    im.putpixel((x, y), tuple(int(ROUGE0[i:i + 2], 16) for i in (1, 3, 5)) + (255,))
        picto = icones.crop((k * 24, 0, k * 24 + 24, 24)).point(lambda v: 255 if v > 120 else 0)
        im.paste(BLANC, (R - 12, R - 12), picto)
        sortie[nom] = rond(im)
    return sortie


def rangee(noms):
    """Une rangée de médaillons, espacés de 4 pixels."""
    tous = technos() | etats()
    im = Image.new("RGB", (len(noms) * (2 * R + 4) - 4, 2 * R), "#08080A")
    for k, nom in enumerate(noms):
        im.paste(tous[nom], (k * (2 * R + 4), 0), tous[nom])
    return im
