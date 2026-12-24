extends CanvasLayer
## Le sac (touche I) et la boutique de la Halle : cases d'objets, places verrouillées, pièces.

signal ferme

const Sac = preload("res://scripts/sac.gd")
const PRIX_POTION := 10

var etat: Dictionary
var boutique := false
var nom_boutique := "La Halle des Exilés"
var aventurier: Dictionary = {}
var surcout := 1.0              # 1,5 pour un aventurier marqué : les marchands se méfient
var matieres: Array = []        # des matières à vendre : [clé du sac, nom, prix, icône]
var ventes: Array = []          # l'équipement à vendre : [pièce, prix]
const Equipement = preload("res://scripts/equipement.gd")
var _grille: GridContainer
var _pieces: Label
var _achats: VBoxContainer


func ouvrir(p_etat: Dictionary, p_boutique := false) -> void:
	etat = p_etat
	boutique = p_boutique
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
	titre.text = nom_boutique if boutique else "Ton sac"
	titre.add_theme_font_size_override("font_size", 26)
	titre.add_theme_color_override("font_color", Color("f0cf7f"))
	titre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tete.add_child(titre)
	if boutique and surcout > 1.0:
		var mefiance := Label.new()
		mefiance.text = "La marque de la Brèche se voit : ici, tout coûte la moitié plus cher."
		mefiance.add_theme_font_size_override("font_size", 14)
		mefiance.add_theme_color_override("font_color", Color("d98a8a"))
		col.add_child(mefiance)
	var piece := TextureRect.new()
	piece.texture = Style.icone("piece")
	piece.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	tete.add_child(piece)
	_pieces = Label.new()
	_pieces.add_theme_font_size_override("font_size", 20)
	tete.add_child(_pieces)
	_grille = GridContainer.new()
	_grille.columns = 6
	_grille.add_theme_constant_override("h_separation", 8)
	_grille.add_theme_constant_override("v_separation", 8)
	col.add_child(_grille)
	_achats = VBoxContainer.new()
	_achats.add_theme_constant_override("separation", 8)
	col.add_child(_achats)
	var aide := Label.new()
	aide.text = ("Échap : partir" if boutique else Touches.texte("{sac} ou Échap : fermer"))
	aide.add_theme_font_size_override("font_size", 13)
	aide.add_theme_color_override("font_color", Color("9a8a6c"))
	col.add_child(aide)
	Style.jouer("ouvrir")
	_maj()


func _maj() -> void:
	_pieces.text = " %d" % int(etat.get("pieces", 0))
	for c in _grille.get_children():
		c.queue_free()
	var cases: Array = []
	for o in Sac.OBJETS:
		var q := int(etat.get(o[0], 0))
		while q > 0:
			cases.append([o, mini(q, Sac.PAR_PLACE)])
			q -= Sac.PAR_PLACE
	for k in Sac.PLACES_MAX:
		var case := PanelContainer.new()
		case.custom_minimum_size = Vector2(72, 72)
		var s := StyleBoxFlat.new()
		s.set_corner_radius_all(6)
		s.set_border_width_all(2)
		var ouverte: bool = k < Sac.places(etat)
		s.bg_color = Color(0, 0, 0, 0.35) if ouverte else Color(0, 0, 0, 0.6)
		s.border_color = Color("7a5a32") if ouverte else Color("3a2c1e")
		case.add_theme_stylebox_override("panel", s)
		var dedans := Control.new()
		case.add_child(dedans)
		if k < cases.size():
			var o: Array = cases[k][0]
			case.tooltip_text = o[1]
			var ic := TextureRect.new()
			ic.texture = Style.icone(o[2])
			ic.position = Vector2(19, 17)
			dedans.add_child(ic)
			var n := Label.new()
			n.text = str(cases[k][1])
			n.add_theme_font_size_override("font_size", 15)
			n.add_theme_color_override("font_outline_color", Color("1a120b"))
			n.add_theme_constant_override("outline_size", 4)
			n.position = Vector2(50, 46)
			dedans.add_child(n)
		elif not ouverte:
			var v := TextureRect.new()
			v.texture = Style.icone("verrou")
			v.modulate = Color(1, 1, 1, 0.35)
			v.position = Vector2(19, 17)
			dedans.add_child(v)
		_grille.add_child(case)
	for c in _achats.get_children():
		c.queue_free()
	if boutique:
		var pieces := int(etat.get("pieces", 0))
		var potion := _prix(PRIX_POTION)
		_achat("Potion de soin — %d pièces" % potion, "potion", pieces >= potion and Sac.peut_ajouter(etat, "potions"),
			func():
				etat["pieces"] = pieces - potion
				etat["potions"] = int(etat.get("potions", 0)) + 1)
		var prix := _prix(Sac.prix_place(etat))
		if Sac.places(etat) < Sac.PLACES_MAX:
			_achat("Une place de plus dans le sac — %d pièces" % prix, "sac", pieces >= prix,
				func():
					etat["pieces"] = pieces - prix
					etat["sac_places"] = Sac.places(etat) + 1)
		else:
			_achat("Ton sac est aussi grand qu'il peut l'être", "sac", false, func(): pass)
		for mt in matieres:
			var cle: String = mt[0]
			var prix_mt := _prix(int(mt[2]))
			_achat("%s — %d pièces" % [mt[1], prix_mt], str(mt[3]), pieces >= prix_mt and Sac.peut_ajouter(etat, cle),
				func():
					etat["pieces"] = pieces - prix_mt
					etat[cle] = int(etat.get(cle, 0)) + 1)
		var a_deja: Array = aventurier.get("equipements", []) + aventurier.get("porte", {}).values()
		for v in ventes:
			var id: String = v[0]
			var prix_eq := _prix(int(v[1]))
			if id in a_deja:
				_achat("%s — déjà dans ton paquetage" % Equipement.PIECES[id][0], Equipement.icone(id), false, func(): pass)
				continue
			_achat("%s (%s) — %d pièces" % [Equipement.PIECES[id][0], Equipement.texte_bonus(id), prix_eq], Equipement.icone(id),
				pieces >= prix_eq, func():
					etat["pieces"] = pieces - prix_eq
					Equipement.ajouter(aventurier, id))


func _prix(base: int) -> int:
	return int(ceil(base * surcout))


func _achat(txt: String, icone: String, possible: bool, f: Callable) -> void:
	var b := Button.new()
	b.text = txt
	b.icon = Style.icone(icone)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.disabled = not possible
	b.custom_minimum_size = Vector2(0, 46)
	b.pressed.connect(func():
		f.call()
		Style.jouer("ramasser", -4.0)
		_maj())
	_achats.add_child(b)
	if _achats.get_child_count() == 1:
		b.grab_focus.call_deferred()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.is_echo() \
			and (event.physical_keycode == KEY_ESCAPE or event.physical_keycode == Touches.touche("sac")):
		get_viewport().set_input_as_handled()
		Style.jouer("fermer")
		ferme.emit()
		queue_free()
