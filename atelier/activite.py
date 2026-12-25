"""Relief de l'année : une barre par jour de contributions, traversée par une vague. Aucun chiffre écrit.

Usage : GITHUB_TOKEN=$(gh auth token) python atelier/activite.py   (pip install numpy pillow fonttools)
Lancé chaque jour par .github/workflows/activite.yml.
"""
import json
import math
import os
import urllib.request
from datetime import date, datetime, timedelta, timezone

import numpy as np
from PIL import Image, ImageDraw

from commun import PALETTE, PIXEL, Planche, ecrit, svg_anime

LOGIN = "Terrenoss"
W, H, IMAGES, COLONNES, SUR = 423, 128, 48, 6, 2  # SUR : suréchantillonnage avant tramage
BAYER = np.array([[0, 32, 8, 40, 2, 34, 10, 42], [48, 16, 56, 24, 50, 18, 58, 26], [12, 44, 4, 36, 14, 46, 6, 38],
                  [60, 28, 52, 20, 62, 30, 54, 22], [3, 35, 11, 43, 1, 33, 9, 41], [51, 19, 59, 27, 49, 17, 57, 25],
                  [15, 47, 7, 39, 13, 45, 5, 37], [63, 31, 55, 23, 61, 29, 53, 21]])


def api(champs):
    corps = json.dumps({"query": f'{{user(login:"{LOGIN}"){{{champs}}}}}'}).encode()
    req = urllib.request.Request("https://api.github.com/graphql", data=corps,
                                 headers={"Authorization": f"bearer {os.environ['GITHUB_TOKEN']}"})
    with urllib.request.urlopen(req, timeout=30) as rep:
        donnees = json.load(rep)
    if "errors" in donnees:
        raise RuntimeError(donnees["errors"])
    return donnees["data"]["user"]


def contributions():
    auj = datetime.now(timezone.utc).date()
    c = api(f'contributionsCollection(from:"{auj - timedelta(364)}T00:00:00Z",to:"{auj}T23:59:59Z")'
            "{contributionCalendar{weeks{contributionDays{date contributionCount}}}}")["contributionsCollection"]
    return auj, {date.fromisoformat(j["date"]): j["contributionCount"]
                 for s in c["contributionCalendar"]["weeks"] for j in s["contributionDays"]}


def trame(clarte, rouge):
    seuil = (np.tile(BAYER, (H // 8 + 1, W // 8 + 1))[:H, :W] + .5) / 64
    n = np.clip(clarte, 0, 1) * 3
    t = np.floor(n) + (n % 1 > seuil)
    r = rouge > .5
    indice = np.select([t < .5, t < 1.5, t < 2.5], [0, np.where(r, 4, 1), np.where(r, 5, 2)], 3)
    couleurs = np.array([[int(c[i:i + 2], 16) for i in (1, 3, 5)] for c in PALETTE], np.uint8)
    return Image.fromarray(couleurs[indice.astype(int)])


def relief(auj, jours):
    # Semaines en largeur, jours en profondeur ; l'échelle est logarithmique, sinon un seul gros jour écrase l'année.
    fin = auj + timedelta(6 - (auj.weekday() + 1) % 7)
    debut = fin - timedelta(53 * 7 - 1)
    n = np.array([[jours.get(debut + timedelta(s * 7 + j), 0) for j in range(7)] for s in range(53)])
    haut = np.log1p(n) / math.log1p(max(n.max(), 1)) * 44
    pics = n >= max(np.percentile(n[n > 0], 94), 1) if n.any() else n > 0
    dx, dy = np.array([7.05, .62]) * SUR, np.array([-3.4, 4.1]) * SUR
    origine = np.array([31., 49.]) * SUR
    planche = Image.new("RGB", (W * COLONNES, H * (IMAGES // COLONNES)))
    for i in range(IMAGES):
        clair, rouge = (Image.new("L", (W * SUR, H * SUR)) for _ in range(2))
        c, r = ImageDraw.Draw(clair), ImageDraw.Draw(rouge)
        front = -8 + 69 * i / IMAGES
        for s in range(53):
            vague = math.exp(-((s - front) / 2.6) ** 2)
            for j in range(7):
                h = (haut[s, j] * (1 + .28 * vague) + (1.2 if n[s, j] else .3) + 2.5 * vague * (n[s, j] > 0)) * SUR
                a = origine + s * dx + j * dy
                b, d, e = a + dx * .86, a + dx * .86 + dy * .84, a + dy * .84
                leve = lambda p: (p[0], p[1] - h)
                fort = .2 * vague + (.0 if n[s, j] else -.48)
                for pts, l in (([leve(e), leve(d), tuple(d), tuple(e)], .4), ([leve(b), leve(d), tuple(d), tuple(b)], .2),
                               ([leve(a), leve(b), leve(d), leve(e)], .74)):
                    c.polygon(pts, fill=int(255 * min(max(l + fort, .05), 1)))
                    r.polygon(pts, fill=255 if pics[s, j] else 0)
        reduit = lambda im: np.asarray(im.resize((W, H), Image.BOX), float) / 255
        planche.paste(trame(reduit(clair), reduit(rouge)), (i % COLONNES * W, i // COLONNES * H))
    return planche


if __name__ == "__main__":
    vues = Planche(relief(*contributions()), W, H, IMAGES, COLONNES)
    ecrit("activite.svg", svg_anime([(vues, 0, 0, W * PIXEL)], W * PIXEL, H * PIXEL, "Activité GitHub",
                                    "Relief des contributions de l'année, une barre par jour, traversé par une vague.", pose=24))
