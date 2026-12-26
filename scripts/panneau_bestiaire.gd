extends CanvasLayer
## Le bestiaire (touche B) : chaque espèce de l'île, vue ou apprivoisée.
## Une espèce jamais vue reste une silhouette. Ovox n'ouvre le cratère qu'à ceux qui l'ont presque rempli.

signal ferme

const TEINTE = preload("res://scripts/teinte.gdshader")
const TableauElements = preload("res://scripts/tableau_elements.gd")
const R = preload("res://scripts/regles_combat.gd")
const ELEMENTS := {"feu": "Feu", "air": "Air", "lumiere": "Lumière", "plante": "Plante", "terre": "Terre",
	"poison": "Poison", "esprit": "Esprit"}
const ZONES := {"TAL_ASHIR": "les Ruines de Tal-Ashir", "VOUTES": "les Voûtes du Fil", "CAVERNE_GIVRE": "la Caverne figée", "FAILLE_ENVERS": "la Faille aux Disparus", "CITERNES": "les Citernes englouties", "RACINES": "les Racines de l'Aïeul", "MINE_EST": "la mine de l'est", "ORVENT": "le camp du clan des Vents", "HAUTES_HERBES": "les hautes herbes d'Orvent", "COLLINES_ORVENT": "les collines du Vent", "LISIERE_ELENWE": "la lisière de la Sylve", "ELENWE": "le village d'Elenwë", "SYLVE_PROFONDE": "le sous-bois de la Sylve", "CLAIRIERES": "les clairières de lumière", "KHAZDUR": "la cité de Khazdur", "CONTREFORTS": "les contreforts de Khazdur", "PENTES_KHAZDUR": "les pentes de Khazdur", "NEIGES_KHAZDUR": "les neiges de Khazdur", "AZUREA": "la cité d'Azuréa", "NORDHAL": "le village du Nordhal", "TOUNDRA": "la toundra du Nordhal", "TAIGA": "la taïga", "GLACES": "les glaces du Nordhal", "SEPTMERS": "le port de Varech", "GREVES": "les grèves des Sept Mers", "LANDES_SALEES": "les landes salées", "FALAISES_EMBRUNS": "les falaises des embruns", "CONCLAVE": "le Conclave des Gardiens", "PLATEAU_CONCLAVE": "le plateau du Conclave", "CAMP_ECLAIREURS": "le campement des éclaireurs", "TERRES_GRISES": "les terres grises", "FISSURES": "les fissures de la Brèche", "CONFINS_GRIS": "les confins gris", "LAC_MANA": "les rives du lac de mana", "JARDINS_AZUR": "les jardins suspendus", "RUINES_FIL": "les ruines du Fil", "NEFRA": "l'oasis de Néfra", "GRAND_ERG": "le Grand Erg", "ROCS_KHAMSIN": "les Rocs du Khamsin", "AMBIOSSE": "Ambiosse", "NORD": "le nord aride", "SUD": "la jungle du sud", "OUEST": "les landes de l'ouest",
	"VOLCAN": "le volcan", "EST": "la côte est", "DUNES": "les dunes", "PALMERAIE": "la palmeraie",
	"DENTS_ROUGES": "les Dents Rouges", "OUED": "l'oued à sec", "SABLERIVE": "Sablerive"}
const REGIONS := {"hurlante": "La Hurlante", "sablerive": "Sablerive", "nefra": "Néfra", "orvent": "Orvent", "elenwe": "Elenwë"}

var fiches: Array = []
var etat: Dictionary
var _grille: GridContainer
var _defile: ScrollContainer
var _detail: VBoxContainer
var _compte: Label
var _pages: Array = []
var _onglets: Array = []


func ouvrir(p_fiches: Dictionary, p_etat: Dictionary, onglet := 0) -> void:
	etat = p_etat
	fiches = p_fiches.values()
	# Rangées par région, dans l'ordre du voyage.
	var ordre := REGIONS.keys()
	fiches.sort_custom(func(a, b): return ordre.find(a.get("region", "hurlante")) < ordre.find(b.get("region", "hurlante")))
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
	col.add_theme_constant_override("separation", 12)
	p.add_child(col)
	var tete := HBoxContainer.new()
	col.add_child(tete)
	var titre := Label.new()
	titre.text = "Bestiaire d'Héréga"
	titre.add_theme_font_size_override("font_size", 26)
	titre.add_theme_color_override("font_color", Style.OR_VIF)
	titre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tete.add_child(titre)
	_compte = Label.new()
	_compte.add_theme_font_size_override("font_size", 16)
	_compte.add_theme_color_override("font_color", Color("c9b48a"))
	tete.add_child(_compte)

	var barre := HBoxContainer.new()
	barre.add_theme_constant_override("separation", 6)
	col.add_child(barre)
	var groupe := ButtonGroup.new()
	for i in 3:
		var o := Button.new()
		o.text = ["Créatures", "Éléments", "Faune défaite"][i]
		o.toggle_mode = true
		o.button_group = groupe
		o.focus_mode = Control.FOCUS_NONE
		o.custom_minimum_size = Vector2(150, 36)
		o.pressed.connect(_onglet.bind(i))
		barre.add_child(o)
		_onglets.append(o)
	var corps := HBoxContainer.new()
	corps.add_theme_constant_override("separation", 20)
	corps.custom_minimum_size = Vector2(790, 0)    # même largeur que le tableau : le panneau ne saute pas
	col.add_child(corps)
	var tableau = TableauElements.new()
	col.add_child(tableau)
	var defaite := _page_defaite()
	col.add_child(defaite)
	_pages = [corps, tableau, defaite]
	_grille = GridContainer.new()
	_grille.columns = 4
	_grille.add_theme_constant_override("h_separation", 8)
	_grille.add_theme_constant_override("v_separation", 8)
	# Plus de cent espèces : la grille défile (molette, ou suit le choix aux flèches).
	_defile = ScrollContainer.new()
	_defile.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_defile.custom_minimum_size = Vector2(4 * 84 + 3 * 8 + 14, 560)
	_defile.follow_focus = true
	_defile.add_child(_grille)
	corps.add_child(_defile)
	_detail = VBoxContainer.new()
	_detail.custom_minimum_size = Vector2(280, 0)
	_detail.add_theme_constant_override("separation", 6)
	corps.add_child(_detail)

	var aide := Label.new()
	aide.text = Touches.texte("Flèches ou souris : choisir · Tab : changer d'onglet · {bestiaire} ou Échap : fermer")
	aide.add_theme_font_size_override("font_size", 13)
	aide.add_theme_color_override("font_color", Color("9a8a6c"))
	col.add_child(aide)

	var vues := 0
	var prises := 0
	var premier: Button = null
	for f in fiches:
		var vue := _vue(f)
		var prise := _prise(f)
		vues += 1 if vue else 0
		prises += 1 if prise else 0
		var b := Button.new()
		b.custom_minimum_size = Vector2(84, 84)
		b.tooltip_text = f["nom"] if vue else ("Bête de nuit inconnue" if _almanach(f) else "Espèce inconnue")
		b.focus_entered.connect(_montrer.bind(f))
		b.mouse_entered.connect(_montrer.bind(f))
		var face := visage(f, vue)
		face.position = (b.custom_minimum_size - face.size) / 2.0
		b.add_child(face)
		if (vue and f.get("nuit", false)) or _almanach(f):
			var lune := TextureRect.new()
			lune.texture = Style.icone("lune")
			lune.scale = Vector2(0.55, 0.55)
			lune.position = Vector2(4, 4)
			lune.mouse_filter = Control.MOUSE_FILTER_IGNORE
			b.add_child(lune)
			b.tooltip_text += " (ne sort que la nuit)"
		if prise:
			var marque := TextureRect.new()
			marque.texture = Style.icone("quete")
			marque.scale = Vector2(0.6, 0.6)
			marque.position = Vector2(60, 60)
			marque.tooltip_text = "Apprivoisée"
			b.add_child(marque)
		_grille.add_child(b)
		if premier == null:
			premier = b
	var par_region: Array = []
	for r in REGIONS:
		var n := 0
		var v := 0
		for f in fiches:
			if f.get("region", "hurlante") == r:
				n += 1
				v += 1 if _vue(f) else 0
		par_region.append("%s %d/%d" % [REGIONS[r], v, n])
	_compte.text = "%d / %d vues · %d apprivoisées   (%s)" % [vues, fiches.size(), prises, " · ".join(par_region)]
	Style.jouer("ouvrir")
	p.modulate.a = 0.0
	create_tween().tween_property(p, "modulate:a", 1.0, 0.15)
	if premier:
		premier.grab_focus.call_deferred()
	_onglet(onglet, false)
	_egaliser.call_deferred()


## L'onglet « Faune défaite » : chaque bête que la Brèche a vidée, et ce que la couleur perdue lui a pris.
## Une ligne par espèce ; celles jamais vues restent des silhouettes. Prépare la question d'apaiser (acte II).
func _page_defaite() -> Control:
	var defile := ScrollContainer.new()
	defile.custom_minimum_size = Vector2(790, 420)
	defile.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var liste := VBoxContainer.new()
	liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	liste.add_theme_constant_override("separation", 6)
	defile.add_child(liste)
	var chapeau := Label.new()
	chapeau.text = "Ce que la couleur perdue leur a pris. Le Conclave se demande si ce qui a été pris peut être rendu."
	chapeau.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	chapeau.add_theme_font_size_override("font_size", 14)
	chapeau.add_theme_color_override("font_color", Color("c9b98f"))
	liste.add_child(chapeau)
	var vues := 0
	var total := 0
	for f in fiches:
		if not f.has("perdu"):
			continue
		total += 1
		var vue := _vue(f)
		vues += 1 if vue else 0
		var ligne := PanelContainer.new()
		var fond := StyleBoxFlat.new()
		fond.bg_color = Color(0.1, 0.08, 0.12, 0.55)
		fond.border_color = Color(f["lueur"]).darkened(0.35) if vue else Color("3a3440")
		fond.set_border_width_all(1)
		fond.set_corner_radius_all(8)
		fond.set_content_margin_all(6)
		ligne.add_theme_stylebox_override("panel", fond)
		liste.add_child(ligne)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 12)
		ligne.add_child(h)
		var case := Control.new()
		case.custom_minimum_size = Vector2(56, 56)
		var face := visage(f, vue)
		face.size = Vector2(52, 52) if face.size.x > 48 else Vector2(40, 40)
		face.position = (case.custom_minimum_size - face.size) / 2.0
		case.add_child(face)
		h.add_child(case)
		var v := VBoxContainer.new()
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_child(v)
		var nom := Label.new()
		nom.text = (f["nom"] + "   · " + ZONES.get(f.get("zone", ""), "lieu inconnu")) if vue else "Espèce inconnue"
		nom.add_theme_font_size_override("font_size", 15)
		nom.add_theme_color_override("font_color", Color("f0e2bf") if vue else Color("7a7080"))
		v.add_child(nom)
		var pris := Label.new()
		pris.text = ("Le gris lui a pris : " + f["perdu"]) if vue else "Pas encore rencontrée."
		pris.add_theme_font_size_override("font_size", 14)
		pris.add_theme_color_override("font_color", Color(f["lueur"]).lightened(0.25) if vue else Color("5e5666"))
		v.add_child(pris)
	var pied := Label.new()
	pied.text = "%d / %d bêtes défaites rencontrées" % [vues, total]
	pied.add_theme_font_size_override("font_size", 13)
	pied.add_theme_color_override("font_color", Color("9a8a6c"))
	liste.add_child(pied)
	return defile


func _vue(f: Dictionary) -> bool:
	return etat.has("vu_" + f["id"]) or _prise(f)


## L'almanach des nuits (acheté à Soraya) donne un indice pour chaque bête de nuit pas encore vue.
func _almanach(f: Dictionary) -> bool:
	return f.has("indice_nuit") and int(etat.get("almanach", 0)) >= 1 and not _vue(f)


func _prise(f: Dictionary) -> bool:
	return etat.has("pris_creature_" + f["id"])


## Le visage de face, recoloré comme dans le monde ; une silhouette sombre si l'espèce n'a jamais été vue.
## Aussi utilisé par l'onglet Équipe de la fiche de l'aventurier.
static func visage(f: Dictionary, vue: bool) -> TextureRect:
	var peint: Texture2D = preload("res://scripts/bete_hd.gd").portrait(str(f["id"]))
	if peint:
		# Le portrait peint, tourné vers la droite comme on regarde un livre ; une ombre noire si jamais vue.
		var p := TextureRect.new()
		p.texture = peint
		p.flip_h = true
		p.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		p.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		p.size = Vector2(64, 64)
		p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if not vue:
			p.modulate = Color(0, 0, 0, 0.6)
		return p
	var img := Image.load_from_file(ProjectSettings.globalize_path("res://assets/creatures/%s.png" % f["image"]))
	var c: Array = f["cadre"]
	var a := AtlasTexture.new()
	a.atlas = ImageTexture.create_from_image(img)
	var cadre := Rect2i(c[0], c[1] * 2, c[0], c[1])
	# On resserre sur les pixels utilisés : une petite bête dans un grand cadre reste lisible.
	var utile := img.get_region(cadre).get_used_rect()
	a.region = Rect2(cadre.position + utile.position, utile.size) if utile.size.x > 0 else Rect2(cadre)
	var t := TextureRect.new()
	t.texture = a
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.size = Vector2(64, 64) if maxi(utile.size.x, utile.size.y) > 20 else Vector2(48, 48)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = TEINTE
	m.set_shader_parameter("dh", f["teinte"][0])
	m.set_shader_parameter("sat", f["teinte"][1])
	m.set_shader_parameter("val", f["teinte"][2] if vue else 0.0)
	t.material = m
	if not vue:
		t.modulate = Color(1, 1, 1, 0.55)
	return t


func _montrer(f: Dictionary) -> void:
	for n in _detail.get_children():
		n.queue_free()
	var vue := _vue(f)
	var nom := Label.new()
	nom.text = f["nom"] if vue else "???"
	nom.add_theme_font_size_override("font_size", 22)
	nom.add_theme_color_override("font_color", Style.OR_VIF)
	_detail.add_child(nom)
	if not vue:
		if _almanach(f):
			_ligne("Bête de nuit, d'après l'almanach de Soraya :", Color("c8c0f0"))
			_ligne(f["indice_nuit"], Style.PARCHEMIN)
		else:
			_ligne("Approche-toi d'une créature pour la noter ici.", Color("9a8a6c"))
		return
	var chemin := "res://assets/creatures_hd/%s.webp" % f["id"]
	if FileAccess.file_exists(chemin):
		# Le grand portrait peint, en tête de la page.
		var grand := TextureRect.new()
		grand.texture = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(chemin)))
		grand.custom_minimum_size = Vector2(300, 210)
		grand.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		grand.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		grand.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		grand.flip_h = true
		_detail.add_child(grand)
	_ligne("%s · %s" % [f["famille"], ELEMENTS.get(f["element"], f["element"])], Color("c9b48a"))
	var forts: Array = R.FORT.get(f["element"], []).map(func(e): return ELEMENTS.get(e, e))
	var craint: Array = []
	for el in R.FORT:
		if f["element"] in R.FORT[el]:
			craint.append(ELEMENTS.get(el, el))
	if not forts.is_empty():
		_ligne("Fort contre : " + ", ".join(forts), Color("8fd47a"))
	if not craint.is_empty():
		_ligne("Craint : " + ", ".join(craint), Color("e08a6a"))
	_ligne("Vit dans %s (%s), niveaux %d à %d." % [ZONES.get(f["zone"], f["zone"]), REGIONS.get(f.get("region", "hurlante"), ""),
		f["niveaux"][0], f["niveaux"][1]], Style.PARCHEMIN)
	if f.get("nuit", false):
		_ligne("Ne sort que la nuit.", Color("c8c0f0"))
	if f.has("perdu") and etat.has("lampe_allumee") and _vue(f):
		_ligne("Elle se tourne vers la lampe des porteurs, comme vers quelque chose qu'elle aurait perdu.", Color("9fc8ff"))
	var texte := Label.new()
	texte.text = f["texte"]
	texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texte.custom_minimum_size = Vector2(280, 0)
	texte.add_theme_font_size_override("font_size", 15)
	texte.add_theme_color_override("font_color", Style.PARCHEMIN)
	_detail.add_child(texte)
	_ligne("Apprivoisée" if _prise(f) else "Pas encore apprivoisée", Color("8fd47a") if _prise(f) else Color("9a8a6c"))


func _ligne(txt: String, couleur: Color) -> void:
	var l := Label.new()
	l.text = txt
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(280, 0)
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", couleur)
	_detail.add_child(l)


## Tous les onglets à la taille du plus grand : le panneau ne change pas de taille d'un onglet à l'autre.
func _egaliser() -> void:
	await get_tree().process_frame
	var dim := Vector2.ZERO
	for pg in _pages:
		dim = dim.max(pg.get_combined_minimum_size())
	for pg in _pages:
		pg.custom_minimum_size = dim


func _onglet(i: int, son := true) -> void:
	for k in _pages.size():
		_pages[k].visible = k == i
	_onglets[i].set_pressed_no_signal(true)
	if son:
		Style.jouer("avance", -10.0)


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.is_echo() and event.physical_keycode == KEY_TAB:
		get_viewport().set_input_as_handled()
		for k in _pages.size():
			if _pages[k].visible:
				_onglet((k + 1) % _pages.size())
				break
		return
	if event is InputEventKey and event.is_pressed() and not event.is_echo() \
			and (event.physical_keycode == KEY_ESCAPE or event.physical_keycode == Touches.touche("bestiaire")):
		get_viewport().set_input_as_handled()
		Style.jouer("fermer")
		ferme.emit()
		queue_free()
