extends "res://scripts/ile.gd"
## Les Monts Khazdur, cinquième bloc de l'Illgarde : les montagnes des Nains, au nord des Steppes.
## Au sud, les contreforts d'herbe rase où débouche le col ; au milieu, les pentes de roche grise
## et leurs éperons ; au nord, les neiges et les lacs gelés, d'où part la piste du Guet du Nord. La cité
## naine s'adosse à une falaise : le Grand Hall y est taillé, les maisons de pierre fument autour
## de la place. Deux mines s'ouvrent dans les pentes, à l'ouest et à l'est.


var _abords: Array = []   # les abords du col, des mines et du cairn, laissés libres


func _init() -> void:
	region = "khazdur"
	pierre = true
	# La neige (le sable, blanchi), la roche grise des pentes, l'herbe rase et pâle des contreforts.
	teintes = {Sol.SABLE: [0.0, 0.06, 1.55], Sol.TERRE_ARIDE: [0.0, 0.22, 0.95], Sol.LANDE: [0.06, 0.55, 0.9],
		Sol.HERBE_SECHE: [-0.1, 0.45, 1.05], Sol.PAVE: [0.0, 0.3, 1.2],
		Sol.CHEMIN: [0.0, 0.3, 1.12]}   # des routes de gravier gris, pas de terre brune
	couleurs_carte = {Sol.SABLE: Color("eef2f8"), Sol.TERRE_ARIDE: Color("9a948c"), Sol.CHEMIN: Color("c8c0b4"), Sol.EAU: Color("8fc8e8")}


func _generer(graine: int) -> void:
	super(graine)
	for i in W * H:
		if zone[i] == Zone.AMBIOSSE:
			zone[i] = Zone.KHAZDUR


func _terrain(graine: int) -> void:
	var n1 := FastNoiseLite.new()
	n1.seed = graine + 51
	n1.frequency = 0.03
	n1.fractal_octaves = 3
	var n2 := FastNoiseLite.new()
	n2.seed = graine + 52
	n2.frequency = 0.09
	var n3 := FastNoiseLite.new()
	n3.seed = graine + 53
	n3.frequency = 0.06
	for y in H:
		for x in W:
			var b := n1.get_noise_2d(x, y)
			var f := n2.get_noise_2d(x, y)
			var s: int = Sol.TERRE_ARIDE
			var z: int = Zone.PENTES_KHAZDUR
			if y > H * 0.74 + b * 8.0:
				# Les contreforts : de l'herbe rase, des rochers, quelques sapins.
				z = Zone.CONTREFORTS
				s = Sol.LANDE if f > -0.25 else Sol.HERBE_SECHE
			elif y < H * 0.3 + b * 10.0:
				# Les neiges : la piste du Guet du Nord, et des lacs gelés dans les creux.
				z = Zone.NEIGES_KHAZDUR
				s = Sol.SABLE
				if n3.get_noise_2d(x, y) > 0.42:
					s = Sol.EAU
				elif f > 0.5:
					s = Sol.ROCHE
			else:
				# Les pentes : de la roche grise, et des éperons qu'on ne gravit que par les rampes.
				if n3.get_noise_2d(x, y) > 0.3:
					s = Sol.ROCHE
				elif f > 0.35:
					s = Sol.LANDE
			if x < 2 or x >= W - 2 or y < 2 or y >= H - 2:
				s = Sol.ROCHE   # la montagne ferme la carte
			var i := idx(x, y)
			sol[i] = s
			zone[i] = z


## La cité de Khazdur : une place pavée au pied d'une falaise où s'ouvre le Grand Hall, des maisons
## de pierre aux toits enneigés, des braseros qui ne s'éteignent jamais.
func _ambiosse() -> void:
	vx = int(W * 0.5)
	vy = int(H * 0.5)
	cote = vx + 18
	for y in range(vy - 16, vy + 14):
		for x in range(vx - 22, vx + 22):
			var d := Vector2((x - vx) / 21.0, (y - vy) / 13.0).length()
			if dans(x, y) and d < 1.0:
				_poser(x, y, Sol.PAVE if d < 0.42 else Sol.LANDE, Zone.AMBIOSSE)
	# La falaise du Grand Hall : un éperon de roche derrière la place.
	for x in range(vx - 19, vx + 20):
		var haut := vy - 18 - int(absf(sin(x * 0.37)) * 2.0 + absf(sin(x * 0.11)) * 2.0)
		var bas := vy - 10 - int(maxf(0.0, absf(x - vx) - 9.0) * 0.55 + absf(sin(x * 0.7)) * 0.8)
		for y in range(haut, bas):
			if dans(x, y):
				_poser(x, y, Sol.ROCHE, Zone.AMBIOSSE)
	var poses := [
		["khazdur_hall", vx - 3, vy - 14, 7, 4],
		["khazdur_maison", vx - 17, vy - 7, 4, 3], ["khazdur_maison2", vx + 13, vy - 7, 4, 3],
		["khazdur_maison2", vx - 19, vy + 2, 4, 3], ["khazdur_maison", vx + 15, vy + 2, 4, 3],
		["khazdur_maison", vx - 11, vy + 8, 4, 3], ["khazdur_maison2", vx + 7, vy + 8, 4, 3],
		["khazdur_brasero", vx - 5, vy - 6, 1, 1], ["khazdur_brasero", vx + 5, vy - 6, 1, 1],
		["khazdur_brasero", vx - 7, vy + 3, 1, 1], ["khazdur_brasero", vx + 7, vy + 3, 1, 1],
	]
	for p in poses:
		_occuper(p[1], p[2], p[3], p[4])
		batiments.append(["sprite", p[1], p[2], p[0], p[3], p[4]])
	# Les marches du Grand Hall : on monte de la place jusqu'à la porte par une rampe taillée.
	for y in range(vy - 10, vy - 8):
		for x in range(vx - 1, vx + 2):
			sol[idx(x, y)] = Sol.PAVE
			rampe[idx(x, y)] = 1
	# Le col, au sud : la porte naine par où l'on descend vers les Steppes.
	var cy := H - 10
	_occuper(vx - 2, cy, 4, 3)
	batiments.append(["sprite", vx - 2, cy, "khazdur_col", 4, 3])
	_abords.append(Rect2i(vx - 6, cy - 3, 12, 11))
	# Les deux mines, dans les pentes : des portes étayées dans la roche (on y descendra plus tard).
	var mines := {"mine_ouest": Vector2i(int(W * 0.2), int(H * 0.42)), "mine_est": Vector2i(int(W * 0.8), int(H * 0.38))}
	for nom in mines:
		var m: Vector2i = mines[nom]
		for y in range(m.y - 3, m.y + 6):
			for x in range(m.x - 4, m.x + 8):
				if dans(x, y):
					_poser(x, y, Sol.TERRE_ARIDE, Zone.PENTES_KHAZDUR)
		_occuper(m.x, m.y, 4, 2)
		# La mine de l'est est un donjon : son sprite porte son nom.
		batiments.append(["sprite", m.x, m.y, "mine_est" if nom == "mine_est" else "khazdur_mine", 4, 2])
		lieux[nom] = Vector2i(m.x + 2, m.y + 2)
		_abords.append(Rect2i(m.x - 4, m.y - 3, 12, 9))
	# La borne des crêtes, tout à l'est : un obélisque des Arcanistes, où commence la route d'Azuréa.
	var borne := Vector2i(W - 9, int(H * 0.36))
	for y in range(borne.y - 4, borne.y + 8):
		for x in range(borne.x - 5, W - 2):
			if dans(x, y):
				_poser(x, y, Sol.TERRE_ARIDE, Zone.PENTES_KHAZDUR)
	_occuper(borne.x, borne.y, 3, 2)
	batiments.append(["sprite", borne.x, borne.y, "azurea_borne", 3, 2])
	lieux["borne"] = Vector2i(borne.x + 1, borne.y + 2)
	_abords.append(Rect2i(borne.x - 5, borne.y - 5, 12, 13))
	# Le cairn du Nord, tout au nord : là s'arrête la route des Nains.
	var cairn := Vector2i(vx - 22, 6)
	_occuper(cairn.x, cairn.y, 2, 2)
	batiments.append(["sprite", cairn.x, cairn.y, "khazdur_cairn", 2, 2])
	_abords.append(Rect2i(cairn.x - 4, cairn.y - 2, 10, 8))
	lieux.merge({"col": Vector2i(vx, cy + 3), "village": Vector2i(vx, vy + 2), "hall": Vector2i(vx, vy - 9),
		"capitainerie": Vector2i(vx, vy - 8), "nordhal": Vector2i(cairn.x + 1, cairn.y + 2), "lac": Vector2i(int(W * 0.7), int(H * 0.15))})


func _chemins() -> void:
	# La route du col à la cité, puis aux deux mines et jusqu'au cairn du Nord. Là où elle passe
	# un éperon, ses cases servent de rampe.
	var traces := [[Vector2(vx, H - 7), Vector2(vx, vy + 12)],
		[Vector2(vx - 20, vy), lieux["mine_ouest"] + Vector2i(0, 1)],
		[Vector2(vx + 20, vy), lieux["mine_est"] + Vector2i(0, 1)],
		[Vector2(vx - 18, vy - 4), Vector2(lieux["nordhal"]) + Vector2(0, 1)],
		[Vector2(lieux["mine_est"]) + Vector2(3, 1), Vector2(lieux["borne"]) + Vector2(-1, 1)]]
	for t in traces:
		var a: Vector2 = t[0]
		var b: Vector2 = Vector2(t[1])
		var pas := int(a.distance_to(b))
		for k in pas + 1:
			var p := a.lerp(b, float(k) / maxi(1, pas))
			var x := int(p.x + sin(k * 0.2) * 2.0 * minf(1.0, k / 6.0) * minf(1.0, (pas - k) / 6.0))
			var y := int(p.y)
			# Là où la route passe un éperon, les Nains l'ont taillée : une tranchée dans la roche.
			for yy in [y, y + 1]:
				for xx in [x, x + 1]:
					if dans(xx, yy) and sol[idx(xx, yy)] == Sol.ROCHE and zone[idx(xx, yy)] != Zone.AMBIOSSE:
						sol[idx(xx, yy)] = Sol.TERRE_ARIDE
			if _est_eau(x, y):
				_poser(x, y, Sol.SABLE, zone[idx(x, y)])    # la glace du lac porte un sentier de neige tassée
				_poser(x + 1, y, Sol.SABLE, zone[idx(x, y)])
			_sentier(x, y)
			_sentier(x + 1, y)
	# L'allée de la place à la porte de chaque maison.
	for b in batiments:
		if not str(b[3]).begins_with("khazdur_maison"):
			continue
		var porte := Vector2(b[1] + 2, b[2] + 3)
		for k in 14:
			var c := Vector2(vx, vy + 1).lerp(porte, k / 13.0)
			var i := idx(int(c.x), int(c.y))
			if deco[i] == Deco.RIEN and sol[i] != Sol.ROCHE:
				sol[i] = Sol.PAVE


func _libre(x: int, y: int) -> bool:
	for r in _abords:
		if r.has_point(Vector2i(x, y)):
			return false
	return true


## Des sapins sur les contreforts et dans les neiges, des rochers sur les pentes ; rien sur la
## place, les routes et les abords.
func _decor() -> void:
	for y in range(4, H - 2):
		for x in range(2, W - 2):
			var i := idx(x, y)
			if deco[i] != Deco.RIEN or zone[i] == Zone.AMBIOSSE or _pres_paroi(x, y) or not _libre(x, y):
				continue
			var r := rng.randf()
			var dd: int = Deco.RIEN
			match sol[i]:
				Sol.LANDE, Sol.HERBE_SECHE:
					if r < 0.05: dd = Deco.SAPIN
					elif r < 0.07: dd = Deco.ROCHER
					elif r < 0.1: dd = Deco.BUISSON_SEC
				Sol.TERRE_ARIDE:
					if r < 0.035: dd = Deco.ROCHER
					elif r < 0.05: dd = Deco.SAPIN
				Sol.SABLE:
					if r < 0.04: dd = Deco.SAPIN
					elif r < 0.055: dd = Deco.ROCHER
			if dd == Deco.RIEN:
				continue
			var grand := dd == Deco.SAPIN
			if not _libre_autour(x, y, 2 if grand else 1, 5 if grand else 1):
				continue
			deco[i] = Deco.TRONC if grand else dd
			arbres.append([dd, x, y])
