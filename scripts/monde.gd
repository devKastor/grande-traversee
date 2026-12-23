extends Node2D
## Le monde : La Hurlante, l'aventurier, les habitants d'Ambiosse, la caméra, la carte et les dialogues.

const Ile = preload("res://scripts/ile.gd")
const Joueur = preload("res://scripts/joueur.gd")
const Pnj = preload("res://scripts/pnj.gd")
const Dialogue = preload("res://scripts/dialogue.gd")
const Apparence = preload("res://scripts/apparence.gd")
const Hud = preload("res://scripts/hud.gd")
const Sauvegarde = preload("res://scripts/sauvegarde.gd")
const Quetes = preload("res://scripts/quetes.gd")
const Objet = preload("res://scripts/objet.gd")
const LIEUX_CARTE := ["NORD", "SUD", "OUEST", "VOLCAN"]
const PORTEE := 44.0

var ile
var joueur
var donnees: Dictionary
var habitants: Array = []
var hud
var dialogue
var zone_actuelle := -1
var proche = null
var quetes: Dictionary = {}
var objets: Array = []
var entites: Node2D
var _avant_dialogue: Dictionary = {}


func preparer(d: Dictionary, partie: Dictionary = {}) -> void:
	donnees = d.duplicate()
	quetes = partie.get("quetes", {})
	for c in Apparence.CLASSES:
		if c[0] == donnees["classe"]:
			donnees["classe_nom"] = c[1]
	ile = Ile.new()
	ile.generer(7)
	for m in ile.morceaux:
		var s := Sprite2D.new()
		s.texture = ImageTexture.create_from_image(m[0])
		s.centered = false
		s.position = m[1]
		add_child(s)
	ile.morceaux.clear()

	# Personnages triés par profondeur : qui est plus bas passe devant.
	entites = Node2D.new()
	entites.y_sort_enabled = true
	add_child(entites)

	joueur = Joueur.new()
	joueur.ile = ile
	joueur.donnees = donnees
	joueur.position = ile.depart
	if partie.has("position"):
		var p: Array = partie["position"]
		var pos := Vector2(float(p[0]), float(p[1]))
		if ile.marchable_px(pos):
			joueur.position = pos
	entites.add_child(joueur)

	var fiches = JSON.parse_string(FileAccess.get_file_as_string("res://donnees/pnj.json"))
	for f in fiches:
		var h = Pnj.new()
		h.donnees = f
		h.ile = ile
		var l: Array = f["lieu"]
		h.position = ile.lieu(l[0], int(l[1]), int(l[2]))
		h.maison = h.position
		entites.add_child(h)
		habitants.append(h)
	_poser_objets()

	var cam := Camera2D.new()
	cam.zoom = Vector2(2, 2)
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = Ile.W * Ile.T
	cam.limit_bottom = Ile.H * Ile.T
	cam.position_smoothing_enabled = true
	joueur.add_child(cam)

	_hud()


func _hud() -> void:
	hud = Hud.new()
	add_child(hud)
	hud.preparer(ile, "%s — %s" % [donnees["nom"], donnees.get("classe_nom", "")])
	hud.quitter.connect(func():
		sauver()
		get_tree().quit())
	hud.journal_demande.connect(func(): hud.basculer_journal(Quetes.journal(quetes)))
	hud.sauvegarder.connect(func():
		hud.dire("Partie sauvegardée." if sauver() else "La sauvegarde a échoué.", "sauver")
		hud.basculer_menu())
	dialogue = Dialogue.new()
	hud.add_child(dialogue)
	dialogue.ferme.connect(_fin_dialogue)


func _poser_objets() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for def in Quetes.OBJETS:
		var cases: Array = []
		var z: int = Ile.Zone[def[2]]
		var sol_voulu: int = Ile.Sol[def[3]]
		for y in ile.H:
			for x in ile.W:
				var i: int = ile.idx(x, y)
				if ile.zone[i] == z and ile.sol[i] == sol_voulu and ile.deco[i] == Ile.Deco.RIEN and ile.pied[i] == 0:
					cases.append(Vector2i(x, y))
		for n in mini(def[4], cases.size()):
			var c: Vector2i = cases[rng.randi_range(0, cases.size() - 1)]
			var id := "%s_%d" % [def[0], n]
			if quetes.has("pris_" + id):
				continue
			var o = Objet.new()
			o.id = id
			o.compteur = def[0]
			o.nom = def[1]
			o.couleur = def[5]
			o.icone = def[6]
			o.position = Vector2(c) * ile.T + Vector2(16, 20)
			entites.add_child(o)
			objets.append(o)


func _ramasser(o) -> void:
	objets.erase(o)
	quetes["pris_" + o.id] = 1
	quetes[o.compteur] = int(quetes.get(o.compteur, 0)) + 1
	hud.dire("%s ramassée (%d)" % [o.nom, quetes[o.compteur]], o.icone)
	Style.jouer("ramasser", -4.0)
	o.queue_free()


func sauver() -> bool:
	var app := donnees.duplicate()
	app.erase("classe_nom")
	return Sauvegarde.ecrire({"apparence": app, "position": [joueur.position.x, joueur.position.y],
		"quetes": quetes})


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and joueur != null:
		sauver()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.is_pressed() and not event.is_echo()):
		return
	if dialogue.visible:
		return
	match event.physical_keycode:
		KEY_ESCAPE:
			if hud.journal.visible:
				hud.basculer_journal("")
			elif hud.plan.visible:
				hud.basculer_plan()
			else:
				hud.basculer_menu()
		KEY_M:
			hud.basculer_plan()
		KEY_J:
			hud.basculer_journal(Quetes.journal(quetes))
		KEY_E:
			if proche != null and not hud.ouvert():
				parler(proche)


func parler(h) -> void:
	joueur.bloque = true
	h.occupe = true
	h.regarder(joueur.position)
	hud.indice.text = ""
	_avant_dialogue = quetes.duplicate()
	dialogue.ouvrir(h.donnees, donnees, quetes)


func _fin_dialogue() -> void:
	joueur.bloque = false
	for q in Quetes.QUETES:
		var avant := int(_avant_dialogue.get(q["id"], 0))
		var apres := int(quetes.get(q["id"], 0))
		if apres != avant:
			hud.dire(("Nouvelle quête : %s  (J : journal)" if apres == 1 else "Quête accomplie : %s") % q["titre"], "quete")
			Style.jouer("quete", -4.0)
	if int(quetes.get("potions", 0)) > int(_avant_dialogue.get("potions", 0)):
		hud.dire("Tu reçois %d potions de soin." % (int(quetes["potions"]) - int(_avant_dialogue.get("potions", 0))), "potion")
	for h in habitants:
		h.occupe = false


func _process(_delta: float) -> void:
	if joueur == null:
		return
	joueur.bloque = dialogue.visible or hud.ouvert()
	hud.aide.visible = not dialogue.visible
	var z: int = ile.zone_px(joueur.position)
	if z != zone_actuelle:
		zone_actuelle = z
		hud.lieu(Ile.NOMS_ZONES[z])
		if z != Ile.Zone.MER:
			Style.jouer("lieu", -14.0)
		var nom_zone: String = Ile.Zone.keys()[z]
		if nom_zone in LIEUX_CARTE and not quetes.has("vu_" + nom_zone):
			quetes["vu_" + nom_zone] = 1
			quetes["lieux_vus"] = int(quetes.get("lieux_vus", 0)) + 1
			if int(quetes.get("carte", 0)) == 1:
				hud.dire("Anouk sera contente : %d coin(s) de l'île sur 4." % quetes["lieux_vus"], "lieu")
	if not quetes.has("cote_sud_vue") and ile.sol_px(joueur.position) == Ile.Sol.SABLE_NOIR:
		quetes["cote_sud_vue"] = 1
		hud.dire("L'eau de la côte noire luit d'une lueur violette…", "lieu")
	for o in objets:
		if is_instance_valid(o) and o.position.distance_to(joueur.position) < 18.0:
			_ramasser(o)
	hud.suivre(joueur.position)
	proche = null
	var meilleur := PORTEE
	for h in habitants:
		var dist: float = h.position.distance_to(joueur.position)
		h.etiquette.visible = dist < 160.0
		if dist < meilleur:
			meilleur = dist
			proche = h
	if not dialogue.visible:
		hud.indice.text = ("E : parler à %s" % proche.donnees["nom"]) if proche else ""
