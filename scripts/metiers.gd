extends RefCounted
## Les métiers de récolte : herboristerie et minage. Un métier s'apprend par une quête (Nadia,
## Dagna) qui donne l'outil ; il monte en rang en pratiquant : apprenti, compagnon, maître.
## L'état vit dans monde.quetes : herbo_rang / herbo_xp, minage_rang / minage_xp.

## [icône et clé, nom, métier, zone, sol, couleur, nombre, rang requis, condition de voisinage]
## voisinage : "" (aucune), "eau" (au bord de l'eau), "roche" (au pied d'une mesa)
const RESSOURCES := [
	["sel", "Fleur de sel", "herbo", "SABLERIVE", "SABLE", Color("f4f0ff"), 10, 1, "eau"],
	["armoise", "Armoise des dunes", "herbo", "DUNES", "SABLE", Color("b8e07a"), 10, 1, ""],
	["trefle", "Trèfle des landes", "herbo", "OUEST", "LANDE", Color("7aff8a"), 9, 1, ""],
	["cuivre", "Cuivre", "minage", "OUED", "TERRE_ARIDE", Color("ff9a4a"), 8, 1, ""],
	["fer", "Minerai de fer", "minage", "DENTS_ROUGES", "TERRE_ARIDE", Color("ff5a4a"), 10, 1, "roche"],
	["arcanium", "Éclat d'arcanium", "minage", "DENTS_ROUGES", "TERRE_ARIDE", Color("b48aff"), 4, 2, "roche"],
	["lotus", "Lotus du lac", "herbo", "NEFRA", "JUNGLE", Color("ff9ad8"), 8, 1, "eau"],
	["sel", "Fleur de sel", "herbo", "GRAND_ERG", "TERRE_ARIDE", Color("fff6e0"), 8, 1, ""],
	["fer", "Minerai de fer", "minage", "ROCS_KHAMSIN", "TERRE_ARIDE", Color("ff6a4a"), 9, 1, "roche"],
	["arcanium", "Éclat d'arcanium", "minage", "ROCS_KHAMSIN", "TERRE_ARIDE", Color("c49aff"), 4, 2, "roche"],
	["sauge", "Sauge-du-vent", "herbo", "COLLINES_ORVENT", "LANDE", Color("c8e8ff"), 9, 1, ""],
	["obsidienne", "Obsidienne", "minage", "VOLCAN", "ROCHE_VOLC", Color("9a7aff"), 7, 1, ""],
	["fougere_argent", "Fougère d'argent", "herbo", "SYLVE_PROFONDE", "JUNGLE", Color("d8f0e8"), 14, 1, ""],
	["lunaire", "Lunaire", "herbo", "CLAIRIERES", "PRAIRIE", Color("e8ecff"), 10, 1, ""],
	["veilleuse", "Veilleuse", "herbo", "SYLVE_PROFONDE", "LANDE", Color("8ad8ff"), 7, 2, "eau"],
	["argent_roche", "Argent-de-roche", "minage", "PENTES_KHAZDUR", "TERRE_ARIDE", Color("e8eef8"), 12, 1, "roche"],
	["fer", "Minerai de fer", "minage", "PENTES_KHAZDUR", "TERRE_ARIDE", Color("ff6a4a"), 8, 1, "roche"],
	["pierre_givre", "Pierre de givre", "minage", "NEIGES_KHAZDUR", "SABLE", Color("a0f0ff"), 8, 2, "roche"],
	["eclat_fil", "Éclat du Fil", "minage", "RUINES_FIL", "TERRE_ARIDE", Color("7ad8ff"), 12, 1, ""],
	["fleur_azur", "Fleur d'azur", "herbo", "JARDINS_AZUR", "PRAIRIE", Color("6aa8ff"), 14, 1, ""],
	["lichen_givre", "Lichen de givre", "herbo", "TOUNDRA", "HERBE_SECHE", Color("c8e8d0"), 14, 1, ""],
	["algue_greve", "Algue des grèves", "herbo", "GREVES", "SABLE", Color("8ab070"), 14, 1, ""],
	["eclat_envers", "Éclat de l'Envers", "minage", "FISSURES", "TERRE_ARIDE", Color("b06aff"), 10, 2, ""],
]
const METIERS := {"herbo": "Herboristerie", "minage": "Minage", "forge": "Forge", "alchimie": "Alchimie", "enchant": "Enchantement"}
const OUTILS := {"herbo": "serpe d'herboriste", "minage": "pioche", "forge": "marteau", "alchimie": "alambic", "enchant": "stylet runique"}
const MAITRES := {"herbo": "Nadia, à la palmeraie de Sablerive", "minage": "Dagna, aux Dents Rouges de Sablerive",
	"forge": "Kadir, quand il aura sa forge", "alchimie": "Ilyas, quand il aura des fioles",
	"enchant": "Cassien, à la Tour d'Azur"}
## Les métiers dont le rang maître ne vient pas de la pratique seule : il faut l'épreuve d'un maître.
const MAITRISE := {"herbo": "Talwë, à Elenwë", "minage": "Brann, à Khazdur", "alchimie": "Mirelle, à Azuréa"}

## Les recettes de chaque atelier : [produit (clé du sac), nom, quantité, ingrédients, rang requis, note]
const RECETTES := {
	"forge": [
		["sac_fiole", "Fioles de verre", 3, {"sac_obsidienne": 1, "sac_sel": 1}, 1,
			"Le verre noir du volcan, refondu avec le sel de la grève : il en sort clair."],
		["sac_lingot_cuivre", "Lingot de cuivre", 1, {"sac_cuivre": 2}, 1, "Pour les boucles, les clous, les gardes."],
		["sac_lingot_fer", "Lingot de fer", 1, {"sac_fer": 2}, 1, "Le fer des Dents Rouges : la base des lames et des armures."],
		["sac_lingot_arcanium", "Lingot d'arcanium", 1, {"sac_arcanium": 1, "sac_lingot_fer": 1}, 2,
			"De la magie figée prise dans le fer. Seul un compagnon sait la tenir au feu."],
		["sac_lingot_argent", "Lingot d'argent-de-roche", 1, {"sac_argent_roche": 2}, 1,
			"L'argent des pentes de Khazdur : il ne rouille pas, il ne ternit pas, il chante sous le marteau."],
	],
	"alchimie": [
		["potions", "Potion de soin", 1, {"sac_fiole": 1, "sac_armoise": 1}, 1, "L'armoise des dunes, infusée et filtrée."],
		["sac_the", "Thé du désert", 2, {"sac_armoise": 1, "sac_sel": 1}, 1,
			"La recette de Fadil, apprise au feu du relais : soigne un peu et allonge le pas dans le sable. Deux verres.", "the_appris"],
		["sac_onguent", "Onguent de veille", 1, {"sac_pollen": 2, "sac_armoise": 1}, 1,
			"Le secret de Nadia : le pollen des fleurs-lucioles, broyé dans l'armoise. La nuit s'éclaircit autour de toi.", "onguent_appris"],
		["sac_p_trefle", "Onguent de trèfle", 2, {"sac_fiole": 1, "sac_trefle": 2}, 1, "Le trèfle des landes de La Hurlante : deux doses."],
		["sac_p_palme", "Élixir de palme", 2, {"sac_fiole": 1, "sac_palme": 1}, 1, "La palme d'aube, cueillie au lever du soleil : deux doses."],
		["sac_p_cendre", "Baume de cendre", 2, {"sac_fiole": 1, "sac_perle_cendre": 1}, 1, "Une perle de cendre, pilée dans l'huile : deux doses. (Rare)"],
		["sac_p_ambre", "Élixir d'ambre", 2, {"sac_fiole": 1, "sac_ambre_dune": 1}, 2, "L'ambre des dunes, fondu au bain-marie : deux doses. (Rare, rang compagnon)"],
		["sac_p_remede", "Remède des dunes", 3, {"sac_fiole": 1, "sac_racine": 1, "sac_sel": 1}, 2,
			"Le remède d'Ilyas contre la fièvre des dunes. Trois doses ; rang compagnon."],
		["sac_p_lotus", "Eau de lotus", 2, {"sac_fiole": 1, "sac_lotus": 2}, 2,
			"Le lotus du lac de Néfra, qui ne fane qu'au soleil : deux doses ; rang compagnon."],
		["sac_p_fougere", "Baume de fougère", 2, {"sac_fiole": 1, "sac_fougere_argent": 2}, 1,
			"La fougère d'argent de la Sylve, pilée à froid : deux doses."],
		["sac_p_lune", "Philtre de lune", 2, {"sac_fiole": 1, "sac_lunaire": 2, "sac_sauge": 1}, 2,
			"La recette de Talwë : la lunaire des clairières et la sauge des Steppes. Deux doses ; rang compagnon."],
		["sac_p_veilleuse", "Larme de veilleuse", 2, {"sac_fiole": 1, "sac_veilleuse": 1, "sac_lotus": 1}, 3,
			"La veilleuse luit encore dans la fiole. Deux doses ; rang maître."],
		["sac_p_lichen", "Infusion de lichen", 2, {"sac_fiole": 1, "sac_lichen_givre": 2}, 1,
			"La recette d'Ylva : le lichen de la toundra, infusé longtemps. Deux doses qui réchauffent."],
		["sac_p_algue", "Bouillon d'algue", 2, {"sac_fiole": 1, "sac_algue_greve": 2}, 1,
			"La recette d'Annaig : l'algue des grèves, bouillie avec un peu de sel. Deux doses qui sentent la marée."],
		["sac_encre_runique", "Encre runique", 2, {"sac_fiole": 1, "sac_fleur_azur": 2, "sac_eclat_fil": 1}, 2,
			"La fleur d'azur broyée avec un éclat du Fil : l'encre des enchanteurs. Rang compagnon."],
		["sac_p_ilyas", "Élixir d'Ilyas", 2, {"sac_fiole": 1, "sac_racine": 1, "sac_trefle": 1}, 2,
			"Le remède de la caravane, appris d'Ilyas : deux doses qui soignent toute l'équipe.", "sig_elixir_ilyas"],
		["sac_p_azur", "Élixir d'azur", 2, {"sac_fiole": 1, "sac_fleur_azur": 2, "sac_veilleuse": 1}, 3,
			"La recette de Mirelle : deux doses dans une seule fiole, mais d'une lueur si dense qu'elles soignent toute l'équipe. Rang maître."],
		["sac_p_grand_lotus", "Grande eau de lotus", 1, {"sac_fiole": 1, "sac_lotus": 4, "sac_veilleuse": 2, "sac_perle_cendre": 2, "sac_ambre_dune": 1}, 3,
			"Quatre lotus réduits à une seule dose, liés par la perle de cendre et l'ambre : rend les trois quarts des PV. Épique ; rang maître."],
		["sac_p_braise", "Élixir de braise-vive", 1, {"sac_fiole": 1, "sac_lotus": 4, "sac_veilleuse": 2, "sac_ecaille": 2, "sac_eclat_fil": 1, "sac_coeur_braise": 1}, 3,
			"Un cœur de braise qui bat dans la fiole : la créature se relève entière, tous ses PV rendus, guérie de tout. Une dose ; épique ; rang maître."],
		["sac_p_orage", "Rosée d'orage", 2, {"sac_fiole": 1, "sac_fleur_azur": 3, "sac_veilleuse": 2, "sac_perle_cendre": 1, "sac_verre_foudre": 1}, 3,
			"Le verre de foudre fondu dans la rosée d'azur : deux doses qui rendent plus de la moitié des PV à toute l'équipe. Épique ; rang maître."],
	],
	# Les pièces à enchanter sont listées par l'atelier lui-même (celles du paquetage).
	"enchant": [],
}
const ATELIERS := {"forge": "La forge de Kadir", "alchimie": "L'alambic d'Ilyas", "enchant": "La table runique de la Tour d'Azur"}
const RANGS := ["", "apprenti", "compagnon", "maître"]
const SEUILS := [0, 0, 15, 40]   # récoltes pour atteindre chaque rang
const REPOUSSE := 150.0


static func rang(etat: Dictionary, metier: String) -> int:
	return int(etat.get(metier + "_rang", 0))


## Compte une récolte ; renvoie le nouveau rang s'il vient d'être atteint, sinon 0.
static func pratiquer(etat: Dictionary, metier: String) -> int:
	var xp := int(etat.get(metier + "_xp", 0)) + 1
	etat[metier + "_xp"] = xp
	var r := rang(etat, metier)
	var plafond := 2 if MAITRISE.has(metier) else 3
	if r >= 1 and r < plafond and xp >= SEUILS[r + 1]:
		etat[metier + "_rang"] = r + 1
		return r + 1
	return 0


## Combien d'unités une récolte donne : une, plus une de temps en temps au rang compagnon, toujours au rang maître.
static func quantite(etat: Dictionary, metier: String, hasard: float) -> int:
	match rang(etat, metier):
		3: return 2
		2: return 2 if hasard < 0.3 else 1
	return 1


static func texte(etat: Dictionary, metier: String) -> String:
	var r := rang(etat, metier)
	if r == 0:
		return "%s : pas encore appris (%s)." % [METIERS[metier], MAITRES[metier]]
	var xp := int(etat.get(metier + "_xp", 0))
	if r >= 3:
		return "%s : maître (%d récoltes)." % [METIERS[metier], xp]
	if r == 2 and xp >= SEUILS[3] and MAITRISE.has(metier):
		return "%s : compagnon, prêt pour le rang maître (%s)." % [METIERS[metier], MAITRISE[metier]]
	return "%s : %s (%d/%d vers %s)." % [METIERS[metier], RANGS[r], xp, SEUILS[r + 1], RANGS[r + 1]]
