extends "res://scripts/ile.gd"
## Les marches de la Brèche, dixième bloc de l'Illgarde : au nord-est, là où la terre devient grise.
## Au sud, le dernier campement des éclaireurs, derrière sa palissade, au pied d'une tour en ruine ;
## au-delà, les terres grises : un sol défait, des arbres morts, des ronces qui luisent ; au nord,
## les fissures, de plus en plus serrées, où l'Envers affleure en lueur violette.


var _abords: Array = []
var _bornes: Array = []
var _borne4 := Vector2i.ZERO
var bastion := false    # le chantier de Merrick est fini : la palissade est fermée, l'atelier debout


func _init() -> void:
	region = "marches"
	buisson = "breche_ronce"
	# Une terre sans couleur : l'herbe grise, la terre cendrée, le sol défait, violacé.
	teintes = {Sol.HERBE_SECHE: [0.0, 0.18, 0.85], Sol.TERRE_ARIDE: [0.7, 0.35, 0.7],
		Sol.LANDE: [0.0, 0.2, 0.7], Sol.CHEMIN: [0.0, 0.3, 0.9]}
	couleurs_carte = {Sol.HERBE_SECHE: Color("8a8880"), Sol.TERRE_ARIDE: Color("6e6670"), 
		Sol.LANDE: Color("5e5e58"), Sol.CHEMIN: Color("a49a8a"), Sol.ROCHE: Color("4a4650")}


func _generer(graine: int) -> void:
	super(graine)
	for i in W * H:
		if zone[i] == Zone.AMBIOSSE:
			zone[i] = Zone.CAMP_ECLAIREURS


func _terrain(graine: int) -> void:
	var n1 := FastNoiseLite.new()
	n1.seed = graine + 101
	n1.frequency = 0.035
	n1.fractal_octaves = 3
	var n2 := FastNoiseLite.new()
	n2.seed = graine + 102
	n2.frequency = 0.09
	for y in H:
		for x in W:
			var b := n1.get_noise_2d(x, y)
			var f := n2.get_noise_2d(x, y)
			var s: int
			var z: int
			if y < H * 0.36 + b * 10.0:
				# Les fissures : le sol défait domine, la terre cendrée entre les failles.
				z = Zone.FISSURES
				s = Sol.TERRE_ARIDE    # pas de roche ici : une case de roche seule se dessine comme un pilier de falaise sombre
			else:
				# Les terres grises : herbe morte, terre cendrée, quelques taches défaites.
				z = Zone.TERRES_GRISES
				if x > W * 0.68 + f * 6.0 and y < H * 0.62:
					z = Zone.CONFINS_GRIS    # le nord-est, là où la couleur part le plus : sa faune n'est nulle part ailleurs
				s = Sol.HERBE_SECHE if b > -0.15 else Sol.TERRE_ARIDE
				if f > 0.55 or b > 0.4:
					s = Sol.LANDE
			if x < 2 or y < 2 or x >= W - 2 or y >= H - 2:
				s = Sol.ROCHE
			var i := idx(x, y)
			sol[i] = s
			zone[i] = z


## Le campement : une palissade, des tentes, un feu, la tour des éclaireurs ; les fissures au nord.
func _ambiosse() -> void:
	vx = int(W * 0.5)
	vy = int(H * 0.8)
	cote = vx
	for y in range(vy - 9, vy + 8):
		for x in range(vx - 15, vx + 15):
			var d := Vector2((x - vx) / 14.0, (y - vy) / 8.0).length()
			if dans(x, y) and d < 1.0:
				_poser(x, y, Sol.CHEMIN if d < 0.3 else Sol.HERBE_SECHE, Zone.AMBIOSSE)
	var poses := [
		["breche_tour", vx - 12, vy - 8, 2, 2], ["breche_tente_cheffe", vx - 8, vy - 5, 3, 2],
		["breche_tente", vx + 5, vy - 5, 3, 2], ["breche_tente", vx + 8, vy + 2, 3, 2],
		["nordhal_feu", vx - 1, vy - 1, 2, 2],
		["breche_palissade", vx - 14, vy - 10, 3, 1], ["breche_palissade", vx - 10, vy - 10, 3, 1],
		["breche_palissade", vx + 4, vy - 10, 3, 1], ["breche_palissade", vx + 8, vy - 10, 3, 1],
		["breche_palissade", vx + 12, vy - 10, 3, 1],
	]
	if bastion:
		# Le Bastion des Marches : la brèche de la palissade comblée, une porte au nord, l'atelier du chantier.
		poses.append_array([
			["breche_palissade", vx - 7, vy - 10, 3, 1],
			["nordhal_feu", vx - 3, vy - 11, 2, 2], ["nordhal_feu", vx + 2, vy - 11, 2, 2],    # deux feux pour piliers de la porte
			["breche_atelier", vx - 13, vy + 2, 3, 2],    # l'atelier du chantier
			["breche_infirmerie", vx + 3, vy + 4, 3, 2],    # l'infirmerie des éclaireurs
		])
	if bastion:
		poses.append(["seuil", vx - 2, vy - 17, 4, 3])    # le Seuil : la rampe gardée, au nord de la porte
	for p in poses:
		_occuper(p[1], p[2], p[3], p[4])
		batiments.append(["sprite", p[1], p[2], p[0], p[3], p[4]])
	_abords.append(Rect2i(vx - 17, vy - 12, 34, 22))
	if bastion:
		_abords.append(Rect2i(vx - 5, vy - 19, 10, 8))
	# La Faille aux Disparus : au bout du sentier, là où les éclaireurs ont planté leur échelle.
	var faille := Vector2i(vx - 1, int(H * 0.22) - 5)
	for y in range(faille.y - 2, faille.y + 6):
		for x in range(faille.x - 3, faille.x + 7):
			if dans(x, y):
				_poser(x, y, Sol.TERRE_ARIDE, Zone.FISSURES)
	_occuper(faille.x, faille.y, 4, 2)
	batiments.append(["sprite", faille.x, faille.y, "faille_envers", 4, 2])
	_abords.append(Rect2i(faille.x - 4, faille.y - 4, 12, 11))
	# Trois bornes anciennes, au nord-est où le monde déteint : Tilda veut les relever pour sa carte.
	_bornes = []
	for b: Vector2 in [Vector2(0.7, 0.42), Vector2(0.84, 0.5), Vector2(0.9, 0.34)]:
		var p := Vector2i(int(W * b.x), int(H * b.y))
		_occuper(p.x, p.y, 1, 1)
		batiments.append(["sprite", p.x, p.y - 1, "borne_ancienne", 1, 2])
		_abords.append(Rect2i(p.x - 2, p.y - 2, 5, 5))
		_bornes.append(p)
	# La quatrième, plus au nord, dans les fissures : seul le croquis complété de Tilda la signale.
	_borne4 = Vector2i(int(W * 0.78), int(H * 0.2))
	for y in range(_borne4.y - 2, _borne4.y + 3):
		for x in range(_borne4.x - 2, _borne4.x + 3):
			_poser(x, y, Sol.TERRE_ARIDE, Zone.FISSURES)
	_occuper(_borne4.x, _borne4.y, 1, 1)
	batiments.append(["sprite", _borne4.x, _borne4.y - 1, "borne_ancienne", 1, 2])
	_abords.append(Rect2i(_borne4.x - 2, _borne4.y - 2, 5, 5))
	# Les fissures : de plus en plus serrées vers le nord. Elles bloquent le passage.
	var rf := RandomNumberGenerator.new()
	rf.seed = 777
	for k in 46:
		var fy := int(rf.randf_range(4.0, H * 0.62) * (0.55 if k < 30 else 1.0)) + 2
		var fx := rf.randi_range(4, W - 8)
		var image := "breche_fissure" if rf.randf() < 0.55 else "breche_fissure2"
		var lw := 3 if image == "breche_fissure" else 2
		var libre := true
		for r in _abords:
			if r.intersects(Rect2i(fx - 1, fy - 1, lw + 2, 3)):
				libre = false
		if not libre or absi(fx - vx) < 4:
			continue
		_occuper(fx, fy, lw, 1)
		batiments.append(["sprite", fx, fy, image, lw, 1])
		_abords.append(Rect2i(fx - 1, fy - 1, lw + 2, 3))
	# Le sac des éclaireurs disparus, au bord des fissures, à l'ouest du sentier.
	var sac := Vector2i(int(W * 0.3), int(H * 0.24))
	for y in range(sac.y - 3, sac.y + 4):
		for x in range(sac.x - 3, sac.x + 5):
			if dans(x, y):
				_poser(x, y, Sol.TERRE_ARIDE, Zone.FISSURES)
	_occuper(sac.x, sac.y, 2, 1)
	batiments.append(["sprite", sac.x, sac.y, "breche_sac", 2, 1])
	_abords.append(Rect2i(sac.x - 4, sac.y - 3, 10, 8))
	lieux = {"sac": Vector2i(sac.x, sac.y + 2), "camp": Vector2i(vx, vy + 3), "village": Vector2i(vx, vy + 3), "feu": Vector2i(vx, vy + 2),
		"tour": Vector2i(vx - 11, vy - 5), "capitainerie": Vector2i(vx, vy - 4), "entree": Vector2i(vx, H - 6),
		"terres": Vector2i(int(W * 0.3), int(H * 0.55)), "fissures": Vector2i(vx, int(H * 0.22)), "faille": Vector2i(faille.x + 2, faille.y + 2)}
	for k in _bornes.size():
		lieux["borne%d" % (k + 1)] = _bornes[k] + Vector2i(0, 1)
	lieux["borne4"] = _borne4 + Vector2i(0, 1)
	if bastion:
		lieux["seuil"] = Vector2i(vx, vy - 13)
		lieux["infirmerie"] = Vector2i(vx + 6, vy + 6)
	depart = Vector2(vx * T + 16, (H - 6) * T + 28)


func _chemins() -> void:
	for y in range(vy + 6, H - 3):
		_sentier(vx, y)
		_sentier(vx + 1, y)
	var a := Vector2(vx, vy - 9)
	var b := Vector2(lieux["fissures"])
	var pas := int(a.distance_to(b))
	for k in pas + 1:
		var p := a.lerp(b, float(k) / pas)
		var x := int(p.x + sin(k * 0.2) * 3.0 * minf(1.0, k / 6.0))
		_sentier(x, int(p.y))
		_sentier(x + 1, int(p.y))


func _libre(x: int, y: int) -> bool:
	for r in _abords:
		if r.has_point(Vector2i(x, y)):
			return false
	return true


## Des arbres morts, des ronces défaites, des rochers.
func _decor() -> void:
	for y in range(4, H - 2):
		for x in range(2, W - 2):
			var i := idx(x, y)
			if deco[i] != Deco.RIEN or zone[i] == Zone.CAMP_ECLAIREURS or sol[i] == Sol.CHEMIN or _pres_paroi(x, y) or not _libre(x, y):
				continue
			var r := rng.randf()
			if r < 0.012 and _libre_autour(x, y, 2, 4):
				_occuper(x, y, 1, 1)
				batiments.append(["sprite", x - 1, y, "breche_arbre" if rng.randf() < 0.5 else "breche_arbre2", 3, 1])
				_abords.append(Rect2i(x - 2, y - 2, 5, 5))
			elif r < 0.05:
				deco[i] = Deco.BUISSON_SEC
				arbres.append([Deco.BUISSON_SEC, x, y])
			elif r < 0.058:
				deco[i] = Deco.ROCHER
				arbres.append([Deco.ROCHER, x, y])
