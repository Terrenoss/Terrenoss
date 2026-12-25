"""Prépare les images lues par les shaders : atelier/art/*.png. À relancer après un nouveau logo.

Usage : python atelier/illustrations.py   (pip install pillow ; Chrome pour dessiner les logos)
"""
import json
import os
import subprocess
import tempfile
from pathlib import Path

from PIL import Image, ImageOps

from commun import ICI

IMG = ICI.parent / "cards" / "img"
CHROME = os.environ.get("CHROME", "C:/Program Files/Google/Chrome/Application/chrome.exe")


def logos(source, sortie, taille, marge, colonnes):
    # Logos en blanc sur noir, dans l'ordre du fichier.
    icones = json.loads((ICI / source).read_text(encoding="utf-8")).values()
    page = '<body style="margin:0;background:#000;font-size:0;width:%dpx">' % (colonnes * (taille + 2 * marge)) + "".join(
        f'<svg width="{taille}" height="{taille}" style="margin:{marge}px" viewBox="{i["viewBox"]}">'
        f'<path fill="#fff" fill-rule="{i.get('regle', 'nonzero')}" d="{i["d"]}"/></svg>' for i in icones)
    cote, lignes = taille + 2 * marge, -(-len(icones) // colonnes)
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as tmp:
        html = Path(tmp) / "logos.html"
        html.write_text(page, encoding="utf-8")
        subprocess.run([CHROME, "--headless=new", "--disable-gpu", f"--user-data-dir={tmp}/profil", "--hide-scrollbars",
                        "--window-size=1200,600", f"--screenshot={tmp}/logos.png", html.as_uri()],
                       check=True, capture_output=True, timeout=60)
        Image.open(f"{tmp}/logos.png").convert("RGB").crop((0, 0, colonnes * cote, lignes * cote)).save(ICI / "art" / sortie)


if __name__ == "__main__":
    (ICI / "art").mkdir(exist_ok=True)
    logos("icones.json", "outils.png", 96, 16, 9)
    logos("etats.json", "etats.png", 22, 1, 3)
    atlas = Image.new("RGB", (3 * 256, 440))
    for i, nom in enumerate(("monde", "roi", "dos")):
        atlas.paste(ImageOps.fit(Image.open(IMG / f"ascensio-{nom}.jpg").convert("RGB"), (256, 440)), (i * 256, 0))
    atlas.save(ICI / "art" / "ascensio.png")
    ImageOps.fit(Image.open(IMG / "turkey-ferme.jpg").convert("RGB"), (640, 640)).save(ICI / "art" / "ferme.png")
