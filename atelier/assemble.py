"""Assemble les planches rendues par rendu.mjs en SVG animés, avec leurs textes en police pixel.

Chaque visuel existe en deux mises en page : assets/<nom>.svg pour un écran large, assets/mobile/<nom>.svg pour un
téléphone (cadrage serré sur le sujet, texte plus gros). Le README choisit avec <picture>.

Usage : node atelier/rendu.mjs && python atelier/assemble.py [nom...]   (pip install pillow fonttools)
"""
import json
import os
import sys
from concurrent.futures import ProcessPoolExecutor

from PIL import Image

from commun import BLANC, ICI, NOIR, OR0, OR1, PIXEL, Planche, coupe, ecrit, largeur, png, svg_anime, trace
from medaillons import etats, rangee

SCENES = json.loads((ICI / "scenes.json").read_text(encoding="utf-8"))
LARGE, ETROIT = 846, 516   # largeurs en unités ; sur téléphone on garde 258 pixels de scène sur 423
MARGE = 26

# nom : scène, titre (une ligne par élément), vue fixe, phrase, rôle, médaillons, lien ; cadre = premier pixel gardé sur
# téléphone ; detail = ce que l'image ne dit pas, ajouté au texte alternatif.
VISUELS = {
    "banniere": dict(scene="nef", titre=["Terrenoss"], pose=4, grain=5, y=226, cadre=165,
                     phrase="Développeur gameplay et full-stack, en France.",
                     role="Jeux Unity, mods, applis en Rust et en C#."),
    "ocarina": dict(scene="coffres", titre=["Ocarina", "of Time", "Randomizer"], pose=26, cadre=165,
                    titre_etroit=["Ocarina of Time", "Randomizer"],
                    phrase="Mélange objets, passages, ennemis et musiques.", role="Remaster Switch 2. Fait à deux, en bêta.",
                    detail="Une appli de bureau, qui vérifie que la partie reste finissable.", medaillons=["prive", "rust", "tauri"]),
    "re9": dict(scene="sauvegarde", titre=["Resident Evil", "Requiem", "Randomizer"], pose=34, cadre=165,
                titre_etroit=["Resident Evil", "Requiem", "Randomizer"],
                phrase="Mélange objets, ennemis, codes et documents.", role="Appli hors ligne, en développement.",
                medaillons=["prive", "rust", "tauri"]),
    "ascensio": dict(scene="cartes", titre=["Ascensio"], pose=0, cadre=165,
                     phrase="Un roguelike de cartes, entre poker et tarot.",
                     role="En équipe : j'ai codé les cartes et la boutique.\nIllustrations de l'équipe artistique.",
                     detail="J'ai aussi codé le score et la sauvegarde.",
                     medaillons=["prive", "unity", "csharp"]),
    "turkeyshowdown": dict(scene="arene", titre=["TurkeyShowdown"], pose=10, cadre=150,
                           phrase="Des dindons armés s'affrontent en ligne.",
                           role="En équipe : j'ai codé les modes et le classement.",
                           detail="Le classement et le kill feed sont synchronisés en réseau.",
                           medaillons=["public", "unity", "csharp"], lien="https://github.com/The-Turkeys-Men/TurkeyShowdown"),
    "bingo-party": dict(scene="bingo", titre=["Bingo Party"], pose=50, cadre=165,
                        phrase="Mod Minecraft : une grille d'objectifs, en équipe.",
                        role="Un robot y joue une vraie partie pour le tester.", medaillons=["prive", "openjdk"]),
    "ear-pc": dict(scene="silence", titre=["ear (pc)"], pose=6, cadre=150,
                   phrase="Règle les écouteurs Nothing et CMF sur PC.", role="Réécriture en Rust d'un projet archivé.",
                   detail="Batterie, réduction de bruit, égaliseur et gestes.",
                   medaillons=["public", "rust", "tauri"], lien="https://github.com/Terrenoss/ear-pc"),
    "mimic-reborn": dict(scene="miroir", titre=["Mimic", "Reborn"], pose=8, cadre=138,
                         phrase="Ton client League sur ton téléphone.", role="Reprise de Mimic, sans serveur central.",
                         detail="Le téléphone parle directement au PC, chiffré de bout en bout.",
                         medaillons=["public", "dotnet", "csharp", "react", "typescript"],
                         lien="https://github.com/Terrenoss/Mimic-Reborn"),
    "cashback": dict(scene="pieces", titre=["CashBack & Rift"], pose=30, y=66, cadre=150,
                     phrase="Paris entre amis, stats League.", role="En fausse monnaie, sur Discord.",
                     detail="Les cotes bougent en direct, et Rift est le site de statistiques.",
                     medaillons=["prive", "typescript", "nextdotjs", "nodedotjs", "postgresql", "redis", "python", "tauri"],
                     lien="https://rift.ddns.net"),
    "porotalk": dict(scene="poros", titre=["PoroTalk"], pose=4, cadre=136,
                     phrase="Le vocal qui se lance avec ta partie de League.", role="La voix passe directement entre les joueurs.",
                     medaillons=["prive", "electron", "nodedotjs"]),
    "practice-tool": dict(scene="couloirs", titre=["Practice Tool"], pose=2, cadre=120,
                          phrase="S'entraîner au speedrun d'Inside the Backrooms.",
                          role="En solo seulement, jamais pour une run soumise.", medaillons=["public", "rust"],
                          lien="https://github.com/Terrenoss/inside-the-backrooms-practice-tool"),
    "widgetforge": dict(scene="forge", titre=["WidgetForge"], pose=8, cadre=150,
                        phrase="Rang League, musique et Steam sur Discord.", role="Prototype.",
                        medaillons=["prive", "typescript", "redis"]),
    "feu-de-camp": dict(scene="feu", pose=0, cadre=100, phrase="Merci d'être passé.", role=""),
}
DIORAMAS = {"etagere-a": [("Super Meat Boy", "remake"), ("World of Goo", "remake"), ("Zelda-like", ""), ("Factorio-like", "")],
            "etagere-b": [("ShroomWitch Garden", "en équipe"), ("Tower defense", ""), ("ToyBox", "en équipe")]}
BANDEAUX = {"titre-jeux": ("Jeux", 0), "titre-applis": ("Applis", 12), "titre-outils": ("Outils", 24),
            "titre-activite": ("Activité", 36)}
NOMS = {"prive": "Code privé", "public": "Code public", "rust": "Rust", "tauri": "Tauri", "unity": "Unity", "csharp": "C#",
        "openjdk": "Java", "dotnet": ".NET", "react": "React", "typescript": "TypeScript", "nextdotjs": "Next.js",
        "nodedotjs": "Node.js", "postgresql": "PostgreSQL", "redis": "Redis", "python": "Python", "electron": "Electron"}
BOUTONS = {"bouton-linkedin": ("linkedin", "Me contacter sur LinkedIn"), "bouton-ear": (None, "Voir l'interface"), "bouton-rift": (None, "Voir le site")}


def planche(scene):
    s = SCENES[scene]
    im = Image.open(ICI / "planches" / f"{scene}.png").convert("RGB")
    attendu = (s["w"] * s["colonnes"], s["h"] * -(-s["images"] // s["colonnes"]))
    if im.size != attendu:
        raise SystemExit(f"{scene} : planche {im.size}, attendu {attendu}. Relancer rendu.mjs.")
    return Planche(im, s["w"], s["h"], s["images"], s["colonnes"])


def medailles(noms, x, y):
    im = rangee(noms)
    return (f'<image x="{x:g}" y="{y:g}" width="{im.width}" height="{im.height}" style="image-rendering:pixelated" '
            f'xlink:href="data:image/png;base64,{png(im)}"/>')


def legende(v, W, y, place):
    """Phrase en blanc puis rôle en or. Rend le SVG et l'ordonnée de fin."""
    s = ""
    for texte, couleur in ((v["phrase"], BLANC), (v["role"], OR1)):
        if not texte:
            continue
        for ligne in [x for t in texte.split("\n") for x in coupe(t, place, PIXEL)]:
            y += 30
            s += trace(ligne, MARGE if W == LARGE else 16, y, PIXEL, couleur)
        y += 4
    return s, y


def decrit(v):
    """Tout le texte de l'image, pour les lecteurs d'écran."""
    noms = [NOMS[m] for m in v.get("medaillons", [])]
    return " ".join(filter(None, [f"{' '.join(v['titre'])}." if v.get("titre") else "", v["phrase"], v["role"].replace("\n", " "), v.get("detail"),
                                  f"{noms[0]}. {', '.join(noms[1:])}." if noms else ""]))


def visuel(nom, v):
    p, noms = planche(v["scene"]), v.get("medaillons", [])
    titre, grain = v.get("titre", []), v.get("grain", 3)
    description = decrit(v)
    rang = len(noms) * 44 - 4
    # Écran large : titre dans la scène, légende dessous, médaillons à droite.
    H = p.h * PIXEL
    y = v.get("y", H - 30)
    dessus = "".join(trace(t, MARGE + (10 if grain > 3 else 0), y - 50 * (len(titre) - 1 - i), grain, nom="titre", contour=grain)
                     for i, t in enumerate(titre))
    texte, fin = legende(v, LARGE, H + 4, LARGE - 2 * MARGE - (rang + 24 if noms else 0))
    if noms:
        dessus += medailles(noms, LARGE - MARGE - rang, H + 18)
    ecrit(f"{nom}.svg", svg_anime([(p, 0, 0, LARGE)], LARGE, max(fin, H + (62 if noms else 0)) + 14, " ".join(titre) or nom,
                                  description, dessus + texte, v["pose"]))
    # Téléphone : scène recadrée, titre dessous.
    dessus, y = "", H + 8
    titre = v.get("titre_etroit", [" ".join(titre)] if titre else [])
    g = 4 if all(largeur(t, 4, "titre") <= ETROIT - 32 for t in titre) else 3
    if any(largeur(t, g, "titre") > ETROIT - 32 for t in titre):
        raise SystemExit(f"{nom} : titre trop large sur téléphone, le couper avec titre_etroit.")
    for t in titre:
        y += 17 * g
        dessus += trace(t, 16, y, g, nom="titre")
    texte, fin = legende(v, ETROIT, y + 8, ETROIT - 32)
    if noms:
        dessus += medailles(noms, 16, fin + 14)
        fin += 54
    ecrit(f"mobile/{nom}.svg", svg_anime([(p.recadre(v["cadre"], ETROIT // PIXEL), 0, 0, ETROIT)], ETROIT, fin + 18,
                                         " ".join(titre) or nom, description, dessus + texte, v["pose"]))


def etiquettes(noms, x, pas, y):
    s, bas = "", 0
    for i, (nom, note) in enumerate(noms):
        lignes = coupe(nom, pas - 20, PIXEL)
        for k, ligne in enumerate(lignes + [note] * bool(note)):
            s += trace(ligne, round((x + (i + .5) * pas - largeur(ligne, PIXEL) / 2) / 2) * 2, y + 32 + 26 * k, PIXEL,
                       BLANC if k < len(lignes) else OR1)
            bas = max(bas, 26 * k)
    return s, y + 32 + bas + 18


def etagere(nom, noms):
    p, n = planche(nom), len(noms)
    H = p.h * PIXEL
    description = "Jeux Unity : " + ", ".join(f"{n} ({r})" if r else n for n, r in noms) + "."
    texte, fin = etiquettes(noms, 0, LARGE / n, H)
    ecrit(f"{nom}.svg", svg_anime([(p, 0, 0, LARGE)], LARGE, fin, "Autres jeux", description, texte, 6))
    # Téléphone : quatre niches tiennent sur deux étages, trois restent en ligne.
    if n == 4:
        moitie = p.w // 2
        h = ETROIT * p.h / moitie
        t1, y1 = etiquettes(noms[:2], 0, ETROIT / 2, h)
        t2, y2 = etiquettes(noms[2:], 0, ETROIT / 2, y1 + h)
        vues, texte, fin = [(p.recadre(0, moitie), 0, 0, ETROIT), (p.recadre(moitie, moitie), 0, y1, ETROIT)], t1 + t2, y2
    else:
        texte, fin = etiquettes(noms, 0, ETROIT / n, ETROIT * p.h / p.w)
        vues = [(p, 0, 0, ETROIT)]
    ecrit(f"mobile/{nom}.svg", svg_anime(vues, ETROIT, round(fin), "Autres jeux", description, texte, 6))


def bouton(nom, picto, texte):
    """Bouton plat à coins en escalier, bordure or."""
    x = 56 if picto else 22
    W, H = round((x + largeur(texte, PIXEL) + 20) / 2) * 2, 48
    cadre = lambda m: f"M{m + 4} {m}H{W - m - 4}V{m + 4}H{W - m}V{H - m - 4}H{W - m - 4}V{H - m}H{m + 4}V{H - m - 4}H{m}V{m + 4}H{m + 4}Z"
    image = ""
    if picto:
        im = etats()[picto]
        fond = Image.new("RGB", im.size, NOIR)
        fond.paste(im, (0, 0), im)
        image = (f'<image x="6" y="4" width="40" height="40" style="image-rendering:pixelated" '
                 f'xlink:href="data:image/png;base64,{png(fond)}"/>')
    ecrit(f"{nom}.svg", f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="{W}" '
          f'height="{H}" viewBox="0 0 {W} {H}" role="img" aria-label="{texte}"><path d="{cadre(0)}" fill="{OR1 if picto else OR0}"/>'
          f'<path d="{cadre(2)}" fill="{NOIR}"/>{image}{trace(texte, x, 31, PIXEL)}</svg>\n')


def bandeau(nom, texte, pose):
    b = planche("bandeau")
    ecrit(f"{nom}.svg", svg_anime([(b, 0, 0, LARGE)], LARGE, 72, texte, texte,
                                  trace(texte, 14, 50, 2, nom="titre", contour=3), pose))
    ecrit(f"mobile/{nom}.svg", svg_anime([(b.recadre(165, 258), 0, 0, ETROIT)], ETROIT, 72, texte, texte,
                                         trace(texte, 14, 52, 3, nom="titre", contour=3), pose))


def outils():
    o = planche("outils")
    ecrit("outils.svg", svg_anime([(o, 0, 0, LARGE)], LARGE, o.h * PIXEL, "Outils",
                                  "Unity, C#, .NET, C++, Rust, Tauri, Electron, Avalonia, Java, TypeScript, React, Next.js, "
                                  "Node.js, Python, PostgreSQL, Redis, Docker, Git"))


if __name__ == "__main__":
    taches = ([(visuel, n, v) for n, v in VISUELS.items()] + [(etagere, n, v) for n, v in DIORAMAS.items()]
              + [(bandeau, n, *v) for n, v in BANDEAUX.items()] + [(outils,)] + [(bouton, n, *v) for n, v in BOUTONS.items()])
    choix = set(sys.argv[1:])
    with ProcessPoolExecutor(min(6, os.cpu_count() or 1)) as atelier:
        for f in [atelier.submit(*t) for t in taches if not choix or choix & {t[0].__name__, *t[1:2]}]:
            f.result()
