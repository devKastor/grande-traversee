extends CanvasLayer
## Ce que partagent les paliers du vol de Ressac (la traversée vers le Nordhal, plan de l'acte II) :
## les cœurs, la reprise, le palier plus doux après trois échecs, la barre de route, la pause et les panneaux.
## Chaque palier est son propre jeu : vol.gd (1, les falaises), vol_vents.gd (2, au-dessus de la tempête).

signal fini(resultat: String)    # « arrive » (le palier est franchi) ou « quitte »

const COEURS := 3
const TICK := 1.0 / 120.0

var palier := 0
var suite := false               # un autre palier est bâti après celui-ci : on y passe sans panneau
var doux := false
var automate := false            # pour les vérifications : Ressac vole tout seul
var coeurs := COEURS
var echecs := 0
var chocs := 0
var etat := "vol"                # vol, chute, arrivee, panneau
var temps := 0.0

var _reste := 0.0
var _secousse := 0.0
var _scene: Node2D
var _hud: Control
var _titre: Label
var _noir: ColorRect
var _panneau: Control = null


func _ready() -> void:
	layer = 8
	var fond := ColorRect.new()
	fond.color = Color("0c1a2c")
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	_scene = Node2D.new()
	add_child(_scene)
	_decor()
	_hud = Control.new()
	_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.draw.connect(_dessiner_hud)
	add_child(_hud)
	_titre = Label.new()
	_titre.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_titre.offset_top = 96
	_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titre.add_theme_font_size_override("font_size", 26)
	_titre.add_theme_color_override("font_color", Style.PARCHEMIN)
	_titre.add_theme_color_override("font_outline_color", Color("1a120a"))
	_titre.add_theme_constant_override("outline_size", 8)
	add_child(_titre)
	_noir = ColorRect.new()
	_noir.color = Color(0, 0, 0, 1)
	_noir.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_noir.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_noir)
	commencer()


# ------------------------------------------------------------------ Ce que chaque palier définit

func _decor() -> void:
	pass


## Remet Ressac et le parcours au départ. Renvoie [le nom du palier, l'aide sur les touches].
func _placer() -> Array:
	return ["", ""]


func _avancer(_dt: float) -> void:
	pass


func _partir(_dt: float) -> void:    # le palier est gagné : Ressac s'éloigne
	pass


func _montrer(_delta: float) -> void:
	pass


func _chute() -> void:           # il n'a plus de cœur : ce qu'on voit pendant une seconde
	pass


func progres() -> float:
	return 0.0


# ------------------------------------------------------------------ Le déroulé

## Le palier (re)commence : le même parcours, trois cœurs.
func commencer() -> void:
	temps = 0.0
	chocs = 0
	coeurs = COEURS
	etat = "vol"
	var textes := _placer()
	_noir.color.a = 1.0
	create_tween().tween_property(_noir, "color:a", 0.0, 0.35)
	_titre.text = "%s\n%s" % [textes[0], Touches.texte(textes[1])]
	_titre.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(2.6)
	tw.tween_property(_titre, "modulate:a", 0.0, 0.8)


func _process(delta: float) -> void:
	if etat != "panneau":
		_reste += minf(delta, 0.25)
		while _reste >= TICK:
			_reste -= TICK
			if etat == "vol":
				temps += TICK
				_avancer(TICK)
			elif etat == "arrivee":
				_partir(TICK)
	_secousse = maxf(0.0, _secousse - delta * 3.0)
	_montrer(delta)
	_hud.queue_redraw()


## La scène, dans un repère de 1280 × 720 centré, avec la secousse d'un choc.
func _cadrer() -> void:
	var taille := get_viewport().get_visible_rect().size
	var e := taille.y / 720.0
	_scene.scale = Vector2(e, e)
	_scene.position = Vector2((taille.x - 1280.0 * e) / 2.0, 0) + Vector2(randf_range(-1, 1), randf_range(-1, 1)) * 9.0 * _secousse


func _commande() -> Vector2:
	return Vector2(float(Input.is_action_pressed("droite")) - float(Input.is_action_pressed("gauche")),
		float(Input.is_action_pressed("haut")) - float(Input.is_action_pressed("bas")))


func _blesser() -> void:
	coeurs -= 1
	chocs += 1
	_secousse = 1.0
	Style.jouer("coup", -3.0)
	if coeurs > 0:
		return
	etat = "chute"
	echecs += 1
	Style.jouer("ko", -4.0)
	_chute()
	var tw := create_tween()
	tw.tween_interval(0.5)
	tw.tween_property(_noir, "color:a", 1.0, 0.5)
	tw.tween_callback(func():
		if echecs % 3 == 0 and not doux:
			_ouvrir_panneau("Ressac reprend son souffle", "Trois fois de suite. Il peut voler un palier plus doux. À toi de dire.",
				[["Garder la difficulté", commencer], ["Un palier plus doux", func():
					doux = true
					commencer()]])
		else:
			commencer())


func _arriver(titre: String, apres: String) -> void:
	etat = "arrivee"
	Style.jouer("quete", -3.0)
	var tw := create_tween()
	tw.tween_interval(1.1)
	if suite:
		tw.tween_property(_noir, "color:a", 1.0, 0.35)
		tw.tween_callback(func(): fini.emit("arrive"))
		return
	tw.tween_callback(func():
		_ouvrir_panneau(titre, "%d secondes, %d cœur%s sur %d, %s.\n%s" % [
			roundi(temps), coeurs, "s" if coeurs > 1 else "", COEURS,
			"du premier coup" if echecs == 0 else "après %d chute%s" % [echecs, "s" if echecs > 1 else ""], apres],
			[["Voler encore", func():
				echecs = 0
				doux = false
				commencer()], ["Revenir au sol", func(): fini.emit("arrive")]]))


func _image(nom: String) -> Texture2D:
	return ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://assets/pixel/%s.webp" % nom)))


# ------------------------------------------------------------------ L'interface

func _dessiner_hud() -> void:
	for n in COEURS:
		_coeur(Vector2(40 + n * 40, 40), n < coeurs)
	# La route : cinq paliers entre l'Illgarde et le Nordhal.
	var l := 420.0
	var o := Vector2(_hud.size.x / 2.0 - l / 2.0, 36)
	_hud.draw_rect(Rect2(o - Vector2(4, 4), Vector2(l + 8, 16)), Color(0.09, 0.06, 0.04, 0.82))
	var fait: float = (palier + progres()) / 5.0
	_hud.draw_rect(Rect2(o, Vector2(l * fait, 8)), Style.OR_VIF)
	for n in 6:
		_hud.draw_rect(Rect2(o + Vector2(l * n / 5.0 - 1, -4), Vector2(2, 16)), Color("7a5a32"))
	var f := ThemeDB.fallback_font
	_hud.draw_string(f, o + Vector2(-92, 9), "Illgarde", HORIZONTAL_ALIGNMENT_RIGHT, 80, 15, Style.PARCHEMIN)
	_hud.draw_string(f, o + Vector2(l + 12, 9), "Nordhal", HORIZONTAL_ALIGNMENT_LEFT, 80, 15, Style.PARCHEMIN)


func _coeur(c: Vector2, plein: bool) -> void:
	var pts := PackedVector2Array()
	for k in 24:
		var t := k * TAU / 24.0
		pts.append(c + Vector2(16.0 * pow(sin(t), 3.0), -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))) * 0.95)
	_hud.draw_colored_polygon(pts, Color("d8414a") if plein else Color(0.1, 0.07, 0.06, 0.7))
	pts.append(pts[0])
	_hud.draw_polyline(pts, Color("1a120a"), 2.5)


## choix : [[texte, ce qu'il fait], …]. Le premier est choisi d'avance, au clavier.
func _ouvrir_panneau(titre: String, texte: String, choix: Array) -> void:
	etat = "panneau"
	_panneau = CenterContainer.new()
	_panneau.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_panneau)
	var boite := PanelContainer.new()
	_panneau.add_child(boite)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	boite.add_child(col)
	for l in [[titre, 24, Style.OR_VIF], [texte, 17, Style.PARCHEMIN]]:
		var t := Label.new()
		t.text = l[0]
		t.add_theme_font_size_override("font_size", l[1])
		t.add_theme_color_override("font_color", l[2])
		t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.custom_minimum_size = Vector2(440, 0)
		col.add_child(t)
	for c in choix:
		var b := Button.new()
		b.text = c[0]
		b.custom_minimum_size = Vector2(0, 42)
		b.pressed.connect(func():
			_fermer_panneau()
			c[1].call())
		col.add_child(b)
	(col.get_child(2) as Button).grab_focus.call_deferred()


func _fermer_panneau() -> void:
	if _panneau:
		_panneau.queue_free()
		_panneau = null


## Rien ne passe au monde qui attend dessous ; Échap met en pause.
func _unhandled_input(e: InputEvent) -> void:
	if not e is InputEventKey:
		return
	get_viewport().set_input_as_handled()
	if e.is_pressed() and not e.is_echo() and e.physical_keycode == KEY_ESCAPE and etat == "vol":
		_ouvrir_panneau("Pause", "Ressac plane en rond au-dessus de l'eau.", [["Reprendre", func(): etat = "vol"],
			["Quitter le vol", func(): fini.emit("quitte")]])
