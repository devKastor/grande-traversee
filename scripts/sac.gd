extends RefCounted
## Le sac : des places limitées, 5 objets par place. Les quantités vivent dans l'état des quêtes
## (sauvegardé) : « potions », « sac_branche », « sac_mousse ». On achète des places à la Halle.

const PAR_PLACE := 5
const PLACES_DEPART := 6
const PLACES_MAX := 12
## [clé dans l'état, nom, icône]
const OBJETS := [["potions", "Potion de soin", "potion"], ["sac_branche", "Branche de lande", "branche"],
	["sac_mousse", "Mousse lumineuse", "mousse"], ["sac_palme", "Palme d'aube", "palme"],
	["sac_racine", "Racine-de-mirage", "racine"], ["sac_argile", "Argile de l'oued", "argile"],
	["sac_epices", "Paquet d'épices", "epices"]]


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


static func prix_place(etat: Dictionary) -> int:
	return 30 + (places(etat) - PLACES_DEPART) * 15
