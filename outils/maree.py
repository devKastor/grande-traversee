#!/usr/bin/env python3
"""La marée basse de Sablerive (tâche 141) : le sable mouillé posé sur l'eau du bord quand la mer se
retire, une flaque à coquillages et la carcasse d'une barque. Dessinés pixel par pixel."""
import random
from PIL import Image, ImageDraw

def sable_mouille() -> None:
    """32 × 32 : sable sombre et luisant, des rides laissées par l'eau, bords adoucis."""
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = im.load()
    alea = random.Random(7)
    for y in range(32):
        for x in range(32):
            bord = min(x, y, 31 - x, 31 - y)
            a = 255 if bord >= 3 else 120 + 45 * bord
            v = alea.randint(-8, 8)
            px[x, y] = (150 + v, 118 + v, 78 + v, a)
    d = ImageDraw.Draw(im)
    for y0 in (7, 15, 23):    # les rides
        for x in range(2, 30):
            y = y0 + (1 if (x // 4) % 2 else 0)
            d.point((x, y), fill=(176, 144, 100, 230))
    for _ in range(5):    # des reflets d'eau restée
        x, y = alea.randint(4, 27), alea.randint(4, 27)
        d.point((x, y), fill=(190, 210, 220, 200))
    im.save("assets/tuiles/sable_mouille.png")


def flaque() -> None:
    """32 × 24 : une flaque claire au milieu du sable, deux coquillages et une algue."""
    im = Image.new("RGBA", (32, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse([2, 5, 29, 21], fill=(130, 104, 70, 255))
    d.ellipse([4, 6, 27, 19], fill=(64, 120, 150, 255))
    d.ellipse([7, 8, 20, 14], fill=(96, 160, 186, 255))
    d.line([(9, 9), (14, 9)], fill=(200, 230, 240, 255))
    d.polygon([(21, 13), (25, 12), (24, 16)], fill=(240, 196, 170, 255))    # un coquillage rose
    d.point((23, 14), fill=(200, 140, 120, 255))
    d.ellipse([8, 15, 11, 18], fill=(246, 232, 200, 255))                    # un coquillage blanc
    d.line([(16, 18), (17, 15), (16, 12)], fill=(70, 130, 70, 255))          # l'algue
    im.save("assets/tuiles/flaque_greve.png")


def barque() -> None:
    """64 × 40 : une barque échouée, couchée sur le flanc, planches disjointes, mât brisé."""
    im = Image.new("RGBA", (64, 40), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse([4, 26, 60, 38], fill=(120, 96, 64, 140))                       # l'ombre dans le sable
    d.polygon([(6, 18), (58, 14), (54, 30), (12, 32)], fill=(92, 58, 34, 255))  # la coque
    d.polygon([(6, 18), (58, 14), (56, 19), (9, 23)], fill=(128, 84, 48, 255))   # le plat-bord
    for x in (18, 30, 42):    # les membrures qui percent
        d.line([(x, 17), (x - 1, 30)], fill=(60, 38, 22, 255))
    d.rectangle([24, 24, 32, 28], fill=(30, 22, 18, 255))                      # un trou dans la coque
    d.line([(36, 16), (44, 2)], fill=(110, 76, 44, 255), width=2)              # le mât brisé
    d.line([(44, 2), (47, 5)], fill=(110, 76, 44, 255))
    d.line([(8, 19), (56, 15)], fill=(160, 112, 66, 255))
    im.save("assets/tuiles/barque_echouee.png")


if __name__ == "__main__":
    sable_mouille()
    flaque()
    barque()
