"""Vérifie les boucles et les fichiers, puis écrit apercu.html (sombre) et apercu-clair.html comme sur GitHub.

Usage : python atelier/apercu.py   (pip install numpy pillow ; gh connecté, pour le moteur Markdown de GitHub)
"""
import json
import re
import subprocess
import urllib.request

import numpy as np
from PIL import Image

from commun import ICI

RACINE = ICI.parent
FEUILLE = "https://cdn.jsdelivr.net/npm/github-markdown-css@5/github-markdown-{}.css"


def boucles():
    # Le passage de la dernière image à la première ne doit pas être plus brusque que les autres.
    for nom, s in json.loads((ICI / "scenes.json").read_text(encoding="utf-8")).items():
        im = np.asarray(Image.open(ICI / "planches" / f"{nom}.png").convert("L"), np.int16)
        w, h, c = s["w"], s["h"], s["colonnes"]
        vues = [im[i // c * h:i // c * h + h, i % c * w:i % c * w + w] for i in range(s["images"])]
        ecarts = [np.abs(vues[i] - vues[i - 1]).mean() for i in range(len(vues))]
        saut = ecarts[0] > max(ecarts[1:]) * 1.15
        print(f"{nom:9} raccord {ecarts[0]:5.2f}, maximum {max(ecarts[1:]):5.2f}{'  SAUT' if saut else ''}")


if __name__ == "__main__":
    boucles()
    md = (RACINE / "README.md").read_text(encoding="utf-8")
    absents = [f for f in set(re.findall(r'src(?:set)?="([^"]+)"', md)) if not (RACINE / f).exists()]
    print("fichiers absents :", absents or "aucun")
    html = subprocess.run(["gh", "api", "markdown", "--input", "-"], check=True, capture_output=True,
                          input=json.dumps({"mode": "gfm", "context": "Terrenoss/Terrenoss", "text": md}).encode()).stdout.decode()
    for fichier, theme, fond in (("apercu", "dark", "#0d1117"), ("apercu-clair", "light", "#fff")):
        css = urllib.request.urlopen(FEUILLE.format(theme), timeout=20).read().decode()
        (RACINE / f"{fichier}.html").write_text(
            f'<!doctype html><html lang="fr"><meta charset="utf-8"><meta name="viewport" content="width=device-width">'
            f"<title>Aperçu du profil</title><style>{css}body{{margin:0;background:{fond};color-scheme:{theme}}}"
            f".c{{max-width:846px;margin:0 auto;padding:24px}}@media(max-width:600px){{.c{{padding:16px}}}}</style>"
            f'<div class="c markdown-body">{html}</div></html>', encoding="utf-8")
