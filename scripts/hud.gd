extends CanvasLayer
## Interface en jeu : carte ronde (coin haut droit) et son bouton de menu, grand plan (M),
## bandeau du lieu, indices et menu d'options. Tout est placé par ancres : suit la taille de la fenêtre.

signal sauvegarder
signal quitter
signal accueil          # retour au feu de camp (changer de partie sans quitter le jeu)
signal apparence_demande  # changer d'allure (et de portrait de combat) en cours de partie
signal etabli_demande    # l'établi portatif, depuis le menu
signal vol_demande(palier: int)
signal testeur_demande   # le mode testeur (jeu lancé en DEBUG seulement)
signal teleporter(pos_px: Vector2)          # testeur : clic droit sur le plan
signal voyager_vers(region: String)         # testeur : clic sur une région de la carte du monde

const DIAMETRE := 196.0
const TUILES_VUES := 56.0
const PanneauCommandes = preload("res://scripts/panneau_commandes.gd")

var ile
var carte: TextureRect
var plan: PanelContainer
var monde_vue: Control
var bandeau: Label
var indice: Label
var qui: Label
var menu: PanelContainer
var _lettres: Array = []      # [Label, action] : la touche écrite sur chaque bouton de la carte
var _commandes = null
var journal: PanelContainer
var journal_texte: RichTextLabel
var message: Label
var message_boite: HBoxContainer
var message_icone: TextureRect
signal journal_demande
signal meta_journal(meta: String)     # un lien cliqué dans le journal (porter un titre)
var pages_journal := {}               # « Quêtes », « Hauts faits », « Zones » : le texte de chaque onglet
signal sac_demande


var plan_vue: Control      # le plan de la région, zoomable (plan_region.gd)
var bouton_testeur: Button
var boutons_vol: Array = []  # testeur : essayer un palier du vol de Ressac


## Redessine la carte du coin et le grand plan (un sentier vient d'être appris, par exemple).
func maj_carte() -> void:
	var tex := ImageTexture.create_from_image(ile.carte_mini())
	carte.texture = tex
	plan_vue.maj_traces()


func preparer(p_ile, titre: String) -> void:
	ile = p_ile
	var tex := ImageTexture.create_from_image(ile.carte_mini())

	# Carte ronde
	carte = TextureRect.new()
	carte.texture = tex
	carte.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	carte.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	carte.stretch_mode = TextureRect.STRETCH_SCALE
	var m := ShaderMaterial.new()
	m.shader = preload("res://scripts/carte_ronde.gdshader")
	m.set_shader_parameter("etendue", Vector2(TUILES_VUES / ile.W, TUILES_VUES / ile.H))
	carte.material = m
	carte.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	carte.offset_left = -DIAMETRE - 14
	carte.offset_right = -14
	carte.offset_top = 14
	carte.offset_bottom = 14 + DIAMETRE
	add_child(carte)
	var moi := ColorRect.new()
	moi.color = Color("e01818")
	moi.size = Vector2(6, 6)
	moi.position = Vector2(DIAMETRE / 2 - 3, DIAMETRE / 2 - 3)
	carte.add_child(moi)

	# Trois boutons à icône, accrochés au bas de la carte ronde : menu, journal, plan.
	var rangee := HBoxContainer.new()
	rangee.add_theme_constant_override("separation", 6)
	rangee.position = Vector2(DIAMETRE / 2 - 117, DIAMETRE - 10)
	carte.add_child(rangee)
	for e in [["menu", "Menu d'options", "", basculer_menu],
			["journal", "Journal des quêtes", "journal", func(): journal_demande.emit()],
			["sac", "Sac", "sac", func(): sac_demande.emit()],
			["plan", "Plan de l'île", "plan", basculer_plan]]:
		var b := Button.new()
		b.icon = Style.icone(e[0])
		b.custom_minimum_size = Vector2(44, 44)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 28)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(e[3])
		var touche := Label.new()
		_lettres.append([touche, e[2], b, e[1]])
		touche.add_theme_font_size_override("font_size", 11)
		touche.add_theme_color_override("font_color", Style.OR_VIF)
		touche.add_theme_color_override("font_outline_color", Color("1a120b"))
		touche.add_theme_constant_override("outline_size", 4)
		touche.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		touche.offset_left = -30
		touche.offset_top = -17
		touche.offset_right = -4
		touche.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		b.add_child(touche)
		rangee.add_child(b)

	# Grand plan
	plan = _panneau()
	var boite := VBoxContainer.new()
	boite.add_theme_constant_override("separation", 8)
	plan.add_child(boite)
	var onglets := HBoxContainer.new()
	onglets.add_theme_constant_override("separation", 6)
	boite.add_child(onglets)
	plan_vue = preload("res://scripts/plan_region.gd").new()
	plan_vue.preparer(ile)
	plan_vue.teleporter.connect(func(p): teleporter.emit(p))
	boite.add_child(plan_vue)
	# Le monde : la carte des cartographes, avec les blocs de l'Illgarde.
	monde_vue = preload("res://scripts/carte_monde.gd").new()
	monde_vue.preparer(str(ile.get("region")))
	monde_vue.voyager_vers.connect(func(r): voyager_vers.emit(r))
	monde_vue.visible = false
	boite.add_child(monde_vue)
	for o in [["Cette région", "plan", false], ["Le monde", "lieu", true]]:
		var b := Button.new()
		b.text = o[0]
		b.icon = Style.icone(o[1])
		b.custom_minimum_size = Vector2(170, 36)
		var vers_monde: bool = o[2]
		b.pressed.connect(func():
			montrer_monde(vers_monde)
			Style.jouer("clic"))
		onglets.add_child(b)
	plan.visible = false
	add_child(_centre(plan))

	bandeau = _etiquette(26)
	bandeau.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	bandeau.offset_left = -360
	bandeau.offset_right = 360
	bandeau.offset_top = 22
	bandeau.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(bandeau)

	qui = _etiquette(16)
	qui.position = Vector2(16, 12)
	qui.text = titre
	add_child(qui)


	indice = _etiquette(18)
	indice.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	indice.offset_left = -300
	indice.offset_right = 300
	indice.offset_top = -120
	indice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(indice)

	message_boite = HBoxContainer.new()
	message_boite.alignment = BoxContainer.ALIGNMENT_CENTER
	message_boite.add_theme_constant_override("separation", 8)
	message_boite.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	message_boite.offset_left = -360
	message_boite.offset_right = 360
	message_boite.offset_top = 62
	message_boite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	message_boite.modulate.a = 0.0
	add_child(message_boite)
	message_icone = TextureRect.new()
	message_icone.custom_minimum_size = Vector2(34, 34)
	message_icone.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	message_boite.add_child(message_icone)
	message = _etiquette(18)
	message_boite.add_child(message)

	# Menu d'options
	menu = _panneau()
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	menu.add_child(col)
	var t := _etiquette(24)
	t.text = "Menu"
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(t)
	for e in [["Reprendre", basculer_menu, "menu"], ["Sauvegarder", func(): sauvegarder.emit(), "sauver"],
			["Établi portatif", func(): etabli_demande.emit(), "lingot_fer"], ["Apparence", func(): apparence_demande.emit(), "equipement/tunique"],
			["Commandes", _ouvrir_commandes, "clavier"], ["Retour à l'accueil", func(): accueil.emit(), "veilleuse"], ["Quitter le jeu", func(): quitter.emit(), "quitter"]]:
		var b := Button.new()
		b.text = e[0]
		b.icon = Style.icone(e[2])
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(240, 42)
		b.pressed.connect(e[1])
		col.add_child(b)
	# Le mode testeur : seulement quand le jeu tourne en DEBUG (depuis l'éditeur), jamais chez un joueur.
	if OS.is_debug_build():
		bouton_testeur = Button.new()
		bouton_testeur.text = "Mode testeur : non"
		bouton_testeur.icon = Style.icone("lieu")
		bouton_testeur.alignment = HORIZONTAL_ALIGNMENT_LEFT
		bouton_testeur.custom_minimum_size = Vector2(240, 42)
		bouton_testeur.pressed.connect(func(): testeur_demande.emit())
		col.add_child(bouton_testeur)
		for n in 2:
			var b := Button.new()
			b.text = ["Vol 1 : les falaises", "Vol 2 : la tempête"][n]
			b.icon = Style.icone("dragon")
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.custom_minimum_size = Vector2(240, 42)
			b.visible = false
			b.pressed.connect(func(): vol_demande.emit(n))
			col.add_child(b)
			boutons_vol.append(b)
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 8)
	var nm := _etiquette(16)
	nm.text = "Musique"
	ligne.add_child(nm)
	var curseur := HSlider.new()
	curseur.min_value = 0.0
	curseur.max_value = 1.0
	curseur.step = 0.05
	curseur.value = Style.volume_musique
	curseur.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	curseur.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	curseur.value_changed.connect(Style.regler_musique)
	ligne.add_child(curseur)
	col.add_child(ligne)
	menu.visible = false
	add_child(_centre(menu))

	journal = _panneau()
	journal.custom_minimum_size = Vector2(560, 360)
	var jc := VBoxContainer.new()
	journal.add_child(jc)
	var jt := _etiquette(24)
	jt.text = "Journal"
	jc.add_child(jt)
	# Les onglets du journal : les quêtes, les hauts faits, les zones.
	var jo := HBoxContainer.new()
	jo.add_theme_constant_override("separation", 6)
	for nom in ["Quêtes", "Hauts faits", "Zones", "Lectures", "Routes", "Ciel", "Carnet"]:
		var b := Button.new()
		b.text = nom
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func(): _page_journal(nom))
		jo.add_child(b)
	jc.add_child(jo)
	journal_texte = RichTextLabel.new()
	journal_texte.meta_clicked.connect(func(m): meta_journal.emit(str(m)))
	journal_texte.bbcode_enabled = true
	journal_texte.add_theme_constant_override("table_v_separation", 8)    # l'onglet « Ciel » : de l'air entre les constellations
	journal_texte.add_theme_constant_override("table_h_separation", 10)
	journal_texte.size_flags_vertical = Control.SIZE_EXPAND_FILL
	journal_texte.add_theme_font_size_override("normal_font_size", 17)
	journal_texte.add_theme_font_size_override("bold_font_size", 18)
	journal_texte.add_theme_color_override("default_color", Color("f3e6c4"))
	jc.add_child(journal_texte)
	var jf := _etiquette(13)
	jf.text = "Échap : fermer"
	_lettres.append([jf, "journal", null, ""])
	jc.add_child(jf)
	journal.visible = false
	add_child(_centre(journal))
	Touches.change.connect(_ecrire_touches)
	_ecrire_touches()


func _centre(c: Control) -> CenterContainer:
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cc.add_child(c)
	return cc


func _panneau() -> PanelContainer:
	return PanelContainer.new()


func _etiquette(taille: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", Color("f3e6c4"))
	l.add_theme_color_override("font_outline_color", Color("2a1d14"))
	l.add_theme_constant_override("outline_size", 6)
	return l


func basculer_menu() -> void:
	menu.visible = not menu.visible
	Style.jouer("ouvrir" if menu.visible else "fermer")
	_apparaitre(menu)
	if menu.visible:
		(menu.get_child(0).get_child(1) as Button).grab_focus()


func basculer_journal(texte: String, pages := {}) -> void:
	journal.visible = not journal.visible
	journal_texte.text = texte
	pages_journal = pages
	Style.jouer("ouvrir" if journal.visible else "fermer")
	_apparaitre(journal)


func _page_journal(nom: String) -> void:
	if pages_journal.has(nom):
		journal_texte.text = pages_journal[nom]
		Style.jouer("ouvrir", -8.0)


## La bannière dorée d'un haut fait : elle descend du haut de l'écran, reste un instant, remonte.
func haut_fait(nom: String, texte: String, titre: String) -> void:
	var p := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color("2a1d14ee")
	st.border_color = Color("e8c27a")
	st.set_border_width_all(3)
	st.set_corner_radius_all(10)
	st.content_margin_left = 22
	st.content_margin_right = 22
	st.content_margin_top = 10
	st.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", st)
	var v := VBoxContainer.new()
	p.add_child(v)
	var a := _etiquette(14)
	a.text = "★  Haut fait  ★"
	a.add_theme_color_override("font_color", Color("e8c27a"))
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(a)
	var b := _etiquette(22)
	b.text = nom
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(b)
	var c := _etiquette(14)
	c.text = texte + ("\nTitre débloqué : %s" % titre if titre != "" else "")
	c.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(c)
	add_child(p)
	await get_tree().process_frame
	var largeur := get_viewport().get_visible_rect().size.x
	p.position = Vector2((largeur - p.size.x) / 2.0, -p.size.y - 10)
	Style.jouer("quete", -2.0)
	var tw := create_tween()
	tw.tween_property(p, "position:y", 70.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(3.2)
	tw.tween_property(p, "position:y", -p.size.y - 10, 0.4)
	tw.tween_callback(p.queue_free)


## Le grand plan montre la région (la carte du jeu) ou le monde (la carte des cartographes).
func montrer_monde(oui: bool) -> void:
	monde_vue.visible = oui
	plan_vue.visible = not oui


func basculer_plan() -> void:
	plan.visible = not plan.visible
	if plan.visible:
		plan_vue.recadrer()
		plan_vue.garnir_niveau()
	Style.jouer("ouvrir" if plan.visible else "fermer")
	_apparaitre(plan)


func suivre(pos_px: Vector2) -> void:
	var tuile: Vector2 = pos_px / float(ile.T)
	(carte.material as ShaderMaterial).set_shader_parameter("centre", Vector2(tuile.x / ile.W, tuile.y / ile.H))
	plan_vue.suivre(pos_px)


func lieu(nom: String) -> void:
	bandeau.text = nom
	bandeau.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(2.5)
	tw.tween_property(bandeau, "modulate:a", 0.0, 1.0)


func dire(texte: String, icone := "") -> void:
	message.text = texte
	# Un message long passe à la ligne dans la largeur du bandeau (sans glisser sous la carte ronde),
	# et reste affiché plus longtemps, le temps de le lire ; un court reste sur une ligne, centré.
	var long := texte.length() > 64
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if long else TextServer.AUTOWRAP_OFF
	message.custom_minimum_size.x = 620.0 if long else 0.0
	message_icone.texture = Style.icone(icone) if icone != "" else null
	message_icone.visible = icone != ""
	message_boite.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(2.4 + maxf(0.0, texte.length() - 64) / 30.0)
	tw.tween_property(message_boite, "modulate:a", 0.0, 0.8)


## Petite apparition d'un panneau : il grossit légèrement en se dévoilant.
func _apparaitre(p: Control) -> void:
	if not p.visible:
		return
	p.pivot_offset = p.size / 2
	p.scale = Vector2(0.94, 0.94)
	p.modulate.a = 0.0
	var tw := create_tween().set_parallel().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(p, "scale", Vector2.ONE, 0.16)
	tw.tween_property(p, "modulate:a", 1.0, 0.1)


func ouvert() -> bool:
	return menu.visible or plan.visible or journal.visible or commandes_ouvertes()


func commandes_ouvertes() -> bool:
	return _commandes != null and is_instance_valid(_commandes)


func _ouvrir_commandes() -> void:
	if commandes_ouvertes():
		return
	menu.visible = false
	_commandes = PanneauCommandes.new()
	add_child(_commandes)
	Style.jouer("ouvrir")
	await _commandes.ferme
	_commandes = null
	basculer_menu()


## Les touches écrites dans l'interface suivent les choix du joueur (menu → Commandes).
func _ecrire_touches() -> void:
	for l in _lettres:
		var lab: Label = l[0]
		if l[2] == null:
			lab.text = "%s ou Échap : fermer" % Touches.nom(l[1])
			continue
		var nom := "Échap" if l[1] == "" else Touches.nom(l[1])
		lab.text = nom
		(l[2] as Button).tooltip_text = "%s (%s)" % [l[3], nom]


## Le mode testeur allumé ou éteint : le plan téléporte, la carte du monde fait voyager partout.
func mettre_testeur(oui: bool) -> void:
	plan_vue.mettre_testeur(oui)
	monde_vue.testeur = oui
	for c in monde_vue.find_children("*", "Control", true, false):
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE    # le clic va à la carte elle-même
	if bouton_testeur:
		bouton_testeur.text = "Mode testeur : " + ("oui" if oui else "non")
		for b in boutons_vol:
			b.visible = oui
