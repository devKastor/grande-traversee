extends Node2D
## Un objet à ramasser sur la carte (branche, mousse). On le ramasse en marchant dessus.

var id := ""
var compteur := ""
var nom := ""
var couleur := Color.WHITE
var _t := 0.0


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var lueur := 0.35 + 0.25 * sin(_t * 3.0)
	draw_circle(Vector2(0, -4), 9, Color(couleur, lueur * 0.5))
	if compteur == "bois_ramasse":
		draw_line(Vector2(-7, -1), Vector2(7, -7), Color("5a3a1c"), 4)
		draw_line(Vector2(-7, -1), Vector2(7, -7), couleur, 2)
		draw_line(Vector2(1, -4), Vector2(4, 1), couleur, 2)
	else:
		for p in [Vector2(-3, -3), Vector2(3, -4), Vector2(0, -1), Vector2(-1, -6)]:
			draw_circle(p, 2.6, Color(couleur, 0.6 + lueur))
