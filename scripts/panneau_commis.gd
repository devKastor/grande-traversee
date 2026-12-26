extends CanvasLayer
## Le panneau d'Ewen, le commis du ranch : pour chaque objet, ce que tu lui confies pour le coffre
## (« À porter ») et ce qu'il doit en rapporter (« À rapporter »). En bas : la durée de l'aller-retour, et « Envoyer ».
## Un clic ajoute une pile (99) ou ce qui reste ; clic droit : retire.

signal ferme

const Sac = preload("res://scripts/sac.gd")
const Commis = preload("res://scripts/commis.gd")

var etat: Dictionary
var secondes := 60.0
var aller := {}
var retour := {}
var _liste: VBoxContainer
var _bas: Label
var _envoyer: Button


func ouvrir(p_etat: Dictionary, p_secondes: float) -> void:
	etat = p_etat
	secondes = p_secondes
	layer = 6
	var voile := ColorRect.new()
	voile.color = Color(0, 0, 0, 0.45)
	voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(voile)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(cc)
	var p := PanelContainer.new()
	cc.add_child(p)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	p.add_child(col)
	var titre := Label.new()
	titre.text = "Ewen, commis du ranch"
	titre.add_theme_font_size_override("font_size", 26)
	titre.add_theme_color_override("font_color", Style.OR_VIF)
	col.add_child(titre)
	var sous := Label.new()
	sous.text = "« Dis-moi ce que je porte au coffre, et ce que je t'en rapporte. Plus tu es loin du ranch, plus je mets de temps. »"
	sous.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sous.custom_minimum_size = Vector2(660, 0)
	sous.add_theme_font_size_override("font_size", 14)
	sous.add_theme_color_override("font_color", Color("c9b48a"))
	col.add_child(sous)
	var defile := ScrollContainer.new()
	defile.custom_minimum_size = Vector2(680, 300)
	defile.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(defile)
	_liste = VBoxContainer.new()
	_liste.add_theme_constant_override("separation", 4)
	_liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	defile.add_child(_liste)
	var bas := HBoxContainer.new()
	bas.add_theme_constant_override("separation", 16)
	col.add_child(bas)
	_bas = Label.new()
	_bas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bas.add_theme_font_size_override("font_size", 15)
	bas.add_child(_bas)
	_envoyer = Button.new()
	_envoyer.text = "Envoyer Ewen"
	_envoyer.custom_minimum_size = Vector2(170, 36)
	_envoyer.pressed.connect(_partir)
	bas.add_child(_envoyer)
	var aide := Label.new()
	aide.text = Touches.texte("Clic : une pile de plus · clic droit : une de moins · survol : à quoi sert l'objet · Échap : fermer")
	aide.add_theme_font_size_override("font_size", 13)
	aide.add_theme_color_override("font_color", Color("9a8a6c"))
	col.add_child(aide)
	Style.jouer("ouvrir")
	_maj()


func _maj() -> void:
	for n in _liste.get_children():
		n.queue_free()
	var rien := true
	for o in Sac.OBJETS:
		var q := int(etat.get(o[0], 0))
		var d := int(etat.get("depot_" + o[0], 0))
		if q == 0 and d == 0:
			continue
		rien = false
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		_liste.add_child(h)
		h.tooltip_text = Sac.fiche_objet(o[0])    # ce que c'est et à quoi ça sert, au survol de la ligne
		h.mouse_filter = Control.MOUSE_FILTER_PASS
		var ic := TextureRect.new()
		ic.texture = Style.icone(o[2])
		ic.custom_minimum_size = Vector2(28, 28)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		h.add_child(ic)
		var n := Label.new()
		n.text = o[1]
		n.custom_minimum_size = Vector2(190, 0)
		if preload("res://scripts/rarete.gd").degre(o[0]) > 0:    # la couleur de sa rareté
			n.add_theme_color_override("font_color", preload("res://scripts/rarete.gd").couleur(o[0]))
		h.add_child(n)
		var c := Label.new()
		c.text = "sac %d · coffre %d" % [q, d]
		c.custom_minimum_size = Vector2(130, 0)
		c.add_theme_color_override("font_color", Color("c9b48a"))
		h.add_child(c)
		h.add_child(_choix("À porter", aller, o[0], q, "Ewen l'emporte au coffre du ranch."))
		h.add_child(_choix("À rapporter", retour, o[0], d, "Ewen le prend au coffre et te le rapporte (autant que ton sac en tient à son retour)."))
	if rien:
		var v := Label.new()
		v.text = "Ton sac et le coffre du ranch sont vides : Ewen n'a rien à porter."
		v.add_theme_color_override("font_color", Color("9a8a6c"))
		_liste.add_child(v)
	var charge := 0
	for k in aller:
		charge += int(aller[k])
	for k in retour:
		charge += int(retour[k])
	_bas.text = "Aller-retour : %s%s" % [Commis.temps(secondes), "" if charge == 0 else " · %d objet%s confiés" % [charge, "s" if charge > 1 else ""]]
	_envoyer.disabled = charge == 0


## Un bouton « À porter : n » : clic gauche, une pile de plus ; clic droit, une de moins.
func _choix(txt: String, panier: Dictionary, cle: String, dispo: int, note: String) -> Button:
	var b := Button.new()
	var n := int(panier.get(cle, 0))
	b.text = "%s : %d" % [txt, n] if n > 0 else txt
	b.custom_minimum_size = Vector2(140, 30)
	b.disabled = dispo == 0
	b.tooltip_text = note
	b.toggle_mode = false
	if n > 0:
		b.add_theme_color_override("font_color", Color("8dffb0"))
	b.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed:
			var v := int(panier.get(cle, 0))
			if e.button_index == MOUSE_BUTTON_LEFT:
				v = mini(dispo, v + Sac.PAR_PLACE)
			elif e.button_index == MOUSE_BUTTON_RIGHT:
				v = maxi(0, v - Sac.PAR_PLACE)
			else:
				return
			if v > 0:
				panier[cle] = v
			else:
				panier.erase(cle)
			Style.jouer("clic", -8.0)
			_maj.call_deferred())
	return b


func _partir() -> void:
	Commis.envoyer(etat, aller, retour, secondes)
	Style.jouer("ramasser", -4.0)
	ferme.emit()
	queue_free()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.is_echo() and event.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		Style.jouer("fermer")
		ferme.emit()
		queue_free()
