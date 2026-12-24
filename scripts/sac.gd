extends RefCounted
## Le sac : des places limitées, 5 objets par place. Les quantités vivent dans l'état des quêtes
## (sauvegardé) : « potions », « sac_branche », « sac_mousse ». On achète des places à la Halle.

const PAR_PLACE := 5
const PLACES_DEPART := 6
const PLACES_MAX := 36    # six rangées ; le prix grimpe vite (prix_place) pour garder un défi
## [clé dans l'état, nom, icône]
const OBJETS := [["potions", "Potion de soin", "potion"], ["sac_branche", "Branche de lande", "branche"],
	["sac_mousse", "Mousse lumineuse", "mousse"], ["sac_palme", "Palme d'aube", "palme"],
	["sac_racine", "Racine-de-mirage", "racine"], ["sac_argile", "Argile de l'oued", "argile"],
	["sac_epices", "Paquet d'épices", "epices"], ["sac_gourde", "Gourde de Nour", "fiole"], ["sac_sel", "Fleur de sel", "sel"],
	["sac_armoise", "Armoise des dunes", "armoise"], ["sac_trefle", "Trèfle des landes", "trefle"], ["sac_lotus", "Lotus du lac", "lotus"], ["sac_ecaille", "Écaille de Khamsin", "ecaille"], ["sac_sauge", "Sauge-du-vent", "sauge"], ["sac_fougere_argent", "Fougère d'argent", "fougere_argent"], ["sac_lunaire", "Lunaire", "lunaire"], ["sac_veilleuse", "Veilleuse", "veilleuse"], ["sac_argent_roche", "Argent-de-roche", "argent_roche"], ["sac_pierre_givre", "Pierre de givre", "pierre_givre"], ["sac_feuille", "Feuille scellée de la Sylve", "feuille"],
	["sac_cuivre", "Cuivre", "cuivre"], ["sac_fer", "Minerai de fer", "fer"],
	["sac_arcanium", "Éclat d'arcanium", "arcanium"], ["sac_obsidienne", "Obsidienne", "obsidienne"],
	["sac_fiole", "Fiole de verre", "fiole"], ["sac_lingot_cuivre", "Lingot de cuivre", "lingot_cuivre"],
	["sac_lingot_fer", "Lingot de fer", "lingot_fer"], ["sac_lingot_arcanium", "Lingot d'arcanium", "lingot_arcanium"],
	["sac_lingot_argent", "Lingot d'argent-de-roche", "lingot_argent"],
	["sac_eclat_fil", "Éclat du Fil", "eclat_fil"], ["sac_fleur_azur", "Fleur d'azur", "fleur_azur"],
	["sac_encre_runique", "Encre runique", "encre_runique"], ["sac_lichen_givre", "Lichen de givre", "lichen_givre"], ["sac_algue_greve", "Algue des grèves", "algue_greve"], ["sac_eclat_envers", "Éclat de l'Envers", "eclat_envers"]]


## Ce qu'un marchand donne pour une unité ; 0 : objet de quête, il ne se vend pas.
const QUETE := ["sac_epices", "sac_gourde", "sac_feuille"]
const PRECIEUX := ["sac_ecaille", "sac_arcanium", "sac_eclat_fil", "sac_eclat_envers", "sac_encre_runique", "sac_lingot_arcanium", "sac_lingot_argent"]
static func valeur(cle: String) -> int:
	if cle in QUETE:
		return 0
	if cle == "potions":
		return 5
	if cle in PRECIEUX:
		return 12
	if cle.begins_with("sac_lingot") or cle == "sac_fiole":
		return 6
	return 2


static func places(etat: Dictionary) -> int:
	return int(etat.get("sac_places", PLACES_DEPART))


static func utilisees(etat: Dictionary) -> int:
	var n := 0
	for o in OBJETS:
		n += ceili(int(etat.get(o[0], 0)) / float(PAR_PLACE))
	return n


## Vrai si on peut ajouter un objet de cette sorte sans dépasser les places.
static func peut_ajouter(etat: Dictionary, cle: String) -> bool:
	var q := int(etat.get(cle, 0))
	if q % PAR_PLACE != 0:
		return true
	return utilisees(etat) < places(etat)


## Exponentiel : 30 pièces la 7e place, puis +22 % à chaque place (environ 220 la 17e, 1 600 la 27e, 9 500 la 36e).
static func prix_place(etat: Dictionary) -> int:
	var p := 30.0 * pow(1.22, places(etat) - PLACES_DEPART)
	return int(round(p / 5.0)) * 5
