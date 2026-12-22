extends Node2D
## Le monde : La Hurlante, l'aventurier, les habitants d'Ambiosse, la caméra, la carte et les dialogues.

const Ile = preload("res://scripts/ile.gd")
const Joueur = preload("res://scripts/joueur.gd")
const Pnj = preload("res://scripts/pnj.gd")
const Dialogue = preload("res://scripts/dialogue.gd")
const Apparence = preload("res://scripts/apparence.gd")
const PORTEE := 44.0

var ile
var joueur
var donnees: Dictionary
var habitants: Array = []
var bandeau: Label
var indice: Label
var dialogue
var carte: TextureRect
var point: ColorRect
var echelle_carte := 2
var zone_actuelle := -1
var proche = null


func preparer(d: Dictionary) -> void:
	donnees = d.duplicate()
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
	var hud := CanvasLayer.new()
	add_child(hud)
	bandeau = _etiquette(26)
	bandeau.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	bandeau.position = Vector2(340, 24)
	bandeau.size = Vector2(600, 40)
	bandeau.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_child(bandeau)

	var qui := _etiquette(16)
	qui.position = Vector2(16, 12)
	qui.text = "%s — %s" % [donnees["nom"], donnees.get("classe_nom", "")]
	hud.add_child(qui)

	var aide := _etiquette(15)
	aide.position = Vector2(16, 690)
	aide.text = "WASD ou flèches : se déplacer · E : parler · M : agrandir la carte"
	hud.add_child(aide)

	indice = _etiquette(18)
	indice.position = Vector2(340, 600)
	indice.size = Vector2(600, 30)
	indice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hud.add_child(indice)

	# Carte du coin de l'écran
	var cadre := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("2a1d14")
	style.border_color = Color("b8924a")
	style.set_border_width_all(2)
	style.set_content_margin_all(3)
	cadre.add_theme_stylebox_override("panel", style)
	hud.add_child(cadre)
	carte = TextureRect.new()
	carte.texture = ImageTexture.create_from_image(ile.carte_mini())
	carte.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	carte.stretch_mode = TextureRect.STRETCH_SCALE
	cadre.add_child(carte)
	point = ColorRect.new()
	point.color = Color("ffffff")
	point.size = Vector2(7, 7)
	var coeur := ColorRect.new()
	coeur.color = Color("e01818")
	coeur.position = Vector2(1, 1)
	coeur.size = Vector2(5, 5)
	point.add_child(coeur)
	carte.add_child(point)
	_placer_carte(cadre)

	dialogue = Dialogue.new()
	hud.add_child(dialogue)
	dialogue.ferme.connect(_fin_dialogue)


func _placer_carte(cadre: PanelContainer) -> void:
	var taille := Vector2(Ile.W, Ile.H) * echelle_carte
	carte.custom_minimum_size = taille
	cadre.size = taille + Vector2(6, 6)
	if echelle_carte == 2:
		cadre.position = Vector2(1280 - cadre.size.x - 12, 12)
	else:
		cadre.position = (Vector2(1280, 720) - cadre.size) / 2.0


func _etiquette(taille: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", Color("f3e6c4"))
	l.add_theme_color_override("font_outline_color", Color("2a1d14"))
	l.add_theme_constant_override("outline_size", 6)
	return l


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.is_pressed() and not event.is_echo()):
		return
	if dialogue.visible:
		return
	if event.physical_keycode == KEY_E and proche != null:
		parler(proche)
	elif event.physical_keycode == KEY_M:
		echelle_carte = 4 if echelle_carte == 2 else 2
		_placer_carte(carte.get_parent())


func parler(h) -> void:
	joueur.bloque = true
	h.occupe = true
	h.regarder(joueur.position)
	indice.text = ""
	dialogue.ouvrir(h.donnees, donnees)


func _fin_dialogue() -> void:
	joueur.bloque = false
	for h in habitants:
		h.occupe = false


func _process(_delta: float) -> void:
	if joueur == null:
		return
	var z: int = ile.zone_px(joueur.position)
	if z != zone_actuelle:
		zone_actuelle = z
		bandeau.text = Ile.NOMS_ZONES[z]
		bandeau.modulate.a = 1.0
		var tw := create_tween()
		tw.tween_interval(2.5)
		tw.tween_property(bandeau, "modulate:a", 0.0, 1.0)
	point.position = joueur.position / Ile.T * echelle_carte - Vector2(3, 3)
	# Habitant le plus proche
	proche = null
	var meilleur := PORTEE
	for h in habitants:
		var dist: float = h.position.distance_to(joueur.position)
		h.etiquette.visible = dist < 160.0
		if dist < meilleur:
			meilleur = dist
			proche = h
	if not dialogue.visible:
		indice.text = ("E : parler à %s" % proche.donnees["nom"]) if proche else ""
