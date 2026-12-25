"""Dune, le chameau de caravane, peint : profil (tourné vers la gauche), face et dos, tirés du profil par l'édition.

    .venv/bin/python outils/higgsfield/dune_hd.py
    .venv/bin/python outils/higgsfield/dune_hd.py --pas   # les poses de marche
Sortie : assets/heros_hd/dune_<profil|face|dos>.webp (détourés).
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import hf  # noqa: E402
from detourer import detourer  # noqa: E402

DEST = hf.RACINE / "assets" / "heros_hd"
STYLE = ("Seen from a slightly high angle like a classic 2D RPG overworld, whole body visible and centered, "
         "hand-painted digital painting, soft rim light, rich warm colors, crisp readable silhouette. "
         "Isolated on a perfectly flat solid pure green background (#00FF00), no shadow, no ground, no text, no border.")
PROFIL = ("A sturdy one-humped caravan camel with sandy fur, an empty riding saddle on the hump with a striped red and "
          "indigo blanket, tassels and a small bell on the bridle, saddlebags, no rider, strict side view facing left, "
          "standing. " + STYLE)
VUES = {
    "face": "Show exactly the same camel with the same saddle and blanket, now seen from the front, facing the viewer, "
            "no rider. Keep the flat pure green background.",
    "dos": "Show exactly the same camel with the same saddle and blanket, now seen from directly behind, walking away "
           "from the viewer, no rider. Keep the flat pure green background.",
}


PAS = {
    "pas1": "Show exactly the same camel with the same saddle, blanket, size and framing, same viewing angle, now walking: "
            "mid-stride, the left front leg and left hind leg stepping forward. Keep the flat pure green background.",
    "pas2": "Show exactly the same camel with the same saddle, blanket, size and framing, same viewing angle, now walking: "
            "mid-stride, the right front leg and right hind leg stepping forward. Keep the flat pure green background.",
}


def pas() -> None:
    """Deux poses de marche par vue, tirées de chaque vue (cycle pas, repos, pas, repos)."""
    for vue in ("profil", "face", "dos"):
        src = next(iter(sorted(hf.SORTIE.glob(f"dune_{vue}.*"))))
        url = hf.televerser(src)
        for p, consigne in PAS.items():
            b = hf.generer("meta/muse-image-2.0/edit", {"prompt": consigne, "image_urls": [url], "resolution": "2k",
                                                        "aspect_ratio": "1:1"}, f"dune_{vue}_{p}", plafond=0.05)[0]
            detourer(str(b), str(DEST / f"dune_{vue}_{p}.webp"))


def main() -> None:
    DEST.mkdir(parents=True, exist_ok=True)
    if "--pas" in sys.argv:
        pas()
        print(f"dépense totale : {hf.total():.3f} $")
        return
    brut = hf.generer("meta/muse-image-2.0/text-to-image", {"prompt": PROFIL, "resolution": "2k", "aspect_ratio": "1:1"},
                      "dune_profil", plafond=0.05)[0]
    detourer(str(brut), str(DEST / "dune_profil.webp"))
    url = hf.televerser(brut)
    for vue, consigne in VUES.items():
        b = hf.generer("meta/muse-image-2.0/edit", {"prompt": consigne, "image_urls": [url], "resolution": "2k",
                                                    "aspect_ratio": "1:1"}, f"dune_{vue}", plafond=0.05)[0]
        detourer(str(b), str(DEST / f"dune_{vue}.webp"))
    print(f"dépense totale : {hf.total():.3f} $")


if __name__ == "__main__":
    main()
