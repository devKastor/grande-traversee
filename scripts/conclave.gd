extends "res://scripts/ile.gd"
## Le Conclave des Gardiens, neuvième bloc de l'Illgarde : un haut plateau au cœur des terres, là où se
## touchent les Steppes, les Dunes et Azuréa. Une allée de brasiers monte de la porte du sud vers une
## esplanade de dalles ; six pierres levées, une par peuple, entourent le dais où brûle le feu du
## Conclave ; au nord, la Salle du Conclave. Aucune bête ne vit ici : les Gardiens veillent.


var _abords: Array = []
const PEUPLES := ["marcheurs", "vents", "enclume", "tour", "nord", "houle"]


func _init() -> void:
	region = "conclave"
	teintes = {Sol.PRAIRIE: [0.02, 0.75, 1.0], Sol.HERBE_SECHE: [0.0, 0.8, 1.05], Sol.PAVE: [-0.5, 1.6, 0.8],
		Sol.LANDE: [0.03, 0.7, 0.95]}
	fichiers = {Sol.PAVE: "dalles_azur"}
	couleurs_carte = {Sol.PAVE: Color("ddd4c4"), Sol.CHEMIN: Color("cdbf9e"), Sol.PRAIRIE: Color("7fa060"),
		Sol.HERBE_SECHE: Color("a8a670"), Sol.LANDE: Color("5f8050")}


func _generer(graine: int) -> void:
	super(graine)
	for i in W * H:
		if zone[i] == Zone.AMBIOSSE:
			zone[i] = Zone.CONCLAVE


func _terrain(graine: int) -> void:
	var n1 := FastNoiseLite.new()
	n1.seed = graine + 91
	n1.frequency = 0.04
	n1.fractal_octaves = 3
	var n2 := FastNoiseLite.new()
	n2.seed = graine + 92
	n2.frequency = 0.1
	for y in H:
		for x in W:
			var b := n1.get_noise_2d(x, y)
			var f := n2.get_noise_2d(x, y)
			var s: int = Sol.PRAIRIE if b > -0.1 else Sol.HERBE_SECHE
			if b > 0.35:
				s = Sol.LANDE
			# Le plateau : une couronne de rochers l'entoure, ouverte au sud par le col de la porte.
			var e := Vector2((x - W * 0.5) / (W * 0.44), (y - H * 0.48) / (H * 0.42)).length() + b * 0.05
			var col := absf(x - W * 0.5) < 5.0 and y > H * 0.6
			if e > 1.0 and not col:
				s = Sol.ROCHE if e < 1.1 or f > 0.2 else Sol.LANDE
			if x < 2 or y < 2 or x >= W - 2 or y >= H - 2:
				s = Sol.ROCHE
			var i := idx(x, y)
			sol[i] = s
			zone[i] = Zone.PLATEAU_CONCLAVE
			if f > 0.7 and s != Sol.ROCHE:
				sol[i] = Sol.HERBE_SECHE


## L'esplanade, le dais, les six pierres, la Salle ; l'allée des brasiers jusqu'à la porte du sud.
func _ambiosse() -> void:
	vx = int(W * 0.5)
	vy = int(H * 0.38)
	cote = vx
	for y in range(vy - 16, vy + 14):
		for x in range(vx - 24, vx + 24):
			var d := Vector2((x - vx) / 22.0, (y - vy) / 13.0).length()
			if dans(x, y) and d < 1.0:
				_poser(x, y, Sol.PAVE, Zone.AMBIOSSE)
	# L'allée : des dalles de la porte du sud jusqu'à l'esplanade.
	var porte_y := int(H * 0.86)
	for y in range(vy + 12, porte_y + 2):
		for x in range(vx - 2, vx + 2):
			_poser(x, y, Sol.PAVE, Zone.AMBIOSSE)
	_occuper(vx - 2, vy - 1, 4, 2)
	batiments.append(["sprite", vx - 2, vy - 1, "conclave_dais", 4, 2])
	_occuper(vx - 4, vy - 16, 8, 4)
	batiments.append(["sprite", vx - 4, vy - 16, "conclave_salle", 8, 4])
	# Les six pierres levées, en arc autour du dais (ouvert au sud, vers l'allée).
	for k in PEUPLES.size():
		var a := PI + 0.25 + k * (PI - 0.5) / (PEUPLES.size() - 1)
		var p := Vector2i(vx + int(cos(a) * 15.0) - 1, vy + int(sin(a) * 8.0) + 2)
		_occuper(p.x, p.y, 2, 1)
		batiments.append(["sprite", p.x, p.y, "conclave_pierre_" + PEUPLES[k], 2, 1])
		lieux["pierre_" + PEUPLES[k]] = Vector2i(p.x + 1, p.y + 2)
	# Deux obélisques à l'entrée de l'esplanade, des brasiers le long de l'allée.
	for dx in [-4, 3]:
		_occuper(vx + dx, vy + 12, 1, 1)
		batiments.append(["sprite", vx + dx, vy + 12, "conclave_obelisque", 1, 1])
	for y in range(vy + 18, porte_y - 1, 7):
		for dx in [-4, 3]:
			_occuper(vx + dx, y, 1, 1)
			batiments.append(["sprite", vx + dx, y, "conclave_brasier", 1, 1])
	_abords.append(Rect2i(vx - 6, vy + 10, 12, porte_y - vy - 8))
	_abords.append(Rect2i(vx - 26, vy - 18, 52, 34))
	lieux.merge({"porte": Vector2i(vx, porte_y), "village": Vector2i(vx, vy + 4), "dais": Vector2i(vx, vy + 3),
		"capitainerie": Vector2i(vx, vy - 10), "salle": Vector2i(vx, vy - 10), "allee": Vector2i(vx, vy + 24)})
	depart = Vector2(vx * T + 16, porte_y * T + 28)


func _chemins() -> void:
	pass


func _libre(x: int, y: int) -> bool:
	for r in _abords:
		if r.has_point(Vector2i(x, y)):
			return false
	return true


## Quelques arbres isolés, des herbes hautes, des rochers : un plateau battu par le vent.
func _decor() -> void:
	for y in range(4, H - 2):
		for x in range(2, W - 2):
			var i := idx(x, y)
			if deco[i] != Deco.RIEN or zone[i] == Zone.CONCLAVE or _pres_paroi(x, y) or not _libre(x, y):
				continue
			var r := rng.randf()
			var dd: int = Deco.RIEN
			match sol[i]:
				Sol.LANDE:
					if r < 0.05: dd = Deco.ARBRE_ROND
					elif r < 0.1: dd = Deco.BUISSON_SEC
				Sol.PRAIRIE:
					if r < 0.008: dd = Deco.ARBRE_ROND
					elif r < 0.04: dd = Deco.BUISSON_SEC
				Sol.HERBE_SECHE:
					if r < 0.03: dd = Deco.BUISSON_SEC
					elif r < 0.04: dd = Deco.ROCHER
			if dd == Deco.RIEN:
				continue
			var grand := dd == Deco.ARBRE_ROND
			if not _libre_autour(x, y, 2 if grand else 1, 5 if grand else 1):
				continue
			deco[i] = Deco.TRONC if grand else dd
			arbres.append([dd, x, y])
