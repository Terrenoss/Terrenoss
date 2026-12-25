"""Écrit README.md : l'ordre des visuels est ici, leurs textes et leurs liens sont dans assemble.py.

Usage : python atelier/page.py
"""
from html import escape

from assemble import BANDEAUX, BOUTONS, VISUELS, decrit
from commun import ICI

LINKEDIN = "https://www.linkedin.com/in/ethan-lesage-ab49833a8/"


def image(nom, alt, mobile=True, taille='width="100%"'):
    # <picture> partout : GitHub y choisit la version téléphone, et n'ajoute pas de lien vers le fichier.
    source = f'<source media="(max-width: 640px)" srcset="assets/mobile/{nom}.svg">' if mobile else ""
    return f'<picture>{source}<img src="assets/{nom}.svg" {taille} alt="{escape(alt)}"></picture>'


def visuel(nom):
    v = VISUELS[nom]
    im = image(nom, decrit(v))
    return f'<a href="{v["lien"]}">{im}</a>' if "lien" in v else im


def bandeau(nom):
    return f"### {image(nom, BANDEAUX[nom][0])}"


def bouton(nom, lien):
    return f'<a href="{lien}">{image(nom, BOUTONS[nom][1], False, "height=" + chr(34) + "48" + chr(34))}</a>'


def capture(nom, fichier, alt):
    tete = image(nom, BOUTONS[nom][1], False, 'height="40" align="middle"')
    return f'<details><summary>{tete}</summary><br><img src="assets/captures/{fichier}" width="100%" alt="{escape(alt)}"></details>'


PAGE = [
    "<!-- Écrit par atelier/page.py. Voir atelier/LISEZMOI.md -->",
    visuel("banniere"), bouton("bouton-linkedin", LINKEDIN),
    bandeau("titre-jeux"), visuel("ocarina"), visuel("re9"), visuel("ascensio"), visuel("turkeyshowdown"), visuel("bingo-party"),
    image("etagere-a", "Autres jeux Unity : Super Meat Boy et World of Goo (remakes), un Zelda-like, un Factorio-like."),
    image("etagere-b", "ShroomWitch Garden (god game, en équipe), un tower defense, ToyBox (jeu de course, en équipe)."),
    bandeau("titre-applis"),
    visuel("ear-pc"), capture("bouton-ear", "ear-pc.webp", "Écran d'écoute d'ear (pc) : batterie des écouteurs et réglage du bruit."),
    visuel("mimic-reborn"),
    visuel("cashback"), capture("bouton-rift", "rift.webp", "Tier list des champions sur Rift."),
    visuel("porotalk"), visuel("practice-tool"), visuel("widgetforge"),
    bandeau("titre-outils"),
    image("outils", "Unity, C#, .NET, C++, Rust, Tauri, Electron, Avalonia, Java, TypeScript, React, Next.js, Node.js, Python, "
                    "PostgreSQL, Redis, Docker, Git", False),
    bandeau("titre-activite"),
    image("activite", "Relief des contributions GitHub de l'année, une barre par jour, traversé par une vague.", False),
    visuel("feu-de-camp"),
    bouton("bouton-linkedin", LINKEDIN),
]

if __name__ == "__main__":
    (ICI.parent / "README.md").write_text("\n\n".join(PAGE) + "\n", encoding="utf-8", newline="\n")
