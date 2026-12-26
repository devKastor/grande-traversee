extends "res://scripts/ile.gd"
## Sablerive, premier bloc de l'Illgarde : le port des caravanes de Khar-Ashan, au bord du Grand Désert.
## Même base que La Hurlante (tuiles, relief, rendu, village et quai) ; seuls le terrain,
## les sentiers et les noms des lieux changent.
## Le grand monde (M1) : la région a la forme de sa couleur sur la carte d'Héréga, une longue côte en
## équerre : le grand corps à l'ouest (les Dents Rouges, l'oasis, l'oued), un bras de dunes qui monte au
## nord-est vers Tal-Ashir, la mer au sud-est, face à La Hurlante.
const Silhouette = preload("res://scripts/silhouette.gd")
const CADRE := Rect2i(277, 204, 256, 147)    # Sablerive sur la carte d'Héréga, en pixels
var _sil := PackedByteArray()


func _init() -> void:
	region = "sablerive"
	desert = true
	W = 330
	H = 120
	# Les Dents Rouges sont rouges ; la terre battue du souk est ocre.
	teintes = {Sol.ROCHE: [-0.035, 1.5, 0.9], Sol.TERRE_ARIDE: [-0.005, 0.9, 1.12],
		Sol.HERBE_SECHE: [-0.19, 0.5, 1.22]}


func _generer(graine: int) -> void:
	super(graine)
	# Le village du port porte le nom de Sablerive, pas celui d'Ambiosse.
	for i in W * H:
		if zone[i] == Zone.AMBIOSSE:
			zone[i] = Zone.SABLERIVE



## Les abords du vieux puits restent nets : les buissons du décor poussent après le village.
func _decor() -> void:
	super()
	if lieux.has("puits_sec"):
		var pw: Vector2i = lieux["puits_sec"]
		for y in range(pw.y - 3, pw.y + 4):
			for x in range(pw.x - 4, pw.x + 7):
				if dans(x, y) and deco[idx(x, y)] != Deco.OCCUPE:
					deco[idx(x, y)] = Deco.RIEN
		arbres = arbres.filter(func(a): return not Rect2i(pw.x - 4, pw.y - 3, 11, 7).has_point(Vector2i(a[1], a[2])))

func _terrain(graine: int) -> void:
	_sil = Silhouette.masque(Color8(216, 164, 90), CADRE, W, H)
	var n1 := FastNoiseLite.new()
	n1.seed = graine
	n1.frequency = 0.03
	n1.fractal_octaves = 4
	var n2 := FastNoiseLite.new()
	n2.seed = graine + 1
	n2.frequency = 0.08
	var n3 := FastNoiseLite.new()
	n3.seed = graine + 2
	n3.frequency = 0.05
	n3.fractal_octaves = 2
	# L'oasis de la palmeraie, au cœur du grand corps ; l'oued à sec le traverse d'ouest en est.
	var oasis := Vector2(W * 0.40, H * 0.72)
	for y in H:
		for x in W:
			var b := n1.get_noise_2d(x, y)
			var f := n2.get_noise_2d(x, y)
			var oued_y := H * 0.86 + sin(x * 0.07) * 5.0 + b * 4.0
			var d_oasis := Vector2(x, y).distance_to(oasis) + f * 3.0
			var s: int
			var z: int
			var m := _sil[y * W + x]
			if m == Silhouette.MER:
				s = Sol.EAU if _pres(x, y, Silhouette.MER, false, 3) else Sol.EAU_PROFONDE
				z = Zone.MER
			elif m == Silhouette.TERRE:
				# Le bord de la région : une ligne de falaises rouges, puis des terres rocailleuses hors d'atteinte.
				z = Zone.DENTS_ROUGES
				if _pres(x, y, Silhouette.DEDANS, false, 2):
					s = Sol.FALAISE
				else:
					s = Sol.ROCHE    # le haut plateau, au-dessus des falaises : on le voit, on n'y monte pas
					if f > 0.3:
						deco[idx(x, y)] = Deco.ROCHER
			elif _pres(x, y, Silhouette.MER, true, 2):
				s = Sol.SABLE; z = Zone.SABLERIVE    # la grève
			elif d_oasis < 3.5:
				s = Sol.EAU; z = Zone.PALMERAIE
			elif d_oasis < 11.0:
				s = Sol.JUNGLE if d_oasis < 7.5 else Sol.PRAIRIE
				z = Zone.PALMERAIE
			elif x < W * 0.3 + b * 12.0:
				# Les Dents Rouges : des mesas de roche dans la terre rouge.
				s = Sol.ROCHE if n3.get_noise_2d(x, y) > 0.28 else Sol.TERRE_ARIDE
				z = Zone.DENTS_ROUGES
			elif absf(y - oued_y) < 2.2:
				s = Sol.TERRE_ARIDE; z = Zone.OUED
			elif y > oued_y:
				s = Sol.HERBE_SECHE; z = Zone.OUED
			elif y < H * 0.5 + b * 8.0:
				s = Sol.SABLE; z = Zone.DUNES    # le bras de dunes, vers Tal-Ashir et Khar-Ashan
			else:
				s = Sol.HERBE_SECHE if f > -0.2 else Sol.SABLE
				z = Zone.SABLERIVE
			var i := idx(x, y)
			sol[i] = s
			zone[i] = z


## Vrai si une case de ce genre est à moins de r cases (autre : on cherche depuis une case qui n'en est pas).
func _pres(x: int, y: int, genre: int, autre: bool, r: int) -> bool:
	for dy in range(-r, r + 1):
		for dx in range(-r, r + 1):
			var xx := x + dx
			var yy := y + dy
			if xx >= 0 and yy >= 0 and xx < W and yy < H and _sil[yy * W + xx] == genre:
				if autre or dx != 0 or dy != 0:
					return true
	return false


## Le port : la capitainerie près du quai, une rangée de maisons de terre crue au nord de la rue,
## le souk au sud (étals, puits, tentes de caravane), des palmiers le long des rues.
func _ambiosse() -> void:
	# Le port, sur la côte qui regarde La Hurlante : la première eau en allant vers l'est.
	vy = int(H * 0.6)
	cote = W - 1
	for x in range(int(W * 0.5), W):
		if _est_eau(x, vy):
			cote = x - 1
			break
	vx = cote - 20
	# Le sol du village : du sable tassé, jusqu'au bord de l'eau.
	for y in range(vy - 10, vy + 15):
		for x in range(vx - 19, cote + 1):
			var bord := absi(y - vy) > 12 and _est_eau(x, y)
			if dans(x, y) and not bord:
				_poser(x, y, Sol.SABLE)
	# Le souk : une place de terre battue.
	for y in range(vy + 3, vy + 14):
		for x in range(vx - 17, vx + 2):
			_poser(x, y, Sol.TERRE_ARIDE)
	# La rue du port (est-ouest) et la rue du souk (nord-sud).
	for x in range(vx - 19, cote + 1):
		_poser(x, vy, Sol.CHEMIN)
		_poser(x, vy + 1, Sol.CHEMIN)
	for y in range(vy - 9, vy + 14):
		_poser(vx + 3, y, Sol.CHEMIN)
		_poser(vx + 4, y, Sol.CHEMIN)
	# Le quai, sur l'eau.
	for x in range(cote + 1, cote + 9):
		for y in [vy, vy + 1]:
			if dans(x, y):
				var i := idx(x, y)
				sol[i] = Sol.PONTON
				zone[i] = Zone.AMBIOSSE
	# [image, x, y, largeur, hauteur occupée] ; les maisons gardent leur rangée pour lieu("maison", n).
	var poses := [
		["desert_maison", vx - 16, vy - 6, 5, 5], ["desert_maison2", vx - 10, vy - 6, 6, 5],
		["desert_maison", vx - 3, vy - 6, 5, 5], ["desert_maison2", vx + 6, vy + 3, 6, 5],
		["desert_maison", vx + 13, vy + 3, 5, 5],
		["desert_capitainerie", vx + 7, vy - 7, 7, 6],
		["desert_etal", vx - 16, vy + 3, 3, 2], ["desert_etal2", vx - 12, vy + 3, 3, 2],
		["desert_etal", vx - 8, vy + 3, 3, 2], ["desert_etal2", vx - 4, vy + 3, 3, 2],
		["desert_puits", vx - 9, vy + 8, 2, 1],
		["desert_tente", vx - 17, vy + 11, 4, 2], ["desert_tente", vx - 4, vy + 11, 4, 2],
		["desert_chameau", vx - 12, vy + 12, 2, 1],
		["desert_jarres", vx + 15, vy - 2, 1, 1], ["desert_jarres", cote - 1, vy - 1, 1, 1],
		["desert_jarres", vx - 2, vy + 2, 1, 1], ["desert_chameau", vx + 16, vy - 4, 2, 1],
	]
	# Le terrain de la forge de Kadir : un chantier, puis la forge (dessinés par le monde, selon la quête).
	_occuper(vx + 7, vy + 10, 4, 2)
	for p in poses:
		_occuper(p[1], p[2], p[3], p[4])
		batiments.append(["sprite", p[1], p[2], p[0], p[3], p[4]])
	# Des palmiers le long des rues : un tronc qui bloque, la cime peinte au-dessus.
	for c in [[vx - 19, vy - 2], [vx - 19, vy + 3], [vx + 2, vy - 8], [vx + 5, vy + 9],
			[vx + 2, vy + 12], [vx - 18, vy + 8], [vx + 12, vy + 10], [cote - 3, vy + 4]]:
		if dans(c[0], c[1]):
			deco[idx(c[0], c[1])] = Deco.TRONC
			arbres.append([Deco.ARBRE_ROND, c[0], c[1]])
	batiments.append(["bateau", cote + 4, vy + 2, 0])
	# Les Ruines de Tal-Ashir : une arche à demi ensablée, au bout de la piste des dunes.
	var ry := int(H * 0.14)    # tout au bout du bras de dunes
	var rx := int(W * 0.88)
	for y in range(ry - 4, ry + 3):
		for x in range(rx - 1, rx + 7):
			if dans(x, y) and not _est_eau(x, y):
				_poser(x, y, Sol.SABLE, Zone.DUNES)
				deco[idx(x, y)] = Deco.RIEN
	_occuper(rx, ry - 3, 5, 3)
	batiments.append(["sprite", rx, ry - 3, "tal_ashir", 5, 3])
	# L'Arène des Mirages, à l'ouest du souk, au nord de la route des caravanes.
	for y in range(vy - 10, vy - 1):
		for x in range(vx - 26, vx - 17):
			if dans(x, y) and not _est_eau(x, y):
				_poser(x, y, Sol.SABLE)
				deco[idx(x, y)] = Deco.RIEN
	for y in range(vy - 4, vy):
		_poser(vx - 22, y, Sol.CHEMIN)
	_occuper(vx - 25, vy - 9, 7, 5)
	batiments.append(["sprite", vx - 25, vy - 9, "desert_arene", 7, 5])
	# Le relais des caravanes, au bout de la route de l'ouest : la piste de Néfra part d'ici.
	var cy := int(H * 0.88)    # à l'extrémité ouest du grand corps
	var ox := int(W * 0.06)
	for y in range(cy - 6, cy + 5):
		for x in range(ox + 1, ox + 14):
			if dans(x, y):
				deco[idx(x, y)] = Deco.RIEN    # on dégage le campement, sans toucher au sol des mesas
	for p in [["desert_tente", ox + 2, cy - 5, 4, 2], ["desert_chameau", ox + 8, cy - 4, 2, 1], ["desert_chameau", ox + 10, cy + 3, 2, 1],
			["desert_jarres", ox + 7, cy - 5, 1, 1], ["desert_jarres", ox + 2, cy + 3, 1, 1], ["guet_relais", ox + 11, cy - 6, 2, 1]]:
		_occuper(p[1], p[2], p[3], p[4])
		batiments.append(["sprite", p[1], p[2], p[0], p[3], p[4]])
	lieux = {"souk": Vector2i(vx - 8, vy + 6), "capitainerie": Vector2i(vx + 10, vy - 1),
		"puits": Vector2i(vx - 8, vy + 10), "dents_rouges": Vector2i(int(W * 0.3) - 6, vy + 1),
		"forge_site": Vector2i(vx + 7, vy + 10), "tal_ashir": Vector2i(rx + 2, ry - 3), "arene": Vector2i(vx - 22, vy - 7), "relais": Vector2i(ox + 5, cy - 1), "forge": Vector2i(vx + 9, vy + 12), "palmeraie": Vector2i(int(W * 0.40), int(H * 0.72) - 6),
		"bout_quai": Vector2i(cote + 8, vy)}
	# Le vieux puits des mineurs, au sud des Dents Rouges : à sec depuis trois saisons (la quête de Hamid).
	var pw := Vector2i(int(W * 0.3) - 6, vy + 9)
	for y in range(pw.y - 3, pw.y + 4):
		for x in range(pw.x - 4, pw.x + 7):
			_poser(x, y, Sol.TERRE_ARIDE, Zone.DENTS_ROUGES)
	_occuper(pw.x, pw.y, 2, 1)
	batiments.append(["sprite", pw.x, pw.y, "puits_sec", 2, 1])
	lieux["puits_sec"] = pw
	lieux["abreuvoir"] = Vector2i(ox + 8, cy + 1)
	lieux["guet"] = Vector2i(ox + 11, cy - 4)    # au pied de la tour de guet du relais    # au relais : l'eau y revient quand le puits est rouvert
	depart = Vector2((cote - 3) * T + 16, vy * T + 28)
	_lieux_du_grand_monde()


## Le grand monde (M3) : d'autres lieux habités que le port. Noms provisoires, l'auteur ajustera.
func _lieux_du_grand_monde() -> void:
	# Sahil, le hameau des pêcheurs : sur la grève sud du grand corps, ses barques tirées sur le sable.
	var hx := int(W * 0.24)
	var hy := int(H * 0.8)
	while hy < H - 2 and not _est_eau(hx, hy + 6):
		hy += 1
	_hameau("sahil", Vector2i(hx, hy), [["desert_maison", -9, -6, 5, 5], ["desert_maison2", -2, -7, 6, 5],
		["desert_maison", 6, -6, 5, 5], ["desert_jarres", -4, 0, 1, 1], ["desert_etal", 2, 0, 3, 2], ["desert_jarres", 8, 1, 1, 1]],
		Sol.SABLE, Zone.SABLERIVE)
	for x in range(hx - 1, hx + 2):    # un ponton pour les barques
		for y in range(hy + 3, hy + 10):
			if dans(x, y) and _est_eau(x, y):
				sol[idx(x, y)] = Sol.PONTON
	batiments.append(["bateau", hx + 3, hy + 8, 0])
	# Le caravansérail de la palmeraie : là où les caravanes font boire les bêtes avant le désert.
	var oasis := Vector2i(int(W * 0.40), int(H * 0.72))
	_hameau("caravanserail_oasis", oasis + Vector2i(19, -3), [["desert_maison2", -3, -7, 6, 5], ["desert_tente", -9, 1, 4, 2],
		["desert_tente", 4, 1, 4, 2], ["desert_chameau", -2, 3, 2, 1], ["desert_chameau", 1, 4, 2, 1], ["desert_puits", 5, -3, 2, 1],
		["desert_jarres", -6, -3, 1, 1]], Sol.TERRE_ARIDE)
	# Le camp des pilleurs, caché dans les Dents Rouges : des tentes sombres, une vigie, du butin entassé.
	_hameau("camp_pilleurs", Vector2i(int(W * 0.17), int(H * 0.7)), [["desert_tente", -6, -4, 4, 2], ["desert_tente", 2, -5, 4, 2],
		["desert_tente", -2, 2, 4, 2], ["desert_jarres", 5, 1, 1, 1], ["desert_jarres", 6, 2, 1, 1], ["desert_chameau", -8, 2, 2, 1],
		["guet_relais", 8, -4, 2, 1]], Sol.TERRE_ARIDE, Zone.DENTS_ROUGES)


## La route des caravanes part du port vers l'ouest ; une piste monte aux dunes, une autre
## descend à la palmeraie.
func _chemins() -> void:
	# La route des caravanes, du port au relais de l'ouest ; une piste vers l'oasis ; une autre monte le bras de dunes.
	_route(Vector2i(vx - 20, vy), lieux["relais"] + Vector2i(4, 1))
	_route(Vector2i(vx - 20, vy + 2), lieux["palmeraie"] + Vector2i(0, -4))
	_route(Vector2i(vx - 8, vy - 11), lieux["tal_ashir"] + Vector2i(0, 4))
	# Les lieux du grand monde : la piste de la grève vers Sahil, celle du caravansérail, une sente vers le camp.
	_route(lieux["palmeraie"] + Vector2i(-6, 8), lieux["sahil"] + Vector2i(0, 2))
	_route(lieux["palmeraie"] + Vector2i(8, 2), lieux["caravanserail_oasis"] + Vector2i(0, 2))
	_route(lieux["relais"] + Vector2i(6, -4), lieux["camp_pilleurs"] + Vector2i(0, 4))
