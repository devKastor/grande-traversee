"""Transforme les images IA d'une créature (face, dos, profil gauche) en planche du jeu :
3 colonnes (marche) × 4 rangées (haut, gauche, bas, droite), pixel art détouré et contouré.

Usage : python3 outils/creatures_ia.py DOSSIER_SOURCE ID HAUTEUR
  DOSSIER_SOURCE contient ID_face.png, ID_dos.png, ID_gauche.png (fond uni, magenta de préférence).
  HAUTEUR : hauteur de la créature en pixels du jeu (32 = petite bête, 56 = grande).
Écrit assets/creatures/ID_ia.png et affiche le cadre [largeur, hauteur] à mettre dans creatures.json.
Le profil droit est le miroir du gauche ; les trois images de marche sont la pose de base,
un léger rebond et un léger écrasement.
"""
import os
import sys
from PIL import Image, ImageDraw, ImageEnhance, ImageFilter

RACINE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CONTOUR = (26, 18, 11, 255)
COULEURS = 28
MARGE = 8


def detourer(im: Image.Image) -> Image.Image:
    """Efface le fond uni en le remplissant depuis les bords, puis retire la frange de couleur du fond."""
    rgb = im.convert("RGB")
    l, h = rgb.size
    fond = rgb.getpixel((2, 2))
    marque = (1, 2, 3)
    for xy in [(0, 0), (l - 1, 0), (0, h - 1), (l - 1, h - 1), (l // 2, 0), (l // 2, h - 1), (0, h // 2), (l - 1, h // 2)]:
        if rgb.getpixel(xy) != marque:
            ImageDraw.floodfill(rgb, xy, marque, thresh=70)
    out = im.convert("RGBA")
    px, pr = out.load(), rgb.load()
    for y in range(h):
        for x in range(l):
            if pr[x, y] == marque:
                px[x, y] = (0, 0, 0, 0)
    # Frange : deux passes sur les seuls pixels du bord proches de la couleur du fond.
    for _ in range(2):
        bord = []
        for y in range(1, h - 1):
            for x in range(1, l - 1):
                r, g, b, a = px[x, y]
                if a and any(px[x + dx, y + dy][3] == 0 for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                    if abs(r - fond[0]) + abs(g - fond[1]) + abs(b - fond[2]) < 200:
                        bord.append((x, y))
        for xy in bord:
            px[xy] = (0, 0, 0, 0)
    return out.crop(out.getbbox())


def reduire(im: Image.Image, hauteur: int) -> Image.Image:
    l = max(1, round(im.width * hauteur / im.height))
    petit = im.resize((l, hauteur), Image.BOX)
    a = petit.split()[3].point(lambda v: 255 if v >= 110 else 0)
    # En petit, les couleurs se ternissent : on relève contraste et saturation avant de réduire la palette.
    rgb = ImageEnhance.Color(ImageEnhance.Contrast(petit.convert("RGB")).enhance(1.15)).enhance(1.25)
    rgb = rgb.quantize(COULEURS, method=Image.Quantize.MEDIANCUT).convert("RGB")
    out = rgb.convert("RGBA")
    out.putalpha(a)
    return out


def contourer(im: Image.Image) -> Image.Image:
    """Un pixel de contour sombre autour de la silhouette, comme les sprites LPC."""
    grand = Image.new("RGBA", (im.width + 2, im.height + 2), (0, 0, 0, 0))
    grand.paste(im, (1, 1))
    masque = grand.split()[3].filter(ImageFilter.MaxFilter(3))
    fond = Image.new("RGBA", grand.size, (0, 0, 0, 0))
    fond.paste(Image.new("RGBA", grand.size, CONTOUR), (0, 0), masque)
    fond.alpha_composite(grand)
    return fond


def poses(vue: Image.Image) -> list:
    """Trois images de marche : base, rebond (1 px plus haut), écrasement (hauteur ×0,92)."""
    ecrase = vue.resize((vue.width + 2, max(1, round(vue.height * 0.92))), Image.NEAREST)
    return [(vue, 0), (vue, -1), (ecrase, 0)]


def main() -> None:
    src, ident, hauteur = sys.argv[1], sys.argv[2], int(sys.argv[3])
    vues = {}
    for v in ["face", "dos", "gauche"]:
        vues[v] = contourer(reduire(detourer(Image.open(os.path.join(src, "%s_%s.png" % (ident, v)))), hauteur))
    vues["droite"] = vues["gauche"].transpose(Image.FLIP_LEFT_RIGHT)
    # Marge transparente : la lueur floue de la créature doit tenir dans sa case, sinon elle dessine un carré.
    l = max(v.width for v in vues.values()) + 2 * MARGE
    h = max(v.height for v in vues.values()) + MARGE + 4
    planche = Image.new("RGBA", (l * 3, h * 4), (0, 0, 0, 0))
    for j, v in enumerate(["dos", "gauche", "face", "droite"]):
        for i, (img, dy) in enumerate(poses(vues[v])):
            x = i * l + (l - img.width) // 2
            y = j * h + h - 4 - img.height + dy
            planche.alpha_composite(img, (x, y))
    sortie = os.path.join(RACINE, "assets", "creatures", "%s_ia.png" % ident)
    planche.save(sortie)
    print(ident, [l, h])


if __name__ == "__main__":
    main()
