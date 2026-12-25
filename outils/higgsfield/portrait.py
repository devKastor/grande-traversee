"""Le portrait de combat sur mesure : le héros peint de sa classe, retouché selon l'apparence choisie.

    .venv/bin/python outils/higgsfield/portrait.py '<apparence json>' <sortie.webp>

Lancé par le jeu (scripts/portrait.gd) quand il tourne depuis les sources avec une clé dans .env.local ;
chez un joueur sans clé, le jeu garde le portrait de base de la classe. Environ 0,01 $ (Muse Image 2.0, édition).
Tenues de fantasy ajustées et audacieuses voulues par l'auteur, jamais nues ni explicites.
"""
import json
import os
import sys
import tempfile
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
import hf  # noqa: E402
from detourer import detourer  # noqa: E402

EDITION = "meta/muse-image-2.0/edit"

PEAUX = {"light": "fair", "amber": "warm amber", "olive": "olive", "taupe": "taupe", "bronze": "bronze",
         "brown": "brown", "black": "deep ebony", "lavender": "pale lavender fairy", "blue": "blue water-nymph",
         "pale_green": "pale green sylvan"}
COIFFURES = {"ch_longue": "long flowing", "ch_longue_raie": "long side-parted", "ch_tresse": "a long braid of",
             "ch_queue": "a ponytail of", "ch_queue_haute": "a high ponytail of", "ch_chignon": "a bun of",
             "ch_carre": "bob-cut", "ch_bouclee": "curly", "ch_courte": "short", "ch_ebouriffee": "tousled",
             "ch_afro": "an afro of", "ch_crete": "a mohawk of", "ch_rase": "shaved, almost no"}
CHEVEUX = {"black": "black", "dark_brown": "dark brown", "chestnut": "chestnut", "light_brown": "light brown",
           "blonde": "golden blonde", "platinum": "platinum blonde", "ginger": "ginger", "red": "bright red",
           "white": "white", "gray": "grey", "purple": "purple", "blue": "blue", "green": "green", "pink": "pink"}
YEUX = {"blue": "blue", "green": "green", "brown": "brown", "gray": "grey", "purple": "violet", "red": "red",
        "yellow": "golden", "orange": "amber"}
BARBES = {"": "", "barbe_courte": "a short beard", "barbe_pleine": "a full thick beard",
          "barbe_hiver": "a long braided beard"}
TENUES = {"red": "red", "maroon": "maroon", "blue": "blue", "navy": "navy blue", "teal": "teal",
          "forest": "forest green", "green": "green", "purple": "purple", "lavender": "lavender", "brown": "brown",
          "black": "black", "white": "white", "gray": "grey", "yellow": "yellow"}
FANTAISIES = {"": "", "oreilles_elfiques": "pointed elf ears", "cornes": "a pair of curved horns",
              "ailes_plumes": "large feathered wings on the back", "ailes_chauve_souris": "large bat-like wings on the back",
              "elfe_ailee": "pointed elf ears and large feathered wings on the back"}
CARRURES = {"": "", "mince": "slender build", "athletique": "athletic toned build",
            "genereuse": "curvy voluptuous build", "musclee": "very muscular build with sculpted abs"}


def consigne(d: dict) -> str:
    traits = [f"{PEAUX.get(d.get('peau'), 'fair')} skin",
              f"{COIFFURES.get(d.get('coiffure'), 'long')} {CHEVEUX.get(d.get('cheveux'), 'brown')} hair",
              f"{YEUX.get(d.get('yeux'), 'green')} eyes",
              f"outfit mainly {TENUES.get(d.get('tenue'), 'blue')}"]
    for cle, table in (("barbe", BARBES), ("fantaisie", FANTAISIES), ("carrure", CARRURES)):
        if table.get(d.get(cle, "")):
            traits.append(table[d[cle]])
    if d.get("style") == "legere":
        traits.append("a lighter, more revealing version of the class outfit")
    return ("Repaint this same fantasy hero in exactly the same painted art style and class outfit design, "
            f"with these features: {', '.join(traits)}. "
            "Full body from head to feet, three-quarter view turned toward the right, confident battle stance. "
            "Form-fitting daring fantasy outfit, fully clothed, never nude, nothing explicit. "
            "Keep a perfectly flat solid pure green background (#00FF00), no text, no frame.")


def main() -> None:
    d = json.loads(sys.argv[1])
    sortie = Path(sys.argv[2])
    base = hf.RACINE / "assets" / "heros_hd" / f"{d['classe']}_{d['sexe']}_face.webp"
    # La référence sur fond vert (l'image du jeu est détourée).
    im = Image.open(base).convert("RGBA")
    fond = Image.new("RGBA", (im.width + 160, im.height + 160), (0, 255, 0, 255))
    fond.alpha_composite(im, (80, 80))
    with tempfile.TemporaryDirectory() as dos:
        ref = Path(dos) / "ref.png"
        fond.convert("RGB").save(ref)
        url = hf.televerser(ref)
        brut = hf.generer(EDITION, {"prompt": consigne(d), "image_urls": [url], "resolution": "2k", "aspect_ratio": "3:4"},
                          f"portrait_{sortie.stem}", plafond=0.05)[0]
        tmp = Path(dos) / "portrait.webp"
        detourer(str(brut), str(tmp), 768)
        sortie.parent.mkdir(parents=True, exist_ok=True)
        # Écrit d'un coup : le jeu ne lit jamais un fichier à moitié copié.
        part = sortie.with_suffix(".part")
        part.write_bytes(tmp.read_bytes())
        os.replace(part, sortie)
    print("portrait ok", sortie)


if __name__ == "__main__":
    main()
