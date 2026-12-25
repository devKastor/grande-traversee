extends Control
## Menu de création de l'aventurier : nom, sexe, classe et apparence.

signal termine(donnees: Dictionary)
signal retour    # « Retour au feu » : on s'est trompé de souche, on revient sans rien créer

const Apparence = preload("res://scripts/apparence.gd")
const Apercu = preload("res://scripts/apercu.gd")
const Portrait = preload("res://scripts/portrait.gd")
const PARCHEMIN := Color("f3e6c4")
const ROLES := {
	"mage": "Maîtrise les éléments. Fragile, mais frappe de loin.",
	"pretre": "Soigne ses créatures et protège par la foi.",
	"barde": "Ses chants renforcent l'équipe et troublent l'ennemi.",
	"barbare": "Encaisse et frappe fort. Peut entrer en furie.",
	"paladin": "Bouclier et épée : tient la ligne, soigne un peu.",
	"assassin": "Rapide et précis. Frappe le premier, frappe juste.",
	"archer": "Vise de loin, affaiblit avant le contact.",
}

var d: Dictionary = Apparence.defaut()
var valeurs := {}
var listes := {}
var champ_nom: LineEdit
var apercu
var role: Label
## Les classes qui ont déjà leur partie : une seule partie par classe, pour ne jamais en écraser une.
var portrait: TextureRect
var etat_portrait: Label
var bouton_peindre: Button
var _veille := 0.0
var ajustement := false        # depuis le menu Échap : même classe, même sexe, l'apparence seule change
var retour_possible := false    # ouverte depuis le feu de camp : le bouton Retour s'affiche


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Fond : lueur chaude au centre, bords sombres.
	var fond := TextureRect.new()
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.45)
	g.fill_to = Vector2(1.1, 1.1)
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color("3d2c1e"))
	g.gradient.set_color(1, Color("140e09"))
	fond.texture = g
	fond.stretch_mode = TextureRect.STRETCH_SCALE
	fond.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fond)

	var marge := MarginContainer.new()
	marge.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for cote in ["left", "right", "top", "bottom"]:
		marge.add_theme_constant_override("margin_" + cote, 32)
	add_child(marge)

	var rangee := HBoxContainer.new()
	rangee.add_theme_constant_override("separation", 40)
	marge.add_child(rangee)

	var cadre := PanelContainer.new()
	cadre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rangee.add_child(cadre)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 3)
	cadre.add_child(col)

	var titre := _texte("Ton apparence" if ajustement else "Ajuste ton aventurier", 32)
	titre.add_theme_color_override("font_color", Color("f0cf7f"))
	titre.add_theme_color_override("font_outline_color", Color("1a120b"))
	titre.add_theme_constant_override("outline_size", 6)
	col.add_child(titre)
	var sous := _texte("Ta classe ne change pas : seule ton allure change, sur la carte et en combat." if ajustement
		else "Les Exilés de l'Illgarde t'attendent à Ambiosse, sur La Hurlante.", 16)
	sous.add_theme_color_override("font_color", Color("c9b48a"))
	col.add_child(sous)

	var ligne_nom := HBoxContainer.new()
	var lbl := _texte("Nom", 19)
	lbl.custom_minimum_size.x = 130
	ligne_nom.add_child(lbl)
	champ_nom = LineEdit.new()
	champ_nom.text = d["nom"]
	champ_nom.max_length = 20
	champ_nom.custom_minimum_size.x = 288
	champ_nom.text_changed.connect(func(s: String): d["nom"] = s)
	ligne_nom.add_child(champ_nom)
	col.add_child(ligne_nom)

	if not ajustement:
		col.add_child(_choix("Sexe", "sexe", Apparence.SEXES))
		col.add_child(_choix("Classe", "classe", Apparence.CLASSES))
	col.add_child(_choix("Peau", "peau", Apparence.PEAUX))
	col.add_child(_choix("Yeux", "yeux", Apparence.YEUX))
	col.add_child(_choix("Coiffure", "coiffure", Apparence.COIFFURES))
	col.add_child(_choix("Cheveux", "cheveux", Apparence.CHEVEUX))
	col.add_child(_choix("Barbe", "barbe", Apparence.BARBES))
	col.add_child(_choix("Tenue", "style", Apparence.STYLES))
	col.add_child(_choix("Couleur", "tenue", Apparence.TENUES))
	col.add_child(_choix("Fantaisie", "fantaisie", Apparence.FANTAISIES))
	col.add_child(_choix("Carrure", "carrure", Apparence.CARRURES))

	var partir := Button.new()
	partir.text = "Garder cette apparence" if ajustement else "Partir pour La Hurlante"
	partir.add_theme_font_size_override("font_size", 21)
	partir.custom_minimum_size = Vector2(420, 48)
	partir.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	partir.pressed.connect(_partir)
	if retour_possible:
		var bas := HBoxContainer.new()
		bas.add_theme_constant_override("separation", 12)
		var arriere := Button.new()
		arriere.text = "Annuler" if ajustement else "Retour au feu"
		arriere.add_theme_font_size_override("font_size", 18)
		arriere.custom_minimum_size = Vector2(180, 48)
		arriere.pressed.connect(func(): retour.emit())
		bas.add_child(arriere)
		bas.add_child(partir)
		col.add_child(bas)
	else:
		col.add_child(partir)

	var droite := PanelContainer.new()
	rangee.add_child(droite)
	var dcol := VBoxContainer.new()
	dcol.add_theme_constant_override("separation", 8)
	droite.add_child(dcol)
	# Côte à côte : l'aventurier de la carte (pixel art) et celui des combats (peint, à son image).
	var duo := HBoxContainer.new()
	duo.add_theme_constant_override("separation", 6)
	dcol.add_child(duo)
	apercu = Apercu.new()
	apercu.custom_minimum_size = Vector2(230, 460)
	duo.add_child(apercu)
	apercu.montrer(d)
	portrait = TextureRect.new()
	portrait.custom_minimum_size = Vector2(270, 460)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	duo.add_child(portrait)
	var legendes := HBoxContainer.new()
	var l1 := _texte("Sur la carte", 15)
	l1.custom_minimum_size.x = 236
	l1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	legendes.add_child(l1)
	etat_portrait = _texte("", 15)
	etat_portrait.custom_minimum_size.x = 270
	etat_portrait.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	legendes.add_child(etat_portrait)
	dcol.add_child(legendes)
	bouton_peindre = Button.new()
	bouton_peindre.add_theme_font_size_override("font_size", 16)
	bouton_peindre.pressed.connect(_peindre)
	bouton_peindre.visible = Portrait.possible()
	dcol.add_child(bouton_peindre)
	_maj_portrait()
	role = _texte("", 16)
	role.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	role.custom_minimum_size = Vector2(500, 48)
	role.add_theme_color_override("font_color", Color("c9b48a"))
	dcol.add_child(role)
	_role()

	champ_nom.grab_focus()


func _texte(s: String, taille: int) -> Label:
	var l := Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", PARCHEMIN)
	return l


func _choix(titre: String, cle: String, options: Array) -> HBoxContainer:
	listes[cle] = options
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 8)
	var lbl := _texte(titre, 19)
	lbl.custom_minimum_size.x = 130
	ligne.add_child(lbl)
	var moins := Button.new()
	moins.icon = Style.icone("fleche_gauche")
	moins.expand_icon = true
	moins.add_theme_constant_override("icon_max_width", 16)
	moins.add_theme_color_override("icon_normal_color", Color("f0cf7f"))
	moins.add_theme_color_override("icon_hover_color", Color("fff4d6"))
	moins.tooltip_text = titre + " : choix précédent"
	moins.custom_minimum_size = Vector2(40, 34)
	moins.pressed.connect(_changer.bind(cle, -1))
	ligne.add_child(moins)
	var val := _texte("", 18)
	val.custom_minimum_size.x = 196
	var creux := StyleBoxFlat.new()
	creux.bg_color = Color(0, 0, 0, 0.28)
	creux.set_corner_radius_all(4)
	creux.content_margin_top = 3
	creux.content_margin_bottom = 3
	val.add_theme_stylebox_override("normal", creux)
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ligne.add_child(val)
	valeurs[cle] = val
	var plus := Button.new()
	plus.icon = Style.icone("fleche_droite")
	plus.expand_icon = true
	plus.add_theme_constant_override("icon_max_width", 16)
	plus.add_theme_color_override("icon_normal_color", Color("f0cf7f"))
	plus.add_theme_color_override("icon_hover_color", Color("fff4d6"))
	plus.tooltip_text = titre + " : choix suivant"
	plus.custom_minimum_size = Vector2(40, 34)
	plus.pressed.connect(_changer.bind(cle, 1))
	ligne.add_child(plus)
	_afficher(cle)
	return ligne


func _index(cle: String) -> int:
	var options: Array = listes[cle]
	for i in options.size():
		if options[i][0] == d[cle]:
			return i
	return 0


func _changer(cle: String, pas: int) -> void:
	var options: Array = listes[cle]
	var nom_defaut: bool = d["nom"] == ("Voyageuse" if d["sexe"] == "femme" else "Voyageur")
	d[cle] = options[posmod(_index(cle) + pas, options.size())][0]
	if cle == "sexe":
		if nom_defaut:
			d["nom"] = "Voyageuse" if d["sexe"] == "femme" else "Voyageur"
			champ_nom.text = d["nom"]
	_afficher(cle)
	apercu.montrer(d)
	_role()
	_maj_portrait()


func _role() -> void:
	for c in Apparence.CLASSES:
		if c[0] == d["classe"]:
			role.text = "%s — %s" % [c[1], ROLES.get(d["classe"], "")]


func _afficher(cle: String) -> void:
	var options: Array = listes[cle]
	var val: Label = valeurs[cle]
	val.text = str(options[_index(cle)][1])


func _partir() -> void:
	if d["nom"].strip_edges() == "":
		d["nom"] = "Voyageuse" if d["sexe"] == "femme" else "Voyageur"
	Portrait.peindre(d)     # s'il n'existe pas encore : peint pendant le voyage, prêt pour le premier combat
	termine.emit(d)


## Le portrait des combats suit l'apparence : sur mesure s'il est peint, sinon celui de la classe.
func _maj_portrait() -> void:
	portrait.texture = Portrait.texture(d)
	if Portrait.en_cours(d):
		etat_portrait.text = "En combat — peinture en cours…"
	elif Portrait.sur_mesure(d):
		etat_portrait.text = "En combat — ton portrait"
	else:
		etat_portrait.text = "En combat — portrait de la classe"
	bouton_peindre.disabled = Portrait.en_cours(d)
	bouton_peindre.text = "Repeindre le portrait (0,01 $)" if Portrait.sur_mesure(d) else "Peindre à son image (0,01 $)"


## Peindre, ou repeindre : une nouvelle clé (repeint + 1) donne un nouveau dessin, l'ancien reste gardé.
func _peindre() -> void:
	if Portrait.sur_mesure(d):
		d["repeint"] = int(d.get("repeint", 0)) + 1
	Portrait.peindre(d)
	_maj_portrait()


func _process(delta: float) -> void:
	_veille += delta
	if _veille > 0.5 and portrait:
		_veille = 0.0
		if etat_portrait.text.ends_with("…"):
			_maj_portrait()
