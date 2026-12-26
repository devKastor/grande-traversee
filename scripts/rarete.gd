extends RefCounted
## La rareté des objets : cinq degrés, une couleur chacun (le bord de la case dans le sac, l'infobulle).
## Le butin des créatures vaincues se tire au sort selon ces degrés ; les gardiens défaits et les coffres
## des donjons tirent mieux (bonus). Les objets rares servent aux métiers et se vendent cher, mais aucune
## quête ne les exige : la chance aide, elle ne bloque jamais.

## [id, nom, couleur, chance]
const DEGRES := [
	["commun", "Commun", Color("c4c4c4"), 0.70],
	["peu_commun", "Normal", Color("7fd17a"), 0.22],
	["rare", "Rare", Color("5aa8ff"), 0.06],
	["epique", "Épique", Color("c27aff"), 0.018],
	["legendaire", "Légendaire", Color("ffa33a"), 0.002],
]
const PRIX := [2, 5, 15, 40, 120]    # prix de vente par degré

## Le degré de chaque objet du sac qui n'est pas commun.
const OBJETS := {
	"sac_lingot_cuivre": 1, "sac_lingot_fer": 1, "sac_pollen": 1, "sac_laine": 1, "sac_indigo": 1, "sac_ecaille": 2,
	"sac_plume_hurlevent": 1, "sac_dent_scorbrase": 1,
	"sac_arcanium": 2, "sac_eclat_fil": 2, "sac_encre_runique": 2, "sac_lingot_arcanium": 2, "sac_lingot_argent": 2,
	"sac_perle_cendre": 2, "sac_ambre_dune": 2,
	"sac_eclat_envers": 3, "sac_coeur_braise": 3, "sac_verre_foudre": 3,
	"sac_eclat_etoile": 4,
	"sac_p_grand_lotus": 3, "sac_p_braise": 3, "sac_p_orage": 3,
}

## Ce qu'une créature vaincue peut laisser, par région et par degré (vide : rien de ce degré-là ici).
const BUTIN := {
	"hurlante": [["sac_branche", "sac_mousse"], ["sac_plume_hurlevent"], ["sac_perle_cendre"], ["sac_coeur_braise"], ["sac_eclat_etoile"]],
	"sablerive": [["sac_armoise", "sac_sel"], ["sac_dent_scorbrase"], ["sac_ambre_dune"], ["sac_verre_foudre"], ["sac_eclat_etoile"]],
	"nefra": [["sac_sel"], ["sac_dent_scorbrase"], ["sac_ambre_dune"], ["sac_verre_foudre"], ["sac_eclat_etoile"]],
}
const BUTIN_AILLEURS := [[], [], [], [], ["sac_eclat_etoile"]]    # partout ailleurs : rien que l'étoile, très rarement
const CHANCE_BUTIN := 0.25        # une créature sur quatre laisse quelque chose
const BONUS_GARDIEN := 3.0        # un gardien défait par la Brèche : les degrés rares, trois fois plus
const BONUS_COFFRE := 6.0         # un coffre de donjon


static func degre(cle: String) -> int:
	return int(OBJETS.get(cle, 0))


static func nom(cle: String) -> String:
	return DEGRES[degre(cle)][1]


static func couleur(cle: String) -> Color:
	return DEGRES[degre(cle)][2]


static func prix(cle: String) -> int:
	return PRIX[degre(cle)]


## Tire un degré : chaque degré au-delà du commun voit sa chance multipliée par le bonus.
static func tirer(bonus := 1.0, alea := -1.0) -> int:
	var poids: Array = []
	var total := 0.0
	for k in DEGRES.size():
		var w: float = float(DEGRES[k][3]) * (1.0 if k == 0 else bonus)
		poids.append(w)
		total += w
	var r := (randf() if alea < 0.0 else alea) * total
	for k in poids.size():
		r -= float(poids[k])
		if r <= 0.0:
			return k
	return 0


## L'objet laissé : le degré tiré, ou le plus proche en dessous qui existe dans cette région.
## La curiosité d'une nuit chez Yara : peu commune (5 sur 10), rare (4 sur 10) ou épique (1 sur 10),
## tirée de la table de la région. Renvoie [clé, degré].
static func curiosite(region: String, alea: float) -> Array:
	var d := 1 if alea < 0.5 else (2 if alea < 0.9 else 3)
	return [objet(region, d), d]


static func objet(region: String, d: int) -> String:
	var table: Array = BUTIN.get(region, BUTIN_AILLEURS)
	for k in range(d, -1, -1):
		var l: Array = table[k]
		if not l.is_empty():
			return l[randi() % l.size()]
	return ""
