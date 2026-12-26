extends Node2D
## Un habitant : il flâne autour de son coin, s'arrête, et se tourne vers qui lui parle.

const Personnage = preload("res://scripts/personnage.gd")
const Centaure = preload("res://scripts/centaure.gd")
const VITESSE := 38.0

var donnees: Dictionary
var ile
var maison := Vector2.ZERO
var rayon := 3
var perso
var cible := Vector2.ZERO
var pause := 1.0
var occupe := false
var etiquette: Label
var signe: Label            # « ! » jaune (une quête à prendre), « ? » jaune (une quête à rendre)
var bulle: Label            # « … » : il a quelque chose à dire
var _t := 0.0
var monture: Sprite2D = null    # Ewen en selle quand l'aventurier l'est : un chameau du ranch, comme Dune
var _selle: Sprite2D = null
var _pas := 0.0
var suit := false           # Ewen, le commis : le monde le mène derrière l'aventurier, il ne flâne pas


func _ready() -> void:
	perso = Personnage.new()
	add_child(perso)
	perso.appliquer(donnees["apparence"])
	# Un centaure : le buste sur un corps de cheval, de la robe donnée.
	var robe: String = donnees["apparence"].get("centaure", "")
	if robe != "":
		var c = Centaure.new()
		add_child(c)
		c.preparer(perso, robe)
	# Une bête qui parle (le dragon paria) : son dessin est dans le décor, l'habitant n'a pas de corps.
	if donnees.get("invisible", false):
		perso.visible = false
	rayon = int(donnees.get("rayon", 3))
	cible = position
	pause = randf_range(0.5, 3.0)
	etiquette = Label.new()
	etiquette.text = donnees["nom"]
	etiquette.position = Vector2(-60, -102 if donnees["apparence"].get("centaure", "") != "" else -78)
	etiquette.size = Vector2(120, 20)
	etiquette.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiquette.add_theme_font_size_override("font_size", 11)
	etiquette.add_theme_color_override("font_color", Color("f3e6c4"))
	etiquette.add_theme_color_override("font_outline_color", Color("2a1d14"))
	etiquette.add_theme_constant_override("outline_size", 4)
	etiquette.visible = false
	add_child(etiquette)
	var haut: float = etiquette.position.y
	signe = Label.new()
	signe.position = Vector2(-20, haut - 24)
	signe.size = Vector2(40, 36)
	signe.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	signe.add_theme_font_size_override("font_size", 30)
	signe.add_theme_color_override("font_color", Color("ffd23a"))
	signe.add_theme_color_override("font_outline_color", Color("3a2408"))
	signe.add_theme_constant_override("outline_size", 7)
	signe.visible = false
	add_child(signe)
	bulle = Label.new()
	bulle.text = "…"
	bulle.position = Vector2(8, haut - 18)
	bulle.size = Vector2(30, 20)
	bulle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bulle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	bulle.add_theme_font_size_override("font_size", 14)
	bulle.add_theme_color_override("font_color", Color("3a2a1c"))
	var fond := StyleBoxFlat.new()
	fond.bg_color = Color("f6eedc")
	fond.border_color = Color("3a2a1c")
	fond.set_border_width_all(2)
	fond.set_corner_radius_all(9)
	fond.content_margin_bottom = 4
	bulle.add_theme_stylebox_override("normal", fond)
	bulle.visible = false
	add_child(bulle)


## Le signe au-dessus de la tête : « ! », « ? », ou la bulle « … » quand on est tout près.
func montrer_signe(s: String, pres: bool) -> void:
	signe.text = s
	signe.visible = s != "" and visible and not donnees.get("objet", false)
	bulle.visible = s == "" and pres and not occupe and not donnees.get("objet", false) and not donnees.get("invisible", false)


func _process(delta: float) -> void:
	_t += delta
	if signe and signe.visible:
		signe.position.y = etiquette.position.y - 24 + sin(_t * 3.0) * 3.0    # il flotte, comme une invitation
	if occupe:
		perso.marche = false
		return
	if suit:
		if monture:
			# Son chameau marche au pas du cavalier : quatre temps par foulée, la tête vers où il regarde.
			if perso.marche:
				_pas += delta * 7.0
			var f: int = int(perso.direction) * 4 + (int(_pas) % 4 if perso.marche else 0)
			monture.frame = f
			_selle.frame = f
		return
	if pause > 0.0:
		pause -= delta
		perso.marche = false
		return
	var v := cible - position
	if v.length() < 2.0:
		pause = randf_range(1.5, 5.0)
		cible = _nouvelle_cible()
		return
	var np := position + v.normalized() * VITESSE * delta
	if _libre(np):
		position = np
		perso.marche = true
		if absf(v.x) > absf(v.y):
			perso.direction = 3 if v.x > 0.0 else 1
		else:
			perso.direction = 2 if v.y > 0.0 else 0
	else:
		cible = _nouvelle_cible()
		pause = 0.5


func _libre(p: Vector2) -> bool:
	for o in [Vector2(-8, -6), Vector2(8, -6), Vector2(-8, 0), Vector2(8, 0)]:
		if not ile.marchable_px(p + o):
			return false
	return true


func _nouvelle_cible() -> Vector2:
	for i in 12:
		var c := maison + Vector2(randi_range(-rayon, rayon), randi_range(-rayon, rayon)) * 32.0
		if _libre(c):
			return c
	return maison


func regarder(p: Vector2) -> void:
	var v := p - position
	if absf(v.x) > absf(v.y):
		perso.direction = 3 if v.x > 0.0 else 1
	else:
		perso.direction = 2 if v.y > 0.0 else 0


## En selle ou à pied (Ewen suit l'aventurier : quand celui-ci monte Dune, il monte un chameau du ranch).
func monter(oui: bool) -> void:
	if oui and monture == null:
		monture = _feuille("chameau_marche")
		add_child(monture)
		move_child(monture, 0)
		_selle = _feuille("chameau_selle")
		add_child(_selle)
		move_child(_selle, perso.get_index() + 1)    # la selle par-dessus le cavalier : elle cache ses jambes, comme pour Dune
		perso.position.y = -26
	elif not oui and monture != null:
		monture.queue_free()
		_selle.queue_free()
		monture = null
		_selle = null
		perso.position.y = 0


func _feuille(nom: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://assets/decor/%s.png" % nom)))
	s.hframes = 4
	s.vframes = 4
	s.position = Vector2(0, -30)
	s.scale = Vector2(1.5, 1.5)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.modulate = Color(1.08, 1.0, 0.9)     # une robe un peu plus claire que Dune : on les distingue
	return s

