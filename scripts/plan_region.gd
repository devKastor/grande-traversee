extends Control
## Le plan de la région (M, onglet « Cette région ») : la vraie carte du jeu (sols peints compris), réduite,
## qu'on zoome à la molette (autour du curseur) et qu'on déplace en glissant. Les sentiers connus en pointillé,
## l'aventurier en point rouge. En mode testeur, un clic droit téléporte l'aventurier là où l'on vise.

signal teleporter(pos_px: Vector2)

const TAILLE := Vector2(720, 520)
const ZOOM_MAX := 1.0

var ile
var testeur := false
var _contenu := Node2D.new()
var _traces := Node2D.new()
var _point := Node2D.new()
var _aide: Label
var _glisse := false
var _min := 0.125


func preparer(p_ile) -> void:
	ile = p_ile
	custom_minimum_size = TAILLE
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	var fond := ColorRect.new()
	fond.color = Color("1d4e89")
	fond.size = TAILLE
	fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fond)
	add_child(_contenu)
	_min = minf(TAILLE.x / (ile.W * ile.T), TAILLE.y / (ile.H * ile.T))
	_contenu.scale = Vector2.ONE * _min
	_contenu.add_child(_traces)
	var p := ColorRect.new()
	p.color = Color("e01818")
	p.size = Vector2(9, 9)
	p.position = Vector2(-4.5, -4.5)
	_point.add_child(p)
	_contenu.add_child(_point)
	_aide = Label.new()
	_aide.add_theme_font_size_override("font_size", 13)
	_aide.add_theme_color_override("font_outline_color", Color("1a120b"))
	_aide.add_theme_constant_override("outline_size", 4)
	_aide.position = Vector2(8, TAILLE.y - 24)
	_aide.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_aide)
	_maj_aide()
	maj_traces()


## Les images de la carte, données par le monde une fois rendues : sols peints (shader) et dessus, ou la carte entière.
func garnir(morceaux: Array, sols: Node2D, dessus: Array) -> void:
	var liste: Array = dessus if sols else morceaux
	if sols:
		_contenu.add_child(sols)
		_contenu.move_child(sols, 0)
	for m in liste:
		var s := Sprite2D.new()
		s.texture = m[0]
		s.centered = false
		s.position = m[1]
		s.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_contenu.add_child(s)
		_contenu.move_child(s, _traces.get_index())


func mettre_testeur(oui: bool) -> void:
	testeur = oui
	_maj_aide()


func _maj_aide() -> void:
	if _aide:
		_aide.text = "Molette : zoomer · glisser : se déplacer" + ("  ·  clic droit : s'y téléporter (testeur)" if testeur else "")


## Les sentiers connus (ile.traces, en cases) : un pointillé clair, un point bleu à chaque étape.
func maj_traces() -> void:
	for c in _traces.get_children():
		c.queue_free()
	for t: Array in ile.traces:
		for k in range(1, t.size()):
			var a: Vector2 = (Vector2(t[k - 1]) + Vector2(0.5, 0.5)) * ile.T
			var b: Vector2 = (Vector2(t[k]) + Vector2(0.5, 0.5)) * ile.T
			var n := maxi(1, int(a.distance_to(b) / 24.0))
			for s in n:
				if s % 2 == 0:
					var l := Line2D.new()
					l.width = 10.0
					l.default_color = Color("f3dc8e")
					l.add_point(a.lerp(b, float(s) / n))
					l.add_point(a.lerp(b, float(s + 1) / n))
					_traces.add_child(l)
			var borne := Polygon2D.new()
			var pts := PackedVector2Array()
			for i in 12:
				pts.append(b + Vector2.from_angle(TAU * i / 12.0) * 14.0)
			borne.polygon = pts
			borne.color = Color("6ab0ff")
			_traces.add_child(borne)


func suivre(pos_px: Vector2) -> void:
	_point.position = pos_px
	_point.scale = Vector2.ONE / _contenu.scale.x


## Ouvert : la vue d'ensemble, centrée.
func recadrer() -> void:
	_contenu.scale = Vector2.ONE * _min
	_contenu.position = (TAILLE - Vector2(ile.W, ile.H) * ile.T * _min) / 2.0
	_point.scale = Vector2.ONE / _min


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		var avant := _contenu.scale.x
		var apres := clampf(avant * (1.25 if e.button_index == MOUSE_BUTTON_WHEEL_UP else 0.8), _min, ZOOM_MAX)
		# Le point sous le curseur reste sous le curseur.
		var monde: Vector2 = (e.position - _contenu.position) / avant
		_contenu.scale = Vector2.ONE * apres
		_contenu.position = e.position - monde * apres
		_borner()
		_point.scale = Vector2.ONE / apres
		accept_event()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_glisse = e.pressed
		accept_event()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_RIGHT and testeur:
		teleporter.emit((e.position - _contenu.position) / _contenu.scale.x)
		accept_event()
	elif e is InputEventMouseMotion and _glisse:
		_contenu.position += e.relative
		_borner()
		accept_event()


## La carte ne quitte pas le cadre : au plus, un bord touche le bord du plan.
func _borner() -> void:
	var t: Vector2 = Vector2(ile.W, ile.H) * ile.T * _contenu.scale.x
	for a in 2:
		if t[a] <= TAILLE[a]:
			_contenu.position[a] = (TAILLE[a] - t[a]) / 2.0
		else:
			_contenu.position[a] = clampf(_contenu.position[a], TAILLE[a] - t[a], 0.0)
