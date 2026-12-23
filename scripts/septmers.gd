extends "res://scripts/ile.gd"
## La côte des Sept Mers, huitième bloc de l'Illgarde (nom provisoire) : à l'est d'Azuréa, là où la
## terre finit. À l'ouest, les landes salées où l'on arrive par la route du lac ; au centre, Varech,
## le port des Gens de la Houle : des maisons de pierre blanchie, la Maison de la Houle, des filets et
## des séchoirs. Au nord, les falaises des embruns, le phare et le rocher du dragon paria ; au sud, les
## grèves et leurs mares. Au large, parfois, un dos immense : la Matriarche.


var _abords: Array = []   # les abords de la route, du phare et du rocher, laissés libres


func _init() -> void:
	region = "septmers"
	buisson = "houle_oyat"
	# Le sable pâle des grèves, la lande salée grise et verte, la roche sombre des falaises.
	teintes = {Sol.SABLE: [0.0, 0.8, 1.18], Sol.LANDE: [0.06, 0.55, 0.95], Sol.HERBE_SECHE: [-0.04, 0.42, 1.18],
		Sol.ROCHE: [0.55, 0.25, 0.8], Sol.PRAIRIE: [0.04, 0.7, 0.95]}
	couleurs_carte = {Sol.SABLE: Color("e6dcc0"), Sol.LANDE: Color("6f8466"), Sol.HERBE_SECHE: Color("9aa47e"),
		Sol.ROCHE: Color("5e646c"), Sol.CHEMIN: Color("c8b89a"), Sol.EAU: Color("4f8fb8"), Sol.EAU_PROFONDE: Color("2f6890")}


func _generer(graine: int) -> void:
	super(graine)
	for i in W * H:
		if zone[i] == Zone.AMBIOSSE:
			zone[i] = Zone.SEPTMERS


func _terrain(graine: int) -> void:
	var n1 := FastNoiseLite.new()
	n1.seed = graine + 81
	n1.frequency = 0.03
	n1.fractal_octaves = 3
	var n2 := FastNoiseLite.new()
	n2.seed = graine + 82
	n2.frequency = 0.09
	for y in H:
		for x in W:
			var b := n1.get_noise_2d(x, y)
			var f := n2.get_noise_2d(x, y)
			# La mer à l'est ; la côte avance au nord (les falaises), recule au sud (les grèves).
			var bord := W * 0.78 + b * 6.0 + (H * 0.5 - y) * 0.08
			var s: int = Sol.LANDE
			var z: int = Zone.LANDES_SALEES
			if x > bord + 8:
				s = Sol.EAU_PROFONDE; z = Zone.MER
			elif x > bord:
				s = Sol.EAU; z = Zone.MER
			elif y < H * 0.3 + b * 8.0:
				# Les falaises des embruns : la roche, une herbe rase battue par le vent.
				z = Zone.FALAISES_EMBRUNS
				s = Sol.ROCHE if (f > 0.5 or x > bord - 2) else Sol.HERBE_SECHE
			elif y > H * 0.78 + b * 6.0:
				# Les grèves : le sable, des mares laissées par la marée, quelques roches.
				z = Zone.GREVES
				s = Sol.SABLE
				if f > 0.42:
					s = Sol.EAU
				elif f < -0.62:
					s = Sol.ROCHE
			elif x > bord - 5:
				s = Sol.SABLE; z = Zone.GREVES
			else:
				s = Sol.LANDE if f > -0.25 else Sol.HERBE_SECHE
			if (x < 2 or y < 2 or y >= H - 2) and z != Zone.MER:
				s = Sol.ROCHE
			var i := idx(x, y)
			sol[i] = s
			zone[i] = z


## Varech : une place de terre battue près du quai, les maisons autour, la Maison de la Houle au nord.
func _ambiosse() -> void:
	vy = int(H * 0.52)
	cote = W - 1
	for x in range(W - 1, 0, -1):
		if not _est_eau(x, vy):
			cote = x
			break
	vx = cote - 18
	for y in range(vy - 13, vy + 12):
		for x in range(vx - 20, cote + 1):
			var d := Vector2((x - vx) / 22.0, (y - vy) / 13.0).length()
			if dans(x, y) and (d < 1.0 or x > vx + 6 and absi(y - vy) < 5) and not _est_eau(x, y):
				_poser(x, y, Sol.CHEMIN if d < 0.25 else Sol.SABLE, Zone.AMBIOSSE)
	# La rue du port, jusqu'au bord de l'eau ; le quai, sur l'eau.
	for x in range(vx - 20, cote + 1):
		_poser(x, vy, Sol.CHEMIN)
		_poser(x, vy + 1, Sol.CHEMIN)
	for x in range(cote + 1, cote + 9):
		for y in [vy, vy + 1]:
			if dans(x, y):
				var i := idx(x, y)
				sol[i] = Sol.PONTON
				zone[i] = Zone.AMBIOSSE
	var poses := [
		["houle_halle", vx - 4, vy - 12, 7, 4],
		["houle_maison", vx - 18, vy - 8, 5, 3], ["houle_maison2", vx + 6, vy - 8, 4, 3],
		["houle_maison2", vx - 18, vy + 3, 4, 3], ["houle_maison", vx + 7, vy + 4, 5, 3],
		["houle_maison", vx - 9, vy + 7, 5, 3],
		["houle_sechoir", vx - 2, vy + 4, 2, 1], ["houle_filets", vx + 13, vy - 3, 2, 1],
		["houle_filets", vx - 12, vy - 3, 2, 1], ["houle_sechoir", vx + 14, vy + 3, 2, 1],
	]
	for p in poses:
		_occuper(p[1], p[2], p[3], p[4])
		batiments.append(["sprite", p[1], p[2], p[0], p[3], p[4]])
	batiments.append(["bateau", cote + 4, vy + 2, 0])
	_abords.append(Rect2i(vx - 3, vy - 3, 7, 6))
	# La route du lac, à l'ouest : on arrive d'Azuréa par là.
	var route := Vector2i(4, vy)
	_abords.append(Rect2i(0, vy - 4, 9, 9))
	# Le phare, sur les falaises du nord ; plus loin, au bord, le rocher du dragon paria.
	var phare := Vector2i(int(W * 0.6), int(H * 0.12))
	_degager(Rect2i(phare.x - 4, phare.y - 3, 10, 9))
	_occuper(phare.x, phare.y, 2, 2)
	batiments.append(["sprite", phare.x, phare.y, "houle_phare", 2, 2])
	_abords.append(Rect2i(phare.x - 3, phare.y - 2, 8, 8))
	var roc := Vector2i(phare.x + 14, int(H * 0.2))
	while roc.x > phare.x and _est_eau(roc.x + 3, roc.y + 1):
		roc.x -= 1
	_degager(Rect2i(roc.x - 5, roc.y - 3, 10, 9))
	_occuper(roc.x, roc.y, 4, 2)
	batiments.append(["sprite", roc.x, roc.y, "dragon_paria", 4, 2])
	_abords.append(Rect2i(roc.x - 4, roc.y - 2, 10, 8))
	# Au large, un dos immense, très loin : la Matriarche (l'eau bloque déjà le passage).
	batiments.append(["sprite", W - 11, int(H * 0.3), "matriarche", 7, 2])
	lieux = {"route": route, "village": Vector2i(vx, vy + 2), "capitainerie": Vector2i(vx, vy - 7),
		"place": Vector2i(vx, vy + 2), "phare": Vector2i(phare.x + 1, phare.y + 3),
		"dragon": Vector2i(roc.x - 1, roc.y + 2), "greves": Vector2i(int(W * 0.55), int(H * 0.84)),
		"landes": Vector2i(int(W * 0.3), int(H * 0.5)), "falaises": Vector2i(int(W * 0.4), int(H * 0.18))}
	depart = Vector2((cote - 3) * T + 16, vy * T + 28)


## Une herbe rase autour du phare et du rocher : pas de pitons de roche collés aux murs.
func _degager(r: Rect2i) -> void:
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if dans(x, y) and not _est_eau(x, y) and x > 2 and y > 2:
				_poser(x, y, Sol.HERBE_SECHE, Zone.FALAISES_EMBRUNS)


func _chemins() -> void:
	var traces := [[Vector2(lieux["route"]), Vector2(vx - 20, vy)],
		[Vector2(vx - 1, vy - 13), Vector2(lieux["phare"]) + Vector2(0, 1)],
		[Vector2(lieux["phare"]) + Vector2(1, 1), Vector2(lieux["dragon"]) + Vector2(-1, 0)],
		[Vector2(vx - 4, vy + 11), Vector2(lieux["greves"])]]
	for t in traces:
		var a: Vector2 = t[0]
		var b: Vector2 = t[1]
		var pas := int(a.distance_to(b))
		for k in pas + 1:
			var p := a.lerp(b, float(k) / maxi(1, pas))
			var x := int(p.x + sin(k * 0.18) * 2.0 * minf(1.0, k / 6.0) * minf(1.0, (pas - k) / 6.0))
			_sentier(x, int(p.y))
			_sentier(x + 1, int(p.y))


func _libre(x: int, y: int) -> bool:
	for r in _abords:
		if r.has_point(Vector2i(x, y)):
			return false
	return true


## De l'oyat sur les dunes, des ajoncs bas dans la lande, des rochers au bord des falaises.
func _decor() -> void:
	for y in range(4, H - 2):
		for x in range(2, W - 2):
			var i := idx(x, y)
			if deco[i] != Deco.RIEN or zone[i] == Zone.AMBIOSSE or _pres_paroi(x, y) or not _libre(x, y):
				continue
			var r := rng.randf()
			var dd: int = Deco.RIEN
			match sol[i]:
				Sol.LANDE:
					if r < 0.018: dd = Deco.ARBRE_ROND
					elif r < 0.08: dd = Deco.BUISSON_SEC
					elif r < 0.086: dd = Deco.ROCHER
				Sol.HERBE_SECHE:
					if r < 0.06: dd = Deco.BUISSON_SEC
					elif r < 0.075: dd = Deco.ROCHER
				Sol.SABLE:
					if r < 0.05: dd = Deco.BUISSON_SEC
					elif r < 0.058: dd = Deco.ROCHER
			if dd == Deco.RIEN:
				continue
			var grand := dd == Deco.ARBRE_ROND
			if not _libre_autour(x, y, 2 if grand else 1, 5 if grand else 1):
				continue
			deco[i] = Deco.TRONC if grand else dd
			arbres.append([dd, x, y])
