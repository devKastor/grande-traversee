extends RefCounted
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
	"cape_fourrure": ["Cape de fourrure", "torse", {"defense": 6, "pv_max": 10}, "Nordhal",
		"Une cape cousue de la toison d'une Cornebise. Sigrun dit qu'on n'a plus jamais froid, même dans les glaces."],
	"arc_nordhal": ["Arc du Nordhal", "arme", {"attaque": 12, "vitesse": 3}, "Nordhal",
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
	"medaille": ["Médaille des Mirages", "bijou", {"attaque": 3, "defense": 3}, "Arène des Mirages",
		"La médaille de ceux qui ont vaincu l'Arène des Mirages."],
}

## Le butin de la nature, par région : ce qu'un voyageur a pu perdre (chance par victoire).
const CHANCE_NATURE := 0.06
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
]


## L'enchantement : +1 à +3 sur la qualité principale d'une pièce (la première qui est positive).
## Il vit dans aventurier["enchant"][id] ; deux pièces identiques partagent leur enchantement.
const ENCHANT_MAX := 3


static func stat_enchant(id: String) -> String:
	for s in PIECES[id][2]:
		if int(PIECES[id][2][s]) > 0:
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
	return PIECES[id][0] + rune + (" +%d" % n if n > 0 else "")


## Ce qu'un marchand donne pour une pièce : selon ses bonus (les PV comptent moins).
static func valeur(id: String) -> int:
	var v := 6
	for s in PIECES[id][2]:
		v += absi(int(PIECES[id][2][s])) * (1 if s == "pv_max" else 3)
	return v


static func icone(id: String) -> String:
	return "equipement/" + id


## La somme des bonus des pièces portées.
static func bonus(aventurier: Dictionary) -> Dictionary:
	var b := {}
	for emp in aventurier.get("porte", {}):
		var id: String = aventurier["porte"][emp]
		if PIECES.has(id):
			for s in PIECES[id][2]:
				b[s] = int(b.get(s, 0)) + int(PIECES[id][2][s])
			var n := niveau_enchant(aventurier, id)
			if n > 0:
				var s := stat_enchant(id)
				b[s] = int(b.get(s, 0)) + n * (3 if s == "pv_max" else 1)
			if aventurier.get("rune_bodrik", "") == id:    # la rune de Bodrik, gravée au feu du relais
				b["attaque"] = int(b.get("attaque", 0)) + RUNE_BODRIK
	return b


static func texte_bonus(id: String) -> String:
	var l: Array = []
	for s in PIECES[id][2]:
		var v := int(PIECES[id][2][s])
		l.append("%s%d %s" % ["+" if v > 0 else "", v, NOMS_STATS[s]])
	return ", ".join(l)


static func ajouter(aventurier: Dictionary, id: String) -> void:
	if not aventurier.has("equipements"):
		aventurier["equipements"] = []
	aventurier["equipements"].append(id)


static func porter(aventurier: Dictionary, id: String) -> void:
	var emp: String = PIECES[id][1]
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
