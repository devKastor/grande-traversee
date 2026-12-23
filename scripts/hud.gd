extends CanvasLayer
## Interface en jeu : carte ronde (coin haut droit) et son bouton de menu, grand plan (M),
## bandeau du lieu, indices et menu d'options. Tout est placé par ancres : suit la taille de la fenêtre.

signal sauvegarder
signal quitter

const DIAMETRE := 196.0
const TUILES_VUES := 56.0

var ile
var carte: TextureRect
var plan: PanelContainer
var point_plan: ColorRect
var bandeau: Label
var indice: Label
var qui: Label
var menu: PanelContainer
var aide: Label
var journal: PanelContainer
var journal_texte: RichTextLabel
var message: Label


func preparer(p_ile, titre: String) -> void:
	ile = p_ile
	var tex := ImageTexture.create_from_image(ile.carte_mini())

	# Carte ronde
	carte = TextureRect.new()
	carte.texture = tex
	carte.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	carte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	carte.stretch_mode = TextureRect.STRETCH_SCALE
	var m := ShaderMaterial.new()
	m.shader = preload("res://scripts/carte_ronde.gdshader")
	m.set_shader_parameter("etendue", Vector2(TUILES_VUES / ile.W, TUILES_VUES / ile.H))
	carte.material = m
	carte.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	carte.offset_left = -DIAMETRE - 14
	carte.offset_right = -14
	carte.offset_top = 14
	carte.offset_bottom = 14 + DIAMETRE
	add_child(carte)
	var moi := ColorRect.new()
	moi.color = Color("e01818")
	moi.size = Vector2(6, 6)
	moi.position = Vector2(DIAMETRE / 2 - 3, DIAMETRE / 2 - 3)
	carte.add_child(moi)

	# Bouton de menu, collé au bas gauche de la carte
	var bouton := Button.new()
	bouton.text = "Menu"
	bouton.tooltip_text = "Menu d'options (Échap)"
	bouton.position = Vector2(-6, DIAMETRE - 30)
	bouton.custom_minimum_size = Vector2(64, 30)
	bouton.pressed.connect(basculer_menu)
	carte.add_child(bouton)
	var bplan := Button.new()
	bplan.text = "Plan"
	bplan.tooltip_text = "Plan de l'île (M)"
	bplan.position = Vector2(DIAMETRE - 58, DIAMETRE - 30)
	bplan.custom_minimum_size = Vector2(64, 30)
	bplan.pressed.connect(basculer_plan)
	carte.add_child(bplan)

	# Grand plan
	plan = _panneau()
	var grand := TextureRect.new()
	grand.texture = tex
	grand.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	grand.custom_minimum_size = Vector2(ile.W, ile.H) * 4
	grand.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	grand.stretch_mode = TextureRect.STRETCH_SCALE
	plan.add_child(grand)
	point_plan = ColorRect.new()
	point_plan.color = Color("e01818")
	point_plan.size = Vector2(8, 8)
	grand.add_child(point_plan)
	plan.visible = false
	add_child(_centre(plan))

	bandeau = _etiquette(26)
	bandeau.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	bandeau.offset_left = -360
	bandeau.offset_right = 360
	bandeau.offset_top = 22
	bandeau.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(bandeau)

	qui = _etiquette(16)
	qui.position = Vector2(16, 12)
	qui.text = titre
	add_child(qui)

	aide = _etiquette(15)
	aide.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	aide.offset_left = 16
	aide.offset_top = -32
	aide.text = "WASD ou flèches : se déplacer · E : parler · J : journal · M : plan · Échap : menu"
	add_child(aide)

	indice = _etiquette(18)
	indice.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	indice.offset_left = -300
	indice.offset_right = 300
	indice.offset_top = -120
	indice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(indice)

	message = _etiquette(18)
	message.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	message.offset_left = -300
	message.offset_right = 300
	message.offset_top = 64
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(message)

	# Menu d'options
	menu = _panneau()
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	menu.add_child(col)
	var t := _etiquette(24)
	t.text = "Menu"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(t)
	for e in [["Reprendre", basculer_menu], ["Sauvegarder", func(): sauvegarder.emit()],
			["Quitter le jeu", func(): quitter.emit()]]:
		var b := Button.new()
		b.text = e[0]
		b.custom_minimum_size = Vector2(240, 42)
		b.pressed.connect(e[1])
		col.add_child(b)
	menu.visible = false
	add_child(_centre(menu))

	journal = _panneau()
	journal.custom_minimum_size = Vector2(560, 360)
	var jc := VBoxContainer.new()
	journal.add_child(jc)
	var jt := _etiquette(24)
	jt.text = "Journal"
	jc.add_child(jt)
	journal_texte = RichTextLabel.new()
	journal_texte.bbcode_enabled = true
	journal_texte.size_flags_vertical = Control.SIZE_EXPAND_FILL
	journal_texte.add_theme_font_size_override("normal_font_size", 17)
	journal_texte.add_theme_font_size_override("bold_font_size", 18)
	journal_texte.add_theme_color_override("default_color", Color("f3e6c4"))
	jc.add_child(journal_texte)
	var jf := _etiquette(13)
	jf.text = "J ou Échap : fermer"
	jc.add_child(jf)
	journal.visible = false
	add_child(_centre(journal))


func _centre(c: Control) -> CenterContainer:
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cc.add_child(c)
	return cc


func _panneau() -> PanelContainer:
	var p := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.1, 0.08, 0.95)
	style.border_color = Color("b8924a")
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(16)
	p.add_theme_stylebox_override("panel", style)
	return p


func _etiquette(taille: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", Color("f3e6c4"))
	l.add_theme_color_override("font_outline_color", Color("2a1d14"))
	l.add_theme_constant_override("outline_size", 6)
	return l


func basculer_menu() -> void:
	menu.visible = not menu.visible
	if menu.visible:
		(menu.get_child(0).get_child(1) as Button).grab_focus()


func basculer_journal(texte: String) -> void:
	journal.visible = not journal.visible
	journal_texte.text = texte


func basculer_plan() -> void:
	plan.visible = not plan.visible


func suivre(pos_px: Vector2) -> void:
	var tuile: Vector2 = pos_px / float(ile.T)
	(carte.material as ShaderMaterial).set_shader_parameter("centre", Vector2(tuile.x / ile.W, tuile.y / ile.H))
	point_plan.position = tuile * 4 - Vector2(4, 4)


func lieu(nom: String) -> void:
	bandeau.text = nom
	bandeau.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(2.5)
	tw.tween_property(bandeau, "modulate:a", 0.0, 1.0)


func dire(texte: String) -> void:
	message.text = texte
	message.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(2.0)
	tw.tween_property(message, "modulate:a", 0.0, 0.8)


func ouvert() -> bool:
	return menu.visible or plan.visible or journal.visible
