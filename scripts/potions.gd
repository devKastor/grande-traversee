extends RefCounted
## Les potions de l'alchimie, en combat (demande de l'auteur, 2026-12-25) : chaque recette donne la sienne.
## Équilibre (pas de « mode dieu ») :
## - un soin agit tout de suite et ne compte pas parmi les effets actifs ;
## - un effet qui dure (renfort, régénération, protection) dure 3 ou 4 tours ; TROIS au plus en même temps ;
## - la même potion ne se cumule pas avec elle-même ;
## - renfort d'une créature : +20 % d'une statistique ; renfort de l'équipe : +10 % seulement.
## Boire une potion coûte le tour, comme avant.

const MAX_ACTIVES := 3

## clé du sac -> fiche. cible : « une » (la créature au combat) ou « equipe » (toutes les tiennes).
## soin (PV), soin_pct (part des PV max), guerit (brûlure, poison, sommeil), renfort [stat, facteur, tours],
## regen [part des PV max par tour, tours], protege (tours sans brûlure, poison ni sommeil).
const CATALOGUE := {
	"potions": {"nom": "Potion de soin", "icone": "potion", "cible": "une", "soin": 25},
	"sac_p_trefle": {"nom": "Onguent de trèfle", "icone": "trefle", "cible": "une", "soin": 20, "guerit": true},
	"sac_p_palme": {"nom": "Élixir de palme", "icone": "palme", "cible": "une", "renfort": ["vitesse", 1.2, 3]},
	"sac_p_cendre": {"nom": "Baume de cendre", "icone": "perle_cendre", "cible": "une", "renfort": ["defense", 1.2, 3]},
	"sac_p_ambre": {"nom": "Élixir d'ambre", "icone": "ambre_dune", "cible": "une", "renfort": ["attaque", 1.2, 3]},
	"sac_p_remede": {"nom": "Remède des dunes", "icone": "racine", "cible": "equipe", "soin": 15},
	"sac_p_lotus": {"nom": "Eau de lotus", "icone": "lotus", "cible": "une", "soin_pct": 0.5},
	"sac_p_fougere": {"nom": "Baume de fougère", "icone": "fougere_argent", "cible": "equipe", "renfort": ["defense", 1.1, 3]},
	"sac_p_lune": {"nom": "Philtre de lune", "icone": "lunaire", "cible": "equipe", "renfort": ["attaque", 1.1, 3]},
	"sac_p_algue": {"nom": "Bouillon d'algue", "icone": "algue_greve", "cible": "equipe", "renfort": ["vitesse", 1.1, 3]},
	"sac_p_veilleuse": {"nom": "Larme de veilleuse", "icone": "veilleuse", "cible": "une", "regen": [0.08, 4]},
	"sac_p_lichen": {"nom": "Infusion de lichen", "icone": "lichen_givre", "cible": "equipe", "protege": 3},
	"sac_p_ilyas": {"nom": "Élixir d'Ilyas", "icone": "potion", "cible": "equipe", "soin": 20},
	"sac_p_azur": {"nom": "Élixir d'azur", "icone": "fleur_azur", "cible": "equipe", "soin_pct": 0.3},
	# Les grands soins (rang maître) : boire coûte le tour, un soin de 50 % ne sauve pas toujours ; ceux-ci
	# remettent sur pied, mais chacun demande un ingrédient rare ou épique et ne donne qu'une ou deux doses.
	"sac_p_grand_lotus": {"nom": "Grande eau de lotus", "icone": "p_grand_lotus", "cible": "une", "soin_pct": 0.75},
	"sac_p_braise": {"nom": "Élixir de braise-vive", "icone": "p_braise", "cible": "une", "soin_pct": 1.0, "guerit": true},
	"sac_p_orage": {"nom": "Rosée d'orage", "icone": "p_orage", "cible": "equipe", "soin_pct": 0.6},
}

const STATS := {"attaque": "Attaque", "defense": "Défense", "vitesse": "Vitesse"}


## Ce que fait une potion, en clair (bulle du bouton, fiche du sac).
static func texte(cle: String) -> String:
	var p: Dictionary = CATALOGUE[cle]
	var qui := "toute l'équipe" if p["cible"] == "equipe" else "la créature au combat"
	var bouts: Array = []
	if p.has("soin"):
		bouts.append("rend %d PV" % p["soin"])
	if p.has("soin_pct"):
		bouts.append("rend tous les PV" if p["soin_pct"] >= 1.0 else "rend %d %% des PV" % roundi(p["soin_pct"] * 100))
	if p.get("guerit", false):
		bouts.append("guérit brûlure, poison et sommeil")
	if p.has("renfort"):
		bouts.append("%s +%d %% pendant %d tours" % [STATS[p["renfort"][0]], roundi((p["renfort"][1] - 1.0) * 100), p["renfort"][2]])
	if p.has("regen"):
		bouts.append("rend %d %% des PV à chaque tour pendant %d tours" % [roundi(p["regen"][0] * 100), p["regen"][1]])
	if p.has("protege"):
		bouts.append("protège de la brûlure, du poison et du sommeil pendant %d tours" % p["protege"])
	return "%s : %s." % [qui[0].to_upper() + qui.substr(1), ", ".join(bouts)]


## Un effet qui dure (il compte parmi les trois effets actifs) ?
static func dure(cle: String) -> bool:
	var p: Dictionary = CATALOGUE[cle]
	return p.has("renfort") or p.has("regen") or p.has("protege")


## Pourquoi on ne peut pas la boire maintenant ("" : on peut). actives : [{cle, cible, tours}].
## blesses : y a-t-il quelqu'un à soigner (la créature au combat, ou l'équipe pour un soin d'équipe) ?
static func refus(cle: String, actives: Array, blesse_actif: bool, blesse_equipe: bool, empoisonne: bool) -> String:
	var p: Dictionary = CATALOGUE[cle]
	if dure(cle):
		for a in actives:
			if a["cle"] == cle:
				return "Déjà active."
		if actives.size() >= MAX_ACTIVES:
			return "Trois potions agissent déjà : attends qu'une s'épuise."
		return ""
	var soigne := blesse_equipe if p["cible"] == "equipe" else blesse_actif
	if not soigne and not (p.get("guerit", false) and empoisonne):
		return "Personne à soigner."
	return ""


## Le facteur d'une statistique pour un combattant de ton côté, d'après les renforts actifs.
static func facteur(actives: Array, c: Dictionary, stat: String) -> float:
	var f := 1.0
	for a in actives:
		var r: Array = CATALOGUE[a["cle"]].get("renfort", [])
		if not r.is_empty() and r[0] == stat and (a["cible"] is String or a["cible"] == c):
			f *= float(r[1])
	return f


static func protege(actives: Array) -> bool:
	for a in actives:
		if CATALOGUE[a["cle"]].has("protege"):
			return true
	return false
