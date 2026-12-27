"""Les icônes des éléments (médaillons de bronze), d'après celles qui existent : même main, même cadre.

    .venv/bin/python outils/higgsfield/icones_elements.py [cle ...]   # sans clé : celles qui manquent
Sortie : assets/icones/elements/<cle>.png (48 px, détourée).
"""
import concurrent.futures as cf
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
import hf  # noqa: E402
from detourer import detourer  # noqa: E402

DEST = hf.RACINE / "assets" / "icones" / "elements"
EDITION = "meta/muse-image-2.0/edit"
EXISTANTES = ["feu", "air", "terre", "plante", "poison", "lumiere", "esprit"]
MAIN = ("Use ONLY the style of the reference image: round medallion icons with a thick polished bronze rim, a dark inner disc, "
        "and one glowing hand-painted symbol in the middle, rich saturated colors, soft inner glow. Do not copy any of its symbols. "
        "Draw ONE single new medallion icon in that exact style, centered, filling most of the square, "
        "on a perfectly flat solid pure green background (#00FF00), no text, no border: ")
SYMBOLES = {
    "eau": "a curling deep-blue ocean wave with white foam, on a dark blue disc",
    "glace": "a sharp pale-cyan ice crystal shaped like a six-pointed snowflake, frosty, on a dark steel-blue disc",
    "foudre": "a jagged bright yellow lightning bolt crackling with small sparks, on a dark indigo disc",
    "arcane": "a glowing violet-blue rune circle woven from one luminous thread, a small star at its center, on a deep violet disc",
    "ombre": "a narrow glowing purple eye half hidden in curling black smoke, on a near-black disc",
    "dragon": "a stylized teal dragon head in profile with horns and a golden eye, on a dark green disc",
    "combat": "two crossed short swords over a small round shield, steel and red, on a dark crimson disc",
    "fusion": "a molten drop of glowing orange lava with a cracked black crust, on a dark brown disc",
    "plasma": "a crackling magenta-and-white energy orb with arcs of light around it, on a dark purple disc",
}


def planche() -> Path:
    c = Image.new("RGBA", (7 * 160, 160), (40, 30, 20, 255))
    for i, k in enumerate(EXISTANTES):
        im = Image.open(DEST / f"{k}.png").convert("RGBA").resize((150, 150), Image.LANCZOS)
        c.alpha_composite(im, (i * 160 + 5, 5))
    p = hf.SORTIE / "planche_elements.png"
    c.convert("RGB").save(p)
    return p


def faire(cle: str, url: str) -> str:
    brut = hf.generer(EDITION, {"prompt": MAIN + SYMBOLES[cle] + ".", "image_urls": [url],
                                "resolution": "1k", "aspect_ratio": "1:1"}, f"element_{cle}", plafond=0.05)[0]
    tmp = hf.SORTIE / f"element_{cle}_detoure.png"
    detourer(str(brut), str(tmp))
    im = Image.open(tmp).convert("RGBA")
    im.thumbnail((48, 48), Image.LANCZOS)
    fond = Image.new("RGBA", (48, 48), (0, 0, 0, 0))
    fond.alpha_composite(im, ((48 - im.width) // 2, (48 - im.height) // 2))
    fond.save(DEST / f"{cle}.png")
    return f"{cle} ok"


def main() -> None:
    cles = sys.argv[1:] or [k for k in SYMBOLES if not (DEST / f"{k}.png").exists()]
    url = hf.televerser(planche())
    with cf.ThreadPoolExecutor(4) as ex:
        for r in ex.map(lambda k: faire(k, url), cles):
            print(r)
    print(f"dépense totale : {hf.total():.3f} $")


if __name__ == "__main__":
    main()
