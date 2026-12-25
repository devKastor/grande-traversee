"""Les sols peints de la carte : une texture vue de dessus par type de sol, rendue raccordable (Muse Image 2.0).

    .venv/bin/python outils/higgsfield/sols_hd.py [cle ...]   # sans clé : ceux qui manquent
    .venv/bin/python outils/higgsfield/sols_hd.py --raccorder  # refait seulement le raccord des sources
Sortie : assets/sols/<cle>.webp (512 × 512), qui se répète sans couture dans les deux sens.
"""
import concurrent.futures as cf
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageEnhance, ImageFilter

sys.path.insert(0, str(Path(__file__).parent))
import hf  # noqa: E402

DEST = hf.RACINE / "assets" / "sols"
MODELE = "meta/muse-image-2.0/text-to-image"
COTE = 512

STYLE = ("Seamless tileable ground texture seen straight from above, orthographic top-down, flat even daylight, "
         "no horizon, no perspective, no objects, no characters, no text, uniform density across the whole frame, "
         "hand-painted digital painting for a 2D fantasy adventure game, soft brush strokes, rich natural colors.")

# Les clés suivent l'énumération Sol de scripts/ile.gd (en minuscules).
SOLS = {
    "eau": "clear shallow sea water over pale sand, gentle ripples, turquoise and teal, small light caustics",
    "sable": "fine warm beach sand, tiny ripples, a few small pebbles and shell fragments",
    "sable_noir": "black volcanic sand and fine grey ash, small dark basalt grit",
    "pave": "old worn grey cobblestones, irregular rounded stones, moss in a few joints",
    "chemin": "a packed earth footpath, light brown dirt, small stones, faint footprints",
    "terre_aride": "dry cracked ochre earth, sparse dust, tiny stones",
    "herbe_seche": "dry yellow-green grass, short sun-bleached tufts",
    "prairie": "lush short green meadow grass, a few tiny wild flowers, clover",
    "lande": "windswept heathland, low grey-green heather and moss, muted tones",
    "jungle": "dark rich tropical forest floor, deep green ground plants, small ferns, fallen leaves",
    "falaise": "flat grey-brown weathered rock surface, cracks, lichen spots",
    "roche": "dark brown rocky ground, broken stone, gravel",
    "roche_volc": "black basalt rock ground, sharp volcanic stone, faint red embers in the cracks",
    "lave": "molten lava surface, glowing orange and yellow, dark cooling crust plates",
}


# Retouches après génération : [luminosité, saturation]. Le sol de la jungle, trop sombre, noyait les arbres peints.
RETOUCHES = {"jungle": [1.45, 0.9]}


def raccorder(im: Image.Image, cle: str = "") -> Image.Image:
    """Rend l'image raccordable : les bords viennent de l'image décalée d'une demi-largeur, le centre de l'originale."""
    im = im.convert("RGB").resize((COTE, COTE), Image.LANCZOS)
    dec = ImageChops.offset(im, COTE // 2, COTE // 2)
    masque = Image.new("L", (COTE, COTE))
    px = masque.load()
    for y in range(COTE):
        for x in range(COTE):
            r = max(abs(x + 0.5 - COTE / 2), abs(y + 0.5 - COTE / 2)) / (COTE / 2)
            t = min(1.0, max(0.0, (r - 0.5) / 0.45))
            px[x, y] = int(255 * t * t * (3 - 2 * t))
    masque = masque.filter(ImageFilter.GaussianBlur(4))
    im = Image.composite(dec, im, masque)
    if cle in RETOUCHES:
        im = ImageEnhance.Color(ImageEnhance.Brightness(im).enhance(RETOUCHES[cle][0])).enhance(RETOUCHES[cle][1])
    return im


def faire(cle: str) -> str:
    brut = hf.generer(MODELE, {"prompt": f"Texture: {SOLS[cle]}. {STYLE}", "resolution": "2k", "aspect_ratio": "1:1"},
                      f"sol_{cle}", plafond=0.05)[0]
    raccorder(Image.open(brut), cle).save(DEST / f"{cle}.webp", quality=86, method=6)
    return f"{cle} ok"


def main() -> None:
    DEST.mkdir(parents=True, exist_ok=True)
    if "--raccorder" in sys.argv:
        for cle in SOLS:
            src = next(iter(sorted(hf.SORTIE.glob(f"sol_{cle}.*"))), None)
            if src:
                raccorder(Image.open(src), cle).save(DEST / f"{cle}.webp", quality=86, method=6)
        return
    cles = [a for a in sys.argv[1:]] or [k for k in SOLS if not (DEST / f"{k}.webp").exists()]

    def sur(k):
        try:
            return faire(k)
        except Exception as e:  # noqa: BLE001
            return f"{k} ÉCHEC {str(e)[:120]}"

    with cf.ThreadPoolExecutor(4) as ex:
        for r in ex.map(sur, cles):
            print(r)
    print(f"dépense totale : {hf.total():.3f} $")


if __name__ == "__main__":
    main()
