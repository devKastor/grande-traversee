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
	# La tente de Garance, aux marches : une couchette, la table des cartes, le coffre du camp.
	"tente": [Vector2i(9, 7), [["lit_bleu", 1, 4], ["table", 5, 5], ["chaise", 4, 4], ["coffre", 7, 6],
		["panier", 1, 6], ["lampe", 7, 3]]],
	# L'atelier du Bastion : l'établi de Merrick, les pieux, les plans cloués à la toile.
	"atelier": [Vector2i(9, 7), [["tabouret", 3, 5], ["coffre", 7, 6], ["panier", 1, 6], ["lampe", 7, 3]]],
	# L'infirmerie du Bastion : trois couchettes, la table des remèdes, les herbes qui sèchent.
	"infirmerie": [Vector2i(10, 7), [["lit_bleu", 1, 4], ["lit_bleu", 3, 4], ["lit_bleu", 8, 4], ["tabouret", 5, 5],
		["panier", 1, 6]]],
	# La Maison de la Houle : la grande salle des marins de Varech (filets, cartes, maquettes, la cloche).
	"houle": [Vector2i(14, 9), [["table", 3, 7], ["table", 9, 7], ["tabouret", 2, 6], ["tabouret", 5, 6],
		["tabouret", 8, 6], ["tabouret", 11, 6], ["coffre", 12, 8], ["panier", 1, 8], ["etagere", 11, 3]]],
	# Une maison de Varech : le lit, le poêle, le séchoir à poissons et les rames (dessinés au mur).
	"varech": [Vector2i(9, 8), [["lit_bleu", 1, 4], ["poele", 7, 3], ["fourneau", 8, 3], ["table", 4, 6],
		["tabouret", 3, 5], ["coffre", 8, 6], ["panier", 7, 7]]],
	# La maison des aveux de Frère Aldric : l'autel, les bancs, le registre (dessinés), deux vases, un panier d'offrandes.
	"chapelle": [Vector2i(10, 9), [["vase", 1, 3], ["vase", 8, 3], ["panier", 1, 8]]],
	# Le Grand Hall du Guet du Nord : le long feu, les bancs des Guerriers (dessinés), les trophées et les boucliers.
	"hall_nord": [Vector2i(14, 10), [["coffre", 12, 9], ["panier", 1, 9], ["tabouret", 3, 9], ["tabouret", 10, 9]]],
	# Le Grand Hall de Khazdur : l'enclume des ancêtres sur son socle, les runes de la forge (dessinées).
	"hall_nain": [Vector2i(14, 9), [["etagere", 1, 3], ["etagere", 11, 3], ["coffre", 12, 8], ["coffre", 1, 8],
		["tabouret", 3, 7], ["tabouret", 10, 7]]],
	# La Tour d'Azur : les rayonnages de grimoires, le métier du Fil (dessiné), le cercle runique au sol.
	"tour_azur": [Vector2i(14, 9), [["etagere", 1, 3], ["etagere", 3, 3], ["etagere", 9, 3], ["etagere", 11, 3],
		["lampe", 5, 3], ["lampe", 8, 3], ["coffre", 12, 8], ["vase", 1, 8]]],
	# La Halle des Exilés, à Ambiosse : la grande table commune, le foyer, la carte de l'exil (dessinés).
	"halle_exiles": [Vector2i(14, 9), [["etagere", 11, 3], ["buffet", 1, 3], ["coffre", 12, 8], ["panier", 1, 8],
		["plante", 12, 3], ["tabouret", 2, 6], ["tabouret", 11, 6]]],
	# Le caravansérail : tapis, coussins, jarres et ballots des caravanes (dessinés).
	"caravanserail": [Vector2i(14, 9), [["coffre", 12, 8], ["panier", 1, 8], ["vase", 12, 3], ["vase", 1, 3]]],
	# Le Grand Arbre d'Elenwë : la salle creusée dans le tronc, les racines, les lanternes (dessinées).
	"grand_arbre": [Vector2i(14, 9), [["plante", 1, 8], ["plante", 12, 8], ["etagere", 11, 3], ["coffre", 1, 4]]],
	# La salle du Conclave : la table ronde du conseil (dessinée), les étagères des archives.
	"conclave": [Vector2i(14, 10), [["etagere", 1, 3], ["etagere", 11, 3],
		["vase", 1, 8], ["vase", 12, 8], ["plante", 3, 8], ["plante", 10, 8]]],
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
	if genre == "conclave":
		arcane = false
		pierre = true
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
	if genre == "tente":
		_tente()
	elif genre == "atelier":
		_atelier()
	elif genre == "infirmerie":
		_infirmerie()
	elif genre == "conclave":
		_conclave()
	elif genre == "houle":
		_houle()
	elif genre == "chapelle":
		_chapelle()
	elif genre == "hall_nord":
		_hall_nord()
	elif genre == "caravanserail":
		_caravanserail()
	elif genre == "grand_arbre":
		_grand_arbre()
	elif genre == "halle_exiles":
		_halle_exiles()
	elif genre == "hall_nain":
		_hall_nain()
	elif genre == "tour_azur":
		_tour_azur()
	elif genre == "varech":
		_varech()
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


## La tente des éclaireurs : une toile grise tendue sur deux mâts, un sol de terre battue et un tapis,
## les cartes de Garance épinglées, la liste des disparus, le croquis de la faille par Tilda.
## L'atelier : toile écrue, sciure au sol, outils pendus, les plans de la palissade, une pile de pieux.
func _atelier() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 88
	for y in range(3 * T, lh * T):
		for x in lw * T:
			var v := 0.40 + rng.randf() * 0.05
			var c := Color(v, v * 0.84, v * 0.64)
			if rng.randf() < 0.025:
				c = Color("c9a86a")    # de la sciure
			image.set_pixel(x, y, c)
	for x in lw * T:
		for y in 3 * T:
			var c := Color("a89a7c").darkened(0.25 * (1.0 - y / (3.0 * T)))
			if x % 48 < 2:
				c = c.darkened(0.25)
			image.set_pixel(x, y, c)
	for mx in [T - 4, lw * T - T]:
		image.fill_rect(Rect2i(mx, 0, 6, 3 * T), Color("5a3e26"))
		image.fill_rect(Rect2i(mx + 1, 0, 2, 3 * T), Color("7a5636"))
	# Les plans de Merrick : la palissade vue de haut, la porte entre deux feux.
	var cx := 2 * T
	image.fill_rect(Rect2i(cx, 16, 76, 52), Color("3a2a1c"))
	image.fill_rect(Rect2i(cx + 2, 18, 72, 48), Color("e2d2aa"))
	for k in 9:
		if k != 4:
			image.fill_rect(Rect2i(cx + 6 + k * 7, 30, 5, 4), Color("6a4a2a"))
	image.fill_rect(Rect2i(cx + 32, 26, 3, 3), Color("d0702a"))
	image.fill_rect(Rect2i(cx + 40, 26, 3, 3), Color("d0702a"))
	for k in 6:
		image.fill_rect(Rect2i(cx + 10 + k * 10, 50, 6, 2), Color("8a6a4a"))    # les cotes
	# Les outils pendus : une scie, un maillet, une équerre.
	var ox := 5 * T
	image.fill_rect(Rect2i(ox, 22, 30, 8), Color("b8b8b0"))
	for k in 7:
		image.fill_rect(Rect2i(ox + k * 4, 30, 2, 2), Color("8a8a84"))
	image.fill_rect(Rect2i(ox + 30, 20, 8, 12), Color("7a5636"))
	image.fill_rect(Rect2i(ox + 46, 18, 4, 26), Color("7a5636"))
	image.fill_rect(Rect2i(ox + 42, 18, 12, 8), Color("5a3e26"))
	image.fill_rect(Rect2i(ox + 62, 18, 3, 22), Color("9a9a92"))
	image.fill_rect(Rect2i(ox + 62, 37, 16, 3), Color("9a9a92"))
	# L'établi : un plateau épais sur quatre pieds, un rabot, des copeaux, un pieu en cours.
	var e := Vector2i(4 * T, 5 * T)
	image.fill_rect(Rect2i(e.x + 4, e.y + 18, 6, 24), Color("4a3220"))
	image.fill_rect(Rect2i(e.x + 2 * T - 10, e.y + 18, 6, 24), Color("4a3220"))
	image.fill_rect(Rect2i(e.x, e.y + 4, 2 * T, 16), Color("8a6238"))
	image.fill_rect(Rect2i(e.x, e.y + 4, 2 * T, 3), Color("a87c4a"))
	image.fill_rect(Rect2i(e.x, e.y + 18, 2 * T, 2), Color("5a3e26"))
	image.fill_rect(Rect2i(e.x + 8, e.y - 2, 30, 7), Color("b08850"))       # le pieu sur l'établi
	image.fill_rect(Rect2i(e.x + 38, e.y, 6, 3), Color("b08850"))
	image.fill_rect(Rect2i(e.x + 46, e.y - 1, 12, 6), Color("5a3e26"))       # le rabot
	image.fill_rect(Rect2i(e.x + 50, e.y - 3, 4, 3), Color("9a9a92"))
	for k in 5:
		image.fill_rect(Rect2i(e.x + 6 + k * 11, e.y + 44, 4, 2), Color("d8b878"))    # des copeaux
	bloque[5 * lw + 4] = 1
	bloque[5 * lw + 5] = 1
	# La pile de pieux, à droite de la porte : on ne passe pas dessus.
	for k in 4:
		var px := (lw - 3) * T + 4 + k * 9
		image.fill_rect(Rect2i(px, 4 * T - 6 - k * 2, 7, 2 * T), Color("7a5432"))
		image.fill_rect(Rect2i(px + 1, 4 * T - 6 - k * 2, 2, 2 * T), Color("96703f"))
	for y in range(4, 6):
		for x in range(lw - 3, lw - 1):
			bloque[y * lw + x] = 1


## L'infirmerie : toile blanchie, plancher propre, bouquets d'herbes au faîte, bassines et linges.
func _infirmerie() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 94
	for y in range(3 * T, lh * T):
		for x in lw * T:
			var v := 0.50 + rng.randf() * 0.04
			var c := Color(v, v * 0.88, v * 0.72)
			if (y / 16) % 2 == 0 and x % 64 == 0:
				c = c.darkened(0.2)    # les joints du plancher
			image.set_pixel(x, y, c)
	for x in lw * T:
		for y in 3 * T:
			var c := Color("d6d0c0").darkened(0.22 * (1.0 - y / (3.0 * T)))
			if x % 48 < 2:
				c = c.darkened(0.18)
			image.set_pixel(x, y, c)
	for mx in [T - 4, lw * T - T]:
		image.fill_rect(Rect2i(mx, 0, 6, 3 * T), Color("5a3e26"))
		image.fill_rect(Rect2i(mx + 1, 0, 2, 3 * T), Color("7a5636"))
	# Une corde tendue sous le faîte, des bouquets d'herbes qui sèchent, tête en bas.
	image.fill_rect(Rect2i(T, 14, (lw - 2) * T, 2), Color("8a6a4a"))
	var verts := [Color("5a8a4a"), Color("7a9a5a"), Color("9a8a4a"), Color("6a7a8a")]
	for k in 9:
		var hx := T + 18 + k * 30
		image.fill_rect(Rect2i(hx + 3, 16, 2, 6), Color("8a6a4a"))
		image.fill_rect(Rect2i(hx, 22, 8, 14), verts[k % verts.size()])
		image.fill_rect(Rect2i(hx + 2, 36, 4, 3), verts[k % verts.size()].darkened(0.2))
	# Des linges propres pliés sur une planche, deux bassines d'eau claire au sol.
	image.fill_rect(Rect2i(5 * T, 50, 60, 4), Color("7a5636"))
	for k in 4:
		image.fill_rect(Rect2i(5 * T + 4 + k * 14, 40, 12, 10), Color("ece6d8").darkened(0.05 * k))
	# La table des remèdes : fioles, mortier, un pot de baume, un rouleau de bandes.
	var t := Vector2i(6 * T, 5 * T)
	image.fill_rect(Rect2i(t.x + 4, t.y + 16, 5, 22), Color("4a3220"))
	image.fill_rect(Rect2i(t.x + 2 * T - 9, t.y + 16, 5, 22), Color("4a3220"))
	image.fill_rect(Rect2i(t.x, t.y + 2, 2 * T, 15), Color("9a7448"))
	image.fill_rect(Rect2i(t.x, t.y + 2, 2 * T, 3), Color("b89060"))
	var fioles := [Color("c84a4a"), Color("5aa05a"), Color("6a8ad0")]
	for k in 3:
		image.fill_rect(Rect2i(t.x + 6 + k * 9, t.y - 8, 6, 10), fioles[k])
		image.fill_rect(Rect2i(t.x + 7 + k * 9, t.y - 11, 4, 3), Color("d8c8a0"))
	image.fill_rect(Rect2i(t.x + 36, t.y - 4, 12, 7), Color("8a8a82"))       # le mortier
	image.fill_rect(Rect2i(t.x + 44, t.y - 10, 3, 8), Color("6a5a4a"))
	image.fill_rect(Rect2i(t.x + 52, t.y - 3, 9, 6), Color("ece6d8"))        # les bandes
	bloque[5 * lw + 6] = 1
	bloque[5 * lw + 7] = 1
	for b in [Vector2i(3 * T + 8, 6 * T + 6), Vector2i(7 * T + 4, 6 * T + 10)]:
		image.fill_rect(Rect2i(b.x, b.y, 22, 10), Color("8a8a82"))
		image.fill_rect(Rect2i(b.x + 2, b.y + 2, 18, 4), Color("9ac0dc"))


func _tente() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 71
	for y in range(3 * T, lh * T):
		for x in lw * T:
			var v := 0.36 + rng.randf() * 0.05
			image.set_pixel(x, y, Color(v, v * 0.82, v * 0.62))
	image.fill_rect(Rect2i(2 * T, 4 * T + 8, 5 * T, 2 * T), Color("6a3a2a"))       # le tapis
	image.fill_rect(Rect2i(2 * T + 4, 4 * T + 12, 5 * T - 8, 2 * T - 8), Color("8a4a32"))
	for k in 6:
		image.fill_rect(Rect2i(2 * T + 10 + k * 26, 5 * T, 8, 4), Color("c8a060"))
	# La toile : des lés gris, une couture plus sombre, l'ombre du faîte en haut.
	for x in lw * T:
		for y in 3 * T:
			var c := Color("8c877c").darkened(0.25 * (1.0 - y / (3.0 * T)))
			if x % 48 < 2:
				c = c.darkened(0.25)
			image.set_pixel(x, y, c)
	for mx in [T - 4, lw * T - T]:
		image.fill_rect(Rect2i(mx, 0, 6, 3 * T), Color("5a3e26"))
		image.fill_rect(Rect2i(mx + 1, 0, 2, 3 * T), Color("7a5636"))
	# La carte des marches : le camp en bas, le sentier, la faille marquée d'une croix rouge.
	var cx := 2 * T
	image.fill_rect(Rect2i(cx, 18, 70, 48), Color("3a2a1c"))
	image.fill_rect(Rect2i(cx + 2, 20, 66, 44), Color("dcc8a0"))
	for k in 12:
		image.fill_rect(Rect2i(cx + 30 + int(sin(k * 0.8) * 4), 58 - k * 3, 2, 3), Color("8a6a4a"))
	image.fill_rect(Rect2i(cx + 26, 56, 10, 6), Color("6a4a2a"))
	for k in 5:
		image.set_pixel(cx + 28 + k, 24 + k, Color("b02a20"))
		image.set_pixel(cx + 32 - k, 24 + k, Color("b02a20"))
	for k in 4:
		image.fill_rect(Rect2i(cx + 8 + k * 14, 30 + (k % 2) * 8, 8, 2), Color("7a5ab8"))
	# Les noms des disparus : trois lignes, une épingle.
	var nx := 5 * T - 4
	image.fill_rect(Rect2i(nx, 24, 30, 36), Color("e8dcc0"))
	for k in 3:
		image.fill_rect(Rect2i(nx + 4, 32 + k * 9, 20 - k * 3, 2), Color("4a3a2a"))
	image.fill_rect(Rect2i(nx + 13, 22, 4, 4), Color("b02a20"))
	# Le croquis de Tilda : la fente violette et l'échelle.
	var tx := 6 * T + 14
	image.fill_rect(Rect2i(tx, 30, 34, 28), Color("e0d4b8"))
	for k in 8:
		image.fill_rect(Rect2i(tx + 3 + k * 3, 46 + (k % 2) * 2, 4, 2), Color("6a3aa8"))
	image.fill_rect(Rect2i(tx + 15, 34, 1, 14), Color("6a4a2a"))
	image.fill_rect(Rect2i(tx + 20, 34, 1, 14), Color("6a4a2a"))
	for k in 4:
		image.fill_rect(Rect2i(tx + 15, 36 + k * 3, 6, 1), Color("6a4a2a"))


## La maison des aveux : une rosace bleue (la source de mana du cratère, que les Exilés vénèrent), l'autel
## de pierre et ses bougies, le lutrin où dort le registre des aveux, deux rangées de bancs, un tapis.
func _chapelle() -> void:
	var c := Vector2(lw * T / 2.0, 34)
	for y in range(8, 62):
		for x in range(int(c.x) - 28, int(c.x) + 28):
			var d := Vector2(x, y).distance_to(c)
			var a := atan2(y - c.y, x - c.x)
			if d < 26:
				var col := Color("2a4a8a")
				if d < 8:
					col = Color("bfe4ff")
				elif fmod(a + PI, PI / 4.0) < 0.12 or absf(d - 17) < 1.2:
					col = Color("1a2a48")
				elif d < 17:
					col = Color("6aa8e8")
				image.set_pixel(x, y, col)
			elif d < 28:
				image.set_pixel(x, y, Color("6a5a48"))
	# Le tapis, du seuil à l'autel.
	image.fill_rect(Rect2i(int(c.x) - 18, 3 * T + 30, 36, (lh - 3) * T - 30), Color("6a2a2a"))
	image.fill_rect(Rect2i(int(c.x) - 14, 3 * T + 30, 28, (lh - 3) * T - 30), Color("8a3a32"))
	# L'autel : un bloc de pierre claire, une nappe, six bougies, la coupe du rite.
	var ax := int(c.x) - 40
	image.fill_rect(Rect2i(ax, 3 * T - 6, 80, 34), Color("8a8478"))
	image.fill_rect(Rect2i(ax, 3 * T - 6, 80, 6), Color("b8b2a6"))
	image.fill_rect(Rect2i(ax + 6, 3 * T, 68, 14), Color("e8e0d0"))
	for k in 6:
		var bx := ax + 6 + k * 13
		image.fill_rect(Rect2i(bx, 3 * T - 18, 4, 12), Color("f0e8d0"))
		image.fill_rect(Rect2i(bx + 1, 3 * T - 23, 2, 5), Color("ffb84a"))
		image.set_pixel(bx + 1, 3 * T - 24, Color("fff0b0"))
	image.fill_rect(Rect2i(int(c.x) - 4, 3 * T - 16, 8, 6), Color("c8a040"))
	image.fill_rect(Rect2i(int(c.x) - 2, 3 * T - 10, 4, 4), Color("a88030"))
	for x in range(int(ax / T), int((ax + 80) / T) + 1):
		bloque[3 * lw + x] = 1
	# Le lutrin et le registre des aveux, ouvert.
	var lx := 7 * T + 4
	image.fill_rect(Rect2i(lx + 10, 4 * T + 6, 4, 22), Color("5a3e26"))
	image.fill_rect(Rect2i(lx + 2, 4 * T + 26, 20, 4), Color("4a3220"))
	image.fill_rect(Rect2i(lx, 4 * T, 24, 8), Color("6a4a2e"))
	image.fill_rect(Rect2i(lx + 1, 4 * T - 4, 10, 7), Color("efe6d0"))
	image.fill_rect(Rect2i(lx + 13, 4 * T - 4, 10, 7), Color("efe6d0"))
	for k in 3:
		image.fill_rect(Rect2i(lx + 3, 4 * T - 2 + k * 2, 6, 1), Color("6a5a4a"))
		image.fill_rect(Rect2i(lx + 15, 4 * T - 2 + k * 2, 6, 1), Color("6a5a4a"))
	bloque[4 * lw + 7] = 1
	# Deux rangées de bancs, de part et d'autre du tapis.
	for rang in 2:
		var y := (5 + rang * 2) * T + 10
		for cote: int in [T, int(c.x) + 24]:
			var w: int = int(c.x) - 24 - T if cote == T else lw * T - T - cote
			image.fill_rect(Rect2i(cote, y, w, 8), Color("7a5432"))
			image.fill_rect(Rect2i(cote, y, w, 2), Color("9a7048"))
			image.fill_rect(Rect2i(cote, y - 10, w, 4), Color("6a4628"))
			image.fill_rect(Rect2i(cote + 2, y + 8, 3, 6), Color("4a3220"))
			image.fill_rect(Rect2i(cote + w - 5, y + 8, 3, 6), Color("4a3220"))
			for x in range(ceili(cote / float(T)), (cote + w) / T):
				bloque[(5 + rang * 2) * lw + x] = 1


## Le Grand Hall du Guet du Nord : au milieu, le long feu dans sa fosse de pierres ; aux murs, les trophées
## de la Grande Chasse (bois de cerf, peaux tendues) et les boucliers ronds des familles ; deux longs bancs.
func _hall_nord() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 76
	# Des planches sombres au mur, sous les trophées.
	for x in lw * T:
		for y in range(10, 3 * T):
			var c := Color("4a3020") if (x / 22) % 2 == 0 else Color("553826")
			if x % 22 == 0:
				c = Color("2e1e14")
			image.set_pixel(x, y, c.darkened(0.15 * (1.0 - y / (3.0 * T))))
	image.fill_rect(Rect2i(0, 6, lw * T, 6), Color("2e1e14"))
	# Les boucliers ronds des familles, peints de deux couleurs, un umbo de fer au centre.
	var couleurs := [["b03a2a", "e8d8b0"], ["2a5a9a", "e8d8b0"], ["3a7a3a", "d8b048"], ["e8d8b0", "6a2a6a"], ["d8b048", "2a2a2a"]]
	for k in 5:
		var c := Vector2(int((1.6 + k * 2.7) * T), 40)
		for y in range(-15, 16):
			for x in range(-15, 16):
				var d := Vector2(x, y).length()
				if d < 15:
					var moitie := x < 0 if k % 2 == 0 else y < 0
					var col := Color(couleurs[k][0] if moitie else couleurs[k][1])
					if d > 12.5:
						col = Color("6a6460")
					elif d < 4:
						col = Color("9a948c") if d < 2.5 else Color("4a4440")
					image.set_pixel(int(c.x) + x, int(c.y) + y, col)
	# Les trophées, entre les boucliers : un crâne de cerf et ses bois, une peau tendue.
	for k in 4:
		var c := Vector2i(int((2.95 + k * 2.7) * T), 70)
		if k % 2 == 0:
			image.fill_rect(Rect2i(c.x - 5, c.y - 4, 10, 12), Color("e8e0cc"))
			image.fill_rect(Rect2i(c.x - 3, c.y + 1, 2, 2), Color("2a2420"))
			image.fill_rect(Rect2i(c.x + 1, c.y + 1, 2, 2), Color("2a2420"))
			for s in [-1, 1]:
				for i in 14:
					image.fill_rect(Rect2i(c.x + s * (4 + i), c.y - 4 - i / 2, 2, 2), Color("d8c8a0"))
					if i % 5 == 3:
						image.fill_rect(Rect2i(c.x + s * (4 + i), c.y - 10 - i / 2, 2, 6), Color("d8c8a0"))
		else:
			image.fill_rect(Rect2i(c.x - 12, c.y - 12, 24, 20), Color("8a6a48"))
			image.fill_rect(Rect2i(c.x - 16, c.y - 14, 6, 6), Color("8a6a48"))
			image.fill_rect(Rect2i(c.x + 10, c.y - 14, 6, 6), Color("8a6a48"))
			image.fill_rect(Rect2i(c.x - 8, c.y - 8, 16, 12), Color("a8885e"))
	# Le long feu : une fosse cerclée de pierres, des braises, des flammes.
	var f := Rect2i(4 * T, int(5.2 * T), 6 * T, int(1.6 * T))
	image.fill_rect(f.grow(6), Color("5a5650"))
	for k in 30:
		var p := Vector2i(f.position.x - 6 + rng.randi_range(0, f.size.x + 12), f.position.y - 6 + (0 if k % 2 else f.size.y + 6))
		image.fill_rect(Rect2i(p.x, p.y, 6, 5), Color("7a766e") if k % 3 else Color("46423c"))
	image.fill_rect(f, Color("2a1810"))
	for k in 60:
		var p := Vector2i(f.position.x + rng.randi_range(2, f.size.x - 4), f.position.y + rng.randi_range(4, f.size.y - 4))
		image.fill_rect(Rect2i(p.x, p.y, 3, 2), [Color("ff6a1a"), Color("c83a10"), Color("ffb040")][k % 3])
	for k in 9:
		var x := f.position.x + 12 + k * 20
		var h := rng.randi_range(14, 26)
		for i in h:
			var w := maxi(1, 8 - i * 8 / h)
			image.fill_rect(Rect2i(x + 4 - w / 2, f.position.y + 20 - i, w, 1), Color("ff9a2a") if i < h * 0.6 else Color("ffd27a"))
	for y in range(int(f.position.y / T), int(f.end.y / T) + 1):
		for x in range(f.position.x / T, f.end.x / T):
			bloque[y * lw + x] = 1
	# Les longs bancs, de part et d'autre du feu ; une allée au milieu, du seuil jusqu'au feu.
	for y in [4 * T + 6, 7 * T + 18]:
		for x0 in [2, 8]:
			image.fill_rect(Rect2i(x0 * T, y, 4 * T, 10), Color("6a4628"))
			image.fill_rect(Rect2i(x0 * T, y, 4 * T, 3), Color("8a6038"))
			for x in [x0 * T + 4, (x0 + 4) * T - 8]:
				image.fill_rect(Rect2i(x, y + 10, 4, 8), Color("3a2414"))
			for x in range(x0, x0 + 4):
				bloque[(y / T) * lw + x] = 1


## Un tapis à motifs : une bordure, un champ, des losanges répétés.
func _tapis(r: Rect2i, fond: Color, bord: Color, motif: Color) -> void:
	image.fill_rect(r, bord)
	image.fill_rect(r.grow(-4), fond)
	for y in range(r.position.y + 8, r.end.y - 8, 12):
		for x in range(r.position.x + 8, r.end.x - 8, 14):
			for i in 4:
				image.fill_rect(Rect2i(x + 4 - i, y + i, 1 + i * 2, 1), motif)
				image.fill_rect(Rect2i(x + 4 - i, y + 7 - i, 1 + i * 2, 1), motif)
	for x in range(r.position.x, r.end.x, 4):
		image.fill_rect(Rect2i(x, r.end.y, 2, 3), bord.lightened(0.2))     # les franges


## Le caravansérail : des arches peintes au mur, des lanternes de cuivre, des tapis où l'on s'assoit,
## des coussins, de grandes jarres d'eau et les ballots des caravanes empilés.
func _caravanserail() -> void:
	for k in 4:
		var ax := int((1.8 + k * 3.0) * T)
		for y in range(26, 96):
			for x in range(ax, ax + 44):
				var dx := (x - ax - 22) / 22.0
				var haut := 26 + int((1.0 - sqrt(maxf(0.0, 1.0 - dx * dx))) * 22.0)
				if y >= haut:
					image.set_pixel(x, y, image.get_pixel(x, y).darkened(0.28))
		image.fill_rect(Rect2i(ax + 20, 22, 3, 10), Color("8a6a3a"))
		image.fill_rect(Rect2i(ax + 16, 32, 11, 12), Color("c88a3a"))
		image.fill_rect(Rect2i(ax + 18, 35, 7, 6), Color("ffd27a"))
	_tapis(Rect2i(3 * T, int(4.4 * T), 4 * T, int(2.4 * T)), Color("8a2a2a"), Color("4a1a1a"), Color("d8a848"))
	_tapis(Rect2i(8 * T, int(5.0 * T), 4 * T, int(2.4 * T)), Color("2a3a6a"), Color("1a2240"), Color("d8c8a0"))
	var coussins := [Color("c84a3a"), Color("d8a838"), Color("4a7a5a"), Color("7a4a8a")]
	for k in 8:
		var p := Vector2i(3 * T + 4 + (k % 4) * 30 + (k / 4) * 5 * T, int(4.4 * T) - 6 + (k / 4) * 18 + (k % 2) * 60)
		image.fill_rect(Rect2i(p.x, p.y, 20, 12), coussins[k % 4])
		image.fill_rect(Rect2i(p.x + 2, p.y + 2, 16, 3), coussins[k % 4].lightened(0.25))
	# Les jarres et les ballots, le long des murs.
	for k in 3:
		var j := Vector2i(int((2.2 + k * 0.7) * T), 3 * T + 6)
		image.fill_rect(Rect2i(j.x + 2, j.y, 14, 24), Color("b86a3a"))
		image.fill_rect(Rect2i(j.x, j.y + 6, 18, 12), Color("c87a48"))
		image.fill_rect(Rect2i(j.x + 5, j.y - 3, 8, 4), Color("8a4a2a"))
	for k in 4:
		var b := Vector2i(int(9.4 * T) + (k % 2) * 26, 3 * T + 4 + (k / 2) * 14)
		image.fill_rect(Rect2i(b.x, b.y, 24, 16), Color("c8b088") if k % 2 else Color("a89068"))
		image.fill_rect(Rect2i(b.x + 11, b.y, 2, 16), Color("6a4a2a"))
		image.fill_rect(Rect2i(b.x, b.y + 7, 24, 2), Color("6a4a2a"))
	for x in range(2, 5):
		bloque[3 * lw + x] = 1
	for x in range(9, 11):
		bloque[3 * lw + x] = 1


## Le Grand Arbre : la salle est creusée dans le tronc. Le bois montre ses cernes, des racines courent
## aux murs et au sol, des lanternes de la Sylve pendent, une table pousse d'une racine.
func _grand_arbre() -> void:
	for x in lw * T:
		for y in range(0, 3 * T):
			var cerne := int(Vector2(x - lw * T / 2.0, (y + 40) * 1.6).length()) % 9
			image.set_pixel(x, y, Color("6a4628") if cerne < 6 else Color("553820"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 79
	# Des racines qui descendent des murs et serpentent au sol.
	for k in 7:
		var p := Vector2(rng.randf_range(8, lw * T - 8), 4.0)
		var largeur := rng.randf_range(4, 8)
		for i in 60:
			var q := p + Vector2(rng.randf_range(-3, 3), 3.2)
			image.fill_rect(Rect2i(int(q.x - largeur / 2), int(q.y), int(largeur), 4), Color("4a2e1a"))
			image.fill_rect(Rect2i(int(q.x - largeur / 2), int(q.y), 2, 4), Color("7a5232"))
			p = q
			largeur = maxf(2.0, largeur - 0.08)
			if p.y > 3 * T + 30:
				break
	for y in range(3 * T, lh * T):
		for x in lw * T:
			if (x * 13 + y * 7) % 389 == 0:
				image.fill_rect(Rect2i(x, y, 3, 2), Color("5a8a3a"))     # de la mousse entre les lattes
	# Les lanternes de la Sylve : un fil, une cage de bois, une lueur verte ou bleue.
	for k in 5:
		var lx := int((2 + k * 2.4) * T)
		var ly := 30 + (k % 2) * 16
		image.fill_rect(Rect2i(lx + 5, 0, 1, ly), Color("c8b48a"))
		image.fill_rect(Rect2i(lx, ly, 12, 14), Color("5a3a20"))
		image.fill_rect(Rect2i(lx + 2, ly + 2, 8, 10), Color("8ad8ff") if k % 2 else Color("a8f0a0"))
		image.fill_rect(Rect2i(lx + 4, ly + 4, 4, 5), Color("f0fff0"))
	# La table qui pousse d'une racine : un plateau rond, vivant, des feuilles dessus.
	var c := Vector2i(lw * T / 2, int(5.8 * T))
	for y in range(c.y - 22, c.y + 22):
		for x in range(c.x - 56, c.x + 56):
			var d := Vector2((x - c.x) / 54.0, (y - c.y) / 20.0).length()
			if d < 1.0:
				var bois := Color("7a5232") if int(d * 12) % 3 else Color("6a4628")
				image.set_pixel(x, y, bois if d < 0.92 else Color("4a2e1a"))
	for k in 6:
		image.fill_rect(Rect2i(c.x - 40 + k * 15, c.y - 8 + (k % 2) * 8, 6, 4), Color("6aa84a"))
	image.fill_rect(Rect2i(c.x - 8, c.y + 20, 16, 14), Color("4a2e1a"))
	for y in range(c.y / T - 1, c.y / T + 1):
		for x in range((c.x - 56) / T, (c.x + 56) / T + 1):
			bloque[y * lw + x] = 1


## La Halle des Exilés : la carte de l'exil (l'Illgarde au nord-ouest, la Hurlante au sud-est, la route
## des bateaux en pointillé), les bannières des familles venues du continent, le foyer de pierre, et la
## grande table commune où tout le village mange les soirs de fête.
func _halle_exiles() -> void:
	# La carte : un parchemin, la mer, deux terres, la route de l'exil.
	var cx := int(4.2 * T)
	var r := Rect2i(cx, 14, 120, 72)
	image.fill_rect(r.grow(3), Color("3a2a1c"))
	image.fill_rect(r, Color("8ab0c0"))
	for y in r.size.y:
		for x in r.size.x:
			var p := Vector2(x, y)
			var ill := Vector2((p.x - 34) / 34.0, (p.y - 26) / 22.0).length() + sin(p.x * 0.3 + p.y * 0.2) * 0.08
			var hur := Vector2((p.x - 96) / 12.0, (p.y - 56) / 9.0).length()
			if ill < 1.0:
				image.set_pixel(r.position.x + x, r.position.y + y, Color("c8b888") if ill < 0.85 else Color("a89868"))
			elif hur < 1.0:
				image.set_pixel(r.position.x + x, r.position.y + y, Color("6a8a4a") if hur > 0.35 else Color("8a4a3a"))
	for k in 9:
		var t := k / 8.0
		var p := Vector2(56, 38).lerp(Vector2(88, 52), t) + Vector2(0, -sin(t * PI) * 6.0)
		image.fill_rect(Rect2i(r.position.x + int(p.x), r.position.y + int(p.y), 3, 2), Color("b02a20"))
	image.fill_rect(Rect2i(r.position.x + 26, r.position.y + 20, 14, 2), Color("6a5a3a"))
	image.fill_rect(Rect2i(r.position.x + 30, r.position.y + 26, 8, 2), Color("6a5a3a"))
	# Les bannières des familles, pendues à des hampes.
	var couleurs := [["7a2a2a", "d8b048"], ["2a4a7a", "e8e0d0"], ["3a6a3a", "e8d8a0"], ["5a3a6a", "d8c8e0"]]
	for k in 4:
		var bx: int = [int(1.4 * T), int(2.8 * T), int(9.6 * T), int(10.9 * T)][k]
		image.fill_rect(Rect2i(bx - 3, 16, 26, 3), Color("5a3e26"))
		var c0 := Color(couleurs[k][0])
		var c1 := Color(couleurs[k][1])
		for y in 44:
			var w := 20 if y < 36 else 20 - (y - 36) * 2
			image.fill_rect(Rect2i(bx + (20 - w) / 2, 19 + y, w, 1), c0)
		match k % 4:
			0: image.fill_rect(Rect2i(bx + 6, 30, 8, 8), c1)
			1:
				for i in 8:
					image.fill_rect(Rect2i(bx + 6 + i, 28 + i, 2, 2), c1)
			2: image.fill_rect(Rect2i(bx + 9, 26, 2, 18), c1)
			3:
				for i in 5:    # un losange : la vague des Exilés
					image.fill_rect(Rect2i(bx + 10 - i, 29 + i, 1 + i * 2, 1), c1)
					image.fill_rect(Rect2i(bx + 10 - i, 39 - i, 1 + i * 2, 1), c1)
	# Le foyer : une hotte de pierre, l'âtre noir, des bûches et leur feu.
	var fx := int(7.6 * T)
	image.fill_rect(Rect2i(fx, 10, 60, 86), Color("6a6660"))
	image.fill_rect(Rect2i(fx + 4, 10, 52, 8), Color("8a8680"))
	image.fill_rect(Rect2i(fx + 10, 52, 40, 44), Color("1a1210"))
	image.fill_rect(Rect2i(fx + 14, 84, 32, 6), Color("5a3a22"))
	image.fill_rect(Rect2i(fx + 18, 70, 24, 14), Color("ff8a2a"))
	image.fill_rect(Rect2i(fx + 23, 62, 14, 10), Color("ffd27a"))
	image.fill_rect(Rect2i(fx, 48, 60, 5), Color("8a8680"))
	for y in range(0, 86, 10):
		image.fill_rect(Rect2i(fx, 10 + y, 60, 1), Color("4a4640"))
	# La grande table commune, ses bancs, ses écuelles.
	var t := Rect2i(3 * T, int(5.4 * T), 8 * T, 40)
	for y in range(t.end.y, t.end.y + 6):
		for x in range(t.position.x + 4, t.end.x - 4):
			image.set_pixel(x, y, image.get_pixel(x, y).darkened(0.3))
	image.fill_rect(t, Color("6a4628"))
	image.fill_rect(Rect2i(t.position.x, t.position.y, t.size.x, 4), Color("8a6038"))
	for k in range(0, t.size.x, 32):
		image.fill_rect(Rect2i(t.position.x + k, t.position.y, 1, t.size.y), Color("5a3a20"))
	for k in 8:
		var e := Vector2i(t.position.x + 14 + k * 30, t.position.y + 8 + (k % 2) * 18)
		image.fill_rect(Rect2i(e.x, e.y, 10, 6), Color("c8b48a"))
		image.fill_rect(Rect2i(e.x + 2, e.y + 1, 6, 3), Color("8a5a2a") if k % 3 else Color("e8e0c8"))
	image.fill_rect(Rect2i(t.position.x + 110, t.position.y + 12, 36, 14), Color("d8a860"))   # le pain du soir
	image.fill_rect(Rect2i(t.position.x + 112, t.position.y + 12, 32, 3), Color("e8c080"))
	for y in [t.position.y - 12, t.end.y + 6]:
		image.fill_rect(Rect2i(t.position.x + 8, y, t.size.x - 16, 7), Color("5a3a20"))
	for y in range(t.position.y / T, t.end.y / T + 1):
		for x in range(3, 11):
			bloque[y * lw + x] = 1


## Une rune gravée qui luit : trois traits et un chevron, dans la couleur donnée.
func _rune(c: Vector2i, col: Color, graine: int) -> void:
	image.fill_rect(Rect2i(c.x - 1, c.y - 8, 3, 16), col)
	var s := 1 if graine % 2 == 0 else -1
	for i in 6:
		image.fill_rect(Rect2i(c.x + s * i, c.y - 8 + i, 2, 2), col)
	if graine % 3 == 0:
		image.fill_rect(Rect2i(c.x - 5, c.y + 2, 11, 2), col)
	else:
		for i in 5:
			image.fill_rect(Rect2i(c.x - s * i, c.y + 2 + i, 2, 2), col)
	image.fill_rect(Rect2i(c.x - 1, c.y - 8, 3, 2), col.lightened(0.5))


## Le Grand Hall de Khazdur : au milieu, l'enclume des ancêtres sur un socle de pierre gravé, deux braseros ;
## au mur, une frise de runes de la forge qui rougeoient, et les marteaux des maîtres croisés.
func _hall_nain() -> void:
	for k in 9:
		_rune(Vector2i(int((2.4 + k * 1.15) * T), 30), Color("ff8a2a") if k % 2 else Color("ffb04a"), k)
	for k in 2:
		var x := (5 + k * 4) * T
		for i in 26:
			image.fill_rect(Rect2i(x - 13 + i, 56 + i, 3, 3), Color("6a4a2e"))
			image.fill_rect(Rect2i(x + 13 - i, 56 + i, 3, 3), Color("5a3e26"))
		image.fill_rect(Rect2i(x - 20, 50, 14, 10), Color("8a8a92"))
		image.fill_rect(Rect2i(x + 8, 50, 14, 10), Color("7a7a82"))
	# Le socle et l'enclume.
	var c := Vector2i(lw * T / 2, int(5.6 * T))
	image.fill_rect(Rect2i(c.x - 46, c.y, 92, 36), Color("4a4650"))
	image.fill_rect(Rect2i(c.x - 46, c.y, 92, 6), Color("6a6670"))
	for k in 5:
		_rune(Vector2i(c.x - 32 + k * 16, c.y + 22), Color("ff9a3a"), k + 3)
	image.fill_rect(Rect2i(c.x - 14, c.y - 18, 28, 18), Color("2e2e34"))
	image.fill_rect(Rect2i(c.x - 36, c.y - 30, 64, 12), Color("3a3a42"))
	image.fill_rect(Rect2i(c.x + 28, c.y - 28, 18, 7), Color("3a3a42"))      # la bigorne
	image.fill_rect(Rect2i(c.x - 36, c.y - 30, 64, 3), Color("8a8a96"))
	for y in range(c.y / T - 1, (c.y + 36) / T + 1):
		for x in range((c.x - 46) / T, (c.x + 46) / T + 1):
			if y >= 3 and y < lh:
				bloque[y * lw + x] = 1
	# Deux braseros, de part et d'autre.
	for bx in [3 * T, 10 * T]:
		var by := int(5.8 * T)
		image.fill_rect(Rect2i(bx + 8, by + 8, 16, 18), Color("3a3a42"))
		image.fill_rect(Rect2i(bx + 4, by, 24, 10), Color("4a4a52"))
		image.fill_rect(Rect2i(bx + 8, by - 6, 16, 7), Color("ff8a2a"))
		image.fill_rect(Rect2i(bx + 12, by - 12, 8, 7), Color("ffd27a"))
		bloque[(by / T) * lw + bx / T] = 1


## La Tour d'Azur : entre les rayonnages, le métier du Fil, un grand cadre de bois où courent des fils
## bleus qui luisent ; quelques grimoires ouverts au sol, sur le cercle runique.
func _tour_azur() -> void:
	var m := Rect2i(int(5.6 * T), 14, int(2.8 * T), 80)
	image.fill_rect(Rect2i(m.position.x - 6, m.position.y, 6, m.size.y), Color("6a4a2e"))
	image.fill_rect(Rect2i(m.end.x, m.position.y, 6, m.size.y), Color("6a4a2e"))
	image.fill_rect(Rect2i(m.position.x - 8, m.position.y - 4, m.size.x + 16, 6), Color("7a5636"))
	image.fill_rect(Rect2i(m.position.x - 8, m.end.y - 10, m.size.x + 16, 6), Color("7a5636"))
	for k in range(4, m.size.x, 5):
		image.fill_rect(Rect2i(m.position.x + k, m.position.y + 2, 1, m.size.y - 12), Color("6ec8ff") if k % 10 else Color("bfe8ff"))
	for k in 5:
		var y := m.position.y + 14 + k * 11
		image.fill_rect(Rect2i(m.position.x, y, m.size.x, 2), Color("3a7ad8"))
	image.fill_rect(Rect2i(m.position.x + 20, m.position.y + 30, 30, 18), Color("1a3a7a"))   # la trame en cours
	for k in 4:
		image.fill_rect(Rect2i(m.position.x + 22 + k * 7, m.position.y + 32, 3, 14), Color("8ad8ff"))
	# Des grimoires ouverts, posés au sol.
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for k in 4:
		var p := Vector2i(rng.randi_range(2, lw - 3) * T + 6, rng.randi_range(6, lh - 2) * T + 8)
		if absi(p.x / T - lw / 2) < 2:
			continue
		image.fill_rect(Rect2i(p.x, p.y, 20, 12), Color("5a2a4a") if k % 2 else Color("2a3a6a"))
		image.fill_rect(Rect2i(p.x + 2, p.y + 1, 7, 10), Color("efe6d0"))
		image.fill_rect(Rect2i(p.x + 11, p.y + 1, 7, 10), Color("efe6d0"))
		for i in 3:
			image.fill_rect(Rect2i(p.x + 3, p.y + 3 + i * 2, 5, 1), Color("4a6aa8"))


## Un filet de pêche tendu : des mailles en losange, une ralingue en haut, des flotteurs de liège.
func _filet(r: Rect2i, flotteurs := true) -> void:
	for y in r.size.y:
		for x in r.size.x:
			if (x + y) % 7 == 0 or (x - y + 700) % 7 == 0:
				var p := r.position + Vector2i(x, y)
				image.set_pixelv(p, image.get_pixelv(p).lerp(Color("c8b48a"), 0.8))
	image.fill_rect(Rect2i(r.position.x, r.position.y - 2, r.size.x, 2), Color("8a6a40"))
	if flotteurs:
		for k in range(4, r.size.x, 14):
			image.fill_rect(Rect2i(r.position.x + k, r.position.y - 4, 5, 5), Color("d87a3a"))


## Une maquette de bateau sur l'étagère : coque, mât, voile.
func _maquette(p: Vector2i, voile: Color) -> void:
	image.fill_rect(Rect2i(p.x, p.y + 8, 20, 4), Color("6a4226"))
	image.fill_rect(Rect2i(p.x + 3, p.y + 12, 14, 2), Color("4a2c18"))
	image.fill_rect(Rect2i(p.x + 9, p.y - 6, 2, 14), Color("3a2414"))
	for k in 8:
		image.fill_rect(Rect2i(p.x + 11, p.y - 5 + k, 7 - k * 3 / 4, 1), voile)


## La Maison de la Houle : filets tendus au mur, la grande carte marine des Sept Mers, les maquettes
## des bateaux de Varech, la cloche des tempêtes, et des coquillages semés sur le plancher.
func _houle() -> void:
	_filet(Rect2i(8, 20, 120, 50))
	_filet(Rect2i(lw * T - 130, 22, 120, 46))
	# La carte marine : un parchemin bleu-vert, des côtes, une rose des vents, des routes en pointillé.
	var cx := 5 * T - 8
	image.fill_rect(Rect2i(cx - 2, 16, 116, 62), Color("3a2a1c"))
	image.fill_rect(Rect2i(cx, 18, 112, 58), Color("d8cca8"))
	for y in range(18, 76):
		for x in range(cx, cx + 112):
			var mer := sin(x * 0.05) * 8.0 + (y - 18)
			if x > cx + 60 + int(sin(y * 0.2) * 6.0) or mer > 46:
				image.set_pixel(x, y, Color("9ac0c0"))
	for k in 12:
		image.fill_rect(Rect2i(cx + 18 + k * 7, 30 + int(sin(k) * 6.0), 3, 1), Color("8a3a2a"))
	var rose := Vector2i(cx + 90, 32)
	for k in 6:
		image.fill_rect(Rect2i(rose.x - k, rose.y, 1 + k * 2, 1), Color("4a3a2a"))
		image.fill_rect(Rect2i(rose.x, rose.y - k, 1, 1 + k * 2), Color("4a3a2a"))
	image.fill_rect(Rect2i(rose.x - 1, rose.y - 9, 3, 3), Color("b02a20"))
	# La cloche des tempêtes : une potence de bois, une cloche de bronze, sa corde.
	var bx := 2 * T + 8
	image.fill_rect(Rect2i(bx, 70, 4, 26), Color("5a3e26"))
	image.fill_rect(Rect2i(bx, 70, 22, 4), Color("5a3e26"))
	for k in 12:
		var w := 6 + k
		image.fill_rect(Rect2i(bx + 17 - w / 2, 74 + k, w, 1), Color("b8862a").lightened(0.15 if k < 3 else 0.0))
	image.fill_rect(Rect2i(bx + 16, 86, 3, 3), Color("6a4a1a"))
	image.fill_rect(Rect2i(bx + 17, 89, 1, 10), Color("c8b48a"))
	# Les maquettes, posées sur l'étagère de droite.
	_maquette(Vector2i(11 * T + 6, 52), Color("f0e8d8"))
	_maquette(Vector2i(12 * T + 6, 52), Color("c86a4a"))
	# Des coquillages sur le plancher, et un filet roulé près de la porte.
	var rng := RandomNumberGenerator.new()
	rng.seed = 73
	for k in 14:
		var p := Vector2i(rng.randi_range(T, lw * T - T), rng.randi_range(4 * T, lh * T - 8))
		image.fill_rect(Rect2i(p.x, p.y, 4, 3), [Color("f0dcc8"), Color("e8b8a0"), Color("d8d0c0")][k % 3])
		image.set_pixel(p.x + 1, p.y + 1, Color("a88870"))
	_filet(Rect2i(9 * T + 4, 8 * T + 6, 40, 18), false)


## Une maison de Varech : le séchoir à poissons au mur, deux rames croisées, un filet à raccommoder,
## et l'odeur du sel qu'on devine aux coquillages du seuil.
func _varech() -> void:
	# Le séchoir : une perche, des poissons pendus, argentés.
	image.fill_rect(Rect2i(4 * T - 6, 24, 84, 3), Color("6a4a2a"))
	for k in 7:
		var x := 4 * T - 2 + k * 12
		image.fill_rect(Rect2i(x + 3, 27, 1, 5), Color("c8b48a"))
		image.fill_rect(Rect2i(x, 32, 7, 16), Color("a8b4b8"))
		image.fill_rect(Rect2i(x + 1, 33, 2, 14), Color("d8e0e4"))
		image.fill_rect(Rect2i(x - 1, 46, 9, 3), Color("8894a0"))
	# Les rames croisées, près du lit.
	for k in 30:
		image.fill_rect(Rect2i(T + 4 + k, 30 + k, 3, 2), Color("8a6034"))
		image.fill_rect(Rect2i(T + 34 - k, 30 + k, 3, 2), Color("7a5430"))
	image.fill_rect(Rect2i(T + 30, 58, 10, 8), Color("8a6034"))
	image.fill_rect(Rect2i(T, 58, 10, 8), Color("7a5430"))
	_filet(Rect2i(6 * T + 8, 56, 50, 30), false)
	for k in 6:
		image.fill_rect(Rect2i(porte.x * T - 20 + k * 11, (lh - 1) * T + 10 + (k % 2) * 6, 4, 3), Color("f0dcc8") if k % 2 else Color("e8b8a0"))


## La salle du Conclave : un dallage chaud, les six pierres des peuples contre le mur du fond,
## et au milieu la table ronde du conseil, six sièges autour, un anneau d'or incrusté dessous.
func _conclave() -> void:
	const PEUPLES := ["d8a050", "7ab858", "c8503a", "5a8ae8", "e8f0f8", "4ac0b8"]
	var dalles := _teinter(_planche("castlefloors"), [0.07, 0.42, 1.12])
	for y in range(3, lh):
		for x in lw:
			image.blit_rect(dalles, Rect2i(224 if (x * 7 + y * 3) % 5 else 160, 160, T, T), Vector2i(x * T, y * T))
	var c := Vector2(lw * T / 2.0, 6.5 * T)
	for y in range(3 * T, lh * T):
		for x in lw * T:
			var d := Vector2((x - c.x) / 150.0, (y - c.y) / 82.0).length()
			if absf(d - 1.0) < 0.025:
				image.set_pixel(x, y, Color("d8b060"))
	# Les six pierres, dressées contre le mur, chacune marquée de la couleur de son peuple.
	for k in 6:
		var px := int((2.6 + k * 1.75) * T)
		image.fill_rect(Rect2i(px, 30, 22, 62), Color("4a4650"))
		image.fill_rect(Rect2i(px + 2, 26, 18, 6), Color("5a5660"))
		image.fill_rect(Rect2i(px + 2, 32, 4, 58), Color("6a6670"))
		var g := Color(PEUPLES[k])
		for r in 9:    # un losange gravé, qui luit de la couleur du peuple
			var w := (4 - absi(r - 4)) * 2 + 1
			image.fill_rect(Rect2i(px + 11 - w / 2, 46 + r * 2, w, 2), g if r != 4 else g.lightened(0.4))
		image.fill_rect(Rect2i(px - 2, 90, 26, 4), Color("2a2630"))
	# La table ronde : un plateau de bois sombre, un liseré, le feu du conseil en son milieu.
	for y in range(int(c.y - 30), int(c.y + 30)):
		for x in range(int(c.x - 70), int(c.x + 70)):
			var d := Vector2((x - c.x) / 66.0, (y - c.y) / 26.0).length()
			if d < 1.0:
				var bois := Color("5a3a22") if d < 0.9 else Color("3a2414")
				if d < 0.86 and (x + y * 3) % 17 == 0:
					bois = bois.lightened(0.12)
				image.set_pixel(x, y, bois)
			elif d < 1.15 and y > c.y:
				image.set_pixel(x, y, image.get_pixel(x, y).darkened(0.35))
	image.fill_rect(Rect2i(int(c.x) - 7, int(c.y) - 6, 14, 8), Color("ff9a2a"))
	image.fill_rect(Rect2i(int(c.x) - 4, int(c.y) - 14, 8, 10), Color("ffb04a"))
	image.fill_rect(Rect2i(int(c.x) - 2, int(c.y) - 18, 4, 8), Color("ffe6a0"))
	for k in 6:
		var a := k * TAU / 6.0 + PI / 6.0
		var s := Vector2i(int(c.x + cos(a) * 92) - 8, int(c.y + sin(a) * 42) - 8)
		image.fill_rect(Rect2i(s.x, s.y, 16, 14), Color("2e1e12"))
		image.fill_rect(Rect2i(s.x + 2, s.y + 2, 12, 6), Color(PEUPLES[k]).darkened(0.35))
	for y in range(int(c.y / T) - 1, int(c.y / T) + 1):
		for x in range(int(c.x / T) - 2, int(c.x / T) + 2):
			bloque[y * lw + x] = 1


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
