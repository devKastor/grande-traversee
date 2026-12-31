"""Le palier 2 du vol de Ressac, vu de côté (scripts/vol_vents.gd) : quatre poses de profil, deux ciels, un banc de nuages.

    .venv/bin/python outils/higgsfield/ressac_ciel.py [--recadrer]
Sorties : assets/pixel/ressac_cote_<0..3>.webp (plane, ailes levées, ailes baissées, plonge),
ciel_orage.webp, ciel_soleil.webp, nuage_orage.webp (se raccorde à gauche et à droite).
"""
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
import hf  # noqa: E402
from detourer import detourer  # noqa: E402

EDITION = "meta/muse-image-2.0/edit"
DEST = hf.RACINE / "assets" / "pixel"
VERT = ("isolated on a perfectly flat solid pure green background (#00FF00), whole body visible with a margin, no shadow, no text, "
        "no rock, no water. Crisp pixel art, same pixel size, palette and shading as the reference.")
POSES = [
    "Redraw this exact same sea dragon FLYING, strict SIDE VIEW profile, head pointing RIGHT, body horizontal, neck stretched forward, "
    "tail trailing to the left, legs tucked, large ragged bat-like wings held out wide and nearly flat, gliding, teal and sea-green scales, ivory horns, ",
    "Same dragon, same side view facing right, same body position, same size and colors, only the wings change: both wings raised high "
    "straight up above the back, top of a wing-beat, ",
    "Same dragon, same side view facing right, same body position, same size and colors, only the wings change: both wings pushed down "
    "below the belly, bottom of a wing-beat, ",
    "Same dragon, same side view facing right, same body position, same size and colors, only the wings change: both wings folded tight "
    "against the body like a diving falcon, streamlined, ",
]
STYLE = "Use ONLY the pixel art style of the reference image (same pixel size and shading), not its subject. "
CIELS = {
    "ciel_orage": "Full-frame game background: inside a huge storm at sea, towering dark slate-blue and teal thunderclouds, layered, "
                  "soft contrast, dim, darker at the bottom, slightly lighter at the top. No lightning, no rain, no creature, no ground, no text.",
    "ciel_soleil": "Full-frame game background: clear open sky high above the clouds at golden hour, pale blue to warm gold, a sea of white "
                   "clouds along the bottom quarter only, a pale bank of fog far on the horizon. No creature, no text, no visible sun disc.",
}
NUAGE = ("A wide horizontal bank of heavy dark storm clouds seen from the side, billowing rounded top edge, spanning the full image width "
         "from the left edge to the right edge, completely filling the bottom half; the top half is a perfectly flat solid pure green "
         "background (#00FF00). Dark slate and violet-grey clouds, lighter rims on top. No lightning, no rain, no text.")


def acheter(nom: str, texte: str, url: str, format_: str) -> Path:
    """Ce qui est déjà dans sources/hf n'est pas racheté : effacer le fichier pour le refaire."""
    f = hf.SORTIE / f"{nom}.png"
    if not f.exists():
        hf.generer(EDITION, {"prompt": texte, "image_urls": [url], "resolution": "2k", "aspect_ratio": format_}, nom, plafond=0.05)
    return f


def cadrer(n: int) -> None:
    detourer(str(hf.SORTIE / f"ressac_cote_{n}.png"), str(DEST / f"ressac_cote_{n}.webp"), 384, boite_fixe=(0, 0, 2048, 2048))


def ciel(nom: str) -> None:
    im = Image.open(hf.SORTIE / f"{nom}.png").convert("RGB")
    im.resize((1280, 1280 * im.height // im.width), Image.LANCZOS).save(DEST / f"{nom}.webp", quality=88, method=6)


def nuage() -> None:
    """Détouré, puis suivi de son reflet : il se répète sans couture."""
    sortie = DEST / "nuage_orage.webp"
    brut = hf.SORTIE / "nuage_orage.png"
    detourer(str(brut), str(sortie), 1024, boite_fixe=(0, 0, *Image.open(brut).size))
    im = Image.open(sortie).convert("RGBA")
    fin = Image.new("RGBA", (im.width * 2, im.height))
    fin.paste(im, (0, 0))
    fin.paste(im.transpose(Image.FLIP_LEFT_RIGHT), (im.width, 0))
    fin.save(sortie, quality=90, method=6)


def main() -> None:
    if "--recadrer" not in sys.argv:
        src = Path("/tmp") / "ressac_ref.png"
        im = Image.open(DEST / "dragon_paria.webp").convert("RGBA")
        fond = Image.new("RGBA", (1024, 1024), (0, 255, 0, 255))
        im = im.resize((im.width * 9 // 5, im.height * 9 // 5), Image.NEAREST)
        fond.alpha_composite(im, ((1024 - im.width) // 2, (1024 - im.height) // 2))
        fond.convert("RGB").save(src)
        style = hf.televerser(src)
        pose0 = hf.televerser(acheter("ressac_cote_0", POSES[0] + VERT, style, "1:1"))
        with ThreadPoolExecutor(3) as ex:    # en même temps : une image prend de 15 à 30 secondes
            taches = [ex.submit(acheter, f"ressac_cote_{n}", POSES[n] + VERT, pose0, "1:1") for n in range(1, 4)]
            taches += [ex.submit(acheter, nom, STYLE + t, style, "16:9") for nom, t in [*CIELS.items(), ("nuage_orage", NUAGE)]]
            for t in taches:
                t.result()
        print(f"dépense totale : {hf.total():.3f} $")
    for n in range(4):
        cadrer(n)
    for nom in CIELS:
        ciel(nom)
    nuage()


if __name__ == "__main__":
    main()
