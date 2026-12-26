extends "res://scripts/sablerive.gd"
## Néfra, deuxième bloc de l'Illgarde : une oasis grande comme une ville au cœur du Grand Erg de
## Khar-Ashan. Pas de mer : le sable de tous côtés, les Rocs du Khamsin au nord-est.
## On y arrive par la piste des caravanes, au camp du sud.


func _init() -> void:
	region = "nefra"
	desert = true
	teintes = {Sol.ROCHE: [-0.045, 1.6, 0.82], Sol.TERRE_ARIDE: [-0.005, 0.9, 1.12],
		Sol.HERBE_SECHE: [-0.19, 0.5, 1.22]}


func _generer(graine: int) -> void:
	super(graine)
	for i in W * H:
		if zone[i] == Zone.AMBIOSSE or zone[i] == Zone.SABLERIVE:
			zone[i] = Zone.NEFRA


func _terrain(graine: int) -> void:
	var n1 := FastNoiseLite.new()
	n1.seed = graine + 7
	n1.frequency = 0.03
	n1.fractal_octaves = 4
	var n2 := FastNoiseLite.new()
	n2.seed = graine + 8
	n2.frequency = 0.09
	var n3 := FastNoiseLite.new()
	n3.seed = graine + 9
	n3.frequency = 0.06
	n3.fractal_octaves = 2
	var oasis := Vector2(W * 0.5, H * 0.46)
	for y in H:
		for x in W:
			var b := n1.get_noise_2d(x, y)
			var f := n2.get_noise_2d(x, y)
			var d := Vector2(x, y).distance_to(oasis) + f * 4.0
			var s: int
			var z: int
			if d < 6.5:
				s = Sol.EAU_PROFONDE if d < 3.5 else Sol.EAU
				z = Zone.NEFRA
			elif d < 11.0:
				s = Sol.JUNGLE; z = Zone.NEFRA
			elif d < 27.0:
				s = Sol.PRAIRIE if d < 15.0 else (Sol.HERBE_SECHE if d < 21.0 + f * 4.0 else Sol.SABLE)
				z = Zone.NEFRA
			elif x > W * 0.68 + b * 14.0 and y < H * 0.45 + b * 10.0:
				# Les Rocs du Khamsin : des aiguilles de roche rouge où niche, dit-on, le dragon.
				s = Sol.ROCHE if n3.get_noise_2d(x, y) > 0.22 else Sol.TERRE_ARIDE
				z = Zone.ROCS_KHAMSIN
			else:
				# Le Grand Erg : du sable à perte de vue, à peine troué de cuvettes de terre dure.
				s = Sol.TERRE_ARIDE if f < -0.62 else Sol.SABLE
				z = Zone.GRAND_ERG
			var i := idx(x, y)
			sol[i] = s
			zone[i] = z


## La ville de Néfra : des maisons de terre crue en couronne autour du lac, le caravansérail au
## nord, le marché du sel au sud, des palmiers partout ; le camp des caravanes au sud de la ville.
func _ambiosse() -> void:
	vx = int(W * 0.5)
	vy = int(H * 0.46)
	cote = vx
	# Une promenade de terre battue fait le tour du lac.
	for k in 72:
		var a := TAU * k / 72.0
		var p := Vector2(vx, vy) + Vector2(cos(a) * 13.0, sin(a) * 12.0)
		_sentier(int(p.x), int(p.y))
	# Le marché du sel : une place au sud du lac.
	for y in range(vy + 15, vy + 22):
		for x in range(vx - 9, vx + 10):
			_poser(x, y, Sol.TERRE_ARIDE, Zone.NEFRA)
	var poses := [
		["desert_capitainerie", vx - 3, vy - 22, 7, 6],                    # le caravansérail
		["desert_maison", vx - 16, vy - 16, 5, 5], ["desert_maison2", vx + 10, vy - 16, 6, 5],
		["desert_maison", vx - 23, vy - 4, 5, 5], ["desert_maison2", vx + 17, vy - 4, 6, 5],
		["desert_maison", vx - 19, vy + 8, 5, 5], ["desert_maison2", vx + 14, vy + 8, 6, 5],
		["desert_etal", vx - 8, vy + 15, 3, 2], ["desert_etal2", vx - 3, vy + 15, 3, 2],
		["desert_etal", vx + 2, vy + 15, 3, 2], ["desert_etal2", vx + 6, vy + 15, 3, 2],
		["desert_puits", vx - 1, vy + 19, 2, 1], ["desert_jarres", vx - 8, vy + 20, 1, 1],
		["desert_jarres", vx + 8, vy + 20, 1, 1],
		# L'escalier des fontainiers, sur la rive est : il descend sous le lac, vers les citernes.
		["citernes", vx + 18, vy + 2, 5, 3],
		# Le camp des caravanes, au sud.
		["desert_tente", vx - 7, vy + 30, 4, 2], ["desert_tente", vx + 4, vy + 30, 4, 2],
		["desert_chameau", vx + 7, vy + 36, 2, 1], ["desert_chameau", vx + 3, vy + 34, 2, 1],
		["desert_chameau", vx - 6, vy + 35, 2, 1], ["desert_jarres", vx + 9, vy + 32, 1, 1],
	]
	for p in poses:
		_occuper(p[1], p[2], p[3], p[4])
		batiments.append(["sprite", p[1], p[2], p[0], p[3], p[4]])
	for c in [[vx - 12, vy - 8], [vx + 12, vy - 8], [vx - 14, vy + 3], [vx + 14, vy + 3], [vx - 8, vy + 11],
			[vx + 9, vy + 11], [vx - 4, vy - 13], [vx + 5, vy - 13], [vx - 11, vy + 23], [vx + 11, vy + 23]]:
		if dans(c[0], c[1]) and not _est_eau(c[0], c[1]):
			deco[idx(c[0], c[1])] = Deco.TRONC
			arbres.append([Deco.ARBRE_ROND, c[0], c[1]])
	lieux = {"caravane": Vector2i(vx, vy + 31), "marche": Vector2i(vx, vy + 18), "caravanserail": Vector2i(vx, vy - 15), "capitainerie": Vector2i(vx, vy - 15),
		"lac": Vector2i(vx + 12, vy + 1), "citernes": Vector2i(vx + 20, vy + 3), "rocs": Vector2i(int(W * 0.8), int(H * 0.25))}
	_nid_khamsin()
	_porte_orvent()
	depart = Vector2(vx * T + 16, (vy + 31) * T + 28)


## La piste des caravanes vient du sud (de Sablerive) ; une autre monte vers les Rocs du Khamsin.
func _chemins() -> void:
	for y in range(vy + 13, H - 1):
		if not _sentier(vx + int(sin(y * 0.15) * 2.0), y):
			break
	var fin := Vector2i(vx + 13, vy)
	for x in range(vx + 13, int(W * 0.8)):
		var y := vy - int((x - vx - 13) * 0.55) + int(sin(x * 0.2) * 2.0)
		if not _sentier(x, y):
			break
		fin = Vector2i(x, y)
	if lieux.has("nid"):    # la piste va jusqu'au nid, en contournant les aiguilles
		_route(fin, lieux["nid"])


## À l'ouest, au bout de la piste : la Porte d'Orvent, deux pierres levées par les centaures, aux
## confins du Grand Erg. Le passage est fermé tant que dure la Grande Chasse.
func _porte_orvent() -> void:
	var px := 5
	var py := vy - 1
	for y in range(py - 3, py + 7):
		for x in range(1, px + 8):
			if dans(x, y) and deco[idx(x, y)] != Deco.OCCUPE:
				deco[idx(x, y)] = Deco.RIEN
	for x in range(px + 2, vx - 12):
		if not _sentier(x, vy + int(sin(x * 0.12) * 2.0)):
			break
	_occuper(px, py, 4, 3)
	batiments.append(["sprite", px, py, "porte_orvent", 4, 3])
	lieux["porte_orvent"] = Vector2i(px + 2, py + 1)


## Aux Rocs du Khamsin : le nid abandonné du dragon paria, sur le plateau, et des griffures tout autour
## (on marche dessus). On cherche les places sur la terre dure, jamais sur la falaise.
func _nid_khamsin() -> void:
	var rx := int(W * 0.8)
	var ry := int(H * 0.25)
	var nid := _plateau(rx, ry, 4, 3, [])
	if nid.x < 0:
		return
	_occuper(nid.x, nid.y + 1, 4, 2)
	batiments.append(["sprite", nid.x, nid.y + 1, "rocs_nid", 4, 2])
	lieux["nid"] = Vector2i(nid.x + 2, nid.y + 3)
	# Le point de la quête « Les Rocs sur la carte » : devant le nid, sur la terre dure. Le centre des Rocs
	# tombait sur une aiguille de roche (un plateau sans rampe) : on ne pouvait pas s'en approcher.
	lieux["rocs"] = lieux["nid"]
	var pris: Array = [nid]
	for k in 3:
		var g := _plateau(rx + [-6, 7, 0][k], ry + [-2, -3, 5][k], 3, 2, pris)
		if g.x >= 0:
			pris.append(g)
			batiments.append(["sprite", g.x, g.y, "rocs_griffures", 3, 2])


## La place libre de w × h cases de terre dure des Rocs la plus proche de (cx, cy), loin des places déjà prises.
func _plateau(cx: int, cy: int, w: int, h: int, pris: Array) -> Vector2i:
	for r in range(0, 14):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var x := cx + dx
				var y := cy + dy
				var ok := true
				for p in pris:
					if absi(p.x - x) < 6 and absi(p.y - y) < 5:
						ok = false
				for yy in range(y - 1, y + h + 1):
					for xx in range(x - 1, x + w + 1):
						if not ok:
							break
						if not dans(xx, yy) or zone[idx(xx, yy)] != Zone.ROCS_KHAMSIN or sol[idx(xx, yy)] != Sol.TERRE_ARIDE or deco[idx(xx, yy)] != Deco.RIEN:
							ok = false
				if ok:
					return Vector2i(x, y)
	return Vector2i(-1, -1)
