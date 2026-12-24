extends RefCounted
## Ewen, le commis du ranch : il fait le lien entre le coffre du ranch (quantités « depot_<objet> ») et le sac.
## On lui confie des objets à porter au coffre, on lui demande d'en rapporter ; il part, et revient après
## un aller-retour d'autant plus long que l'aventurier est loin du ranch (d'Ambiosse, ou d'une autre terre).
## La course en cours : état["commis_course"] = {"aller": {objet: n}, "retour": {objet: n}, "retour_a": temps de jeu}.

const Sac = preload("res://scripts/sac.gd")

const PAS := 70.0              # pixels par seconde : Ewen marche vite, mais il marche
const MINIMUM := 30.0          # même à la porte du ranch, il faut ouvrir le coffre et revenir
## Depuis une autre terre, l'aller-retour en secondes de jeu (bateau, caravane : il connaît les passeurs).
const TRAJETS := {"sablerive": 300.0, "nefra": 420.0}
const TRAJET_LOIN := 540.0


static func duree(region: String, distance_px: float) -> float:
	if region == "hurlante":
		return maxf(MINIMUM, 2.0 * distance_px / PAS)
	return float(TRAJETS.get(region, TRAJET_LOIN))


static func en_route(etat: Dictionary) -> bool:
	return etat.has("commis_course")


static func reste(etat: Dictionary) -> float:
	if not en_route(etat):
		return 0.0
	return maxf(0.0, float(etat["commis_course"]["retour_a"]) - float(etat.get("temps_jeu", 0.0)))


## Ewen part : ce qu'il porte quitte le sac, ce qu'il doit rapporter quitte le coffre (il le prendra là-bas).
static func envoyer(etat: Dictionary, aller: Dictionary, retour: Dictionary, secondes: float) -> void:
	for k in aller:
		etat[k] = maxi(0, int(etat.get(k, 0)) - int(aller[k]))
	for k in retour:
		etat["depot_" + k] = maxi(0, int(etat.get("depot_" + k, 0)) - int(retour[k]))
	etat["commis_course"] = {"aller": aller, "retour": retour, "retour_a": float(etat.get("temps_jeu", 0.0)) + secondes}


## Ewen revient : ce qu'il portait est au coffre, ce qu'il rapporte va au sac tant qu'il y a de la place ;
## le reste retourne au coffre. Rend [objets portés, objets rendus, objets laissés au coffre faute de place].
static func arriver(etat: Dictionary) -> Array:
	var c: Dictionary = etat["commis_course"]
	etat.erase("commis_course")
	var portes := 0
	for k in c["aller"]:
		etat["depot_" + k] = int(etat.get("depot_" + k, 0)) + int(c["aller"][k])
		portes += int(c["aller"][k])
	var rendus := 0
	var laisses := 0
	for k in c["retour"]:
		for i in int(c["retour"][k]):
			if Sac.peut_ajouter(etat, k):
				etat[k] = int(etat.get(k, 0)) + 1
				rendus += 1
			else:
				etat["depot_" + k] = int(etat.get("depot_" + k, 0)) + 1
				laisses += 1
	return [portes, rendus, laisses]


static func temps(s: float) -> String:
	var t := int(ceil(s))
	return "%d min %02d" % [t / 60, t % 60] if t >= 60 else "%d s" % t
