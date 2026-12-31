extends "res://scripts/vol_base.gd"
## Palier 2 du vol de Ressac : « Au-dessus de la tempête », vu de côté. Rien n'avance tout seul : on monte,
## de colonne de vent en colonne de vent, avant que l'orage nous rattrape.
## Toute la physique est dans vol_vents_regles.gd ; ici, ce qu'on voit et ce qu'on entend.

const V = preload("res://scripts/vol_vents_regles.gd")
const PLACE := 340.0             # la hauteur de Ressac à l'écran
const BATTEMENT := [1, 0, 2, 0]
const CRETE := 330.0             # où le banc de nuages devient plein, dans son image
const TEINTE := Color(0.95, 1.18, 1.05)

var vol
var _ciel: Sprite2D
var _soleil: Sprite2D
var _monde: Node2D               # tout ce qui défile avec l'altitude
var _vents: Node2D
var _ressac: Sprite2D
var _bancs: Array = []
var _fond_orage: Polygon2D
var _eclat: ColorRect
var _poses: Array = []
var _camera := 0.0
var _sens := 1.0
var _aile := 0.0
var _eclair := PackedVector2Array()
var _eclair_t := 0.0
var _commande_vue := Vector2.ZERO
var _portait := false


func _decor() -> void:
	_ciel = _plein(_image("ciel_orage"))
	_soleil = _plein(_image("ciel_soleil"))
	_monde = Node2D.new()
	_scene.add_child(_monde)
	_vents = Node2D.new()
	_vents.draw.connect(_dessiner_vents)
	_monde.add_child(_vents)
	for n in 4:
		_poses.append(_image("ressac_cote_%d" % n))
	_ressac = Sprite2D.new()
	_monde.add_child(_ressac)
	var tex := _image("nuage_orage")
	for n in 2:
		var b := Sprite2D.new()
		b.texture = tex
		b.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		b.region_enabled = true
		b.centered = false
		b.modulate = [Color(0.42, 0.46, 0.6), Color(0.58, 0.62, 0.78)][n]
		_monde.add_child(b)
		_bancs.append(b)
	_fond_orage = Polygon2D.new()
	_fond_orage.polygon = PackedVector2Array([Vector2(-900, 0), Vector2(2180, 0), Vector2(2180, 1600), Vector2(-900, 1600)])
	_fond_orage.color = Color("171b2b")
	_monde.add_child(_fond_orage)
	_eclat = ColorRect.new()
	_eclat.color = Color(0.85, 0.9, 1.0, 0.0)
	_eclat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_eclat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_eclat)


## Un ciel qui couvre l'écran, même très large.
func _plein(tex: Texture2D) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.position = Vector2(640, 360)
	_scene.add_child(s)
	return s


func _placer() -> Array:
	vol = V.new(doux)
	_camera = 0.0
	_sens = 1.0
	_eclair_t = 0.0
	_portait = false
	_ressac.modulate = TEINTE
	return ["Au-dessus de la tempête", "{haut} battre des ailes   ·   {gauche} {droite} planer   ·   {bas} plonger, puis relâcher\nLes colonnes de vent rendent son souffle à Ressac"]


func progres() -> float:
	return vol.progres()


func _avancer(dt: float) -> void:
	_commande_vue = vol.pilote() if automate else _commande()
	var frappe: float = vol.foudre.get("x", 0.0)
	var fait: String = vol.avancer(dt, _commande_vue)
	if fait in ["eclair", "foudroye"]:
		_frapper(frappe)
	if fait in ["foudroye", "orage"]:
		_blesser()
	if vol.colonne >= 0 and not _portait:
		Style.jouer("survol", -4.0)
	_portait = vol.colonne >= 0
	if fait == "haut" and etat == "vol":
		_arriver("Le soleil, enfin", "L'orage gronde sous toi. Au loin, un banc de brume : le prochain palier n'est pas encore bâti.")


func _partir(dt: float) -> void:
	_commande_vue = Vector2(1, 0)
	_sens = 1.0
	vol.x += 260.0 * dt
	vol.h += 90.0 * dt


func _chute() -> void:
	create_tween().tween_property(_ressac, "modulate:a", 0.0, 0.8)


func _frapper(fx: float) -> void:
	_eclair = PackedVector2Array()
	var haut := _camera + PLACE + 40.0
	for n in 15:
		_eclair.append(Vector2(fx + (randf_range(-26, 26) if n > 0 else 0.0), -haut + n * 58.0))
	_eclair_t = 0.28
	_secousse = maxf(_secousse, 0.45)
	Style.jouer("coup", -9.0)


func _montrer(delta: float) -> void:
	_cadrer()
	if etat == "arrivee":
		_camera = lerpf(_camera, V.HAUT + 60.0, 1.0 - exp(-3.0 * delta))
	else:
		_camera = lerpf(_camera, vol.h, 1.0 - exp(-7.0 * delta))
	var k: float = vol.progres()
	_monde.position.y = PLACE + _camera
	# Les ciels : l'orage glisse lentement, le soleil perce à la fin.
	var large := get_viewport().get_visible_rect().size / _scene.scale
	for s in [_ciel, _soleil]:
		var e := maxf(large.x / s.texture.get_width(), 720.0 / s.texture.get_height()) * 1.25
		s.scale = Vector2(e, e)
	_ciel.position.y = 360.0 + lerpf(-80.0, 80.0, k)
	_soleil.position.y = 330.0
	_soleil.modulate.a = move_toward(_soleil.modulate.a, 1.0 if etat == "arrivee" or (etat == "panneau" and k >= 1.0) else smoothstep(0.93, 1.0, k) * 0.6, delta * 1.6)
	_montrer_ressac(delta)
	var t := Time.get_ticks_msec() / 1000.0
	for n in 2:
		var b: Sprite2D = _bancs[n]
		b.position = Vector2(-900, -vol.orage - CRETE - 34.0 + n * 46.0 + sin(t * 1.3 + n * 2.0) * 6.0)
		b.region_rect = Rect2(fmod(t * (26.0 if n == 0 else -40.0), b.texture.get_width()), 0, 3080, b.texture.get_height())
	_fond_orage.position.y = -vol.orage + 200.0
	_eclair_t = maxf(0.0, _eclair_t - delta)
	_eclat.color.a = maxf(0.0, (_eclair_t - 0.16) / 0.12) * 0.32
	_vents.queue_redraw()


func _montrer_ressac(delta: float) -> void:
	if absf(vol.vx) > 40.0:
		_sens = signf(vol.vx)
	var pose := 0
	var bat: bool = _commande_vue.y > 0.0 and vol.souffle > 0.0 and vol.colonne < 0 and etat != "arrivee"
	if vol.pique:
		pose = 3
	elif bat:
		_aile += delta * 9.0
		pose = BATTEMENT[int(_aile) % 4]
	_ressac.texture = _poses[pose]
	_ressac.scale = Vector2(0.42 * _sens, 0.42)
	# La troisième pose a été dessinée un peu plus haut dans son cadre.
	_ressac.offset = Vector2(0, -40 + (52 if pose == 2 else 0))
	_ressac.position = Vector2(vol.x, -vol.h)
	var pente := clampf(-vol.vh / 620.0, -0.55, 0.95)
	_ressac.rotation = lerp_angle(_ressac.rotation, pente * _sens, 1.0 - exp(-10.0 * delta))
	if etat != "chute":
		_ressac.modulate.a = 0.45 if vol.sauf > 0.0 and int(vol.sauf * 12.0) % 2 == 0 else 1.0


## Les colonnes de vent, les rafales, la foudre et le souffle de Ressac.
func _dessiner_vents() -> void:
	var t: float = vol.temps
	var bas := _camera - 720.0 + PLACE
	var haut := _camera + PLACE + 60.0
	for c in vol.colonnes:
		if c["h1"] < bas or c["h0"] > haut:
			continue
		var f: float = vol.force_colonne(c, t)
		var cx: float = vol.x_colonne(c, t)
		var l: float = c["l"]
		var y0: float = -c["h0"]
		var y1: float = -c["h1"]
		var a := lerpf(0.05, 0.26, f)
		var plein := Color(0.75, 0.95, 1.0, a)
		# Le voile se fond aux deux bouts ; les bords restent lisibles, sans cadre.
		var etages := [[y0, 0.0], [y0 - 110.0, 1.0], [y1 + 110.0, 1.0], [y1, 0.0]]
		for e in 3:
			var ya: float = etages[e][0]
			var yb: float = etages[e + 1][0]
			var ca := Color(plein, a * etages[e][1])
			var cb := Color(plein, a * etages[e + 1][1])
			for s in [-1.0, 1.0]:
				var bord: float = cx + s * l
				_vents.draw_polygon(PackedVector2Array([Vector2(cx, ya), Vector2(bord, ya), Vector2(bord, yb), Vector2(cx, yb)]),
					PackedColorArray([ca, Color(ca, ca.a * 0.45), Color(cb, cb.a * 0.45), cb]))
		if f <= 0.0:
			continue
		var hauteur := y0 - y1
		for n in 34:    # des traits d'air qui montent en ondulant
			var p := fposmod(n * 0.618 + t * 0.62, 1.0)
			var yy := y0 - p * hauteur
			var ou := cx + (fposmod(n * 0.7548, 1.0) * 1.8 - 0.9) * l + sin(t * 2.0 + n) * 6.0
			_vents.draw_line(Vector2(ou, yy), Vector2(ou + sin(t * 3.0 + n) * 5.0, yy - 46.0), Color(0.92, 1.0, 1.0, 0.55 * f * sin(p * PI)), 3.0)
	if not vol.rafale.is_empty():
		var fort: float = clampf((vol.rafale["t"] + 0.8) / 0.8, 0.15, 1.0)
		for n in 26:
			var px := fposmod(n * 197.0 + vol.rafale["sens"] * t * 1500.0, 1700.0) - 210.0
			var py := -_camera - PLACE + fposmod(n * 131.0, 720.0)
			_vents.draw_line(Vector2(px, py), Vector2(px - vol.rafale["sens"] * 130.0, py), Color(1, 1, 1, 0.3 * fort), 2.0)
	var toit := -haut
	if not vol.foudre.is_empty():
		var fx: float = vol.foudre["x"]
		var p2: float = 1.0 - vol.foudre["t"] / V.ANNONCE
		var clignote := 0.75 + 0.25 * sin(t * 40.0)
		var l2 := V.FRAPPE
		var clair := Color(1.0, 0.95, 0.6, lerpf(0.12, 0.42, p2) * clignote)
		_vents.draw_polygon(PackedVector2Array([Vector2(fx - l2, toit), Vector2(fx + l2, toit), Vector2(fx + l2, toit + 800), Vector2(fx - l2, toit + 800)]),
			PackedColorArray([clair, clair, Color(clair, 0.05), Color(clair, 0.05)]))
		for s in [-1.0, 1.0]:
			_vents.draw_line(Vector2(fx + s * l2, toit), Vector2(fx + s * l2, toit + 800), Color(1.0, 0.95, 0.6, 0.35 + 0.4 * p2), 2.0)
		for n in 5:
			_vents.draw_circle(Vector2(fx + (n - 2) * 44.0, toit + 60.0), 44.0 - absf(n - 2) * 8.0, Color(1.0, 0.97, 0.75, 0.32 * p2 * clignote))
	if _eclair_t > 0.0 and _eclair.size() > 1:
		_vents.draw_polyline(_eclair, Color(0.7, 0.8, 1.0, 0.5), 20.0)
		_vents.draw_polyline(_eclair, Color(1, 1, 0.94), 6.0)
	if etat == "vol":    # le souffle, sous Ressac : rouge quand il en reste peu
		var o := Vector2(vol.x - 38.0, -vol.h + 40.0)
		_vents.draw_rect(Rect2(o - Vector2(2, 2), Vector2(80, 11)), Color(0.06, 0.05, 0.05, 0.8))
		_vents.draw_rect(Rect2(o, Vector2(76.0 * vol.souffle, 7)), Color("e0503c") if vol.souffle < 0.25 else Color("9fe8ff"))
