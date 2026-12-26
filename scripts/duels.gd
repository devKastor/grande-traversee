extends RefCounted
## Les duels d'aventuriers : en attendant le multijoueur, des voyageurs liés à Ovox, comme toi, croisent ta
## route et proposent un duel selon la règle des aventuriers (dossier de design) :
## - les créatures d'abord, une à une ; on ne vise pas un aventurier tant qu'une créature se bat pour lui ;
## - quand l'un n'a plus de créature debout, les deux héros se font face : classe, attributs, équipement ;
## - le vaincu reste à 1 PV, le vainqueur lui offre un soin (sans soin à offrir, pas de duel) ;
## - le vainqueur touche une prime qui grandit avec ses créatures encore debout ;
## - une prime par rival et par jour ; un rival ne se rejoue qu'une fois par niveau du héros.
## Le rival suit ton niveau, à « ecart » près (5 niveaux d'écart au plus, comme entre deux joueurs).

const R = preload("res://scripts/regles_combat.gd")

const ECART_MAX := 5

## id, nom, classe, écart de niveau, profil d'attributs (poids), équipe [[créature, écart]…], d'où il vient.
const RIVAUX := [
	{"id": "varek", "nom": "Varek", "classe": "barbare", "ecart": -1, "profil": {"force": 2, "endurance": 2},
		"equipe": [["roccaille", -2], ["picassier", -1]], "origine": "les monts de Khazdur",
		"loin": "khazdur", "renfort": ["glacivore", 0], "adieu": "On se reverra là-haut, dans les monts de Khazdur. Chez moi, je frappe plus fort.",
		"apparence": {"sexe": "homme", "classe": "barbare", "peau": "light", "coiffure": "ch_ebouriffee", "cheveux": "ginger",
			"yeux": "blue", "barbe": "barbe_pleine", "tenue": "maroon", "style": "normale", "fantaisie": ""}},
	{"id": "lunelle", "nom": "Lunelle", "classe": "mage", "ecart": 1, "profil": {"force": 2, "agilite": 1},
		"equipe": [["azurine", -1], ["lacrimel", -1], ["mantelac", 0]], "origine": "les jardins d'Azurea",
		"loin": "nefra", "renfort": ["lacelune", 1], "adieu": "Je pars pour Néfra : on dit que le lac y chante la nuit. Viens m'y trouver.",
		"apparence": {"sexe": "femme", "classe": "mage", "peau": "olive", "coiffure": "ch_longue_raie", "cheveux": "platinum",
			"yeux": "purple", "barbe": "", "tenue": "navy", "style": "normale", "fantaisie": ""}},
	{"id": "garin", "nom": "Garin", "classe": "paladin", "ecart": 2, "profil": {"garde": 2, "endurance": 1, "force": 1},
		"equipe": [["pierrebise", -1], ["venturne", 0], ["brumeval", 0], ["ecorcier", 1]], "origine": "les collines d'Orvent",
		"loin": "orvent", "renfort": ["sinuherbe", 1], "adieu": "Je rentre à Orvent, près des hardes. Si tu passes la Porte, je t'attendrai au camp.",
		"apparence": {"sexe": "homme", "classe": "paladin", "peau": "bronze", "coiffure": "ch_courte", "cheveux": "black",
			"yeux": "brown", "barbe": "barbe_courte", "tenue": "white", "style": "normale", "fantaisie": ""}},
]


static func rival(n: int) -> Dictionary:
	return RIVAUX[n - 1]


static func niveau(r: Dictionary, niveau_heros: int) -> int:
	return maxi(1, niveau_heros + clampi(int(r["ecart"]), -ECART_MAX, ECART_MAX))


## Les points d'attribut du rival, comme s'il les avait répartis lui-même niveau après niveau.
static func attributs(r: Dictionary, niv: int) -> Dictionary:
	var total := (niv - 1) * R.POINTS_PAR_NIVEAU
	var poids := 0
	for k in r["profil"]:
		poids += int(r["profil"][k])
	var a := {}
	var donne := 0
	for k in r["profil"]:
		a[k] = total * int(r["profil"][k]) / poids
		donne += int(a[k])
	var premier: String = r["profil"].keys()[0]
	a[premier] = int(a[premier]) + total - donne
	return a


## Le rival en combattant : un aventurier (classe, attributs) avec son apparence.
static func heros_rival(r: Dictionary, niveau_heros: int) -> Dictionary:
	var niv := niveau(r, niveau_heros)
	var h := R.aventurier(r["nom"], r["classe"], niv, -1, attributs(r, niv), {})
	h["apparence"] = r["apparence"]
	h["rival"] = true
	h["id_rival"] = r["id"]    # son portrait peint de combat : assets/heros_hd/rival_<id>.webp
	return h


## Son équipe : [[créature, niveau]…]. Loin de Sablerive, chez lui, il a recruté une créature de plus.
static func equipe(r: Dictionary, niveau_heros: int, loin := false) -> Array:
	var niv := niveau(r, niveau_heros)
	var l: Array = []
	for c in r["equipe"] + ([r["renfort"]] if loin else []):
		l.append([c[0], maxi(1, niv + int(c[1]))])
	return l


## Le tableau des rivalités, pour le journal : un rival qu'on a déjà affronté, ses victoires et les nôtres.
static func tableau(etat: Dictionary) -> String:
	var t := ""
	for r in RIVAUX:
		var id: String = r["id"]
		if int(etat.get("rivalite_" + id, 0)) < 1:
			continue
		t += "· [b]%s[/b], %s — tes victoires %d, les siennes %d ; dernier duel au niveau %d.\n" % [r["nom"], r["classe"],
			int(etat.get("duel_gagne_" + id, 0)), int(etat.get("duel_perdu_" + id, 0)), int(etat.get("duel_niv_" + id, 0))]
	return "" if t == "" else "\n[b]Rivalités[/b]\n[color=#c9b48a]" + t + "[/color]"


## La prime du vainqueur : elle grandit avec les créatures encore debout à la fin.
static func prime(niveau_vaincu: int, debout: int) -> int:
	return 2 * niveau_vaincu * (1 + debout)


## Pourquoi ce duel ne peut pas avoir lieu maintenant ; vide s'il le peut.
static func refus(r: Dictionary, etat: Dictionary, niveau_heros: int, creatures: int) -> String:
	if creatures == 0:
		return "Sans créature, pas de duel : ce sont elles qui ouvrent le combat."
	if int(etat.get("potions", 0)) < 1:
		return "Il te faut une potion de soin : le vainqueur relève toujours le vaincu."
	if int(etat.get("duel_niv_" + r["id"], 0)) >= niveau_heros:
		return "%s secoue la tête : « On s'est déjà mesurés à ce niveau. Reviens quand tu auras grandi. »" % r["nom"]
	return ""
