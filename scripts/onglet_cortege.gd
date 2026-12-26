extends VBoxContainer
## L'onglet « Cortège » de la fiche (touche C) : combien de créatures marchent avec l'aventurier, en quelle
## forme, de quel côté, à quel espace et à quelle taille ; un aperçu vu de haut montre le résultat tout de suite.
const Cortege = preload("res://scripts/cortege.gd")
const Creature = preload("res://scripts/creature.gd")

var quetes: Dictionary = {}
var equipe: Array = []
var fiches: Dictionary = {}
var _apercu: Control


func _maj() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	add_theme_constant_override("separation", 10)
	var t := Label.new()
	t.text = "Choisis qui t'accompagne sur la carte et comment. Les autres restent dans l'équipe : elles se battent toujours."
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size = Vector2(700, 0)
	t.add_theme_font_size_override("font_size", 13)
	t.add_theme_color_override("font_color", Color("c8b48a"))
	add_child(t)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 18)
	add_child(h)
	var reglages := VBoxContainer.new()
	reglages.add_theme_constant_override("separation", 8)
	reglages.custom_minimum_size = Vector2(400, 0)
	h.add_child(reglages)
	var n := mini(equipe.size(), 6)
	var nombres: Array = [["Aucune", 0]]
	for k in range(1, n + 1):
		nombres.append([str(k), k])
	_ligne(reglages, "À tes côtés", "cortege_nombre", nombres)
	var formes: Array = []
	for f in Cortege.FORMES:
		formes.append([Cortege.FORMES[f][0], f])
	_ligne(reglages, "Forme", "cortege_forme", formes, 3)
	var cotes: Array = []
	for c in Cortege.COTES:
		cotes.append([Cortege.COTES[c], c])
	_ligne(reglages, "Côté", "cortege_cote", cotes)
	_ligne(reglages, "Espace", "cortege_espace", Cortege.ESPACES.map(func(e): return [e[0], Cortege.ESPACES.find(e)]))
	_ligne(reglages, "Taille", "cortege_taille", Cortege.TAILLES.map(func(e): return [e[0], Cortege.TAILLES.find(e)]))
	var aide := Label.new()
	var forme := str(Cortege.reglage(quetes, "cortege_forme"))
	aide.text = Cortege.FORMES[forme][1]
	aide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aide.custom_minimum_size = Vector2(400, 0)
	aide.add_theme_font_size_override("font_size", 13)
	aide.add_theme_color_override("font_color", Color("e8dcc0"))
	reglages.add_child(aide)
	if forme in ["flancs", "cercle"]:
		aide.text += " (Le côté ne change rien à cette forme.)"
	var cadre := PanelContainer.new()
	h.add_child(cadre)
	_apercu = Control.new()
	_apercu.custom_minimum_size = Vector2(260, 280)
	_apercu.draw.connect(_dessiner)
	cadre.add_child(_apercu)


## Une rangée de boutons à bascule : le choix courant est enfoncé, un clic l'enregistre et refait l'onglet.
func _ligne(parent: Control, titre: String, cle: String, choix: Array, par_ligne := 7) -> void:
	var l := Label.new()
	l.text = titre
	l.add_theme_font_size_override("font_size", 15)
	l.add_theme_color_override("font_color", Color("f0cf7f"))
	parent.add_child(l)
	var g := GridContainer.new()
	g.columns = mini(par_ligne, choix.size())
	g.add_theme_constant_override("h_separation", 6)
	g.add_theme_constant_override("v_separation", 6)
	parent.add_child(g)
	var groupe := ButtonGroup.new()
	var actuel = Cortege.reglage(quetes, cle)    # le nombre : jamais plus que l'équipe n'en compte
	for c in choix:
		var b := Button.new()
		b.text = str(c[0])
		b.toggle_mode = true
		b.button_group = groupe
		b.custom_minimum_size = Vector2(52 if cle == "cortege_nombre" else 120, 32)
		var choisi: bool = str(c[1]) == str(actuel)
		if cle == "cortege_nombre":
			choisi = int(c[1]) == mini(int(actuel), equipe.size())
		b.set_pressed_no_signal(choisi)
		b.add_theme_color_override("font_color", Color("a8987a"))    # le choix courant ressort, les autres s'effacent
		b.add_theme_color_override("font_pressed_color", Color("ffe08a"))
		b.add_theme_color_override("font_hover_pressed_color", Color("ffe08a"))
		b.pressed.connect(func():
			quetes[cle] = c[1]
			_maj())
		g.add_child(b)


## L'aperçu vu de haut : l'aventurier au centre, qui marche vers le haut, et ses créatures à leur place.
func _dessiner() -> void:
	var c := _apercu.size / 2.0
	var nb := Cortege.nombre(quetes, mini(equipe.size(), 6))
	var red := Cortege.taille(quetes)
	var e := 0.8    # l'aperçu, un peu plus petit que la carte
	var pas := 0.0
	var gens: Array = []
	for k in nb:
		var f: Dictionary = fiches.get(equipe[k]["id"], {})
		if f.is_empty():
			continue
		gens.append(f)
		pas = maxf(pas, maxf(f["cadre"][0], f["cadre"][1]) * float(f["echelle"]) * 0.8 * red)
	_apercu.draw_rect(Rect2(Vector2.ZERO, _apercu.size), Color(0.22, 0.3, 0.18, 0.6))
	_apercu.draw_line(c + Vector2(0, 20), c + Vector2(0, -110), Color(0.9, 0.8, 0.5, 0.25), 3.0)    # le sens de la marche
	_apercu.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -122), c + Vector2(-8, -108), c + Vector2(8, -108)]), Color(0.9, 0.8, 0.5, 0.5))
	var forme := str(Cortege.reglage(quetes, "cortege_forme"))
	var pas_e := (pas + 6.0) * Cortege.espace(quetes)
	var poses := Cortege.places(forme, str(Cortege.reglage(quetes, "cortege_cote")), gens.size(), pas_e, Vector2.UP, 18.0)
	if poses.is_empty():    # la file indienne : dans les pas, derrière
		var recul := 18.0
		for f in gens:
			var t: float = maxf(f["cadre"][0], f["cadre"][1]) * float(f["echelle"]) * 0.8 * red
			recul += t / 2.0 * Cortege.espace(quetes)
			poses.append(Vector2(0, recul))
			recul += (t / 2.0 + 4.0) * Cortege.espace(quetes)
	for k in gens.size():
		var f: Dictionary = gens[k]
		var cote := maxf(f["cadre"][0], f["cadre"][1]) * float(f["echelle"]) * 0.9 * red * e
		var tex: Texture2D = Creature.peinture(str(f["id"]), cote)
		var p: Vector2 = c + poses[k] * e
		if tex:
			var r := tex.get_size()
			var s := cote / maxf(r.x, r.y)
			_apercu.draw_texture_rect(tex, Rect2(p - r * s / 2.0, r * s), false)
		else:
			_apercu.draw_circle(p, cote / 2.0, Color("c8b48a"))
	_apercu.draw_circle(c, 11.0, Color("1a120b"))
	_apercu.draw_circle(c, 9.0, Color("f0cf7f"))    # l'aventurier
	if nb == 0:
		_apercu.draw_string(ThemeDB.fallback_font, Vector2(20, _apercu.size.y - 16), "Tu voyages seul.", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("e8dcc0"))
