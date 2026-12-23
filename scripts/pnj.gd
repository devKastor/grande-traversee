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


func _process(delta: float) -> void:
	if occupe:
		perso.marche = false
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
