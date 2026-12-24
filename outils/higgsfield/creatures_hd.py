"""Les créatures en peinture numérique (Muse Image 2.0 sur Higgsfield), d'après leur fiche.

Chaque créature est redessinée d'après son texte, sa famille, son élément et sa région :
elle n'a pas à ressembler à son ancienne image. Fond vert uni, puis détourage vers
assets/creatures_hd/<id>.webp (512 px au plus).

    .venv/bin/python outils/higgsfield/creatures_hd.py [id ...]   # sans id : celles qui manquent
    .venv/bin/python outils/higgsfield/creatures_hd.py --refaire id ...
"""
import concurrent.futures as cf
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).parent))
import hf  # noqa: E402
from detourer import detourer  # noqa: E402

RACINE = hf.RACINE
DEST = RACINE / "assets" / "creatures_hd"
MODELE = "meta/muse-image-2.0/text-to-image"

FAMILLES = {
    "Esprits": "an ethereal elemental spirit creature, its body shaped from its element, floating slightly above the ground, soft inner glow, flowing wisps",
    "Ailés": "a winged creature, an exotic hybrid of bird, bat and moth anatomy, wings half spread, light and agile",
    "Insectes": "a large exotic arthropod creature, iridescent chitin plates, several jointed legs, delicate antennae",
    "Gelées": "a gelatinous creature, translucent jelly body with a visible glowing core and tiny suspended particles, wide and low",
    "Flores": "a living plant creature, roots for legs, leaves, petals and bark forming its body, a gentle face among the foliage",
    "Reptiles": "an exotic reptile or amphibian creature, patterned scales, frills or crests, four or six legs, alert pose",
    "Vers": "a burrowing worm-beast with broad armored segmented plates, many short legs along its sides, wide mandibles and frilled gills, "
            "body coiled low and horizontally in an S-curve on the ground, head turned toward the viewer",
    "Dragons": "a young dragon, wings folded, proud stance, glowing eyes, majestic but still small",
}
ELEMENTS = {
    "feu": "fire: embers, molten cracks, heat shimmer", "air": "air: swirling wind, feathers or membranes, pale sky tones",
    "lumiere": "light: radiant golden-white glow, crystal facets", "terre": "earth: stone, sand or clay textures, sturdy mass",
    "poison": "poison: toxic green and violet markings, dripping venom", "plante": "plant: moss, vines, flowers, sap",
    "esprit": "spirit: translucent mana, faint runes, bioluminescent accents",
}
REGIONS = {
    "hurlante": "a volcanic tropical island", "sablerive": "a vast hot desert and its coast", "marches": "windswept frontier moors",
    "elenwe": "an ancient elven forest", "khazdur": "deep mountain mines", "azurea": "an azure coastal realm of lagoons",
    "nordhal": "frozen northern fjords", "nefra": "dark marshes touched by a rift", "orvent": "high wind-carved plateaus",
    "septmers": "the open seas and their isles",
}
STYLE = ("Single creature concept art for a 2D fantasy RPG battle screen. Three-quarter view facing left, full body visible, centered, "
         "occupying most of the frame. Hand-painted painterly style, soft rim light, rich saturated colors, crisp clean readable silhouette, "
         "original design inspired by exotic alien-like wildlife, medieval fantasy world. Wide, low and organic body proportions, "
         "never a smooth upright cylinder or pillar shape. "
         "Isolated on a perfectly flat solid pure green background (#00FF00), no shadow, no ground, no smoke, no text, no border, no frame.")


def invite(c: dict) -> str:
    texte = c["texte"]
    defait = c["id"].endswith("_defait") or "Brèche" in texte or "Envers" in texte
    morceaux = [
        f"The creature is called {c['nom']}. Lore (French): « {texte} »",
        f"Body: {FAMILLES.get(c['famille'], 'a strange creature')}.",
        f"Element {ELEMENTS.get(c['element'], c['element'])}. Main accent color #{c.get('lueur', 'ffffff')}.",
        f"It lives in {REGIONS.get(c.get('region', ''), 'the wilds')}.",
    ]
    if c["famille"] == "Esprits" and ("colonne" in texte or "pilier" in c["id"] or "debout" in texte):
        morceaux.append("Shape: a wide cluster of jagged crystals or shards spreading outward like a crown, with a face, never a single column.")
    if defait:
        morceaux.append("Corrupted by the Breach: edges unraveling into violet-black threads, cold void cracks, unsettling but beautiful.")
    return " ".join(morceaux) + " " + STYLE


def faire(c: dict) -> str:
    brut = hf.generer(MODELE, {"prompt": invite(c), "resolution": "2k", "aspect_ratio": "1:1"}, f"creature_{c['id']}", plafond=0.05)[0]
    taille = detourer(str(brut), str(DEST / f"{c['id']}.webp"), 512)
    return f"{c['id']} {taille}"


if __name__ == "__main__":
    args = sys.argv[1:]
    refaire = "--refaire" in args
    ids = [a for a in args if not a.startswith("--")]
    toutes = json.loads((RACINE / "donnees" / "creatures.json").read_text(encoding="utf-8"))
    DEST.mkdir(parents=True, exist_ok=True)
    choix = [c for c in toutes if (c["id"] in ids if ids else True) and (refaire or not (DEST / f"{c['id']}.webp").exists())]
    with cf.ThreadPoolExecutor(8) as ex:
        def sur(c):
            try:
                return faire(c)
            except Exception as e:  # une créature refusée ne bloque pas les autres
                return f"{c['id']} ÉCHEC {str(e)[:120]}"
        for r in ex.map(sur, choix):
            print(r, flush=True)
    print(f"dépense totale : {hf.total():.3f} $")
