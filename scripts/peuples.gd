extends RefCounted
## La réputation auprès des peuples de l'Illgarde, et les alliés qu'elle donne.
## Elle monte en servant un peuple : ses commandes, les quêtes de ses maîtres, les bêtes d'exception chassées sur ses terres.
## À « allié », un de ses champions vient une fois par combat : il frappe (sans jamais achever) ou il soigne l'équipe.
## L'état vit dans monde.quetes : « rep_<peuple> » (0 à 100). Les alliés choisis sont provisoires : l'auteur ajustera.

## peuple -> [nom, allié, rôle de l'allié, renfort (frappe | soin), régions]
const PEUPLES := {
	"exiles": ["Les Exilés", "Ysolde", "la guérisseuse d'Ambiosse", "soin", ["hurlante"]],
	"marcheurs": ["Les Marcheurs des sables", "Hamid", "le chef de caravane", "frappe", ["sablerive", "nefra"]],
	"centaures": ["Le clan des Vents", "Korrun", "le maître chasseur", "frappe", ["orvent"]],
	"nains": ["Les Nains de Khazdur", "Brann", "le maître mineur", "frappe", ["khazdur"]],
	"arcanistes": ["Les Arcanistes d'Azuréa", "Cassien", "le maître enchanteur", "frappe", ["azurea"]],
	"sylvains": ["Les Sylvains d'Elenwë", "Talwë", "la maîtresse herboriste", "soin", ["elenwe"]],
	"nordiques": ["Les gens du Nordhal", "Sigrun", "la chasseresse", "frappe", ["nordhal"]],
	"septmers": ["Les gens des Sept Mers", "Morgane", "la gardienne du phare", "soin", ["septmers"]],
	"eclaireurs": ["Les éclaireurs des marches", "Garance", "la cheffe des éclaireurs", "frappe", ["marches", "conclave"]],
}
## [seuil, nom du degré de confiance]
const DEGRES := [[0, "inconnu"], [15, "connu"], [40, "estimé"], [70, "allié"], [100, "frère d'armes"]]
const ALLIE := 70
## Le peuple de chaque maître de métier (pour les quêtes de métier).
const MAITRES := {"Kadir": "marcheurs", "Dagna": "marcheurs", "Ilyas": "marcheurs", "Nadia": "marcheurs",
	"Hilde": "nains", "Brann": "nains", "Mirelle": "arcanistes", "Cassien": "arcanistes", "Talwë": "sylvains"}


static func de_region(region: String) -> String:
	for p in PEUPLES:
		if region in PEUPLES[p][4]:
			return p
	return ""


static func rep(etat: Dictionary, peuple: String) -> int:
	return int(etat.get("rep_" + peuple, 0))


## Ajoute de la réputation ; rend le nouveau degré s'il vient d'être franchi (sinon "").
static func gagner(etat: Dictionary, peuple: String, n: int) -> String:
	if peuple == "" or not PEUPLES.has(peuple):
		return ""
	var avant := degre(rep(etat, peuple))
	etat["rep_" + peuple] = clampi(rep(etat, peuple) + n, 0, 100)
	var apres := degre(rep(etat, peuple))
	return apres if apres != avant else ""


static func degre(r: int) -> String:
	var d := "inconnu"
	for s in DEGRES:
		if r >= int(s[0]):
			d = s[1]
	return d


## L'allié qui répond à l'appel : celui de la région s'il est allié, sinon le plus fidèle des alliés (ou "").
static func allie(etat: Dictionary, region: String) -> String:
	var ici := de_region(region)
	if ici != "" and rep(etat, ici) >= ALLIE:
		return ici
	var meilleur := ""
	for p in PEUPLES:
		if rep(etat, p) >= ALLIE and (meilleur == "" or rep(etat, p) > rep(etat, meilleur)):
			meilleur = p
	return meilleur


## La force du renfort : une part des PV max (de l'adversaire pour la frappe, de chacun pour le soin).
static func force(etat: Dictionary, peuple: String) -> float:
	var base := 0.2 if PEUPLES[peuple][3] == "frappe" else 0.25
	return base + (0.1 if rep(etat, peuple) >= 100 else 0.0)
