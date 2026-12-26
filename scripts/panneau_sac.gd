extends CanvasLayer
## Le sac (touche I) et la boutique de la Halle : cases d'objets, places verrouillées, pièces.

signal ferme
signal bu(cle: String)    # une boisson bue depuis le sac : le monde en applique l'effet

const Sac = preload("res://scripts/sac.gd")
const Rarete = preload("res://scripts/rarete.gd")
const PRIX_POTION := 10

var etat: Dictionary
var boutique := false
var _defile_sac: ScrollContainer
var nom_boutique := "La Halle des Exilés"
var aventurier: Dictionary = {}
var surcout := 1.0              # 1,5 pour un aventurier marqué : les marchands se méfient
## Les trois dernières ventes, à racheter au même prix (un clic de trop se répare) : [genre, clé, nombre, prix].
## Gardées tant que le jeu tourne, d'un marchand à l'autre : la bourse et le sac, eux, sont sauvegardés.
static var rachats: Array = []
var matieres: Array = []        # des matières à vendre : [clé du sac, nom, prix, icône]
var ventes: Array = []          # l'équipement à vendre : [pièce, prix]
var potion_en_vente := true
var rachat_rare := 1.0          # Yara, la nuit : les objets rares (degré 2 et plus) se rachètent plus cher
var onglet := "sac"             # le compartiment affiché
var _onglets: HBoxContainer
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
	_pieces.set_meta("chiffres", true)    # en pixel, 52 se lirait « S2 »
	_pieces.add_theme_font_size_override("font_size", 20)
	tete.add_child(_pieces)
	# Un onglet par compartiment du paquetage : « Herbes 2/3 » (places prises / places ouvertes).
	_onglets = HBoxContainer.new()
	_onglets.add_theme_constant_override("separation", 4)
	col.add_child(_onglets)
	_grille = GridContainer.new()
	_grille.columns = 6
	_grille.add_theme_constant_override("h_separation", 8)
	_grille.add_theme_constant_override("v_separation", 8)
	# Un grand sac défile au-delà de quelques rangées : le panneau reste dans l'écran.
	_defile_sac = ScrollContainer.new()
	_defile_sac.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	col.add_child(_defile_sac)
	_defile_sac.add_child(_grille)
	_achats = VBoxContainer.new()
	_achats.add_theme_constant_override("separation", 8)
	_achats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if boutique:
		# Achats, ventes et rachats défilent dans leur cadre (molette, manette) : le sac reste visible en haut.
		var defile := ScrollContainer.new()
		defile.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		defile.follow_focus = true
		defile.custom_minimum_size = Vector2(470, 330)
		col.add_child(defile)
		defile.add_child(_achats)
	else:
		col.add_child(_achats)
	var aide := Label.new()
	aide.text = (("Clic sur un objet du sac : le vendre (rares et mieux : +%d %%)  ·  Échap : partir" % roundi((rachat_rare - 1.0) * 100.0)
		if rachat_rare > 1.0 else "Clic sur un objet du sac : le vendre  ·  Échap : partir") if boutique else Touches.texte("Clic sur un objet : le jeter  ·  {sac} ou Échap : fermer"))
	aide.add_theme_font_size_override("font_size", 13)
	aide.add_theme_color_override("font_color", Color("9a8a6c"))
	col.add_child(aide)
	Style.jouer("ouvrir")
	_maj()


func _maj() -> void:
	_pieces.text = " %d" % int(etat.get("pieces", 0))
	for c in _grille.get_children():
		_grille.remove_child(c)    # retirée tout de suite : la grille ne garde pas l'ancienne image dessous
		c.queue_free()
	for c in _onglets.get_children():
		c.queue_free()
	for comp in Sac.COMPARTIMENTS:
		var b := Button.new()
		var id: String = comp[0]
		b.text = "%s %d/%d" % [comp[1], Sac.utilisees(etat, id), Sac.places(etat, id)]
		b.icon = Style.icone(comp[2])
		b.expand_icon = false
		b.add_theme_font_size_override("font_size", 12)
		b.add_theme_constant_override("icon_max_width", 16)
		b.toggle_mode = true
		b.button_pressed = id == onglet
		b.focus_mode = Control.FOCUS_NONE
		b.tooltip_text = "%s : %d place%s. La case « + » en ajoute une." % [comp[1], Sac.places(etat, id),
			"s" if Sac.places(etat, id) > 1 else ""]
		if Sac.utilisees(etat, id) >= Sac.places(etat, id):
			b.add_theme_color_override("font_color", Color("e0a070"))    # plein : la couleur prévient
		b.pressed.connect(func():
			onglet = id
			Style.jouer("clic", -8.0)
			_maj())
		_onglets.add_child(b)
	var cases: Array = []
	for o in Sac.OBJETS:
		if Sac.compartiment(o[0]) != onglet:
			continue
		var q := int(etat.get(o[0], 0))
		while q > 0:
			cases.append([o, mini(q, Sac.PAR_PLACE)])
			q -= Sac.PAR_PLACE
	# Les places ouvertes, puis la case « + » qui en achète une de plus, ici, sans plafond.
	var visibles := Sac.places(etat, onglet) + 1
	var rangees := mini(ceili(visibles / 6.0), 2 if boutique else 4)
	_defile_sac.custom_minimum_size = Vector2(488, rangees * 80 - 8)    # 472 de grille et la place de la barre de défilement
	for k in visibles:
		var case := PanelContainer.new()
		case.custom_minimum_size = Vector2(72, 72)
		var s := StyleBoxFlat.new()
		s.set_corner_radius_all(6)
		s.set_border_width_all(2)
		var ouverte: bool = k < Sac.places(etat, onglet)
		s.bg_color = Color(0, 0, 0, 0.35) if ouverte else Color(0, 0, 0, 0.6)
		s.border_color = Color("7a5a32") if ouverte else Color("3a2c1e")
		case.add_theme_stylebox_override("panel", s)
		var dedans := Control.new()
		case.add_child(dedans)
		if k < cases.size():
			var o: Array = cases[k][0]
			var note: String = Sac.NOTES.get(o[0], "")
			if Sac.utilite(o[0]) != "":    # à quoi il sert : ouvrages et quêtes qui le demandent
				note += "\n" + Sac.utilite(o[0])
			if str(o[0]).begins_with("sac_p_"):    # une potion d'alchimie : ce qu'elle fait en combat
				note = preload("res://scripts/potions.gd").texte(o[0]) + " En combat (bouton Potion)."
			var deg: int = Rarete.degre(o[0])
			if deg > 0:    # la rareté se lit au bord de la case et en tête de l'infobulle
				s.border_color = Rarete.couleur(o[0])
				s.set_border_width_all(3)
				note = "« %s »\n%s" % [Rarete.nom(o[0]), note]
			case.tooltip_text = o[1]
			var prix_vente := int(Sac.valeur(o[0]) * (rachat_rare if deg >= 2 else 1.0) / surcout)
			if boutique and prix_vente > 0:
				case.tooltip_text = "%s\n%s\n\nClic : en vendre une pour %d pièce%s ; Maj + clic : toute la pile" % [o[1], note, prix_vente, "s" if prix_vente > 1 else ""]
				case.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				dedans.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var cle: String = o[0]
				case.gui_input.connect(func(ev):
					if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
						_vendre(cle, prix_vente, mini(int(etat.get(cle, 0)), Sac.PAR_PLACE) if ev.shift_pressed else 1))
			elif boutique:
				case.tooltip_text = "%s\n%s\n\nObjet de quête : il ne se vend pas." % [o[1], note]
			elif o[0] in Sac.QUETE:
				case.tooltip_text = "%s\n%s\n\nObjet de quête : on ne le jette pas." % [o[1], note]
			else:
				# Hors boutique : un clic propose de jeter l'objet (perdu), après confirmation.
				case.tooltip_text = "%s\n%s\n\nClic : jeter." % [o[1], note]
				case.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				dedans.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var cle_j: String = o[0]
				var nom_j: String = o[1]
				var pile: int = cases[k][1]
				case.gui_input.connect(func(ev):
					if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
						_confirmer_jet(cle_j, nom_j, pile))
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
			_case_plus(case, dedans, s)
		_grille.add_child(case)
	for c in _achats.get_children():
		c.queue_free()
	if boutique:
		var pieces := int(etat.get("pieces", 0))
		var potion := _prix(PRIX_POTION)
		if potion_en_vente:
			_achat("Potion de soin — %d pièces" % potion, "potion", pieces >= potion and Sac.peut_ajouter(etat, "potions"),
				func():
					etat["pieces"] = pieces - potion
					etat["potions"] = int(etat.get("potions", 0)) + 1, Sac.fiche_objet("potions"))
		for mt in matieres:
			var cle: String = mt[0]
			var prix_mt := _prix(int(mt[2]))
			_achat("%s — %d pièces" % [mt[1], prix_mt], str(mt[3]), pieces >= prix_mt and Sac.peut_ajouter(etat, cle),
				func():
					etat["pieces"] = pieces - prix_mt
					etat[cle] = int(etat.get(cle, 0)) + 1, Sac.fiche_objet(cle))
		var a_deja: Array = aventurier.get("equipements", []) + aventurier.get("porte", {}).values()
		var niv := int(aventurier.get("niveau", 1))
		for v in ventes:
			var id: String = Equipement.creer(v[0], niv, 0)    # le souk vend du commun, à ta mesure
			var prix_eq := _prix(int(v[1]) * (10 + niv) / 12)
			if a_deja.any(func(a): return Equipement.base(a) == v[0] and Equipement.niveau_objet(a) >= niv):
				_achat("%s — déjà dans ton paquetage" % Equipement.piece(id)[0], Equipement.icone(id), false, func(): pass)
				continue
			_achat("%s (%s) — %d pièces" % [Equipement.piece(id)[0], Equipement.texte_bonus(id), prix_eq], Equipement.icone(id),
				pieces >= prix_eq, func():
					etat["pieces"] = pieces - prix_eq
					Equipement.ajouter(aventurier, id))
		_ventes_paquetage()
		_rachats()


## Vendre une unité, ou une pile entière (Maj + clic) : le total s'affiche sous les pièces.
var _confirmation: Control = null


## Jeter : on prévient d'abord, l'objet est perdu pour de bon.
func _confirmer_jet(cle: String, nom: String, pile: int) -> void:
	if _confirmation:
		_confirmation.queue_free()
	var voile := ColorRect.new()
	voile.color = Color(0, 0, 0, 0.5)
	voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(voile)
	_confirmation = voile
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	voile.add_child(cc)
	var p := PanelContainer.new()
	cc.add_child(p)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	p.add_child(col)
	var t := Label.new()
	var boisson: bool = cle in Sac.BOISSONS
	t.text = ("%s : %s ou le jeter ?" % [nom, Sac.BOISSONS[cle][1]]) if boisson else ("Jeter : %s ?" % nom)
	t.add_theme_font_size_override("font_size", 22)
	t.add_theme_color_override("font_color", Style.OR_VIF)
	col.add_child(t)
	var avert := Label.new()
	avert.text = "Ce que tu jettes est perdu : on ne pourra pas le reprendre."
	avert.add_theme_font_size_override("font_size", 15)
	avert.add_theme_color_override("font_color", Color("e08a6a"))
	col.add_child(avert)
	var rang := HBoxContainer.new()
	rang.add_theme_constant_override("separation", 10)
	rang.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(rang)
	if boisson:
		var boire := Button.new()
		boire.text = Sac.BOISSONS[cle][0]
		boire.pressed.connect(func(): _boire(cle))
		rang.add_child(boire)
		boire.grab_focus.call_deferred()
	var un := Button.new()
	un.text = "Jeter 1"
	un.pressed.connect(func(): _jeter(cle, 1))
	rang.add_child(un)
	if pile > 1:
		var tout := Button.new()
		tout.text = "Jeter les %d" % pile
		tout.pressed.connect(func(): _jeter(cle, pile))
		rang.add_child(tout)
	var non := Button.new()
	non.text = "Garder"
	non.pressed.connect(_fermer_confirmation)
	rang.add_child(non)
	if not boisson:
		non.grab_focus.call_deferred()    # par défaut, on garde : un Entrée distrait ne jette rien
	Style.jouer("ouvrir", -8.0)


func _fermer_confirmation() -> void:
	if _confirmation:
		_confirmation.queue_free()
		_confirmation = null


func _jeter(cle: String, combien: int) -> void:
	etat[cle] = maxi(int(etat.get(cle, 0)) - combien, 0)
	_fermer_confirmation()
	Style.jouer("fermer", -6.0)
	_maj()
	_annoncer("Jeté")


func _boire(cle: String) -> void:
	etat[cle] = maxi(int(etat.get(cle, 0)) - 1, 0)
	_fermer_confirmation()
	Style.jouer("ramasser", -6.0)
	_maj()
	bu.emit(cle)


func _vendre(cle: String, prix: int, combien := 1) -> void:
	combien = mini(combien, int(etat.get(cle, 0)))
	if combien <= 0:
		return
	etat[cle] = int(etat[cle]) - combien
	etat["pieces"] = int(etat.get("pieces", 0)) + prix * combien
	_garder_rachat(["objet", cle, combien, prix * combien])
	Style.jouer("piece", -6.0)
	_maj()
	_annoncer("+%d pièce%s" % [prix * combien, "s" if prix * combien > 1 else ""])


func _garder_rachat(r: Array) -> void:
	rachats.push_front(r)
	if rachats.size() > 3:
		rachats.resize(3)


## Racheter ce qu'on vient de vendre, au prix exact de la vente.
func _rachats() -> void:
	if rachats.is_empty():
		return
	var t := Label.new()
	t.text = "Racheter (tes trois dernières ventes, au même prix)"
	t.add_theme_font_size_override("font_size", 15)
	t.add_theme_color_override("font_color", Color("f0cf7f"))
	_achats.add_child(t)
	var pieces := int(etat.get("pieces", 0))
	for r in rachats.duplicate():
		var nom: String = Equipement.piece(r[1])[0] if r[0] == "piece" else _nom_objet(str(r[1]))
		var ic: String = Equipement.icone(r[1]) if r[0] == "piece" else _icone_objet(str(r[1]))
		var txt := "Racheter %s%s — %d pièces" % [nom, " ×%d" % r[2] if int(r[2]) > 1 else "", r[3]]
		var place: bool = r[0] == "piece" or Sac.peut_ajouter(etat, str(r[1]))
		_achat(txt, ic, pieces >= int(r[3]) and place, func():
			etat["pieces"] = int(etat.get("pieces", 0)) - int(r[3])
			if r[0] == "piece":
				Equipement.ajouter(aventurier, str(r[1]))
			else:
				etat[r[1]] = int(etat.get(r[1], 0)) + int(r[2])
			rachats.erase(r))


static func _nom_objet(cle: String) -> String:
	for o in Sac.OBJETS:
		if o[0] == cle:
			return o[1]
	return cle


static func _icone_objet(cle: String) -> String:
	for o in Sac.OBJETS:
		if o[0] == cle:
			return o[2]
	return "sac"


## Un « +N pièces » doré qui monte depuis la bourse, puis s'efface.
func _annoncer(txt: String) -> void:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", Color("f0cf7f"))
	l.add_theme_color_override("font_outline_color", Color("1a120b"))
	l.add_theme_constant_override("outline_size", 5)
	l.top_level = true
	l.position = _pieces.get_global_rect().position + Vector2(-64, 28)
	add_child(l)
	var tw := create_tween().set_parallel()
	tw.tween_property(l, "position:y", l.position.y + 24, 1.1)
	tw.tween_property(l, "modulate:a", 0.0, 1.1).set_delay(0.4)
	tw.chain().tween_callback(l.queue_free)


## La case « + » au bout du compartiment : un cercle doré, le prix dessous. Un premier clic demande
## « Acheter ? », le second paie : une place ne s'achète pas par mégarde.
var _a_confirmer := ""


func _case_plus(case: PanelContainer, dedans: Control, s: StyleBoxFlat) -> void:
	var prix := _prix(Sac.prix_place(etat, onglet))
	var assez := int(etat.get("pieces", 0)) >= prix
	var comp: Array = Sac.fiche(onglet)
	var confirme := _a_confirmer == onglet
	s.bg_color = Color(0.25, 0.18, 0.08, 0.55) if confirme else Color(0, 0, 0, 0.25)
	s.border_color = Color("f0cf7f") if confirme else Color("7a5a32")
	var anneau := Control.new()
	anneau.mouse_filter = Control.MOUSE_FILTER_IGNORE
	anneau.custom_minimum_size = Vector2(72, 72)
	anneau.draw.connect(func():
		var or_ := Color("f0cf7f") if assez else Color("6a5c48")
		anneau.draw_circle(Vector2(36, 28), 17.0, Color(0, 0, 0, 0.35))
		anneau.draw_arc(Vector2(36, 28), 17.0, 0, TAU, 40, or_, 2.5, true)
		anneau.draw_line(Vector2(28, 28), Vector2(44, 28), or_, 3.0)
		anneau.draw_line(Vector2(36, 20), Vector2(36, 36), or_, 3.0))
	dedans.add_child(anneau)
	var l := Label.new()
	l.text = "Acheter ?" if confirme else "%d" % prix
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.size = Vector2(72, 16)
	l.position = Vector2(0, 50)
	l.set_meta("chiffres", not confirme)
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", Color("ffe08a") if assez else Color("8a7a5c"))
	l.add_theme_color_override("font_outline_color", Color("1a120b"))
	l.add_theme_constant_override("outline_size", 3)
	dedans.add_child(l)
	dedans.mouse_filter = Control.MOUSE_FILTER_IGNORE
	case.tooltip_text = ("Une place de plus dans « %s » : %d pièces.\nClic, puis clic encore pour confirmer." % [comp[1], prix]) if assez \
		else "Une place de plus dans « %s » : %d pièces. Il t'en manque %d." % [comp[1], prix, prix - int(etat.get("pieces", 0))]
	if not assez:
		return
	case.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	case.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if _a_confirmer != onglet:
				_a_confirmer = onglet
				Style.jouer("clic", -8.0)
			else:
				_a_confirmer = ""
				etat["pieces"] = int(etat.get("pieces", 0)) - prix
				Sac.agrandir(etat, onglet)
				Style.jouer("piece")
			_maj.call_deferred())


func _prix(base: int) -> int:
	return int(ceil(base * surcout))


## Le paquetage qu'on ne porte pas : chaque pièce se vend, au prix que donne le marchand.
func _ventes_paquetage() -> void:
	var a_vendre: Array = aventurier.get("equipements", [])
	if a_vendre.is_empty():
		return
	var t := Label.new()
	t.text = "Vendre de ton paquetage (ce que tu portes reste sur toi)"
	t.add_theme_font_size_override("font_size", 15)
	t.add_theme_color_override("font_color", Color("f0cf7f"))
	_achats.add_child(t)
	for id in a_vendre.duplicate():
		if not Equipement.existe(id):
			continue
		var gain := int(Equipement.valeur(id) / surcout)
		_achat("Vendre %s — +%d pièces" % [Equipement.annonce(aventurier, id), gain], Equipement.icone(id), true,
			func():
				aventurier["equipements"].erase(id)
				etat["pieces"] = int(etat.get("pieces", 0)) + gain
				_garder_rachat(["piece", id, 1, gain])
				Style.jouer("piece", -6.0)
				_annoncer.call_deferred("+%d pièces" % gain))


func _achat(txt: String, icone: String, possible: bool, f: Callable, info := "") -> void:
	var b := Button.new()
	b.text = txt
	b.tooltip_text = info
	b.icon = Style.icone(icone)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.disabled = not possible
	b.custom_minimum_size = Vector2(0, 46)
	b.pressed.connect(func():
		f.call()
		Style.jouer("ramasser", -4.0)
		_maj())
	_achats.add_child(b)
	if txt.begins_with("Vendre ") and b.get_index() > 0:    # une pièce du paquetage : son nom dans la couleur de son degré
		for id in aventurier.get("equipements", []):
			if txt.contains(Equipement.annonce(aventurier, id)):
				b.add_theme_color_override("font_color", Equipement.couleur(id))
				b.tooltip_text = Equipement.fiche(aventurier, id)
				break
	if _achats.get_child_count() == 1:
		b.grab_focus.call_deferred()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.is_echo() \
			and (event.physical_keycode == KEY_ESCAPE or event.physical_keycode == Touches.touche("sac")):
		get_viewport().set_input_as_handled()
		if _confirmation:    # Échap ferme d'abord la question, pas le sac
			_fermer_confirmation()
			return
		Style.jouer("fermer")
		ferme.emit()
		queue_free()
