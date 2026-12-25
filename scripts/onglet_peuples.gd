extends VBoxContainer
## L'onglet « Peuples » de la fiche : la réputation auprès de chaque peuple, et l'allié qu'elle donne.
const Peuples = preload("res://scripts/peuples.gd")

var quetes: Dictionary = {}


func _maj() -> void:
	for c in get_children():
		c.queue_free()
	add_theme_constant_override("separation", 6)
	var t := Label.new()
	t.text = "Sers un peuple (ses commandes, les quêtes de ses maîtres, ses bêtes d'exception) : à « allié », un champion vient à ton appel une fois par combat."
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size = Vector2(700, 0)
	t.add_theme_font_size_override("font_size", 13)
	t.add_theme_color_override("font_color", Color("c8b48a"))
	add_child(t)
	for p in Peuples.PEUPLES:
		var d: Array = Peuples.PEUPLES[p]
		var r := Peuples.rep(quetes, p)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		var n := Label.new()
		n.text = d[0]
		n.custom_minimum_size = Vector2(250, 0)
		n.add_theme_font_size_override("font_size", 15)
		h.add_child(n)
		var b := ProgressBar.new()
		b.max_value = 100
		b.value = r
		b.show_percentage = false
		b.custom_minimum_size = Vector2(170, 14)
		b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(b)
		var g := Label.new()
		g.text = Peuples.degre(r)
		g.custom_minimum_size = Vector2(110, 0)
		g.add_theme_font_size_override("font_size", 14)
		g.add_theme_color_override("font_color", Color("8dffb0") if r >= Peuples.ALLIE else Color("e8dcc0"))
		h.add_child(g)
		var a := Label.new()
		a.text = ("%s vient à ton appel" if r >= Peuples.ALLIE else "allié : %s") % d[1]
		a.add_theme_font_size_override("font_size", 13)
		a.add_theme_color_override("font_color", Color("f0cf7f") if r >= Peuples.ALLIE else Color("7a6c56"))
		a.tooltip_text = "%s, %s : %s." % [d[1], d[2], "frappe l'adversaire" if d[3] == "frappe" else "soigne l'équipe"]
		a.mouse_filter = Control.MOUSE_FILTER_PASS
		h.add_child(a)
		add_child(h)
