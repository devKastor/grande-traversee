extends Node2D
## Le corps de cheval d'un centaure, sous le buste d'un habitant : la croupe derrière lui, le
## poitrail par-dessus ses jambes. Il suit la direction et le pas du buste.

const ECHELLE := 1.3
## Où se pose le buste sur le dos du cheval, selon la direction (haut, gauche, bas, droite).
const BUSTE := [Vector2(0, -24), Vector2(-12, -24), Vector2(0, -22), Vector2(12, -24)]

var perso
var _corps: Sprite2D
var _avant: Sprite2D
var _pas := 0.0


func preparer(p_perso, robe: String) -> void:
	perso = p_perso
	_corps = _feuille("centaure_%s" % robe)
	_avant = _feuille("centaure_%s_avant" % robe)
	var parent: Node = perso.get_parent()
	parent.add_child(_corps)
	parent.move_child(_corps, 0)
	parent.add_child(_avant)
	parent.move_child(_avant, perso.get_index() + 1)


func _feuille(nom: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://assets/decor/%s.png" % nom)))
	s.hframes = 4
	s.vframes = 4
	s.scale = Vector2.ONE * ECHELLE
	s.position = Vector2(0, -34)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return s


func _process(delta: float) -> void:
	if perso == null:
		return
	var d: int = int(perso.direction)
	if perso.marche:
		_pas += delta * 7.0
	var f: int = d * 4 + (int(_pas) % 4 if perso.marche else 0)
	_corps.frame = f
	_avant.frame = f
	var bond := -1.0 if perso.marche and int(_pas) % 2 == 1 else 0.0
	perso.position = BUSTE[d] + Vector2(0, bond)
