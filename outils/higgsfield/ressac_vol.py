"""Ressac en vol, vu du dessus, pour la traversée vers le Nordhal (scripts/vol.gd) : ailes étendues, levées, baissées.

    .venv/bin/python outils/higgsfield/ressac_vol.py [--recadrer]
La première pose est tirée de Ressac sur son rocher ; les deux autres, de la première, pour garder le même dragon.
Sortie : assets/pixel/ressac_vol_<0|1|2>.webp, dans un même cadre (le corps ne saute pas d'une image à l'autre).
"""
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
import hf  # noqa: E402
from detourer import detourer  # noqa: E402

EDITION = "meta/muse-image-2.0/edit"
DEST = hf.RACINE / "assets" / "pixel"
FOND = ("isolated on a perfectly flat solid pure green background (#00FF00), whole body and both wings visible with a margin, "
        "no shadow, no text, no rock, no water. Crisp pixel art, same pixel size, palette and shading as the reference.")
POSES = [
    "Redraw this exact same sea dragon FLYING, seen from directly above (bird's-eye top-down view, we see its back), head pointing "
    "straight UP toward the top edge of the image, long neck stretched forward, both ragged bat-like wings fully spread left and right, "
    "perfectly symmetrical, legs tucked, tail trailing straight down, teal and sea-green scales, ivory horns, ",
    "Same dragon, same top-down view, same position, same size and same colors, only the wings change: mid wing-beat, wings swept back "
    "and partly folded toward the tail, noticeably narrower wingspan, ",
    "Same dragon, same top-down view, same position, same size and same colors, only the wings change: wings pushed forward, wing tips "
    "reaching toward the head, wingspan slightly narrower than fully spread, ",
]


def cadrer(n: int, brut: Path) -> None:
    """Le même cadre pour les trois poses ; les poussières loin de la tête, en haut, sont effacées."""
    sortie = DEST / f"ressac_vol_{n}.webp"
    detourer(str(brut), str(sortie), 384, boite_fixe=(0, 60, 2048, 2020))
    im = Image.open(sortie).convert("RGBA")
    vide = Image.new("RGBA", (im.width * 3 // 8, im.height // 14))
    im.paste(vide, (0, 0))
    im.paste(vide, (im.width - vide.width, 0))
    im.save(sortie, quality=90, method=6)


def main() -> None:
    if "--recadrer" in sys.argv:     # sans rien racheter
        for n in range(3):
            cadrer(n, hf.SORTIE / f"ressac_vol_{n}.png")
        return
    src = Path("/tmp") / "ressac_ref.png"
    im = Image.open(DEST / "dragon_paria.webp").convert("RGBA")
    fond = Image.new("RGBA", (1024, 1024), (0, 255, 0, 255))
    im = im.resize((im.width * 2 * 9 // 10, im.height * 2 * 9 // 10), Image.NEAREST)
    fond.alpha_composite(im, ((1024 - im.width) // 2, (1024 - im.height) // 2))
    fond.convert("RGB").save(src)
    url = hf.televerser(src)
    for n, pose in enumerate(POSES):
        brut = hf.generer(EDITION, {"prompt": pose + FOND, "image_urls": [url], "resolution": "2k", "aspect_ratio": "1:1"},
                          f"ressac_vol_{n}", plafond=0.05)[0]
        if n == 0:
            url = hf.televerser(Path(brut))
        cadrer(n, Path(brut))
        print(n, brut, Image.open(DEST / f"ressac_vol_{n}.webp").size)
    print(f"dépense totale : {hf.total():.3f} $")


if __name__ == "__main__":
    main()
