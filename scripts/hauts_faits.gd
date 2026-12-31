extends RefCounted
## Les hauts faits : ce que l'aventurier a accompli, lu dans l'état de la partie (les compteurs de `quetes`).
## Chacun a une icône, un titre, un texte ; certains donnent un titre à porter à côté du nom.
## Un haut fait par zone complétée : toutes ses quêtes, ses créatures vues, ses objets lus.

const Quetes = preload("res://scripts/quetes.gd")

## Le nom des zones, dans l'ordre du voyage.
const ZONES := {"hurlante": "La Hurlante", "sablerive": "Sablerive", "nefra": "Néfra", "orvent": "Orvent",
	"elenwe": "Elenwë", "khazdur": "Khazdur", "azurea": "Azuréa", "nordhal": "le Guet du Nord",
	"septmers": "les Sept Mers", "conclave": "le Conclave", "marches": "les marches de la Brèche"}
## Les objets à lire de chaque zone (leurs id, comme dans donnees/lectures.json).
const LECTURES_ZONE := {"hurlante": ["carte_exil", "registre_familles", "registre_aveux", "cogue_journal", "lettre_maelle"], "sablerive": ["livre_caravane", "conte_fadil", "empreintes_khamsin", "cogue_registre"],
	"orvent": ["cogue_borne"],
	"elenwe": ["cernes_aieul"], "khazdur": ["enclume_ancetres"], "azurea": ["metier_fil"], "nordhal": ["boucliers"],
	"septmers": ["carte_marine", "cloche_tempetes", "cogue_epave", "lettre_annaig_1", "lettre_annaig_2"], "conclave": ["six_pierres"], "marches": ["liste_disparus", "croquis_tilda", "plans_merrick", "frise_porteurs", "borne_quatre"]}
## Le titre que donne chaque zone complétée.
const TITRES_ZONE := {"hurlante": "Ami des Exilés", "sablerive": "Marcheur des dunes", "nefra": "Gardien de l'oasis",
	"orvent": "Frère des Vents", "elenwe": "Ami de la Sylve", "khazdur": "Ami de l'Enclume", "azurea": "Lecteur du Fil",
	"nordhal": "Guerrier d'honneur", "septmers": "Enfant de la Houle", "conclave": "Voix du Conclave",
	"marches": "Éclaireur des marches"}

## [id, icône, nom, texte, clé, seuil, titre] : débloqué quand int(état[clé]) >= seuil.
const LISTE := [
	["chanceux", "eclat_fil", "Main heureuse", "Trouver un objet rare ou mieux sur une créature ou dans un coffre.", "rares_trouves", 1, ""],
	["tresorier", "eclat_fil", "Pie voleuse", "Trouver dix objets rares ou mieux.", "rares_trouves", 10, "la Pie"],
	["guetteur_etoiles", "eclat_etoile", "Guetteur d'étoiles", "Ramasser trois éclats d'étoiles filantes.", "eclats_etoile", 3, ""],
	["astronome", "eclat_etoile", "Astronome", "Ramasser dix éclats d'étoiles filantes.", "eclats_etoile", 10, "l'Astronome"],
	["lecteur_ciel", "eclat_etoile", "Lecteur de ciel", "Reconnaître cinq constellations à la lunette.", "constellations", 5, ""],
	["duelliste", "piece", "Duelliste", "Gagner un duel d'aventuriers.", "duels_gagnes", 1, ""],
	["fine_lame", "piece", "Fine lame", "Gagner dix duels d'aventuriers.", "duels_gagnes", 10, "la Fine Lame"],
	["premier_pas", "lieu", "Premiers pas", "Poser le pied sur l'Illgarde.", "traversee", 2, ""],
	["rite", "journal", "Lié à Ovox", "Accomplir le rite de passage des Exilés.", "rite", 3, ""],
	["voyageur", "lieu", "Voyageur", "Visiter trois régions.", "regions_vues", 3, ""],
	["grand_voyageur", "lieu", "Grand voyageur", "Visiter six régions.", "regions_vues", 6, ""],
	["traversee", "lieu", "La Grande Traversée", "Visiter les onze régions connues.", "regions_vues", 11, "le Voyageur"],
	["curieux", "lieu", "Curieux", "Découvrir 15 lieux.", "lieux_vus", 15, ""],
	["cartographe", "lieu", "Cartographe", "Découvrir 50 lieux.", "lieux_vus", 50, "le Cartographe"],
	["observateur", "dragon", "Observateur", "Voir 10 espèces de créatures.", "especes_vues", 10, ""],
	["naturaliste", "dragon", "Naturaliste", "Voir 30 espèces de créatures.", "especes_vues", 30, ""],
	["savant", "dragon", "Savant des bêtes", "Voir 60 espèces de créatures.", "especes_vues", 60, "le Savant"],
	["bestiaire", "dragon", "Le bestiaire d'Héréga", "Voir 85 espèces de créatures.", "especes_vues", 85, "Maître du bestiaire"],
	["compagnon", "dragon", "Un compagnon", "Être suivi par une créature.", "compagnons", 1, ""],
	["equipe", "dragon", "Une équipe", "Être suivi par six créatures.", "compagnons", 6, ""],
	["eleveur", "dragon", "Éleveur", "Réunir vingt créatures, équipe et ranch compris.", "compagnons", 20, "l'Éleveur"],
	["sceau1", "piece", "Le premier sceau", "Obtenir un Sceau des peuples.", "sceaux", 1, ""],
	["sceau3", "piece", "Trois peuples", "Obtenir trois Sceaux des peuples.", "sceaux", 3, ""],
	["sceau6", "piece", "Les six peuples", "Obtenir les six Sceaux des peuples.", "sceaux", 6, "Porteur des six sceaux"],
	["ligue", "piece", "La Ligue", "Vaincre les cinq Gardiens du Conclave.", "gardiens_gagnes", 5, ""],
	["acte1", "journal", "Fin du premier acte", "Voir Ovox au-dessus du dais.", "acte1", 1, "Champion du Conclave"],
	["tal_ashir", "eclat_envers", "Les Ruines de Tal-Ashir", "Vaincre le Gardien des ruines.", "tal_ashir_boss", 1, ""],
	["citernes", "eclat_envers", "Les Citernes englouties", "Apaiser la Gardienne des citernes.", "citernes_boss", 1, ""],
	["racines", "eclat_envers", "Les Racines de l'Aïeul", "Faner la ronce sous l'Aïeul.", "racines_boss", 1, ""],
	["mine_est", "eclat_envers", "La mine de l'est", "Faire taire ce qui grattait dans la mine.", "mine_est_boss", 1, ""],
	["voutes", "eclat_envers", "Les Voûtes du Fil", "Arrêter le Tisserand.", "voutes_boss", 1, ""],
	["caverne", "eclat_envers", "La Caverne figée", "Briser le Cœur figé.", "caverne_givre_boss", 1, ""],
	["faille", "eclat_envers", "La Faille aux Disparus", "Faire taire l'Appeleur.", "faille_envers_boss", 1, "Celui qui revient"],
	["sous_le_seuil", "eclat_envers", "Sous le seuil", "Ramener Aubert du Seuil.", "seuil", 2, "Celui qui ramène"],
	["mana_sauvage", "eclat_fil", "Mana sauvage", "Vaincre le cœur du Seuil sous chacun des trois mana instables.", "seuil_manas", 3, "Dompteur de mana"],
	["vent_d_ouest", "equipement/plume_relayeuse", "Plus vite que le vent d'ouest", "Battre Yselle à la course sur la grève de Sablerive.", "course_greve_gagnee", 1, "Vent d'ouest"],
	["quatre_cogues", "journal", "Les quatre cogues", "Lire l'histoire des quatre cogues des Exilés, et l'entendre finir chez Maëlle.", "cogues_recit", 1, ""],
	["souffles", "journal", "Lecteur de souffles", "Reconnaître le souffle des trois flammes de port.", "souffles", 3, ""],
	["sans_retour", "journal", "Veilleur de la Sans-Retour", "Déposer une poignée d'herbe à la borne des bergers, une nuit de veillée du clan.", "herbe_sans_retour", 1, ""],
	["deux_rives", "journal", "Entre deux rives", "Porter les trois lettres d'Annaig et de Maëlle, entre Varech et Ambiosse.", "lettres_portees", 3, ""],
	["noctambule", "lune", "Noctambule", "Apprivoiser toutes les créatures qui ne sortent que la nuit.", "noctambule", 1, "le Noctambule"],
	["temoin_paria", "ecaille", "Témoin du paria", "Voir passer trois fois l'ombre de Khamsin.", "ombres_khamsin", 3, "Témoin du paria"],
	["pied_caravanier", "equipement/sandales", "Pied de caravanier", "Faire 2 000 pas sur des sentiers appris.", "pas_sentiers", 2000, "Pied de caravanier"],
	["pied_leger", "equipement/bottes", "Pied léger", "Gagner le pari de Lucan : la troisième borne avant la fin du compte.", "course_gagnee", 1, "Pied léger"],
	["batisseur", "branche", "Bâtisseur", "Fermer la palissade du Bastion des Marches avec Merrick.", "bastion", 2, "Bâtisseur du Bastion"],
	["conseil", "journal", "Le récit de la Faille", "Raconter la Faille au Conclave.", "conseil_tenu", 1, ""],
	["defaites", "eclat_envers", "Contre l'Envers", "Abattre 25 bêtes défaites.", "defaites_vaincues", 25, ""],
	["apprenti", "fiole", "Apprenti", "Apprendre un métier.", "metiers_appris", 1, ""],
	["artisan", "fiole", "Artisan", "Apprendre les cinq métiers.", "metiers_appris", 5, "l'Artisan"],
	["lecteur", "journal", "Lecteur", "Examiner un objet qui raconte.", "lectures", 1, ""],
	["erudit", "journal", "Érudit", "Examiner treize objets qui racontent.", "lectures", 13, "l'Érudit"],
	["mains_propres", "piece", "Mains propres", "Rapporter le sac d'Aubert sans l'ouvrir.", "mains_propres", 1, "Mains propres"],
	["repenti", "journal", "Le Repenti", "Porter la marque de la Brèche, puis s'en laver chez Aldric.", "repenti", 1, "le Repenti"],
]


## Les compteurs calculés à partir de l'état (ceux que la partie ne tient pas d'elle-même).
static func _calcules(etat: Dictionary, compagnons: int, fiches: Dictionary) -> Dictionary:
	var c := {"compagnons": compagnons, "regions_vues": 0, "metiers_appris": 0,
		"mains_propres": 1 if int(etat.get("sac_rendu", 0)) == 1 and int(etat.get("vol", 0)) == 0 else 0}
	# Noctambule : toutes les bêtes de nuit apprivoisées (la liste suit les fiches marquées « nuit »).
	var nuit := fiches.values().filter(func(f): return f.get("nuit", false))
	c["noctambule"] = 1 if not nuit.is_empty() and nuit.all(func(f): return etat.has("pris_creature_" + str(f["id"]))) else 0
	for z in ZONES:
		if etat.has("region_" + z):
			c["regions_vues"] += 1
	for m in ["herbo", "minage", "forge", "alchimie", "enchant"]:
		if int(etat.get(m + "_rang", 0)) >= 1:
			c["metiers_appris"] += 1
	return c


## La progression d'une zone : [faits, total], ses quêtes, ses créatures vues, ses objets lus.
static func zone(z: String, etat: Dictionary, fiches: Dictionary) -> Array:
	var fait := 0
	var total := 0
	for q in Quetes.QUETES:
		if q.get("region", "hurlante") == z:
			total += 1
			fait += 1 if int(etat.get(q["id"], 0)) == 2 else 0
	for f in fiches.values():
		if f.get("region", "") == z and not f.get("boss", false):
			total += 1
			fait += 1 if etat.has("vu_" + str(f["id"])) else 0
	for l in LECTURES_ZONE.get(z, []):
		total += 1
		fait += 1 if etat.has("lu_" + l) else 0
	return [fait, total]


## Vérifie tout ; inscrit les nouveaux hauts faits dans l'état (« hf_<id> ») et renvoie leurs fiches.
static func verifier(etat: Dictionary, fiches: Dictionary, compagnons: int) -> Array:
	var c := _calcules(etat, compagnons, fiches)
	var nouveaux: Array = []
	for h in LISTE:
		var v := int(c.get(h[4], etat.get(h[4], 0)))
		if v >= int(h[5]) and not etat.has("hf_" + h[0]):
			etat["hf_" + h[0]] = 1
			nouveaux.append(h)
	for z in ZONES:
		if etat.has("hf_zone_" + z):
			continue
		var p := zone(z, etat, fiches)
		if p[1] > 0 and p[0] >= p[1]:
			etat["hf_zone_" + z] = 1
			nouveaux.append(["zone_" + z, "lieu", "%s, complétée" % _maj(ZONES[z]),
				"Toutes les quêtes, toutes les créatures et tous les récits de %s." % ZONES[z], "", 0, TITRES_ZONE[z]])
	return nouveaux


## Les titres débloqués, à porter à côté du nom.
static func titres(etat: Dictionary) -> Array:
	var t: Array = []
	for h in LISTE:
		if etat.has("hf_" + h[0]) and h[6] != "":
			t.append(h[6])
	for z in ZONES:
		if etat.has("hf_zone_" + z):
			t.append(TITRES_ZONE[z])
	return t


## La page « Hauts faits » du journal.
static func page(etat: Dictionary) -> String:
	var n := 0
	var lignes := ""      # les accomplis d'abord, puis ceux qui restent
	var reste := ""
	for h in LISTE:
		var ok := etat.has("hf_" + h[0])
		n += 1 if ok else 0
		if ok:
			var titre := ("  [color=#8dffb0](titre : %s)[/color]" % h[6]) if h[6] != "" else ""
			lignes += "[color=#ffd23a]★[/color] [b][color=#e8c27a]%s[/color][/b] — %s%s\n" % [h[2], h[3], titre]
		else:
			reste += "[color=#6a6050]◇ %s — %s[/color]\n" % [h[2], h[3]]
	var t := "[b]Hauts faits : %d sur %d[/b]\n\n" % [n, LISTE.size()] + lignes + reste
	var portes := titres(etat)
	if not portes.is_empty():
		t += "\n[b]Titres[/b] (clique pour le porter)\n"
		for x in portes:
			t += "[url=titre:%s]%s%s[/url]\n" % [x, "▸ " if str(etat.get("titre", "")) == x else "", x]
		t += "[url=titre:]Ne porter aucun titre[/url]\n"
	return t


## La page « Zones » : la progression de chaque zone visitée.
static func page_zones(etat: Dictionary, fiches: Dictionary) -> String:
	var t := "[b]Zones[/b] — quêtes, créatures vues et récits lus\n\n"
	for z in ZONES:
		if not etat.has("region_" + z):
			t += "[color=#6a6050]◇ ???[/color]\n"
			continue
		var p := zone(z, etat, fiches)
		var pc := int(100.0 * p[0] / maxf(1.0, p[1]))
		var barre := "█".repeat(pc / 10) + "░".repeat(10 - pc / 10)
		t += "%s [b]%s[/b]  %s %d %%  (%d/%d)\n" % ["★" if etat.has("hf_zone_" + z) else "·", _maj(ZONES[z]), barre, pc, p[0], p[1]]
	return t


## L'onglet « Lectures » : chaque objet examiné, rangé par région, à relire d'un clic (« lire:<id> »).
## noms : id → nom de l'objet (donnees/lectures.json).
static func page_lectures(etat: Dictionary, noms: Dictionary) -> String:
	var total := 0
	var lus := 0
	for z in LECTURES_ZONE:
		for l in LECTURES_ZONE[z]:
			total += 1
			lus += 1 if etat.has("lu_" + l) else 0
	var t := "[b]Lectures[/b] — %d / %d objets examinés. Clique pour relire.\n" % [lus, total]
	for z in ZONES:
		if not LECTURES_ZONE.has(z):
			continue
		if not etat.has("region_" + z):
			t += "\n[color=#6a6050][b]???[/b] — une région encore inconnue[/color]\n"
			continue
		t += "\n[b]%s[/b]\n" % _maj(ZONES[z])
		for l in LECTURES_ZONE[z]:
			if etat.has("lu_" + l):
				t += "   [url=lire:%s][color=#e8c27a]✦ %s[/color][/url]\n" % [l, noms.get(l, l)]
			else:
				t += "   [color=#6a6050]◇ un objet à trouver[/color]\n"
	return t


static func _maj(s: String) -> String:
	return s.substr(0, 1).to_upper() + s.substr(1)
