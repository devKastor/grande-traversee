extends Node2D
## Le monde : La Hurlante, l'aventurier, les habitants d'Ambiosse, la caméra, la carte et les dialogues.

const Ile = preload("res://scripts/ile.gd")
const Joueur = preload("res://scripts/joueur.gd")
const Pnj = preload("res://scripts/pnj.gd")
const Dialogue = preload("res://scripts/dialogue.gd")
const Apparence = preload("res://scripts/apparence.gd")
const Hud = preload("res://scripts/hud.gd")
const Sauvegarde = preload("res://scripts/sauvegarde.gd")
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
	var entites := Node2D.new()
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
	hud.sauvegarder.connect(func():
		hud.dire("Partie sauvegardée." if sauver() else "La sauvegarde a échoué.")
		hud.basculer_menu())
	dialogue = Dialogue.new()
	hud.add_child(dialogue)
	dialogue.ferme.connect(_fin_dialogue)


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
			if hud.plan.visible:
				hud.basculer_plan()
			else:
				hud.basculer_menu()
		KEY_M:
			hud.basculer_plan()
		KEY_E:
			if proche != null and not hud.ouvert():
				parler(proche)


func parler(h) -> void:
	joueur.bloque = true
	h.occupe = true
	h.regarder(joueur.position)
	hud.indice.text = ""
	dialogue.ouvrir(h.donnees, donnees, quetes)


func _fin_dialogue() -> void:
	joueur.bloque = false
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
