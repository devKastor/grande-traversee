"""Le décor en pixel art « LPC enrichi » (style choisi par l'auteur le 2026-12-24) : sols et objets de la carte.

Chaque image est dessinée par Muse Image 2.0 (édition) d'après la maquette de style retenue, pour que tout
partage la même main : pixels nets, lumière chaude venue du haut à gauche, ombres douces, petits détails.

    .venv/bin/python outils/higgsfield/pixel_hd.py [cle ...]   # sans clé : ceux qui manquent
Sortie : assets/pixel/<cle>.webp (sols raccordables 1024 px ; objets détourés, 512 px au plus).
scripts/ile.gd les ramène à la grille du monde (1 pixel d'image pour 1 pixel du jeu) quand Pixel.ACTIF.
"""
import concurrent.futures as cf
import sys
from pathlib import Path

from PIL import Image, ImageEnhance

sys.path.insert(0, str(Path(__file__).parent))
import hf  # noqa: E402
from detourer import detourer  # noqa: E402
from sols_hd import SOLS, raccorder  # noqa: E402

DEST = hf.RACINE / "assets" / "pixel"
EDITION = "meta/muse-image-2.0/edit"
REFERENCE = hf.SORTIE / "style_p2_enrichi.png"     # la maquette retenue par l'auteur (sources/hf, non versionné)

MAIN = ("Use ONLY the pixel art style of the reference image (same pixel size, palette, warm sunlight from the upper left, "
        "soft shading, crisp pixels, no blur, no anti-aliasing); do not copy its scene. ")
SOL = ("Draw a seamless flat ground texture that fills the whole square edge to edge, seen straight from above, "
       "evenly lit, no objects, no horizon, no shadow of anything, no text: ")
OBJET = ("Draw one single isolated map object for the same top-down three-quarter RPG overworld, whole object visible and centered, "
         "isolated on a perfectly flat solid pure green background (#00FF00), no text, no border: ")

# Ambiosse, port des Exilés : chaque bâtiment porte son propre appui (assise de pierre, marche, plates-bandes),
# pour qu'il tienne au sol sans ombre ovale (retour de l'auteur). La porte au milieu du bas, où le jeu fait entrer.
APPUI = ("standing on its own small patch of packed earth and gravel that shows its footprint, a stone foundation course, "
         "a doorstep, a soft contact shadow on the earth right under the walls")
OBJETS = {
    "maison_1": f"a small square cottage of grey fieldstone and dark timber with a thick golden thatched roof and a stone chimney, front facade facing the viewer, one wooden door exactly in the bottom middle, a small lit window on each side, a flower bed and a barrel by the wall, {APPUI}",
    "maison_2": f"a small square fisherman's cottage of whitewashed stone with a blue slate roof, front facade facing the viewer, one blue wooden door exactly in the bottom middle, a small window on each side, a fishing net and a crate by the wall, {APPUI}",
    "maison_3": f"a small square timber-framed cottage with ochre plaster walls and a mossy thatched roof, front facade facing the viewer, one wooden door exactly in the bottom middle, a small window on each side, a lantern by the door and a little herb garden, {APPUI}",
    "halle_1": f"a long communal hall of heavy timber and stone with a wide steep thatched roof, front facade facing the viewer, a large double wooden door exactly in the bottom middle, two windows on each side, carved banners above the door, {APPUI}",
    "arbre_1": "a broad leafy tree with a round dense canopy of green leaves, short sturdy brown trunk, roots touching the ground, a small soft shadow under it",
    "arbre_2": "a lush tropical broadleaf tree, wide rounded crown with lighter green highlights and a few hanging vines, short trunk, a small soft shadow under it",
    "sapin_1": "a tall green conifer tree, layered drooping branches forming a cone, short trunk, a small soft shadow under it",
    "sapin_2": "a windswept pine tree, blue-green needles in tiered clumps, slightly leaning cone, short trunk, a small soft shadow under it",
    "rocher_1": "a low rounded grey boulder with patches of green moss and a few grass tufts at its base",
    "rocher_2": "a cluster of two dark volcanic basalt stones with a little lichen and grass tufts at their base",
    "buisson_1": "a small round compact shrub of olive-green leaves",
    "tonneau_1": "a single upright wooden barrel with iron hoops",
}


# Retouches après génération : [luminosité, saturation]. La prairie sortait trop jaune à côté de la maquette.
RETOUCHES = {"prairie": [0.88, 0.82]}


def faire(cle: str, url: str) -> str:
    if cle in SOLS:
        brut = hf.generer(EDITION, {"prompt": MAIN + SOL + SOLS[cle] + ", in pixel art.", "image_urls": [url],
                                    "resolution": "2k", "aspect_ratio": "1:1"}, f"pixel_sol_{cle}", plafond=0.05)[0]
        im = raccorder(Image.open(brut))
        if cle in RETOUCHES:
            im = ImageEnhance.Color(ImageEnhance.Brightness(im).enhance(RETOUCHES[cle][0])).enhance(RETOUCHES[cle][1])
        im.save(DEST / f"{cle}.webp", quality=90, method=6)
    else:
        brut = hf.generer(EDITION, {"prompt": MAIN + OBJET + OBJETS[cle] + ".", "image_urls": [url],
                                    "resolution": "2k", "aspect_ratio": "1:1"}, f"pixel_{cle}", plafond=0.05)[0]
        detourer(str(brut), str(DEST / f"{cle}.webp"))
    return f"{cle} ok"


def main() -> None:
    DEST.mkdir(parents=True, exist_ok=True)
    tout = list(SOLS) + list(OBJETS)
    if "--retoucher" in sys.argv:     # réappliquer raccord et retouches aux sols déjà générés, sans rien racheter
        for cle in SOLS:
            src = next(iter(sorted(hf.SORTIE.glob(f"pixel_sol_{cle}.*"))), None)
            if src:
                im = raccorder(Image.open(src))
                if cle in RETOUCHES:
                    im = ImageEnhance.Color(ImageEnhance.Brightness(im).enhance(RETOUCHES[cle][0])).enhance(RETOUCHES[cle][1])
                im.save(DEST / f"{cle}.webp", quality=90, method=6)
        return
    cles = sys.argv[1:] or [k for k in tout if not (DEST / f"{k}.webp").exists()]
    url = hf.televerser(REFERENCE)

    def sur(k):
        try:
            return faire(k, url)
        except Exception as e:  # noqa: BLE001
            return f"{k} ÉCHEC {str(e)[:120]}"

    with cf.ThreadPoolExecutor(4) as ex:
        for r in ex.map(sur, cles):
            print(r)
    print(f"dépense totale : {hf.total():.3f} $")


if __name__ == "__main__":
    main()
