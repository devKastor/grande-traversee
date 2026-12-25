extends HBoxContainer
## L'onglet « Équipement » de la fiche : les six emplacements à gauche (pièce portée, bonus,
## Retirer), les pièces dans le paquetage à droite (Porter). Le total des bonus en bas.

signal change

const Equipement = preload("res://scripts/equipement.gd")

var aventurier: Dictionary
var _gauche: VBoxContainer
var _droite: VBoxContainer
var _total: Label


func preparer(p_aventurier: Dictionary) -> void:
	aventurier = p_aventurier
	add_theme_constant_override("separation", 18)
	custom_minimum_size = Vector2(0, 420)
	var g := VBoxContainer.new()
	g.custom_minimum_size = Vector2(380, 0)
	g.add_theme_constant_override("separation", 6)
	add_child(g)
	_titre(g, "Porté")
	_gauche = VBoxContainer.new()
	_gauche.add_theme_constant_override("separation", 6)
	g.add_child(_gauche)
	_total = Label.new()
	_total.add_theme_font_size_override("font_size", 14)
	_total.add_theme_color_override("font_color", Color("8dffb0"))
	_total.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_total.custom_minimum_size = Vector2(370, 0)
	g.add_child(_total)
	var d := VBoxContainer.new()
	d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d.add_theme_constant_override("separation", 6)
	add_child(d)
	_titre(d, "Dans le paquetage")
	var defil := ScrollContainer.new()
	defil.custom_minimum_size = Vector2(300, 360)
	defil.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	d.add_child(defil)
	_droite = VBoxContainer.new()
	_droite.add_theme_constant_override("separation", 6)
	_droite.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	defil.add_child(_droite)


func _titre(ou: Control, t: String) -> void:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", Color("f0cf7f"))
	ou.add_child(l)


func _case(id) -> PanelContainer:
	var c := PanelContainer.new()
	c.custom_minimum_size = Vector2(44, 44)
	c.add_theme_stylebox_override("panel", Style.boite(Color(0, 0, 0, 0.35), Equipement.couleur(id) if id != null else Color("5a4a36"), 2, 6))
	if id != null:
		var t := TextureRect.new()
		t.texture = Style.icone(Equipement.icone(id))
		t.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		c.add_child(t)
	return c


func _maj() -> void:
	for c in _gauche.get_children() + _droite.get_children():
		c.queue_free()
	var porte: Dictionary = aventurier.get("porte", {})
	for e in Equipement.EMPLACEMENTS:
		var id = porte.get(e[0])
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		h.add_child(_case(id))
		var t := VBoxContainer.new()
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.add_theme_constant_override("separation", 0)
		var n := Label.new()
		n.text = "%s : %s" % [e[1], Equipement.nom(aventurier, id) if id != null else "—"]
		n.add_theme_font_size_override("font_size", 15)
		n.add_theme_color_override("font_color", Equipement.couleur(id) if id != null else Color("7a6c56"))
		t.add_child(n)
		if id != null:
			var b := Label.new()
			b.text = Equipement.texte_bonus(id)
			b.add_theme_font_size_override("font_size", 13)
			b.add_theme_color_override("font_color", Color("8dffb0"))
			t.add_child(b)
			h.tooltip_text = Equipement.fiche(aventurier, id)
		h.add_child(t)
		if id != null:
			var r := Button.new()
			r.text = "Retirer"
			r.custom_minimum_size = Vector2(90, 32)
			r.pressed.connect(func():
				Equipement.retirer(aventurier, e[0])
				Style.jouer("fermer", -8.0)
				_maj()
				change.emit())
			h.add_child(r)
		_gauche.add_child(h)
	var total := Equipement.bonus(aventurier)
	if total.is_empty():
		_total.text = "Rien de porté. Le souk, la forge et les ruines ont de quoi t'équiper."
	else:
		var l: Array = []
		for s in total:
			l.append("%s%d %s" % ["+" if int(total[s]) > 0 else "", int(total[s]), Equipement.NOMS_STATS[s]])
		_total.text = "Total : " + ", ".join(l)
	var sac: Array = aventurier.get("equipements", [])
	if sac.is_empty():
		var v := Label.new()
		v.text = "Ton paquetage est vide."
		v.add_theme_color_override("font_color", Color("7a6c56"))
		_droite.add_child(v)
	for id in sac:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 8)
		h.tooltip_text = Equipement.fiche(aventurier, id)
		h.add_child(_case(id))
		var t := VBoxContainer.new()
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.add_theme_constant_override("separation", 0)
		var n := Label.new()
		n.text = Equipement.nom(aventurier, id)
		n.add_theme_font_size_override("font_size", 15)
		n.add_theme_color_override("font_color", Equipement.couleur(id))
		t.add_child(n)
		var b := Label.new()
		var emp_nom := ""
		for e in Equipement.EMPLACEMENTS:
			if e[0] == Equipement.piece(id)[1]:
				emp_nom = e[1]
		b.text = "%s · %s%s" % [emp_nom, Equipement.texte_bonus(id), _ecart(id)]
		b.add_theme_font_size_override("font_size", 12)
		b.add_theme_color_override("font_color", Color("c8b48a"))
		t.add_child(b)
		h.add_child(t)
		var p := Button.new()
		p.text = "Porter"
		p.custom_minimum_size = Vector2(80, 32)
		p.pressed.connect(func():
			Equipement.porter(aventurier, id)
			Style.jouer("ramasser", -6.0)
			_maj()
			change.emit())
		h.add_child(p)
		_droite.add_child(h)


## Ce que la pièce change par rapport à celle qu'on porte au même endroit : « (▲ +3 Attaque) ».
func _ecart(id: String) -> String:
	var porte = aventurier.get("porte", {}).get(Equipement.piece(id)[1])
	if porte == null:
		return "  (rien de porté là)"
	var a := Equipement.stats(id)
	var b := Equipement.stats(porte)
	var l: Array = []
	for st in Equipement.NOMS_STATS:
		var d := int(a.get(st, 0)) - int(b.get(st, 0))
		if d != 0:
			l.append("%s%d %s" % ["+" if d > 0 else "", d, Equipement.NOMS_STATS[st]])
	return "  (pareil)" if l.is_empty() else "  (%s)" % ", ".join(l)
