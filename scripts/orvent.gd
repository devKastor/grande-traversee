extends "res://scripts/ile.gd"
## Les Steppes d'Orvent, troisième bloc de l'Illgarde, au cœur du continent : une mer d'herbe haute
## où vivent les clans centaures. Le camp du clan des Vents au milieu, une rivière qui serpente à
## l'est (on la passe au gué), les collines du Vent au nord-ouest. On y arrive par la Porte d'Orvent,
## à l'est, depuis Néfra.


func _init() -> void:
	region = "orvent"
	steppe = true
	# L'herbe sèche des Steppes est dorée, la roche des collines grise et douce.
	teintes = {Sol.HERBE_SECHE: [-0.12, 0.75, 1.15], Sol.ROCHE: [0.12, 0.35, 0.78]}


func _generer(graine: int) -> void:
	super(graine)
	for i in W * H:
		if zone[i] == Zone.AMBIOSSE:
			zone[i] = Zone.ORVENT


## La rivière d'Orvent : sa colonne pour chaque rangée.
func _riviere(y: int) -> float:
	return W * 0.66 + sin(y * 0.05) * 8.0 + sin(y * 0.13) * 3.0


func _terrain(graine: int) -> void:
	var n1 := FastNoiseLite.new()
	n1.seed = graine + 31
	n1.frequency = 0.025
	n1.fractal_octaves = 4
	var n2 := FastNoiseLite.new()
	n2.seed = graine + 32
	n2.frequency = 0.08
	var n3 := FastNoiseLite.new()
	n3.seed = graine + 33
	n3.frequency = 0.05
	n3.fractal_octaves = 2
	for y in H:
		var rx := _riviere(y)
		for x in W:
			var b := n1.get_noise_2d(x, y)
			var f := n2.get_noise_2d(x, y)
			var s: int
			var z: int = Zone.HAUTES_HERBES
			var dr := absf(x - rx)
			if dr < 1.6:
				s = Sol.EAU_PROFONDE if dr < 0.6 and y % 7 != 0 else Sol.EAU
			elif dr < 3.2:
				s = Sol.PRAIRIE      # les berges, vertes même en été
			elif x < 9.0 + b * 6.0 + f * 2.0:
				# La lisière de la Sylve d'Elenwë : l'herbe s'arrête net au pied des grands arbres.
				z = Zone.LISIERE_ELENWE
				s = Sol.JUNGLE
			elif x < W * 0.4 + b * 14.0 and y < H * 0.42 + b * 12.0:
				# Les collines du Vent : des buttes de roche dans la lande, le vent y siffle.
				z = Zone.COLLINES_ORVENT
				s = Sol.ROCHE if n3.get_noise_2d(x, y) > 0.28 else (Sol.LANDE if f > -0.2 else Sol.HERBE_SECHE)
			elif b > 0.18 + f * 0.1:
				s = Sol.HERBE_SECHE  # les grandes nappes d'herbe dorée
			elif b < -0.38:
				s = Sol.LANDE
			else:
				s = Sol.PRAIRIE
			var i := idx(x, y)
			sol[i] = s
			zone[i] = z
	# Les buttes trop petites (moins de quatre voisines rocheuses) redeviennent lande :
	# une falaise d'une case se dessine mal et ne ressemble à rien.
	for passe in 3:
		for y in range(1, H - 1):
			for x in range(1, W - 1):
				if sol[idx(x, y)] != Sol.ROCHE:
					continue
				var n := 0
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						if (dx != 0 or dy != 0) and sol[idx(x + dx, y + dy)] == Sol.ROCHE:
							n += 1
				if n < 4:
					sol[idx(x, y)] = Sol.LANDE


## Le camp du clan des Vents : des tentes de feutre en couronne autour du foyer, la grande tente du
## conseil au nord, des mâts de vent ; tout se plie en une nuit quand le clan repart.
func _ambiosse() -> void:
	vx = int(W * 0.42)
	vy = int(H * 0.52)
	cote = vx + 18
	for y in range(vy - 15, vy + 16):
		for x in range(vx - 20, vx + 20):
			var d := Vector2(x - vx, (y - vy) * 1.25).length()
			if dans(x, y) and d < 19.0:
				_poser(x, y, Sol.TERRE_ARIDE if d < 6.5 else Sol.PRAIRIE, Zone.AMBIOSSE)
	var poses := [
		["orvent_conseil", vx - 3, vy - 12, 6, 4],
		["orvent_tente", vx - 13, vy - 7, 4, 3], ["orvent_tente2", vx + 9, vy - 7, 4, 3],
		["orvent_tente2", vx - 15, vy + 1, 4, 3], ["orvent_tente", vx + 11, vy + 1, 4, 3],
		["orvent_tente", vx - 9, vy + 8, 4, 3], ["orvent_tente2", vx + 5, vy + 8, 4, 3],
		["orvent_foyer", vx - 1, vy - 1, 2, 1],
		["orvent_banc", vx - 5, vy - 1, 2, 1], ["orvent_banc", vx + 3, vy - 1, 2, 1], ["orvent_banc", vx - 1, vy + 2, 2, 1],
		["orvent_mat", vx - 5, vy - 5, 1, 1], ["orvent_mat", vx + 5, vy - 5, 1, 1],
		["orvent_ratelier", vx - 10, vy - 3, 2, 1], ["orvent_ratelier", vx + 8, vy + 5, 2, 1],
		["orvent_foin", vx + 15, vy - 3, 2, 1], ["orvent_foin", vx - 16, vy + 6, 2, 1],
	]
	for p in poses:
		_occuper(p[1], p[2], p[3], p[4])
		batiments.append(["sprite", p[1], p[2], p[0], p[3], p[4]])
	# La terre battue des allées, du feu à la porte de chaque tente.
	for p in poses:
		if str(p[0]).begins_with("orvent_tente") or p[0] == "orvent_conseil":
			var porte := Vector2(p[1] + p[3] / 2, p[2] + p[4])
			for k in 12:
				var c := Vector2(vx, vy).lerp(porte, k / 11.0)
				var i := idx(int(c.x), int(c.y))
				if deco[i] == Deco.RIEN:
					sol[i] = Sol.TERRE_ARIDE
	# La Porte d'Orvent, côté Steppes : on arrive de Néfra par l'est.
	var px := W - 9
	_occuper(px, vy - 1, 4, 3)
	batiments.append(["sprite", px, vy - 1, "porte_orvent", 4, 3])
	lieux = {"porte": Vector2i(px + 2, vy), "camp": Vector2i(vx, vy + 3), "foyer": Vector2i(vx, vy - 2),
		"conseil": Vector2i(vx, vy - 8), "collines": Vector2i(int(W * 0.22), int(H * 0.22)),
		"gue": Vector2i(int(_riviere(vy)), vy + 1), "riviere": Vector2i(int(_riviere(vy + 25)) - 4, vy + 25)}


func _chemins() -> void:
	# Le gué : des galets où la rivière s'étale, sur la piste de la Porte.
	for y in range(vy - 1, vy + 3):
		var rx := int(_riviere(y))
		for x in range(rx - 3, rx + 4):
			if dans(x, y):
				_poser(x, y, Sol.SABLE, Zone.HAUTES_HERBES)
	for x in range(vx + 19, W - 7):
		_sentier(x, vy + 1 + int(sin(x * 0.09) * 2.0))
	# Vers les collines, au nord-ouest, et vers le sud de la plaine.
	for k in 40:
		var p := Vector2(vx - 12, vy - 10).lerp(Vector2(W * 0.24, H * 0.26), k / 39.0)
		if not _sentier(int(p.x), int(p.y) + int(sin(k * 0.4) * 1.5)):
			break
	for y in range(vy + 14, H - 2):
		if not _sentier(vx + int(sin(y * 0.12) * 3.0), y):
			break
	_relais()
	_lisiere()
	_col()


var _clairiere := Rect2i()   # l'abord de l'arche, que les arbres de la lisière laissent libre
var _col_abords := Rect2i()  # le pied du col de Khazdur, sans arbres ni buttes


## Au bout de la piste de l'ouest, l'arche des Sylvains : la porte de la Sylve d'Elenwë.
func _lisiere() -> void:
	var ax := 9
	var ay := vy - 2
	for y in range(ay - 2, ay + 8):
		for x in range(ax - 1, ax + 9):
			if dans(x, y):
				deco[idx(x, y)] = Deco.RIEN
				_poser(x, y, Sol.PRAIRIE if x > ax + 3 else Sol.JUNGLE, Zone.LISIERE_ELENWE)
	for x in range(ax + 1, vx - 19):
		if not _sentier(x, ay + 3 + (int(sin(x * 0.1) * 2.0) if x > ax + 8 else 0)):
			break
	_occuper(ax, ay, 4, 3)
	batiments.append(["sprite", ax, ay, "elenwe_arche", 4, 3])
	lieux["lisiere"] = Vector2i(ax + 2, ay + 1)
	_clairiere = Rect2i(ax - 2, ay - 4, 14, 13)


## Le col de Khazdur, tout au nord des collines du Vent : une porte naine taillée dans la roche,
## d'où monte la piste des Monts. Un sentier la relie au relais des collines.
func _col() -> void:
	var cx := int(W * 0.3)
	var cy := 2
	_col_abords = Rect2i(cx - 3, cy, 10, 9)
	for y in range(_col_abords.position.y, _col_abords.end.y):
		for x in range(_col_abords.position.x, _col_abords.end.x):
			if dans(x, y) and not _est_eau(x, y):
				deco[idx(x, y)] = Deco.RIEN
				_poser(x, y, Sol.LANDE, Zone.COLLINES_ORVENT)
	_occuper(cx, cy, 4, 3)
	batiments.append(["sprite", cx, cy, "khazdur_col", 4, 3])
	lieux["col"] = Vector2i(cx + 2, cy + 3)
	var depart := Vector2(cx + 1, cy + 3)
	var arrivee := Vector2(int(W * 0.24) + 4, int(H * 0.26) + 4)
	var pas := int(depart.distance_to(arrivee))
	for k in pas:
		var p := depart.lerp(arrivee, float(k) / pas)
		_sentier(int(p.x + sin(k * 0.25) * 1.5 * minf(1.0, k / 6.0)), int(p.y))


## Les relais de poste des centaures : un abri, un mât, un abreuvoir et un relayeur. D'un relais
## connu à l'autre, on voyage d'une traite. Ils se posent au bord des pistes, jamais dessus.
const RELAIS := ["camp", "gue", "collines", "sud"]


func _relais() -> void:
	var places := {"camp": Vector2i(vx + 16, vy + 8), "gue": Vector2i(int(_riviere(vy - 6)) + 6, vy - 7),
		"collines": Vector2i(int(W * 0.24) + 3, int(H * 0.26) + 2), "sud": Vector2i(vx + 4, H - 12)}
	for nom in RELAIS:
		var p: Vector2i = places[nom]
		for y in range(p.y - 1, p.y + 4):
			for x in range(p.x - 1, p.x + 5):
				if dans(x, y) and not _est_eau(x, y):
					deco[idx(x, y)] = Deco.RIEN
					if sol[idx(x, y)] == Sol.ROCHE:
						sol[idx(x, y)] = Sol.LANDE
		_occuper(p.x, p.y, 3, 2)
		batiments.append(["sprite", p.x, p.y, "orvent_relais", 3, 2])
		lieux["relais_" + nom] = Vector2i(p.x + 1, p.y + 1)


## Une steppe : presque pas d'arbres, de l'herbe haute en touffes (on la contourne), quelques
## sapins et rochers dans les collines, des arbres seuls au bord de l'eau.
func _decor() -> void:
	for y in range(5, H):
		for x in range(1, W - 1):
			var i := idx(x, y)
			if deco[i] != Deco.RIEN or zone[i] == Zone.AMBIOSSE or _pres_paroi(x, y) or _clairiere.has_point(Vector2i(x, y)) \
					or _col_abords.has_point(Vector2i(x, y)):
				continue
			var r := rng.randf()
			var dd: int = Deco.RIEN
			match sol[i]:
				Sol.JUNGLE:
					# La lisière : de grands arbres serrés, quelques sapins.
					if r < 0.3: dd = Deco.ARBRE_ROND
					elif r < 0.36: dd = Deco.SAPIN
				Sol.PRAIRIE:
					if r < 0.006: dd = Deco.ARBRE_ROND
					elif r < 0.06: dd = Deco.BUISSON_SEC
				Sol.HERBE_SECHE:
					if r < 0.07: dd = Deco.BUISSON_SEC
					elif r < 0.075: dd = Deco.ROCHER
				Sol.LANDE:
					if r < (0.05 if zone[i] == Zone.COLLINES_ORVENT else 0.01): dd = Deco.SAPIN
					elif r < 0.07: dd = Deco.ROCHER
				Sol.ROCHE:
					if r < 0.05: dd = Deco.ROCHER
			if dd == Deco.RIEN:
				continue
			var grand := dd == Deco.ARBRE_ROND or dd == Deco.SAPIN
			if not _libre_autour(x, y, 2 if grand else 1, 5 if grand else 1):
				continue
			deco[i] = Deco.TRONC if grand else dd
			arbres.append([dd, x, y])
