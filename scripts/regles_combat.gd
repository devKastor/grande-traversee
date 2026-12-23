extends RefCounted
## Règles du combat, sans affichage : combattants, attaques, types, dégâts, capture, expérience.
## Valeurs provisoires, à équilibrer (tâche 8g).

## Forces des éléments : l'attaquant fait ×1,5 contre ceux de sa liste, ×0,67 dans l'autre sens.
const FORT := {
	"feu": ["plante"],
	"plante": ["terre"],
	"terre": ["feu", "poison"],
	"poison": ["plante"],
	"air": ["terre"],
	"lumiere": ["esprit"],
	"esprit": ["air"],
}

## Attaque d'élément de chaque créature : [nom, élément, puissance]
const ATTAQUES := {
	"feu": ["Crachat de braise", "feu", 45],
	"air": ["Rafale", "air", 45],
	"lumiere": ["Éclat aveuglant", "lumiere", 45],
	"plante": ["Lianes", "plante", 45],
	"terre": ["Ruée de sable", "terre", 45],
	"poison": ["Morsure venimeuse", "poison", 45],
	"esprit": ["Regard troublant", "esprit", 45],
}
const COUP := ["Coup", "neutre", 35]

## Attaques apprises en grandissant : [niveau, attaque]. Une créature en connaît 4 au plus.
## À venir : choisir laquelle oublier, et des parchemins ou des maîtres pour en apprendre d'autres.
const MAX_ATTAQUES := 4
const NIVEAU_AVANCEE := 12
const AVANCEES := {
	"feu": ["Souffle ardent", "feu", 55],
	"air": ["Bourrasque", "air", 55],
	"lumiere": ["Rayon d'aube", "lumiere", 55],
	"plante": ["Fouet épineux", "plante", 55],
	"terre": ["Séisme", "terre", 55],
	"poison": ["Brume toxique", "poison", 55],
	"esprit": ["Murmure hanté", "esprit", 55],
}


## Les attaques qu'une créature connaît à ce niveau, et la prochaine qu'elle apprendra ([niveau, attaque] ou []).
static func attaques_apprises(element: String, niveau: int) -> Array:
	var l: Array = [COUP, ATTAQUES[element]]
	if niveau >= NIVEAU_AVANCEE and AVANCEES.has(element):
		l.append(AVANCEES[element])
	return l.slice(0, MAX_ATTAQUES)


static func prochaine_attaque(element: String, niveau: int) -> Array:
	if niveau < NIVEAU_AVANCEE and AVANCEES.has(element):
		return [NIVEAU_AVANCEE, AVANCEES[element]]
	return []

## L'aventurier selon sa classe : statistiques de base et deux attaques.
const CLASSES := {
	"mage": {"pv": 34, "attaque": 11, "defense": 5, "vitesse": 7, "attaques": [["Trait de feu", "feu", 50], ["Coup de bâton", "neutre", 30]]},
	"pretre": {"pv": 38, "attaque": 8, "defense": 7, "vitesse": 6, "attaques": [["Lumière sacrée", "lumiere", 45], ["Prière de soin", "soin", 0]]},
	"barde": {"pv": 36, "attaque": 8, "defense": 6, "vitesse": 8, "attaques": [["Chant discordant", "esprit", 45], ["Dague", "neutre", 35]]},
	"barbare": {"pv": 48, "attaque": 11, "defense": 7, "vitesse": 6, "attaques": [["Coup de hache", "neutre", 55], ["Charge", "terre", 40]]},
	"paladin": {"pv": 46, "attaque": 9, "defense": 10, "vitesse": 4, "attaques": [["Frappe sacrée", "lumiere", 45], ["Coup d'épée", "neutre", 40]]},
	"assassin": {"pv": 34, "attaque": 10, "defense": 5, "vitesse": 12, "attaques": [["Lame empoisonnée", "poison", 45], ["Coup rapide", "neutre", 35]]},
	"archer": {"pv": 36, "attaque": 9, "defense": 5, "vitesse": 10, "attaques": [["Flèche", "neutre", 50], ["Tir du vent", "air", 40]]},
}


## Compétence de chaque classe, débloquée au niveau 3, une fois par combat.
## effet : bouclier (dégâts reçus ×0,5), garde (défense ×2), sommeil (l'adversaire perd ses tours),
## soin (rend une part des PV), furie (force ×1,5), ou une attaque spéciale (perce : défense ÷2, critique : ×2).
const NIVEAU_COMPETENCE := 3
const COMPETENCES := {
	"mage": {"nom": "Bouclier de mana", "effet": "bouclier", "tours": 3, "texte": "Divise par deux les dégâts reçus pendant trois tours."},
	"pretre": {"nom": "Bénédiction", "effet": "soin", "part": 0.6, "texte": "Rend 60 % des points de vie."},
	"barde": {"nom": "Berceuse", "effet": "sommeil", "tours": 2, "texte": "Endort l'adversaire pendant deux tours."},
	"barbare": {"nom": "Furie", "effet": "furie", "tours": 3, "texte": "Force ×1,5 pendant trois tours. S'éveille seule quand l'équipe tombe."},
	"paladin": {"nom": "Garde sacrée", "effet": "garde", "tours": 3, "texte": "Double la défense pendant trois tours."},
	"assassin": {"nom": "Coup dans l'ombre", "effet": "attaque", "attaque": ["Coup dans l'ombre", "poison", 45, "critique"], "texte": "Une frappe qui fait double dégâts."},
	"archer": {"nom": "Tir précis", "effet": "attaque", "attaque": ["Tir précis", "air", 55, "perce"], "texte": "Une flèche qui ignore la moitié de la défense."},
}


static func competence(classe: String, niveau: int) -> Dictionary:
	if niveau < NIVEAU_COMPETENCE or not COMPETENCES.has(classe):
		return {}
	return COMPETENCES[classe]


## Attributs que l'aventurier répartit lui-même : 2 points à chaque niveau gagné.
## [clé, nom, ce que donne un point, statistique touchée, gain par point]
const ATTRIBUTS := [
	["force", "Force", "+1 attaque", "attaque", 1],
	["endurance", "Endurance", "+4 points de vie", "pv_max", 4],
	["garde", "Garde", "+1 défense", "defense", 1],
	["agilite", "Agilité", "+1 vitesse", "vitesse", 1],
]
const POINTS_PAR_NIVEAU := 2


static func creature(fiche: Dictionary, niveau: int, pv := -1) -> Dictionary:
	var s: Dictionary = fiche["stats"]
	var c := {
		"nom": fiche["nom"], "id": fiche["id"], "fiche": fiche, "niveau": niveau, "element": fiche["element"],
		"pv_max": int(s["pv"]) + niveau * 4,
		"attaque": int(s["attaque"]) + niveau, "defense": int(s["defense"]) + niveau, "vitesse": int(s["vitesse"]) + niveau,
		"attaques": attaques_apprises(fiche["element"], niveau), "aventurier": false, "furie": 0,
	}
	c["pv"] = c["pv_max"] if pv < 0 else mini(pv, c["pv_max"])
	return c


static func aventurier(nom: String, classe: String, niveau: int, pv := -1, attributs := {}) -> Dictionary:
	var s: Dictionary = CLASSES.get(classe, CLASSES["mage"])
	var c := {
		"nom": nom, "id": "aventurier", "classe": classe, "niveau": niveau, "element": "neutre",
		"pv_max": int(s["pv"]) + niveau * 5,
		"attaque": int(s["attaque"]) + niveau, "defense": int(s["defense"]) + niveau, "vitesse": int(s["vitesse"]) + niveau,
		"attaques": s["attaques"], "aventurier": true, "furie": 0,
	}
	for a in ATTRIBUTS:
		c[a[3]] += int(attributs.get(a[0], 0)) * int(a[4])
	c["pv"] = c["pv_max"] if pv < 0 else mini(pv, c["pv_max"])
	return c


static func efficacite(element: String, cible: String) -> float:
	if cible in FORT.get(element, []):
		return 1.5
	if element in FORT.get(cible, []):
		return 0.67
	return 1.0


## Dégâts d'une attaque ; alea entre 0,85 et 1 (passé en paramètre pour les tests).
static func degats(att: Dictionary, def: Dictionary, attaque: Array, alea := 1.0) -> int:
	var puissance := float(attaque[2])
	var force := float(att["attaque"]) * (1.5 if att["furie"] > 0 else 1.0)
	var defense := float(def["defense"]) * (2.0 if int(def.get("garde", 0)) > 0 else 1.0)
	var special: String = attaque[3] if attaque.size() > 3 else ""
	if special == "perce":
		defense /= 2.0
	var base: float = ((2.0 * att["niveau"] / 5.0 + 2.0) * puissance * force / defense) / 12.0 + 2.0
	if special == "critique":
		base *= 2.0
	if int(def.get("bouclier", 0)) > 0:
		base *= 0.5
	return maxi(1, int(base * efficacite(attaque[1], def["element"]) * alea))


## Chance d'apprivoiser une créature sauvage : plus elle est blessée, plus c'est facile.
static func chance_capture(cible: Dictionary, niveau_aventurier: int) -> float:
	var blessure := 1.0 - float(cible["pv"]) / float(cible["pv_max"])
	return clampf(0.15 + blessure * 0.65 + (niveau_aventurier - int(cible["niveau"])) * 0.04, 0.05, 0.95)


static func chance_fuite(moi: Dictionary, lui: Dictionary) -> float:
	return clampf(0.5 + (float(moi["vitesse"]) - float(lui["vitesse"])) * 0.05, 0.2, 0.95)


## Expérience gagnée en battant une créature, et seuil du niveau suivant (le jeu est lent).
static func experience(vaincu_niveau: int) -> int:
	return 6 + vaincu_niveau * 4


static func seuil(niveau: int) -> int:
	return 30 + niveau * niveau * 6
