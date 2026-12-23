extends Node2D
## Le ranch de l'aventurier, près d'Ambiosse : un pré clos (clôture LPC), un abreuvoir, du foin
## et un écriteau à la porte. Les créatures en trop y vivent et le gardent.
## La clôture bloque la marche (cases occupées) sauf à la porte, au milieu du bas.

const PLANCHE := "res://assets/tuiles/ranch.png"

var ile
var rect: Rect2i
var _tex: Texture2D


func batir(p_ile, p_rect: Rect2i, entites: Node2D, nom: String) -> void:
	ile = p_ile
	rect = p_rect
	_tex = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(PLANCHE)))
	var T: int = ile.T
	var x0 := rect.position.x
	var y0 := rect.position.y
	var x1 := rect.end.x - 1
	var y1 := rect.end.y - 1
	var porte := [x0 + rect.size.x / 2, x0 + rect.size.x / 2 + 1]
	for x in range(x0, x1 + 1):
		# Haut : coins et lisse continue.
		_piece(entites, x, y0, Vector2i(0 if x == x0 else (64 if x == x1 else 32), 0))
		# Bas : la porte reste ouverte, encadrée de deux poteaux.
		if x in porte:
			continue
		var bout := 32
		if x == x0 or x == porte[1] + 1:
			bout = 0
		if x == x1 or x == porte[0] - 1:
			bout = 64 if bout == 32 else bout
		_piece(entites, x, y1, Vector2i(bout, 0))
	for y in range(y0 + 1, y1):
		_piece(entites, x0, y, Vector2i(0, 32))
		_piece(entites, x1, y, Vector2i(0, 32))
	# Abreuvoir (2 cases) et meule de foin (2 cases de haut), dans les coins du haut.
	_objet(entites, Rect2(0, 64, 64, 32), Vector2i(x0 + 1, y0 + 1), Vector2i(2, 1))
	_objet(entites, Rect2(96, 0, 64, 96), Vector2i(x1 - 2, y0 + 1), Vector2i(2, 2))
	# Écriteau à la porte.
	var ecriteau := Label.new()
	ecriteau.text = "Ranch de %s" % nom
	ecriteau.add_theme_font_size_override("font_size", 10)
	ecriteau.add_theme_color_override("font_color", Color("f3e6c4"))
	ecriteau.add_theme_color_override("font_outline_color", Color("1a120b"))
	ecriteau.add_theme_constant_override("outline_size", 4)
	ecriteau.position = Vector2(porte[0] * T - 30, y1 * T - 16)
	ecriteau.size = Vector2(124, 14)
	ecriteau.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(ecriteau)


func _piece(entites: Node2D, x: int, y: int, source: Vector2i) -> void:
	var s := Sprite2D.new()
	s.texture = _tex
	s.region_enabled = true
	s.region_rect = Rect2(source, Vector2(32, 32))
	s.centered = false
	s.offset = Vector2(0, -28)
	s.position = Vector2(x * ile.T, y * ile.T + 28)
	entites.add_child(s)
	ile.deco[ile.idx(x, y)] = ile.Deco.OCCUPE


func _objet(entites: Node2D, source: Rect2, case: Vector2i, cases: Vector2i) -> void:
	var s := Sprite2D.new()
	s.texture = _tex
	s.region_enabled = true
	s.region_rect = source
	s.centered = false
	s.offset = Vector2(0, -source.size.y + 4)
	s.position = Vector2(case.x * ile.T, (case.y + cases.y) * ile.T - 4)
	entites.add_child(s)
	for dy in cases.y:
		for dx in cases.x:
			ile.deco[ile.idx(case.x + dx, case.y + dy)] = ile.Deco.OCCUPE


## Le centre du pré, en pixels : là où paissent les créatures.
func centre_px() -> Vector2:
	return (Vector2(rect.position) + Vector2(rect.size) / 2.0) * ile.T


## Juste devant la porte, en pixels : c'est là qu'on s'occupe de ses bêtes.
func porte_px() -> Vector2:
	return Vector2((rect.position.x + rect.size.x / 2 + 1) * ile.T, (rect.end.y) * ile.T + 16)
