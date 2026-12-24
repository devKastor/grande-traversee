extends Node2D
## Une créature d'Héréga sur la carte : sauvage (elle erre près de son gîte) ou compagne
## (elle suit l'aventurier). Dessin LPC recoloré, avec une lueur qui pulse doucement.

const VITESSE := 34.0
const LISIERE := preload("res://scripts/teinte.gdshader")

var fiche: Dictionary
var niveau := 1
var ile
var gite := Vector2.ZERO
var compagne := false
var en_combat := false         # figée sur la scène de combat : elle respire, sans marcher
var cible := Vector2.ZERO      # point à rejoindre (compagne : sa place dans la file)
var traque := Vector2.INF      # une bête défaite qui a flairé la marque de la Brèche : la position du marqué
var direction := 2
var blessee := false           # la bête défaite blessée des Terres grises : elle ne fuit pas, ne dort pas, elle attend
var au_feu := false            # la veillée du ranch : elle dort en rond autour du feu, toute la nuit
var repos := false             # au ranch, blessée : elle dort sur place, un « z » s'élève
var _z_t := 0.0
var _etiquette_y := 0.0
var _sprite: Sprite2D
var _lueur: Sprite2D
var _etiquette: Label
var _t := 0.0
var _pause := 0.0
var _but := Vector2.ZERO
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_t = _rng.randf() * TAU
	var img := Image.load_from_file(ProjectSettings.globalize_path("res://assets/creatures/%s.png" % fiche["image"]))
	var tex := ImageTexture.create_from_image(img)
	var cadre: Array = fiche["cadre"]
	_sprite = Sprite2D.new()
	_sprite.texture = tex
	_sprite.hframes = 3
	_sprite.vframes = 4
	_sprite.offset = Vector2(0, -cadre[1] / 2.0 + 4)
	_sprite.scale = Vector2.ONE * float(fiche["echelle"])
	var m := ShaderMaterial.new()
	m.shader = LISIERE
	var t: Array = fiche["teinte"]
	m.set_shader_parameter("dh", t[0])
	m.set_shader_parameter("sat", t[1])
	m.set_shader_parameter("val", t[2])
	_sprite.material = m
	if fiche["lueur"] != "":
		# Lueur : la même silhouette, floue de couleur, en mode additif derrière la créature.
		_lueur = Sprite2D.new()
		_lueur.texture = tex
		_lueur.hframes = 3
		_lueur.vframes = 4
		_lueur.offset = _sprite.offset
		_lueur.scale = _sprite.scale * 1.18
		var lm := ShaderMaterial.new()
		lm.shader = preload("res://scripts/lueur.gdshader")
		lm.set_shader_parameter("couleur", Color(fiche["lueur"]))
		_lueur.material = lm
		add_child(_lueur)
	add_child(_sprite)
	_etiquette = Label.new()
	_etiquette.text = "%s  niv. %d" % [fiche["nom"], niveau]
	_etiquette.add_theme_font_size_override("font_size", 9)
	_etiquette.add_theme_color_override("font_outline_color", Color("1a120b"))
	_etiquette.add_theme_constant_override("outline_size", 3)
	_etiquette.position = Vector2(-50, -cadre[1] * float(fiche["echelle"]) - 6)
	_etiquette_y = _etiquette.position.y
	_etiquette.z_index = 20    # le nom passe devant les voisins, jamais caché par une autre bête
	_etiquette.size = Vector2(100, 12)
	_etiquette.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_etiquette.visible = false
	add_child(_etiquette)
	_but = position


func montrer_nom(oui: bool) -> void:
	_etiquette.visible = oui


## Au ranch : ses PV sous son nom, et le repos tant qu'elle est blessée.
func maj_repos(pv: int, pv_max: int) -> void:
	repos = pv < pv_max
	_etiquette.text = "%s  niv. %d" % [fiche["nom"], niveau]
	if repos:
		_etiquette.text += "\nse repose — %d / %d PV" % [pv, pv_max]
	_etiquette.size = Vector2(160 if repos else 100, 24 if repos else 12)
	_etiquette.position.x = -80.0 if repos else -50.0
	_etiquette.position.y = _etiquette_y - (12 if repos else 0)


func _zzz() -> void:
	var z := Label.new()
	z.text = "z"
	z.add_theme_font_size_override("font_size", 11 + _rng.randi_range(0, 3))
	z.add_theme_color_override("font_color", Color("cfe0ff"))
	z.add_theme_color_override("font_outline_color", Color("1a120b"))
	z.add_theme_constant_override("outline_size", 3)
	z.position = Vector2(14, _etiquette_y + 22)
	z.z_index = 20
	add_child(z)
	var tw := create_tween().set_parallel()
	tw.tween_property(z, "position", z.position + Vector2(10, -18), 1.6)
	tw.tween_property(z, "modulate:a", 0.0, 1.6).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(z.queue_free)


func _process(delta: float) -> void:
	_t += delta
	if en_combat:
		_sprite.frame = direction * 3 + (int(_t * 4.0) % 3)
		_sprite.position.y = sin(_t * 3.0) * 2.0
		if _lueur:
			_lueur.frame = _sprite.frame
			_lueur.position.y = _sprite.position.y
			_lueur.modulate.a = 0.45 + 0.25 * sin(_t * 2.2)
		queue_redraw()
		return
	if blessee:
		_sprite.frame = direction * 3 + 1
		_sprite.position.y = sin(_t * 0.9) * 0.8
		if _lueur:
			_lueur.frame = _sprite.frame
			_lueur.modulate.a = 0.25 + 0.15 * sin(_t * 1.3)
		return
	if (repos or au_feu) and not compagne:
		# Elle dort : pas un pas, un souffle lent, un « z » de temps en temps.
		_sprite.frame = direction * 3 + 1
		_sprite.position.y = sin(_t * 1.4) * 1.0
		_z_t -= delta
		if _z_t <= 0.0:
			_z_t = 1.3
			_zzz()
		return
	var vise := cible if compagne else _but
	var ecart := vise - position
	var bouge := false
	if compagne:
		if ecart.length() > 320.0:
			# Trop loin (voyage, chargement) : elle rejoint sa place d'un coup.
			position = vise
		elif ecart.length() > 6.0:
			var v := minf(ecart.length() * 4.0, 340.0)    # assez pour tenir le pas du chameau (environ 225)
			position += ecart.normalized() * v * delta
			bouge = true
	elif traque != Vector2.INF:
		# Elle a flairé la marque : elle vient droit sur le marqué, plus vite, et s'arrête à deux pas.
		ecart = traque - position
		if ecart.length() > 40.0:
			var pas := ecart.normalized() * VITESSE * 1.6 * delta
			if ile.marchable_px(position + pas):
				position += pas
				bouge = true
	else:
		if _pause > 0.0:
			_pause -= delta
		elif ecart.length() < 3.0:
			_pause = _rng.randf_range(1.0, 3.5)
			_choisir_but()
		else:
			var pas := ecart.normalized() * VITESSE * delta
			if ile.marchable_px(position + pas):
				position += pas
				bouge = true
			else:
				_choisir_but()
	if bouge:
		if absf(ecart.x) > absf(ecart.y):
			direction = 1 if ecart.x < 0 else 3
		else:
			direction = 0 if ecart.y < 0 else 2
	var image := (int(_t * 6.0) % 3) if bouge else 1
	_sprite.frame = direction * 3 + image
	# Les créatures qui volent flottent ; les autres respirent à peine.
	var flotte := sin(_t * 3.0) * (2.0 if fiche["famille"] in ["Ailés", "Insectes", "Esprits"] else 0.4)
	_sprite.position.y = flotte
	if _lueur:
		_lueur.frame = _sprite.frame
		_lueur.position.y = flotte
		_lueur.modulate.a = 0.45 + 0.25 * sin(_t * 2.2)
	queue_redraw()


func _draw() -> void:
	var r: float = 9.0 * float(fiche["echelle"]) * (fiche["cadre"][0] / 32.0)
	draw_set_transform(Vector2(0, 1), 0, Vector2(1, 0.4))
	draw_circle(Vector2.ZERO, clampf(r, 7, 16), Color(0, 0, 0, 0.25))
	if fiche["lueur"] != "":
		# Halo de bioluminescence : des disques très pâles, qui respirent avec la créature.
		draw_set_transform(Vector2.ZERO)
		var c := Color(fiche["lueur"])
		var haut: float = fiche["cadre"][1] * float(fiche["echelle"]) * 0.45
		var souffle := 0.75 + 0.25 * sin(_t * 2.2)
		for k in 5:
			draw_circle(Vector2(0, -haut + _sprite.position.y), (10.0 + k * 6.0) * souffle, Color(c, 0.07))


func _choisir_but() -> void:
	for essai in 8:
		var p: Vector2 = gite + Vector2(_rng.randf_range(-1, 1), _rng.randf_range(-1, 1)) * ile.T * 4.0
		if ile.marchable_px(p):
			_but = p
			return
	_but = position
