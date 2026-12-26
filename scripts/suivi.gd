extends PanelContainer
## Suivi de quête, sous la carte ronde : la quête suivie, son objectif, une flèche vers le but
## (ou vers la personne à qui la rendre), la distance, et un bouton pour y aller seul.

signal aller_demande
signal journal_demande    # un clic sur le bandeau (hors du bouton) ouvre toutes les quêtes

const DIRECTIONS := ["à l'est", "au sud-est", "au sud", "au sud-ouest", "à l'ouest", "au nord-ouest", "au nord", "au nord-est"]

var titre: Label
var but: Label
var fleche: TextureRect
var distance: Label
var bouton: Button
var aide: Label


func _ready() -> void:
	var s := Style.boite(Color(0.09, 0.06, 0.04, 0.82), Color("7a5a32"), 2, 6)
	s.set_content_margin_all(10)
	add_theme_stylebox_override("panel", s)
	custom_minimum_size = Vector2(250, 0)
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	tooltip_text = "Clic : toutes tes quêtes"
	gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			journal_demande.emit()
			accept_event())
	mouse_entered.connect(func(): modulate = Color(1.12, 1.08, 1.0))
	mouse_exited.connect(func(): modulate = Color.WHITE)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 4)
	add_child(col)
	var entete := HBoxContainer.new()
	col.add_child(entete)
	var ic := TextureRect.new()
	ic.texture = Style.icone("quete")
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.custom_minimum_size = Vector2(18, 18)
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	entete.add_child(ic)
	titre = Label.new()
	titre.add_theme_font_size_override("font_size", 15)
	titre.add_theme_color_override("font_color", Style.OR_VIF)
	titre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	titre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	entete.add_child(titre)
	but = Label.new()
	but.add_theme_font_size_override("font_size", 13)
	but.add_theme_color_override("font_color", Style.PARCHEMIN)
	but.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	but.custom_minimum_size = Vector2(230, 0)
	col.add_child(but)
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 6)
	col.add_child(ligne)
	var porte_fleche := Control.new()
	porte_fleche.custom_minimum_size = Vector2(24, 24)
	ligne.add_child(porte_fleche)
	fleche = TextureRect.new()
	fleche.texture = Style.icone("fleche_droite")
	fleche.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fleche.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	fleche.size = Vector2(22, 22)
	fleche.position = Vector2(1, 1)
	fleche.pivot_offset = Vector2(11, 11)
	porte_fleche.add_child(fleche)
	distance = Label.new()
	distance.add_theme_font_size_override("font_size", 13)
	distance.add_theme_color_override("font_color", Color("c9b48a"))
	distance.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	distance.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART    # « Pas d'objectif à viser ici. » passe à la ligne au lieu d'élargir le bandeau
	distance.custom_minimum_size = Vector2(90, 0)
	ligne.add_child(distance)
	bouton = Button.new()
	bouton.text = Touches.texte("Y aller ({aller})")
	bouton.add_theme_font_size_override("font_size", 13)
	bouton.focus_mode = Control.FOCUS_NONE
	bouton.pressed.connect(func(): aller_demande.emit())
	ligne.add_child(bouton)
	aide = Label.new()
	aide.text = Touches.texte("{quete} : changer de quête")
	aide.add_theme_font_size_override("font_size", 11)
	aide.add_theme_color_override("font_color", Color("9a8a6c"))
	aide.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	aide.custom_minimum_size = Vector2(230, 0)
	col.add_child(aide)


## d : cible moins position de l'aventurier, en pixels ; auto : la marche automatique est en cours.
## conseil : sans cible ici, ce qu'il faut faire en attendant (la nuit, quitter les rues…).
func montrer(p_titre: String, p_but: String, d: Vector2, auto: bool, plusieurs: bool, ailleurs := "", conseil := "") -> void:
	visible = true
	titre.text = p_titre
	but.text = p_but
	aide.text = Touches.texte("{quete} : changer · clic : toutes les quêtes" if plusieurs else "Clic : toutes les quêtes")
	if d == Vector2.INF:    # rien à viser ici : la quête se poursuit ailleurs, ou plus tard
		fleche.visible = false
		distance.text = ("À faire à %s." % ailleurs) if ailleurs != "" else (conseil if conseil != "" else "Pas d'objectif à viser ici.")
		bouton.text = Touches.texte("Y aller ({aller})")
		bouton.disabled = true
		return
	var pas := int(d.length() / 32.0)
	fleche.rotation = d.angle()
	fleche.visible = pas > 1
	if pas <= 1:
		distance.text = "Tu y es."
	else:
		var secteur := int(round(d.angle() / (PI / 4.0))) % 8
		if secteur < 0:
			secteur += 8
		distance.text = "%d pas, %s" % [pas, DIRECTIONS[secteur]]
	bouton.text = Touches.texte("Arrêter ({aller})" if auto else "Y aller ({aller})")
	bouton.disabled = pas <= 1 and not auto
	aide.text = Touches.texte("{quete} : changer · clic : toutes les quêtes" if plusieurs else "Clic : toutes les quêtes")
