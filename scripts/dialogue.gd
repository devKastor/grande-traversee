extends PanelContainer
## Conversation avec un habitant, écrite à la main dans dialogues/<id>.dialogue
## (voir dialogue_lecteur.gd pour la syntaxe). Les choix modifient l'état des quêtes,
## gardé dans la sauvegarde.
## L'ancienne version jouée par une IA locale (ollama.gd) est hors service : elle répondait
## à n'importe quoi, même en écrivant du code.

signal ferme

const Lecteur = preload("res://scripts/dialogue_lecteur.gd")
const Personnage = preload("res://scripts/personnage.gd")

var pnj: Dictionary
var lecteur
var etape: Dictionary = {}
var titre: Label
var texte: RichTextLabel
var choix: VBoxContainer
var aide: Label
var portrait: SubViewport
var visage


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	offset_top = -260
	offset_left = 24
	offset_right = -24
	offset_bottom = -16
	var rangee := HBoxContainer.new()
	rangee.add_theme_constant_override("separation", 14)
	add_child(rangee)
	# Portrait : la tête de l'habitant, en grand, dans un médaillon doré.
	var medaillon := PanelContainer.new()
	var m := StyleBoxFlat.new()
	m.bg_color = Color("2e2218")
	m.border_color = Color("b8924a")
	m.set_border_width_all(2)
	m.set_corner_radius_all(6)
	m.set_content_margin_all(4)
	medaillon.add_theme_stylebox_override("panel", m)
	medaillon.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	rangee.add_child(medaillon)
	var cont := SubViewportContainer.new()
	cont.stretch = true
	cont.stretch_shrink = 4
	cont.custom_minimum_size = Vector2(128, 128)
	cont.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	medaillon.add_child(cont)
	portrait = SubViewport.new()
	portrait.transparent_bg = true
	portrait.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	cont.add_child(portrait)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rangee.add_child(col)
	titre = Label.new()
	titre.add_theme_font_size_override("font_size", 20)
	titre.add_theme_color_override("font_color", Color("e8c27a"))
	col.add_child(titre)
	texte = RichTextLabel.new()
	texte.bbcode_enabled = true
	texte.fit_content = true
	texte.size_flags_vertical = Control.SIZE_EXPAND_FILL
	texte.add_theme_color_override("default_color", Color("f3e6c4"))
	texte.add_theme_font_size_override("normal_font_size", 18)
	texte.add_theme_font_size_override("bold_font_size", 18)
	col.add_child(texte)
	choix = VBoxContainer.new()
	col.add_child(choix)
	aide = Label.new()
	aide.add_theme_font_size_override("font_size", 13)
	aide.add_theme_color_override("font_color", Color("b8a888"))
	col.add_child(aide)
	visible = false


func ouvrir(p: Dictionary, j: Dictionary, quetes: Dictionary) -> void:
	pnj = p
	titre.text = "%s — %s" % [p["nom"], p["role"]]
	if visage:
		visage.queue_free()
	visage = Personnage.new()
	visage.appliquer(p["apparence"])
	visage.position = Vector2(16, 52)
	portrait.add_child(visage)
	_apparaitre()
	var chemin := "res://dialogues/%s.dialogue" % p["id"]
	lecteur = Lecteur.new(FileAccess.get_file_as_string(chemin) if FileAccess.file_exists(chemin) else "")
	for e in lecteur.erreurs:
		push_warning("%s : %s" % [chemin, e])
	visible = true
	if not lecteur.noeuds.has("debut"):
		_montrer({"type": "ligne", "qui": p["nom"], "texte": p["salut"]})
		lecteur.noeuds["debut"] = []
		return
	_montrer(lecteur.commencer("debut", quetes, {"nom": j["nom"], "classe": j.get("classe_nom", j["classe"]), "creature": j.get("creature", "ta créature")}))


func _apparaitre() -> void:
	pivot_offset = Vector2(size.x / 2, size.y)
	scale = Vector2(0.96, 0.96)
	modulate.a = 0.0
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(self, "scale", Vector2.ONE, 0.18)
	tw.tween_property(self, "modulate:a", 1.0, 0.12)


func _montrer(e: Dictionary) -> void:
	etape = e
	for b in choix.get_children():
		b.queue_free()
	match e["type"]:
		"fin":
			fermer()
		"ligne":
			var couleur := "e8c27a" if e["qui"] == pnj["nom"] else "9fc2e8"
			texte.text = "[b][color=#%s]%s :[/color][/b] %s" % [couleur, e["qui"], Touches.texte(str(e["texte"])).replace("[", "(")]
			aide.text = Touches.texte("Espace, Entrée ou {parler} : continuer · Échap : partir")
		"choix":
			var options: Array = e["options"]
			for i in options.size():
				var b := Button.new()
				b.text = "%d. %s" % [i + 1, options[i]]
				b.alignment = HORIZONTAL_ALIGNMENT_LEFT
				b.add_theme_font_size_override("font_size", 17)
				b.pressed.connect(_montrer_choix.bind(i))
				choix.add_child(b)
			(choix.get_child(0) as Button).grab_focus.call_deferred()
			aide.text = "Chiffre, flèches + Entrée, ou clic : répondre · Échap : partir"


func _montrer_choix(i: int) -> void:
	_montrer(lecteur.choisir(i))


func _input(event: InputEvent) -> void:
	if not visible or not (event is InputEventKey and event.is_pressed() and not event.is_echo()):
		return
	var k: int = event.physical_keycode
	if k == KEY_ESCAPE:
		fermer()
	elif etape.get("type") == "ligne" and (k in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER] or k == Touches.touche("parler")):
		Style.jouer("avance", -12.0)
		_montrer(lecteur.suivant())
	elif etape.get("type") == "choix" and k >= KEY_1 and k < KEY_1 + etape["options"].size():
		Style.jouer("clic", -6.0)
		_montrer_choix(k - KEY_1)
	else:
		return
	get_viewport().set_input_as_handled()


func fermer() -> void:
	if not visible:
		return
	visible = false
	etape = {}
	ferme.emit()
