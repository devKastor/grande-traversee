#!/usr/bin/env python3
"""La pousse des Exilés (tâche 143) : la graine de Loïg plantée au pied de l'Aïeul, en deux âges.
Une pousse de deux feuilles dans un rond de terre, puis un jeune arbre. Dessinés pixel par pixel."""
from PIL import Image, ImageDraw

TERRE = (92, 62, 40, 255)
TERRE_C = (124, 88, 58, 255)
TIGE = (86, 120, 52, 255)
FEUILLE = (110, 176, 70, 255)
FEUILLE_C = (160, 214, 104, 255)


def pousse() -> None:
    im = Image.new("RGBA", (24, 24), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse([3, 16, 20, 23], fill=TERRE)
    d.ellipse([6, 17, 17, 21], fill=TERRE_C)
    d.line([(12, 19), (12, 9)], fill=TIGE, width=1)
    d.ellipse([5, 7, 12, 12], fill=FEUILLE)
    d.ellipse([12, 5, 19, 10], fill=FEUILLE)
    d.point((8, 9), fill=FEUILLE_C)
    d.point((15, 7), fill=FEUILLE_C)
    im.save("assets/tuiles/pousse_exiles.png")


def jeune_arbre() -> None:
    im = Image.new("RGBA", (32, 48), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.ellipse([6, 40, 26, 47], fill=TERRE)
    d.rectangle([14, 22, 17, 43], fill=(96, 66, 42, 255))
    d.line([(16, 30), (22, 24)], fill=(96, 66, 42, 255))
    d.ellipse([3, 4, 29, 28], fill=(70, 130, 56, 255))
    d.ellipse([6, 6, 25, 22], fill=FEUILLE)
    for p in ((10, 10), (19, 8), (14, 15), (22, 15), (8, 18)):
        d.point(p, fill=FEUILLE_C)
    # Un ruban noué au tronc : la promesse des Exilés.
    d.line([(13, 33), (18, 33)], fill=(200, 80, 70, 255))
    d.point((18, 34), fill=(200, 80, 70, 255))
    im.save("assets/tuiles/arbre_exiles.png")


if __name__ == "__main__":
    pousse()
    jeune_arbre()
