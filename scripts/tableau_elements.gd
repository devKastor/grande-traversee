extends VBoxContainer
## Le tableau des éléments (bestiaire, onglet « Éléments ») : qui frappe fort qui, et ce que
## chaque classe d'aventurier apporte. Lu dans regles_combat.gd : il suit les règles d'elles-mêmes.

const R = preload("res://scripts/regles_combat.gd")
const ORDRE: Array = R.ORDRE_ELEMENTS
const NOMS: Dictionary = R.NOMS_ELEMENTS
const NOMS_CLASSES := {"mage": "Mage", "pretre": "Prêtre", "barde": "Barde", "barbare": "Barbare",
	"paladin": "Paladin", "assassin": "Assassin", "archer": "Archer"}
const VERT := Color("5fae4e")
const ROUGE := Color("b8503a")
const GRIS := Color("9a8a6c")


func _ready() -> void:
	add_theme_constant_override("separation", 10)
	var deux := HBoxContainer.new()
	deux.add_theme_constant_override("separation", 28)
	add_child(deux)
	deux.add_child(_grille())
	deux.add_child(_classes())


func _grille() -> Control:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	_petit(col, "Ligne : l'élément de l'attaque. Colonne : celui de la cible.", Color("c9b48a"))
	var g := GridContainer.new()
	g.columns = ORDRE.size() + 1
	g.add_theme_constant_override("h_separation", 2)
	g.add_theme_constant_override("v_separation", 2)
	col.add_child(g)
	g.add_child(Control.new())
	for cible in ORDRE:
		g.add_child(_icone(cible, "Cible : " + NOMS[cible], 22))
	for att in ORDRE:
		g.add_child(_icone(att, "Attaque : " + NOMS[att], 22))
		for cible in ORDRE:
			g.add_child(_case(R.efficacite(att, cible), att, cible))
	var legende := HBoxContainer.new()
	legende.add_theme_constant_override("separation", 14)
	col.add_child(legende)
	for l in [[VERT, "+  très efficace (×1,5)"], [ROUGE, "−  peu efficace (×0,67)"], [Color(0, 0, 0, 0.3), "normal (×1)"]]:
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 5)
		var c := ColorRect.new()
		c.color = l[0]
		c.custom_minimum_size = Vector2(14, 14)
		c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		h.add_child(c)
		_petit(h, l[1], Style.PARCHEMIN)
		legende.add_child(h)
	return col


func _case(e: float, att: String, cible: String) -> Control:
	var p := PanelContainer.new()
	var fond := Color(0, 0, 0, 0.3)
	var txt := ""
	if e > 1.0:
		fond = VERT
		txt = "+"    # seize éléments : des signes au lieu des chiffres, la légende les explique
	elif e < 1.0:
		fond = ROUGE
		txt = "−"
	var st: StyleBox = Style.boite(fond, fond.lightened(0.2) if txt != "" else Color(1, 1, 1, 0.06), 1, 3)
	st.set_content_margin_all(0)    # seize lignes : la case garde sa taille, sans marge autour du signe
	p.add_theme_stylebox_override("panel", st)
	p.custom_minimum_size = Vector2(26, 22)
	p.tooltip_text = "%s contre %s : %s" % [NOMS[att], NOMS[cible], "très efficace" if e > 1.0 else ("peu efficace" if e < 1.0 else "normal")]
	var l := Label.new()
	l.text = txt
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 13)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.add_child(l)
	return p


## Chaque classe : les éléments de ses attaques (niveau 10) et ce contre quoi elles frappent fort.
func _classes() -> Control:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	var t := Label.new()
	t.text = "Les classes"
	t.add_theme_font_size_override("font_size", 16)
	t.add_theme_color_override("font_color", Style.OR)
	col.add_child(t)
	for classe in R.CLASSES:
		var elements: Array = []
		for a in R.attaques_classe(classe, 10):
			if a[1] in ORDRE and not a[1] in elements:
				elements.append(a[1])
		var forts: Array = []
		for el in elements:
			for cible in R.FORT.get(el, []):
				if not cible in forts:
					forts.append(cible)
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 4)
		col.add_child(h)
		var n := Label.new()
		n.text = NOMS_CLASSES.get(classe, classe)
		n.custom_minimum_size = Vector2(82, 0)
		h.add_child(n)
		for el in elements:
			h.add_child(_icone(el, "Attaque " + NOMS[el], 20))
		var fl := Label.new()
		fl.text = "  fort contre"
		fl.add_theme_font_size_override("font_size", 12)
		fl.add_theme_color_override("font_color", GRIS)
		h.add_child(fl)
		for el in forts:
			h.add_child(_icone(el, NOMS[el], 20))
	_petit(col, "L'aventurier n'a pas d'élément : aucune attaque ne le blesse plus qu'une autre, mais ses coups neutres ne profitent d'aucune faiblesse.", GRIS, 330)
	_petit(col, "Les attaques apprises élargissent ce qu'une créature peut frapper fort : la Braisille apprend une attaque de terre, par exemple.", GRIS, 330)
	return col


func _icone(el: String, aide: String, taille := 26) -> TextureRect:
	var t := TextureRect.new()
	t.texture = Style.icone_element(el)
	t.custom_minimum_size = Vector2(taille, taille)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	t.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR    # médaillons peints, réduits en douceur
	t.tooltip_text = aide
	return t


func _petit(ou: Container, txt: String, couleur: Color, largeur := 0) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", couleur)
	if largeur > 0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(largeur, 0)
	ou.add_child(l)
	return l
