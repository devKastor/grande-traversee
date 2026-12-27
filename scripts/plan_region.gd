extends Control
## Le plan de la région (M, onglet « Cette région ») : la vraie carte du jeu (sols peints compris), réduite,
## qu'on zoome à la molette (autour du curseur) et qu'on déplace en glissant. Les sentiers connus en pointillé,
## l'aventurier en point rouge. En mode testeur, un clic droit téléporte l'aventurier là où l'on vise.

signal teleporter(pos_px: Vector2)
signal regenerer    # testeur : ressemer les bêtes de la région
signal niveau_heros(n: int)    # testeur : fixer le niveau de l'aventurier
var niveau_actuel: Callable    # testeur : le niveau de l'aventurier, pour garnir le sélecteur
var _niveau: SpinBox

const Rarete = preload("res://scripts/rarete.gd")
## Le GPS des créatures (testeur) : ce que montre le sélecteur. [libellé, raretés montrées ; -1 : la chasse du jour]
const FILTRES := [["Créatures : aucune", []], ["Normales et plus", [1, 2, 3, 4]],
	["Communes", [0]], ["Normales", [1]], ["Rares", [2]], ["Épiques", [3]], ["La chasse du jour", [-1]]]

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
var fournir_creatures: Callable    # donné par le monde : [position, rareté, nom, niveau, traquée] des bêtes
var _gps := Node2D.new()
var _outils: PanelContainer
var _filtre: OptionButton
var _bilan: Label
var _plus_proche := Vector2.INF
var _joueur := Vector2.ZERO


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
	_contenu.add_child(_gps)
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
	_barre_testeur()


## Les outils du testeur, en haut du plan : le GPS des créatures par rareté, et de quoi les ressemer.
func _barre_testeur() -> void:
	_outils = PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.1, 0.07, 0.04, 0.85)
	st.set_corner_radius_all(6)
	st.set_content_margin_all(6)
	_outils.add_theme_stylebox_override("panel", st)
	_outils.position = Vector2(8, 8)
	_outils.visible = false
	add_child(_outils)
	var col := VBoxContainer.new()
	_outils.add_child(col)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	col.add_child(h)
	_filtre = OptionButton.new()
	for f in FILTRES:
		_filtre.add_item(f[0])
	_filtre.tooltip_text = "GPS des créatures : leur place sur le plan, dans la couleur de leur rareté"
	_filtre.item_selected.connect(func(_i): maj_gps())
	h.add_child(_filtre)
	var aller := Button.new()
	aller.text = "Aller à la plus proche"
	aller.tooltip_text = "Te téléporte près de la bête la plus proche du filtre"
	aller.pressed.connect(func():
		if _plus_proche != Vector2.INF:
			teleporter.emit(_plus_proche + Vector2(0, 40)))
	h.add_child(aller)
	var regen := Button.new()
	regen.text = "Régénérer"
	regen.tooltip_text = "Ressème toutes les bêtes de la région : autres places, nouvelles raretés (gardiens et bêtes de quête restent)"
	regen.pressed.connect(func(): regenerer.emit())
	h.add_child(regen)
	var h2 := HBoxContainer.new()
	h2.add_theme_constant_override("separation", 6)
	col.add_child(h2)
	var et := Label.new()
	et.text = "Niveau de l'aventurier"
	et.add_theme_font_size_override("font_size", 14)
	h2.add_child(et)
	_niveau = SpinBox.new()
	_niveau.min_value = 1
	_niveau.max_value = 99
	_niveau.tooltip_text = "Testeur : le niveau de ton aventurier (points d'attribut ajustés, PV pleins)"
	h2.add_child(_niveau)
	var fixer := Button.new()
	fixer.text = "Fixer"
	fixer.pressed.connect(func(): niveau_heros.emit(int(_niveau.value)))
	h2.add_child(fixer)
	_bilan = Label.new()
	_bilan.add_theme_font_size_override("font_size", 13)
	col.add_child(_bilan)


## Le GPS : une pastille par bête du filtre choisi (couleur de sa rareté ; la traquée cerclée d'or).
func maj_gps() -> void:
	for c in _gps.get_children():
		c.queue_free()
	_plus_proche = Vector2.INF
	if not testeur or _filtre == null or not fournir_creatures.is_valid() or _filtre.selected <= 0:
		if _bilan:
			_bilan.text = ""
		return
	var veut: Array = FILTRES[_filtre.selected][1]
	var n := 0
	var noms := {}
	var proche := INF
	var nom_proche := ""
	for b in fournir_creatures.call():
		var garde: bool = veut.has(-1) and b[4] or veut.has(int(b[1]))
		if not garde:
			continue
		n += 1
		noms[b[2]] = int(noms.get(b[2], 0)) + 1
		var d: float = _joueur.distance_to(b[0])
		if d < proche:
			proche = d
			_plus_proche = b[0]
			nom_proche = "%s%s niv. %d" % [b[2], " (%s)" % Rarete.DEGRES[int(b[1])][1].to_lower() if int(b[1]) > 0 else "", b[3]]
		var pastille := Node2D.new()
		pastille.position = b[0]
		var bord := Polygon2D.new()
		var coeur := Polygon2D.new()
		var pb := PackedVector2Array()
		var pc := PackedVector2Array()
		for i in 12:
			pb.append(Vector2.from_angle(TAU * i / 12.0) * (8.0 if b[4] else 6.5))
			pc.append(Vector2.from_angle(TAU * i / 12.0) * 4.5)
		bord.polygon = pb
		bord.color = Color("f0cf7f") if b[4] else Color("1a120b")
		coeur.polygon = pc
		coeur.color = Rarete.DEGRES[int(b[1])][2]
		pastille.add_child(bord)
		pastille.add_child(coeur)
		_gps.add_child(pastille)
	_echelle_gps()
	if n == 0:
		_bilan.text = "Aucune bête de ce genre dans la région."
		return
	var l: Array = []
	for k in noms:
		l.append("%s ×%d" % [k, noms[k]] if noms[k] > 1 else k)
	_bilan.text = "%d bête%s : %s\nLa plus proche : %s, %d pas." % [n, "s" if n > 1 else "", ", ".join(l.slice(0, 6)) + ("…" if l.size() > 6 else ""),
		nom_proche, roundi(proche / ile.T)]


## Les pastilles gardent leur taille à l'écran, quel que soit le zoom.
func _echelle_gps() -> void:
	for c in _gps.get_children():
		c.scale = Vector2.ONE / _contenu.scale.x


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


## Le sélecteur du testeur reprend le niveau actuel de l'aventurier à chaque ouverture du plan.
func garnir_niveau() -> void:
	if _niveau and niveau_actuel.is_valid():
		_niveau.value = int(niveau_actuel.call())


func mettre_testeur(oui: bool) -> void:
	testeur = oui
	_maj_aide()
	if _outils:
		_outils.visible = oui
	maj_gps()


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
	_joueur = pos_px
	_point.position = pos_px
	_point.scale = Vector2.ONE / _contenu.scale.x


## Ouvert : la vue d'ensemble, centrée.
func recadrer() -> void:
	_contenu.scale = Vector2.ONE * _min
	_contenu.position = (TAILLE - Vector2(ile.W, ile.H) * ile.T * _min) / 2.0
	_point.scale = Vector2.ONE / _min
	maj_gps()    # les bêtes bougent : le GPS se refait à chaque ouverture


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
		_echelle_gps()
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
