extends Node
## L'habillage du jeu : thème commun (bois sombre et or), icônes et petits sons d'interface.
## Posé à la racine par main.gd : chaque bouton du jeu reçoit le thème et ses sons sans rien faire.

const BOIS := Color("3a2a1c")
const BOIS_CLAIR := Color("4d3824")
const BOIS_SOMBRE := Color("241910")
const OR := Color("b8924a")
const OR_VIF := Color("f0cf7f")
const PARCHEMIN := Color("f3e6c4")

var _sons: Dictionary = {}
var _lecteurs: Array = []
var _icones: Dictionary = {}
## Musique : deux lecteurs qui se relaient pour un fondu enchaîné d'une piste à l'autre.
const PISTES := ["village", "aventure", "jungle", "volcan", "combat", "rite", "desert", "dunes"]
const OPTIONS := "user://options.cfg"
var volume_musique := 0.7
var _musiques: Dictionary = {}
var _pistes: Array = []
var _piste_actuelle := ""
var _fondu: Tween
## Pas de l'aventurier : sol dur (pavé, roche, ponton) ou doux (herbe, sable, jungle).
var _pas := {"dur": [], "doux": []}
var _lecteur_pas: AudioStreamPlayer
var police_titre: Font
const TAILLE_TITRE := 20


func _ready() -> void:
	for n in ["survol", "clic", "ouvrir", "fermer", "quete", "avance", "ramasser", "lieu", "coup", "capture", "rate", "ko"]:
		var s = AudioStreamOggVorbis.load_from_file(ProjectSettings.globalize_path("res://assets/sons/%s.ogg" % n))
		if s:
			_sons[n] = s
	_sons["piece"] = _tintement()
	for i in 4:
		var p := AudioStreamPlayer.new()
		p.volume_db = -8.0
		add_child(p)
		_lecteurs.append(p)
	for n in PISTES:
		var chemin := ProjectSettings.globalize_path("res://assets/musique/%s.mp3" % n)
		if FileAccess.file_exists(chemin):
			var m := AudioStreamMP3.new()
			m.data = FileAccess.get_file_as_bytes(chemin)
			m.loop = true
			_musiques[n] = m
		elif FileAccess.file_exists(chemin.replace(".mp3", ".ogg")):
			var o := AudioStreamOggVorbis.load_from_file(chemin.replace(".mp3", ".ogg"))
			o.loop = true
			_musiques[n] = o
	for i in 2:
		var p := AudioStreamPlayer.new()
		p.volume_db = -80.0
		add_child(p)
		_pistes.append(p)
	var cfg := ConfigFile.new()
	if cfg.load(OPTIONS) == OK:
		volume_musique = clampf(float(cfg.get_value("son", "musique", volume_musique)), 0.0, 1.0)
	for genre in _pas:
		for n in range(1, 7):
			var sp = AudioStreamOggVorbis.load_from_file(ProjectSettings.globalize_path("res://assets/sons/pas/%s%d.ogg" % [genre, n]))
			if sp:
				_pas[genre].append(sp)
	_lecteur_pas = AudioStreamPlayer.new()
	add_child(_lecteur_pas)
	# Police pixel (Pixelify Sans, OFL) pour les titres et les noms ; le texte courant garde
	# la police par défaut, plus lisible en petit (en pixel, un 5 ressemble à un S).
	var police := FontFile.new()
	if police.load_dynamic_font(ProjectSettings.globalize_path("res://assets/polices/PixelifySans.ttf")) == OK:
		# Sans ligatures : le « fi » de Pixelify se dessine comme un A (« fissures » lu « Assures »).
		var sans_lig := FontVariation.new()
		sans_lig.base_font = police
		sans_lig.opentype_features = {TextServerManager.get_primary_interface().name_to_tag("liga"): 0}
		police_titre = sans_lig
	# Curseur : une épée ; dorée au-dessus de ce qui se clique.
	var epee := icone("curseur")
	if epee:
		Input.set_custom_mouse_cursor(epee, Input.CURSOR_ARROW, Vector2(3, 3))
	var doree := icone("curseur_main")
	if doree:
		Input.set_custom_mouse_cursor(doree, Input.CURSOR_POINTING_HAND, Vector2(3, 3))
	# Le thème posé à la racine ne passe pas les CanvasLayer : on le fond dans le thème par défaut.
	ThemeDB.get_default_theme().merge_with(theme())
	get_tree().node_added.connect(_nouveau)


## Le tintement des pièces : synthétisé (deux notes claires qui s'éteignent, deux pièces qui se touchent),
## faute d'encodeur ogg sous la main ; aucun fichier à fournir.
static func _tintement() -> AudioStreamWAV:
	var taux := 22050
	var n := int(taux * 0.32)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / taux
		var v := 0.0
		for coup in [[0.0, 1.0], [0.07, 0.7]]:
			var dt: float = t - coup[0]
			if dt >= 0.0:
				v += coup[1] * exp(-dt * 18.0) * (sin(TAU * 2640.0 * dt) * 0.6 + sin(TAU * 3960.0 * dt) * 0.4)
		data.encode_s16(i * 2, int(clampf(v * 0.45, -1.0, 1.0) * 32767.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = taux
	s.data = data
	return s


func jouer(nom: String, volume_db := -8.0) -> void:
	if not _sons.has(nom):
		return
	for p in _lecteurs:
		if not p.playing:
			p.stream = _sons[nom]
			p.volume_db = volume_db
			p.play()
			return


## Passe à une autre piste en fondu (1,5 s). La même piste demandée deux fois ne repart pas du début.
func musique(nom: String) -> void:
	if nom == _piste_actuelle or not _musiques.has(nom):
		return
	_piste_actuelle = nom
	var ancien: AudioStreamPlayer = _pistes[0]
	var neuf: AudioStreamPlayer = _pistes[1]
	_pistes.reverse()
	neuf.stream = _musiques[nom]
	neuf.volume_db = -80.0
	neuf.play()
	# Un fondu encore en cours arrêterait sinon le lecteur qu'on vient de reprendre.
	if _fondu and _fondu.is_valid():
		_fondu.kill()
	_fondu = create_tween().set_parallel()
	_fondu.tween_property(neuf, "volume_db", _db(), 1.5)
	_fondu.tween_property(ancien, "volume_db", -80.0, 1.5)
	_fondu.chain().tween_callback(ancien.stop)


func _exit_tree() -> void:
	if _fondu and _fondu.is_valid():
		_fondu.kill()
	for p in _pistes:
		p.stop()
		p.stream = null
	_musiques.clear()
	Input.set_custom_mouse_cursor(null, Input.CURSOR_ARROW)
	Input.set_custom_mouse_cursor(null, Input.CURSOR_POINTING_HAND)
	_icones.clear()


func regler_musique(v: float) -> void:
	volume_musique = clampf(v, 0.0, 1.0)
	(_pistes[0] as AudioStreamPlayer).volume_db = _db()
	var cfg := ConfigFile.new()
	cfg.load(OPTIONS)
	cfg.set_value("son", "musique", volume_musique)
	cfg.save(OPTIONS)


func _db() -> float:
	return -80.0 if volume_musique <= 0.01 else linear_to_db(volume_musique) - 12.0


## Un pas : variante au hasard et hauteur qui varie un peu, pour ne pas sonner comme une machine.
func pas(genre: String) -> void:
	var liste: Array = _pas.get(genre, [])
	if liste.is_empty():
		return
	_lecteur_pas.stream = liste[randi() % liste.size()]
	_lecteur_pas.pitch_scale = randf_range(0.9, 1.1) * (1.15 if genre == "dur" else 1.0)
	_lecteur_pas.volume_db = -20.0 if genre == "dur" else -16.0
	_lecteur_pas.play()


## L'icône d'un élément (feu, air, lumiere, plante, terre, poison, esprit, neutre, soin).
func icone_element(el: String) -> Texture2D:
	return icone("elements/" + el)


func icone(nom: String) -> Texture2D:
	if not _icones.has(nom):
		var img := Image.load_from_file(ProjectSettings.globalize_path("res://assets/icones/%s.png" % nom))
		_icones[nom] = ImageTexture.create_from_image(img) if img else null
	return _icones[nom]


func _nouveau(n: Node) -> void:
	if n is Label and police_titre:
		_titrer.call_deferred(n)
	if n is BaseButton:
		n.mouse_entered.connect(func(): if not n.disabled: jouer("survol", -16.0))
		n.focus_entered.connect(func(): if not n.is_hovered(): jouer("survol", -18.0))
		n.pressed.connect(func(): jouer("clic", -6.0))


## Une étiquette de 20 px ou plus est un titre ou un nom : elle prend la police pixel.
## Sauf les chiffres (meta « chiffres ») : en pixel, un 5 ressemble à un S.
func _titrer(l: Label) -> void:
	if is_instance_valid(l) and l.get_theme_font_size("font_size") >= TAILLE_TITRE and not l.has_meta("chiffres"):
		l.add_theme_font_override("font", police_titre)


static func boite(fond: Color, bord: Color, largeur := 2, rayon := 5) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fond
	s.border_color = bord
	s.set_border_width_all(largeur)
	s.set_corner_radius_all(rayon)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s


## Une texture peinte de l'interface (assets/ui/), découpée en neuf morceaux ; null si elle manque.
static func peint(nom: String, marges: Vector4, contenu: Vector4, teinte := Color.WHITE) -> StyleBoxTexture:
	var chemin := "res://assets/ui/%s.webp" % nom
	if not FileAccess.file_exists(chemin):
		return null
	var s := StyleBoxTexture.new()
	s.texture = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(chemin)))
	s.texture_margin_left = marges.x
	s.texture_margin_top = marges.y
	s.texture_margin_right = marges.z
	s.texture_margin_bottom = marges.w
	s.content_margin_left = contenu.x
	s.content_margin_top = contenu.y
	s.content_margin_right = contenu.z
	s.content_margin_bottom = contenu.w
	s.modulate_color = teinte
	return s


static func panneau() -> StyleBox:
	var p := peint("cadre", Vector4(24, 24, 24, 24), Vector4(22, 20, 22, 20))
	if p:
		return p
	var s := boite(Color(0.13, 0.1, 0.08, 0.95), OR, 2, 8)
	s.set_content_margin_all(16)
	s.shadow_color = Color(0, 0, 0, 0.45)
	s.shadow_size = 10
	s.shadow_offset = Vector2(0, 4)
	return s


static func theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 17
	var normal := boite(BOIS, Color("7a5a32"))
	normal.border_width_bottom = 4
	normal.shadow_color = Color(0, 0, 0, 0.35)
	normal.shadow_size = 3
	normal.shadow_offset = Vector2(0, 2)
	var survol := normal.duplicate()
	survol.bg_color = BOIS_CLAIR
	survol.border_color = OR_VIF
	var appui := normal.duplicate()
	appui.bg_color = BOIS_SOMBRE
	appui.border_color = OR
	appui.border_width_bottom = 2
	appui.border_width_top = 4
	var inactif := normal.duplicate()
	inactif.bg_color = Color(BOIS, 0.5)
	inactif.border_color = Color("4a3a28")
	var focus := StyleBoxFlat.new()
	focus.draw_center = false
	focus.border_color = OR_VIF
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(7)
	focus.expand_margin_left = 3
	focus.expand_margin_right = 3
	focus.expand_margin_top = 3
	focus.expand_margin_bottom = 3
	# Les boutons en planche de noyer peinte, cerclée de laiton ; repli : les boîtes dessinées.
	var marge := Vector4(16, 12, 16, 12)
	var contenu := Vector4(9, 6, 9, 8)
	var b: Array = [normal, survol, appui, inactif]
	if peint("bouton", marge, contenu):
		b = [peint("bouton", marge, contenu), peint("bouton", marge, contenu, Color(1.35, 1.25, 1.1)),
				peint("bouton", marge, contenu, Color(0.75, 0.7, 0.65)), peint("bouton", marge, contenu, Color(0.6, 0.6, 0.6, 0.6))]
	for k in ["Button", "OptionButton"]:
		t.set_stylebox("normal", k, b[0])
		t.set_stylebox("hover", k, b[1])
		t.set_stylebox("pressed", k, b[2])
		t.set_stylebox("hover_pressed", k, b[2])
		t.set_stylebox("disabled", k, b[3])
		t.set_stylebox("focus", k, focus)
		t.set_color("font_color", k, PARCHEMIN)
		t.set_color("font_hover_color", k, Color("fff4d6"))
		t.set_color("font_pressed_color", k, OR_VIF)
		t.set_color("font_hover_pressed_color", k, OR_VIF)
		t.set_color("font_focus_color", k, Color("fff4d6"))
		t.set_color("font_disabled_color", k, Color("8a7a60"))
		t.set_color("icon_normal_color", k, Color.WHITE)
		t.set_color("font_outline_color", k, Color("1a120b"))
		t.set_constant("outline_size", k, 3)
		t.set_constant("h_separation", k, 8)
	t.set_stylebox("panel", "PanelContainer", panneau())
	t.set_stylebox("panel", "TooltipPanel", boite(BOIS_SOMBRE, OR, 1, 4))
	t.set_color("font_color", "TooltipLabel", PARCHEMIN)
	var champ := boite(BOIS_SOMBRE, Color("7a5a32"))
	t.set_stylebox("normal", "LineEdit", champ)
	var champ_focus := boite(BOIS_SOMBRE, OR_VIF)
	t.set_stylebox("focus", "LineEdit", champ_focus)
	t.set_color("font_color", "LineEdit", PARCHEMIN)
	t.set_color("caret_color", "LineEdit", OR_VIF)
	t.set_color("font_placeholder_color", "LineEdit", Color("9a8a6c"))
	t.set_color("font_color", "Label", PARCHEMIN)
	return t
