# L'atelier

Les scènes du profil sont des shaders GLSL (marche de rayon sur des volumes), calculés image par image puis tramés
en six couleurs avec une matrice de Bayer. GitHub n'exécute ni script ni vidéo dans un README : chaque boucle est donc
rangée dans une planche d'images, à l'intérieur d'un SVG qui la fait défiler en CSS. Les textes sont des tracés en
police pixel, posés sur la même grille.

| Fichier | Rôle |
| --- | --- |
| `scenes/*.glsl` | une scène par projet ; `_commun.glsl` contient le bruit, les volumes, les murs, les flammes et le tramage |
| `scenes.json` | taille, nombre d'images et illustration de chaque scène |
| `rendu.mjs` | rend les planches dans Chrome sans interface (Node 22 ou plus, aucune dépendance) |
| `assemble.py` | **les textes, les liens et les technos de chaque projet**, et la mise en page (écran large et téléphone) |
| `page.py` | l'ordre des visuels ; écrit `README.md` et ses textes alternatifs |
| `medaillons.py` | médaillons des technos et de l'état du code (public ou privé) |
| `illustrations.py` | prépare les images lues par les shaders : logos, cartes, plan de jeu |
| `apercu.py` | contrôle les boucles et les fichiers, puis écrit `apercu.html` |
| `activite.py` | relief des contributions, recalculé chaque jour par GitHub Actions |

Changer un texte : modifier `VISUELS` dans `assemble.py`, puis lancer les trois dernières commandes.
Changer une scène, ou en ajouter une : commencer par `rendu.mjs`.

```
pip install numpy pillow fonttools
node atelier/rendu.mjs                  # ou : node atelier/rendu.mjs nef poros
python atelier/assemble.py              # ou : python atelier/assemble.py ear-pc
python atelier/page.py
python atelier/apercu.py                # puis ouvrir apercu.html
```

Avec les animations réduites dans le système, chaque visuel reste sur une image fixe choisie.

Crédits : polices Jacquard 24 et Jersey 10 (OFL, `polices/`), logos Simple Icons (CC0) et Devicon pour C# (MIT), cartes
d'Ascensio et carte « Ferme » de TurkeyShowdown par leurs équipes artistiques.
