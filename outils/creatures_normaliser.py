"""Remet une planche de créature libre au format du jeu : 3 colonnes × 4 rangées
(haut, gauche, bas, droite), cadres de taille égale.

Usage : python3 outils/creatures_normaliser.py SOURCE SORTIE LARGEUR HAUTEUR COLONNES RANGEES
  COLONNES : colonnes à garder, ex. 0,1,2
  RANGEES  : rangées sources pour haut, gauche, bas, droite, ex. 0,1,2,3
"""
import sys
from PIL import Image


def main() -> None:
    src, dst, w, h, cols, rows = sys.argv[1:7]
    w, h = int(w), int(h)
    cols = [int(c) for c in cols.split(",")]
    rows = [int(r) for r in rows.split(",")]
    im = Image.open(src).convert("RGBA")
    out = Image.new("RGBA", (w * len(cols), h * 4), (0, 0, 0, 0))
    for j, r in enumerate(rows):
        for i, c in enumerate(cols):
            out.paste(im.crop((c * w, r * h, (c + 1) * w, (r + 1) * h)), (i * w, j * h))
    out.save(dst)


if __name__ == "__main__":
    main()
