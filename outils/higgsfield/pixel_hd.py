"""Le décor en pixel art « LPC enrichi » (style choisi par l'auteur le 2026-12-24) : sols et objets de la carte.

Chaque image est dessinée par Muse Image 2.0 (édition) d'après la maquette de style retenue, pour que tout
partage la même main : pixels nets, lumière chaude venue du haut à gauche, ombres douces, petits détails.

    .venv/bin/python outils/higgsfield/pixel_hd.py [cle ...]   # sans clé : ceux qui manquent
Sortie : assets/pixel/<cle>.webp (sols raccordables 1024 px ; objets détourés, 512 px au plus).
scripts/ile.gd les ramène à la grille du monde (1 pixel d'image pour 1 pixel du jeu) quand Pixel.ACTIF.
"""
import concurrent.futures as cf
import sys
from pathlib import Path

from PIL import Image, ImageEnhance

sys.path.insert(0, str(Path(__file__).parent))
import hf  # noqa: E402
from detourer import detourer  # noqa: E402
from sols_hd import SOLS, raccorder  # noqa: E402

DEST = hf.RACINE / "assets" / "pixel"
EDITION = "meta/muse-image-2.0/edit"
REFERENCE = hf.SORTIE / "style_p2_enrichi.png"     # la maquette retenue par l'auteur (sources/hf, non versionné)

MAIN = ("Use ONLY the pixel art style of the reference image (same pixel size, palette, warm sunlight from the upper left, "
        "soft shading, crisp pixels, no blur, no anti-aliasing); do not copy its scene. ")
SOL = ("Draw a seamless flat ground texture that fills the whole square edge to edge, seen straight from above, "
       "evenly lit, no objects, no horizon, no shadow of anything, no text: ")
OBJET = ("Draw one single isolated map object for the same top-down three-quarter RPG overworld, whole object visible and centered, "
         "isolated on a perfectly flat solid pure green background (#00FF00), no text, no border: ")

# Ambiosse, port des Exilés : chaque bâtiment porte son propre appui (assise de pierre, marche, plates-bandes),
# pour qu'il tienne au sol sans ombre ovale (retour de l'auteur). La porte au milieu du bas, où le jeu fait entrer.
APPUI = ("standing on its own small patch of packed earth and gravel that shows its footprint, a stone foundation course, "
         "a doorstep, a soft contact shadow on the earth right under the walls")
OBJETS = {
    "maison_1": f"a small square cottage of grey fieldstone and dark timber with a thick golden thatched roof and a stone chimney, front facade facing the viewer, one wooden door exactly in the bottom middle, a small lit window on each side, a flower bed and a barrel by the wall, {APPUI}",
    "maison_2": f"a small square fisherman's cottage of whitewashed stone with a blue slate roof, front facade facing the viewer, one blue wooden door exactly in the bottom middle, a small window on each side, a fishing net and a crate by the wall, {APPUI}",
    "maison_3": f"a small square timber-framed cottage with ochre plaster walls and a mossy thatched roof, front facade facing the viewer, one wooden door exactly in the bottom middle, a small window on each side, a lantern by the door and a little herb garden, {APPUI}",
    "halle_1": f"a long communal hall of heavy timber and stone with a wide steep thatched roof, front facade facing the viewer, a large double wooden door exactly in the bottom middle, two windows on each side, carved banners above the door, {APPUI}",
    "arbre_1": "a broad leafy tree with a round dense canopy of green leaves, short sturdy brown trunk, roots touching the ground, a small soft shadow under it",
    "arbre_2": "a lush tropical broadleaf tree, wide rounded crown with lighter green highlights and a few hanging vines, short trunk, a small soft shadow under it",
    "sapin_1": "a tall green conifer tree, layered drooping branches forming a cone, short trunk, a small soft shadow under it",
    "sapin_2": "a windswept pine tree, blue-green needles in tiered clumps, slightly leaning cone, short trunk, a small soft shadow under it",
    "rocher_1": "a low rounded grey boulder with patches of green moss and a few grass tufts at its base",
    "rocher_2": "a cluster of two dark volcanic basalt stones with a little lichen and grass tufts at their base",
    "buisson_1": "a small round compact shrub of olive-green leaves",
    "tonneau_1": "a single upright wooden barrel with iron hoops",
    # Ressac, le dragon paria de la Côte des Sept Mers : chassé par la Matriarche, il regarde la mer sur son rocher.
    "dragon_paria": ("a lone weary sea dragon sitting on a dark cliff-top boulder, seen in three-quarter view and turned to the left "
                     "toward the sea, long neck slightly lowered, deep teal and sea-green scales with a pale belly, "
                     "folded ragged bat-like wings, a crest of worn ivory horns, one golden eye, tail curled around the rock, "
                     "a few dry tufts of sea grass at the foot of the boulder, no water, no foam, proud but tired"),
}

# Les régions de l'Illgarde (scripts/ile.gd, style_region et px_nom) : le sol ou l'objet préfixé du style de la région
# (desert_, pierre_, nord_, azur_, sylve_, steppe_) ou de son nom (marches_, conclave_) remplace le commun.
SOLS.update({
    # Sablerive et Néfra, le Grand Désert de Khar-Ashan
    "desert_roche": "red-orange desert sandstone rock ground, wind-worn slabs, cracks, a little red sand",
    "desert_herbe_seche": "sparse dry desert scrub, pale yellow grass tufts on hot sand",
    # Les Monts Khazdur, les montagnes des Nains
    "pierre_sable": "fresh mountain snow, soft white with pale blue shadows, a few small grey stones poking through",
    "pierre_chemin": "a grey gravel mountain road, crushed stone, small pebbles",
    "pierre_pave": "dwarven grey granite paving slabs, square cut stones, tight joints",
    "pierre_terre_aride": "grey stony mountain earth, scree and gravel",
    "pierre_herbe_seche": "short alpine grass, cool green, small stones and tiny white flowers",
    "pierre_lande": "high mountain heath, low dark green shrubs and grey moss",
    # Le Nordhal, la toundra et la taïga
    "nord_sable": "deep fresh snow, soft white with pale blue shadows, faint wind ripples",
    "nord_lande": "dark tundra moss and lichen, muted green and rust, patches of snow",
    "nord_jungle": "dark taiga forest floor, fallen pine needles, moss, thin patches of snow",
    "nord_herbe_seche": "pale frosted tundra grass, short and sparse, light frost",
    "nord_chemin": "a packed snowy footpath, trampled snow over brown earth",
    "nord_terre_aride": "frozen dark earth, hard frost, small icy stones",
    "glace": "a frozen lake surface, smooth pale blue ice with white cracks and frost",
    # Azuréa et le Conclave
    "dalles_azur": "white marble flagstones with thin glowing blue rune lines in the joints",
    "conclave_pave": "warm golden sandstone flagstones, large square slabs, worn and ancient",
    # Les Steppes d'Orvent, la mer d'herbe des centaures
    "orvent_herbe_seche": "tall golden steppe grass, warm yellow and light green blades bent by the wind",
    "orvent_roche": "weathered grey steppe rock ground with lichen, gravel and a few grass tufts",
    # Les marches de la Brèche, là où la terre devient grise
    "marches_terre_aride": "grey ashen corrupted earth with faint purple veins, dead and cracked",
    "marches_herbe_seche": "grey withered dead grass, colorless tufts",
    "marches_lande": "grey dead heathland, withered shrubs, ash",
    "marches_chemin": "a grey ashen dirt path, dusty, small dark stones",
})
SOLS.update({
    # La traversée vers le Nordhal, sur le dos de Ressac (scripts/vol.gd)
    "vol_mer": "deep cold open sea water, dark blue and slate teal, small even wave ripples, a few thin white foam lines, no sand, no shore",
    "vol_falaise": "the rugged top of a dark slate sea cliff, cracked grey-blue rock slabs, lichen, a few tufts of short wind-burnt grass",
})
APPUI_SABLE = APPUI.replace("packed earth and gravel", "packed sand and stones")
APPUI_NEIGE = APPUI.replace("packed earth and gravel", "trampled snow and frozen earth")
OBJETS.update({
    "desert_arbre_1": "a tall date palm tree, slender curved trunk, a crown of long green fronds, a small soft shadow under it",
    "desert_arbre_2": "a pair of short desert palms with fan-shaped fronds, sandy base, a small soft shadow under them",
    "desert_buisson_1": "a small thorny desert shrub, dry grey-green twigs",
    "desert_maison_1": f"a small square desert house of sun-baked ochre adobe with a flat roof and a low parapet, front facade facing the viewer, one wooden door exactly in the bottom middle under a striped cloth awning, small square windows, clay jars by the wall, {APPUI_SABLE}",
    "desert_maison_2": f"a small desert house of pale sand-colored mud brick with a small dome on the flat roof, front facade facing the viewer, one arched wooden door exactly in the bottom middle, a carpet hanging by the door, {APPUI_SABLE}",
    "desert_maison_3": f"a small two-level desert house of reddish adobe with a roof terrace and wooden beams sticking out, front facade facing the viewer, one wooden door exactly in the bottom middle, a potted palm by the wall, {APPUI_SABLE}",
    "desert_halle_1": f"a long desert caravan hall of ochre adobe with a flat roof, a row of arches and a central dome, front facade facing the viewer, a large double wooden door exactly in the bottom middle, colorful banners, {APPUI_SABLE}",
    "pierre_maison_1": f"a small sturdy dwarven house of heavy grey granite blocks with a slate roof and a round stone chimney, front facade facing the viewer, one thick iron-banded door exactly in the bottom middle, small deep windows, {APPUI}",
    "pierre_maison_2": f"a small dwarven stone house built into a rock outcrop, carved stone lintel, front facade facing the viewer, one round-topped iron-banded door exactly in the bottom middle, a lantern and an anvil by the wall, {APPUI}",
    "pierre_maison_3": f"a small dwarven house of dark basalt blocks with a steep slate roof covered in a little snow, front facade facing the viewer, one heavy door exactly in the bottom middle, runes carved above the door, {APPUI}",
    "pierre_halle_1": f"a long dwarven hall of massive grey stone with a steep slate roof, front facade facing the viewer, a large double iron door exactly in the bottom middle, carved stone pillars and runes, {APPUI}",
    "nord_arbre_1": "a snowy birch tree, white trunk with black marks, sparse branches with a few golden leaves and snow, a small soft shadow under it",
    "nord_arbre_2": "a bare winter oak covered with snow, gnarled branches, a small soft shadow under it",
    "nord_sapin_1": "a tall dark green spruce covered with heavy snow on its branches, a small soft shadow under it",
    "nord_sapin_2": "a dark pine with snow on its tiered branches, slightly leaning, a small soft shadow under it",
    "nord_maison_1": f"a small Nordic timber house of dark logs with a steep wooden shingle roof covered in snow, carved dragon-head gable ends, front facade facing the viewer, one wooden door exactly in the bottom middle, a stack of firewood by the wall, {APPUI_NEIGE}",
    "nord_maison_2": f"a small Nordic log cabin with a turf roof dusted with snow, front facade facing the viewer, one wooden door exactly in the bottom middle, a round shield hanging by the door, {APPUI_NEIGE}",
    "nord_maison_3": f"a small Nordic timber house with a steep snowy roof and a smoking chimney, front facade facing the viewer, one wooden door exactly in the bottom middle, furs drying on a rack, {APPUI_NEIGE}",
    "nord_halle_1": f"a long Nordic mead hall of dark timber with a steep snowy roof, crossed dragon heads on the gables, front facade facing the viewer, a large double wooden door exactly in the bottom middle, round shields along the wall, {APPUI_NEIGE}",
    "azur_maison_1": f"a small arcanist house of white stone with a blue tiled conical roof and a small glowing blue crystal on top, front facade facing the viewer, one blue door exactly in the bottom middle, arched windows with soft blue light, {APPUI}",
    "azur_maison_2": f"a small white marble house with a blue dome, silver trim and rune carvings, front facade facing the viewer, one arched door exactly in the bottom middle, potted blue flowers, {APPUI}",
    "azur_maison_3": f"a small slender arcanist tower-house of pale stone with a pointed blue roof, front facade facing the viewer, one door exactly in the bottom middle, a floating glowing orb by the door, {APPUI}",
    "azur_halle_1": f"a long arcane academy hall of white marble with blue roofs and slender spires, front facade facing the viewer, a large double door exactly in the bottom middle, glowing blue runes and crystals, {APPUI}",
    "sylve_arbre_1": "an ancient elven tree with a silvery trunk and a vast round crown of luminous green leaves, roots over the ground, a small soft shadow under it",
    "sylve_arbre_2": "a tall old forest tree with a mossy trunk and a dense dark green crown with a few golden leaves, a small soft shadow under it",
    "sylve_buisson_1": "a lush clump of green ferns",
    "sylve_maison_1": f"a small elven house of pale curved wood with a leafy living roof and flowing organic shapes, front facade facing the viewer, one arched door exactly in the bottom middle, hanging lanterns and vines, {APPUI}",
    "sylve_maison_2": f"a small elven house built around the base of a large tree trunk, curved wooden walls, front facade facing the viewer, one round door exactly in the bottom middle, glowing mushrooms by the wall, {APPUI}",
    "sylve_maison_3": f"a small elven pavilion of white wood with a leaf-shaped green roof, front facade facing the viewer, one door exactly in the bottom middle, flowers and climbing ivy, {APPUI}",
    "sylve_halle_1": f"a long elven hall of pale wood with sweeping leaf-shaped roofs and carved columns like tree trunks, front facade facing the viewer, a large double door exactly in the bottom middle, vines and soft lanterns, {APPUI}",
    "steppe_buisson_1": "a clump of tall golden steppe grass swaying",
    "steppe_maison_1": f"a large round nomad tent of hides and felt stretched on wooden poles, painted wind symbols, front facing the viewer, the entrance flap exactly in the bottom middle, {APPUI}",
    "steppe_maison_2": f"a tall conical hide tent with long poles crossing at the top, feathers and painted horse motifs, front facing the viewer, the entrance flap exactly in the bottom middle, {APPUI}",
    "steppe_maison_3": f"a round felt yurt with a domed roof and colored bands, front facing the viewer, a wooden door exactly in the bottom middle, a spear rack by the side, {APPUI}",
    "steppe_halle_1": f"a very large long nomad clan tent of hides on many tall poles, banners with wind symbols, front facing the viewer, a wide entrance exactly in the bottom middle, {APPUI}",
    # Les buissons propres à une région (scripts/<région>.gd, var buisson)
    "nordhal_givre": "a small frosted shrub covered in white hoarfrost and ice crystals",
    "azurea_fleurs": "a small clump of glowing azure-blue flowers",
    "breche_ronce": "a tangle of grey thorny brambles with dark purple thorns",
    "houle_oyat": "a clump of pale green marram dune grass bent by the wind",
})


# Retouches après génération : [luminosité, saturation]. La prairie sortait trop jaune à côté de la maquette.
RETOUCHES = {"prairie": [0.88, 0.82], "nord_sable": [1.04, 0.6, 0.55], "pierre_sable": [1.04, 0.6, 0.55],
             "dalles_azur": [0.95, 0.7, 0.7]}   # neige et dalles : le contraste en moins, sinon le motif crie


def retoucher(im: Image.Image, r: list) -> Image.Image:
    """[luminosité, saturation, contraste (facultatif)]."""
    im = ImageEnhance.Color(ImageEnhance.Brightness(im).enhance(r[0])).enhance(r[1])
    return ImageEnhance.Contrast(im).enhance(r[2]) if len(r) > 2 else im


def faire(cle: str, url: str) -> str:
    if cle in SOLS:
        brut = hf.generer(EDITION, {"prompt": MAIN + SOL + SOLS[cle] + ", in pixel art.", "image_urls": [url],
                                    "resolution": "2k", "aspect_ratio": "1:1"}, f"pixel_sol_{cle}", plafond=0.05)[0]
        im = raccorder(Image.open(brut))
        if cle in RETOUCHES:
            im = retoucher(im, RETOUCHES[cle])
        im.save(DEST / f"{cle}.webp", quality=90, method=6)
    else:
        brut = hf.generer(EDITION, {"prompt": MAIN + OBJET + OBJETS[cle] + ".", "image_urls": [url],
                                    "resolution": "2k", "aspect_ratio": "1:1"}, f"pixel_{cle}", plafond=0.05)[0]
        detourer(str(brut), str(DEST / f"{cle}.webp"))
    return f"{cle} ok"


def main() -> None:
    DEST.mkdir(parents=True, exist_ok=True)
    tout = list(SOLS) + list(OBJETS)
    if "--retoucher" in sys.argv:     # réappliquer raccord et retouches aux sols déjà générés, sans rien racheter
        for cle in SOLS:
            src = next(iter(sorted(hf.SORTIE.glob(f"pixel_sol_{cle}.*"))), None)
            if src:
                im = raccorder(Image.open(src))
                if cle in RETOUCHES:
                    im = retoucher(im, RETOUCHES[cle])
                im.save(DEST / f"{cle}.webp", quality=90, method=6)
        return
    cles = sys.argv[1:] or [k for k in tout if not (DEST / f"{k}.webp").exists()]
    url = hf.televerser(REFERENCE)

    def sur(k):
        try:
            return faire(k, url)
        except Exception as e:  # noqa: BLE001
            return f"{k} ÉCHEC {str(e)[:120]}"

    with cf.ThreadPoolExecutor(4) as ex:
        for r in ex.map(sur, cles):
            print(r)
    print(f"dépense totale : {hf.total():.3f} $")


if __name__ == "__main__":
    main()
