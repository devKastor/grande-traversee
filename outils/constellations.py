#!/usr/bin/env python3
"""Les dix constellations de l'onglet « Ciel » du journal (tâche 140) : un petit ciel de nuit arrondi,
des étoiles reliées par des traits pâles. Une version « inconnue » montre les étoiles seules, sans traits,
très ternes. 120 × 80, dessinées au code."""
import random
from PIL import Image, ImageDraw

W, H = 120, 80
FOND = (10, 16, 36, 255)
BORD = (150, 120, 70, 255)
TRAIT = (120, 150, 200, 170)
ETOILE = (250, 246, 220, 255)

# région : (points en fractions, traits [i, j], étoiles spéciales {i: couleur})
CIEL = {
    "hurlante": ([(.5, .35), (.35, .55), (.5, .75), (.65, .55), (.52, .15)], [(0, 1), (1, 2), (2, 3), (3, 0)], {4: (255, 190, 110, 255)}),
    "sablerive": ([(.18, .55), (.3, .3), (.42, .5), (.55, .28), (.68, .5), (.8, .45), (.9, .3), (.42, .85)],
                  [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (2, 7)], {}),
    "nefra": ([(.5, .15), (.72, .25), (.8, .5), (.7, .75), (.5, .85), (.3, .75), (.2, .5), (.3, .25), (.5, .5)],
              [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 7)], {8: (140, 200, 255, 255)}),
    "orvent": ([(.25, .3), (.15, .45), (.25, .6), (.35, .45), (.45, .6), (.6, .65), (.75, .62), (.9, .7)],
               [(0, 1), (1, 2), (2, 3), (3, 0), (2, 4), (4, 5), (5, 6), (6, 7)], {}),
    "elenwe": ([(.5, .9), (.5, .75), (.5, .6), (.5, .45), (.5, .32), (.5, .2), (.3, .12), (.7, .12), (.35, .35), (.68, .38)],
               [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (5, 7), (3, 8), (3, 9)], {}),
    "khazdur": ([(.3, .45), (.45, .4), (.6, .42), (.7, .5), (.6, .62), (.42, .62), (.3, .58), (.48, .2)],
                [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 0)], {7: (255, 110, 80, 255)}),
    "azurea": ([(.1, .7), (.25, .55), (.38, .6), (.5, .45), (.62, .5), (.75, .35), (.9, .3)],
               [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6)], {}),
    "nordhal": ([(.3, .9), (.35, .7), (.4, .5), (.45, .3), (.38, .18), (.62, .15), (.68, .32), (.5, .36)],
                [(0, 1), (1, 2), (2, 3), (3, 4), (4, 5), (5, 6), (6, 7), (7, 3)], {}),
    "septmers": ([(.3, .2), (.2, .6), (.45, .6), (.6, .66), (.75, .72), (.9, .76)],
                 [(0, 1), (1, 2), (2, 0), (2, 3), (3, 4), (4, 5)], {}),
    "marches": ([(.15, .45), (.3, .32), (.5, .27), (.7, .32), (.85, .45)], [(0, 1), (1, 2), (2, 3), (3, 4)], {}),
}


def dessiner(region: str, connue: bool) -> Image.Image:
    pts, traits, speciales = CIEL[region]
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([0, 0, W - 1, H - 1], radius=10, fill=FOND, outline=BORD, width=2)
    # Une poussière d'étoiles de fond, toujours la même pour une région.
    alea = random.Random(region)
    for k in range(18):
        d.point((alea.randint(6, W - 7), alea.randint(6, H - 7)), fill=(90, 100, 130, 255))
    xy = [(int(6 + p[0] * (W - 12)), int(6 + p[1] * (H - 12))) for p in pts]
    if connue:
        for i, j in traits:
            d.line([xy[i], xy[j]], fill=TRAIT, width=1)
    for i, (x, y) in enumerate(xy):
        c = speciales.get(i, ETOILE) if connue else (110, 115, 135, 255)
        r = 2 if connue else 1
        d.ellipse([x - r, y - r, x + r, y + r], fill=c)
        if connue:
            d.point((x, y - r - 1), fill=(c[0], c[1], c[2], 120))
            d.point((x, y + r + 1), fill=(c[0], c[1], c[2], 120))
    return im


if __name__ == "__main__":
    for r in CIEL:
        dessiner(r, True).save("assets/ciel/%s.png" % r)
        dessiner(r, False).save("assets/ciel/%s_inconnue.png" % r)
