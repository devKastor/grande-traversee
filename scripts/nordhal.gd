extends "res://scripts/ile.gd"
## Le Guet du Nord, septième bloc de l'Illgarde : au-delà du cairn, au nord des Monts Khazdur. Au sud, la
## toundra rase où l'on arrive ; au centre, la taïga de sapins sombres et, dans une clairière, le
## village des Guerriers du Nord : de longues maisons de bois autour d'un grand feu, le Grand Hall
## au nord. Plus haut encore, les glaces : des lacs gelés, des rochers, le vent.


var _abords: Array = []   # les abords du cairn et du feu, laissés libres


func _init() -> void:
	region = "nordhal"
	nord = true
	buisson = "nordhal_givre"
	# La neige, la glace des lacs (la lave refroidie, blanchie de bleu), la taïga sombre, l'herbe rase.
	teintes = {Sol.SABLE: [0.0, 0.06, 1.55], Sol.LANDE: [0.1, 0.5, 0.72],
		Sol.JUNGLE: [0.08, 0.6, 0.62], Sol.HERBE_SECHE: [-0.05, 0.35, 1.1], Sol.CHEMIN: [0.05, 0.18, 1.3],
		Sol.TERRE_ARIDE: [0.0, 0.35, 0.9]}
	# La glace des lacs prend la couche la plus basse : aucune autre ne la laisse déborder.
	fichiers = {Sol.SABLE_NOIR: "glace"}
	couleurs_carte = {Sol.SABLE_NOIR: Color("cfe6f6"), Sol.SABLE: Color("eef2f8"), Sol.CHEMIN: Color("c8c0b4"),
		Sol.LANDE: Color("3f5a44"), Sol.JUNGLE: Color("2f4a36"), Sol.EAU: Color("6aa8d8")}


func _generer(graine: int) -> void:
	super(graine)
	for i in W * H:
		if zone[i] == Zone.AMBIOSSE:
			zone[i] = Zone.NORDHAL


func _terrain(graine: int) -> void:
	var n1 := FastNoiseLite.new()
	n1.seed = graine + 71
	n1.frequency = 0.03
	n1.fractal_octaves = 3
	var n2 := FastNoiseLite.new()
	n2.seed = graine + 72
	n2.frequency = 0.09
	var n3 := FastNoiseLite.new()
	n3.seed = graine + 73
	n3.frequency = 0.05
	for y in H:
		for x in W:
			var b := n1.get_noise_2d(x, y)
			var f := n2.get_noise_2d(x, y)
			var s: int = Sol.LANDE
			var z: int = Zone.TAIGA
			if y > H * 0.74 + b * 8.0:
				# La toundra : la neige rase, des touffes d'herbe gelée.
				z = Zone.TOUNDRA
				s = Sol.HERBE_SECHE if f > 0.25 else Sol.SABLE
			elif y < H * 0.28 + b * 10.0:
				# Les glaces : la neige, des lacs gelés où l'on marche, de l'eau libre au cœur, des rochers.
				z = Zone.GLACES
				s = Sol.SABLE
				var l := n3.get_noise_2d(x, y)
				if l > 0.5:
					s = Sol.EAU
				elif l > 0.28:
					s = Sol.SABLE_NOIR   # la glace des lacs : on y marche
				elif f > 0.66:
					s = Sol.ROCHE
			else:
				# La taïga : un sous-bois sombre, des fourrés plus denses.
				s = Sol.JUNGLE if b > 0.2 else (Sol.SABLE if f < -0.5 else Sol.LANDE)
			if x < 2 or x >= W - 2 or y < 2 or y >= H - 2:
				s = Sol.ROCHE
			var i := idx(x, y)
			sol[i] = s
			zone[i] = z


## Le village : une clairière de neige tassée, le grand feu au milieu, les longues maisons en cercle
## et le Grand Hall au nord.
func _ambiosse() -> void:
	vx = int(W * 0.5)
	vy = int(H * 0.5)
	cote = vx + 20
	for y in range(vy - 17, vy + 13):
		for x in range(vx - 24, vx + 24):
			var d := Vector2((x - vx) / 23.0, (y - vy) / 14.0).length()
			if dans(x, y) and d < 1.0:
				_poser(x, y, Sol.CHEMIN if d < 0.22 else Sol.SABLE, Zone.AMBIOSSE)
	var poses := [
		["nordhal_hall", vx - 4, vy - 13, 8, 4],
		["nordhal_maison", vx - 19, vy - 8, 6, 3], ["nordhal_maison2", vx + 14, vy - 8, 5, 3],
		["nordhal_maison2", vx - 20, vy + 3, 5, 3], ["nordhal_maison", vx + 14, vy + 3, 6, 3],
		["nordhal_maison", vx - 9, vy + 8, 6, 3], ["nordhal_maison2", vx + 5, vy + 8, 5, 3],
		["nordhal_feu", vx - 1, vy - 1, 2, 2],
	]
	for p in poses:
		_occuper(p[1], p[2], p[3], p[4])
		batiments.append(["sprite", p[1], p[2], p[0], p[3], p[4]])
	_abords.append(Rect2i(vx - 4, vy - 4, 8, 7))
	# Le cairn, au sud : on arrive des Monts par là.
	var cairn := Vector2i(vx - 1, H - 9)
	_occuper(cairn.x, cairn.y, 2, 2)
	batiments.append(["sprite", cairn.x, cairn.y, "khazdur_cairn", 2, 2])
	_abords.append(Rect2i(cairn.x - 4, cairn.y - 3, 10, 9))
	# La Caverne figée, tout au nord-est, dans les glaces : un tertre de neige et une bouche noire.
	var caverne := Vector2i(int(W * 0.8), int(H * 0.1))
	_occuper(caverne.x, caverne.y, 4, 2)
	batiments.append(["sprite", caverne.x, caverne.y, "caverne_givre", 4, 2])
	_abords.append(Rect2i(caverne.x - 4, caverne.y - 4, 12, 11))
	lieux = {"caverne": Vector2i(caverne.x + 2, caverne.y + 2), "cairn": Vector2i(cairn.x + 1, cairn.y + 2), "village": Vector2i(vx, vy + 3), "feu": Vector2i(vx, vy + 2),
		"hall": Vector2i(vx, vy - 8), "capitainerie": Vector2i(vx, vy - 8),
		"taiga": Vector2i(int(W * 0.2), int(H * 0.5)), "glaces": Vector2i(int(W * 0.6), int(H * 0.14)),
		"lac": Vector2i(int(W * 0.35), int(H * 0.16))}


func _chemins() -> void:
	var traces := [[Vector2(lieux["cairn"]) + Vector2(-1, -1), Vector2(vx - 1, vy + 12)],
		[Vector2(vx - 1, vy - 16), Vector2(lieux["glaces"]) + Vector2(0, 1)],
		[Vector2(vx - 23, vy), Vector2(lieux["taiga"])],
		[Vector2(lieux["glaces"]) + Vector2(1, 1), Vector2(lieux["caverne"]) + Vector2(0, -1)]]
	for t in traces:
		var a: Vector2 = t[0]
		var b: Vector2 = t[1]
		var pas := int(a.distance_to(b))
		for k in pas + 1:
			var p := a.lerp(b, float(k) / maxi(1, pas))
			var x := int(p.x + sin(k * 0.2) * 2.0 * minf(1.0, k / 6.0) * minf(1.0, (pas - k) / 6.0))
			_sentier(x, int(p.y))
			_sentier(x + 1, int(p.y))
	for dy in [-1, 0]:
		_sentier(lieux["caverne"].x - 1, lieux["caverne"].y + dy)
	# Des sentiers de neige tassée vers chaque porte.
	for b in batiments:
		if not str(b[3]).begins_with("nordhal_maison") and str(b[3]) != "nordhal_hall":
			continue
		var porte := Vector2(b[1] + int(b[4]) / 2, b[2] + int(b[5]))
		var n := int(Vector2(vx, vy + 1).distance_to(porte)) + 1
		for k in n + 1:
			var c := Vector2(vx, vy + 1).lerp(porte, k / float(n))
			var i := idx(int(c.x), int(c.y))
			if deco[i] == Deco.RIEN:
				sol[i] = Sol.CHEMIN


func _libre(x: int, y: int) -> bool:
	for r in _abords:
		if r.has_point(Vector2i(x, y)):
			return false
	return true


## Des sapins serrés dans la taïga, de l'herbe gelée et des rochers dans la toundra et les glaces.
func _decor() -> void:
	for y in range(4, H - 2):
		for x in range(2, W - 2):
			var i := idx(x, y)
			if deco[i] != Deco.RIEN or zone[i] == Zone.AMBIOSSE or _pres_paroi(x, y) or not _libre(x, y):
				continue
			var r := rng.randf()
			var dd: int = Deco.RIEN
			match sol[i]:
				Sol.JUNGLE:
					if r < 0.2: dd = Deco.SAPIN
				Sol.LANDE:
					if r < 0.09: dd = Deco.SAPIN
					elif r < 0.12: dd = Deco.BUISSON_SEC
				Sol.HERBE_SECHE:
					if r < 0.08: dd = Deco.BUISSON_SEC
				Sol.SABLE:
					if r < 0.012: dd = Deco.ROCHER
					elif r < 0.03: dd = Deco.BUISSON_SEC
					elif zone[i] == Zone.TOUNDRA and r < 0.036: dd = Deco.SAPIN
			if dd == Deco.RIEN:
				continue
			var grand := dd == Deco.SAPIN
			if not _libre_autour(x, y, 2 if grand else 1, 5 if grand else 1):
				continue
			deco[i] = Deco.TRONC if grand else dd
			arbres.append([dd, x, y])
