#!/usr/bin/env python3
"""La lunette de Soraya (tâche 136) : le cache rond de la lunette, vu de l'œil, et la Matriarche au large,
une silhouette sombre et lointaine sur la mer de nuit (jamais de près). Dessinés pixel par pixel."""
import math
from PIL import Image, ImageDraw

def cache() -> None:
    """320 × 180, agrandi ×4 en jeu : noir partout sauf un cercle, cerclé de laiton."""
    w, h, r = 320, 180, 74
    cx, cy = w // 2, h // 2
    im = Image.new("RGBA", (w, h), (4, 4, 8, 255))
    px = im.load()
    for y in range(h):
        for x in range(w):
            d = math.hypot(x - cx, y - cy)
            if d < r - 3:
                a = 0 if d < r - 14 else int(150 * (d - (r - 14)) / 11)    # un léger vignetage au bord
                px[x, y] = (4, 4, 8, a)
            elif d < r:
                # Le laiton : clair en haut à gauche, sombre en bas à droite.
                t = ((x - cx) + (y - cy)) / (2 * r)
                px[x, y] = (int(176 - 70 * t), int(132 - 56 * t), int(64 - 30 * t), 255)
    im.save("assets/decor/lunette_cache.png")


def matriarche() -> None:
    """96 × 32 : une échine longue au ras de l'eau, ailes repliées comme des voiles rentrées."""
    im = Image.new("RGBA", (96, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    corps = (18, 26, 44, 230)
    bord = (120, 150, 190, 200)    # la lune accroche le bord des ailes
    # Le dos qui affleure, du cou à la queue.
    d.polygon([(8, 22), (14, 18), (24, 17), (40, 15), (58, 16), (74, 19), (90, 23), (60, 24), (20, 24)], fill=corps)
    # Le cou et la tête dressés, tournés vers la gauche.
    d.polygon([(14, 19), (10, 10), (6, 6), (2, 7), (6, 9), (9, 13), (11, 20)], fill=corps)
    # Les ailes repliées : deux voiles basses.
    d.polygon([(30, 16), (38, 4), (46, 2), (50, 15)], fill=corps)
    d.polygon([(48, 16), (56, 6), (64, 5), (66, 17)], fill=corps)
    d.line([(38, 4), (46, 2)], fill=bord)
    d.line([(56, 6), (64, 5)], fill=bord)
    d.point((3, 7), fill=bord)
    # Le sillage pâle, à fleur d'eau.
    for x in range(6, 94, 3):
        d.point((x, 25 + (x // 3) % 2), fill=(150, 175, 210, 120))
    im.save("assets/decor/matriarche_loin.png")


if __name__ == "__main__":
    cache()
    matriarche()
