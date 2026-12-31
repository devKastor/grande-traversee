extends SceneTree
## Vérifie tous les dialogues, sans affichage : chaque fichier se lit sans erreur (lignes comprises, « set » bien
## formés, chaque saut mène à un nœud qui existe), aucun nœud n'est en double, chaque condition [si …] est bien
## formée ; puis un vrai parcours chez Bastien.
## Lancer : godot --headless --path . -s tests/test_dialogues.gd
## Sort avec le code 1 si un dialogue est cassé.

const L = preload("res://scripts/dialogue_lecteur.gd")

var echecs := 0


func _init() -> void:
	var fichiers := 0
	var noeud := RegEx.create_from_string("(?m)^~ ([a-z_0-9]+)")
	var condition := RegEx.create_from_string("^\\[si ([^\\]]*)\\]")
	# Les seules formes que comprend le lecteur : « cle », « !cle », « cle >= 2 », « cle > autre_cle ».
	# Toute autre forme serait lue comme une clé inconnue : toujours fausse, sans le moindre message.
	var bien_formee := RegEx.create_from_string("^(!?\\w+|\\w+\\s*(>=|<=|==|!=|>|<)\\s*(-?\\d+|\\w+))$")
	for f in DirAccess.get_files_at("res://dialogues"):
		if not f.ends_with(".dialogue"):
			continue
		fichiers += 1
		var texte := FileAccess.get_file_as_string("res://dialogues/" + f)
		for e in L.new(texte).erreurs:
			verifier(false, "%s : %s" % [f, e])
		var vus := {}
		for m in noeud.search_all(texte):
			verifier(not vus.has(m.get_string(1)), "%s : nœud « %s » en double" % [f, m.get_string(1)])
			vus[m.get_string(1)] = true
		var n := 0
		for ligne in texte.split("\n"):
			n += 1
			var c := condition.search(ligne.strip_edges())
			if c != null:
				verifier(bien_formee.search(c.get_string(1).strip_edges()) != null,
					"%s, ligne %d : condition mal formée « %s »" % [f, n, c.get_string(1)])
	verifier(fichiers > 100, "les dialogues sont trouvés (%d)" % fichiers)
	_parcours_bastien()
	_parcours_halvard()
	_parcours_ressac()
	print("DIALOGUES : %d fichiers, %s" % [fichiers, "tous valides" if echecs == 0 else "%d échec(s)" % echecs])
	quit(1 if echecs > 0 else 0)


func verifier(cond: bool, quoi: String) -> void:
	if not cond:
		echecs += 1
		print("ÉCHEC : ", quoi)


## Un vrai parcours : accepter la quête du bois chez Bastien, puis la rendre avec trois branches dans le sac.
func _parcours_bastien() -> void:
	var b = L.new(FileAccess.get_file_as_string("res://dialogues/bastien.dialogue"))
	var etat := {}
	var e = b.commencer("debut", etat, {"nom": "Lia", "classe": "Mage"})
	while e["type"] == "ligne":
		e = b.suivant()
	e = b.choisir(0)
	while e["type"] == "ligne":
		e = b.suivant()
	verifier(int(etat.get("bois", 0)) == 1, "Bastien donne la quête du bois")
	etat["sac_branche"] = 3
	e = b.commencer("debut", etat, {"nom": "Lia"})
	while e["type"] == "ligne":
		e = b.suivant()
	verifier(int(etat.get("bois", 0)) == 2, "Bastien reçoit les trois branches")
	verifier(int(etat.get("sac_branche", 0)) == 0, "les trois branches quittent le sac")


## Mène une conversation depuis le début : à chaque choix, la première option qui contient un des mots donnés.
func _causer(pnj: String, etat: Dictionary, mots: Array) -> void:
	var l = L.new(FileAccess.get_file_as_string("res://dialogues/%s.dialogue" % pnj))
	var e = l.commencer("debut", etat, {"nom": "Lia"})
	var pas := 0
	while e["type"] != "fin" and pas < 40:
		pas += 1
		if e["type"] == "ligne":
			e = l.suivant()
			continue
		var i := -1
		for k in e["options"].size():
			if not mots.is_empty() and e["options"][k].contains(mots[0]):
				i = k
		if i < 0:
			verifier(mots.is_empty(), "%s : pas de réponse « %s » dans %s" % [pnj, mots[0] if not mots.is_empty() else "", e["options"]])
			return
		mots.pop_front()
		e = l.choisir(i)
	verifier(pas < 40, "%s : la conversation tourne en rond" % pnj)


## Halvard : la parole donnée puis tenue, sans promesse, et rompue puis réparée ; la prime une seule fois.
func _parcours_halvard() -> void:
	var etat := {}
	_causer("halvard", etat, ["bois", "seize heures ?", "Je le jure"])
	verifier(etat.get("feux_veille") == 1 and etat.get("parole_feux") == 1, "Halvard prend la parole")
	etat.merge({"feux_allumes": 3, "parole_feux": 2}, true)
	_causer("halvard", etat, [])
	verifier(etat["feux_veille"] == 2 and etat.get("pieces") == 150, "parole tenue : quête rendue et 150 pièces")
	_causer("halvard", etat, ["bois", "ne promets rien"])
	verifier(etat["feux_veille"] == 1 and etat["parole_feux"] == 0 and etat["feux_allumes"] == 0, "on peut recommencer, sans promettre")
	etat["feux_allumes"] = 3
	_causer("halvard", etat, [])
	verifier(etat["feux_veille"] == 2 and etat["pieces"] == 150, "la prime n'est donnée qu'une fois")
	etat.merge({"feux_veille": 1, "parole_feux": 3, "sac_lichen_givre": 0}, true)
	_causer("halvard", etat, ["réparer", "J'y vais"])
	verifier(etat["feux_veille"] == 1, "sans lichen, la parole reste rompue")
	etat["sac_lichen_givre"] = 4
	_causer("halvard", etat, ["réparer", "Voici quatre"])
	verifier(etat["feux_veille"] == 2 and etat["parole_feux"] == 4 and etat["sac_lichen_givre"] == 0, "quatre lichens réparent la parole")


## Ressac : il emmène ceux qu'il accepte (cinq sceaux) à chaque rencontre, et le testeur tout de suite.
func _parcours_ressac() -> void:
	for cas in [[{"sceaux": 5}, true], [{"sceaux": 5, "vu_ressac": 1}, true], [{"sceaux": 6, "sceau_houle": 1}, true]]:
		_causer("ressac", cas[0], ["Emmène-moi", "Je monte"])
		verifier(cas[0].get("vol_ressac") == 1, "Ressac emmène l'aventurier : %s" % [cas[0]])
	var essai := {"testeur": 1}
	_causer("ressac", essai, ["Je monte"])
	verifier(essai.get("vol_ressac") == 1, "Ressac emmène le testeur")
	var essai2 := {"sceaux": 5, "vol_palier": 1}
	_causer("ressac", essai2, ["Emmène-moi", "Droit vers l'orage"])
	verifier(essai2.get("vol_ressac") == 2, "les falaises franchies, Ressac mène droit à l'orage")
	verifier(not essai.has("vol_palier"), "sinon, il commence par les falaises")
	var refus := {"sceaux": 4}
	_causer("ressac", refus, [])
	verifier(not refus.has("vol_ressac"), "à quatre sceaux, Ressac refuse encore")
