extends RefCounted
## Règles du combat, sans affichage : combattants, attaques, types, dégâts, capture, expérience.
## Valeurs provisoires, à équilibrer (tâche 8g).

## Les seize éléments (demande de l'auteur, 2026-12-26 : plus de variété, plus de techniques), dans l'ordre du tableau.
const ORDRE_ELEMENTS := ["feu", "eau", "plante", "terre", "air", "foudre", "glace", "poison", "combat",
	"lumiere", "ombre", "esprit", "arcane", "dragon", "fusion", "plasma"]
const NOMS_ELEMENTS := {"feu": "Feu", "eau": "Eau", "plante": "Plante", "terre": "Terre", "air": "Air", "foudre": "Foudre",
	"glace": "Glace", "poison": "Poison", "combat": "Combat", "lumiere": "Lumière", "ombre": "Ombre", "esprit": "Esprit",
	"arcane": "Arcane", "dragon": "Dragon", "fusion": "Fusion", "plasma": "Plasma", "neutre": "Neutre", "soin": "Soin"}

## Forces des éléments : l'attaquant fait ×1,5 contre ceux de sa liste, ×0,67 dans l'autre sens.
## Chaque élément a au moins une faiblesse ; Lumière et Ombre se blessent l'une l'autre, comme les dragons entre eux.
## Les éléments composés (Fusion : feu et terre ; Plasma : foudre et feu) sont rares et n'ont qu'une ou deux faiblesses.
const FORT := {
	"feu": ["plante", "glace"],
	"eau": ["feu", "terre", "fusion"],
	"plante": ["terre", "eau"],
	"terre": ["feu", "poison", "foudre", "plasma"],
	"poison": ["plante"],
	"air": ["terre", "combat"],
	"foudre": ["eau", "air"],
	"glace": ["plante", "air", "dragon"],
	"lumiere": ["esprit", "ombre"],
	"esprit": ["air", "combat"],
	"ombre": ["esprit", "arcane", "lumiere"],
	"arcane": ["poison", "combat"],
	"combat": ["glace", "fusion"],
	"dragon": ["dragon", "arcane"],
	"fusion": ["glace", "plante"],
	"plasma": ["eau", "air"],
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
	"eau": ["Jet d'eau", "eau", 45],
	"glace": ["Éclat de givre", "glace", 45],
	"foudre": ["Étincelle", "foudre", 45],
	"combat": ["Coup de poing", "combat", 45],
	"ombre": ["Griffe d'ombre", "ombre", 45],
	"arcane": ["Trait arcanique", "arcane", 45],
	"dragon": ["Souffle draconique", "dragon", 45],
	"fusion": ["Jet de magma", "fusion", 45],
	"plasma": ["Arc de plasma", "plasma", 45],
}
const COUP := ["Coup", "neutre", 35]

## Attaques apprises en grandissant. Une attaque : [nom, élément, puissance, effet].
## Effets : brulure et poison (blessure à chaque tour), sommeil (perd ses tours), etourdi (perd un tour),
## affaiblir (défense ×0,75 trois tours), drain (rend la moitié des dégâts), perce et critique (compétences).
## Une créature en connaît quatre au plus : la plus ancienne s'oublie (le Coup d'abord).
## Les attaques du niveau 8 restent sous 45 de puissance : au-delà, les tests d'équilibre cassent.
## À venir : choisir laquelle oublier, des parchemins et des maîtres pour en apprendre d'autres.
const MAX_ATTAQUES := 4
const APPRISES := {
	"feu": [[4, ["Cendres brûlantes", "feu", 30, "brulure"]], [8, ["Lave collante", "terre", 40, "affaiblir"]], [12, ["Souffle ardent", "feu", 70, "recul"]]],
	"air": [[4, ["Sifflement aigu", "air", 30, "affaiblir"]], [8, ["Lame de vent", "air", 45, ""]], [12, ["Bourrasque", "air", 75, "imprecis"]]],
	"lumiere": [[4, ["Éclat apaisant", "soin", 0, ""]], [8, ["Rayon vif", "lumiere", 40, "etourdi"]], [12, ["Rayon d'aube", "lumiere", 70, "lent"]]],
	"plante": [[4, ["Spores dormantes", "plante", 25, "sommeil"]], [8, ["Racines voraces", "plante", 40, "drain"]], [12, ["Fouet épineux", "plante", 70, "recul"]]],
	"terre": [[4, ["Jet de sable", "terre", 30, "affaiblir"]], [8, ["Éboulis", "terre", 45, ""]], [12, ["Séisme", "terre", 75, "epuise"]]],
	"poison": [[4, ["Dard", "poison", 30, "poison"]], [8, ["Nuée acide", "poison", 40, "affaiblir"]], [12, ["Brume toxique", "poison", 65, "lent"]]],
	"esprit": [[4, ["Cri hanté", "esprit", 30, "etourdi"]], [8, ["Drain d'âme", "esprit", 40, "drain"]], [12, ["Murmure hanté", "esprit", 75, "imprecis"]]],
	"eau": [[4, ["Écume", "eau", 30, "ralentir"]], [8, ["Vague", "eau", 45, ""]], [12, ["Raz-de-marée", "eau", 75, "epuise"]]],
	"glace": [[4, ["Souffle gelé", "glace", 30, "ralentir"]], [8, ["Pic de glace", "glace", 40, "etourdi"]], [12, ["Blizzard", "glace", 75, "imprecis"]]],
	"foudre": [[4, ["Décharge", "foudre", 30, "etourdi"]], [8, ["Arc électrique", "foudre", 45, ""]], [12, ["Coup de tonnerre", "foudre", 75, "imprecis"]]],
	"combat": [[4, ["Balayage", "combat", 30, "etourdi"]], [8, ["Pluie de coups", "combat", 14, "multi"]], [12, ["Frappe brisante", "combat", 70, "recul"]]],
	"ombre": [[4, ["Voile noir", "ombre", 25, "sommeil"]], [8, ["Morsure de l'Envers", "ombre", 40, "drain"]], [12, ["Nuit sans fin", "ombre", 70, "lent"]]],
	"arcane": [[4, ["Rune d'usure", "arcane", 30, "affaiblir"]], [8, ["Onde du Fil", "arcane", 40, "perce"]], [12, ["Tempête arcanique", "arcane", 75, "epuise"]]],
	"dragon": [[4, ["Rugissement", "dragon", 30, "affaiblir"]], [8, ["Charge du dragon", "dragon", 40, "perce"]], [12, ["Colère des anciens", "dragon", 80, "epuise"]]],
	"fusion": [[4, ["Scories", "fusion", 30, "brulure"]], [8, ["Coulée ardente", "fusion", 40, "affaiblir"]], [12, ["Cœur de lave", "fusion", 70, "recul"]]],
	"plasma": [[4, ["Éclair brûlant", "plasma", 30, "brulure"]], [8, ["Faisceau", "plasma", 40, "perce"]], [12, ["Nova", "plasma", 80, "recul"]]],
}
## Chance qu'un effet prenne (affaiblir et drain : toujours).
const CHANCE_EFFET := {"brulure": 0.4, "poison": 0.5, "sommeil": 0.3, "etourdi": 0.3, "ralentir": 0.6}
## Les attaques faibles (puissance 30 au plus) placent leur effet deux fois plus souvent : on les choisit pour lui.
## Les fortes (65 et plus) se paient : imprecis (touche 7 fois sur 10), recul (un quart des dégâts pour soi),
## epuise (son attaque ×0,8 trois tours), lent (frappe toujours en dernier). Demande de l'auteur (2026-12-26) :
## qu'aucune attaque ne soit simplement meilleure qu'une autre.
const PRECISION_IMPRECIS := 0.7
const PART_RECUL := 0.25


static func chance_effet(attaque: Array) -> float:
	var effet: String = attaque[3] if attaque.size() > 3 else ""
	if not CHANCE_EFFET.has(effet):
		return 1.0
	return minf(1.0, float(CHANCE_EFFET[effet]) * (2.0 if int(attaque[2]) <= 30 else 1.0))
const NOMS_EFFETS := {"brulure": "brûlure", "poison": "poison", "sommeil": "sommeil", "etourdi": "étourdit",
	"affaiblir": "affaiblit", "drain": "draine la vie", "perce": "perce la défense", "critique": "coup double",
	"priorite": "frappe en premier", "multi": "de 2 à 4 coups", "ralentir": "ralentit",
	"imprecis": "touche 7 fois sur 10", "recul": "blesse aussi le lanceur", "epuise": "épuise le lanceur", "lent": "frappe en dernier"}

## L'attaque propre à chaque famille (demande de l'auteur : des attaques moins semblables). Elle remplace le Coup :
## deux créatures du même élément mais de familles différentes ne se battent plus pareil.
## priorite : frappe avant l'adversaire ; multi : de 2 à 4 coups de la puissance indiquée ; ralentir : vitesse ×0,75 trois tours.
const SIGNATURES := {
	"Ailés": ["Piqué", "neutre", 35, "priorite"],
	"Insectes": ["Essaim", "neutre", 14, "multi"],
	"Reptiles": ["Coup de queue", "neutre", 35, "etourdi"],
	"Vers": ["Étreinte", "neutre", 30, "ralentir"],
	"Gelées": ["Engloutir", "neutre", 30, "drain"],
	"Flores": ["Pollen collant", "neutre", 25, "ralentir"],
	"Esprits": ["Frôlement glacé", "neutre", 30, "perce"],
	"Dragons": ["Griffes", "neutre", 40, "perce"],
}


static func attaques_apprises(element: String, niveau: int, famille := "") -> Array:
	var l: Array = [SIGNATURES.get(famille, COUP), ATTAQUES[element]]
	for a in APPRISES.get(element, []):
		if niveau >= int(a[0]):
			l.append(a[1])
	return l.slice(maxi(0, l.size() - MAX_ATTAQUES))


## La prochaine attaque qu'une créature apprendra : [niveau, attaque], ou [] s'il n'y en a plus.
static func prochaine_attaque(element: String, niveau: int) -> Array:
	for a in APPRISES.get(element, []):
		if niveau < int(a[0]):
			return a
	return []


## Les attaques apprises exactement à ce niveau (pour l'annoncer en fin de combat).
static func nouvelles_attaques(c: Dictionary, niveau: int) -> Array:
	var source: Array = CLASSES_APPRISES.get(str(c.get("classe", "")), []) if c.get("aventurier", false) \
		else APPRISES.get(str(c["element"]), [])
	var l: Array = []
	for a in source:
		if int(a[0]) == niveau:
			l.append(a[1])
	return l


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

## Attaques que chaque classe apprend en montant de niveau (quatre en tout au niveau 10).
const CLASSES_APPRISES := {
	"mage": [[5, ["Éclair d'arcane", "esprit", 40, ""]], [10, ["Boule de feu", "feu", 55, "brulure"]]],
	"pretre": [[5, ["Châtiment", "lumiere", 40, "etourdi"]], [10, ["Rayon de Numara", "lumiere", 55, ""]]],
	"barde": [[5, ["Ballade lancinante", "esprit", 30, "affaiblir"]], [10, ["Accord brisé", "air", 50, ""]]],
	"barbare": [[5, ["Hurlement", "neutre", 30, "affaiblir"]], [10, ["Fendoir", "terre", 50, ""]]],
	"paladin": [[5, ["Coup de bouclier", "neutre", 35, "etourdi"]], [10, ["Jugement", "lumiere", 55, ""]]],
	"assassin": [[5, ["Fiole de poison", "poison", 25, "poison"]], [10, ["Égorgeur", "neutre", 50, ""]]],
	"archer": [[5, ["Flèche enflammée", "feu", 40, "brulure"]], [10, ["Pluie de flèches", "air", 50, ""]]],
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
	["agilite", "Agilité", "+1 vitesse, pas +1 % (15 % au plus)", "vitesse", 1],
]
const POINTS_PAR_NIVEAU := 2


## Les dragons sont des parias, loin du chant de la Matriarche : ils reprennent leur force sceau après
## sceau (70 % sans sceau, la pleine force à six). Le monde tient ce compte à jour ; 6 par défaut.
static var eveil_dragons := 6


static func force_dragon(sceaux: int) -> float:
	return minf(1.0, 0.7 + 0.05 * sceaux)


## Le repos au ranch : une créature blessée y reprend ses forces seule, toute sa vie en REPOS_PLEIN secondes.
## Le temps compte aussi quand le jeu est fermé : le ranch vit sans l'aventurier.
const REPOS_PLEIN := 600.0
## Le mana instable du Seuil : un effet tiré à l'entrée, vidé à la sortie.
const MANAS := {"esprit": "Le mana vibre : les attaques d'Esprit frappent plus fort ici.",
	"soins": "Le mana boit la vie : les potions soignent moitié moins ici.",
	"vif": "Le mana s'emballe : tous les coups portent plus fort ici, les tiens comme les leurs."}
static var mana_seuil := ""
## La part d'expérience des créatures de l'équipe restées hors du combat.
const PART_EQUIPE := 0.5
static func reposer(entree: Dictionary, fiche: Dictionary, secondes: float) -> void:
	if not entree.has("pv") or secondes <= 0.0:
		return
	var c := creature(fiche, int(entree["niveau"]), int(entree["pv"]))
	var pv := mini(int(c["pv_max"]), int(c["pv"]) + ceili(secondes * float(c["pv_max"]) / REPOS_PLEIN))
	if pv >= int(c["pv_max"]):
		entree.erase("pv")    # sans « pv », la créature est en pleine forme
	else:
		entree["pv"] = pv


## La rareté d'une créature (même échelle que les objets) : ses statistiques montent d'autant.
const FACTEURS_RARETE := [1.0, 1.10, 1.20, 1.35, 1.55]
## Chances qu'une créature sauvage naisse normale, rare ou épique (le reste : commune ; la légendaire n'est jamais tirée au hasard).
const CHANCES_RARETE := [0.0, 1.0 / 12.0, 1.0 / 40.0, 1.0 / 150.0]


static func tirer_rarete(x: float) -> int:
	if x < CHANCES_RARETE[3]:
		return 3
	if x < CHANCES_RARETE[3] + CHANCES_RARETE[2]:
		return 2
	if x < CHANCES_RARETE[3] + CHANCES_RARETE[2] + CHANCES_RARETE[1]:
		return 1
	return 0


static func creature(fiche: Dictionary, niveau: int, pv := -1, rarete := 0) -> Dictionary:
	var s: Dictionary = fiche["stats"]
	var c := {
		"nom": fiche["nom"], "id": fiche["id"], "fiche": fiche, "niveau": niveau, "element": fiche["element"],
		"pv_max": int(s["pv"]) + niveau * 4,
		"attaque": int(s["attaque"]) + niveau, "defense": int(s["defense"]) + niveau, "vitesse": int(s["vitesse"]) + niveau,
		"attaques": attaques_apprises(fiche["element"], niveau, str(fiche.get("famille", ""))), "aventurier": false, "furie": 0,
	}
	if fiche.get("famille", "") == "Dragons":
		var f := force_dragon(eveil_dragons)
		for k in ["pv_max", "attaque", "defense", "vitesse"]:
			c[k] = maxi(1, roundi(c[k] * f))
	if rarete > 0:
		for k in ["pv_max", "attaque", "defense", "vitesse"]:
			c[k] = maxi(1, roundi(c[k] * FACTEURS_RARETE[rarete]))
		c["rarete"] = rarete
	c["pv"] = c["pv_max"] if pv < 0 else mini(pv, c["pv_max"])
	return c


static func aventurier(nom: String, classe: String, niveau: int, pv := -1, attributs := {}, bonus := {}) -> Dictionary:
	var s: Dictionary = CLASSES.get(classe, CLASSES["mage"])
	var c := {
		"nom": nom, "id": "aventurier", "classe": classe, "niveau": niveau, "element": "neutre",
		"pv_max": int(s["pv"]) + niveau * 5,
		"attaque": int(s["attaque"]) + niveau, "defense": int(s["defense"]) + niveau, "vitesse": int(s["vitesse"]) + niveau,
		"attaques": attaques_classe(classe, niveau), "aventurier": true, "furie": 0,
	}
	for a in ATTRIBUTS:
		c[a[3]] += int(attributs.get(a[0], 0)) * int(a[4])
	for stat in bonus:    # l'équipement porté
		c[stat] = maxi(1, int(c[stat]) + int(bonus[stat]))
	c["pv"] = c["pv_max"] if pv < 0 else mini(pv, c["pv_max"])
	return c


static func attaques_classe(classe: String, niveau: int) -> Array:
	var l: Array = CLASSES.get(classe, CLASSES["mage"])["attaques"].duplicate()
	for a in CLASSES_APPRISES.get(classe, []):
		if niveau >= int(a[0]):
			l.append(a[1])
	return l


static func efficacite(element: String, cible: String) -> float:
	if cible in FORT.get(element, []):
		return 1.5
	if element in FORT.get(cible, []):
		return 0.67
	return 1.0


## Dégâts d'une attaque ; alea entre 0,85 et 1 (passé en paramètre pour les tests).
## La règle de la marée (Épreuve de la Houle) : l'avantage change de camp tous les deux tours.
## Les deux premiers tours sont à l'aventurier (+25 % de dégâts), les deux suivants à l'adversaire.
static func maree(tour: int, de_mon_cote: bool) -> float:
	var a_moi := (tour / 2) % 2 == 0
	return 1.25 if a_moi == de_mon_cote else 0.8


static func degats(att: Dictionary, def: Dictionary, attaque: Array, alea := 1.0) -> int:
	var puissance := float(attaque[2])
	var force := float(att["attaque"]) * (1.5 if att["furie"] > 0 else 1.0) * float(att.get("mod_attaque", 1.0)) \
		* (0.8 if int(att.get("epuise", 0)) > 0 else 1.0)
	var defense := float(def["defense"]) * float(def.get("mod_defense", 1.0)) * (2.0 if int(def.get("garde", 0)) > 0 else 1.0) \
		* (0.75 if int(def.get("affaibli", 0)) > 0 else 1.0)
	var special: String = attaque[3] if attaque.size() > 3 else ""
	if special == "perce":
		defense /= 2.0
	var base: float = ((2.0 * att["niveau"] / 5.0 + 2.0) * puissance * force / defense) / 12.0 + 2.0
	if special == "critique":
		base *= 2.0
	if int(def.get("bouclier", 0)) > 0:
		base *= 0.5
	if (mana_seuil == "esprit" and attaque[1] == "esprit") or mana_seuil == "vif":
		base *= 1.25
	return maxi(1, int(base * efficacite(attaque[1], def["element"]) * alea))


## Chance d'apprivoiser une créature sauvage : plus elle est blessée, plus c'est facile.
static func chance_capture(cible: Dictionary, niveau_aventurier: int) -> float:
	var blessure := 1.0 - float(cible["pv"]) / float(cible["pv_max"])
	var p := 0.15 + blessure * 0.65 + (niveau_aventurier - int(cible["niveau"])) * 0.04
	return clampf(p * (1.0 - 0.15 * int(cible.get("rarete", 0))), 0.05, 0.95)    # une bête rare se donne moins vite


## La vitesse au combat : ralentie (×0,75) par Étreinte ou Pollen collant.
static func vitesse(c: Dictionary) -> float:
	return float(c["vitesse"]) * (0.75 if int(c.get("ralenti", 0)) > 0 else 1.0)


static func chance_fuite(moi: Dictionary, lui: Dictionary) -> float:
	return clampf(0.5 + (float(moi["vitesse"]) - float(lui["vitesse"])) * 0.05, 0.2, 0.95)


## Expérience gagnée en battant une créature, et seuil du niveau suivant (le jeu est lent).
static func experience(vaincu_niveau: int) -> int:
	return 6 + vaincu_niveau * 4


## La limite de niveau des créatures : 15, puis 10 de plus par Sceau des peuples.
static func niveau_max(sceaux: int) -> int:
	return 15 + 10 * sceaux


static func seuil(niveau: int) -> int:
	return 30 + niveau * niveau * 6


## Le rattrapage de l'aventurier : sous le niveau des bêtes qu'il affronte, il apprend plus vite
## (+25 % par niveau d'écart, ×5 au plus). Celui qui capture plutôt que de grinder suit quand même le voyage.
static func rattrapage(niveau_heros: int, niveau_ref: int) -> float:
	return clampf(1.0 + 0.25 * (niveau_ref - niveau_heros), 1.0, 5.0)


## L'expérience d'une quête rendue, pour l'aventurier : un tiers du seuil au niveau des bêtes de la région,
## avec le rattrapage. Au niveau de la région, trois quêtes font à peu près un niveau.
static func xp_quete(niveau_heros: int, niveau_region: int) -> int:
	return int(seuil(niveau_region) / 3.0 * rattrapage(niveau_heros, niveau_region))


## Dans une épreuve, l'aventurier regarde ses créatures se battre : il apprend moitié moins qu'elles.
const PART_HEROS_EPREUVE := 0.5
