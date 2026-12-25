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
# Silhouettes imposées : les créatures qui se ressemblaient trop (esprits et ailés bleu pâle et vaporeux, tâche A2).
FORMES = {
    "appeleur": "a hunched faceless figure of grey smoke with a hollow lantern-like mask and many small open mouths along its long neck, crouched low",
    "echo_envers": "a thin flat shadow like a paper cutout, with a huge spiral seashell-shaped ear, edges glowing violet, standing sideways",
    "aurorin": "a slender stag-like spirit gliding on ice, antlers made of rippling green and magenta aurora ribbons, legs like skating blades",
    "azurine": "a tiny round songbird, sky-blue with a puffed white chest and a fanned tail, perched, cheeky expression",
    "brumaile": "a large albatross-like seabird gliding, very long narrow wings, grey and white plumage, a glowing crest on its head",
    "brumelaine": "a wide low woolly beast made of thick fog, like a sheep of mist with curled frost horns, its fleece dissolving",
    "brumeval": "a young foal made of golden morning mist, translucent flowing mane, trotting, dawn light inside it",
    "coeur_fige": "a hovering cracked shell of blue-white ice shaped like a heart, frost spikes, a dim red ember beating inside",
    "embrunelle": "a twirling ribbon-like sea serpent made of white sea foam and spray, droplets spinning around it, teal and white",
    "fige": "a jelly creature frozen mid-step, half clear blue jelly and half fractured ice, icicles dripping from it",
    "gardienne_source": "a tall serene heron-shaped spirit of clear flowing water, a turquoise lotus on its head, sandstone and gold ornaments",
    "givrelin": "a small playful snow imp with a round snowball body, a whirlwind tail, puffed cheeks blowing frost, mischievous big eyes",
    "glyphelin": "a floating broken fragment of carved stone with one glowing blue rune, tiny stone arms, pebbles orbiting it",
    "goelame": "a seagull diving, wing feathers like steel blades, beak open and screaming, grey and white",
    "gouttelune": "a hovering sphere of moonlit water with a tiny fish tail and calm big eyes, silver-blue ripples on its surface",
    "harfroid": "a large white snowy owl-hawk hunting low over snow, wings spread wide, piercing yellow eyes",
    "hulune": "a round-faced silver owl perched, surrounded by golden fireflies, feathers shimmering like moonlight",
    "hurlevent": "a howling wolf made of storm wind and torn clouds, head thrown back, grey-blue fur streaming, flecks of lightning",
    "nivelune": "a hooded faceless figure of drifting snow, a tall cloak trailing into flakes, two cold blue eyes in the hood",
    "picassier": "a woodpecker-like mountain bird with an iron beak, slate-grey feathers and a red crest, clinging to a rock face",
    "rode_sans_nom": "a gaunt grey four-legged silhouette with very long thin legs, head lowered, no face, wrapped in fog",
    "rodeur_herbes": "a low crouching big cat made of tall grass blades, violet void cracks along its body, only its eyes glowing",
    "sourcelle": "a gazelle-like desert creature shimmering like a mirage, heat-haze edges, water droplets falling from it, gold and turquoise",
    "tisserand": "a many-legged spider-like guardian of white marble and gold, a small loom on its back, torn golden threads trailing",
    "veilbrume": "a single large amber eye floating inside a swirling ring of fog and pale moth wings",
    "ventrille": "a small swallow-like storm bird with a long forked tail, lightning streaks on its wings, singing with beak open",
    "venturne": "a huge eagle soaring, broad brown and gold wings fully spread, fierce steppe raptor",
}
STYLE = ("Single creature concept art for a 2D fantasy RPG battle screen. Three-quarter view facing left, full body visible, centered, "
         "occupying most of the frame but with an empty margin on every side: no part of the creature touches or crosses the image edges. Hand-painted painterly style, soft rim light, rich saturated colors, crisp clean readable silhouette, "
         "original design inspired by exotic alien-like wildlife, medieval fantasy world. Wide, low and organic body proportions, "
         "never a smooth upright cylinder or pillar shape. "
         "Isolated on a perfectly flat solid pure green background (#00FF00), no shadow, no ground, no smoke, no text, no border, no frame.")


def invite(c: dict) -> str:
    texte = c["texte"]
    defait = c["id"].endswith("_defait") or "Brèche" in texte or "Envers" in texte
    morceaux = [
        f"The creature is called {c['nom']}. Lore (French): « {texte} »",
        (f"Design: {FORMES[c['id']]}. Distinct, unmistakable silhouette." if c["id"] in FORMES
         else f"Body: {FAMILLES.get(c['famille'], 'a strange creature')}."),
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


EDITION = "meta/muse-image-2.0/edit"
RECADRER = ("Zoom out: show this exact same creature, unchanged in design, colors and pose, smaller in the frame so that its "
            "whole body fits with a wide empty margin on every side; extend the flat pure green background (#00FF00). "
            "Nothing touches the image edges. No shadow, no ground, no text.")


def recadrer(cid: str) -> str:
    """Une bête coupée au bord du cadre : la même, dézoomée d'après son image d'origine (rien n'est réinventé)."""
    src = next(iter(sorted(hf.SORTIE.glob(f"creature_{cid}.*"))))
    brut = hf.generer(EDITION, {"prompt": RECADRER, "image_urls": [hf.televerser(src)], "resolution": "2k", "aspect_ratio": "1:1"},
                      f"creature_{cid}_recadree", plafond=0.05)[0]
    taille = detourer(str(brut), str(DEST / f"{cid}.webp"), 512)
    return f"{cid} recadrée {taille}"


if __name__ == "__main__":
    args = sys.argv[1:]
    if "--recadrer" in args:     # --recadrer id … : les bêtes coupées au bord, dézoomées
        with cf.ThreadPoolExecutor(4) as ex:
            def sur_r(cid):
                try:
                    return recadrer(cid)
                except Exception as e:  # noqa: BLE001
                    return f"{cid} ÉCHEC {str(e)[:120]}"
            for r in ex.map(sur_r, [a for a in args if not a.startswith("--")]):
                print(r, flush=True)
        print(f"dépense totale : {hf.total():.3f} $")
        sys.exit(0)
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
