"""Le décor peint de la carte : arbres, sapins, rochers, buissons, détourés (Muse Image 2.0, fond vert).

    .venv/bin/python outils/higgsfield/decor_hd.py [cle ...]   # sans clé : ceux qui manquent
Sortie : assets/decor/<cle>.webp (détouré, 512 px au plus), posé par scripts/ile.gd sur la couche du dessus.
"""
import concurrent.futures as cf
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import hf  # noqa: E402
from detourer import detourer  # noqa: E402

DEST = hf.RACINE / "assets" / "decor"
MODELE = "meta/muse-image-2.0/text-to-image"

STYLE = ("Single isolated map prop for a 2D fantasy adventure game, seen from a high three-quarter top-down angle "
         "like a classic 2D RPG overworld, whole object visible and centered, hand-painted digital painting, "
         "soft light from the upper left, rich natural colors, crisp readable silhouette. "
         "Isolated on a perfectly flat solid pure green background (#00FF00), no cast shadow, no ground, no grass patch, "
         "no text, no border, no frame.")

# La Hurlante : une île volcanique d'exilés, forêt tropicale au sud, landes venteuses à l'ouest.
DECOR = {
    "arbre_1": "a broad leafy tree with a round dense canopy of deep green leaves, short sturdy brown trunk visible below the crown",
    "arbre_2": "a lush tropical broadleaf tree, wide rounded crown with lighter green highlights and a few hanging vines, short trunk",
    "sapin_1": "a tall dark green conifer tree, layered drooping branches forming a cone, short trunk at the base",
    "sapin_2": "a windswept pine tree, dark blue-green needles in tiered clumps, slightly leaning cone shape, short trunk",
    "rocher_1": "a low rounded grey boulder with patches of green moss, small and wide",
    "rocher_2": "a cluster of two dark volcanic stones, angular grey-black basalt with a little lichen, low and wide",
    "buisson_1": "a small low shrub of dry olive-green leaves and twigs, round and compact",
    # Ambiosse, le port des Exilés : maisons humbles de bois et de pierre, toits de chaume (la porte au milieu du bas,
    # là où le jeu fait entrer).
    "maison_1": "a small square cottage of grey fieldstone and dark timber with a thick golden thatched roof, front facade facing the viewer, one wooden door exactly in the bottom middle, a small window on each side of the door, a stone chimney",
    "maison_2": "a small square fisherman's cottage of whitewashed stone with a weathered thatched roof, front facade facing the viewer, one blue wooden door exactly in the bottom middle, a small window on each side, a fishing net hanging on the wall",
    "maison_3": "a small square timber-framed cottage with ochre plaster walls and a mossy thatched roof, front facade facing the viewer, one wooden door exactly in the bottom middle, a small window on each side, a lantern by the door",
    "halle_1": "a long communal hall of exiles built of heavy timber and stone, wide steep thatched roof, front facade facing the viewer, a large double wooden door exactly in the bottom middle, two windows on each side, carved banners above the door",
    "tonneau_1": "a single upright wooden barrel with iron hoops, small",
}


def faire(cle: str) -> str:
    brut = hf.generer(MODELE, {"prompt": f"Prop: {DECOR[cle]}. {STYLE}", "resolution": "2k", "aspect_ratio": "1:1"},
                      f"decor_{cle}", plafond=0.05)[0]
    w, h = detourer(str(brut), str(DEST / f"{cle}.webp"))
    return f"{cle} ok {w}x{h}"


def main() -> None:
    DEST.mkdir(parents=True, exist_ok=True)
    cles = sys.argv[1:] or [k for k in DECOR if not (DEST / f"{k}.webp").exists()]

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
