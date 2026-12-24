"""Planche de contrôle : les images détourées sur un fond sombre, avec leur nom.

    python outils/higgsfield/planche.py sortie.png image1.png image2.png ...
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

CASE = 200
fichiers = sys.argv[2:]
cols = 6
lignes = (len(fichiers) + cols - 1) // cols
o = Image.new("RGBA", (cols * CASE, lignes * (CASE + 16)), (40, 34, 30, 255))
d = ImageDraw.Draw(o)
for i, f in enumerate(fichiers):
    im = Image.open(f).convert("RGBA")
    im.thumbnail((CASE - 8, CASE - 8))
    x, y = (i % cols) * CASE, (i // cols) * (CASE + 16)
    o.alpha_composite(im, (x + (CASE - im.width) // 2, y + (CASE - im.height) // 2))
    d.text((x + 4, y + CASE), Path(f).stem[:30], fill=(230, 210, 170, 255))
o.convert("RGB").save(sys.argv[1])
