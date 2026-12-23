extends "res://scripts/ile.gd"
## Azuréa, sixième bloc de l'Illgarde : la cité des Arcanistes, à l'est des Monts. Elle s'étend sur
## la rive ouest d'un lac de mana, d'un bleu qui luit la nuit ; la Tour d'Azur s'y dresse. Au nord,
## les jardins suspendus ; au sud, des ruines plus vieilles que la cité, où les veines du Fil
## affleurent. On arrive par la borne des crêtes, à l'ouest.


var _abords: Array = []   # les abords de la borne et des ruines, laissés libres


func _init() -> void:
	region = "azurea"
	arcane = true
	buisson = "azurea_fleurs"
	# Une herbe bleutée, la pierre blanche des allées, la terre pâle des ruines.
	teintes = {Sol.PRAIRIE: [0.06, 0.85, 1.05], Sol.LANDE: [0.08, 0.6, 1.0], 
		Sol.CHEMIN: [0.0, 0.25, 1.25], Sol.TERRE_ARIDE: [0.0, 0.55, 0.92],
		Sol.EAU: [0.05, 1.25, 1.12], Sol.EAU_PROFONDE: [0.06, 1.3, 1.05]}
	fichiers = {Sol.PAVE: "dalles_azur"}
	couleurs_carte = {Sol.PAVE: Color("e8ecf4"), Sol.CHEMIN: Color("d8d4cc"), Sol.EAU: Color("3fa8e8")}


func _generer(graine: int) -> void:
	super(graine)
	for i in W * H:
		if zone[i] == Zone.AMBIOSSE:
			zone[i] = Zone.AZUREA


## Le lac de mana : une grande ellipse à l'est de la cité, la rive qui ondule.
func _lac(x: int, y: int) -> float:
	return Vector2((x - W * 0.72) / (W * 0.24), (y - H * 0.5) / (H * 0.36)).length() + sin(y * 0.2) * 0.04 + sin(x * 0.13) * 0.04


func _terrain(graine: int) -> void:
	var n1 := FastNoiseLite.new()
	n1.seed = graine + 61
	n1.frequency = 0.03
	n1.fractal_octaves = 3
	var n2 := FastNoiseLite.new()
	n2.seed = graine + 62
	n2.frequency = 0.09
	for y in H:
		for x in W:
			var b := n1.get_noise_2d(x, y)
			var f := n2.get_noise_2d(x, y)
			var s: int = Sol.PRAIRIE
			var z: int = Zone.JARDINS_AZUR
			var l := _lac(x, y)
			if l < 0.86:
				s = Sol.EAU_PROFONDE if l < 0.6 else Sol.EAU
				z = Zone.LAC_MANA
			elif l < 0.95:
				s = Sol.SABLE   # la grève claire du lac
				z = Zone.LAC_MANA
			elif y > H * 0.62 + b * 10.0:
				# Les ruines : une terre pâle, des herbes rases, de vieilles dalles.
				z = Zone.RUINES_FIL
				s = Sol.TERRE_ARIDE if f > 0.3 else Sol.LANDE
			else:
				# Les jardins suspendus : des prairies fleuries, quelques bosquets.
				s = Sol.JUNGLE if b > 0.35 else (Sol.LANDE if f < -0.45 else Sol.PRAIRIE)
			if x < 2 or y < 2 or y >= H - 2:
				s = Sol.ROCHE
			var i := idx(x, y)
			sol[i] = s
			zone[i] = z


## La cité : une place de pierre blanche au bord du lac, la Tour d'Azur au nord, des maisons à
## coupoles bleues et des cristaux qui flottent le long des allées.
func _ambiosse() -> void:
	vx = int(W * 0.34)
	vy = int(H * 0.48)
	cote = vx + 20
	for y in range(vy - 16, vy + 14):
		for x in range(vx - 22, vx + 22):
			var d := Vector2((x - vx) / 21.0, (y - vy) / 13.0).length()
			if dans(x, y) and d < 1.0 and _lac(x, y) >= 0.95:
				_poser(x, y, Sol.PAVE if d < 0.45 else Sol.PRAIRIE, Zone.AMBIOSSE)
	var poses := [
		["azurea_tour", vx - 3, vy - 14, 7, 4],
		["azurea_maison", vx - 17, vy - 7, 4, 3], ["azurea_maison2", vx + 13, vy - 7, 4, 3],
		["azurea_maison2", vx - 19, vy + 2, 4, 3], ["azurea_maison", vx + 14, vy + 2, 4, 3],
		["azurea_maison", vx - 11, vy + 8, 4, 3], ["azurea_maison2", vx + 7, vy + 8, 4, 3],
		["azurea_cristal", vx - 5, vy - 6, 1, 1], ["azurea_cristal", vx + 5, vy - 6, 1, 1],
		["azurea_cristal", vx - 7, vy + 3, 1, 1], ["azurea_cristal", vx + 7, vy + 3, 1, 1],
	]
	for p in poses:
		_occuper(p[1], p[2], p[3], p[4])
		batiments.append(["sprite", p[1], p[2], p[0], p[3], p[4]])
	# La borne des crêtes, à l'ouest : on arrive des Monts par là.
	var borne := Vector2i(4, vy - 2)
	_occuper(borne.x, borne.y, 3, 2)
	batiments.append(["sprite", borne.x, borne.y, "azurea_borne", 3, 2])
	_abords.append(Rect2i(borne.x - 2, borne.y - 5, 12, 13))
	# Les ruines du sud : des arches brisées où le Fil affleure.
	var ruines := [Vector2i(int(W * 0.2), int(H * 0.78)), Vector2i(int(W * 0.34), int(H * 0.86)),
		Vector2i(int(W * 0.48), int(H * 0.8)), Vector2i(int(W * 0.12), int(H * 0.9))]
	for r in ruines:
		_occuper(r.x, r.y, 3, 2)
		batiments.append(["sprite", r.x, r.y, "azurea_ruine", 3, 2])
		_abords.append(Rect2i(r.x - 3, r.y - 4, 9, 9))
	# L'entrée des Voûtes du Fil : une arche entière, au milieu des ruines.
	var voutes := Vector2i(int(W * 0.26), int(H * 0.9))
	_occuper(voutes.x, voutes.y, 4, 2)
	batiments.append(["sprite", voutes.x, voutes.y, "voutes", 4, 2])
	_abords.append(Rect2i(voutes.x - 4, voutes.y - 5, 12, 12))
	lieux = {"voutes": Vector2i(voutes.x + 2, voutes.y + 2), "borne": Vector2i(borne.x + 1, borne.y + 2), "village": Vector2i(vx, vy + 2), "tour": Vector2i(vx, vy - 9),
		"capitainerie": Vector2i(vx, vy - 8), "ruines": ruines[1] + Vector2i(1, 2), "jardins": Vector2i(int(W * 0.3), int(H * 0.15)),
		"lac": Vector2i(vx + 22, vy)}


func _chemins() -> void:
	var traces := [[Vector2(lieux["borne"]) + Vector2(1, 1), Vector2(vx - 21, vy + 1)],
		[Vector2(vx, vy + 12), Vector2(lieux["ruines"]) + Vector2(0, 1)],
		[Vector2(lieux["ruines"]) + Vector2(-1, 1), Vector2(lieux["voutes"]) + Vector2(0, -1)],
		[Vector2(vx - 4, vy - 15), Vector2(lieux["jardins"])]]
	for t in traces:
		var a: Vector2 = t[0]
		var b: Vector2 = t[1]
		var pas := int(a.distance_to(b))
		for k in pas + 1:
			var p := a.lerp(b, float(k) / maxi(1, pas))
			var x := int(p.x + sin(k * 0.2) * 2.0 * minf(1.0, k / 6.0) * minf(1.0, (pas - k) / 6.0))
			_sentier(x, int(p.y))
			_sentier(x + 1, int(p.y))
	# Le parvis des Voûtes, centré sous les marches de l'arche.
	for dy in [-1, 0]:
		_sentier(lieux["voutes"].x - 1, lieux["voutes"].y + dy)
	for b in batiments:
		if not str(b[3]).begins_with("azurea_maison"):
			continue
		var porte := Vector2(b[1] + 2, b[2] + 3)
		for k in 14:
			var c := Vector2(vx, vy + 1).lerp(porte, k / 13.0)
			var i := idx(int(c.x), int(c.y))
			if deco[i] == Deco.RIEN:
				sol[i] = Sol.PAVE


func _libre(x: int, y: int) -> bool:
	for r in _abords:
		if r.has_point(Vector2i(x, y)):
			return false
	return true


## Des bosquets et des buissons fleuris dans les jardins, des rochers et des souches dans les
## ruines ; rien sur la place, la grève et les allées.
func _decor() -> void:
	for y in range(4, H - 2):
		for x in range(2, W - 2):
			var i := idx(x, y)
			if deco[i] != Deco.RIEN or zone[i] == Zone.AMBIOSSE or zone[i] == Zone.LAC_MANA or _pres_paroi(x, y) or not _libre(x, y):
				continue
			var r := rng.randf()
			var dd: int = Deco.RIEN
			match sol[i]:
				Sol.JUNGLE:
					if r < 0.14: dd = Deco.ARBRE_ROND
					elif r < 0.2: dd = Deco.BUISSON_SEC
				Sol.PRAIRIE:
					if r < 0.02: dd = Deco.ARBRE_ROND
					elif r < 0.1: dd = Deco.BUISSON_SEC   # des touffes de fleurs d'azur
				Sol.LANDE, Sol.TERRE_ARIDE:
					if r < 0.03: dd = Deco.ROCHER
					elif r < 0.04: dd = Deco.SAPIN
			if dd == Deco.RIEN:
				continue
			var grand := dd == Deco.ARBRE_ROND or dd == Deco.SAPIN
			if not _libre_autour(x, y, 2 if grand else 1, 5 if grand else 1):
				continue
			deco[i] = Deco.TRONC if grand else dd
			arbres.append([dd, x, y])
