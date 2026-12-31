extends Control
## La carte d'Héréga, telle que la dessinent les cartographes de Sablerive : l'Illgarde découpée en
## blocs (un bloc = une carte du jeu), et La Hurlante au large. Les blocs pas encore ouverts sont
## estompés ; le bloc où se trouve l'aventurier est marqué.

## [région, nom, peuple, centre sur la carte (640 × 400)]
const BLOCS := [
	["hurlante", "La Hurlante", "les Exilés", Vector2(566, 352)],
	["sablerive", "Sablerive", "Marcheurs du désert", Vector2(432, 304)],
	["nefra", "Dunes de Khar-Ashan", "oasis de Néfra", Vector2(408, 214)],
	["orvent", "Steppes d'Orvent", "Centaures", Vector2(272, 206)],
	["elenwe", "Sylve d'Elenwë", "Sylvains", Vector2(124, 226)],
	["khazdur", "Monts Khazdur", "Nains, Guerriers du Nord", Vector2(282, 112)],
	["azurea", "Azuréa", "Arcanistes", Vector2(470, 112)],
	["nordhal", "Guet du Nord", "Guerriers du Nord", Vector2(214, 40)],
	["septmers", "Côte des Sept Mers", "Gens de la Houle", Vector2(528, 176)],
	["marches", "Marches de la Brèche", "les éclaireurs", Vector2(392, 44)],
]
## Le Conclave des Gardiens, là où se touchent les Steppes, les Dunes et Azuréa.
const CONCLAVE := Vector2(372, 150)
const OUVERTS := ["hurlante", "sablerive", "nefra", "orvent", "elenwe", "khazdur", "azurea", "nordhal", "septmers", "marches"]
const ECHELLE := 1.25

signal voyager_vers(region: String)   # testeur : un clic sur une région y emmène
var testeur := false


func _gui_input(e: InputEvent) -> void:
	if not testeur or not (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT):
		return
	var proche := ""
	var d := 60.0
	for b in BLOCS:
		var ecart: float = (b[3] * ECHELLE).distance_to(e.position)
		if ecart < d:
			d = ecart
			proche = b[0]
	if CONCLAVE.distance_to(e.position / ECHELLE) * ECHELLE < d:
		proche = "conclave"
	if proche != "":
		voyager_vers.emit(proche)
		accept_event()


func preparer(region: String) -> void:
	custom_minimum_size = Vector2(640, 400) * ECHELLE
	var fond := TextureRect.new()
	fond.texture = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://assets/decor/carte_herega.png")))
	fond.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	fond.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fond.stretch_mode = TextureRect.STRETCH_SCALE
	fond.size = custom_minimum_size
	add_child(fond)
	# La piste des caravanes, de Sablerive à Néfra.
	var piste := Line2D.new()
	piste.width = 2.0
	piste.default_color = Color(0.42, 0.28, 0.16, 0.8)
	for k in 9:
		var t := k / 8.0
		piste.add_point(BLOCS[1][3].lerp(BLOCS[2][3], t) * ECHELLE + Vector2(70 + sin(t * PI) * 14, 0).lerp(Vector2(64, 0), t))
	add_child(piste)
	# La route de la cogue, de La Hurlante à Sablerive.
	var route := Line2D.new()
	route.width = 2.0
	route.default_color = Color(0.42, 0.28, 0.16, 0.8)
	for k in 13:
		var t := k / 12.0
		route.add_point((BLOCS[0][3].lerp(BLOCS[1][3], t) + Vector2(0, sin(t * PI) * 22)) * ECHELLE)
	add_child(route)
	# Le sentier de la Porte d'Orvent, de Néfra vers les Steppes : en pointillés, un sentier d'herbe et non une route.
	for k in 10:
		var t0 := k / 10.0
		var t1 := t0 + 0.06
		var pointille := Line2D.new()
		pointille.width = 2.0
		pointille.default_color = Color(0.42, 0.28, 0.16, 0.55)
		for t in [t0, t1]:
			pointille.add_point((BLOCS[2][3].lerp(BLOCS[3][3], t) + Vector2(-40, 0).lerp(Vector2(60, 0), t) + Vector2(0, sin(t * PI) * -10)) * ECHELLE)
		add_child(pointille)
	# Le sentier de l'arche des Sylvains, des Steppes vers la Sylve d'Elenwë.
	for k in 8:
		var t0 := k / 8.0
		var pointille := Line2D.new()
		pointille.width = 2.0
		pointille.default_color = Color(0.25, 0.32, 0.16, 0.55)
		for t in [t0, t0 + 0.07]:
			pointille.add_point((BLOCS[3][3].lerp(BLOCS[4][3], t) + Vector2(-40, 0).lerp(Vector2(40, 0), t) + Vector2(0, sin(t * PI) * 8)) * ECHELLE)
		add_child(pointille)
	# La piste du col de Khazdur, des collines du Vent vers les Monts : elle grimpe en lacets.
	for k in 7:
		var t0 := k / 7.0
		var pointille := Line2D.new()
		pointille.width = 2.0
		pointille.default_color = Color(0.36, 0.34, 0.4, 0.6)
		for t in [t0, t0 + 0.08]:
			pointille.add_point((BLOCS[3][3].lerp(BLOCS[5][3], t) + Vector2(-30, -14).lerp(Vector2(-20, 20), t) + Vector2(sin(t * TAU * 1.5) * 8, 0)) * ECHELLE)
		add_child(pointille)
	# La route des crêtes, des Monts vers Azuréa : des pointillés bleus, une route du Fil.
	for k in 8:
		var t0 := k / 8.0
		var pointille := Line2D.new()
		pointille.width = 2.0
		pointille.default_color = Color(0.22, 0.36, 0.62, 0.6)
		for t in [t0, t0 + 0.07]:
			pointille.add_point((BLOCS[5][3].lerp(BLOCS[6][3], t) + Vector2(50, 0).lerp(Vector2(-50, 0), t) + Vector2(0, sin(t * PI) * -12)) * ECHELLE)
		add_child(pointille)
	# La piste du cairn, des Monts vers le Guet du Nord : des pointillés gris, dans la neige.
	for k in 6:
		var t0 := k / 6.0
		var pointille := Line2D.new()
		pointille.width = 2.0
		pointille.default_color = Color(0.36, 0.34, 0.4, 0.6)
		for t in [t0, t0 + 0.09]:
			pointille.add_point((BLOCS[5][3].lerp(BLOCS[7][3], t) + Vector2(-10, -16).lerp(Vector2(10, 18), t)) * ECHELLE)
		add_child(pointille)
	# La route du lac, d'Azuréa vers la côte : des pointillés bleu-vert, vers la mer.
	for k in 6:
		var t0 := k / 6.0
		var pointille := Line2D.new()
		pointille.width = 2.0
		pointille.default_color = Color(0.2, 0.46, 0.5, 0.6)
		for t in [t0, t0 + 0.09]:
			pointille.add_point((BLOCS[6][3].lerp(BLOCS[8][3], t) + Vector2(10, 16).lerp(Vector2(-14, -16), t)) * ECHELLE)
		add_child(pointille)
	for b in BLOCS:
		var ouvert: bool = b[0] in OUVERTS
		var ici: bool = b[0] == region
		var centre: Vector2 = b[3] * ECHELLE
		var nom := _texte(b[1], 17 if b[0] != "hurlante" else 14, Color("3a2412") if ouvert else Color(0.3, 0.2, 0.12, 0.5))
		nom.position = centre - Vector2(110, 18)
		var sous: String = b[2]
		if ici:
			sous = "Tu es ici"
		elif not ouvert:
			sous = {"nefra": "Bientôt, par la caravane", "orvent": "Bientôt, par la Porte d'Orvent",
				"elenwe": "Bientôt, par l'arche des Sylvains", "khazdur": "Bientôt, par le col des collines",
				"azurea": "Bientôt, par la borne des crêtes"}.get(b[0], "Terres à venir")
		var detail := _texte(sous, 12, Color("a01818") if ici else (Color("4a3018") if ouvert else Color(0.3, 0.2, 0.12, 0.45)))
		detail.position = centre + Vector2(-110, 4)
		if ici:
			var point := ColorRect.new()
			point.color = Color("c01818")
			point.size = Vector2(9, 9)
			point.rotation = PI / 4
			point.position = centre + Vector2(0, -26)
			add_child(point)
			var tw := point.create_tween().set_loops()
			tw.tween_property(point, "modulate:a", 0.35, 0.6)
			tw.tween_property(point, "modulate:a", 1.0, 0.6)
	# Le Conclave des Gardiens, au cœur de l'Illgarde : une porte scellée tant qu'il manque des peuples.
	var conclave := CONCLAVE * ECHELLE
	var cercle := Line2D.new()
	cercle.width = 2.0
	cercle.default_color = Color(0.45, 0.22, 0.5, 0.75)
	for k in 25:
		cercle.add_point(conclave + Vector2.from_angle(k * TAU / 24) * 14.0)
	add_child(cercle)
	var verrou := TextureRect.new()
	verrou.texture = Style.icone("verrou")
	verrou.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	verrou.size = Vector2(28, 28)
	verrou.position = conclave - Vector2(14, 14)
	add_child(verrou)
	var nc := _texte("Conclave des Gardiens", 13, Color("4a1e52"))
	nc.position = conclave + Vector2(-110, 14)
	var sc := _texte("Tu es ici" if region == "conclave" else "Scellé : les sceaux de six peuples", 11,
		Color("a01818") if region == "conclave" else Color(0.3, 0.12, 0.33, 0.8))
	verrou.visible = region != "conclave"
	sc.position = conclave + Vector2(-110, 30)
	var titre := _texte("Héréga — l'Illgarde et La Hurlante", 15, Color("3a2412"))
	titre.position = Vector2(custom_minimum_size.x / 2 - 110, 16)


func _texte(t: String, taille: int, couleur: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.size = Vector2(220, 20)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", couleur)
	l.add_theme_color_override("font_outline_color", Color(0.93, 0.86, 0.68, 0.8))
	l.add_theme_constant_override("outline_size", 4)
	add_child(l)
	return l
