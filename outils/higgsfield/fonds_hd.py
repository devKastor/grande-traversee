"""Les fonds de combat peints, un par zone, donjon ou intérieur (Muse Image 2.0, 16:9).

    .venv/bin/python outils/higgsfield/fonds_hd.py [cle ...]   # sans clé : ceux qui manquent
Sortie : assets/fonds_combat/<cle>.webp (1920 × 1080).
"""
import concurrent.futures as cf
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).parent))
import hf  # noqa: E402

DEST = hf.RACINE / "assets" / "fonds_combat"
MODELE = "meta/muse-image-2.0/text-to-image"

SCENES = {
    # La Hurlante : île volcanique, désert au nord, tropiques au sud, falaises venteuses à l'ouest, port à l'est.
    "MER": "a rocky islet shore battered by turquoise waves, sea foam, distant sails on the horizon",
    "AMBIOSSE": "the outskirts of a humble harbor village of exiles, timber and stone houses with thatched roofs, fishing nets drying, a wooden pier, gentle hills",
    "NORD": "dry northern slopes of a volcanic island swept by hot desert wind, ochre grass, wind-bent shrubs, sand drifting over black rock",
    "SUD": "a lush tropical rainforest on a volcanic island, giant ferns, hanging vines, bioluminescent flowers, light shafts through the canopy",
    "OUEST": "windswept heath and sea cliffs at the western edge of an island, heather and gorse bent by the gale, crashing waves far below",
    "VOLCAN": "the slopes of an active volcano, black basalt, glowing lava rivers, ash drifting, a crimson sky",
    "EST": "the eastern coast of a volcanic island, warm sandy coves, palm-like trees, tide pools, calm morning sea",
    # Sablerive et le désert de Khar-Ashan.
    "SABLERIVE": "the edge of a desert caravan port, sandstone walls, striped awnings, camels resting, the sea glittering behind dunes",
    "DUNES": "endless golden dunes under a blazing sky, wind-carved ripples, a lone dead tree, heat haze",
    "PALMERAIE": "a desert palm grove around irrigation channels, date palms, clay walls, shade and dappled light",
    "DENTS_ROUGES": "jagged red rock spires rising from the desert, deep shadows, mining scaffolds and rope bridges",
    "OUED": "a dry riverbed in the desert, cracked mud, smooth pale stones, acacia trees, distant mesas",
    "NEFRA": "a caravan oasis, a turquoise spring among palms, colorful tents and carpets, sandstone arches",
    "GRAND_ERG": "the immense sea of dunes, towering sand crests, a sandstorm wall far away, bleached bones",
    "ROCS_KHAMSIN": "wind-sculpted rock arches and hoodoos in a desert storm, sand streaming through the air",
    "CITERNES": "an ancient underground cistern, stone columns standing in dark still water, shafts of light from above, carved reliefs",
    "TAL_ASHIR": "the interior of a forgotten desert tomb-temple, sandstone halls, golden glyphs, braziers, drifts of sand",
    # Orvent, le pays du clan des Vents.
    "ORVENT": "a nomad camp of hide tents on windy high plains, banners snapping in the wind, horses grazing",
    "HAUTES_HERBES": "a sea of tall golden grass waving in the wind, scattered standing stones, huge sky with fast clouds",
    "COLLINES_ORVENT": "rolling green hills shaped by wind, lone twisted trees, cairns, sunlight racing over the slopes",
    "LISIERE_ELENWE": "the edge of an ancient elven forest, enormous trunks rising beyond a meadow, mist between the trees",
    # Elenwë, la sylve.
    "ELENWE": "an elven village woven into colossal trees, curved wooden walkways, lanterns, carved roots, soft green light",
    "SYLVE_PROFONDE": "deep primeval forest undergrowth, gigantic mossy roots, glowing mushrooms, thick shadows and drifting spores",
    "CLAIRIERES": "a sunlit clearing in an ancient forest, wildflowers, a ring of white stones, golden motes floating in the light",
    "RACINES": "a vast cavern inside the roots of a colossal tree, roots like cathedral pillars, glowing sap veins, dripping water",
    # Khazdur, la montagne des Nains.
    "KHAZDUR": "the great carved gate of a dwarven mountain city, massive stone statues, forge smoke, rune-lit doors",
    "CONTREFORTS": "rocky foothills of high mountains, pine trees, a mountain stream, ore carts on an old track",
    "PENTES_KHAZDUR": "steep mountain slopes with scree and boulders, cliff paths, eagles circling, snowy peaks above",
    "NEIGES_KHAZDUR": "high snowfields between granite peaks, blowing snow, ice-crusted rocks, pale blue light",
    "MINE_EST": "a dwarven mine gallery, wooden supports, rails, glittering ore veins, lanterns and deep darkness",
    # Azuréa, la cité des Arcanistes.
    "AZUREA": "the approach to a city of arcane mages, white towers with blue domes, floating crystals, marble bridges",
    "LAC_MANA": "a lake of glowing blue mana, luminous mist over the water, crystal formations on the shore, reflections of stars",
    "JARDINS_AZUR": "hanging gardens of an arcane city, terraces of exotic flowers, fountains, floating stepping stones",
    "RUINES_FIL": "ruins of an ancient arcane tower, broken arches threaded with glowing filaments, overgrown marble",
    "VOUTES": "underground arcane vaults, vaulted ceilings with runic circles, shelves of crystals, faint blue glow",
    # Nordhal, le nord glacé.
    "NORDHAL": "a northern warrior village, longhouses with carved dragon prows, snow on the roofs, fjord behind",
    "TOUNDRA": "a flat windswept tundra, low frosted shrubs, lichen-covered rocks, aurora faint in a pale sky",
    "TAIGA": "a snowy taiga forest of dark spruces, deep snow, a frozen creek, soft falling snow",
    "GLACES": "a glacier field with blue ice ridges and crevasses, icicles, cold sunlight",
    "CAVERNE_GIVRE": "an ice cave with translucent blue walls, frozen waterfalls, hanging icicles, light glowing through the ice",
    # Les Sept Mers.
    "SEPTMERS": "a harbor town of sea folk built on stilts, boats and colorful sails, kelp drying on racks",
    "GREVES": "a wide pebble beach at low tide, seaweed, shells, beached driftwood, gulls over the surf",
    "LANDES_SALEES": "salt marsh moors by the sea, glistening salt flats, reeds, grey-green heather, misty horizon",
    "FALAISES_EMBRUNS": "towering sea cliffs drenched in spray, nesting seabirds, a raging sea below, rainbow in the spray",
    # Le Conclave et les marches de la Brèche.
    "CONCLAVE": "a solemn hall of guardians on a high plateau, ancient pillars, banners, braziers and a great stone circle",
    "PLATEAU_CONCLAVE": "a high windy plateau with standing stones and ancient guardian statues, sea of clouds below",
    "CAMP_ECLAIREURS": "a last scout encampment, palisade, campfire, worn tents, grey dead lands beyond",
    "TERRES_GRISES": "grey dead lands drained of color, ashen trees, cracked earth, a faint violet glow on the horizon",
    "FISSURES": "a land torn by glowing violet-black fissures, floating rock fragments, distorted sky",
    "CONFINS_GRIS": "the grey borderlands at the edge of reality, colorless dust, broken ruins dissolving into threads of void",
    "FAILLE_ENVERS": "inside a rift to the Otherworld, inverted rocks floating, a black and violet sky, unraveling threads of light",
    "SEUIL": "the threshold of an ancient sealed gate, carved stone doors, runes pulsing, mist pooling on the steps",
    # Intérieurs.
    "MAISON": "inside a cozy timber house, hearth fire, wooden beams, shelves of jars, woven rugs, warm candlelight",
}
STYLE = ("Background painting for a 2D fantasy RPG battle screen, no characters, no creatures, no people. Wide establishing view, "
         "slightly elevated three-quarter camera, open flat ground across the lower half where combatants will stand, "
         "the most detailed elements kept to the edges and the far distance. Hand-painted painterly style, rich saturated colors, "
         "depth and atmospheric perspective, medieval fantasy world, no text, no frame.")


def faire(cle: str) -> str:
    brut = hf.generer(MODELE, {"prompt": f"Scene: {SCENES[cle]}. {STYLE}", "resolution": "2k", "aspect_ratio": "16:9"},
                      f"fond_{cle.lower()}", plafond=0.05)[0]
    im = Image.open(brut).convert("RGB").resize((1920, 1080), Image.LANCZOS)
    im.save(DEST / f"{cle.lower()}.webp", quality=84, method=6)
    return cle


if __name__ == "__main__":
    DEST.mkdir(parents=True, exist_ok=True)
    cles = [a.upper() for a in sys.argv[1:]] or [k for k in SCENES if not (DEST / f"{k.lower()}.webp").exists()]

    def sur(k):
        try:
            return faire(k)
        except Exception as e:
            return f"{k} ÉCHEC {str(e)[:120]}"
    with cf.ThreadPoolExecutor(8) as ex:
        for r in ex.map(sur, cles):
            print(r, flush=True)
    print(f"dépense totale : {hf.total():.3f} $")
