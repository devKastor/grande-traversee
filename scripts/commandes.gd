extends RefCounted
## Les quêtes de métier et les commandes du jour, remises à l'atelier.
## Une quête de métier : à chaque rang, un maître demande un ouvrage qui raconte son art ; une fois par partie.
## Une commande du jour : un village demande un ouvrage, renouvelé chaque jour de jeu (une par atelier et par région).
## Les noms des maîtres sont ceux du jeu ; les textes sont provisoires, l'auteur les ajustera.
## Une demande « eq_<pièce> » se remet depuis le paquetage (n'importe quel degré) ; les autres, depuis le sac.

## [métier, rang requis, maître, titre, récit, demande, récompense {pieces, objets, recette, piece}]
const QUETES := [
	["forge", 1, "Kadir", "Le fer des Dents Rouges",
		"« Le fer de là-haut garde la rouille sous le poli. Montre-moi que tu sais le tenir : trois lingots, pas un de travers. »",
		{"sac_lingot_fer": 3}, {"pieces": 40, "recette": "sig_lame_kadir"}],
	["forge", 2, "Kadir", "Les clous de la caravane",
		"« Fadil repart avant la saison des vents. Ses gardes ont besoin d'une cuirasse et de cuivre pour les boucles. »",
		{"eq_cuirasse_fer": 1, "sac_lingot_cuivre": 2}, {"pieces": 90, "recette": "sig_heaume_caravane"}],
	["forge", 3, "Hilde", "Le chant de l'argent",
		"« Chez nous, un maître ne parle pas : il fait chanter l'argent. Apporte-m'en, et du givre pour le tremper. »",
		{"sac_lingot_argent": 2, "sac_pierre_givre": 1}, {"pieces": 200, "recette": "sig_marteau_hilde"}],
	["minage", 1, "Dagna", "La veine rouge",
		"« Une veine, ça se suit à l'oreille. Ramène-moi du fer et du cuivre, je te dirai si tu l'as bien écoutée. »",
		{"sac_fer": 6, "sac_cuivre": 4}, {"pieces": 30, "objets": {"sac_lingot_fer": 2}}],
	["minage", 2, "Brann", "Sous la neige",
		"« Le givre et l'argent dorment sous la même neige. Qui sait les trouver tous les deux sait creuser. »",
		{"sac_pierre_givre": 3, "sac_argent_roche": 4}, {"pieces": 100, "objets": {"sac_eclat_fil": 2}}],
	["alchimie", 1, "Ilyas", "Fièvre au souk",
		"« La fièvre des dunes court au souk. Trois potions, vite : on verra ce que valent tes mains. »",
		{"potions": 3}, {"pieces": 40, "objets": {"sac_fiole": 3}}],
	["alchimie", 2, "Ilyas", "Le remède de la caravane",
		"« Une caravane entière, malade à la fois. Il faut un remède qui soigne tout le monde d'une seule fiole. »",
		{"sac_p_remede": 3, "sac_p_trefle": 2}, {"pieces": 90, "recette": "sig_elixir_ilyas"}],
	["alchimie", 3, "Mirelle", "La lumière en fiole",
		"« Une fiole qui garde la lumière de la veilleuse, c'est tout l'art. Montre-moi la tienne. »",
		{"sac_p_veilleuse": 2, "sac_p_lune": 2}, {"pieces": 200, "objets": {"sac_eclat_etoile": 1}}],
	["herbo", 1, "Nadia", "Les simples de la palmeraie",
		"« Une herboriste connaît ses simples avant ses remèdes. Armoise et fleur de sel, et ne coupe pas la racine. »",
		{"sac_armoise": 5, "sac_sel": 3}, {"pieces": 30, "objets": {"sac_pollen": 3}}],
	["herbo", 2, "Talwë", "La lunaire",
		"« La lunaire ne s'ouvre que pour qui marche doucement. La fougère d'argent, pour qui ne la casse pas. »",
		{"sac_lunaire": 4, "sac_fougere_argent": 2}, {"pieces": 80, "objets": {"sac_veilleuse": 2}}],
	["enchant", 1, "Cassien", "Les runes qui dorment",
		"« Une rune dort tant qu'aucune encre ne la réveille. Fabrique-moi de quoi en réveiller deux. »",
		{"sac_encre_runique": 2}, {"pieces": 60, "piece": "anneau_cassien"}],
	["enchant", 2, "Cassien", "La trame et le Fil",
		"« Les éclats du Fil gardent la trame du monde. Apporte-m'en : je t'apprendrai à graver sans trembler. »",
		{"sac_eclat_fil": 4, "sac_encre_runique": 2}, {"pieces": 150, "objets": {"sac_arcanium": 2}}],
]
## Où se remet une quête : à l'atelier du métier, ou à celui qu'il nourrit (le minage à la forge, l'herboristerie à l'alambic).
const REMISE := {"forge": "forge", "minage": "forge", "alchimie": "alchimie", "herbo": "alchimie", "enchant": "enchant"}

## Les commandes du jour, par atelier : [demande, nombre, rang requis, qui demande]
const COMMANDES := {
	"forge": [["sac_lingot_fer", 2, 1, "La garde"], ["sac_lingot_cuivre", 3, 1, "Un caravanier"], ["sac_fiole", 3, 1, "La guérisseuse"],
		["eq_casque_cuivre", 1, 1, "Un éclaireur"], ["eq_epee_fer", 1, 1, "Une jeune chasseuse"], ["sac_lingot_arcanium", 1, 2, "Un arcaniste"],
		["sac_lingot_argent", 2, 1, "Un orfèvre"], ["eq_plastron", 1, 2, "Le capitaine de la garde"]],
	"alchimie": [["potions", 2, 1, "La guérisseuse"], ["sac_p_trefle", 2, 1, "Un berger"], ["sac_the", 2, 1, "Un marchand fatigué"],
		["sac_p_remede", 2, 2, "Une caravane"], ["sac_p_lotus", 2, 2, "Les pêcheurs"], ["sac_p_lichen", 2, 1, "Un veilleur de nuit"],
		["sac_p_algue", 2, 1, "Une marinière"]],
	"enchant": [["sac_encre_runique", 1, 2, "Un copiste"], ["sac_eclat_fil", 2, 1, "Un arcaniste"]],
}


static func fait(etat: Dictionary, q: Array) -> bool:
	return etat.has("qm_%s_%d" % [q[0], q[1]])


## Les quêtes de métier à remettre à cet atelier : celles dont le rang est atteint et qui ne sont pas faites.
static func quetes(etat: Dictionary, atelier: String) -> Array:
	return QUETES.filter(func(q): return REMISE[q[0]] == atelier and int(etat.get(q[0] + "_rang", 0)) >= int(q[1]) and not fait(etat, q))


## La commande du jour de cet atelier dans cette région (ou [] si elle est déjà remise ou si rien n'est à ta portée).
static func commande(etat: Dictionary, atelier: String, region: String, jour: int) -> Array:
	if etat.has(cle_commande(atelier, region, jour)):
		return []
	var possibles: Array = COMMANDES.get(atelier, []).filter(func(c): return int(etat.get(atelier + "_rang", 0)) >= int(c[2]))
	if possibles.is_empty():
		return []
	return possibles[absi(hash("%s%s%d" % [atelier, region, jour])) % possibles.size()]


static func cle_commande(atelier: String, region: String, jour: int) -> String:
	return "cmd_%s_%s_%d" % [atelier, region, jour]


## Combien on en a : dans le sac, ou au paquetage (pièces non portées) pour « eq_… ».
static func possede(etat: Dictionary, aventurier: Dictionary, cle: String) -> int:
	if cle.begins_with("eq_"):
		var b := cle.substr(3)
		return aventurier.get("equipements", []).filter(func(id): return str(id).get_slice("#", 0) == b).size()
	return int(etat.get(cle, 0))


static func peut_remettre(etat: Dictionary, aventurier: Dictionary, demande: Dictionary) -> bool:
	for cle in demande:
		if possede(etat, aventurier, cle) < int(demande[cle]):
			return false
	return true


## Retire la demande du sac et du paquetage (les pièces de plus bas degré d'abord).
static func retirer(etat: Dictionary, aventurier: Dictionary, demande: Dictionary) -> void:
	for cle in demande:
		if cle.begins_with("eq_"):
			for _i in int(demande[cle]):
				var l: Array = aventurier["equipements"].filter(func(id): return str(id).get_slice("#", 0) == cle.substr(3))
				l.sort_custom(func(a, b): return int(str(a).get_slice("#", 2)) < int(str(b).get_slice("#", 2)))
				aventurier["equipements"].erase(l[0])
		else:
			etat[cle] = int(etat.get(cle, 0)) - int(demande[cle])


## La récompense d'une commande : selon ce qu'elle demande, et parfois un matériau rare.
static func gain_commande(c: Array) -> int:
	return 12 * int(c[1]) * (2 if str(c[0]).begins_with("eq_") else 1) * int(c[2])


## Ce que rend une pièce démontée : la moitié de ses matériaux de forge (au moins un lingot de fer),
## et pour une pièce rare ou mieux, un éclat du Fil ; épique ou mieux, un éclat d'arcanium en plus.
static func demontage(id: String, forge: Array) -> Dictionary:
	var b := id.get_slice("#", 0)
	var deg := int(id.get_slice("#", 2)) if id.contains("#") else 0
	var r := {}
	for f in forge:
		if f[0] == b:
			for cle in f[1]:
				r[cle] = ceili(int(f[1][cle]) / 2.0)
	if r.is_empty():
		r["sac_lingot_fer"] = 1
	if deg >= 2:
		r["sac_eclat_fil"] = int(r.get("sac_eclat_fil", 0)) + 1
	if deg >= 3:
		r["sac_arcanium"] = int(r.get("sac_arcanium", 0)) + 1
	return r
