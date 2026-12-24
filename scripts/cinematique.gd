extends CanvasLayer
## Une petite cinématique : fond, personnages LPC, lumières et paroles, jouée étape par étape.
## Le joueur fait avancer les paroles (Espace, Entrée, la touche « parler » ou clic) ; le reste se joue seul.
## Étapes : {"fond": [couleur haut, couleur bas], "duree"} · {"dit": texte, "qui": nom} ·
## {"acteur": clé, "apparence": dict, "x": 0..1, "dir": 0-3, "echelle"} · {"apparait": clé} ·
## {"eclair": true} · {"noir": durée} · {"jour": durée} · {"cercle": true} · {"ombre": true} ·
## {"bouge": clé, "x": 0..1, "duree"} · {"part": clé} · {"pause": durée} · {"son": nom}

signal fini

const Personnage = preload("res://scripts/personnage.gd")
const Centaure = preload("res://scripts/centaure.gd")

var etapes: Array = []
var _haut: ColorRect
var _degrade: TextureRect
var _scene: Node2D
var _voile: ColorRect
var _boite: PanelContainer
var _qui: Label
var _texte: RichTextLabel
var _acteurs: Dictionary = {}
var _attend := false
var _cercle: Node2D
var _t := 0.0


func jouer(p_etapes: Array) -> void:
	etapes = p_etapes
	layer = 8
	var taille := get_viewport().get_visible_rect().size
	_haut = ColorRect.new()
	_haut.color = Color.BLACK
	_haut.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_haut)
	_degrade = TextureRect.new()
	_degrade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_degrade.stretch_mode = TextureRect.STRETCH_SCALE
	_degrade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(_degrade)
	_scene = Node2D.new()
	add_child(_scene)
	_cercle = Node2D.new()
	_cercle.position = Vector2(taille.x / 2, taille.y * 0.66)
	_cercle.modulate.a = 0.0
	_cercle.draw.connect(_dessiner_cercle)
	_scene.add_child(_cercle)
	_boite = PanelContainer.new()
	_boite.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_boite.offset_top = -170
	_boite.offset_left = 80
	_boite.offset_right = -80
	_boite.offset_bottom = -24
	_boite.modulate.a = 0.0
	add_child(_boite)
	var col := VBoxContainer.new()
	_boite.add_child(col)
	_qui = Label.new()
	_qui.add_theme_font_size_override("font_size", 20)
	_qui.add_theme_color_override("font_color", Color("f0cf7f"))
	col.add_child(_qui)
	_texte = RichTextLabel.new()
	_texte.bbcode_enabled = true
	_texte.fit_content = true
	_texte.add_theme_font_size_override("normal_font_size", 21)
	_texte.add_theme_font_size_override("italics_font_size", 21)
	_texte.add_theme_color_override("default_color", Color("f3e6c4"))
	col.add_child(_texte)
	var aide := Label.new()
	aide.text = "Espace : continuer"
	aide.add_theme_font_size_override("font_size", 12)
	aide.add_theme_color_override("font_color", Color("9a8a6c"))
	aide.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	col.add_child(aide)
	_voile = ColorRect.new()
	_voile.color = Color(0, 0, 0, 1)
	_voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_voile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_voile)
	await _derouler()


func _process(delta: float) -> void:
	_t += delta
	if _cercle and _cercle.modulate.a > 0.0:
		_cercle.queue_redraw()


func _dessiner_cercle() -> void:
	# Cercle de runes qui tourne lentement sous les deux volontés liées.
	var c := Color("9fd8ff")
	_cercle.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.35))
	for k in 3:
		var r := 150.0 + k * 22.0
		_cercle.draw_arc(Vector2.ZERO, r, 0, TAU, 96, Color(c, 0.5 - k * 0.12), 3.0 - k)
	for k in 12:
		var a := _t * 0.4 + k * TAU / 12.0
		var p := Vector2(cos(a), sin(a)) * 161.0
		_cercle.draw_rect(Rect2(p - Vector2(5, 5), Vector2(10, 10)), Color(c, 0.8))
	_cercle.draw_set_transform(Vector2.ZERO)
	for k in 7:
		var x := sin(_t * 0.7 + k * 1.7) * 140.0
		var y := -fmod(_t * 40.0 + k * 53.0, 260.0)
		_cercle.draw_circle(Vector2(x, y), 3.0, Color(c, 0.6 * (1.0 + y / 260.0)))


func _derouler() -> void:
	for e in etapes:
		var d: Dictionary = e
		if d.has("fond"):
			var g := GradientTexture2D.new()
			g.fill_from = Vector2(0.5, 0)
			g.fill_to = Vector2(0.5, 1)
			g.gradient = Gradient.new()
			g.gradient.set_color(0, Color(d["fond"][0]))
			g.gradient.set_color(1, Color(d["fond"][1]))
			_degrade.texture = g
		elif d.has("acteur"):
			var perso = Personnage.new()
			var p: Node2D = perso
			# Un centaure : le buste sur son corps de cheval, réunis dans un même acteur.
			var robe: String = d["apparence"].get("centaure", "")
			if robe != "":
				p = Node2D.new()
				_scene.add_child(p)
				p.add_child(perso)
				var c = Centaure.new()
				p.add_child(c)
				c.preparer(perso, robe)
				p.set_meta("perso", perso)
			else:
				_scene.add_child(p)
			perso.appliquer(d["apparence"])
			perso.direction = int(d.get("dir", 2))
			var taille := get_viewport().get_visible_rect().size
			p.position = Vector2(taille.x * float(d.get("x", 0.5)), taille.y * float(d.get("y", 0.66)))
			p.scale = Vector2.ONE * float(d.get("echelle", 3.0))
			p.modulate.a = 0.0 if d.get("cache", false) else 1.0
			if d.get("halo", false):
				# Halo : une lumière douce derrière le personnage, qui naît et part avec lui.
				var g := GradientTexture2D.new()
				g.width = 256
				g.height = 256
				g.fill = GradientTexture2D.FILL_RADIAL
				g.fill_from = Vector2(0.5, 0.5)
				g.fill_to = Vector2(1.0, 0.5)
				g.gradient = Gradient.new()
				g.gradient.set_color(0, Color(0.75, 0.88, 1.0, 0.55))
				g.gradient.set_color(1, Color(0.75, 0.88, 1.0, 0.0))
				var h := Sprite2D.new()
				h.texture = g
				h.position = Vector2(0, -32)
				h.scale = Vector2(0.42, 0.42)
				h.show_behind_parent = true
				p.add_child(h)
			_acteurs[d["acteur"]] = p
		elif d.has("image"):
			var sp := Sprite2D.new()
			sp.texture = d["texture"]
			var taille := get_viewport().get_visible_rect().size
			sp.position = Vector2(taille.x * float(d.get("x", 0.5)), taille.y * float(d.get("y", 0.6)))
			sp.scale = Vector2.ONE * float(d.get("echelle", 3.0))
			sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_scene.add_child(sp)
			_acteurs[d["image"]] = sp
			if d.get("berce", false):
				# La coque tangue sur la houle.
				var y0 := sp.position.y
				get_tree().process_frame.connect(func():
					if is_instance_valid(sp):
						sp.rotation = sin(_t * 1.3) * 0.02
						sp.position.y = y0 + sin(_t * 1.7) * 5.0)
		elif d.has("cote"):
			# La côte au loin : une ligne de collines sombres qui se lève à l'horizon.
			var terre := Polygon2D.new()
			var taille := get_viewport().get_visible_rect().size
			var pts := PackedVector2Array([Vector2(taille.x * 0.45, taille.y * 0.55)])
			for k in 12:
				var x := taille.x * (0.45 + k * 0.05)
				pts.append(Vector2(x, taille.y * (0.47 - 0.05 * sin(k * 1.3) - 0.03 * sin(k * 2.9))))
			pts.append(Vector2(taille.x, taille.y * 0.55))
			terre.polygon = pts
			terre.color = Color(0.18, 0.26, 0.22, 0.0)
			_scene.add_child(terre)
			_scene.move_child(terre, 1)
			await create_tween().tween_property(terre, "color:a", 0.85, 1.5).finished
		elif d.has("vagues"):
			# Houle : des lignes d'écume qui ondulent sous la coque.
			var mer := Node2D.new()
			var taille := get_viewport().get_visible_rect().size
			mer.draw.connect(func():
				for k in 9:
					var y := taille.y * (0.55 + k * 0.05)
					var pts := PackedVector2Array()
					for x in range(0, int(taille.x) + 40, 40):
						pts.append(Vector2(x, y + sin(x * 0.02 + _t * (1.2 + k * 0.1) + k) * (4.0 + k)))
					mer.draw_polyline(pts, Color(0.8, 0.9, 1.0, 0.12 + k * 0.02), 2.0))
			_scene.add_child(mer)
			_scene.move_child(mer, 0)
			get_tree().process_frame.connect(mer.queue_redraw)
		elif d.has("apparait"):
			var p = _acteurs[d["apparait"]]
			p.modulate = Color(3, 3, 3, 0)
			var tw := create_tween()
			tw.tween_property(p, "modulate", Color(1.6, 1.6, 1.8, 1), 1.2)
			tw.tween_property(p, "modulate", Color.WHITE, 0.8)
			await tw.finished
		elif d.has("part"):
			await create_tween().tween_property(_acteurs[d["part"]], "modulate:a", 0.0, 1.0).finished
		elif d.has("bouge"):
			var p = _acteurs[d["bouge"]]
			var taille := get_viewport().get_visible_rect().size
			var pieds = p.get_meta("perso") if p.has_meta("perso") else p
			var marcheur: bool = "marche" in pieds
			if marcheur:
				pieds.marche = true
			var tw := create_tween().tween_property(p, "position:x", taille.x * float(d["x"]), float(d.get("duree", 1.0)))
			if d.get("attendre", true):
				await tw.finished
			if marcheur:
				pieds.marche = false
		elif d.has("dit"):
			await _dire(d.get("qui", ""), d["dit"])
		elif d.has("meduses"):
			# Des méduses qui luisent sous l'eau noire : elles montent, dérivent, et palpitent.
			var taille := get_viewport().get_visible_rect().size
			var mat := CanvasItemMaterial.new()
			mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			for k in int(d.get("nombre", 12)):
				var m := Sprite2D.new()
				m.texture = d["texture"]
				m.material = mat
				m.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				m.scale = Vector2.ONE * randf_range(1.6, 3.0)
				var p0 := Vector2(randf() * taille.x, taille.y * randf_range(0.5, 0.74))    # au-dessus de la boîte de dialogue
				m.position = p0 + Vector2(0, 60)
				m.modulate = Color(1.5, 1.6, 1.8, 0.0)
				var halo := Sprite2D.new()    # une lueur douce autour de la cloche
				halo.texture = d["texture"]
				halo.material = mat
				halo.scale = Vector2.ONE * 2.6
				halo.modulate = Color(0.35, 0.7, 0.9, 0.45)
				halo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
				m.add_child(halo)
				_scene.add_child(m)
				var phase := randf() * TAU
				var vitesse := randf_range(6.0, 14.0)
				get_tree().process_frame.connect(func():
					if is_instance_valid(m):
						m.position.x = p0.x + sin(_t * 0.5 + phase) * 18.0
						m.position.y = maxf(p0.y - 40.0, m.position.y - vitesse * get_process_delta_time())
						m.modulate.a = minf(1.0, m.modulate.a + get_process_delta_time() * 0.6) * (0.65 + 0.35 * sin(_t * 2.0 + phase)))
		elif d.has("etoiles"):
			var ciel := Node2D.new()
			var taille := get_viewport().get_visible_rect().size
			var points: Array = []
			for k in 90:
				points.append(Vector3(randf() * taille.x, randf() * taille.y * 0.75, randf() * TAU))
			ciel.draw.connect(func():
				for q in points:
					var v: Vector3 = q
					ciel.draw_circle(Vector2(v.x, v.y), 1.4, Color(0.85, 0.92, 1.0, 0.35 + 0.35 * sin(_t * 1.5 + v.z))))
			ciel.set_process(true)
			_scene.add_child(ciel)
			_scene.move_child(ciel, 0)
			get_tree().process_frame.connect(ciel.queue_redraw)
		elif d.has("jour"):
			await create_tween().tween_property(_voile, "color:a", 0.0, float(d["jour"])).finished
		elif d.has("noir"):
			await create_tween().tween_property(_boite, "modulate:a", 0.0, 0.2).finished
			await create_tween().tween_property(_voile, "color:a", 1.0, float(d["noir"])).finished
		elif d.has("eclair"):
			_voile.color = Color(1, 1, 1, 1)
			Style.jouer("coup", -2.0)
			await create_tween().tween_property(_voile, "color", Color(0, 0, 0, 1), 0.9).finished
		elif d.has("cercle"):
			if d["cercle"]:
				Style.jouer("capture", -4.0)
			await create_tween().tween_property(_cercle, "modulate:a", 1.0 if d["cercle"] else 0.0, 1.2).finished
		elif d.has("ombre"):
			await _ombre_immense()
		elif d.has("pause"):
			await get_tree().create_timer(float(d["pause"])).timeout
		elif d.has("son"):
			Style.jouer(d["son"])
	await create_tween().tween_property(_voile, "color:a", 1.0, 0.6).finished
	fini.emit()
	queue_free()


## Une ombre gigantesque passe sur la scène : Thalassia survole.
func _ombre_immense() -> void:
	var taille := get_viewport().get_visible_rect().size
	var ombre := Polygon2D.new()
	var pts := PackedVector2Array()
	for k in 24:
		var a := k * TAU / 24.0
		var r := 1.0 + 0.35 * sin(a * 3.0)
		pts.append(Vector2(cos(a) * 520.0 * r, sin(a) * 150.0 * r))
	ombre.polygon = pts
	ombre.color = Color(0, 0.02, 0.06, 0.55)
	ombre.position = Vector2(-700, taille.y * 0.4)
	_scene.add_child(ombre)
	Style.jouer("lieu", -2.0)
	await create_tween().tween_property(ombre, "position:x", taille.x + 700, 2.2).set_trans(Tween.TRANS_SINE).finished
	ombre.queue_free()


func _dire(qui: String, t: String) -> void:
	_qui.text = qui
	_qui.visible = qui != ""
	_texte.text = ("[i]%s[/i]" % t) if qui == "" else t
	_texte.visible_ratio = 0.0
	if _boite.modulate.a < 1.0:
		create_tween().tween_property(_boite, "modulate:a", 1.0, 0.25)
	var tw := create_tween()
	tw.tween_property(_texte, "visible_ratio", 1.0, clampf(t.length() * 0.022, 0.3, 2.0))
	_attend = true
	while _attend:
		await get_tree().process_frame
	if tw.is_running():
		tw.kill()
	Style.jouer("avance", -14.0)


func _input(event: InputEvent) -> void:
	if not _attend:
		return
	var appui: bool = (event is InputEventKey and event.is_pressed() and not event.is_echo()
		and (event.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER] or event.physical_keycode == Touches.touche("parler"))) \
		or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT)
	if not appui:
		return
	get_viewport().set_input_as_handled()
	if _texte.visible_ratio < 1.0:
		_texte.visible_ratio = 1.0
	else:
		_attend = false


## Fait avancer les paroles sans clavier (pour les captures de vérification).
func avancer() -> void:
	if _texte.visible_ratio < 1.0:
		_texte.visible_ratio = 1.0
	_attend = false
