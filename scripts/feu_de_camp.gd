extends Control
## Le sélecteur de parties : les aventuriers des parties en demi-cercle autour d'un feu de camp.
## Sept places, une par classe, dans l'ordre des classes ; une place libre reste une souche vide.
## Un grand « + » crée une nouvelle partie. Flèches ou clic pour choisir, Entrée ou double clic pour partir.

signal partir(partie: Dictionary)
signal nouvelle

const Personnage = preload("res://scripts/personnage.gd")
const Apparence = preload("res://scripts/apparence.gd")
const Sauvegarde = preload("res://scripts/sauvegarde.gd")
const Style = preload("res://scripts/style.gd")

var parties: Array = []        # telles que Sauvegarde.parties() les rend
var messages: Array = []
var _places: Array = []        # [classe, partie ou {}, position du pied, personnage ou null]
var _choisie := -1
var _t := 0.0
var _etoiles: Array = []
var _fiche: Label
var _bouton_partir: Button
var _bouton_plus: Button
var _braises: Array = []       # [position, vitesse, vie]
var _fond: Texture2D           # la lande peinte, la nuit (assets/decor/accueil.webp)


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var chemin := "res://assets/decor/accueil.webp"
	if FileAccess.file_exists(chemin):
		_fond = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(chemin)))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 90:
		_etoiles.append([Vector2(rng.randf(), rng.randf() * 0.5), rng.randf_range(0.6, 1.8), rng.randf() * TAU])
	var par_classe := {}
	for p in parties:
		par_classe[p["_classe"]] = p
	for c in Apparence.CLASSES:
		var p: Dictionary = par_classe.get(c[0], {})
		var perso = null
		if not p.is_empty():
			perso = Personnage.new()
			perso.appliquer(p["apparence"])
			if p["_trop_recente"]:
				perso.modulate = Color(0.55, 0.55, 0.6, 0.8)
			add_child(perso)
		_places.append([c[0], p, Vector2.ZERO, perso])
	_interface()
	resized.connect(_placer)
	_placer()
	# La partie la plus récente qu'on peut jouer est choisie d'office.
	for p in parties:
		if not p["_trop_recente"]:
			_choisir(_index_de(p["_classe"]))
			break
	if _choisie < 0:
		_choisir(-1)


func _index_de(classe: String) -> int:
	for i in _places.size():
		if _places[i][0] == classe:
			return i
	return -1


func _interface() -> void:
	var titre := Label.new()
	titre.text = "Héréga : la Grande Traversée"
	titre.add_theme_font_size_override("font_size", 40)
	titre.add_theme_color_override("font_color", Color("e8c27a"))
	titre.add_theme_color_override("font_outline_color", Color("1a120c"))
	titre.add_theme_constant_override("outline_size", 6)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	titre.offset_top = 26
	titre.name = "Titre"
	add_child(titre)
	_fiche = Label.new()
	_fiche.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_fiche.add_theme_font_size_override("font_size", 18)
	_fiche.add_theme_color_override("font_color", Color("f0dcae"))
	_fiche.add_theme_color_override("font_outline_color", Color("1a120c"))
	_fiche.add_theme_constant_override("outline_size", 5)
	_fiche.set_meta("chiffres", true)
	add_child(_fiche)
	_bouton_partir = Button.new()
	_bouton_partir.custom_minimum_size = Vector2(360, 50)
	_bouton_partir.add_theme_font_size_override("font_size", 20)
	_bouton_partir.pressed.connect(_lancer)
	_bouton_partir.focus_mode = Control.FOCUS_NONE    # les flèches choisissent une place, pas un bouton
	add_child(_bouton_partir)
	_bouton_plus = Button.new()
	_bouton_plus.text = "+"
	_bouton_plus.custom_minimum_size = Vector2(76, 76)
	_bouton_plus.add_theme_font_size_override("font_size", 46)
	_bouton_plus.add_theme_stylebox_override("normal", Style.boite(Color("3a2a1c", 0.85), Color("e8c27a"), 3, 38))
	_bouton_plus.add_theme_stylebox_override("hover", Style.boite(Color("5a4026", 0.95), Color("ffe2a0"), 3, 38))
	_bouton_plus.add_theme_stylebox_override("pressed", Style.boite(Color("6a4a2a"), Color("ffe2a0"), 3, 38))
	_bouton_plus.add_theme_stylebox_override("disabled", Style.boite(Color("2a2018", 0.6), Color("6a5a44"), 3, 38))
	_bouton_plus.add_theme_stylebox_override("focus", Style.boite(Color(0, 0, 0, 0), Color("ffe2a0"), 2, 38))
	_bouton_plus.pressed.connect(func(): nouvelle.emit())
	_bouton_plus.focus_mode = Control.FOCUS_NONE
	var libres := _places.filter(func(p): return p[1].is_empty()).size()
	if libres == 0:
		_bouton_plus.disabled = true    # une partie par classe : les sept sont prises, rien ne s'écrase
		_bouton_plus.tooltip_text = "Une partie par classe : les sept sont déjà en route."
	else:
		_bouton_plus.tooltip_text = "Nouvelle partie (%d place%s libre%s autour du feu)" % [libres, "s" if libres > 1 else "", "s" if libres > 1 else ""]
	add_child(_bouton_plus)
	var plus_texte := Label.new()
	plus_texte.name = "PlusTexte"
	plus_texte.text = "Nouvelle partie"
	plus_texte.add_theme_font_size_override("font_size", 15)
	plus_texte.add_theme_color_override("font_color", Color("c9b48a") if libres > 0 else Color("6a5a44"))
	plus_texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(plus_texte)
	if not messages.is_empty():
		var l := Label.new()
		l.name = "Messages"
		l.text = "\n".join(messages)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.add_theme_font_size_override("font_size", 15)
		l.add_theme_color_override("font_color", Color("c9b48a"))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(l)


## Le feu au milieu bas de l'écran ; les sept places en demi-cercle derrière lui.
func _centre() -> Vector2:
	return Vector2(size.x * 0.5, size.y * (0.75 if _fond else 0.66))


func _rayon() -> Vector2:
	if _fond:    # sur la lande peinte, le cercle reste dans la clairière, sous l'horizon
		return Vector2(minf(size.x * 0.36, 520.0), minf(size.y * 0.115, 110.0))
	return Vector2(minf(size.x * 0.36, 520.0), minf(size.y * 0.26, 210.0))


func _echelle() -> float:
	return clampf(floor(size.y / 300.0), 2.0, 4.0)


func _placer() -> void:
	var c := _centre()
	var r := _rayon()
	var n := _places.size()
	for i in n:
		# De gauche à droite, sur la moitié haute de l'ellipse (derrière le feu).
		var a := PI + PI * (float(i) + 0.5) / float(n)
		_places[i][2] = c + Vector2(cos(a) * r.x, sin(a) * r.y * 0.9) + Vector2(0, -10)
		var perso = _places[i][3]
		if perso:
			var e := _echelle()
			perso.scale = Vector2(e, e)
			perso.position = _places[i][2]
			# Chacun regarde le feu : de face au milieu, de profil sur les bords.
			var dx: float = c.x - _places[i][2].x
			perso.direction = 2 if absf(dx) < r.x * 0.45 else (3 if dx > 0 else 1)
			perso.z_index = int(_places[i][2].y)
	_fiche.size = Vector2(size.x, 0)
	var y_fiche := size.y * (0.845 if _fond else 0.80)
	_fiche.position = Vector2(0, y_fiche)
	_bouton_partir.position = Vector2(size.x * 0.5 - 180, y_fiche + (38 if _fond else 54))
	_bouton_plus.position = Vector2(size.x - 130, size.y - 150)
	var pt: Label = get_node("PlusTexte")
	pt.size = Vector2(160, 0)
	pt.position = Vector2(size.x - 172, size.y - 68)
	if has_node("Messages"):
		var m: Label = get_node("Messages")
		m.size = Vector2(minf(size.x - 360, 760), 0)
		m.position = Vector2((size.x - m.size.x) * 0.5, size.y - 46 - 20 * messages.size())
	queue_redraw()


func _choisir(i: int) -> void:
	_choisie = i
	if i < 0 or _places[i][1].is_empty():
		_fiche.text = ("La place %s attend son aventurier." % Sauvegarde.de_la_classe(_places[i][0])) if i >= 0 else "Personne n'est encore assis au feu."
		_bouton_partir.text = "Nouvelle partie"
		_bouton_partir.disabled = _bouton_plus.disabled
		_bouton_partir.set_meta("nouvelle", true)
	else:
		var p: Dictionary = _places[i][1]
		var secondes := int(float(p.get("quetes", {}).get("temps_jeu", 0.0)))
		var ligne := "%s · %s · niveau %d · %d h %02d min de voyage" % [p["apparence"].get("nom", ""), Sauvegarde.nom_classe(p["_classe"]),
				int(p.get("aventurier", {}).get("niveau", 1)), secondes / 3600, (secondes / 60) % 60]
		if p["_trop_recente"]:
			ligne += "\nCette partie vient d'une version plus récente du jeu : elle reste intacte."
		_fiche.text = ligne
		_bouton_partir.text = "Continuer avec %s" % p["apparence"].get("nom", "")
		_bouton_partir.disabled = p["_trop_recente"]
		_bouton_partir.set_meta("nouvelle", false)
	queue_redraw()


func _lancer() -> void:
	if _bouton_partir.disabled:
		return
	if _bouton_partir.get_meta("nouvelle", false):
		nouvelle.emit()
	else:
		partir.emit(_places[_choisie][1])


func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		var i := _place_sous(ev.position)
		if i >= 0:
			_choisir(i)
			if ev.double_click:
				_lancer()
			accept_event()
	elif ev is InputEventMouseMotion:
		var i := _place_sous(ev.position)
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if i >= 0 else Control.CURSOR_ARROW


func _unhandled_input(ev: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if ev.is_action_pressed("ui_left") or ev.is_action_pressed("ui_right"):
		var pas := -1 if ev.is_action_pressed("ui_left") else 1
		var n := _places.size()
		var i := _choisie
		for k in n:
			i = posmod(i + pas, n)
			if not _places[i][1].is_empty():
				break
		_choisir(i)
		get_viewport().set_input_as_handled()
	elif ev.is_action_pressed("ui_accept"):
		_lancer()
		get_viewport().set_input_as_handled()


func _place_sous(p: Vector2) -> int:
	var e := _echelle()
	for i in _places.size():
		var pied: Vector2 = _places[i][2]
		if Rect2(pied + Vector2(-18, -58) * e, Vector2(36, 62) * e).has_point(p):
			return i
	return -1


func _process(delta: float) -> void:
	_t += delta
	# Braises qui montent du feu.
	if randf() < delta * 14.0:
		_braises.append([_centre() + Vector2(randf_range(-14, 14), -8), Vector2(randf_range(-12, 12), randf_range(-70, -40)), randf_range(1.0, 2.2)])
	for b in _braises:
		b[0] += b[1] * delta
		b[1].x += sin(_t * 3.0 + b[2] * 5.0) * 10.0 * delta
		b[2] -= delta
	_braises = _braises.filter(func(b): return b[2] > 0.0)
	queue_redraw()


func _draw() -> void:
	var c := _centre()
	var r := _rayon()
	var vacille := 0.92 + 0.08 * sin(_t * 9.0) * sin(_t * 5.3 + 1.0)
	if _fond:
		_dessiner_fond(c, r)
	else:
		_ciel_dessine(c, r)
	for k in 16:
		var f := 1.0 - k / 16.0
		_ellipse(c + Vector2(0, -12), r * (0.3 + (0.8 if _fond else 1.0) * f), Color(1.0, 0.55, 0.2, 0.022 * vacille))
	_reste(c, vacille)


## La lande peinte, couvrant l'écran sans déformer, un peu assombrie pour que le feu porte.
func _dessiner_fond(c: Vector2, r: Vector2) -> void:
	var t := _fond.get_size()
	var e := maxf(size.x / t.x, size.y / t.y)
	var taille := t * e
	draw_texture_rect(_fond, Rect2((size - taille) * 0.5, taille), false, Color(0.78, 0.78, 0.85))
	for s in _etoiles:    # quelques étoiles qui scintillent par-dessus la peinture
		var a: float = 0.5 + 0.5 * sin(_t * 1.3 + s[2])
		if s[1] > 1.4:
			draw_circle(Vector2(s[0].x * size.x, s[0].y * size.y * 0.7), s[1] * 0.8, Color(1, 0.96, 0.85, 0.35 * a))


func _ciel_dessine(c: Vector2, r: Vector2) -> void:
	# Ciel de nuit, du bleu profond au brun près du sol.
	var haut := Color("0e1424")
	var bas := Color("2a2018")
	var bandes := 24
	for k in bandes:
		var y0 := size.y * k / bandes
		draw_rect(Rect2(0, y0, size.x, size.y / bandes + 1), haut.lerp(bas, float(k) / bandes))
	for s in _etoiles:
		var a: float = 0.5 + 0.5 * sin(_t * 1.3 + s[2])
		draw_circle(Vector2(s[0].x * size.x, s[0].y * size.y), s[1], Color(1, 0.96, 0.85, 0.25 + 0.55 * a))
	# La lande sombre, puis le cercle de terre battue que le feu éclaire.
	draw_rect(Rect2(0, size.y * 0.52, size.x, size.y * 0.48), Color("1c1a12"))
	_ellipse(c + Vector2(0, -20), r * 1.35, Color("2b2416"))


func _reste(c: Vector2, vacille: float) -> void:
	# Les places : une souche sous chaque aventurier ; la place choisie a un liseré doré.
	for i in _places.size():
		var pied: Vector2 = _places[i][2]
		var libre: bool = _places[i][1].is_empty()
		_ellipse(pied + Vector2(0, 2), Vector2(26, 9), Color(0, 0, 0, 0.35))
		if libre:
			_souche(pied)
		if i == _choisie:
			_anneau(pied + Vector2(0, 2), Vector2(34, 12), Color("e8c27a", 0.6 + 0.3 * sin(_t * 4.0)))
	# Le nom de chacun, au-dessus de sa tête.
	var police := get_theme_default_font()
	var e := _echelle()
	for i in _places.size():
		var pied: Vector2 = _places[i][2]
		var p: Dictionary = _places[i][1]
		var texte: String = p["apparence"].get("nom", "") if not p.is_empty() else Sauvegarde.nom_classe(_places[i][0])
		var coul := Color("f0dcae") if not p.is_empty() else Color("8a7a60", 0.8)
		var hauteur := 60.0 * e if not p.is_empty() else 30.0
		var taille := 16 if not p.is_empty() else 13
		var w := police.get_string_size(texte, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x
		draw_string_outline(police, pied + Vector2(-w * 0.5, -hauteur), texte, HORIZONTAL_ALIGNMENT_LEFT, -1, taille, 4, Color("1a120c"))
		draw_string(police, pied + Vector2(-w * 0.5, -hauteur), texte, HORIZONTAL_ALIGNMENT_LEFT, -1, taille, coul)
	_feu(c, vacille)
	for b in _braises:
		draw_circle(b[0], 1.6, Color(1.0, 0.7, 0.3, clampf(b[2], 0.0, 1.0)))


func _feu(c: Vector2, vacille: float) -> void:
	# Pierres du foyer.
	for k in 9:
		var a := TAU * k / 9.0
		var p := c + Vector2(cos(a) * 34, sin(a) * 13)
		_ellipse(p, Vector2(9, 6), Color("4a4438"))
		_ellipse(p + Vector2(-1, -2), Vector2(6, 3), Color("6a6252"))
	# Bûches croisées.
	draw_line(c + Vector2(-26, 4), c + Vector2(24, -6), Color("3a2414"), 9.0)
	draw_line(c + Vector2(-22, -6), c + Vector2(26, 4), Color("4a2e18"), 9.0)
	_ellipse(c + Vector2(26, 4), Vector2(4, 4.5), Color("8a6a40"))
	_ellipse(c + Vector2(-26, 4), Vector2(4, 4.5), Color("8a6a40"))
	# Flammes : trois couches qui ondulent.
	var couches := [[Color("c2361a"), 30.0, 78.0], [Color("f07a1e"), 22.0, 60.0], [Color("ffd25a"), 12.0, 38.0]]
	for k in couches.size():
		var coul: Color = couches[k][0]
		var larg: float = couches[k][1]
		var haut: float = couches[k][2] * vacille
		var pts := PackedVector2Array()
		var n := 14
		for j in n + 1:
			var u := float(j) / n
			var x := lerpf(-larg, larg, u)
			var h := haut * pow(sin(PI * u), 1.6) * (0.75 + 0.25 * sin(_t * (7.0 + k) + u * 9.0))
			pts.append(c + Vector2(x + sin(_t * 4.0 + u * 6.0) * 3.0 * (1.0 - absf(u - 0.5) * 2.0), -2 - h))
		pts.append(c + Vector2(larg * 0.8, 2))
		pts.append(c + Vector2(-larg * 0.8, 2))
		draw_colored_polygon(pts, coul)


func _ellipse(p: Vector2, r: Vector2, coul: Color) -> void:
	var pts := PackedVector2Array()
	for k in 28:
		var a := TAU * k / 28.0
		pts.append(p + Vector2(cos(a) * r.x, sin(a) * r.y))
	draw_colored_polygon(pts, coul)


func _anneau(p: Vector2, r: Vector2, coul: Color) -> void:
	var pts := PackedVector2Array()
	for k in 33:
		var a := TAU * k / 32.0
		pts.append(p + Vector2(cos(a) * r.x, sin(a) * r.y))
	draw_polyline(pts, coul, 2.5, true)


func _souche(pied: Vector2) -> void:
	draw_rect(Rect2(pied + Vector2(-16, -18), Vector2(32, 18)), Color("4a3220"))
	_ellipse(pied + Vector2(0, -18), Vector2(16, 6), Color("8a6a44"))
	_ellipse(pied + Vector2(0, -18), Vector2(10, 3.5), Color("a6845a"))
	_ellipse(pied, Vector2(16, 5), Color("4a3220"))
