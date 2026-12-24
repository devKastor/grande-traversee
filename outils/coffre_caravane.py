#!/usr/bin/env python3
"""Coffre de la caravane perdue (tâche 133) : une malle cerclée de cuivre, à demi enfouie dans la
dune, dont le fermoir accroche la lumière des étoiles. 32 × 32, dessinée pixel par pixel."""
from PIL import Image, ImageDraw

SORTIE = "assets/tuiles/coffre_caravane.png"

BOIS_SOMBRE = (74, 42, 28, 255)
BOIS = (118, 70, 40, 255)
BOIS_CLAIR = (152, 96, 54, 255)
CUIVRE = (196, 128, 64, 255)
CUIVRE_CLAIR = (238, 186, 110, 255)
SABLE_OMBRE = (176, 132, 82, 255)
SABLE = (214, 172, 112, 255)
SABLE_CLAIR = (236, 204, 146, 255)
ETOILE = (255, 248, 214, 255)


def main() -> None:
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    # La malle, penchée vers la gauche : couvercle bombé, flanc, cerclages.
    d.rectangle([7, 13, 25, 24], fill=BOIS)
    d.rectangle([7, 13, 25, 14], fill=BOIS_CLAIR)
    d.rectangle([24, 13, 25, 24], fill=BOIS_SOMBRE)
    d.ellipse([7, 7, 25, 18], fill=BOIS_CLAIR)
    d.rectangle([7, 12, 25, 13], fill=BOIS)
    d.line([8, 9, 24, 9], fill=BOIS_CLAIR)
    for x in (10, 21):    # les cerclages de cuivre
        d.line([x, 8, x, 24], fill=CUIVRE)
        d.point((x, 9), fill=CUIVRE_CLAIR)
    d.line([7, 15, 25, 15], fill=BOIS_SOMBRE)
    # Le fermoir, qui brille.
    d.rectangle([15, 14, 17, 17], fill=CUIVRE)
    d.point((16, 15), fill=CUIVRE_CLAIR)
    for p in ((16, 11), (15, 12), (17, 12), (16, 13)):
        d.point(p, fill=ETOILE)
    # La dune qui l'avale : bourrelet de sable devant et sur le côté droit.
    d.ellipse([2, 19, 30, 31], fill=SABLE_OMBRE)
    d.ellipse([3, 20, 29, 30], fill=SABLE)
    d.ellipse([19, 15, 31, 27], fill=SABLE)
    d.line([6, 22, 14, 21], fill=SABLE_CLAIR)
    d.line([21, 17, 27, 18], fill=SABLE_CLAIR)
    d.point((9, 26), fill=SABLE_OMBRE)
    d.point((24, 25), fill=SABLE_OMBRE)
    im.save(SORTIE)


if __name__ == "__main__":
    main()
