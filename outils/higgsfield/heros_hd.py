"""Les héros peints : un aventurier par classe et par sexe, vu de face, de dos et de profil (Muse Image 2.0).

La face est générée d'après le texte ; le dos et le profil sont tirés de la face par l'édition d'image,
pour que ce soit bien le même personnage sous les trois angles.

    .venv/bin/python outils/higgsfield/heros_hd.py [classe_sexe ...]   # sans argument : ceux qui manquent
Sortie : assets/heros_hd/<classe>_<sexe>_<face|dos|profil>.webp (détourés, 512 px au plus).
"""
import concurrent.futures as cf
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import hf  # noqa: E402
from detourer import detourer  # noqa: E402

DEST = hf.RACINE / "assets" / "heros_hd"
TEXTE = "meta/muse-image-2.0/text-to-image"
EDITION = "meta/muse-image-2.0/edit"

STYLE = ("Single full-body adventurer character for a 2D fantasy RPG overworld map, standing upright in a calm idle pose, "
         "whole body from head to feet visible and centered, seen from a slightly high angle like a classic 2D RPG. "
         "Hand-painted digital painting, soft rim light, rich colors, crisp readable silhouette, glamorous heroic "
         "fantasy outfit, form-fitting and daring like classic fantasy game heroes, attractive confident adult, tasteful and "
         "fully clothed (never nude, nothing explicit), original design, no logo, no religious symbol. "
         "Isolated on a perfectly flat solid pure green background (#00FF00), no shadow, no ground, no text, no border.")

# Les Exilés de l'Illgarde : des héros de fantasy séduisants (choix de l'auteur, 2026-12-24), chacun reconnaissable à son arme.
CLASSES = {
    "mage": "a young mage in a long deep blue hooded robe with silver trim, a leather satchel, holding a gnarled wooden staff topped with a glowing blue crystal",
    "pretre": "a healer priest in layered cream and gold robes with a hooded mantle, a small herb pouch, holding a slender white wooden staff with a softly glowing round lantern",
    "barde": "a wandering bard in a green tunic and brown leather vest, a wide hat with one long feather, a travelling cloak, a lute slung on the back",
    "barbare": "a sturdy barbarian in fur-lined leather armor and a heavy fur mantle, leather bracers, braided hair, holding a large two-handed axe",
    "paladin": "a paladin in polished steel plate armor over a red tabard, a long cape, holding a kite shield with a plain golden sun motif and a longsword",
    "assassin": "a stealthy assassin in dark grey and black fitted leathers with a deep hood and a face scarf, belts of small knives, two curved daggers",
    "archer": "a ranger archer in a hooded forest-green cloak over brown leather armor, a quiver of arrows on the back, holding a longbow",
}
SEXES = {"homme": "man", "femme": "woman"}
VUES = {
    "dos": "Show exactly the same character, same clothes, same colors and same weapon, now seen from directly behind "
           "(back view, walking away from the viewer), full body. Keep the flat pure green background.",
    "profil": "Show exactly the same character, same clothes, same colors and same weapon, now seen in strict side view "
              "facing left, walking pose, full body. Keep the flat pure green background.",
}


def faire(cle: str) -> str:
    classe, sexe = cle.split("_")
    face = hf.generer(TEXTE, {"prompt": f"Character: {CLASSES[classe]}, a {SEXES[sexe]}, facing the viewer (front view). {STYLE}",
                              "resolution": "2k", "aspect_ratio": "1:1"}, f"heros_{cle}_face", plafond=0.05)[0]
    detourer(str(face), str(DEST / f"{cle}_face.webp"))
    url = hf.televerser(face)
    for vue, consigne in VUES.items():
        brut = hf.generer(EDITION, {"prompt": consigne, "image_urls": [url], "resolution": "2k", "aspect_ratio": "1:1"},
                          f"heros_{cle}_{vue}", plafond=0.05)[0]
        detourer(str(brut), str(DEST / f"{cle}_{vue}.webp"))
    return f"{cle} ok"


def main() -> None:
    DEST.mkdir(parents=True, exist_ok=True)
    toutes = [f"{c}_{s}" for c in CLASSES for s in SEXES]
    cles = sys.argv[1:] or [k for k in toutes if not (DEST / f"{k}_profil.webp").exists()]

    def sur(k):
        try:
            return faire(k)
        except Exception as e:  # noqa: BLE001
            return f"{k} ÉCHEC {str(e)[:160]}"

    with cf.ThreadPoolExecutor(4) as ex:
        for r in ex.map(sur, cles):
            print(r)
    print(f"dépense totale : {hf.total():.3f} $")


if __name__ == "__main__":
    main()
