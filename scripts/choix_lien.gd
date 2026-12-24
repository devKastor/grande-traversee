extends CanvasLayer
## L'écran du lien fort : on parcourt les familles, on lit leur avantage, puis on confirme.

signal choisi(id: String)

const Liens = preload("res://scripts/liens.gd")

var fiches: Dictionary = {}   # créatures connues, pour montrer un visage de chaque famille
var actuel := ""
var _selection := ""
var _detail: RichTextLabel
var _confirmer: Button


func ouvrir(p_fiches: Dictionary, p_actuel: String) -> void:
	fiches = p_fiches
	actuel = p_actuel
	layer = 6
	var voile := ColorRect.new()
	voile.color = Color(0, 0, 0, 0.6)
	voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(voile)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(cc)
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(900, 0)
	cc.add_child(p)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	p.add_child(col)
	var titre := Label.new()
	titre.text = "Quelle famille t'appelle ?"
	titre.add_theme_font_size_override("font_size", 28)
	titre.add_theme_color_override("font_color", Color("f0cf7f"))
	titre.add_theme_color_override("font_outline_color", Color("1a120b"))
	titre.add_theme_constant_override("outline_size", 6)
	col.add_child(titre)
	var sous := Label.new()
	sous.text = "Ton lien fort t'aide à apprivoiser cette famille (+15 %) et t'offre un avantage propre. Il pourra changer, par une quête."
	sous.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sous.add_theme_color_override("font_color", Color("c9b48a"))
	col.add_child(sous)
	var grille := GridContainer.new()
	grille.columns = 4
	grille.add_theme_constant_override("h_separation", 10)
	grille.add_theme_constant_override("v_separation", 10)
	col.add_child(grille)
	var premier: Button = null
	for l in Liens.LIENS:
		var b := Button.new()
		b.text = l["nom"] + ("  (actuel)" if l["id"] == actuel else "")
		b.custom_minimum_size = Vector2(205, 64)
		b.icon = _visage(l["id"])
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 40)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.toggle_mode = true
		b.pressed.connect(_choisir.bind(l, b, grille))
		b.focus_entered.connect(_choisir.bind(l, b, grille))
		grille.add_child(b)
		if premier == null:
			premier = b
	_detail = RichTextLabel.new()
	_detail.bbcode_enabled = true
	_detail.fit_content = true
	_detail.custom_minimum_size = Vector2(0, 70)
	_detail.add_theme_font_size_override("normal_font_size", 18)
	_detail.add_theme_font_size_override("bold_font_size", 18)
	_detail.add_theme_color_override("default_color", Color("f3e6c4"))
	col.add_child(_detail)
	_confirmer = Button.new()
	_confirmer.text = "Choisir ce lien"
	_confirmer.icon = Style.icone("quete")
	_confirmer.custom_minimum_size = Vector2(300, 48)
	_confirmer.size_flags_horizontal = Control.SIZE_SHRINK_END
	_confirmer.disabled = true
	_confirmer.pressed.connect(func():
		Style.jouer("quete", -4.0)
		choisi.emit(_selection)
		queue_free())
	col.add_child(_confirmer)
	Style.jouer("ouvrir")
	premier.grab_focus.call_deferred()


func _choisir(l: Dictionary, b: Button, grille: GridContainer) -> void:
	for autre in grille.get_children():
		autre.button_pressed = autre == b
	_selection = l["id"]
	_detail.text = "[b][color=#f0cf7f]%s[/color][/b] — %s" % [l["nom"], l["avantage"]]
	_confirmer.disabled = l["id"] == actuel
	_confirmer.text = "C'est déjà ton lien" if l["id"] == actuel else "Choisir le lien des %s" % l["nom"]


## Le visage d'une créature de la famille : une image de face tirée de sa planche.
func _visage(famille: String) -> Texture2D:
	for f in fiches.values():
		if f["famille"] == famille:
			var peint: Texture2D = preload("res://scripts/bete_hd.gd").portrait(str(f["id"]))
			if peint:
				return peint
			var img := Image.load_from_file(ProjectSettings.globalize_path("res://assets/creatures/%s.png" % f["image"]))
			var c: Array = f["cadre"]
			var a := AtlasTexture.new()
			a.atlas = ImageTexture.create_from_image(img)
			a.region = Rect2(c[0], c[1] * 2, c[0], c[1])
			return a
	return Style.icone("dragon" if famille == "Dragons" else "lieu")
