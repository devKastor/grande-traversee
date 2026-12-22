extends Control
## Aperçu du personnage dans le menu de création : il marche et se tourne tout seul.

const Personnage = preload("res://scripts/personnage.gd")
const ORDRE := [2, 1, 0, 3]

var perso
var t := 0.0


func _ready() -> void:
	perso = Personnage.new()
	perso.marche = true
	add_child(perso)
	resized.connect(_placer)
	_placer()


func _placer() -> void:
	if perso:
		var e: float = floor(minf(size.x, size.y) / 72.0)
		perso.scale = Vector2(e, e)
		perso.position = Vector2(size.x * 0.5, size.y * 0.86)


func montrer(d: Dictionary) -> void:
	perso.appliquer(d)


func _process(delta: float) -> void:
	t += delta
	perso.direction = ORDRE[int(t / 2.0) % 4]


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("3a2e22"))
	draw_rect(Rect2(Vector2(0, size.y * 0.8), Vector2(size.x, size.y * 0.2)), Color("4f7a3a"))
