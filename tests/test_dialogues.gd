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
