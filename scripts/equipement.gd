extends RefCounted
const Rarete = preload("res://scripts/rarete.gd")
## L'équipement de l'aventurier : six emplacements, des pièces qui ajoutent des statistiques.
## L'état vit dans monde.aventurier_etat : « equipements » (les pièces possédées, non portées)
## et « porte » (emplacement -> pièce portée).

const EMPLACEMENTS := [["arme", "Arme"], ["tete", "Tête"], ["torse", "Torse"], ["mains", "Mains"],
	["pieds", "Pieds"], ["bijou", "Bijou"]]
const NOMS_STATS := {"attaque": "Attaque", "defense": "Défense", "vitesse": "Vitesse", "pv_max": "PV"}

## id -> [nom, emplacement, bonus, provenance, texte]
const PIECES := {
	"dague": ["Dague des Exilés", "arme", {"attaque": 2}, "Halle d'Ambiosse",
		"Une lame courte, forgée sur le continent avant l'exil. Les Exilés en offrent une aux voyageurs."],
	"epee_fer": ["Épée de fer rouge", "arme", {"attaque": 5}, "forge",
		"Le fer des Dents Rouges garde une teinte de rouille sous le poli. Elle ne s'émousse pas."],
	"lame_arcanium": ["Lame d'arcanium", "arme", {"attaque": 9, "vitesse": 2}, "forge",
		"Des veines violettes courent dans l'acier. Elle vibre quand une créature défaite approche."],
	"cimeterre": ["Cimeterre ensablé", "arme", {"attaque": 7, "vitesse": 1}, "Ruines de Tal-Ashir",
		"Une arme des gardes de Tal-Ashir, restée des siècles sous le sable. Le fil est intact."],
	"lance_vents": ["Lance du clan des Vents", "arme", {"attaque": 5, "vitesse": 2}, "Steppes d'Orvent",
		"Une lance de chasse légère, frêne et pierre taillée. Korrun la donne à qui a chassé avec le clan."],
	"turban": ["Chapeau des sables", "tete", {"defense": 1, "vitesse": 1}, "souk",
		"Large et pointu, il garde la tête à l'ombre. Les caravaniers jurent qu'il porte chance."],
	"casque_cuivre": ["Casque de cuivre", "tete", {"defense": 2, "pv_max": 4}, "forge",
		"Il chauffe au soleil, mais il arrête les coups."],
	"masque": ["Heaume du Gardien", "tete", {"defense": 4, "pv_max": 6}, "Ruines de Tal-Ashir",
		"Le heaume d'un gardien de pierre. Il est plus léger qu'il n'en a l'air."],
	"tunique": ["Tunique de lin", "torse", {"defense": 1, "pv_max": 4}, "souk",
		"Fraîche le jour, chaude la nuit. Tissée par les Marcheurs."],
	"cuirasse_fer": ["Cuirasse cloutée", "torse", {"defense": 3, "pv_max": 6}, "forge",
		"Du cuir épais et des clous de cuivre. Souple, solide."],
	"ecailles_paria": ["Cotte d'écailles du paria", "torse", {"defense": 5, "pv_max": 8, "vitesse": 1}, "forge",
		"Les écailles que Khamsin a laissées dans son nid, cousues sur du fer. Légère, et froide comme son ombre."],
	"plastron": ["Plastron des Dents Rouges", "torse", {"defense": 6, "pv_max": 10, "vitesse": -1}, "forge",
		"Trois lingots de fer rouge martelés en écailles. Lourd, mais rien ne passe."],
	"gantelets": ["Gants de caravanier", "mains", {"attaque": 1, "defense": 1}, "souk",
		"Ils tiennent les rênes, les cordes et les épées."],
	"gants_cuir": ["Gantelets de fer", "mains", {"attaque": 2, "defense": 2}, "forge",
		"Des plaques de fer sur le dos de la main : un poing qui frappe comme un marteau."],
	"sandales": ["Sandales de corde", "pieds", {"vitesse": 2}, "souk", "Légères. Le sable ne s'y accroche pas."],
	"bottes": ["Bottes du Gardien", "pieds", {"vitesse": 2, "defense": 2}, "Ruines de Tal-Ashir",
		"Elles ont marché mille ans dans la même salle. Elles ont envie de voir du pays."],
	"amulette": ["Amulette solaire", "bijou", {"pv_max": 8, "defense": 1}, "souk",
		"Un soleil de cuivre, symbole de Numara. Les Adorateurs disent qu'il réchauffe le cœur des blessés."],
	"anneau": ["Anneau ensablé", "bijou", {"attaque": 2, "vitesse": 2}, "Ruines de Tal-Ashir",
		"Un anneau d'argent terni, gravé d'un mot que plus personne ne sait lire."],
	"perle_source": ["Perle de la source", "bijou", {"pv_max": 10, "defense": 2}, "Citernes englouties",
		"Une perle d'eau qui ne sèche jamais. Elle bat doucement, comme un cœur."],
	"baton_aieul": ["Bâton de l'Aïeul", "arme", {"attaque": 8, "pv_max": 6}, "Racines de l'Aïeul",
		"Un rameau de l'Aïeul, tombé quand la ronce s'est fanée. Il pousse encore un peu, la nuit."],
	"tunique_fougere": ["Tunique de fougère", "torse", {"defense": 4, "pv_max": 8, "vitesse": 1}, "Racines de l'Aïeul",
		"Tressée de fougère d'argent par une main de Sylvain. Elle ne fait aucun bruit dans le sous-bois."],
	"gants_ecorce": ["Gants d'écorce", "mains", {"attaque": 2, "defense": 3}, "Racines de l'Aïeul",
		"De l'écorce assouplie à la sève. Ils tiennent la serpe comme l'épée."],
	"hache_khazdur": ["Hache de Khazdur", "arme", {"attaque": 9, "defense": 1}, "forge",
		"Une hache naine à double tranchant, l'argent-de-roche sur le fil. Elle ne s'émousse pas sur la pierre."],
	"heaume_givre": ["Heaume de givre", "tete", {"defense": 5, "pv_max": 8}, "forge",
		"La pierre de givre fondue dans l'argent : un heaume qui reste froid même au feu. Œuvre de maître."],
	"marteau_fil": ["Marteau du Fil", "arme", {"attaque": 10, "pv_max": 4, "vitesse": -1}, "mine de l'est",
		"Un marteau de mineur pris dans la veine refermée. Sa tête garde une lueur violette qui ne s'éteint pas."],
	"bottes_ferrees": ["Bottes ferrées", "pieds", {"defense": 3, "vitesse": 1}, "mine de l'est",
		"Des bottes de mineur à semelle de fer. On ne glisse ni sur la glace ni sur le gravier."],
	"torche_galeries": ["Torche des galeries", "bijou", {"pv_max": 6, "vitesse": 2}, "mine de l'est",
		"Une torche de mineur qui brûle sans fumée. Les Nains disent qu'elle éclaire aussi le courage."],
	"chapeau_azur": ["Chapeau d'azur", "tete", {"defense": 3, "pv_max": 6, "vitesse": 1}, "Voûtes du Fil",
		"Un chapeau d'arcaniste brodé de runes. Il ne protège pas beaucoup la tête, mais il éclaircit les idées."],
	"robe_trame": ["Robe de la trame", "torse", {"defense": 6, "pv_max": 8}, "Voûtes du Fil",
		"Une robe tissée d'un fil qui luit à peine. Les coups glissent dessus comme sur de l'eau."],
	"grimoire_azur": ["Grimoire d'azur", "arme", {"attaque": 11, "vitesse": 2}, "Voûtes du Fil",
		"Le livre du Tisserand, couvert de runes qui se remettent en ordre quand on le tient. Il frappe comme une lame."],
	"cape_fourrure": ["Cape de fourrure", "torse", {"defense": 6, "pv_max": 10}, "Guet du Nord",
		"Une cape cousue de la toison d'une Cornebise. Astrid dit qu'on n'a plus jamais froid, même dans les glaces."],
	"arc_nordhal": ["Arc du Nordhal", "arme", {"attaque": 12, "vitesse": 3}, "Guet du Nord",
		"Un arc de bois de sapin et de corne, tendu d'un nerf de Cornebise. Ses flèches portent une pointe de dard de Scorgivre."],
	"collier_givre": ["Collier de givre", "bijou", {"defense": 4, "pv_max": 8, "vitesse": 1}, "Caverne figée",
		"Un collier de chasseur, pris dans la glace depuis des générations. La perle centrale ne fond jamais."],
	"bottes_fourrees": ["Bottes fourrées", "pieds", {"defense": 4, "vitesse": 2}, "Caverne figée",
		"Des bottes de cuir doublées de fourrure. On y marche sur la glace comme sur la terre."],
	"hache_hiver": ["Hache d'hiver", "arme", {"attaque": 13, "defense": 2}, "Caverne figée",
		"La hache d'un ancien jarl, retrouvée au fond des glaces. Son fil reste froid, même au feu."],
	"cape_eclaireur": ["Cape d'éclaireur", "torse", {"defense": 7, "vitesse": 3, "pv_max": 6}, "Faille aux Disparus",
		"La cape grise des éclaireurs du Conclave. Elle sent la cendre et le vent des marches ; on la porte pour ceux qui ne l'ont plus."],
	"anneau_echo": ["Anneau de l'écho", "bijou", {"attaque": 4, "vitesse": 3}, "Faille aux Disparus",
		"Une perle noire sertie d'argent terni. Parfois, elle murmure ; ce n'est jamais ta voix."],
	"plume_relayeuse": ["Plume de relayeuse", "bijou", {"vitesse": 5, "attaque": 1}, "le relais du désert",
		"Une plume fauve liée d'un cordon vert, la couleur des relais d'Orvent. Les relayeurs la donnent à qui a couru pour eux."],
	"collier_coquilles": ["Collier de coquilles", "bijou", {"defense": 2, "vitesse": 1, "pv_max": 12}, "les Dents Rouges",
		"Cinq coquillages fossiles tirés du fer, enfilés par Dagna sur un lacet de cuir. Ils sentent encore, dit-elle, une mer qui n'est plus."],
	"lampe_porteur": ["Lampe de porteur", "bijou", {"defense": 3, "vitesse": 3, "pv_max": 8}, "les fissures",
		"Une lampe des anciens porteurs, trouvée sous la quatrième borne. Vide d'huile, elle garde pourtant une lueur bleue."],
	"broche_aubert": ["Broche d'Aubert", "bijou", {"attaque": 5, "defense": 5, "pv_max": 10}, "le Seuil",
		"La broche d'un éclaireur revenu d'en bas. Aubert te l'a donnée sans un mot ; elle est froide, et elle te rassure."],
	"lame_seuil": ["Lame du seuil", "arme", {"attaque": 15, "vitesse": 2}, "Faille aux Disparus",
		"Un éclat de l'Envers serti sur une garde d'éclaireur. Il ne brûle plus la main qui le tient ; personne ne sait pourquoi."],
	"lame_kadir": ["Lame de Kadir", "arme", {"attaque": 6, "vitesse": 2}, "forge",
		"La lame que Kadir apprend à ses apprentis : fine, longue, trempée deux fois dans l'eau de l'oued."],
	"heaume_caravane": ["Heaume de caravanier", "tete", {"defense": 3, "pv_max": 6, "vitesse": 1}, "forge",
		"Cuivre et cuir, une visière contre le sable. Les gardes de Fadil le portent jusqu'au relais."],
	"marteau_hilde": ["Marteau de Hilde", "arme", {"attaque": 8, "defense": 2, "pv_max": 4}, "forge",
		"La tête d'argent-de-roche chante à chaque coup. Hilde n'en forge qu'un par maître."],
	"anneau_cassien": ["Anneau de Cassien", "bijou", {"attaque": 3, "vitesse": 3, "pv_max": 6}, "la Tour d'Azur",
		"Une rune réveillée sous la pierre bleue. Cassien dit qu'elle se souvient de qui l'a gravée."],
	"medaille": ["Médaille des Mirages", "bijou", {"attaque": 3, "defense": 3}, "Arène des Mirages",
		"La médaille de ceux qui ont vaincu l'Arène des Mirages."],
}

## Le butin de la nature, par région : ce qu'un voyageur a pu perdre (chance par victoire).
const CHANCE_NATURE := 0.04
const NATURE := {"hurlante": ["dague", "sandales"], "sablerive": ["gantelets", "turban", "tunique"]}
## Ce que vend le souk de Saïna : [pièce, prix]
const SOUK := [["sandales", 30], ["tunique", 35], ["turban", 45], ["gantelets", 40], ["amulette", 120]]
## Ce que forge Kadir : [pièce, ingrédients, rang requis]
const FORGE := [
	["epee_fer", {"sac_lingot_fer": 2, "sac_lingot_cuivre": 1}, 1],
	["casque_cuivre", {"sac_lingot_cuivre": 2}, 1],
	["cuirasse_fer", {"sac_lingot_cuivre": 1, "sac_lingot_fer": 1}, 1],
	["gants_cuir", {"sac_lingot_fer": 1, "sac_lingot_cuivre": 1}, 1],
	["plastron", {"sac_lingot_fer": 3}, 2],
	["lame_arcanium", {"sac_lingot_arcanium": 2, "sac_lingot_fer": 1}, 2],
	["ecailles_paria", {"sac_ecaille": 4, "sac_lingot_fer": 1}, 2],
	["hache_khazdur", {"sac_lingot_argent": 2, "sac_lingot_fer": 1}, 2],
	["heaume_givre", {"sac_pierre_givre": 2, "sac_lingot_argent": 1}, 3],
	# Les pièces de signature, apprises par les quêtes de métier (4e case : la clé de la recette).
	["lame_kadir", {"sac_lingot_fer": 2, "sac_lingot_cuivre": 1}, 1, "sig_lame_kadir"],
	["heaume_caravane", {"sac_lingot_cuivre": 2, "sac_lingot_fer": 1}, 2, "sig_heaume_caravane"],
	["marteau_hilde", {"sac_lingot_argent": 3, "sac_pierre_givre": 1}, 3, "sig_marteau_hilde"],
]
## Les pièces sans icône propre : celle d'une pièce voisine.
const ICONES := {"lame_kadir": "epee_fer", "heaume_caravane": "casque_cuivre", "marteau_hilde": "marteau_fil", "anneau_cassien": "anneau"}


## La rareté de l'équipement (même échelle que les objets : `rarete.gd`). Une pièce forgée ou trouvée
## naît à un niveau (celui du héros) et à un degré : son id devient « base#niveau#degré » (ex. « epee_fer#12#2 »).
## Ses statistiques suivent alors le profil de la pièce de base : budget = (1,5 + 0,3 × niveau) × facteur du degré.
## Les pièces uniques (quêtes, donjons nommés) gardent leurs valeurs écrites à la main et leur id simple.
const FACTEURS := [1.0, 1.25, 1.55, 1.9, 2.4]
const NIVEAU_LEGENDAIRE := 50    # aucune pièce légendaire avant ce niveau, où qu'on la cherche
## Chances [commun, normal, rare, épique, légendaire] de la forge, par tranche de niveau du héros : [jusqu'au niveau, chances]
const FORGE_CHANCES := [
	[10, [0.85, 0.15, 0.0, 0.0, 0.0]],
	[20, [0.55, 0.35, 0.10, 0.0, 0.0]],
	[30, [0.30, 0.40, 0.25, 0.05, 0.0]],
	[40, [0.15, 0.35, 0.35, 0.15, 0.0]],
	[49, [0.05, 0.25, 0.42, 0.28, 0.0]],
	[999, [0.0, 0.20, 0.40, 0.32, 0.08]],
]
const NATURE_CHANCES := [0.80, 0.18, 0.02, 0.0, 0.0]     # ce qu'un voyageur a perdu : surtout du commun
const DONJON_CHANCES := [0.35, 0.35, 0.22, 0.08, 0.0]    # coffres et gardiens : jusqu'à l'épique
const DECALAGE_RANG := 0.10    # chaque rang de forgeron au-delà d'apprenti fait monter cette part d'un degré


static func base(id: String) -> String:
	return id.get_slice("#", 0)


static func existe(id: String) -> bool:
	return PIECES.has(base(id))


static func creer(b: String, niveau: int, deg: int) -> String:
	if niveau < NIVEAU_LEGENDAIRE:
		deg = mini(deg, 3)
	return "%s#%d#%d" % [b, maxi(1, niveau), clampi(deg, 0, 4)]


static func niveau_objet(id: String) -> int:
	return int(id.get_slice("#", 1)) if id.contains("#") else 0


## Le degré : celui de l'instance ; une pièce unique est rare, une pièce du souk ou de la forge sans instance, commune.
static func degre(id: String) -> int:
	if id.contains("#"):
		return int(id.get_slice("#", 2))
	return 0 if PIECES[id][3] in ["souk", "forge"] or NATURE.values().any(func(l): return id in l) else 2


static func couleur(id: String) -> Color:
	return Rarete.DEGRES[degre(id)][2]


static func nom_degre(id: String) -> String:
	return Rarete.DEGRES[degre(id)][1]


## Les statistiques d'une pièce (instance : selon son niveau et son degré).
static func stats(id: String) -> Dictionary:
	var b: Dictionary = PIECES[base(id)][2]
	if not id.contains("#"):
		return b
	var budget: float = (1.5 + 0.3 * niveau_objet(id)) * FACTEURS[degre(id)]
	var poids := 0.0
	for st in b:
		if int(b[st]) > 0:
			poids += float(b[st]) / (3.0 if st == "pv_max" else 1.0)
	var out := {}
	for st in b:
		var v := float(b[st])
		if v <= 0.0:
			out[st] = int(v)
		else:
			var part: float = v / (3.0 if st == "pv_max" else 1.0) / poids * budget
			out[st] = maxi(1, roundi(part * (3.0 if st == "pv_max" else 1.0)))
	return out


## [nom, emplacement, statistiques, provenance, texte] : la pièce telle qu'elle est.
static func piece(id: String) -> Array:
	var p: Array = PIECES[base(id)].duplicate()
	p[2] = stats(id)
	return p


## Tire un degré selon des chances [commun…légendaire] (x entre 0 et 1, passé pour les tests).
static func tirer_degre(chances: Array, x: float) -> int:
	var cumul := 0.0
	for d in chances.size():
		cumul += float(chances[d])
		if x < cumul:
			return d
	return 0


## Les chances de la forge pour un héros de ce niveau et un forgeron de ce rang (1 apprenti, 2 compagnon, 3 maître).
static func chances_forge(niveau: int, rang: int) -> Array:
	var c: Array = []
	for t in FORGE_CHANCES:
		if niveau <= int(t[0]):
			c = (t[1] as Array).duplicate()
			break
	for _i in maxi(0, rang - 1):    # le savoir-faire fait monter une part de chaque degré vers le suivant
		for d in range(3, -1, -1):
			var part: float = c[d] * DECALAGE_RANG
			c[d] -= part
			c[d + 1] += part
	if niveau < NIVEAU_LEGENDAIRE:
		c[3] += c[4]
		c[4] = 0.0
	return c


## Ce que la forge ou la nature donnent : une pièce à la mesure du héros.
static func forger(b: String, niveau: int, rang: int, x: float) -> String:
	return creer(b, niveau, tirer_degre(chances_forge(niveau, rang), x))


## Les pièces qui se trouvent partout (souk, forge, nature) : celles que la nature et les donjons font naître.
static func courantes() -> Array:
	var l: Array = []
	for id in PIECES:
		if PIECES[id][3] in ["souk", "forge"] or NATURE.values().any(func(n): return id in n):
			l.append(id)
	return l


## « Épée de fer rouge (rare, niveau 12) » : pour les messages.
static func annonce(aventurier: Dictionary, id: String) -> String:
	if not id.contains("#"):
		return nom(aventurier, id)
	return "%s (%s, niveau %d)" % [nom(aventurier, id), nom_degre(id).to_lower(), niveau_objet(id)]


static func trouver(b: String, niveau: int, donjon: bool, x: float) -> String:
	return creer(b, niveau, tirer_degre(DONJON_CHANCES if donjon else NATURE_CHANCES, x))


## L'infobulle d'une pièce : son nom, son degré, ce qu'elle donne, son histoire.
static func fiche(aventurier: Dictionary, id: String) -> String:
	var p := piece(id)
	var emp := ""
	for e in EMPLACEMENTS:
		if e[0] == p[1]:
			emp = e[1]
	var niv := " · niveau %d" % niveau_objet(id) if id.contains("#") else " · pièce unique"
	return "%s\n%s · %s%s\n%s\n\n%s" % [nom(aventurier, id), nom_degre(id), emp, niv, texte_bonus(id), p[4]]


## L'enchantement : +1 à +3 sur la qualité principale d'une pièce (la première qui est positive).
## Il vit dans aventurier["enchant"][id] ; deux pièces identiques partagent leur enchantement.
const ENCHANT_MAX := 3


static func stat_enchant(id: String) -> String:
	var b := stats(id)
	for s in b:
		if int(b[s]) > 0:
			return s
	return "defense"


static func niveau_enchant(aventurier: Dictionary, id: String) -> int:
	return int(aventurier.get("enchant", {}).get(id, 0))


## Pour passer au niveau n : n encres runiques et n éclats du Fil.
static func cout_enchant(n: int) -> Dictionary:
	return {"sac_encre_runique": n, "sac_eclat_fil": n}


static func enchanter(aventurier: Dictionary, id: String) -> void:
	if not aventurier.has("enchant"):
		aventurier["enchant"] = {}
	aventurier["enchant"][id] = mini(ENCHANT_MAX, niveau_enchant(aventurier, id) + 1)


const RUNE_BODRIK := 2    # d'attaque, sur une seule arme, pour toujours


static func nom(aventurier: Dictionary, id: String) -> String:
	var n := niveau_enchant(aventurier, id)
	var rune := " à rune" if aventurier.get("rune_bodrik", "") == id else ""    # « à rune » : juste au masculin comme au féminin
	return PIECES[base(id)][0] + rune + (" +%d" % n if n > 0 else "")


## Ce qu'un marchand donne pour une pièce : selon ses bonus (les PV comptent moins).
static func valeur(id: String) -> int:
	var v := 6
	var b := stats(id)
	for s in b:
		v += absi(int(b[s])) * (1 if s == "pv_max" else 3)
	return roundi(v * (1.0 + degre(id) * 0.5))


static func icone(id: String) -> String:
	return "equipement/" + ICONES.get(base(id), base(id))


## La somme des bonus des pièces portées.
static func bonus(aventurier: Dictionary) -> Dictionary:
	var b := {}
	for emp in aventurier.get("porte", {}):
		var id: String = aventurier["porte"][emp]
		if existe(id):
			var st := stats(id)
			for s in st:
				b[s] = int(b.get(s, 0)) + int(st[s])
			var n := niveau_enchant(aventurier, id)
			if n > 0:
				var s := stat_enchant(id)
				b[s] = int(b.get(s, 0)) + n * (3 if s == "pv_max" else 1)
			if aventurier.get("rune_bodrik", "") == id:    # la rune de Bodrik, gravée au feu du relais
				b["attaque"] = int(b.get("attaque", 0)) + RUNE_BODRIK
	return b


static func texte_bonus(id: String) -> String:
	var l: Array = []
	var b := stats(id)
	for s in b:
		var v := int(b[s])
		l.append("%s%d %s" % ["+" if v > 0 else "", v, NOMS_STATS[s]])
	return ", ".join(l)


static func ajouter(aventurier: Dictionary, id: String) -> void:
	if not aventurier.has("equipements"):
		aventurier["equipements"] = []
	aventurier["equipements"].append(_libre(aventurier, id))


## Deux pièces forgées pareilles (même pièce, niveau, degré) ne doivent pas porter le même nom : l'atelier
## n'en montrait qu'une, et la rune gravée sur l'une allait à toutes. La copie reçoit un numéro (« #2 »…),
## que rien n'affiche : niveau et degré se lisent toujours aux mêmes places.
static func _libre(aventurier: Dictionary, id: String) -> String:
	if not id.contains("#"):
		return id    # une pièce unique ou du souk : son nom suffit
	var pris: Array = aventurier.get("equipements", []) + aventurier.get("porte", {}).values()
	if not pris.has(id):
		return id
	var racine := "#".join(id.split("#").slice(0, 3))
	var k := 2
	while pris.has("%s#%d" % [racine, k]):
		k += 1
	return "%s#%d" % [racine, k]


## Les parties d'avant : les doublons du paquetage reçoivent leur numéro, avec la rune qu'ils semblaient porter.
static func distinguer(aventurier: Dictionary) -> void:
	var l: Array = aventurier.get("equipements", [])
	var vus: Array = aventurier.get("porte", {}).values()
	for i in l.size():
		if vus.has(l[i]) and str(l[i]).contains("#"):
			var avant: String = l[i]
			l[i] = ""
			aventurier["equipements"] = l
			l[i] = _libre(aventurier, avant)
			if niveau_enchant(aventurier, avant) > 0:
				aventurier["enchant"][l[i]] = niveau_enchant(aventurier, avant)
		vus.append(l[i])


static func porter(aventurier: Dictionary, id: String) -> void:
	var emp: String = PIECES[base(id)][1]
	if not aventurier.has("porte"):
		aventurier["porte"] = {}
	var avant = aventurier["porte"].get(emp)
	aventurier["equipements"].erase(id)
	if avant != null:
		aventurier["equipements"].append(avant)
	aventurier["porte"][emp] = id


static func retirer(aventurier: Dictionary, emp: String) -> void:
	var id = aventurier.get("porte", {}).get(emp)
	if id != null:
		aventurier["porte"].erase(emp)
		ajouter(aventurier, id)
