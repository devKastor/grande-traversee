extends SceneTree
## Tests automatiques des règles de combat (sans affichage).
## Lancer : godot --headless --path . -s tests/test_regles.gd
## Sort avec le code 1 si une règle est cassée.

const R = preload("res://scripts/regles_combat.gd")

var echecs := 0
var fiches := {}


func _init() -> void:
	for x in JSON.parse_string(FileAccess.get_file_as_string("res://donnees/creatures.json")):
		fiches[x["id"]] = x
	_elements()
	_degats()
	_attributs()
	_capture_et_fuite()
	_experience()
	_equilibre()
	_competences()
	_attaques()
	_metiers()
	_dragons()
	_signes()
	_hauts_faits()
	_repos()
	_places_sac()
	_potions()
	_rarete_equipement()
	_commandes()
	_peuples()
	_cortege()
	_signes_champions()
	_fiches_objets()
	_seize_elements()
	_rattrapage()
	_sceaux_journal()
	_doublons_forges()
	_rune_bodrik()
	_froid()
	_vol()
	_vol_vents()
	_quetes_realisables()
	_sauvegarde()
	_commis_et_duels()
	_rarete()
	print("TESTS : %s" % ("tous réussis" if echecs == 0 else "%d échec(s)" % echecs))
	quit(1 if echecs > 0 else 0)


func verifier(cond: bool, quoi: String) -> void:
	if not cond:
		echecs += 1
		print("ÉCHEC : ", quoi)


## Le signe au-dessus des habitants : « ! » quand une quête est offerte, « ? » quand elle est à rendre.
func _signes() -> void:
	var Q = preload("res://scripts/quetes.gd")
	verifier(Q.signe("bastien", "Bastien", {}) == "!", "Bastien offre le bois dès le début")
	verifier(Q.signe("bastien", "Bastien", {"bois": 1}) == "", "rien pendant la quête du bois")
	verifier(Q.signe("bastien", "Bastien", {"bois": 1, "bois_ramasse": 3}) == "?", "« ? » quand le bois est prêt")
	# Les lettres d'Annaig : le « ? » et le suivi vont au destinataire de la lettre en main.
	var lettres := {"lettres_annaig": 1, "lettre_en_main": 1}
	verifier(Q.signe("maelle", "Maëlle", lettres) == "?" and Q.signe("annaig_varech", "Annaig", lettres) == "", "la lettre d'Annaig attend Maëlle")
	lettres["lettre_en_main"] = 2
	var ql: Dictionary = Q.QUETES.filter(func(q): return q["id"] == "lettres_annaig")[0]
	verifier(Q.vers(ql, lettres) == "Annaig" and Q.signe("annaig_varech", "Annaig", lettres) == "?", "la réponse de Maëlle attend Annaig")
	verifier(Q.signe("hesper", "Hesper", {}) != "!", "Hesper n'offre pas le récit de la Faille avant l'heure")
	verifier(Q.signe("garance", "Garance", {"faille": 1, "faille_envers_boss": 1}) == "?", "Garance attend le récit des disparus")


## Le repos au ranch : la vie revient avec le temps, jamais au-delà du maximum.
## Chaque quête doit pouvoir se faire : son donneur existe, quelque chose la donne et la rend,
## et son compteur est bien produit quelque part (dialogue, code, sac, objet à ramasser, bête, donjon, lieu).
func _quetes_realisables() -> void:
	var Q = load("res://scripts/quetes.gd")
	var S = load("res://scripts/sac.gd")
	var noms := {}
	for f in DirAccess.get_files_at("res://donnees"):
		if f.begins_with("pnj") and f.ends_with(".json"):
			for pnj in JSON.parse_string(FileAccess.get_file_as_string("res://donnees/" + f)):
				noms[pnj["nom"]] = true
	# Les gens de la nuit (souk, Loïg, veilleurs de l'Illgarde) vivent dans le code de monde.gd, pas dans un fichier pnj.
	var monde_gd := FileAccess.get_file_as_string("res://scripts/monde.gd")
	for m in RegEx.create_from_string("\"nom\": \"([^\"]+)\"").search_all(monde_gd):
		noms[m.get_string(1)] = true
	var dialogues := ""
	for f in DirAccess.get_files_at("res://dialogues"):
		var texte := FileAccess.get_file_as_string("res://dialogues/" + f)
		dialogues += texte + "\n"
		# Deux nœuds du même nom : l'un des deux devient inatteignable sans que rien ne le signale.
		var vus := {}
		for m in RegEx.create_from_string("(?m)^~ ([a-z_0-9]+)").search_all(texte):
			verifier(not vus.has(m.get_string(1)), "nœud « %s » en double dans %s" % [m.get_string(1), f])
			vus[m.get_string(1)] = true
	var code := ""
	for f in DirAccess.get_files_at("res://scripts"):
		if f.ends_with(".gd") and f != "quetes.gd":
			code += FileAccess.get_file_as_string("res://scripts/" + f)
	var creatures := {}
	for c in JSON.parse_string(FileAccess.get_file_as_string("res://donnees/creatures.json")):
		creatures[c["id"]] = true
	var sac := {}
	for o in S.OBJETS:
		sac[o[0]] = true
	var ramasses := {}
	for o in Q.OBJETS:
		ramasses[o[0]] = true
	var produit := func(c: String) -> bool:
		return RegEx.create_from_string("set %s \\+?=" % c).search(dialogues) != null or code.contains("\"%s\"" % c) \
			or sac.has(c) or ramasses.has(c) or c.ends_with("_boss") \
			or (c.begins_with("vaincu_") and creatures.has(c.substr(7)))
	var ko: Array = []
	for q in Q.QUETES:
		var i: String = q["id"]
		if q["qui"] != "" and not noms.has(q["qui"]):
			ko.append("%s : donneur %s introuvable" % [i, q["qui"]])
		var cite: bool = code.contains("\"%s\"" % i)
		if not cite and RegEx.create_from_string("set %s = 1\\b" % i).search(dialogues) == null:
			ko.append("%s : rien ne la donne" % i)
		if not cite and RegEx.create_from_string("set %s = 2\\b" % i).search(dialogues) == null:
			ko.append("%s : rien ne la rend" % i)
		if not q.has("lieu") and not produit.call(q["compte"]):
			ko.append("%s : compteur %s jamais produit" % [i, q["compte"]])
		for a in q.get("aussi", []):
			if not produit.call(a[0]):
				ko.append("%s : compteur %s jamais produit" % [i, a[0]])
	verifier(ko.is_empty(), "toutes les quêtes sont réalisables %s" % str(ko))
	var forge: Dictionary = Q.QUETES.filter(func(x): return x["id"] == "forge")[0]
	verifier(not Q.finie(forge, {"sac_fer": 4, "sac_branche": 1}), "la forge attend aussi les branches")
	verifier(Q.finie(forge, {"sac_fer": 4, "sac_branche": 3}), "la forge est finie avec 4 fers et 3 branches")
	verifier(Q.progres(forge, {"sac_fer": 2, "sac_branche": 5}) == "(fers 2/4 · branches 3/3)", "le progrès de la forge montre les deux compteurs")


func _rune_bodrik() -> void:
	var E = load("res://scripts/equipement.gd")
	var a := {"porte": {"arme": "dague"}}
	var sans: int = int(E.bonus(a).get("attaque", 0))
	a["rune_bodrik"] = "dague"
	verifier(int(E.bonus(a).get("attaque", 0)) == sans + E.RUNE_BODRIK, "la rune de Bodrik ajoute son attaque à l'arme gravée")
	verifier(E.nom(a, "dague").ends_with(" à rune"), "l'arme gravée porte « à rune » dans son nom")
	a["porte"] = {"arme": "cimeterre"}
	verifier(not E.nom(a, "cimeterre").contains("rune"), "une autre arme ne profite pas de la rune")


## Les potions d'alchimie en combat : trois effets durables au plus, pas de cumul, renforts modestes.
func _rarete_equipement() -> void:
	var E = preload("res://scripts/equipement.gd")
	for t in E.FORGE_CHANCES:
		var somme := 0.0
		for c in t[1]:
			somme += float(c)
		verifier(absf(somme - 1.0) < 0.001, "forge : les chances jusqu'au niveau %d font 100 %%" % t[0])
	for niv in [1, 15, 25, 35, 45, 60]:
		for rang in [1, 2, 3]:
			var c: Array = E.chances_forge(niv, rang)
			var somme := 0.0
			for x in c:
				somme += float(x)
			verifier(absf(somme - 1.0) < 0.001, "forge : chances niveau %d rang %d = 100 %%" % [niv, rang])
			verifier(niv >= E.NIVEAU_LEGENDAIRE or float(c[4]) == 0.0, "forge : pas de légendaire au niveau %d" % niv)
	verifier(E.degre(E.creer("epee_fer", 49, 4)) == 3, "légendaire refusé avant le niveau 50")
	verifier(E.degre(E.creer("epee_fer", 50, 4)) == 4, "légendaire possible au niveau 50")
	verifier(E.tirer_degre(E.chances_forge(5, 1), 0.0) == 0 and E.tirer_degre(E.chances_forge(5, 1), 0.99) == 1, "forge bas niveau : commun ou normal")
	var c10 := int(E.stats(E.creer("epee_fer", 10, 0))["attaque"])
	var r10 := int(E.stats(E.creer("epee_fer", 10, 2))["attaque"])
	var c30 := int(E.stats(E.creer("epee_fer", 30, 0))["attaque"])
	verifier(c10 >= 4 and c10 <= 6, "épée commune niv. 10 ≈ l'ancienne épée (%d)" % c10)
	verifier(r10 > c10 and c30 > r10, "la rareté et le niveau comptent (%d < %d < %d)" % [c10, r10, c30])
	var pl := E.stats(E.creer("plastron", 20, 1))
	verifier(int(pl["vitesse"]) == -1 and int(pl["defense"]) > 0 and int(pl["pv_max"]) > 0, "le plastron garde son profil")
	verifier(E.stats("lame_seuil")["attaque"] == 15 and E.degre("lame_seuil") == 2, "une pièce unique garde ses valeurs, rare")
	verifier(E.degre("sandales") == 0 and E.existe("sandales#3#1") and E.base("sandales#3#1") == "sandales", "ids anciens et instances")
	var av := {"porte": {"arme": E.creer("epee_fer", 20, 3)}, "equipements": []}
	verifier(int(E.bonus(av).get("attaque", 0)) == int(E.stats(av["porte"]["arme"])["attaque"]), "le bonus porté suit l'instance")
	verifier(E.valeur(E.creer("epee_fer", 20, 3)) > E.valeur(E.creer("epee_fer", 20, 0)), "une pièce épique vaut plus")
	verifier(not E.fiche(av, av["porte"]["arme"]).is_empty(), "la fiche d'une pièce s'écrit")
	var compte := [0, 0, 0, 0, 0]
	for k in 1000:
		compte[E.tirer_degre(E.chances_forge(45, 1), k / 1000.0)] += 1
	verifier(absi(compte[3] - 280) <= 2 and absi(compte[2] - 420) <= 2, "forge niv. 45 : 28 %% d'épique, 42 %% de rare (%s)" % str(compte))
	var f: Dictionary = {"id": "x", "nom": "X", "element": "feu", "famille": "Reptiles", "stats": {"pv": 20, "attaque": 8, "defense": 6, "vitesse": 7}}
	var c0 := R.creature(f, 10)
	var c2 := R.creature(f, 10, -1, 2)
	verifier(c2["attaque"] > c0["attaque"] and c2["pv"] == c2["pv_max"] and int(c2["rarete"]) == 2, "une créature rare est plus forte")
	verifier(R.chance_capture(c2, 10) < R.chance_capture(c0, 10), "une créature rare s'apprivoise moins vite")
	verifier(R.tirer_rarete(0.0) == 3 and R.tirer_rarete(0.02) == 2 and R.tirer_rarete(0.05) == 1 and R.tirer_rarete(0.5) == 0, "tirage de rareté des créatures")


func _commandes() -> void:
	var C = preload("res://scripts/commandes.gd")
	var E = preload("res://scripts/equipement.gd")
	var etat := {"forge_rang": 1, "minage_rang": 1, "sac_lingot_fer": 3}
	var av := {"equipements": ["cuirasse_fer#5#2", "cuirasse_fer#5#0"]}
	var q: Array = C.quetes(etat, "forge")
	verifier(q.size() == 2 and q[0][2] == "Kadir", "quêtes de métier : Kadir et Dagna à la forge")
	verifier(C.peut_remettre(etat, av, q[0][5]) and not C.peut_remettre(etat, av, q[1][5]), "quête : on peut remettre ce qu'on a")
	C.retirer(etat, av, {"eq_cuirasse_fer": 1, "sac_lingot_fer": 3})
	verifier(av["equipements"] == ["cuirasse_fer#5#2"] and int(etat["sac_lingot_fer"]) == 0, "remettre ôte la pièce la plus commune d'abord")
	etat["qm_forge_1"] = 1
	verifier(C.quetes(etat, "forge").size() == 1, "une quête faite ne revient pas")
	var c1: Array = C.commande(etat, "forge", "sablerive", 3)
	verifier(not c1.is_empty() and c1 == C.commande(etat, "forge", "sablerive", 3), "la commande du jour est la même toute la journée")
	etat[C.cle_commande("forge", "sablerive", 3)] = 1
	verifier(C.commande(etat, "forge", "sablerive", 3).is_empty(), "une commande livrée attend le lendemain")
	verifier(C.commande({}, "forge", "sablerive", 3).is_empty(), "pas de commande sans le métier")
	var d: Dictionary = C.demontage("plastron#20#3", E.FORGE)
	verifier(int(d["sac_lingot_fer"]) == 2 and int(d["sac_eclat_fil"]) == 1 and int(d["sac_arcanium"]) == 1, "démonter un plastron épique")
	verifier(C.demontage("sandales", E.FORGE) == {"sac_lingot_fer": 1}, "démonter une pièce hors forge")
	for qq in C.QUETES:
		for cle in qq[5]:
			verifier(str(cle).begins_with("eq_") and E.PIECES.has(str(cle).substr(3)) or preload("res://scripts/sac.gd").RANGEMENT.has(cle) or cle == "potions", "quête %s : %s existe" % [qq[3], cle])


func _peuples() -> void:
	var P = preload("res://scripts/peuples.gd")
	var e := {}
	verifier(P.de_region("nefra") == "marcheurs" and P.de_region("nulle_part") == "", "peuple d'une région")
	verifier(P.gagner(e, "marcheurs", 20) == "connu" and P.gagner(e, "marcheurs", 5) == "", "un degré franchi se dit une fois")
	verifier(P.allie(e, "sablerive") == "", "pas d'allié avant 70")
	P.gagner(e, "nains", 80)
	verifier(P.allie(e, "sablerive") == "nains", "loin de chez lui, l'allié le plus fidèle répond")
	P.gagner(e, "marcheurs", 60)
	verifier(P.allie(e, "sablerive") == "marcheurs" and P.rep(e, "marcheurs") == 85, "chez lui, l'allié de la région répond")
	P.gagner(e, "nains", 50)
	verifier(P.rep(e, "nains") == 100 and P.force(e, "nains") > P.force(e, "marcheurs"), "frère d'armes : renfort plus fort, plafond 100")
	verifier(P.gagner(e, "", 10) == "", "réputation sans peuple : rien")


func _doublons_forges() -> void:
	var E = preload("res://scripts/equipement.gd")
	var a := {"equipements": [], "porte": {"tete": "casque_cuivre#4#1"}}
	for i in 3:
		E.ajouter(a, "casque_cuivre#4#1")
	verifier(a["equipements"] == ["casque_cuivre#4#1#2", "casque_cuivre#4#1#3", "casque_cuivre#4#1#4"], "trois casques forgés pareils : trois noms distincts")
	verifier(E.niveau_objet("casque_cuivre#4#1#3") == 4 and E.degre("casque_cuivre#4#1#3") == 1, "le numéro ne change ni niveau ni degré")
	E.enchanter(a, "casque_cuivre#4#1#3")
	verifier(E.niveau_enchant(a, "casque_cuivre#4#1#2") == 0, "la rune ne va qu'à la pièce gravée")
	var vieux := {"equipements": ["plastron#4#3", "plastron#4#3"], "enchant": {"plastron#4#3": 2}}
	E.distinguer(vieux)
	verifier(vieux["equipements"] == ["plastron#4#3", "plastron#4#3#2"] and E.niveau_enchant(vieux, "plastron#4#3#2") == 2, "une vieille partie : le doublon reçoit son numéro et garde sa rune")


func _sceaux_journal() -> void:
	var Q = preload("res://scripts/quetes.gd")
	var t: String = Q.journal({"conclave": 1, "sceaux": 2, "sceau_marcheurs": 1, "sceau_vents": 1})
	verifier(t.contains("[color=#8dffb0]✓ Sceau des Vents") and t.contains("[color=#8a8478]○ Sceau de la Houle"), "le Conclave : sceaux obtenus en vert, à faire en gris")


func _seize_elements() -> void:
	var R = preload("res://scripts/regles_combat.gd")
	verifier(R.ORDRE_ELEMENTS.size() == 16, "seize éléments")
	for e in R.ORDRE_ELEMENTS:
		verifier(R.FORT.has(e) and R.ATTAQUES.has(e) and R.APPRISES.get(e, []).size() == 3 and R.NOMS_ELEMENTS.has(e), "élément %s : forces, attaque, trois attaques apprises, nom" % e)
		verifier(FileAccess.file_exists("res://assets/icones/elements/%s.png" % e), "icône de l'élément " + e)
		verifier(R.ORDRE_ELEMENTS.any(func(a): return R.efficacite(a, e) > 1.0), "l'élément %s a au moins une faiblesse" % e)
	for f in JSON.parse_string(FileAccess.get_file_as_string("res://donnees/creatures.json")):
		verifier(R.ORDRE_ELEMENTS.has(f["element"]), "%s : élément connu (%s)" % [f["id"], f["element"]])


func _fiches_objets() -> void:
	var S = preload("res://scripts/sac.gd")
	verifier(S.fiche_objet("sac_pollen").contains("Onguent de veille"), "la fiche du pollen dit qu'il sert à l'onguent de veille")
	verifier(S.fiche_objet("sac_indigo").contains("Le tapis de Zineb"), "la fiche de l'indigo nomme la quête qui le demande")
	var M = preload("res://scripts/metiers.gd")
	for g in ["sac_p_grand_lotus", "sac_p_braise", "sac_p_orage"]:
		var rec: Array = M.RECETTES["alchimie"].filter(func(x): return x[0] == g)
		verifier(rec.size() == 1 and int(rec[0][4]) == 3, "grand soin %s : une recette de rang maître" % g)
		verifier(S.RANGEMENT.get(g, "") == "soins" and S.valeur(g) >= 40, "grand soin %s : rangé dans Soins, épique, vendu au prix de sa rareté" % g)
	verifier(preload("res://scripts/potions.gd").texte("sac_p_braise").contains("tous les PV"), "l'élixir de braise-vive rend tous les PV")
	verifier(S.fiche_objet("sac_p_remede").contains("hors combat"), "une potion de soin d'alchimie dit qu'elle sert aussi hors combat")


func _signes_champions() -> void:
	var Q = preload("res://scripts/quetes.gd")
	verifier(Q.signe("brynja", "Brynja", {}) == "", "pas de « ! » sur la 2e championne tant que le 1er n'est pas battu (détour « trop tôt »)")
	verifier(Q.signe("brynja", "Brynja", {"arene_13": 1}) == "!", "le « ! » passe à la championne suivante une fois le 1er battu")
	verifier(Q.signe("halvard", "Halvard", {}) == "!", "le premier champion porte le « ! »")


func _cortege() -> void:
	var C = preload("res://scripts/cortege.gd")
	verifier(C.nombre({}, 6) == 3 and C.nombre({"cortege_nombre": 6}, 2) == 2 and C.nombre({"cortege_nombre": 0}, 6) == 0,
		"cortège : 3 par défaut, jamais plus que l'équipe, aucune possible")
	verifier(C.places("file", "derriere", 4, 40.0, Vector2.RIGHT, 18.0).is_empty(), "la file derrière suit la trace")
	for f in C.FORMES:
		for cote in C.COTES:
			var p: Array = C.places(f, cote, 6, 40.0, Vector2.RIGHT, 18.0)
			if f == "file" and cote == "derriere":
				continue
			var ok: bool = p.size() == 6
			for i in p.size():
				ok = ok and p[i].length() >= 17.0    # personne sur l'aventurier
				for j in range(i + 1, p.size()):
					ok = ok and p[i].distance_to(p[j]) >= 30.0    # ni l'une sur l'autre
			verifier(ok, "cortège %s %s : six places, écartées" % [f, cote])
	var derriere: Array = C.places("ligne", "derriere", 3, 40.0, Vector2.RIGHT, 18.0)
	verifier(derriere.all(func(v): return v.x < 0.0), "en marchant vers l'est, la ligne derrière se tient à l'ouest")


func _potions() -> void:
	var P = preload("res://scripts/potions.gd")
	var c := {"nom": "x"}
	var trois := [{"cle": "sac_p_ambre", "cible": c, "tours": 2}, {"cle": "sac_p_lune", "cible": "equipe", "tours": 3},
		{"cle": "sac_p_lichen", "cible": "equipe", "tours": 1}]
	verifier(P.refus("sac_p_palme", trois, true, true, false) != "", "potions : pas de quatrième effet durable")
	verifier(P.refus("sac_p_ambre", trois.slice(0, 1), true, true, false) != "", "potions : la même ne se cumule pas")
	verifier(P.refus("sac_p_lotus", trois, true, true, false) == "", "potions : un soin passe même avec trois effets actifs")
	verifier(P.refus("potions", [], false, false, false) != "", "potions : pas de soin sans blessé")
	verifier(is_equal_approx(P.facteur(trois, c, "attaque"), 1.2 * 1.1), "potions : renfort individuel et d'équipe se multiplient")
	verifier(is_equal_approx(P.facteur(trois, {"nom": "y"}, "attaque"), 1.1), "potions : le renfort d'une créature ne touche qu'elle")
	for k in P.CATALOGUE:
		var r: Array = P.CATALOGUE[k].get("renfort", [])
		verifier(r.is_empty() or float(r[1]) <= (1.1 if P.CATALOGUE[k]["cible"] == "equipe" else 1.2) + 0.001, "potions : renfort plafonné (%s)" % k)
		verifier(preload("res://scripts/sac.gd").compartiment(k) == "soins", "potions : %s se range dans les soins" % k)


func _places_sac() -> void:
	var S = load("res://scripts/sac.gd")
	verifier(S.prix_place({}, "sac") == 30, "la première place achetée d'un compartiment coûte 30 pièces")
	var avant := 0
	var croit := true
	for n in range(S.fiche("sac")[3], S.fiche("sac")[3] + 8):
		var p: int = S.prix_place({"places_sac": n}, "sac")
		croit = croit and p > avant
		avant = p
	verifier(croit, "le prix des places monte à chaque place")
	verifier(avant > 100 and avant < 400, "la huitième place achetée coûte cher sans être hors d'atteinte (%d)" % avant)
	var grand := {"places_sac": 40}
	S.agrandir(grand, "sac")
	verifier(S.places(grand, "sac") == 41, "pas de plafond : une place s'ajoute toujours")
	# Chaque objet se range dans un compartiment qui existe.
	var ids: Array = S.COMPARTIMENTS.map(func(c): return c[0])
	var sans: Array = S.OBJETS.filter(func(o): return not S.compartiment(o[0]) in ids)
	verifier(sans.is_empty(), "chaque objet a son compartiment %s" % [sans])
	# Un compartiment plein n'empêche pas d'en remplir un autre.
	var e := {"places_herbes": 1, "sac_trefle": S.PAR_PLACE}
	verifier(not S.peut_ajouter(e, "sac_lotus") and S.peut_ajouter(e, "sac_fer"), "les herbes pleines n'empêchent pas de piocher")
	# Une vieille partie : les places achetées vont au sac, et rien ne déborde.
	var v := {"sac_places": 10, "sac_trefle": S.PAR_PLACE * 4 + 2, "sac_fer": 3}
	S.migrer(v)
	verifier(not v.has("sac_places") and int(v["places_sac"]) == 8, "les 4 places achetées passent au sac (%s)" % v.get("places_sac"))
	verifier(S.places(v, "herbes") >= 5, "une grosse réserve de trèfles garde ses 5 places d'herbes")


func _repos() -> void:
	var f: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://donnees/creatures.json"))[0]
	var e := {"id": f["id"], "niveau": 5, "pv": 1}
	R.reposer(e, f, 30.0)
	verifier(int(e["pv"]) > 1, "30 s de repos rendent de la vie")
	R.reposer(e, f, R.REPOS_PLEIN)
	verifier(not e.has("pv"), "pleine forme après un repos complet")
	R.reposer(e, f, -5.0)
	verifier(not e.has("pv"), "un temps négatif ne change rien")
	var H = preload("res://scripts/hauts_faits.gd")
	var et := {"seuil": 2, "seuil_manas": 3}
	var nv: Array = H.verifier(et, {}, 0)
	verifier(et.has("hf_sous_le_seuil") and et.has("hf_mana_sauvage"), "hauts faits du Seuil débloqués")


## Les hauts faits : débloqués une seule fois, la zone complétée quand tout y est fait, les titres.
func _hauts_faits() -> void:
	var H = preload("res://scripts/hauts_faits.gd")
	var e := {"sceaux": 3, "region_hurlante": 1, "lectures": 1}
	var n: Array = H.verifier(e, {}, 0)
	verifier(e.has("hf_sceau3") and e.has("hf_sceau1") and not e.has("hf_sceau6"), "sceaux 1 et 3, pas 6")
	verifier(H.verifier(e, {}, 0).is_empty(), "un haut fait ne se débloque qu'une fois")
	var z := {"repentir": 2, "lanternes_loig": 2, "chanson_monts": 2, "bois": 2, "mousses": 2, "poissons": 2, "carte": 2, "commis": 2, "lu_carte_exil": 1, "lu_registre_familles": 1, "lu_registre_aveux": 1, "lu_cogue_journal": 1, "lu_lettre_maelle": 1, "vu_x": 1}
	H.verifier(z, {"x": {"id": "x", "region": "hurlante"}}, 0)
	verifier(z.has("hf_zone_hurlante"), "La Hurlante complétée")
	verifier("Ami des Exilés" in H.titres(z), "le titre de la zone")
	verifier(not e.has("hf_zone_hurlante"), "zone incomplète sans ses récits")
	# Chaque objet à lire d'une zone est connu de donnees/lectures.json (son nom, le lien du journal) et a son texte.
	var lect: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://donnees/lectures.json"))
	var connues := {}
	for g in lect:
		for l in lect[g]:
			connues[str(l[2])] = true
	for zl in H.LECTURES_ZONE:
		for l in H.LECTURES_ZONE[zl]:
			verifier(connues.has(l) and FileAccess.file_exists("res://dialogues/lire_%s.dialogue" % l), "lecture connue et écrite : " + l)
	# Noctambule : toutes les bêtes de nuit des fiches, apprivoisées ; une seule manquante suffit à le refuser.
	var nuit := {}
	for id in fiches:
		if fiches[id].get("nuit", false):
			nuit[id] = fiches[id]
	verifier(nuit.size() >= 10, "au moins dix bêtes de nuit marquées")
	var noct := {}
	for id in nuit.keys().slice(1):
		noct["pris_creature_" + id] = 1
	H.verifier(noct, fiches, 0)
	verifier(not noct.has("hf_noctambule"), "Noctambule refusé s'il en manque une")
	noct["pris_creature_" + str(nuit.keys()[0])] = 1
	H.verifier(noct, fiches, 0)
	verifier(noct.has("hf_noctambule"), "Noctambule quand toutes sont apprivoisées")


func _dragons() -> void:
	var f := {"id": "d", "nom": "D", "famille": "Dragons", "element": "esprit", "stats": {"pv": 70, "attaque": 20, "defense": 20, "vitesse": 20}}
	var g := f.duplicate()
	g["famille"] = "Reptiles"
	R.eveil_dragons = 0
	var faible := R.creature(f, 20)
	verifier(faible["attaque"] < R.creature(g, 20)["attaque"], "un dragon sans sceau est plus faible")
	R.eveil_dragons = 6
	verifier(R.creature(f, 20)["attaque"] == R.creature(g, 20)["attaque"], "un dragon à six sceaux a sa pleine force")
	verifier(is_equal_approx(R.force_dragon(0), 0.7) and is_equal_approx(R.force_dragon(9), 1.0), "force des dragons de 70 % à 100 %")
	verifier(R.maree(0, true) > 1.0 and R.maree(1, true) > 1.0 and R.maree(2, true) < 1.0 and R.maree(2, false) > 1.0 and R.maree(4, true) > 1.0, "la marée change de camp tous les deux tours")


func _elements() -> void:
	verifier(R.efficacite("feu", "plante") == 1.5, "feu fort contre plante")
	verifier(R.efficacite("plante", "feu") == 0.67, "plante faible contre feu")
	verifier(R.efficacite("air", "feu") == 1.0, "air neutre contre feu")
	verifier(R.efficacite("neutre", "esprit") == 1.0, "coup neutre partout")
	# Chaque élément d'attaque existe et chaque créature a le sien.
	for f in fiches.values():
		verifier(R.ATTAQUES.has(f["element"]), "attaque pour l'élément de " + f["id"])


func _degats() -> void:
	var b := R.creature(fiches["braisille"], 5)
	var g := R.creature(fiches["gueulombre"], 5)
	verifier(R.degats(b, g, R.ATTAQUES["feu"]) > R.degats(b, g, R.COUP), "l'attaque forte bat le coup neutre")
	verifier(R.degats(b, g, R.COUP, 0.85) <= R.degats(b, g, R.COUP, 1.0), "l'aléa baisse les dégâts")
	var av := R.aventurier("T", "barbare", 3)
	var normal := R.degats(av, g, av["attaques"][0])
	av["furie"] = 3
	verifier(R.degats(av, g, av["attaques"][0]) > normal, "la furie augmente les dégâts")
	var faible := R.creature(fiches["lucibee"], 1)
	faible["defense"] = 999
	verifier(R.degats(b, faible, R.COUP) >= 1, "toujours au moins 1 dégât")


func _attributs() -> void:
	var nu := R.aventurier("T", "mage", 4)
	var fort := R.aventurier("T", "mage", 4, -1, {"force": 2, "endurance": 1, "garde": 3, "agilite": 1})
	verifier(fort["attaque"] == nu["attaque"] + 2, "force : +1 attaque par point")
	verifier(fort["pv_max"] == nu["pv_max"] + 4, "endurance : +4 PV par point")
	verifier(fort["pv"] == fort["pv_max"], "PV pleins sans blessure")
	verifier(fort["defense"] == nu["defense"] + 3, "garde : +1 défense par point")
	verifier(fort["vitesse"] == nu["vitesse"] + 1, "agilité : +1 vitesse par point")
	var blesse := R.aventurier("T", "mage", 4, 999)
	verifier(blesse["pv"] == blesse["pv_max"], "les PV ne dépassent pas le maximum")
	for c in R.CLASSES:
		verifier(R.CLASSES[c]["attaques"].size() == 2, "deux attaques pour la classe " + c)


func _capture_et_fuite() -> void:
	var l := R.creature(fiches["lucibee"], 3)
	var plein := R.chance_capture(l, 1)
	l["pv"] = 1
	var blesse := R.chance_capture(l, 1)
	verifier(blesse > plein, "plus facile d'apprivoiser une créature blessée")
	verifier(plein >= 0.05 and blesse <= 0.95, "chance d'apprivoiser bornée")
	var lent := {"vitesse": 1}
	var vif := {"vitesse": 99}
	verifier(R.chance_fuite(lent, vif) >= 0.2 and R.chance_fuite(vif, lent) <= 0.95, "fuite bornée")


func _experience() -> void:
	for n in range(1, 30):
		verifier(R.seuil(n + 1) > R.seuil(n), "seuil croissant au niveau %d" % n)
	verifier(R.experience(5) > R.experience(1), "plus d'expérience contre plus fort")
	# Le jeu est lent : il faut au moins 3 victoires de même niveau pour monter, même au niveau 1.
	for n in [1, 5, 10, 20]:
		verifier(R.seuil(n) >= 3 * R.experience(n), "au moins 3 victoires pour quitter le niveau %d" % n)
	# Les sceaux relèvent la limite de niveau des créatures.
	verifier(R.niveau_max(0) == 15, "limite de 15 sans sceau")
	verifier(R.niveau_max(1) > R.niveau_max(0), "un sceau relève la limite")


## Duel simulé, sans aléa : chacun frappe avec sa meilleure attaque, le plus rapide d'abord.
## Renvoie les PV restants du premier (0 s'il tombe).
func _duel(a: Dictionary, b: Dictionary) -> int:
	for tour in 100:
		var premier := a if a["vitesse"] >= b["vitesse"] else b
		var second := b if premier == a else a
		for paire in [[premier, second], [second, premier]]:
			var att: Dictionary = paire[0]
			var cible: Dictionary = paire[1]
			var meilleur := 0
			for x in att["attaques"]:
				if x[1] != "soin":
					meilleur = maxi(meilleur, R.degats(att, cible, x, 0.925))
			cible["pv"] = maxi(0, cible["pv"] - meilleur)
			if cible["pv"] == 0:
				return a["pv"]
	return a["pv"]


## Règle d'équilibre du dossier de design : seul, un aventurier bat une créature de son niveau,
## mais pas trois de suite sans soin. Les créatures restent indispensables.
func _equilibre() -> void:
	for classe in R.CLASSES:
		for n in [1, 5, 10]:
			var gagnes := 0
			var av := R.aventurier("T", classe, n)
			for id in ["braisille", "sablovore", "hurlevent"]:
				if _duel(av, R.creature(fiches[id], n)) > 0:
					gagnes += 1
				else:
					break
			print("équilibre %s niv %d : %d créature(s) de suite" % [classe, n, gagnes])
			verifier(gagnes >= 1, "%s niv %d bat au moins une créature de son niveau" % [classe, n])
			verifier(gagnes <= 2, "%s niv %d ne bat pas trois créatures de suite" % [classe, n])


func _attaques() -> void:
	for el in R.ATTAQUES:
		verifier(R.attaques_apprises(el, 1).size() == 2, "deux attaques au niveau 1 (%s)" % el)
		verifier(R.attaques_apprises(el, 30).size() == R.MAX_ATTAQUES, "quatre attaques au plus (%s)" % el)
		verifier(R.attaques_apprises(el, 8).size() == 4, "quatre attaques au niveau 8 (%s)" % el)
		for a in R.APPRISES[el]:
			if int(a[0]) <= 10:
				verifier(int(a[1][2]) <= 45, "attaque du niveau %d sous 45 de puissance (%s)" % [a[0], el])
	# L'attaque de famille remplace le Coup : deux créatures du même élément ne se battent plus pareil.
	for fam in R.SIGNATURES:
		verifier(R.attaques_apprises("feu", 1, fam)[0] == R.SIGNATURES[fam], "attaque de famille dès le niveau 1 (%s)" % fam)
		verifier(int(R.SIGNATURES[fam][2]) * (3 if R.SIGNATURES[fam][3] == "multi" else 1) <= 45, "attaque de famille sous 45 de puissance (%s)" % fam)
	verifier(R.attaques_apprises("feu", 1)[0] == R.COUP, "sans famille connue, le Coup")
	verifier(is_equal_approx(R.vitesse({"vitesse": 20, "ralenti": 2}), 15.0), "ralenti : vitesse ×0,75")
	verifier(not R.prochaine_attaque("feu", 1).is_empty(), "la prochaine attaque est annoncée")
	verifier(R.prochaine_attaque("feu", 12).is_empty(), "rien à annoncer une fois tout appris")
	for c in R.CLASSES:
		verifier(R.attaques_classe(c, 10).size() == 4, "quatre attaques au niveau 10 (%s)" % c)
	var cible := R.creature(fiches["sablovore"], 5)
	var av := R.aventurier("T", "mage", 5)
	var normal := R.degats(av, cible, R.COUP)
	cible["affaibli"] = 3
	verifier(R.degats(av, cible, R.COUP) > normal, "une cible affaiblie prend plus de dégâts")


func _competences() -> void:
	for c in R.CLASSES:
		verifier(R.COMPETENCES.has(c), "compétence pour la classe " + c)
		verifier(R.competence(c, R.NIVEAU_COMPETENCE - 1).is_empty(), "compétence verrouillée avant le niveau %d (%s)" % [R.NIVEAU_COMPETENCE, c])
		verifier(not R.competence(c, R.NIVEAU_COMPETENCE).is_empty(), "compétence ouverte au niveau %d (%s)" % [R.NIVEAU_COMPETENCE, c])
	var cible := R.creature(fiches["sablovore"], 5)
	var av := R.aventurier("T", "mage", 5)
	var normal := R.degats(cible, av, R.COUP)
	av["bouclier"] = 2
	verifier(R.degats(cible, av, R.COUP) < normal, "le bouclier réduit les dégâts reçus")
	av["bouclier"] = 0
	av["garde"] = 2
	verifier(R.degats(cible, av, R.COUP) < normal, "la garde réduit les dégâts reçus")
	var assassin := R.aventurier("T", "assassin", 5)
	var ombre: Array = R.COMPETENCES["assassin"]["attaque"]
	var lame: Array = ["Lame", ombre[1], ombre[2]]
	verifier(R.degats(assassin, cible, ombre) > R.degats(assassin, cible, lame), "le coup dans l'ombre double les dégâts")
	var archer := R.aventurier("T", "archer", 5)
	var tir: Array = R.COMPETENCES["archer"]["attaque"]
	verifier(R.degats(archer, cible, tir) > R.degats(archer, cible, [tir[0], tir[1], tir[2]]), "le tir précis perce la défense")


## L'herboristerie plafonne au rang compagnon : le rang maître vient de l'épreuve de Talwë.
## Le minage aussi (épreuve de Brann), et l'alchimie (épreuve de Mirelle). La forge et l'enchantement
## montent jusqu'à maître par la seule pratique.
func _metiers() -> void:
	var M = preload("res://scripts/metiers.gd")
	var e := {"herbo_rang": 1, "alchimie_rang": 1, "enchant_rang": 1}
	for i in 60:
		M.pratiquer(e, "herbo")
		M.pratiquer(e, "alchimie")
		M.pratiquer(e, "enchant")
	verifier(M.rang(e, "herbo") == 2, "herboristerie plafonnée à compagnon sans l'épreuve")
	verifier(M.rang(e, "alchimie") == 2, "alchimie plafonnée à compagnon sans l'épreuve de Mirelle")
	verifier(M.rang(e, "enchant") == 3, "enchantement maître par la pratique")
	# L'enchantement : +1 par rune sur la qualité principale, trois runes au plus.
	var E = preload("res://scripts/equipement.gd")
	var av := {"porte": {"arme": "epee_fer"}, "equipements": []}
	var avant := int(E.bonus(av).get("attaque", 0))
	for i in 5:
		E.enchanter(av, "epee_fer")
	verifier(E.niveau_enchant(av, "epee_fer") == 3, "trois runes au plus")
	verifier(int(E.bonus(av).get("attaque", 0)) == avant + 3, "chaque rune ajoute 1 en attaque")
	verifier(E.nom(av, "epee_fer").ends_with("+3"), "le nom de la pièce montre ses runes")
	verifier(E.cout_enchant(2) == {"sac_encre_runique": 2, "sac_eclat_fil": 2}, "le coût monte avec la rune")
	var e2 := {"minage_rang": 1}
	for i in 60:
		M.pratiquer(e2, "minage")
	verifier(M.rang(e2, "minage") == 2, "minage plafonné à compagnon sans l'épreuve de Brann")
	verifier(M.texte(e, "herbo").contains("Talwë"), "le texte du métier nomme la maîtresse")
	for r in M.RESSOURCES:
		verifier(FileAccess.file_exists("res://assets/icones/%s.png" % r[0]), "icône de la ressource " + r[0])


## Ewen porte au coffre et en rapporte ; le duel : prime, refus, niveau du rival.
func _commis_et_duels() -> void:
	var C = preload("res://scripts/commis.gd")
	var D = preload("res://scripts/duels.gd")
	verifier(C.duree("hurlante", 0.0) == C.MINIMUM, "Ewen met au moins une demi-minute")
	verifier(C.duree("hurlante", 1400.0) > C.duree("hurlante", 700.0), "plus loin du ranch, plus long")
	verifier(C.duree("sablerive", 0.0) < C.duree("nordhal", 0.0), "d'une autre terre, plus long encore")
	var e := {"temps_jeu": 100.0, "sac_branche": 10, "depot_sac_fer": 5, "places_minerai": 3}
	C.envoyer(e, {"sac_branche": 4}, {"sac_fer": 5}, 60.0)
	verifier(int(e["sac_branche"]) == 6 and int(e["depot_sac_fer"]) == 0 and C.en_route(e), "à son départ, le sac et le coffre se vident")
	e["temps_jeu"] = 170.0
	verifier(C.reste(e) == 0.0, "la course est finie")
	var r: Array = C.arriver(e)
	verifier(int(e["depot_sac_branche"]) == 4 and int(e["sac_fer"]) == 5 and r == [4, 5, 0] and not C.en_route(e), "à son retour, tout est à sa place")
	verifier(D.prime(10, 3) > D.prime(10, 1), "plus de créatures debout, plus grosse prime")
	var r1: Dictionary = D.rival(1)
	verifier(D.refus(r1, {"potions": 0}, 5, 2) != "", "sans potion, pas de duel")
	verifier(D.refus(r1, {"potions": 1, "duel_niv_varek": 5}, 5, 2) != "", "un rival par niveau")
	verifier(D.refus(r1, {"potions": 1, "duel_niv_varek": 4}, 5, 2) == "", "au niveau suivant, il accepte")
	verifier(absi(D.niveau(D.rival(3), 10) - 10) <= D.ECART_MAX, "le rival reste à cinq niveaux au plus")
	verifier(D.tableau({}) == "", "pas de rivalité avant le premier duel")
	verifier(D.tableau({"rivalite_varek": 2, "duel_gagne_varek": 1, "duel_perdu_varek": 1, "duel_niv_varek": 9}).contains("Varek"), "le tableau des rivalités")
	verifier(D.equipe(r1, 10, true).size() == D.equipe(r1, 10).size() + 1, "loin de Sablerive, un renfort")
	var a: Dictionary = D.attributs(r1, 6)
	verifier(int(a.get("force", 0)) + int(a.get("endurance", 0)) == 10, "le rival a réparti tous ses points")


## La rareté : les chances, le bonus des gardiens, le prix, et le repli vers un degré qui existe.
func _rarete() -> void:
	var Ra = preload("res://scripts/rarete.gd")
	verifier(Ra.tirer(1.0, 0.0) == 0 and Ra.tirer(1.0, 0.999999) == 4, "les deux bouts du tirage")
	var n1 := 0
	var n3 := 0
	for i in 4000:
		if Ra.tirer(1.0) >= 2:
			n1 += 1
		if Ra.tirer(3.0) >= 2:
			n3 += 1
	verifier(n1 > 200 and n1 < 450, "environ 8 %% de rares ou mieux (%d sur 4000)" % n1)
	verifier(n3 > n1 * 1.5, "un gardien tire bien mieux (environ 15 %% contre 8)")
	verifier(Ra.prix("sac_eclat_etoile") > Ra.prix("sac_ambre_dune") and Ra.prix("sac_branche") == 2, "le prix suit le degré")
	verifier(Ra.objet("conclave", 2) == "", "là où rien de rare n'existe, rien")
	verifier(Ra.objet("hurlante", 3) == "sac_coeur_braise", "le cœur de braise, sur La Hurlante")
	for o in Ra.OBJETS:
		verifier(FileAccess.file_exists("res://assets/icones/%s.png" % str(o).substr(4)) or o in ["sac_lingot_cuivre", "sac_lingot_fer", "sac_lingot_arcanium", "sac_lingot_argent", "sac_eclat_envers"], "icône de " + o)


## Les parties : une par classe, l'ancienne partie unique rangée sans être touchée, une partie illisible mise de côté,
## des copies de secours qui tournent, et jamais d'écrasement d'une partie d'une version plus récente du jeu.
func _sauvegarde() -> void:
	var S = load("res://scripts/sauvegarde.gd")
	var bac := "res://tests/_essai_sauvegarde/"    # un bac à sable : jamais le dossier des vraies parties
	_vider(ProjectSettings.globalize_path(bac))
	S.racine = bac
	S.muette = false
	var ch := func(f: String) -> String: return ProjectSettings.globalize_path(bac + f)
	DirAccess.make_dir_recursive_absolute(ch.call("parties"))
	_ecrire_json(ch.call("sauvegarde.json"), {"apparence": {"nom": "Kastor", "classe": "paladin"}, "quetes": {"bois": 2}, "version": 1, "date": "2026-12-20T10:00:00"})
	var f := FileAccess.open(ch.call("parties/mage.json"), FileAccess.WRITE)
	f.store_string("{ pas du json")
	f.close()
	var messages: Array = S.preparer()
	verifier(int(S.lire("paladin").get("quetes", {}).get("bois", 0)) == 2, "l'ancienne partie devient celle du paladin")
	verifier(FileAccess.file_exists(ch.call("sauvegarde.json")), "l'ancienne partie reste à sa place, intacte")
	verifier(not FileAccess.file_exists(ch.call("parties/mage.json")) and messages.size() == 2, "une partie illisible est mise de côté, avec un message")
	verifier(FileAccess.file_exists(ch.call("secours/paladin-1.json")), "une copie de secours au lancement")
	for i in 6:
		S.preparer()
	verifier(FileAccess.file_exists(ch.call("secours/paladin-5.json")) and not FileAccess.file_exists(ch.call("secours/paladin-6.json")), "cinq copies de secours, pas plus")
	verifier(S.ecrire({"apparence": {"nom": "Lia", "classe": "archer"}, "quetes": {}}), "une nouvelle partie s'écrit")
	verifier(S.parties().size() == 2 and int(S.lire("paladin")["quetes"]["bois"]) == 2, "une nouvelle partie n'écrase pas celle du paladin")
	_ecrire_json(ch.call("parties/barde.json"), {"apparence": {"nom": "Futur", "classe": "barde"}, "version": 99})
	verifier(not S.ecrire({"apparence": {"nom": "X", "classe": "barde"}}) and S.lire("barde").is_empty(), "une partie d'une version plus récente n'est ni chargée ni écrasée")
	verifier(S.parties().filter(func(p): return p["_trop_recente"]).size() == 1, "elle reste visible, marquée")
	verifier(S.de_la_classe("archer") == "de l'archer" and S.de_la_classe("paladin") == "du paladin", "les phrases suivent la classe")
	# Deux parties de la même classe, chacune à sa place (décision de l'auteur : le choix du joueur).
	var p1: String = S.nouvelle_place()
	verifier(S.ecrire({"apparence": {"nom": "Bo", "classe": "archer", "place": p1, "siege": 3}, "quetes": {"x": 1}}), "une deuxième archère s'écrit")
	verifier(S.nouvelle_place() != p1 and int(S.lire(p1)["quetes"]["x"]) == 1 and S.lire("archer")["apparence"]["nom"] == "Lia",
		"deux parties de la même classe, chacune dans son fichier")
	var relue: Array = S.parties().filter(func(p): return p["_place"] == "paladin")
	verifier(relue.size() == 1 and relue[0]["apparence"]["place"] == "paladin", "une ancienne partie garde son fichier quand on la recharge")
	S.racine = "user://"
	_vider(ProjectSettings.globalize_path(bac))


func _ecrire_json(chemin: String, d: Dictionary) -> void:
	var f := FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()


## Vide un bac à sable des tests, sous-dossiers compris ; refuse tout dossier qui n'en est pas un.
func _vider(dossier: String) -> void:
	if not DirAccess.dir_exists_absolute(dossier) or not "_essai_" in dossier:
		return
	for sous in DirAccess.get_directories_at(dossier):
		_vider(dossier.path_join(sous))
	for f in DirAccess.get_files_at(dossier):
		DirAccess.remove_absolute(dossier.path_join(f))
	DirAccess.remove_absolute(dossier)


## Le rattrapage : un aventurier sous le niveau de la région apprend plus vite, jamais plus de ×5 ;
## à niveau égal, trois quêtes font à peu près un niveau.
func _rattrapage() -> void:
	var R = preload("res://scripts/regles_combat.gd")
	verifier(is_equal_approx(R.rattrapage(20, 20), 1.0) and is_equal_approx(R.rattrapage(30, 20), 1.0), "rattrapage nul à niveau égal ou au-dessus")
	verifier(is_equal_approx(R.rattrapage(1, 60), 5.0), "rattrapage plafonné à ×5")
	var trois := 3 * R.xp_quete(30, 30)
	verifier(trois >= R.seuil(30) * 0.9 and trois <= R.seuil(30) * 1.1, "trois quêtes au niveau de la région ≈ un niveau")
	verifier(R.xp_quete(19, 43) >= R.seuil(19) * 3, "une quête aux marches relève vite un aventurier niveau 19")


## L'essai de l'acte II : la chaleur, le délai d'une parole, et ce que coûte une chute dans la neige.
func _froid() -> void:
	const F = preload("res://scripts/froid_regles.gd")
	verifier(F.perte(true, false, false, false) > F.perte(false, false, false, false), "le blizzard vole plus de chaleur")
	verifier(F.perte(true, true, true, true) < F.perte(true, true, false, false), "la fourrure et une bête de feu protègent")
	verifier(F.heures(F.DELAI) == 16, "le délai annoncé est de seize heures")
	var e := {"parole_feux": 1, "parole_feux_reste": F.DELAI}
	verifier(not F.user_delai(e, F.RETARD), "tomber une fois ne rompt pas la parole")
	verifier(not F.rallumer(e, 0) and not F.rallumer(e, 0) and int(e["feux_allumes"]) == 1, "un feu ne compte qu'une fois")
	F.rallumer(e, 1)
	verifier(F.rallumer(e, 2) and int(e["parole_feux"]) == 2, "trois feux à temps : parole tenue")
	verifier(not F.user_delai(e, 9999.0) and int(e["parole_feux"]) == 2, "une parole tenue ne se rompt plus")
	var r := {"parole_feux": 1, "parole_feux_reste": F.DELAI}
	F.user_delai(r, F.RETARD)
	verifier(F.user_delai(r, F.RETARD) and int(r["parole_feux"]) == 3, "tomber deux fois : parole rompue")
	for n in 3:
		verifier(not F.rallumer(r, n), "des feux trop tardifs ne tiennent pas la parole")
	var s := {}
	verifier(not F.user_delai(s, 9999.0) and not s.has("parole_feux"), "sans promesse, aucun délai")


## Le vol de Ressac : chaque palier passe toujours, et ne fait que durcir, d'un bout à l'autre et de l'un au suivant.
func _vol() -> void:
	const V = preload("res://scripts/vol_regles.gd")
	for n in V.PALIERS.size():
		for doux in [false, true]:
			var v = V.new(n, doux)
			var libre := true
			var d := 0.0
			while d <= v.longueur():
				libre = libre and not v.touche(v.passage(d), d, d)
				d += 5.0
			verifier(libre, "palier %d%s : il y a toujours un passage" % [n + 1, " doux" if doux else ""])
			# Un pilote limité à la vraie vitesse de Ressac, et qui réagit un dixième de seconde trop tard.
			var x: float = v.passage(0.0)
			var chocs := 0
			d = 0.0
			while d < v.longueur():
				d += v.vitesse(d) / 60.0
				x = move_toward(x, v.passage(d - v.vitesse(d) * 0.1), V.LATERAL / 60.0)
				chocs += int(v.touche(x, d, d))
			verifier(chocs == 0, "palier %d%s : un pilote en retard passe quand même (%d chocs)" % [n + 1, " doux" if doux else "", chocs])
		var dur = V.new(n)
		verifier(dur.vitesse(9000.0) > dur.vitesse(1000.0) and dur.couloir(9000.0) < dur.couloir(1000.0), "palier %d : tout se resserre" % (n + 1))
		if n > 0:
			var avant: Dictionary = V.PALIERS[n - 1]
			var ici: Dictionary = V.PALIERS[n]
			verifier(ici["vitesse"][0] >= avant["vitesse"][1] and ici["couloir"][0] <= avant["couloir"][1], "palier %d : repart d'où finit le précédent" % (n + 1))


## Le palier 2 : une route existe jusqu'au soleil, même pour un pilote en retard ; battre des ailes ne suffit pas ;
## et tout durcit à mesure qu'on monte.
func _vol_vents() -> void:
	const V = preload("res://scripts/vol_vents_regles.gd")
	for doux in [false, true]:
		for retard in [0, 6, 12, 18]:    # en soixantièmes de seconde
			var v = V.new(doux)
			var file: Array = []
			var fait := ""
			var chocs := 0
			while v.temps < 120.0 and fait != "haut":
				file.append(v.pilote())
				fait = v.avancer(1.0 / 60.0, file.pop_front() if file.size() > retard else Vector2.ZERO)
				chocs += int(fait in ["foudroye", "orage"])
			verifier(fait == "haut" and chocs < 3, "tempête%s, retard %d : le pilote passe avec un cœur ou plus (%s, %d chocs)" % [" douce" if doux else "", retard, fait, chocs])
	var tete := V.new()
	var pris := 0
	while tete.temps < 60.0 and pris < 3 and tete.sommet < V.HAUT:
		pris += int(tete.avancer(1.0 / 60.0, Vector2(0, 1)) in ["foudroye", "orage"])
	verifier(pris == 3 and tete.progres() < 0.5, "battre des ailes sans chercher le vent ne mène nulle part")
	var p := V.new()    # le plongeon : de la vitesse, rendue en partie seulement
	p.h = 3000.0
	p.colonnes = []
	for n in 48:
		p.avancer(1.0 / 60.0, Vector2(0, -1))
	var creux: float = p.h
	for n in 60:
		p.avancer(1.0 / 60.0, Vector2.ZERO)
	verifier(p.h > creux + 100.0 and p.h < 3000.0, "relâcher après un plongeon fait remonter, moins haut qu'au départ")
	for n in 10:
		var a := n / 10.0
		var b := (n + 1) / 10.0
		verifier(V.vitesse_orage(b) > V.vitesse_orage(a) and V.avance_max(b) < V.avance_max(a) and V.delai_foudre(b) < V.delai_foudre(a)
			and V.force_rafale(b) > V.force_rafale(a) and V.delai_rafale(b) < V.delai_rafale(a), "tempête : plus dur à %d %% qu'à %d %%" % [b * 100, a * 100])
