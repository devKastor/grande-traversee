"""Détourage d'une image générée sur fond vert uni : alpha doux, vert retiré des bords, recadrage serré.

    python3 outils/higgsfield/detourer.py entree.png sortie.png [taille_max]
"""
import sys

import numpy as np
from PIL import Image, ImageFilter


def detourer(entree: str, sortie: str, taille_max: int = 512, boite_fixe: tuple | None = None) -> tuple[int, int]:
    """boite_fixe : le même cadre pour toutes les images d'une animation (sinon recadré au plus juste)."""
    im = np.asarray(Image.open(entree).convert("RGB")).astype(np.float32) / 255.0
    r, g, b = im[..., 0], im[..., 1], im[..., 2]
    # Couleur du fond lue dans les coins (le vert n'est jamais tout à fait #00FF00).
    h, w = g.shape
    coins = np.concatenate([im[:12, :12].reshape(-1, 3), im[:12, -12:].reshape(-1, 3),
                            im[-12:, :12].reshape(-1, 3), im[-12:, -12:].reshape(-1, 3)])
    fond = np.median(coins, axis=0)
    if fond[1] > max(fond[0], fond[2]):
        # Fond vert. « Verdeur » : de combien le vert dépasse le plus fort des deux autres canaux.
        verdeur = g - np.maximum(r, b)
        ref = max(float(fond[1] - max(fond[0], fond[2])), 0.2)
        alpha = 1.0 - np.clip((verdeur - ref * 0.25) / (ref * 0.55), 0.0, 1.0)
        # Retirer le vert qui déborde sur les bords et la fumée.
        plafond = np.maximum(r, b)
        g = np.where(g > plafond, plafond, g)
    else:
        # Fond magenta (pour un sujet vert) : rouge et bleu forts ensemble, vert faible.
        magenta = np.minimum(r, b) - g
        ref = max(float(min(fond[0], fond[2]) - fond[1]), 0.2)
        alpha = 1.0 - np.clip((magenta - ref * 0.25) / (ref * 0.55), 0.0, 1.0)
        plafond = g + 0.1
        r = np.where(np.minimum(r, b) > plafond, np.minimum(r, plafond + (r - b).clip(0)), r)
        b = np.where(b > plafond, plafond, b)
    rgba = np.dstack([r, g, b, alpha])
    img = Image.fromarray((rgba * 255).astype(np.uint8), "RGBA")
    # Un léger adoucissement du masque évite l'escalier.
    a = img.getchannel("A").filter(ImageFilter.GaussianBlur(0.6))
    img.putalpha(a)
    boite = boite_fixe or img.getchannel("A").point(lambda v: 255 if v > 24 else 0).getbbox()
    if boite:
        img = img.crop(boite)
    img.thumbnail((taille_max, taille_max), Image.LANCZOS)
    img.save(sortie, quality=90, method=6) if sortie.endswith(".webp") else img.save(sortie, optimize=True)
    return img.size


if __name__ == "__main__":
    print(detourer(sys.argv[1], sys.argv[2], int(sys.argv[3]) if len(sys.argv) > 3 else 512))


def boite_commune(entrees: list[str]) -> tuple:
    """Le cadre qui contient le sujet dans toutes les images (détourées à blanc, sans rien écrire)."""
    import tempfile
    boites = []
    for e in entrees:
        with tempfile.NamedTemporaryFile(suffix=".png") as t:
            im = Image.open(e)
            detourer(e, t.name, taille_max=max(im.size), boite_fixe=(0, 0) + im.size)
            b = Image.open(t.name).getchannel("A").point(lambda v: 255 if v > 24 else 0).getbbox()
            if b:
                boites.append(b)
    return (min(b[0] for b in boites), min(b[1] for b in boites), max(b[2] for b in boites), max(b[3] for b in boites))
