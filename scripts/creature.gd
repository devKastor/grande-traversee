extends Node2D
## Une créature d'Héréga sur la carte : sauvage (elle erre près de son gîte) ou compagne
## (elle suit l'aventurier). Peinte quand son image existe (assets/creatures_hd), sinon dessin LPC
## recoloré ; une lueur qui pulse doucement.

const Pixel = preload("res://scripts/pixel.gd")
const Rarete = preload("res://scripts/rarete.gd")
const VITESSE := 34.0
const LISIERE := preload("res://scripts/teinte.gdshader")

var fiche: Dictionary
var niveau := 1
var rarete := 0                # 1 normale, 2 rare, 3 épique : un halo de sa couleur, le nom aussi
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
var _peint := false            # l'image peinte : une seule pose, retournée selon le sens, animée par le code
var _base := Vector2.ONE       # échelle de la peinture, avant le souffle
var _vole := false
var reduction := 1.0           # compagne : la taille choisie pour le cortège (avant _ready), la peinture refaite à cette taille

static var _cartes: Dictionary = {}
static var _halos: Dictionary = {}
static var _ADDITIF := CanvasItemMaterial.new()


## Le halo d'une image, calculé une fois et gardé : sa silhouette floue, blanche (la couleur vient de
## self_modulate), posée en mode additif. Avant, un shader refaisait ce flou (49 lectures par pixel) à chaque
## image pour chaque bête : trop lourd pour une petite carte graphique, la marche en ondulait.
static func halo(tex: Texture2D) -> Texture2D:
	var cle := tex.get_rid().get_id()
	if not _halos.has(cle):
		_ADDITIF.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		var img := tex.get_image()
		if img.is_compressed():
			img.decompress()
		img.clear_mipmaps()
		img.convert(Image.FORMAT_RGBA8)
		var w := img.get_width()
		var h := img.get_height()
		# Le flou sans boucle : l'image réduite au quart puis agrandie en douceur (fonctions natives, rapides).
		var out := Image.create(w, h, false, Image.FORMAT_RGBA8)
		out.fill(Color(1, 1, 1, 0))
		out.blend_rect(img, Rect2i(0, 0, w, h), Vector2i.ZERO)
		var petite: Image = out.duplicate()
		petite.resize(maxi(1, w / 4), maxi(1, h / 4), Image.INTERPOLATE_BILINEAR)
		petite.resize(w, h, Image.INTERPOLATE_CUBIC)
		# Blanc partout : seule l'opacité floue compte, la couleur vient de self_modulate.
		var d: PackedByteArray = petite.get_data()
		for i in range(0, d.size(), 4):
			d[i] = 255
			d[i + 1] = 255
			d[i + 2] = 255
			d[i + 3] = int(d[i + 3] * 0.85)
		_halos[cle] = ImageTexture.create_from_image(Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, d))
	return _halos[cle]


## La peinture réduite pour la carte (128 px au plus, marge transparente pour la lueur, mipmaps), mise en cache.
static func peinture(id: String, cote := 120.0) -> Texture2D:
	# Pixel art (Pixel.ACTIF) : la peinture est réduite à sa taille à l'écran du monde, 1 pixel pour 1 pixel.
	var cle := "%s@%d" % [id, roundi(cote)] if Pixel.ACTIF else id
	if not _cartes.has(cle):
		var t: Texture2D = null
		var chemin := "res://assets/creatures_hd/%s.webp" % id
		if FileAccess.file_exists(chemin):
			var img := Image.load_from_file(ProjectSettings.globalize_path(chemin))
			var e := (cote if Pixel.ACTIF else 120.0) / maxf(img.get_width(), img.get_height())
			img.resize(maxi(1, roundi(img.get_width() * e)), maxi(1, roundi(img.get_height() * e)), Image.INTERPOLATE_LANCZOS)
			var cadre := Image.create(img.get_width() + 8, img.get_height() + 8, false, Image.FORMAT_RGBA8)
			cadre.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(4, 4))
			if Pixel.ACTIF:
				cadre = Pixel.pixeliser(cadre)
			else:
				cadre.generate_mipmaps()
			t = ImageTexture.create_from_image(cadre)
		_cartes[cle] = t
	return _cartes[cle]


func _ready() -> void:
	_rng.randomize()
	_t = _rng.randf() * TAU
	var cadre: Array = fiche["cadre"]
	var tex: Texture2D = peinture(str(fiche["id"]), maxf(cadre[0], cadre[1]) * float(fiche["echelle"]) * 0.9 * reduction)
	_peint = tex != null
	_vole = fiche["famille"] in ["Ailés", "Insectes", "Esprits"]
	_sprite = Sprite2D.new()
	if _peint:
		# La peinture garde la taille de l'ancien dessin : le côté le plus long vaut le cadre LPC.
		var cote := maxf(cadre[0], cadre[1]) * float(fiche["echelle"]) * 0.9 * reduction
		_base = Vector2.ONE * cote / maxf(tex.get_width() - 8, tex.get_height() - 8)
		_sprite.texture = tex
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if Pixel.ACTIF else CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_sprite.offset = Vector2(0, -tex.get_height() / 2.0 + 4)
		_sprite.scale = _base
	else:
		var img := Image.load_from_file(ProjectSettings.globalize_path("res://assets/creatures/%s.png" % fiche["image"]))
		tex = ImageTexture.create_from_image(img)
		_sprite.texture = tex
		_sprite.hframes = 3
		_sprite.vframes = 4
		_sprite.offset = Vector2(0, -cadre[1] / 2.0 + 4)
		_sprite.scale = Vector2.ONE * float(fiche["echelle"]) * reduction
		var m := ShaderMaterial.new()
		m.shader = LISIERE
		var t: Array = fiche["teinte"]
		m.set_shader_parameter("dh", t[0])
		m.set_shader_parameter("sat", t[1])
		m.set_shader_parameter("val", t[2])
		_sprite.material = m
	if fiche["lueur"] != "" or rarete > 0:
		# Lueur : la même silhouette, floue de couleur, en mode additif derrière la créature.
		_lueur = Sprite2D.new()
		_lueur.texture = halo(tex)
		_lueur.hframes = _sprite.hframes
		_lueur.vframes = _sprite.vframes
		_lueur.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_lueur.offset = _sprite.offset
		_lueur.scale = _sprite.scale * 1.18
		_lueur.material = _ADDITIF
		_lueur.self_modulate = Rarete.DEGRES[rarete][2] if rarete > 0 else Color(fiche["lueur"])
		if _peint and rarete == 0:
			_lueur.self_modulate.a = 0.5    # la peinture porte déjà sa lumière : un halo plus discret
		add_child(_lueur)
	add_child(_sprite)
	_etiquette = Label.new()
	_etiquette.text = _nom()
	if rarete > 0:
		_etiquette.add_theme_color_override("font_color", Rarete.DEGRES[rarete][2])
	_etiquette.add_theme_font_size_override("font_size", 9)
	_etiquette.add_theme_color_override("font_outline_color", Color("1a120b"))
	_etiquette.add_theme_constant_override("outline_size", 3)
	_etiquette.position = Vector2(-50, -cadre[1] * float(fiche["echelle"]) * reduction - 6)
	_etiquette_y = _etiquette.position.y
	_etiquette.z_index = 20    # le nom passe devant les voisins, jamais caché par une autre bête
	_etiquette.size = Vector2(100, 12)
	_etiquette.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_etiquette.visible = false
	add_child(_etiquette)
	_but = position


## Une rareté décidée après l'arrivée (la chasse du jour) : le nom et le halo suivent.
func fixer_rarete(r: int) -> void:
	rarete = r
	_etiquette.text = _nom()
	_etiquette.add_theme_color_override("font_color", Rarete.DEGRES[rarete][2])
	if _lueur == null:
		_lueur = Sprite2D.new()
		_lueur.texture = halo(_sprite.texture)
		_lueur.hframes = _sprite.hframes
		_lueur.vframes = _sprite.vframes
		_lueur.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_lueur.offset = _sprite.offset
		_lueur.scale = _sprite.scale * 1.18
		_lueur.material = _ADDITIF
		add_child(_lueur)
		move_child(_lueur, _sprite.get_index())
	_lueur.self_modulate = Rarete.DEGRES[rarete][2]


func _nom() -> String:
	return "%s%s  niv. %d" % [fiche["nom"], " (%s)" % Rarete.DEGRES[rarete][1].to_lower() if rarete > 0 else "", niveau]


func montrer_nom(oui: bool) -> void:
	_etiquette.visible = oui


## Au ranch : ses PV sous son nom, et le repos tant qu'elle est blessée.
func maj_repos(pv: int, pv_max: int) -> void:
	repos = pv < pv_max
	_etiquette.text = _nom()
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
		_poser(int(_t * 4.0) % 3, sin(_t * 3.0) * 2.0, 3.0, false)
		if _lueur:
			_lueur.modulate.a = 0.45 + 0.25 * sin(_t * 2.2)
		queue_redraw()
		return
	if blessee:
		# Elle attend, tassée : un souffle lent et court.
		_poser(1, sin(_t * 0.9) * 0.8, 0.9, false)
		if _lueur:
			_lueur.modulate.a = 0.25 + 0.15 * sin(_t * 1.3)
		return
	if (repos or au_feu) and not compagne:
		# Elle dort : pas un pas, un souffle lent, un « z » de temps en temps ; la peinture se couche un peu.
		_poser(1, sin(_t * 1.4) * 1.0, 1.4, false)
		if _peint:
			_sprite.scale.y *= 0.9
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
	# Les créatures qui volent flottent ; les autres respirent à peine.
	var flotte := sin(_t * 3.0) * (2.0 if _vole else 0.4)
	if _peint and _vole:
		flotte -= 5.0    # la peinture plane au-dessus de son ombre
	_poser(image, flotte, 2.1, bouge)
	if _lueur:
		_lueur.modulate.a = 0.45 + 0.25 * sin(_t * 2.2)
	queue_redraw()


## La pose du moment. Dessin LPC : l'image de la planche. Peinture : retournée selon le sens (elle regarde
## à gauche), un souffle qui l'étire à peine, et en marche un petit balancement (pas sautillés, roulis léger).
func _poser(image: int, y: float, souffle: float, marche: bool) -> void:
	if not _peint:
		_sprite.frame = direction * 3 + image
		_sprite.position.y = y
	else:
		if direction == 1:
			_sprite.flip_h = false
		elif direction == 3:
			_sprite.flip_h = true
		var s := sin(_t * souffle)
		_sprite.scale = _base * Vector2(1.0 - s * 0.015, 1.0 + s * 0.03)
		_sprite.rotation = 0.0
		if marche:
			var pas := _t * 9.0
			# Elle marche sans sautiller : un léger tangage du corps, pas de bond.
			if not _vole:
				y += absf(cos(pas)) * 0.6
			_sprite.rotation = sin(pas * 0.5) * (0.02 if _vole else 0.025)
		elif _vole:
			_sprite.rotation = sin(_t * 1.1) * 0.03
		_sprite.position.y = y
	if _lueur:
		_lueur.frame = _sprite.frame
		_lueur.flip_h = _sprite.flip_h
		_lueur.rotation = _sprite.rotation
		_lueur.scale = _sprite.scale * 1.18
		_lueur.position.y = _sprite.position.y


func _draw() -> void:
	var r: float = 9.0 * float(fiche["echelle"]) * (fiche["cadre"][0] / 32.0)
	draw_set_transform(Vector2(0, 1), 0, Vector2(1, 0.4))
	draw_circle(Vector2.ZERO, clampf(r, 7, 16), Color(0, 0, 0, 0.25))
	if rarete > 0:    # l'anneau de sa rareté, au sol, qui bat doucement
		draw_arc(Vector2.ZERO, clampf(r, 7, 16) + 3.0, 0.0, TAU, 28, Color(Rarete.DEGRES[rarete][2], 0.6 + 0.3 * sin(_t * 2.4)), 2.0)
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
