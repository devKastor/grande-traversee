extends CenterContainer
## Menu → Commandes : chaque action et sa touche. Clic sur une touche, puis appui sur la nouvelle ;
## si une autre action l'avait, elles échangent. Échap annule l'attente, puis ferme.

signal ferme

var _boutons: Dictionary = {}    # action -> Button
var _attente := ""               # action qui attend sa nouvelle touche
var _note: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var p := PanelContainer.new()
	add_child(p)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	p.add_child(col)
	var t := Label.new()
	t.text = "Commandes"
	t.add_theme_font_size_override("font_size", 24)
	t.add_theme_color_override("font_color", Style.OR_VIF)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(t)
	var sous := Label.new()
	sous.text = "Clique sur une touche, puis appuie sur celle que tu veux. Les flèches marchent toujours, Échap ouvre toujours le menu."
	sous.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sous.custom_minimum_size = Vector2(440, 0)
	sous.add_theme_font_size_override("font_size", 13)
	sous.add_theme_color_override("font_color", Color("c9b48a"))
	col.add_child(sous)
	var grille := GridContainer.new()
	grille.columns = 2
	grille.add_theme_constant_override("h_separation", 16)
	grille.add_theme_constant_override("v_separation", 4)
	col.add_child(grille)
	var premier: Button = null
	for a in Touches.ACTIONS:
		var n := Label.new()
		n.text = a[1]
		n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grille.add_child(n)
		var b := Button.new()
		b.custom_minimum_size = Vector2(130, 34)
		b.pressed.connect(_attendre.bind(a[0]))
		grille.add_child(b)
		_boutons[a[0]] = b
		if premier == null:
			premier = b
	_note = Label.new()
	_note.add_theme_font_size_override("font_size", 13)
	_note.add_theme_color_override("font_color", Color("e8a05a"))
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.custom_minimum_size = Vector2(440, 0)
	col.add_child(_note)
	var bas := HBoxContainer.new()
	bas.add_theme_constant_override("separation", 8)
	bas.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(bas)
	var defaut := Button.new()
	defaut.text = "Par défaut"
	defaut.custom_minimum_size = Vector2(140, 38)
	defaut.pressed.connect(func():
		Touches.par_defaut()
		_note.text = "Touches d'origine remises."
		_maj())
	bas.add_child(defaut)
	var retour := Button.new()
	retour.text = "Retour"
	retour.custom_minimum_size = Vector2(140, 38)
	retour.icon = Style.icone("fleche_gauche")
	retour.expand_icon = true
	retour.add_theme_constant_override("icon_max_width", 20)
	retour.pressed.connect(_fermer)
	bas.add_child(retour)
	_maj()
	premier.grab_focus.call_deferred()


func _maj() -> void:
	for a in Touches.ACTIONS:
		var b: Button = _boutons[a[0]]
		b.text = "Appuie sur une touche…" if a[0] == _attente else Touches.nom(a[0])
		b.add_theme_color_override("font_color", Style.OR_VIF if a[0] == _attente else Style.PARCHEMIN)


func _attendre(action: String) -> void:
	_attente = action
	_note.text = ""
	_maj()


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.is_pressed() and not event.is_echo()):
		return
	var k: int = event.physical_keycode
	if _attente == "":
		# Hors attente, seules les touches de navigation servent (le monde les ignore tant que ce panneau est ouvert).
		if k == KEY_ESCAPE:
			get_viewport().set_input_as_handled()
			_fermer()
		return
	get_viewport().set_input_as_handled()
	if k == KEY_ESCAPE:
		_attente = ""
		_note.text = ""
	elif k in Touches.RESERVEES:
		_note.text = "Cette touche a déjà un rôle fixe. Choisis-en une autre."
		return
	else:
		var action := _attente
		var echange := Touches.changer(action, k)
		_note.text = ("Échangée avec « %s »." % echange) if echange != "" else ""
		_boutons[action].grab_focus()
		_attente = ""
	Style.jouer("clic", -6.0)
	_maj()


func _fermer() -> void:
	Style.jouer("fermer")
	ferme.emit()
	queue_free()
