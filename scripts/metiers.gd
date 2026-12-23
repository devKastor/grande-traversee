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
	["fer", "Fer des Dents Rouges", "minage", "DENTS_ROUGES", "TERRE_ARIDE", Color("ff5a4a"), 10, 1, "roche"],
	["arcanium", "Éclat d'arcanium", "minage", "DENTS_ROUGES", "TERRE_ARIDE", Color("b48aff"), 4, 2, "roche"],
	["obsidienne", "Obsidienne", "minage", "VOLCAN", "ROCHE_VOLC", Color("9a7aff"), 7, 1, ""],
]
const METIERS := {"herbo": "Herboristerie", "minage": "Minage"}
const OUTILS := {"herbo": "serpe d'herboriste", "minage": "pioche"}
const MAITRES := {"herbo": "Nadia, à la palmeraie de Sablerive", "minage": "Dagna, aux Dents Rouges de Sablerive"}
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
	if r >= 1 and r < 3 and xp >= SEUILS[r + 1]:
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
	return "%s : %s (%d/%d vers %s)." % [METIERS[metier], RANGS[r], xp, SEUILS[r + 1], RANGS[r + 1]]
