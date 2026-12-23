extends Node2D
## Un objet à ramasser sur la carte (branche, mousse) : son icône, posée au sol, qui luit doucement.
## On le ramasse en marchant dessus.

var id := ""
var compteur := ""
var nom := ""
var icone := ""
var couleur := Color.WHITE
var _t := 0.0
var _tex: Texture2D


func _ready() -> void:
	_tex = Style.icone(icone)
	_t = randf() * TAU


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var lueur := 0.5 + 0.5 * sin(_t * 2.5)
	draw_set_transform(Vector2(0, -2), 0, Vector2(1, 0.45))
	draw_circle(Vector2.ZERO, 10, Color(0, 0, 0, 0.28))
	draw_set_transform(Vector2.ZERO)
	draw_circle(Vector2(0, -9), 9 + lueur * 2, Color(couleur, 0.12 + lueur * 0.16))
	if _tex:
		var flotte := -2.0 * lueur
		draw_texture_rect(_tex, Rect2(-10, -20 + flotte, 20, 20), false)
