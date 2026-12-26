extends Node2D
## L'aventurier sur la scène de combat, peint (scripts/portrait.gd) : il respire, se ramasse puis s'élance pour frapper.
## Le combat le manipule comme les autres vues : position, modulate, scale.

const Portrait = preload("res://scripts/portrait.gd")

var hauteur := 280.0            # taille à l'écran, en pixels
var _sprite: Sprite2D
var _base := Vector2.ONE
var _t := 0.0
var _geste := 0.0


static func existe(d: Dictionary) -> bool:
	return Portrait.texture(d) != null


func appliquer(d: Dictionary) -> void:
	montrer(Portrait.texture(d))


## Une peinture donnée (le rival d'un duel) ; miroir : tournée vers la gauche, face à l'aventurier.
func montrer(tex: Texture2D, miroir := false) -> void:
	if _sprite == null:
		_sprite = Sprite2D.new()
		_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		add_child(_sprite)
	_sprite.texture = tex
	_sprite.flip_h = miroir
	_base = Vector2.ONE * (hauteur / float(tex.get_height()))
	_sprite.offset = Vector2(0, -tex.get_height() * 0.5)
	_t = randf() * TAU
	queue_redraw()


func _process(delta: float) -> void:
	if _sprite == null:
		return
	_t += delta
	var souffle := sin(_t * 1.8) * (1.0 - _geste)
	_sprite.scale = _base * Vector2(1.0 - souffle * 0.012, 1.0 + souffle * 0.02)


func _draw() -> void:
	draw_set_transform(Vector2(0, -2), 0.0, Vector2(1.0, 0.28))
	draw_circle(Vector2.ZERO, hauteur * 0.24, Color(0, 0, 0, 0.3))


## L'élan : il se ramasse, bondit vers la cible, revient.
func attaquer(vers: Vector2) -> Tween:
	_geste = 1.0
	var depart := position
	var tw := create_tween()
	tw.tween_property(_sprite, "scale", _base * Vector2(1.06, 0.92), 0.12).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "position", depart.lerp(vers, 0.22), 0.14).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(_sprite, "scale", _base * Vector2(0.94, 1.06), 0.10)
	tw.tween_property(self, "position", depart, 0.22).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_sprite, "scale", _base, 0.22)
	tw.tween_callback(func(): _geste = 0.0)
	return tw
