extends Node2D
## Une plante à cueillir ou un filon à piocher : il faut le métier (et son outil), {parler} à côté.
## Une fois récolté, il repousse au bout de quelques minutes.

var def: Array          # une ligne de Metiers.RESSOURCES
var pret_a := 0.0       # heure (en secondes) où il sera de nouveau récoltable
var _t := 0.0
var _tex: Texture2D
var _roc: Texture2D


func _ready() -> void:
	_tex = Style.icone(def[0])
	if def[2] == "minage":
		var img := Image.load_from_file(ProjectSettings.globalize_path("res://assets/tuiles/rock.png"))
		img.convert(Image.FORMAT_RGBA8)
		_roc = ImageTexture.create_from_image(img.get_region(Rect2i(0, 0, 32, 32)))
	_t = randf() * TAU


func pret() -> bool:
	return Time.get_ticks_msec() / 1000.0 >= pret_a


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _draw() -> void:
	var dispo := pret()
	draw_set_transform(Vector2(0, -2), 0, Vector2(1, 0.45))
	draw_circle(Vector2.ZERO, 12, Color(0, 0, 0, 0.25))
	draw_set_transform(Vector2.ZERO)
	var c: Color = def[5]
	if def[2] == "minage":
		# Un rocher, et le minerai qui brille dans sa fente.
		draw_texture_rect(_roc, Rect2(-16, -28, 32, 32), false, Color(1, 1, 1) if dispo else Color(0.6, 0.6, 0.6))
		if dispo:
			var e := 0.5 + 0.5 * sin(_t * 3.0)
			draw_texture_rect(_tex, Rect2(-9, -22, 18, 18), false)
			for k in 3:
				var a := _t * 1.3 + k * 2.1
				draw_circle(Vector2(cos(a) * 9, -14 + sin(a * 1.7) * 6), 1.2 + e, Color(c, 0.5 + e * 0.5))
	else:
		if not dispo:
			draw_circle(Vector2(0, -3), 4, Color(0.35, 0.3, 0.2, 0.6))   # la touche coupée, qui repousse
			return
		var balance := sin(_t * 1.8) * 0.12
		draw_circle(Vector2(0, -10), 10, Color(c, 0.10 + 0.08 * sin(_t * 2.2)))
		draw_set_transform(Vector2(0, -2), balance)
		draw_texture_rect(_tex, Rect2(-10, -20, 20, 20), false)
