extends "res://scripts/ile.gd"
## La Sylve d'Elenwë, quatrième bloc de l'Illgarde : une forêt plus vieille que les hommes, à
## l'ouest des Steppes. Un sous-bois profond, des clairières où tombe la lumière, deux ruisseaux,
## et le village des Sylvains, des maisons-troncs autour du Grand Arbre du conseil. On y entre
## par l'arche, à l'est ; le plus vieil arbre de la Sylve se dresse au nord.


var _abords := Rect2i()   # les abords de l'arche, laissés libres d'arbres
var _aieul := Rect2i()    # la clairière de l'Aïeul, au nord


func _init() -> void:
	region = "elenwe"
	sylve = true
	# Le sous-bois est sombre et bleuté, les clairières dorées de soleil.
	teintes = {Sol.JUNGLE: [0.02, 0.85, 0.72], Sol.PRAIRIE: [-0.02, 0.9, 1.08]}


func _generer(graine: int) -> void:
	super(graine)
	for i in W * H:
		if zone[i] == Zone.AMBIOSSE:
			zone[i] = Zone.ELENWE


## Les deux ruisseaux de la Sylve : leur colonne pour chaque rangée.
func _ruisseau(k: int, y: int) -> float:
	return W * (0.3 if k == 0 else 0.72) + sin(y * (0.07 if k == 0 else 0.05) + k) * 7.0 + sin(y * 0.17) * 2.0


func _terrain(graine: int) -> void:
	var n1 := FastNoiseLite.new()
	n1.seed = graine + 41
	n1.frequency = 0.035
	n1.fractal_octaves = 3
	var n2 := FastNoiseLite.new()
	n2.seed = graine + 42
	n2.frequency = 0.1
	for y in H:
		for x in W:
			var b := n1.get_noise_2d(x, y)
			var f := n2.get_noise_2d(x, y)
			var s: int = Sol.JUNGLE
			var z: int = Zone.SYLVE_PROFONDE
			var dr := minf(absf(x - _ruisseau(0, y)), absf(x - _ruisseau(1, y)))
			if dr < 1.1:
				s = Sol.EAU
			elif b > 0.32 + f * 0.08:
				# Une clairière : la lumière tombe entre les cimes.
				s = Sol.PRAIRIE
				z = Zone.CLAIRIERES
			elif dr < 2.4 or b < -0.45:
				s = Sol.LANDE        # la mousse des berges et des creux
			var i := idx(x, y)
			sol[i] = s
			zone[i] = z


## Le village des Sylvains : des maisons-troncs autour d'une clairière, le Grand Arbre du conseil au
## nord, des lanternes de verre vert le long des allées.
func _ambiosse() -> void:
	vx = int(W * 0.52)
	vy = int(H * 0.52)
	cote = vx + 16
	for y in range(vy - 16, vy + 15):
		for x in range(vx - 19, vx + 19):
			var d := Vector2(x - vx, (y - vy) * 1.2).length()
			if dans(x, y) and d < 18.0:
				_poser(x, y, Sol.PRAIRIE, Zone.AMBIOSSE)
	var poses := [
		["elenwe_grand_arbre", vx - 3, vy - 13, 7, 4],
		["elenwe_maison", vx - 14, vy - 8, 4, 3], ["elenwe_maison2", vx + 10, vy - 8, 4, 3],
		["elenwe_maison2", vx - 16, vy + 1, 4, 3], ["elenwe_maison", vx + 12, vy + 1, 4, 3],
		["elenwe_maison", vx - 9, vy + 8, 4, 3], ["elenwe_maison2", vx + 5, vy + 8, 4, 3],
		["elenwe_lanterne", vx - 4, vy - 4, 1, 1], ["elenwe_lanterne", vx + 4, vy - 4, 1, 1],
		["elenwe_lanterne", vx - 6, vy + 3, 1, 1], ["elenwe_lanterne", vx + 6, vy + 3, 1, 1],
	]
	for p in poses:
		_occuper(p[1], p[2], p[3], p[4])
		batiments.append(["sprite", p[1], p[2], p[0], p[3], p[4]])
	# Les allées de mousse foulée, du cœur du village à la porte de chaque arbre.
	for p in poses:
		if str(p[0]) == "elenwe_lanterne":
			continue
		var porte := Vector2(p[1] + p[3] / 2, p[2] + p[4])
		for k in 16:
			var c := Vector2(vx, vy + 1).lerp(porte, k / 15.0)
			var i := idx(int(c.x), int(c.y))
			if deco[i] == Deco.RIEN:
				sol[i] = Sol.CHEMIN
	# Le cercle de pierres de lune, au cœur du village : on s'y réunit les nuits claires.
	for a in 10:
		var t := TAU * a / 10.0
		var c := Vector2i(int(vx + cos(t) * 3.4), int(vy + 1 + sin(t) * 2.6))
		if deco[idx(c.x, c.y)] == Deco.RIEN:
			deco[idx(c.x, c.y)] = Deco.ROCHER
			arbres.append([Deco.ROCHER, c.x, c.y])
	# L'arche des Sylvains, côté Sylve : on arrive des Steppes par l'est.
	var ax := W - 10
	_abords = Rect2i(ax - 6, vy - 5, 16, 16)
	_occuper(ax, vy - 1, 4, 3)
	batiments.append(["sprite", ax, vy - 1, "elenwe_arche", 4, 3])
	# L'Aïeul, au nord : le plus vieil arbre de la Sylve ; une fente entre ses racines descend sous terre.
	_aieul = Rect2i(vx - 14, 6, 17, 15)
	var centre := Vector2(vx - 6, 14)
	for y in range(_aieul.position.y, _aieul.end.y):
		for x in range(_aieul.position.x, _aieul.end.x):
			var dd := Vector2((x - centre.x) / 8.0, (y - centre.y) / 7.0).length() + sin(x * 0.9 + y * 0.4) * 0.07 + cos(y * 1.1) * 0.06
			if dans(x, y) and not _est_eau(x, y) and dd < 1.0:
				_poser(x, y, Sol.LANDE, Zone.SYLVE_PROFONDE)
	_occuper(vx - 9, 11, 6, 4)
	batiments.append(["sprite", vx - 9, 11, "racines", 6, 4])
	lieux = {"arche": Vector2i(ax + 2, vy + 1), "village": Vector2i(vx, vy + 2), "grand_arbre": Vector2i(vx, vy - 8),
		"vieil_arbre": Vector2i(vx - 6, 15), "clairiere": Vector2i(int(W * 0.2), int(H * 0.7)), "capitainerie": Vector2i(vx, vy - 8)}


func _chemins() -> void:
	# Des gués de galets là où les allées passent les ruisseaux.
	for k in 2:
		for y in [vy + 1, vy + 2, 14, 15]:
			var rx := int(_ruisseau(k, y))
			for x in range(rx - 2, rx + 3):
				if dans(x, y) and _est_eau(x, y):
					_poser(x, y, Sol.SABLE, Zone.SYLVE_PROFONDE)
	for x in range(vx + 18, W - 8):
		_sentier(x, vy + 2 + int(sin(x * 0.09) * 1.5))
	for y in range(15, 19):
		_sentier(vx - 7, y)       # le seuil de l'Aïeul, droit devant la fente
	for y in range(18, vy - 15):
		_sentier(vx - 6 + int(sin(y * 0.15) * 2.0), y)
	for k in 46:
		var p := Vector2(vx - 18, vy + 4).lerp(Vector2(W * 0.2, H * 0.7), k / 45.0)
		_sentier(int(p.x), int(p.y) + int(sin(k * 0.3) * 1.5))


## Une forêt : des arbres serrés dans le sous-bois (on suit les allées), des fougères, des
## arbres seuls dans les clairières ; rien sur les allées et autour du village.
func _decor() -> void:
	for y in range(5, H):
		for x in range(1, W - 1):
			var i := idx(x, y)
			if deco[i] != Deco.RIEN or zone[i] == Zone.AMBIOSSE or _pres_paroi(x, y) or _abords.has_point(Vector2i(x, y)) \
					or _aieul.has_point(Vector2i(x, y)):
				continue
			var r := rng.randf()
			var dd: int = Deco.RIEN
			match sol[i]:
				Sol.JUNGLE:
					if r < 0.2: dd = Deco.ARBRE_ROND
					elif r < 0.26: dd = Deco.SAPIN
					elif r < 0.33: dd = Deco.BUISSON_SEC
				Sol.LANDE:
					if r < 0.06: dd = Deco.BUISSON_SEC
					elif r < 0.08: dd = Deco.ROCHER
				Sol.PRAIRIE:
					if r < 0.015: dd = Deco.ARBRE_ROND
					elif r < 0.03: dd = Deco.BUISSON_SEC
			if dd == Deco.RIEN:
				continue
			var grand := dd == Deco.ARBRE_ROND or dd == Deco.SAPIN
			if not _libre_autour(x, y, 2 if grand else 1, 5 if grand else 1):
				continue
			deco[i] = Deco.TRONC if grand else dd
			arbres.append([dd, x, y])
