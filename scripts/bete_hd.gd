extends Node2D
## Une créature sur la scène de combat, en peinture (assets/creatures_hd/<id>.webp).
## Elle respire, les volantes planent au-dessus de leur ombre, une poussière de son élément
## monte autour d'elle. L'attaque a une anticipation (elle se ramasse) et un élan étiré.
## Le combat la manipule comme l'ancienne vue : position, modulate, scale, direction.

const DOSSIER := "res://assets/creatures_hd/%s.webp"
const VOLANTES := ["Ailés", "Esprits"]

var fiche: Dictionary
var niveau := 1
var rarete := 0                 # 1 normale, 2 rare, 3 épique : une aura et des étincelles de sa couleur
var en_combat := true
var direction := 2              # 2 : face au héros (regarde à gauche) ; 0 : de dos, côté héros (regarde à droite)
var hauteur := 220.0            # taille à l'écran, en pixels
var _sprite: Sprite2D
var _poussiere: CPUParticles2D
var _t := 0.0
var _vole := false
var _base := Vector2.ONE
var _geste := 0.0               # 1 pendant une attaque : la respiration se tait


static var _portraits: Dictionary = {}


## Le portrait peint, réduit à 160 px pour les menus (mis en cache) ; null s'il n'existe pas.
static func portrait(id: String) -> Texture2D:
	if not _portraits.has(id):
		var t: Texture2D = null
		if FileAccess.file_exists(DOSSIER % id):
			var img := Image.load_from_file(ProjectSettings.globalize_path(DOSSIER % id))
			var e := 160.0 / maxf(img.get_width(), img.get_height())
			img.resize(maxi(1, roundi(img.get_width() * e)), maxi(1, roundi(img.get_height() * e)), Image.INTERPOLATE_LANCZOS)
			t = ImageTexture.create_from_image(img)
		_portraits[id] = t
	return _portraits[id]


static func existe(id: String) -> bool:
	return FileAccess.file_exists(DOSSIER % id) or FileAccess.file_exists((DOSSIER % id) + ".import")


func _ready() -> void:
	var chemin := ProjectSettings.globalize_path(DOSSIER % fiche["id"])
	var img := Image.load_from_file(chemin)
	_sprite = Sprite2D.new()
	_sprite.texture = ImageTexture.create_from_image(img)
	_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_sprite.centered = true
	var e := hauteur / maxf(img.get_height(), img.get_width() * 0.62)
	_base = Vector2(e, e)
	_sprite.flip_h = direction == 0
	_sprite.offset = Vector2(0, -img.get_height() * 0.5)
	_vole = fiche.get("famille", "") in VOLANTES
	_t = randf() * TAU
	_poussiere = CPUParticles2D.new()
	_poussiere.amount = 22
	_poussiere.lifetime = 2.6
	_poussiere.preprocess = 2.0
	_poussiere.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_poussiere.emission_rect_extents = Vector2(hauteur * 0.45, hauteur * 0.15)
	_poussiere.position = Vector2(0, -hauteur * 0.35)
	_poussiere.direction = Vector2(0, -1)
	_poussiere.spread = 25.0
	_poussiere.gravity = Vector2(0, -12)
	_poussiere.initial_velocity_min = 8.0
	_poussiere.initial_velocity_max = 22.0
	_poussiere.scale_amount_min = 1.5
	_poussiere.scale_amount_max = 3.5
	var c := Color(str(fiche.get("lueur", "ffffff")) if str(fiche.get("lueur", "")) != "" else "ffffff")
	if rarete > 0:
		c = preload("res://scripts/rarete.gd").DEGRES[rarete][2]
		_poussiere.amount = 30 + rarete * 12
	var g := Gradient.new()
	g.set_color(0, Color(c, 0.0))
	g.add_point(0.25, Color(c.lightened(0.3), 0.85))
	g.set_color(g.get_point_count() - 1, Color(c, 0.0))
	_poussiere.color_ramp = g
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_poussiere.material = mat
	add_child(_poussiere)
	add_child(_sprite)
	_appliquer()


func _process(delta: float) -> void:
	_t += delta
	_appliquer()
	queue_redraw()


func _appliquer() -> void:
	if _geste > 0.0:
		return    # pendant l'attaque, le tween tient la pose
	var souffle := sin(_t * 2.1) * (1.0 - _geste)
	_sprite.scale = _base * Vector2(1.0 - souffle * 0.015, 1.0 + souffle * 0.025)
	_sprite.position.y = (-14.0 + sin(_t * 1.6) * 7.0) * (1.0 - _geste) if _vole else 0.0
	_sprite.rotation = sin(_t * 1.1) * 0.02 if _vole else 0.0


func _draw() -> void:
	# L'ombre au sol : plus petite et plus pâle quand la bête s'élève.
	var lev := clampf(-_sprite.position.y / 30.0, 0.0, 1.0) if _sprite else 0.0
	var r := Vector2(hauteur * 0.42, hauteur * 0.09) * (1.0 - lev * 0.25)
	var pts := PackedVector2Array()
	for k in 32:
		var a := TAU * k / 32.0
		pts.append(Vector2(cos(a) * r.x, sin(a) * r.y + 4))
	draw_colored_polygon(pts, Color(0, 0, 0, 0.38 - lev * 0.12))
	if rarete > 0:    # l'anneau de sa rareté, qui bat doucement au sol
		var c: Color = preload("res://scripts/rarete.gd").DEGRES[rarete][2]
		var anneau := PackedVector2Array()
		for k in 33:
			var a := TAU * k / 32.0
			anneau.append(Vector2(cos(a) * r.x * 1.12, sin(a) * r.y * 1.12 + 4))
		draw_polyline(anneau, Color(c, 0.55 + 0.25 * sin(_t * 2.4)), 3.0, true)


## L'attaque : se ramasser, puis bondir étirée vers la cible, puis revenir. Rend le tween à attendre.
func attaquer(vers: Vector2) -> Tween:
	var depart := position
	var sens := signf(vers.x - depart.x)
	_geste = 1.0
	var tw := create_tween()
	tw.tween_property(_sprite, "scale", _base * Vector2(1.12, 0.86), 0.12).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(self, "position", depart - Vector2(sens * 14, 0), 0.12)
	tw.tween_property(self, "position", depart.lerp(vers, 0.32), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_sprite, "scale", _base * Vector2(0.88, 1.12), 0.10)
	tw.tween_property(self, "position", depart, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_sprite, "scale", _base, 0.26)
	tw.tween_callback(func(): _geste = 0.0)
	return tw
