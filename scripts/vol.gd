extends CanvasLayer
## La traversée vers le Nordhal, sur le dos de Ressac : cinq paliers, de plus en plus durs (plan de l'acte II).
## Bâti : le palier 1, « Les falaises ». Le parcours et ses règles sont dans vol_regles.gd.
## Trois cœurs ; s'il les perd, Ressac reprend au début du palier. Après trois échecs, un palier plus doux est offert.

signal fini(resultat: String)    # « arrive » ou « quitte »

const V = preload("res://scripts/vol_regles.gd")
const COEURS := 3
const BASE_Y := 560.0            # où se tient Ressac à l'écran (repère de 1280 × 720)
const AVANT := 250.0             # jusqu'où il peut pousser vers l'avant
const ARRIERE := 80.0
const SAUF := 1.5                # secondes sans danger après un choc
const TICK := 1.0 / 120.0
const BATTEMENT := [0, 2, 1, 2]

var palier := 0
var doux := false
var automate := false            # pour les vérifications : Ressac suit le passage tout seul
var parcours
var avance := 0.0
var x := 640.0
var y := 0.0                     # avance de Ressac sur sa place, vers le haut de l'écran
var coeurs := COEURS
var echecs := 0
var chocs := 0
var etat := "vol"                # vol, chute, arrivee, panneau
var temps := 0.0

var _vx := 0.0
var _vy := 0.0
var _sauf := 0.0
var _reste := 0.0
var _secousse := 0.0
var _scene: Node2D
var _roche: Node2D
var _mer: Sprite2D
var _ressac: Sprite2D
var _ombre: Sprite2D
var _poses: Array = []
var _tex_roche: Texture2D
var _pierres: Array = []         # [pierre, bloc, ombre, tombée]
var _vent: CPUParticles2D
var _hud: Control
var _titre: Label
var _noir: ColorRect
var _panneau: Control = null


func _ready() -> void:
	layer = 8
	var fond := ColorRect.new()
	fond.color = Color("0c1a2c")
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	_scene = Node2D.new()
	add_child(_scene)
	_mer = Sprite2D.new()
	_mer.texture = _image("vol_mer")
	_mer.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_mer.region_enabled = true
	_mer.centered = false
	_mer.position = Vector2(-640, -100)
	_mer.modulate = Color(0.95, 1.12, 1.05)
	_scene.add_child(_mer)
	_tex_roche = _image("vol_falaise")
	for n in 3:
		_poses.append(_image("ressac_vol_%d" % n))
	_ombre = Sprite2D.new()
	_ressac = Sprite2D.new()
	for s in [_ombre, _ressac]:
		s.texture = _poses[0]
		s.scale = Vector2(0.52, 0.52)
	_ombre.modulate = Color(0, 0.02, 0.06, 0.42)
	_ombre.scale *= 0.82
	_vent = CPUParticles2D.new()
	_vent.amount = 26
	_vent.lifetime = 0.7
	_vent.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_vent.emission_rect_extents = Vector2(900, 60)
	_vent.position = Vector2(640, -80)
	_vent.direction = Vector2(0, 1)
	_vent.spread = 0.0
	_vent.gravity = Vector2.ZERO
	_vent.texture = _trait()
	_vent.color = Color(1, 1, 1, 0.22)
	_hud = Control.new()
	_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.draw.connect(_dessiner_hud)
	add_child(_hud)
	_titre = Label.new()
	_titre.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_titre.offset_top = 96
	_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titre.add_theme_font_size_override("font_size", 26)
	_titre.add_theme_color_override("font_color", Style.PARCHEMIN)
	_titre.add_theme_color_override("font_outline_color", Color("1a120a"))
	_titre.add_theme_constant_override("outline_size", 8)
	add_child(_titre)
	_noir = ColorRect.new()
	_noir.color = Color(0, 0, 0, 1)
	_noir.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_noir.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_noir)
	commencer()


func _image(nom: String) -> Texture2D:
	return ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://assets/pixel/%s.webp" % nom)))


func _trait() -> Texture2D:
	var i := Image.create(2, 46, false, Image.FORMAT_RGBA8)
	i.fill(Color.WHITE)
	return ImageTexture.create_from_image(i)


## Le palier (re)commence : le même parcours, trois cœurs.
func commencer() -> void:
	if parcours == null or parcours.doux != doux:
		parcours = V.new(palier, doux)
		_batir()
	for q in _pierres:
		_relever(q)
	avance = 0.0
	x = parcours.passage(0.0)
	y = 0.0
	_vx = 0.0
	_vy = 0.0
	_sauf = 0.0
	temps = 0.0
	chocs = 0
	coeurs = COEURS
	_ressac.modulate = Color.WHITE
	_ressac.scale = Vector2(0.52, 0.52)
	_ombre.visible = true
	etat = "vol"
	_noir.color.a = 1.0
	create_tween().tween_property(_noir, "color:a", 0.0, 0.35)
	_titre.text = "%s\n%s" % [parcours.p["nom"], Touches.texte("{haut} {gauche} {bas} {droite} ou les flèches : guider Ressac")]
	_titre.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(2.2)
	tw.tween_property(_titre, "modulate:a", 0.0, 0.8)


# ------------------------------------------------------------------ Le décor

func _batir() -> void:
	if _roche:
		_roche.queue_free()
	for s in [_ombre, _ressac, _vent]:
		if s.get_parent():
			_scene.remove_child(s)
	_pierres.clear()
	_roche = Node2D.new()
	_scene.add_child(_roche)
	var n: int = parcours.chemin.size()
	var bout := 40
	for i in range(0, n - 1, bout):
		var fin := mini(i + bout, n - 1)
		_paroi(parcours.gauche, i, fin, -1.0)
		_paroi(parcours.droite, i, fin, 1.0)
	var alea := RandomNumberGenerator.new()
	alea.seed = 5
	for o in parcours.ilots:
		var b := _bloc(o[2], alea)
		b.position = Vector2(o[0], -o[1])
		_roche.add_child(b)
	for o in parcours.pierres:
		var ombre := Polygon2D.new()
		ombre.polygon = _rond(o[2], alea, 0.0)
		ombre.color = Color(0, 0.01, 0.04, 0.75)
		ombre.position = Vector2(o[0], -o[1])
		_roche.add_child(ombre)
		var b := _bloc(o[2], alea)
		b.position = ombre.position
		_roche.add_child(b)
		_pierres.append([o, b, ombre, false])
	_scene.add_child(_ombre)
	_scene.add_child(_ressac)
	_scene.add_child(_vent)


## Un tronçon de falaise : l'écume au pied, la paroi sombre, puis le dessus en pleine lumière.
func _paroi(bord: PackedFloat32Array, i0: int, i1: int, cote: float) -> void:
	var pied := PackedVector2Array()
	var crete := PackedVector2Array()
	for i in range(i0, i1 + 1):
		pied.append(Vector2(bord[i], -i * V.PAS))
		crete.append(Vector2(bord[i] + cote * (26.0 + 7.0 * sin(i * 1.7)), -i * V.PAS - 10.0))
	var retour := crete.duplicate()
	retour.reverse()
	var face := Polygon2D.new()
	face.polygon = pied + retour
	face.color = Color("1b2230") if cote < 0.0 else Color("2a3344")
	_roche.add_child(face)
	var dessus := Polygon2D.new()
	var loin := 640.0 + cote * 1500.0
	dessus.polygon = crete + PackedVector2Array([Vector2(loin, -i1 * V.PAS - 10.0), Vector2(loin, -i0 * V.PAS - 10.0)])
	_texturer(dessus)
	_roche.add_child(dessus)
	_ligne(pied, Color(0.85, 0.94, 1.0, 0.55), 4.0)
	_ligne(crete, Color(0.72, 0.76, 0.8, 0.5), 2.0)


func _texturer(d: Polygon2D) -> void:
	d.texture = _tex_roche
	d.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	d.uv = d.polygon


func _ligne(points: PackedVector2Array, couleur: Color, largeur: float) -> void:
	var l := Line2D.new()
	l.points = points
	l.width = largeur
	l.default_color = couleur
	_roche.add_child(l)


func _rond(r: float, alea: RandomNumberGenerator, rugueux := 0.14) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in 14:
		pts.append(Vector2.from_angle(k * TAU / 14.0) * r * (1.0 - alea.randf() * rugueux))
	return pts


## Un rocher dans l'eau : l'écume, le flanc, le dessus.
func _bloc(r: float, alea: RandomNumberGenerator) -> Node2D:
	var b := Node2D.new()
	var tour := _rond(r, alea)
	var flanc := Polygon2D.new()
	flanc.polygon = tour
	flanc.color = Color("202838")
	b.add_child(flanc)
	var dessus := Polygon2D.new()
	var pts := PackedVector2Array()
	for q in tour:
		pts.append(q * 0.76 + Vector2(-2, -6))
	dessus.polygon = pts
	_texturer(dessus)
	dessus.texture_offset = Vector2(alea.randf() * 400.0, alea.randf() * 400.0)
	b.add_child(dessus)
	var ecume := Line2D.new()
	ecume.points = tour
	ecume.closed = true
	ecume.width = 4.0
	ecume.default_color = Color(0.85, 0.94, 1.0, 0.6)
	b.add_child(ecume)
	return b


func _relever(q: Array) -> void:
	q[1].visible = false
	q[2].visible = false
	q[3] = false


# ------------------------------------------------------------------ Le vol

func _process(delta: float) -> void:
	if etat != "panneau":
		_reste += minf(delta, 0.25)
		while _reste >= TICK:
			_reste -= TICK
			if etat == "vol":
				_avancer(TICK)
			elif etat == "arrivee":
				avance += parcours.vitesse(avance) * TICK
				y += 420.0 * TICK
				x = move_toward(x, parcours.passage(avance + y), V.LATERAL * TICK)
	_montrer(delta)


func _avancer(dt: float) -> void:
	temps += dt
	avance += parcours.vitesse(avance) * dt
	var dir := Vector2.ZERO
	if automate:
		dir.x = clampf((parcours.passage(avance + y + 40.0) - x) / 14.0, -1.0, 1.0)
	else:
		dir = Vector2(float(Input.is_action_pressed("droite")) - float(Input.is_action_pressed("gauche")),
			float(Input.is_action_pressed("haut")) - float(Input.is_action_pressed("bas")))
	# Il répond vite, avec juste assez d'élan pour qu'on sente son poids.
	_vx = move_toward(_vx, dir.x * V.LATERAL, 3400.0 * dt)
	_vy = move_toward(_vy, dir.y * 280.0, 2200.0 * dt)
	x += _vx * dt
	y = clampf(y + _vy * dt, -ARRIERE, AVANT)
	_sauf = maxf(0.0, _sauf - dt)
	if parcours.touche(x, avance + y, avance):
		if _sauf <= 0.0:
			_choc()
		# Repoussé vers le passage : jamais coincé dans la roche quand la protection s'arrête.
		x = move_toward(x, parcours.passage(avance + y), 620.0 * dt)
		_vx *= 0.9
	if etat == "vol" and avance >= parcours.longueur():
		_arriver()


func _choc() -> void:
	coeurs -= 1
	chocs += 1
	_sauf = SAUF
	_secousse = 1.0
	Style.jouer("coup", -3.0)
	if coeurs > 0:
		return
	etat = "chute"
	echecs += 1
	Style.jouer("ko", -4.0)
	_ombre.visible = false
	var tw := create_tween()
	tw.set_parallel()
	tw.tween_property(_ressac, "scale", Vector2(0.3, 0.3), 0.8)
	tw.tween_property(_ressac, "modulate", Color(0.4, 0.6, 0.8, 0.0), 0.8)
	tw.tween_property(_noir, "color:a", 1.0, 0.5).set_delay(0.5)
	tw.chain().tween_callback(func():
		if echecs % 3 == 0 and not doux:
			_ouvrir_panneau("Ressac reprend son souffle", "Trois fois l'eau froide. Il peut voler un peu moins vite et choisir un chenal plus large. À toi de dire.",
				[["Garder la difficulté", commencer], ["Un palier plus doux", func():
					doux = true
					commencer()]])
		else:
			commencer())


func _arriver() -> void:
	etat = "arrivee"
	Style.jouer("quete", -3.0)
	var tw := create_tween()
	tw.tween_interval(1.1)
	tw.tween_callback(func():
		_ouvrir_panneau("Les falaises sont derrière toi", "%d secondes, %d cœur%s sur %d, %s.\nLes vents arrivent au prochain palier : il n'est pas encore bâti." % [
			roundi(temps), coeurs, "s" if coeurs > 1 else "", COEURS,
			"du premier coup" if echecs == 0 else "après %d chute%s" % [echecs, "s" if echecs > 1 else ""]],
			[["Voler encore", func():
				echecs = 0
				doux = false
				commencer()], ["Revenir au sol", func(): fini.emit("arrive")]]))


func _montrer(delta: float) -> void:
	var taille := get_viewport().get_visible_rect().size
	var e := taille.y / 720.0
	_secousse = maxf(0.0, _secousse - delta * 3.0)
	var tremble := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 9.0 * _secousse
	_scene.scale = Vector2(e, e)
	_scene.position = Vector2((taille.x - 1280.0 * e) / 2.0, 0) + tremble
	_mer.region_rect = Rect2(0, -fmod(avance * 0.92, 512.0), 2560, 920)
	_roche.position.y = BASE_Y + avance
	var pose: Texture2D = _poses[BATTEMENT[int(Time.get_ticks_msec() / 150.0) % 4]]
	_ressac.texture = pose
	_ombre.texture = pose
	_ressac.position = Vector2(x, BASE_Y - y + sin(Time.get_ticks_msec() / 260.0) * 2.0)
	_ressac.rotation = _vx / V.LATERAL * 0.24
	_ombre.position = _ressac.position + Vector2(34, 52)
	_ombre.rotation = _ressac.rotation
	if etat != "chute":
		_ressac.modulate.a = 0.45 if _sauf > 0.0 and int(_sauf * 12.0) % 2 == 0 else 1.0
	_vent.initial_velocity_min = parcours.vitesse(avance) * 2.6
	_vent.initial_velocity_max = parcours.vitesse(avance) * 3.4
	for q in _pierres:
		_montrer_pierre(q)
	_hud.queue_redraw()


## Une pierre : son ombre grandit sur l'eau, elle tombe, puis elle reste plantée dans le chenal.
func _montrer_pierre(q: Array) -> void:
	var devant: float = q[0][1] - avance
	if devant > 700.0 or devant < -260.0:
		if q[1].visible or q[2].visible:
			q[1].visible = false
			q[2].visible = false
		return
	if V.tombee(q[0], avance):
		q[1].visible = true
		q[1].scale = Vector2.ONE
		q[1].modulate.a = 1.0
		q[2].visible = false
		if not q[3]:
			q[3] = true
			_eclabousser(q[1].position, q[0][2])
			Style.jouer("coup", -16.0)
		return
	var k := clampf(1.0 - (devant - V.CHUTE) / 280.0, 0.0, 1.0)
	q[2].visible = k > 0.0
	q[2].scale = Vector2.ONE * lerpf(0.35, 1.0, k)
	q[2].modulate.a = lerpf(0.4, 1.0, k)
	var chute := clampf((k - 0.6) / 0.4, 0.0, 1.0)
	q[1].visible = chute > 0.0
	q[1].scale = Vector2.ONE * lerpf(2.6, 1.0, chute)
	q[1].modulate.a = chute


func _eclabousser(ou: Vector2, r: float) -> void:
	var g := CPUParticles2D.new()
	g.one_shot = true
	g.explosiveness = 1.0
	g.amount = 18
	g.lifetime = 0.5
	g.spread = 180.0
	g.gravity = Vector2.ZERO
	g.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	g.emission_sphere_radius = r
	g.initial_velocity_min = 60.0
	g.initial_velocity_max = 190.0
	g.scale_amount_min = 2.0
	g.scale_amount_max = 6.0
	g.color = Color(0.9, 0.97, 1.0, 0.8)
	g.position = ou
	_roche.add_child(g)
	g.emitting = true
	g.finished.connect(g.queue_free)


# ------------------------------------------------------------------ L'interface

func _dessiner_hud() -> void:
	for n in COEURS:
		_coeur(Vector2(40 + n * 40, 40), n < coeurs)
	# La route : cinq paliers entre l'Illgarde et le Nordhal.
	var l := 420.0
	var o := Vector2(_hud.size.x / 2.0 - l / 2.0, 36)
	_hud.draw_rect(Rect2(o - Vector2(4, 4), Vector2(l + 8, 16)), Color(0.09, 0.06, 0.04, 0.82))
	var fait: float = (palier + clampf(avance / parcours.longueur(), 0.0, 1.0)) / 5.0
	_hud.draw_rect(Rect2(o, Vector2(l * fait, 8)), Style.OR_VIF)
	for n in 6:
		_hud.draw_rect(Rect2(o + Vector2(l * n / 5.0 - 1, -4), Vector2(2, 16)), Color("7a5a32"))
	var f := ThemeDB.fallback_font
	_hud.draw_string(f, o + Vector2(-92, 9), "Illgarde", HORIZONTAL_ALIGNMENT_RIGHT, 80, 15, Style.PARCHEMIN)
	_hud.draw_string(f, o + Vector2(l + 12, 9), "Nordhal", HORIZONTAL_ALIGNMENT_LEFT, 80, 15, Style.PARCHEMIN)


func _coeur(c: Vector2, plein: bool) -> void:
	var pts := PackedVector2Array()
	for k in 24:
		var t := k * TAU / 24.0
		pts.append(c + Vector2(16.0 * pow(sin(t), 3.0), -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))) * 0.95)
	_hud.draw_colored_polygon(pts, Color("d8414a") if plein else Color(0.1, 0.07, 0.06, 0.7))
	pts.append(pts[0])
	_hud.draw_polyline(pts, Color("1a120a"), 2.5)


## choix : [[texte, ce qu'il fait], …]. Le premier est choisi d'avance, au clavier.
func _ouvrir_panneau(titre: String, texte: String, choix: Array) -> void:
	etat = "panneau"
	_panneau = CenterContainer.new()
	_panneau.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panneau)
	var boite := PanelContainer.new()
	_panneau.add_child(boite)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	boite.add_child(col)
	for l in [[titre, 24, Style.OR_VIF], [texte, 17, Style.PARCHEMIN]]:
		var t := Label.new()
		t.text = l[0]
		t.add_theme_font_size_override("font_size", l[1])
		t.add_theme_color_override("font_color", l[2])
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.custom_minimum_size = Vector2(440, 0)
		col.add_child(t)
	for c in choix:
		var b := Button.new()
		b.text = c[0]
		b.custom_minimum_size = Vector2(0, 42)
		b.pressed.connect(func():
			_fermer_panneau()
			c[1].call())
		col.add_child(b)
	(col.get_child(2) as Button).grab_focus.call_deferred()


func _fermer_panneau() -> void:
	if _panneau:
		_panneau.queue_free()
		_panneau = null


## Rien ne passe au monde qui attend dessous ; Échap met en pause.
func _unhandled_input(e: InputEvent) -> void:
	if not e is InputEventKey:
		return
	get_viewport().set_input_as_handled()
	if e.is_pressed() and not e.is_echo() and e.physical_keycode == KEY_ESCAPE and etat == "vol":
		_ouvrir_panneau("Pause", "Ressac plane en rond au-dessus de l'eau.", [["Reprendre", func(): etat = "vol"],
			["Quitter le vol", func(): fini.emit("quitte")]])
