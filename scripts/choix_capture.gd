extends CanvasLayer
## Une créature apprivoisée alors que l'équipe est pleine : la garder avec soi (et choisir qui part
## au ranch) ou l'envoyer directement au ranch. Les créatures savent où est le ranch.
## Émet « choisi » avec l'index de l'équipier qui part au ranch, ou -1 : la nouvelle va au ranch.

signal choisi(index: int)

const PanneauBestiaire = preload("res://scripts/panneau_bestiaire.gd")

var _col: VBoxContainer
var _boutons: HBoxContainer
var _note: Label


func ouvrir(nouvelle: Dictionary, fiche: Dictionary, equipe: Array, fiches: Dictionary) -> void:
	layer = 7
	var voile := ColorRect.new()
	voile.color = Color(0, 0, 0, 0.45)
	voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(voile)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(cc)
	var p := PanelContainer.new()
	cc.add_child(p)
	_col = VBoxContainer.new()
	_col.add_theme_constant_override("separation", 12)
	_col.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(_col)
	var tete := HBoxContainer.new()
	tete.add_theme_constant_override("separation", 14)
	_col.add_child(tete)
	tete.add_child(_vignette(fiche, nouvelle))
	var t := VBoxContainer.new()
	t.alignment = BoxContainer.ALIGNMENT_CENTER
	tete.add_child(t)
	var titre := Label.new()
	titre.text = "Tu as apprivoisé %s !" % fiche["nom"]
	titre.add_theme_font_size_override("font_size", 26)
	titre.add_theme_color_override("font_color", Style.OR_VIF)
	t.add_child(titre)
	_note = Label.new()
	_note.text = "Ton équipe est complète. L'inclure dans l'équipe ?"
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.custom_minimum_size = Vector2(460, 0)
	_note.add_theme_font_size_override("font_size", 15)
	_note.add_theme_color_override("font_color", Color("c9b48a"))
	t.add_child(_note)
	_boutons = HBoxContainer.new()
	_boutons.add_theme_constant_override("separation", 10)
	_boutons.alignment = BoxContainer.ALIGNMENT_CENTER
	_col.add_child(_boutons)
	var oui := _bouton("Oui, la garder avec moi", func(): _choisir_qui(equipe, fiches))
	_bouton("Non, l'envoyer au ranch", func(): _fini(-1))
	oui.grab_focus.call_deferred()
	Style.jouer("ouvrir")


## « Oui » : les six équipiers, un clic envoie celui-là au ranch.
func _choisir_qui(equipe: Array, fiches: Dictionary) -> void:
	for b in _boutons.get_children():
		b.queue_free()
	_note.text = "Qui part au ranch pour lui laisser la place ?"
	var grille := GridContainer.new()
	grille.columns = 3
	grille.add_theme_constant_override("h_separation", 8)
	grille.add_theme_constant_override("v_separation", 8)
	_col.add_child(grille)
	var premier: Button = null
	for i in equipe.size():
		var e: Dictionary = equipe[i]
		var f: Dictionary = fiches.get(e["id"], {})
		var b := Button.new()
		b.custom_minimum_size = Vector2(190, 64)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text = "%s  niv. %d" % [f.get("nom", e["id"]), int(e.get("niveau", 1))]
		b.add_theme_font_size_override("font_size", 14)
		b.add_theme_constant_override("h_separation", 0)
		for etat_b in ["normal", "hover", "pressed", "focus"]:
			var sb = b.get_theme_stylebox(etat_b).duplicate()
			sb.content_margin_left = 60    # la place de la vignette, devant le nom
			b.add_theme_stylebox_override(etat_b, sb)
		if not f.is_empty():
			var face: TextureRect = PanneauBestiaire.visage(f, true)
			face.size = Vector2(46, 46)
			face.position = Vector2(8, 9)
			b.add_child(face)
		b.pressed.connect(_fini.bind(i))
		grille.add_child(b)
		if premier == null:
			premier = b
	var retour := Button.new()
	retour.text = "Finalement, l'envoyer au ranch"
	retour.pressed.connect(_fini.bind(-1))
	_col.add_child(retour)
	if premier:
		premier.grab_focus.call_deferred()


func _vignette(f: Dictionary, _e: Dictionary) -> Control:
	var cadre := Control.new()
	cadre.custom_minimum_size = Vector2(64, 64)
	cadre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if f.is_empty():
		return cadre
	var face: TextureRect = PanneauBestiaire.visage(f, true)
	face.size = Vector2(44, 44) if cadre.custom_minimum_size.x < 60 else face.size
	cadre.add_child(face)
	cadre.resized.connect(func(): face.size = cadre.size; face.position = Vector2.ZERO)
	return cadre


func _bouton(texte: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = texte
	b.custom_minimum_size = Vector2(230, 42)
	b.pressed.connect(action)
	_boutons.add_child(b)
	return b


func _fini(index: int) -> void:
	choisi.emit(index)
	queue_free()
