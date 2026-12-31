extends "res://scripts/vol_base.gd"
## Palier 1 du vol de Ressac : « Les falaises », vues du dessus. Ressac avance seul, on se faufile entre les parois.
## Le parcours et ses règles sont dans vol_regles.gd ; les cœurs, la reprise et les panneaux dans vol_base.gd.

const V = preload("res://scripts/vol_regles.gd")
const BASE_Y := 560.0            # où se tient Ressac à l'écran (repère de 1280 × 720)
const AVANT := 250.0             # jusqu'où il peut pousser vers l'avant
const ARRIERE := 80.0
const SAUF := 1.5                # secondes sans danger après un choc
const BATTEMENT := [0, 2, 1, 2]

var parcours
var avance := 0.0
var x := 640.0
var y := 0.0                     # avance de Ressac sur sa place, vers le haut de l'écran

var _vx := 0.0
var _vy := 0.0
var _sauf := 0.0
var _roche: Node2D
var _mer: Sprite2D
var _ressac: Sprite2D
var _ombre: Sprite2D
var _poses: Array = []
var _tex_roche: Texture2D
var _pierres: Array = []         # [pierre, bloc, ombre, tombée]
var _vent: CPUParticles2D


func _decor() -> void:
	_mer = Sprite2D.new()
	_mer.texture = _image("vol_mer")
	_mer.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	_mer.region_enabled = true
	_mer.centered = false
	_mer.position = Vector2(-640, -100)
	_mer.modulate = Color(0.95, 1.12, 1.05)
	_scene.add_child(_mer)
	_tex_roche = _image("vol_falaise")
	for n in 3:
		_poses.append(_image("ressac_vol_%d" % n))
	_ombre = Sprite2D.new()
	_ressac = Sprite2D.new()
	for s in [_ombre, _ressac]:
		s.texture = _poses[0]
		s.scale = Vector2(0.52, 0.52)
	_ombre.modulate = Color(0, 0.02, 0.06, 0.42)
	_ombre.scale *= 0.82
	_vent = CPUParticles2D.new()
	_vent.amount = 26
	_vent.lifetime = 0.7
	_vent.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_vent.emission_rect_extents = Vector2(900, 60)
	_vent.position = Vector2(640, -80)
	_vent.direction = Vector2(0, 1)
	_vent.spread = 0.0
	_vent.gravity = Vector2.ZERO
	_vent.texture = _trait()
	_vent.color = Color(1, 1, 1, 0.22)


func _trait() -> Texture2D:
	var i := Image.create(2, 46, false, Image.FORMAT_RGBA8)
	i.fill(Color.WHITE)
	return ImageTexture.create_from_image(i)


func _placer() -> Array:
	if parcours == null or parcours.doux != doux:
		parcours = V.new(0, doux)
		_batir()
	for q in _pierres:
		_relever(q)
	avance = 0.0
	x = parcours.passage(0.0)
	y = 0.0
	_vx = 0.0
	_vy = 0.0
	_sauf = 0.0
	_ressac.modulate = Color.WHITE
	_ressac.scale = Vector2(0.52, 0.52)
	_ombre.visible = true
	return [parcours.p["nom"], "{haut} {gauche} {bas} {droite} ou les flèches : guider Ressac"]


func progres() -> float:
	return clampf(avance / parcours.longueur(), 0.0, 1.0)


# ------------------------------------------------------------------ Le décor

func _batir() -> void:
	if _roche:
		_roche.queue_free()
	for s in [_ombre, _ressac, _vent]:
		if s.get_parent():
			_scene.remove_child(s)
	_pierres.clear()
	_roche = Node2D.new()
	_scene.add_child(_roche)
	var n: int = parcours.chemin.size()
	var bout := 40
	for i in range(0, n - 1, bout):
		var fin := mini(i + bout, n - 1)
		_paroi(parcours.gauche, i, fin, -1.0)
		_paroi(parcours.droite, i, fin, 1.0)
	var alea := RandomNumberGenerator.new()
	alea.seed = 5
	for o in parcours.ilots:
		var b := _bloc(o[2], alea)
		b.position = Vector2(o[0], -o[1])
		_roche.add_child(b)
	for o in parcours.pierres:
		var ombre := Polygon2D.new()
		ombre.polygon = _rond(o[2], alea, 0.0)
		ombre.color = Color(0, 0.01, 0.04, 0.75)
		ombre.position = Vector2(o[0], -o[1])
		_roche.add_child(ombre)
		var b := _bloc(o[2], alea)
		b.position = ombre.position
		_roche.add_child(b)
		_pierres.append([o, b, ombre, false])
	_scene.add_child(_ombre)
	_scene.add_child(_ressac)
	_scene.add_child(_vent)


## Un tronçon de falaise : l'écume au pied, la paroi sombre, puis le dessus en pleine lumière.
func _paroi(bord: PackedFloat32Array, i0: int, i1: int, cote: float) -> void:
	var pied := PackedVector2Array()
	var crete := PackedVector2Array()
	for i in range(i0, i1 + 1):
		pied.append(Vector2(bord[i], -i * V.PAS))
		crete.append(Vector2(bord[i] + cote * (26.0 + 7.0 * sin(i * 1.7)), -i * V.PAS - 10.0))
	var retour := crete.duplicate()
	retour.reverse()
	var face := Polygon2D.new()
	face.polygon = pied + retour
	face.color = Color("1b2230") if cote < 0.0 else Color("2a3344")
	_roche.add_child(face)
	var dessus := Polygon2D.new()
	var loin := 640.0 + cote * 1500.0
	dessus.polygon = crete + PackedVector2Array([Vector2(loin, -i1 * V.PAS - 10.0), Vector2(loin, -i0 * V.PAS - 10.0)])
	_texturer(dessus)
	_roche.add_child(dessus)
	_ligne(pied, Color(0.85, 0.94, 1.0, 0.55), 4.0)
	_ligne(crete, Color(0.72, 0.76, 0.8, 0.5), 2.0)


func _texturer(d: Polygon2D) -> void:
	d.texture = _tex_roche
	d.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	d.uv = d.polygon


func _ligne(points: PackedVector2Array, couleur: Color, largeur: float) -> void:
	var l := Line2D.new()
	l.points = points
	l.width = largeur
	l.default_color = couleur
	_roche.add_child(l)


func _rond(r: float, alea: RandomNumberGenerator, rugueux := 0.14) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for k in 14:
		pts.append(Vector2.from_angle(k * TAU / 14.0) * r * (1.0 - alea.randf() * rugueux))
	return pts


## Un rocher dans l'eau : l'écume, le flanc, le dessus.
func _bloc(r: float, alea: RandomNumberGenerator) -> Node2D:
	var b := Node2D.new()
	var tour := _rond(r, alea)
	var flanc := Polygon2D.new()
	flanc.polygon = tour
	flanc.color = Color("202838")
	b.add_child(flanc)
	var dessus := Polygon2D.new()
	var pts := PackedVector2Array()
	for q in tour:
		pts.append(q * 0.76 + Vector2(-2, -6))
	dessus.polygon = pts
	_texturer(dessus)
	dessus.texture_offset = Vector2(alea.randf() * 400.0, alea.randf() * 400.0)
	b.add_child(dessus)
	var ecume := Line2D.new()
	ecume.points = tour
	ecume.closed = true
	ecume.width = 4.0
	ecume.default_color = Color(0.85, 0.94, 1.0, 0.6)
	b.add_child(ecume)
	return b


func _relever(q: Array) -> void:
	q[1].visible = false
	q[2].visible = false
	q[3] = false


# ------------------------------------------------------------------ Le vol

func _partir(dt: float) -> void:
	avance += parcours.vitesse(avance) * dt
	y += 420.0 * dt
	x = move_toward(x, parcours.passage(avance + y), V.LATERAL * dt)


func _avancer(dt: float) -> void:
	avance += parcours.vitesse(avance) * dt
	var dir := Vector2.ZERO
	if automate:
		dir.x = clampf((parcours.passage(avance + y + 40.0) - x) / 14.0, -1.0, 1.0)
	else:
		dir = _commande()
	# Il répond vite, avec juste assez d'élan pour qu'on sente son poids.
	_vx = move_toward(_vx, dir.x * V.LATERAL, 3400.0 * dt)
	_vy = move_toward(_vy, dir.y * 280.0, 2200.0 * dt)
	x += _vx * dt
	y = clampf(y + _vy * dt, -ARRIERE, AVANT)
	_sauf = maxf(0.0, _sauf - dt)
	if parcours.touche(x, avance + y, avance):
		if _sauf <= 0.0:
			_sauf = SAUF
			_blesser()
		# Repoussé vers le passage : jamais coincé dans la roche quand la protection s'arrête.
		x = move_toward(x, parcours.passage(avance + y), 620.0 * dt)
		_vx *= 0.9
	if etat == "vol" and avance >= parcours.longueur():
		_arriver("Les falaises sont derrière toi", "Un orage bouche la mer, droit devant.")


func _chute() -> void:
	_ombre.visible = false
	var tw := create_tween()
	tw.set_parallel()
	tw.tween_property(_ressac, "scale", Vector2(0.3, 0.3), 0.8)
	tw.tween_property(_ressac, "modulate", Color(0.4, 0.6, 0.8, 0.0), 0.8)


func _montrer(_delta: float) -> void:
	_cadrer()
	_mer.region_rect = Rect2(0, -fmod(avance * 0.92, 512.0), 2560, 920)
	_roche.position.y = BASE_Y + avance
	var pose: Texture2D = _poses[BATTEMENT[int(Time.get_ticks_msec() / 150.0) % 4]]
	_ressac.texture = pose
	_ombre.texture = pose
	_ressac.position = Vector2(x, BASE_Y - y + sin(Time.get_ticks_msec() / 260.0) * 2.0)
	_ressac.rotation = _vx / V.LATERAL * 0.24
	_ombre.position = _ressac.position + Vector2(34, 52)
	_ombre.rotation = _ressac.rotation
	if etat != "chute":
		_ressac.modulate.a = 0.45 if _sauf > 0.0 and int(_sauf * 12.0) % 2 == 0 else 1.0
	_vent.initial_velocity_min = parcours.vitesse(avance) * 2.6
	_vent.initial_velocity_max = parcours.vitesse(avance) * 3.4
	for q in _pierres:
		_montrer_pierre(q)


## Une pierre : son ombre grandit sur l'eau, elle tombe, puis elle reste plantée dans le chenal.
func _montrer_pierre(q: Array) -> void:
	var devant: float = q[0][1] - avance
	if devant > 700.0 or devant < -260.0:
		if q[1].visible or q[2].visible:
			q[1].visible = false
			q[2].visible = false
		return
	if V.tombee(q[0], avance):
		q[1].visible = true
		q[1].scale = Vector2.ONE
		q[1].modulate.a = 1.0
		q[2].visible = false
		if not q[3]:
			q[3] = true
			_eclabousser(q[1].position, q[0][2])
			Style.jouer("coup", -16.0)
		return
	var k := clampf(1.0 - (devant - V.CHUTE) / 280.0, 0.0, 1.0)
	q[2].visible = k > 0.0
	q[2].scale = Vector2.ONE * lerpf(0.35, 1.0, k)
	q[2].modulate.a = lerpf(0.4, 1.0, k)
	var chute := clampf((k - 0.6) / 0.4, 0.0, 1.0)
	q[1].visible = chute > 0.0
	q[1].scale = Vector2.ONE * lerpf(2.6, 1.0, chute)
	q[1].modulate.a = chute


func _eclabousser(ou: Vector2, r: float) -> void:
	var g := CPUParticles2D.new()
	g.one_shot = true
	g.explosiveness = 1.0
	g.amount = 18
	g.lifetime = 0.5
	g.spread = 180.0
	g.gravity = Vector2.ZERO
	g.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	g.emission_sphere_radius = r
	g.initial_velocity_min = 60.0
	g.initial_velocity_max = 190.0
	g.scale_amount_min = 2.0
	g.scale_amount_max = 6.0
	g.color = Color(0.9, 0.97, 1.0, 0.8)
	g.position = ou
	_roche.add_child(g)
	g.emitting = true
	g.finished.connect(g.queue_free)
