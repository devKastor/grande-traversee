extends "res://scripts/ile.gd"
## L'intérieur d'une maison : une pièce dessinée avec les meubles LPC, posée loin de la carte.
## L'aventurier et l'habitant y marchent comme dehors (même interface que l'île : marchable_px, sol_px).
## Rangées 0 à 2 : le mur du fond ; la porte est au milieu du bas.

const DOSSIER := "res://assets/tuiles/interieur/%s.png"
## [planche, région dans la planche, largeur et hauteur occupées au sol (cases)]
const MEUBLES := {
	"lit_bleu": ["country", Rect2i(0, 0, 64, 96), Vector2i(2, 2)],
	"lit_rouge": ["victoria", Rect2i(0, 0, 64, 96), Vector2i(2, 2)],
	"table": ["victoria", Rect2i(128, 0, 64, 96), Vector2i(2, 3)],
	"plante": ["victoria", Rect2i(64, 96, 32, 64), Vector2i(1, 1)],
	"vase": ["victoria", Rect2i(96, 96, 32, 32), Vector2i(1, 1)],
	"lampe": ["victoria", Rect2i(0, 96, 32, 32), Vector2i(1, 1)],
	"tabouret": ["victoria", Rect2i(128, 96, 32, 32), Vector2i(1, 1)],
	"poele": ["kitchen", Rect2i(32, 96, 32, 32), Vector2i(1, 1)],
	"fourneau": ["kitchen", Rect2i(0, 96, 32, 32), Vector2i(1, 1)],
	"etagere": ["cabinets", Rect2i(32, 0, 64, 64), Vector2i(2, 1)],
	"buffet": ["cabinets", Rect2i(0, 96, 64, 64), Vector2i(2, 1)],
	"coffre": ["chests", Rect2i(0, 0, 32, 32), Vector2i(1, 1)],
	"panier": ["buckets", Rect2i(0, 0, 32, 32), Vector2i(1, 1)],
	"chaise": ["country", Rect2i(64, 0, 32, 32), Vector2i(1, 1)],
}
## Les pièces : taille, puis meubles [nom, case x, case y du coin bas-gauche de l'emprise].
const AMENAGEMENTS := {
	"maison": [Vector2i(9, 8), [["lit_bleu", 1, 4], ["etagere", 4, 3], ["poele", 7, 3], ["fourneau", 8, 3],
		["table", 4, 6], ["chaise", 3, 5], ["coffre", 8, 6], ["plante", 1, 7], ["panier", 7, 7]]],
	"maison2": [Vector2i(10, 8), [["lit_rouge", 7, 4], ["buffet", 1, 3], ["lampe", 6, 3], ["table", 2, 6],
		["tabouret", 4, 5], ["coffre", 9, 7], ["panier", 1, 7], ["plante", 9, 3]]],
	"halle": [Vector2i(14, 9), [["etagere", 1, 3], ["etagere", 11, 3], ["buffet", 5, 3], ["lampe", 4, 3],
		["lampe", 9, 3], ["table", 4, 7], ["table", 8, 7], ["chaise", 3, 6], ["chaise", 10, 6],
		["coffre", 12, 8], ["plante", 1, 8], ["vase", 7, 3]]],
}

var origine := Vector2.ZERO
var lw := 9
var lh := 8
var bloque := PackedByteArray()
var porte := Vector2i.ZERO
var coffre := Vector2i(-1, -1)
var image: Image


func construire(genre: String, p_origine: Vector2, desert_: bool) -> void:
	origine = p_origine
	var def: Array = AMENAGEMENTS.get(genre, AMENAGEMENTS["maison"])
	lw = def[0].x
	lh = def[0].y
	bloque.resize(lw * lh)
	bloque.fill(0)
	for x in lw:
		for y in 3:
			bloque[y * lw + x] = 1
	porte = Vector2i(lw / 2, lh - 1)
	image = Image.create(lw * T, lh * T + 24, false, Image.FORMAT_RGBA8)
	image.fill(Color("120d0a"))
	# Le plancher (une terre cuite claire dans le désert), puis le mur du fond, puis le seuil.
	var sol_tuile := _teinter(_planche("inside"), [0.0, 0.7, 1.2] if desert_ else [])
	var dalles := _teinter(_planche("castlefloors"), [0.02, 0.28, 1.05]) if pierre else null
	if arcane:
		dalles = _teinter(_planche("castlefloors"), [0.6, 0.18, 1.45])
	for y in range(3, lh):
		for x in lw:
			if pierre or arcane:
				# Chez les Nains : un dallage de pierre, des dalles gravées au milieu.
				image.blit_rect(dalles, Rect2i(224 if (x * 7 + y * 3) % 5 else 160, 160, T, T), Vector2i(x * T, y * T))
			else:
				image.blit_rect(sol_tuile, Rect2i(0, 128, T, T), Vector2i(x * T, y * T))
	if pierre:
		# Des murs de blocs taillés dans la montagne.
		image.fill_rect(Rect2i(0, 0, lw * T, 8), Color("2a2628"))
		var blocs := _teinter(_planche("dungeon"), [0.0, 0.25, 1.2])
		for x in lw:
			var sx := 0 if x == 0 else (64 if x == lw - 1 else 32)
			image.blend_rect(blocs, Rect2i(sx, 0, T, 96), Vector2i(x * T, 8))
	else:
		var mur := _ocre(_planche("inside")) if desert_ else (_ocre(_planche("inside"), 0.09, 0.45, 0.62) if sylve or nord else _planche("inside"))
		for x in lw:
			var sx := 0 if x == 0 else (64 if x == lw - 1 else 32)
			image.blend_rect(mur, Rect2i(sx, 0, T, 104), Vector2i(x * T, 0))
	if arcane:
		_cercle_runique()
	image.fill_rect(Rect2i(porte.x * T - 4, lh * T, T + 8, 24), Color("3a2a1c"))
	image.fill_rect(Rect2i(porte.x * T, lh * T, T, 24), Color("c8a46a") if desert_ else (Color("8a8690") if pierre else Color("6b8f4a")))
	for m in def[1]:
		var meuble: Array = MEUBLES[m[0]]
		var r: Rect2i = meuble[1]
		var em: Vector2i = meuble[2]
		var bas := Vector2i(int(m[1]), int(m[2]))
		if arcane and m[0] == "lampe":
			# Chez les Arcanistes, la lampe est un cristal qui flotte et luit.
			var cr := Image.load_from_file(ProjectSettings.globalize_path("res://assets/tuiles/azurea_cristal.png"))
			cr.convert(Image.FORMAT_RGBA8)
			image.blend_rect(cr, Rect2i(0, 0, 32, 72), Vector2i(bas.x * T, (bas.y + 1) * T - 72))
		else:
			image.blend_rect(_planche(meuble[0]), r, Vector2i(bas.x * T, (bas.y + 1) * T - r.size.y))
		for dx in em.x:
			for dy in em.y:
				var c := Vector2i(bas.x + dx, bas.y - dy)
				if c.x >= 0 and c.x < lw and c.y >= 0 and c.y < lh:
					bloque[c.y * lw + c.x] = 1
		if m[0] == "coffre":
			coffre = bas


## Au milieu du sol, un cercle de runes gravé et rempli d'une lueur bleue (les Arcanistes y lisent le Fil).
func _cercle_runique() -> void:
	var c := Vector2(lw * T / 2.0, (3 + lh) * T / 2.0 + 8)
	var r := minf(lw, lh - 3) * T * 0.36
	for y in int(r * 2.4):
		for x in int(r * 2.4):
			var p := Vector2(c.x - r * 1.2 + x, c.y - r * 1.2 + y)
			var d := p.distance_to(c)
			var a := atan2(p.y - c.y, p.x - c.x)
			var cerne := absf(d - r) < 1.5 or absf(d - r * 0.72) < 1.0
			var rune := d > r * 0.76 and d < r * 0.96 and fmod(a + PI, PI / 6.0) < 0.07
			if cerne or rune:
				var px := Vector2i(p)
				if px.x >= 0 and px.y >= 3 * T and px.x < lw * T and px.y < lh * T:
					image.set_pixelv(px, image.get_pixelv(px).lerp(Color("6ec8ff"), 0.75))


## Le mur bleu-gris devient de la terre crue ocre ; les moulures crème restent crème.
## Le mur bleu recoloré : ocre au désert, bois de tronc dans la Sylve (teinte, saturation max., luminosité).
static func _ocre(src: Image, teinte := 0.07, sat := 0.6, clarte := 1.0) -> Image:
	var img: Image = src.duplicate()
	for y in 104:
		for x in 96:
			var c := img.get_pixel(x, y)
			if c.a > 0.0 and c.h > 0.4 and c.h < 0.75:
				img.set_pixel(x, y, Color.from_hsv(teinte, clampf(c.s * 3.5, 0.0, sat), c.v * clarte, c.a))
	return img


func _planche(nom: String) -> Image:
	if not tuiles.has(nom):
		var img := Image.load_from_file(ProjectSettings.globalize_path(DOSSIER % nom))
		img.convert(Image.FORMAT_RGBA8)
		tuiles[nom] = img
	return tuiles[nom]


func marchable_px(p: Vector2) -> bool:
	var l := p - origine
	var x := int(floor(l.x / T))
	var y := int(floor(l.y / T))
	if x == porte.x and y == lh:
		return true   # le seuil : on sort en y marchant
	if x < 0 or y < 0 or x >= lw or y >= lh:
		return false
	return bloque[y * lw + x] == 0


func sol_px(_p: Vector2) -> int:
	return Sol.PAVE


func case_px(c: Vector2i) -> Vector2:
	return origine + Vector2(c) * T + Vector2(16, 28)


## Le point où l'habitant se tient : au milieu de la pièce, un peu devant le mur.
func place_habitant() -> Vector2:
	for c in [Vector2i(lw / 2, 4), Vector2i(lw / 2 - 1, 4), Vector2i(2, 5), Vector2i(lw - 3, 5)]:
		if bloque[c.y * lw + c.x] == 0:
			return case_px(c)
	return case_px(Vector2i(lw / 2, lh - 2))
