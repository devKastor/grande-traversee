extends CanvasLayer
## La fiche de l'aventurier (touche C), en cinq onglets (Aventurier, Équipe, Équipement, Peuples, Cortège ; tous de la même hauteur) :
## « Aventurier » (portrait, niveau, expérience, statistiques, attributs à répartir, attaques de la classe)
## et « Équipe » (ordre de combat, détail des créatures, échange avec le ranch). Tab passe d'un onglet à l'autre.

signal ferme

const R = preload("res://scripts/regles_combat.gd")
const Personnage = preload("res://scripts/personnage.gd")
const OngletEquipe = preload("res://scripts/onglet_equipe.gd")
const OngletEquipement = preload("res://scripts/onglet_equipement.gd")
const Equipement = preload("res://scripts/equipement.gd")
const ELEMENTS := {"feu": "Feu", "air": "Air", "lumiere": "Lumière", "plante": "Plante", "terre": "Terre",
	"poison": "Poison", "esprit": "Esprit", "neutre": "Neutre"}

var donnees: Dictionary
var etat: Dictionary
var metiers_etat: Dictionary = {}   # l'état des quêtes, où vivent les rangs des métiers
const Metiers = preload("res://scripts/metiers.gd")
var _stats: VBoxContainer
var _attributs: VBoxContainer
var _metiers: VBoxContainer    # sous les attributs, à droite : la fiche tient dans l'écran
var _points: Label
var _niveau: Label
var _xp: ProgressBar
var _xp_texte: Label
var _pages: Array = []
var _onglets: Array = []


func ouvrir(p_donnees: Dictionary, p_etat: Dictionary, equipe: Array = [], ranch: Array = [],
		fiches: Dictionary = {}, a_ranch := false, onglet := 0) -> void:
	donnees = p_donnees
	etat = p_etat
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
	var cadre := VBoxContainer.new()
	cadre.add_theme_constant_override("separation", 12)
	cadre.custom_minimum_size = Vector2(740, 0)    # même largeur pour les deux onglets : le panneau ne saute pas
	p.add_child(cadre)
	var barre := HBoxContainer.new()
	barre.add_theme_constant_override("separation", 6)
	cadre.add_child(barre)
	var groupe := ButtonGroup.new()
	for i in 5:
		var o := Button.new()
		o.text = ["Aventurier", "Équipe (%d)" % equipe.size(), "Équipement", "Peuples", "Cortège"][i]
		o.toggle_mode = true
		o.button_group = groupe
		o.focus_mode = Control.FOCUS_NONE
		o.custom_minimum_size = Vector2(140, 36)
		o.pressed.connect(_onglet.bind(i))
		barre.add_child(o)
		_onglets.append(o)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	col.custom_minimum_size = Vector2(0, 420)
	col.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cadre.add_child(col)
	var page_equipe = OngletEquipe.new()
	cadre.add_child(page_equipe)
	page_equipe.quetes = metiers_etat    # les potions du sac, pour soigner hors combat
	page_equipe.preparer(equipe, ranch, fiches, a_ranch)
	var page_equipement = OngletEquipement.new()
	cadre.add_child(page_equipement)
	page_equipement.preparer(etat)
	var page_peuples = preload("res://scripts/onglet_peuples.gd").new()
	page_peuples.quetes = metiers_etat
	cadre.add_child(page_peuples)
	var page_cortege = preload("res://scripts/onglet_cortege.gd").new()
	page_cortege.quetes = metiers_etat
	page_cortege.equipe = equipe
	page_cortege.fiches = fiches
	cadre.add_child(page_cortege)
	_pages = [col, page_equipe, page_equipement, page_peuples, page_cortege]

	# En-tête : portrait en pied dans un médaillon, nom, classe, niveau et expérience.
	var tete := HBoxContainer.new()
	tete.add_theme_constant_override("separation", 16)
	col.add_child(tete)
	var medaillon := PanelContainer.new()
	var m := Style.boite(Color(0, 0, 0, 0.35), Style.OR, 2, 8)
	m.set_content_margin_all(4)
	medaillon.add_theme_stylebox_override("panel", m)
	tete.add_child(medaillon)
	var cont := SubViewportContainer.new()
	cont.stretch = true
	cont.stretch_shrink = 2
	cont.custom_minimum_size = Vector2(128, 128)
	cont.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	medaillon.add_child(cont)
	var vue := SubViewport.new()
	vue.transparent_bg = true
	vue.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	cont.add_child(vue)
	var corps = Personnage.new()
	corps.appliquer(donnees)
	corps.marche = true
	corps.position = Vector2(32, 60)
	vue.add_child(corps)

	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 4)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tete.add_child(info)
	var nom := Label.new()
	nom.text = str(donnees.get("nom", "Aventurier"))
	nom.add_theme_font_size_override("font_size", 26)
	nom.add_theme_color_override("font_color", Style.OR_VIF)
	info.add_child(nom)
	var classe := Label.new()
	classe.text = str(donnees.get("classe_nom", str(donnees.get("classe", "")).capitalize()))
	classe.add_theme_font_size_override("font_size", 16)
	classe.add_theme_color_override("font_color", Color("c9b48a"))
	info.add_child(classe)
	_niveau = Label.new()
	_niveau.add_theme_font_size_override("font_size", 18)
	info.add_child(_niveau)
	_xp = ProgressBar.new()
	_xp.show_percentage = false
	_xp.custom_minimum_size = Vector2(260, 12)
	_xp.add_theme_stylebox_override("background", Style.boite(Color(0, 0, 0, 0.5), Color("3a2c1e"), 1, 4))
	_xp.add_theme_stylebox_override("fill", Style.boite(Color("6fa8dc"), Color("9cc8f0"), 1, 4))
	info.add_child(_xp)
	_xp_texte = Label.new()
	_xp_texte.add_theme_font_size_override("font_size", 13)
	_xp_texte.add_theme_color_override("font_color", Color("9a8a6c"))
	info.add_child(_xp_texte)

	# Corps : statistiques à gauche, attributs à droite.
	var corps_fiche := HBoxContainer.new()
	corps_fiche.add_theme_constant_override("separation", 28)
	col.add_child(corps_fiche)
	_stats = VBoxContainer.new()
	_stats.custom_minimum_size = Vector2(220, 0)
	corps_fiche.add_child(_stats)
	var droite := VBoxContainer.new()
	droite.add_theme_constant_override("separation", 6)
	corps_fiche.add_child(droite)
	_points = Label.new()
	_points.add_theme_font_size_override("font_size", 16)
	droite.add_child(_points)
	_attributs = VBoxContainer.new()
	_attributs.add_theme_constant_override("separation", 6)
	droite.add_child(_attributs)
	_metiers = VBoxContainer.new()
	_metiers.add_theme_constant_override("separation", 6)
	_metiers.custom_minimum_size = Vector2(380, 0)
	droite.add_child(_metiers)

	var aide := Label.new()
	aide.text = Touches.texte("Tab : changer d'onglet   ·   {aventurier} ou Échap : fermer")
	aide.add_theme_font_size_override("font_size", 13)
	aide.add_theme_color_override("font_color", Color("9a8a6c"))
	cadre.add_child(aide)
	Style.jouer("ouvrir")
	p.pivot_offset = p.size / 2.0
	p.modulate.a = 0.0
	create_tween().tween_property(p, "modulate:a", 1.0, 0.15)
	_maj()
	for k in range(1, _pages.size()):
		_pages[k]._maj()
	_onglet(onglet, false)
	_egaliser.call_deferred()


## Tous les onglets à la hauteur du plus haut : le panneau garde sa taille d'un onglet à l'autre.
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
	if i >= 1:
		_pages[i]._maj()
	else:
		_maj()


func _maj() -> void:
	var niv := int(etat.get("niveau", 1))
	var a := R.aventurier(str(donnees.get("nom", "")), str(donnees.get("classe", "mage")), niv,
		int(etat.get("pv", -1)), etat.get("attributs", {}), Equipement.bonus(etat))
	_niveau.text = "Niveau %d" % niv
	_xp.max_value = R.seuil(niv)
	_xp.value = int(etat.get("xp", 0))
	_xp_texte.text = "%d / %d points d'expérience" % [int(etat.get("xp", 0)), R.seuil(niv)]

	for c in _stats.get_children():
		_stats.remove_child(c)
		c.queue_free()
	_titre(_stats, "Statistiques")
	_ligne(_stats, "Points de vie", "%d / %d" % [a["pv"], a["pv_max"]])
	_ligne(_stats, "Attaque", str(a["attaque"]))
	_ligne(_stats, "Défense", str(a["defense"]))
	_ligne(_stats, "Vitesse", str(a["vitesse"]))
	_titre(_stats, "Attaques")
	for att in a["attaques"]:
		var detail := "soigne" if att[1] == "soin" else "%s · %d" % [ELEMENTS.get(att[1], att[1]), att[2]]
		_ligne(_stats, att[0], detail)
	for suite in R.CLASSES_APPRISES.get(str(donnees.get("classe", "")), []):
		if niv < int(suite[0]):
			var l := _ligne(_stats, "Niveau %d : %s" % [suite[0], suite[1][0]], "%s · %d" % [ELEMENTS.get(suite[1][1], suite[1][1]), suite[1][2]])
			l.modulate = Color(1, 1, 1, 0.5)
			break
	var comp: Dictionary = R.COMPETENCES.get(str(donnees.get("classe", "")), {})
	if not comp.is_empty():
		_titre(_stats, "Compétence")
		var debloquee := niv >= R.NIVEAU_COMPETENCE
		_ligne(_stats, "★ " + comp["nom"], "" if debloquee else "niveau %d" % R.NIVEAU_COMPETENCE)
		var t := Label.new()
		t.text = comp["texte"] + (" Une fois par combat." if debloquee else "")
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.custom_minimum_size = Vector2(220, 0)
		t.add_theme_font_size_override("font_size", 13)
		t.add_theme_color_override("font_color", Color("9a8a6c") if debloquee else Color("6a5c48"))
		_stats.add_child(t)
	for c in _metiers.get_children():
		_metiers.remove_child(c)
		c.queue_free()
	_titre(_metiers, "Métiers")
	for m in Metiers.METIERS:
		var r := Metiers.rang(metiers_etat, m)
		var xp := int(metiers_etat.get(m + "_xp", 0))
		var droite := "à apprendre"
		if r >= 3:
			droite = "maître"
		elif r >= 1:
			droite = "%s · %d/%d" % [Metiers.RANGS[r], xp, Metiers.SEUILS[r + 1]]
		var l := _ligne(_metiers, Metiers.METIERS[m], droite)
		l.tooltip_text = Metiers.texte(metiers_etat, m)
		if r == 0:
			l.modulate = Color(1, 1, 1, 0.5)

	var points := int(etat.get("points", 0))
	_points.text = ("%d point%s à répartir" % [points, "s" if points > 1 else ""]) if points > 0 else "Aucun point à répartir"
	_points.add_theme_color_override("font_color", Style.OR_VIF if points > 0 else Color("9a8a6c"))
	for c in _attributs.get_children():
		c.queue_free()
	var premier: Button = null
	for at in R.ATTRIBUTS:
		var ligne := HBoxContainer.new()
		ligne.add_theme_constant_override("separation", 8)
		_attributs.add_child(ligne)
		var n := Label.new()
		n.text = at[1]
		n.custom_minimum_size = Vector2(110, 0)
		n.tooltip_text = at[2]
		n.mouse_filter = Control.MOUSE_FILTER_PASS
		ligne.add_child(n)
		var v := Label.new()
		v.text = str(int(etat.get("attributs", {}).get(at[0], 0)))
		v.custom_minimum_size = Vector2(30, 0)
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		v.add_theme_color_override("font_color", Style.OR_VIF)
		ligne.add_child(v)
		var b := Button.new()
		b.text = "+"
		b.custom_minimum_size = Vector2(34, 30)
		b.disabled = points <= 0
		b.tooltip_text = at[2]
		b.pressed.connect(_ajouter.bind(at[0]))
		ligne.add_child(b)
		var effet := Label.new()
		effet.text = at[2]
		effet.add_theme_font_size_override("font_size", 13)
		effet.add_theme_color_override("font_color", Color("9a8a6c"))
		ligne.add_child(effet)
		if premier == null and not b.disabled:
			premier = b
	if premier and _pages[0].visible:
		premier.grab_focus.call_deferred()


func _ajouter(cle: String) -> void:
	if int(etat.get("points", 0)) <= 0:
		return
	var attr: Dictionary = etat.get("attributs", {})
	attr[cle] = int(attr.get(cle, 0)) + 1
	etat["attributs"] = attr
	etat["points"] = int(etat["points"]) - 1
	# Un point d'endurance soigne aussi les points de vie qu'il ajoute, sans dépasser le maximum.
	if cle == "endurance" and etat.has("pv"):
		etat["pv"] = int(etat["pv"]) + 4
	Style.jouer("quete", -8.0)
	_maj()


func _titre(ou: VBoxContainer, txt: String) -> void:
	var t := Label.new()
	t.text = txt
	t.add_theme_font_size_override("font_size", 15)
	t.add_theme_color_override("font_color", Style.OR)
	ou.add_child(t)


func _ligne(ou: VBoxContainer, gauche: String, droite: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	var g := Label.new()
	g.text = gauche
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(g)
	var d := Label.new()
	d.text = droite
	d.add_theme_color_override("font_color", Style.PARCHEMIN)
	h.add_child(d)
	ou.add_child(h)
	return h


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.is_echo() and event.physical_keycode == KEY_TAB:
		get_viewport().set_input_as_handled()
		var actuel := 0
		for k in _pages.size():
			if _pages[k].visible:
				actuel = k
		_onglet((actuel + 1) % _pages.size())
		return
	if event is InputEventKey and event.is_pressed() and not event.is_echo() \
			and (event.physical_keycode == KEY_ESCAPE or event.physical_keycode == Touches.touche("aventurier")):
		get_viewport().set_input_as_handled()
		Style.jouer("fermer")
		ferme.emit()
		queue_free()
