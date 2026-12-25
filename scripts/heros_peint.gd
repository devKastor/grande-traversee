extends Node2D
## L'aventurier peint sur la carte (assets/heros_hd/<classe>_<sexe>_<face|dos|profil>.webp) : même interface que
## personnage.gd (direction, marche, appliquer), les pieds à l'origine. Une seule pose par angle, animée par le code :
## souffle à l'arrêt ; en marche, les poses de pas (assets/heros_hd/<…>_<vue>_pas1|pas2) en cycle, sans sautiller.

const DOSSIER := "res://assets/heros_hd/%s_%s.webp"
const HAUTEUR := 64.0           # taille à l'écran du monde, en pixels, comme l'aventurier LPC (64 px, pieds compris)

var direction := 2  # 0 haut, 1 gauche, 2 bas, 3 droite
var marche := false
var assis := false  # en selle : seul le haut du corps paraît, au-dessus de la selle
const BUSTE := 0.56 # part de la hauteur gardée quand il est assis
var t := 0.0
var _vues := {}     # direction -> texture
var _pas := {}      # direction -> [pas1, pas2] (absent : la pose seule, balancée)
var _cycle := {}    # direction -> 8 images d'une vraie marche, tirées d'une vidéo (prioritaires sur les pas)
var _sprite: Sprite2D
var _base := Vector2.ONE

static var _cache := {}


## Le héros de cette classe et de ce sexe est-il peint ?
static func existe(d: Dictionary) -> bool:
	for v in ["face", "dos", "profil"]:
		if not FileAccess.file_exists(DOSSIER % ["%s_%s" % [d.get("classe", ""), d.get("sexe", "")], v]):
			return false
	return true


static func _texture(chemin: String) -> Texture2D:
	if not _cache.has(chemin):
		var img := Image.load_from_file(ProjectSettings.globalize_path(chemin))
		# Réduite une fois à deux fois la taille d'affichage, avec mipmaps : nette au zoom 2 de la caméra.
		var e := HAUTEUR * 2.0 / img.get_height()
		img.resize(maxi(1, roundi(img.get_width() * e)), maxi(1, roundi(img.get_height() * e)), Image.INTERPOLATE_LANCZOS)
		img.generate_mipmaps()
		_cache[chemin] = ImageTexture.create_from_image(img)
	return _cache[chemin]


func appliquer(d: Dictionary) -> void:
	var cle := "%s_%s" % [d["classe"], d["sexe"]]
	var face := _texture(DOSSIER % [cle, "face"])
	var profil := _texture(DOSSIER % [cle, "profil"])
	_vues = {0: _texture(DOSSIER % [cle, "dos"]), 1: profil, 2: face, 3: profil}
	_pas.clear()
	_cycle.clear()
	for sens in _vues:
		var vue: String = {0: "dos", 1: "profil", 2: "face", 3: "profil"}[sens]
		if FileAccess.file_exists(DOSSIER % [cle, vue + "_marche_7"]):
			var images: Array = []
			for k in 8:
				images.append(_texture(DOSSIER % [cle, vue + "_marche_%d" % k]))
			_cycle[sens] = images
		if FileAccess.file_exists(DOSSIER % [cle, vue + "_pas2"]):
			_pas[sens] = [_texture(DOSSIER % [cle, vue + "_pas1"]), _texture(DOSSIER % [cle, vue + "_pas2"])]
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		add_child(_sprite)
	_base = Vector2.ONE * (HAUTEUR / face.get_height())
	_image()


func _process(delta: float) -> void:
	t = t + delta if marche else 0.0
	_image()
	queue_redraw()


func _image() -> void:
	if _sprite == null:
		return
	var tex: Texture2D = _vues.get(direction)
	if marche and not assis and _cycle.has(direction):
		tex = _cycle[direction][int(t * 9.0) % 8]
	elif marche and not assis and _pas.has(direction):
		# Le cycle à quatre temps : pas gauche, repos, pas droit, repos.
		var temps_pas := int(t * 7.0) % 4
		if temps_pas == 0:
			tex = _pas[direction][0]
		elif temps_pas == 2:
			tex = _pas[direction][1]
	_sprite.texture = tex
	_sprite.flip_h = direction == 3       # le profil peint regarde à gauche
	_sprite.region_enabled = assis
	if assis:
		_sprite.region_rect = Rect2(0, 0, tex.get_width(), tex.get_height() * BUSTE)
		_sprite.offset = Vector2(0, -tex.get_height() * BUSTE / 2.0)
	else:
		_sprite.offset = Vector2(0, -tex.get_height() / 2.0)
	var temps := Time.get_ticks_msec() / 1000.0
	if marche and not assis:
		var pas := t * 14.0
		var contact := absf(cos(pas))      # 1 quand le pied touche le sol
		# Une vraie marche : les jambes viennent des poses de pas ; le corps ne fait que s'abaisser à peine au contact.
		_sprite.position.y = contact * 0.6
		_sprite.rotation = sin(pas * 0.5) * 0.008
		_sprite.scale = _base
	else:
		var s := sin(temps * 2.0)
		_sprite.position.y = 0.0
		_sprite.rotation = 0.0
		_sprite.scale = _base * Vector2(1.0 - s * 0.008, 1.0 + s * 0.014)


func _draw() -> void:
	if assis:
		return    # l'ombre est celle de la monture
	# L'ombre aux pieds, plus petite quand le corps s'élève au milieu du pas.
	var lev := clampf(-_sprite.position.y / 3.0, 0.0, 1.0) if _sprite else 0.0
	draw_set_transform(Vector2(0, 1), 0, Vector2(1, 0.32))
	draw_circle(Vector2.ZERO, 11.0 - lev * 1.5, Color(0, 0, 0, 0.3 - lev * 0.06))
