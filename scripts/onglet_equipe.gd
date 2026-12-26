extends HBoxContainer
## L'onglet Équipe de la fiche (touche C) : les créatures qui suivent l'aventurier, dans l'ordre
## où elles entrent en combat, le détail de chacune (statistiques, attaques, prochaine attaque),
## et l'échange avec le ranch quand l'aventurier en a un.
## Les créatures savent où est le ranch : un échange se fait de partout, comme l'envoi après une capture.

const R = preload("res://scripts/regles_combat.gd")
const Bestiaire = preload("res://scripts/panneau_bestiaire.gd")
const EQUIPE_MAX := 6
const Potions = preload("res://scripts/potions.gd")
const ELEMENTS := {"feu": "Feu", "air": "Air", "lumiere": "Lumière", "plante": "Plante", "terre": "Terre",
	"poison": "Poison", "esprit": "Esprit", "neutre": "Neutre"}
const GRIS := Color("9a8a6c")

var equipe: Array
var ranch: Array
var fiches: Dictionary
var a_ranch := false
var quetes: Dictionary = {}  # l'état des quêtes : les potions du sac y sont comptées
var _choix = null            # l'entrée choisie ({id, niveau, xp…}), dans l'équipe ou au ranch
var _liste: VBoxContainer
var _detail: VBoxContainer


func preparer(p_equipe: Array, p_ranch: Array, p_fiches: Dictionary, p_a_ranch: bool) -> void:
	equipe = p_equipe
	ranch = p_ranch
	fiches = p_fiches
	a_ranch = p_a_ranch
	add_theme_constant_override("separation", 24)
	var defile := ScrollContainer.new()
	defile.custom_minimum_size = Vector2(330, 420)
	defile.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(defile)
	_liste = VBoxContainer.new()
	_liste.add_theme_constant_override("separation", 6)
	_liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	defile.add_child(_liste)
	_detail = VBoxContainer.new()
	_detail.add_theme_constant_override("separation", 4)
	_detail.custom_minimum_size = Vector2(300, 0)
	add_child(_detail)
	if not equipe.is_empty():
		_choix = equipe[0]
	_maj()


func _maj(focus := true) -> void:
	for n in _liste.get_children():
		n.queue_free()
	_titre(_liste, "Ton équipe (%d / %d)" % [equipe.size(), EQUIPE_MAX])
	var note := _petit(_liste, "La première entre en combat en premier." if equipe.size() > 1 else "")
	note.visible = equipe.size() > 1
	var bouton_choisi: Button = null
	if equipe.is_empty():
		_petit(_liste, "Personne ne te suit encore. Apprivoise une créature dans les hautes herbes.")
	for e in equipe:
		var b := _carte(e)
		if e == _choix:
			bouton_choisi = b
	if a_ranch:
		var sep := HSeparator.new()
		_liste.add_child(sep)
		_titre(_liste, "Au ranch (%d)" % ranch.size())
		if ranch.is_empty():
			_petit(_liste, "Le pré est vide pour l'instant.")
		for e in ranch:
			var b := _carte(e)
			if e == _choix:
				bouton_choisi = b
	elif not ranch.is_empty() or equipe.size() >= EQUIPE_MAX:
		_petit(_liste, "Six créatures au plus : équipe pleine, tu ne peux plus apprivoiser. Avec un ranch, tu pourras en laisser une au pré. Maëlle t'aidera à t'établir.")
	_montrer()
	if focus and bouton_choisi:
		bouton_choisi.grab_focus.call_deferred()


## Une rangée : visage, nom, niveau et barre de vie. Un clic la choisit.
func _carte(e: Dictionary) -> Button:
	var f: Dictionary = fiches.get(e["id"], {})
	var c := R.creature(f, int(e["niveau"]), int(e.get("pv", -1)), int(e.get("rarete", 0)))
	var b := Button.new()
	b.custom_minimum_size = Vector2(318, 52)
	b.toggle_mode = true
	b.button_pressed = e == _choix
	b.focus_entered.connect(_choisir.bind(e, false))
	b.pressed.connect(_choisir.bind(e, false))
	_liste.add_child(b)
	if not f.is_empty():
		var t := Bestiaire.visage(f, true)
		t.size = Vector2(40, 40)
		t.position = Vector2(8, 6)
		b.add_child(t)
	var nom := Label.new()
	nom.text = "%s   niv. %d" % [f.get("nom", e["id"]), int(e["niveau"])]
	nom.position = Vector2(58, 5)
	nom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(nom)
	var vie := ProgressBar.new()
	vie.show_percentage = false
	vie.max_value = c["pv_max"]
	vie.value = c["pv"]
	vie.position = Vector2(58, 32)
	vie.size = Vector2(170, 8)
	vie.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ratio := float(c["pv"]) / maxf(1.0, float(c["pv_max"]))
	var teinte := Color("6fbf5a") if ratio > 0.5 else (Color("e0b040") if ratio > 0.2 else Color("d0503a"))
	vie.add_theme_stylebox_override("background", Style.boite(Color(0, 0, 0, 0.5), Color("3a2c1e"), 1, 3))
	vie.add_theme_stylebox_override("fill", Style.boite(teinte, teinte.lightened(0.25), 1, 3))
	b.add_child(vie)
	var pv := Label.new()
	pv.text = "%d/%d" % [c["pv"], c["pv_max"]]
	pv.position = Vector2(236, 25)
	pv.add_theme_font_size_override("font_size", 13)
	pv.add_theme_color_override("font_color", GRIS)
	pv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(pv)
	return b


func _choisir(e: Dictionary, focus: bool) -> void:
	if _choix == e:
		return
	_choix = e
	for b in _liste.get_children():
		if b is Button:
			b.set_pressed_no_signal(false)
	_maj(focus)


## Le détail de la créature choisie, puis les gestes possibles : monter, descendre, échanger.
func _montrer() -> void:
	for n in _detail.get_children():
		n.queue_free()
	if _choix == null:
		return
	var e: Dictionary = _choix
	var f: Dictionary = fiches.get(e["id"], {})
	if f.is_empty():
		return
	var c := R.creature(f, int(e["niveau"]), int(e.get("pv", -1)), int(e.get("rarete", 0)))
	var tete := HBoxContainer.new()
	tete.add_theme_constant_override("separation", 12)
	_detail.add_child(tete)
	var cadre := PanelContainer.new()
	var m := Style.boite(Color(0, 0, 0, 0.35), Style.OR, 2, 8)
	m.set_content_margin_all(4)
	cadre.add_theme_stylebox_override("panel", m)
	cadre.custom_minimum_size = Vector2(84, 84)
	tete.add_child(cadre)
	var v := Bestiaire.visage(f, true)
	v.custom_minimum_size = Vector2(72, 72)
	cadre.add_child(v)
	var info := VBoxContainer.new()
	tete.add_child(info)
	var nom := Label.new()
	nom.text = str(f["nom"])
	nom.add_theme_font_size_override("font_size", 22)
	nom.add_theme_color_override("font_color", Style.OR_VIF)
	info.add_child(nom)
	var sorte := _petit(info, "%s · %s" % [f["famille"], ELEMENTS.get(f["element"], f["element"])])
	sorte.add_theme_color_override("font_color", Color("c9b48a"))
	var niv := Label.new()
	niv.text = "Niveau %d" % int(e["niveau"])
	info.add_child(niv)
	var xp := ProgressBar.new()
	xp.show_percentage = false
	xp.custom_minimum_size = Vector2(170, 8)
	xp.max_value = R.seuil(int(e["niveau"]))
	xp.value = int(e.get("xp", 0))
	xp.tooltip_text = "%d / %d points d'expérience" % [int(e.get("xp", 0)), R.seuil(int(e["niveau"]))]
	xp.add_theme_stylebox_override("background", Style.boite(Color(0, 0, 0, 0.5), Color("3a2c1e"), 1, 3))
	xp.add_theme_stylebox_override("fill", Style.boite(Color("6fa8dc"), Color("9cc8f0"), 1, 3))
	info.add_child(xp)
	# Le chiffre, sous la barre : où elle en est, et ce qu'il manque pour le niveau suivant.
	var x := int(e.get("xp", 0))
	var seuil := R.seuil(int(e["niveau"]))
	var xt := Label.new()
	xt.text = "XP %d / %d — encore %d pour le niveau %d" % [x, seuil, maxi(0, seuil - x), int(e["niveau"]) + 1]
	xt.add_theme_font_size_override("font_size", 11)
	xt.add_theme_color_override("font_color", Color("9cc8f0"))
	info.add_child(xt)

	_titre(_detail, "Statistiques")
	_ligne("Points de vie", "%d / %d" % [c["pv"], c["pv_max"]])
	_ligne("Attaque", str(c["attaque"]))
	_ligne("Défense", str(c["defense"]))
	_ligne("Vitesse", str(c["vitesse"]))
	_titre(_detail, "Attaques (%d / %d)" % [c["attaques"].size(), R.MAX_ATTAQUES])
	for att in c["attaques"]:
		_ligne(att[0], "%s · %d" % [ELEMENTS.get(att[1], att[1]), att[2]])
	var suite := R.prochaine_attaque(str(f["element"]), int(e["niveau"]))
	if not suite.is_empty():
		var l := _ligne("Niveau %d : %s" % [suite[0], suite[1][0]], "%s · %d" % [ELEMENTS.get(suite[1][1], suite[1][1]), suite[1][2]])
		l.modulate = Color(1, 1, 1, 0.5)
		l.tooltip_text = "Attaque qu'elle apprendra en grandissant."
	_petit(_detail, "Quatre attaques au plus. Plus tard, des parchemins et des maîtres en enseigneront d'autres.")

	var gestes := HBoxContainer.new()
	gestes.add_theme_constant_override("separation", 8)
	_detail.add_child(gestes)
	var i := equipe.find(e)
	if i >= 0:
		var haut := _geste(gestes, "▲", "Monter dans l'ordre de combat", i > 0)
		haut.pressed.connect(_bouger.bind(-1))
		var bas := _geste(gestes, "▼", "Descendre dans l'ordre de combat", i < equipe.size() - 1)
		bas.pressed.connect(_bouger.bind(1))
		if a_ranch:
			var envoi := _geste(gestes, "Envoyer au ranch", "Elle ira se reposer et garder ton pré.", equipe.size() > 1)
			if equipe.size() <= 1:
				envoi.tooltip_text = "Garde au moins une créature avec toi."
			envoi.pressed.connect(_echanger)
	else:
		var prendre := _geste(gestes, "Prendre avec toi", "Elle quitte le ranch et te rejoint.", equipe.size() < EQUIPE_MAX)
		if equipe.size() >= EQUIPE_MAX:
			prendre.tooltip_text = "Ton équipe est complète : envoie d'abord une créature au ranch."
		prendre.pressed.connect(_echanger)
	# Toutes les potions qui soignent, pas seulement la potion de base : celles de l'alchimie aussi
	# (une créature, ou toute l'équipe). Un bouton par potion que le sac contient.
	var soins := HFlowContainer.new()    # plusieurs potions : elles passent à la ligne, le panneau garde sa largeur
	soins.add_theme_constant_override("h_separation", 8)
	soins.add_theme_constant_override("v_separation", 6)
	_detail.add_child(soins)
	var blesse: bool = c["pv"] < c["pv_max"]
	var equipe_blessee := equipe.any(func(x): return _vie(x)[0] < _vie(x)[1])
	var offertes := 0
	for cle in Potions.CATALOGUE:
		var pf: Dictionary = Potions.CATALOGUE[cle]
		var n := int(quetes.get(cle, 0))
		if n <= 0 or not (pf.has("soin") or pf.has("soin_pct")):
			continue
		offertes += 1
		var utile: bool = equipe_blessee if pf["cible"] == "equipe" else blesse
		var b := _geste(soins, "%s (%d)" % [pf["nom"], n], Potions.texte(cle), utile)
		b.icon = Style.icone(pf["icone"])
		b.add_theme_constant_override("icon_max_width", 18)
		if not utile:
			b.tooltip_text = "Toute ton équipe est en pleine forme." if pf["cible"] == "equipe" else "Elle est en pleine forme."
		b.pressed.connect(_soigner.bind(cle))
	if offertes == 0:
		var aucun := _geste(soins, "Soigner", "", false)
		aucun.tooltip_text = "Aucune potion de soin dans ton sac : l'alchimiste en vend, et on en prépare au ranch."


## Les PV d'une créature de l'équipe : [actuels, maximum].
func _vie(e: Dictionary) -> Array:
	var c := R.creature(fiches.get(e["id"], {}), int(e["niveau"]), int(e.get("pv", -1)), int(e.get("rarete", 0)))
	return [int(c["pv"]), int(c["pv_max"])]


## Une potion du sac, comme en combat : ses PV (ou sa part des PV max), à la créature choisie ou à toute
## l'équipe, sans dépasser le maximum. Elle n'est pas bue pour rien : il faut au moins une blessée.
func _soigner(cle: String) -> void:
	var pf: Dictionary = Potions.CATALOGUE[cle]
	if int(quetes.get(cle, 0)) <= 0:
		return
	var qui: Array = equipe if pf["cible"] == "equipe" else [_choix]
	var soignee := false
	for e in qui:
		var v := _vie(e)
		if v[0] >= v[1]:
			continue
		var gain: int = int(pf["soin"]) if pf.has("soin") else ceili(v[1] * float(pf["soin_pct"]))
		e["pv"] = mini(v[1], v[0] + gain)
		soignee = true
	if not soignee:
		return
	quetes[cle] = int(quetes[cle]) - 1
	Style.jouer("ramasser", -4.0)
	_maj()


func _bouger(sens: int) -> void:
	var i := equipe.find(_choix)
	var j := i + sens
	if i < 0 or j < 0 or j >= equipe.size():
		return
	equipe[i] = equipe[j]
	equipe[j] = _choix
	Style.jouer("ramasser", -8.0)
	_maj()


func _echanger() -> void:
	if equipe.has(_choix):
		if equipe.size() <= 1:
			return
		equipe.erase(_choix)
		ranch.append(_choix)
	elif ranch.has(_choix):
		if equipe.size() >= EQUIPE_MAX:
			return
		ranch.erase(_choix)
		equipe.append(_choix)
	Style.jouer("ramasser", -6.0)
	_maj()


func _geste(ou: Container, txt: String, aide: String, actif: bool) -> Button:
	var b := Button.new()
	b.text = txt
	b.tooltip_text = aide
	b.disabled = not actif
	b.custom_minimum_size = Vector2(40, 34)
	ou.add_child(b)
	return b


func _titre(ou: VBoxContainer, txt: String) -> void:
	var t := Label.new()
	t.text = txt
	t.add_theme_font_size_override("font_size", 15)
	t.add_theme_color_override("font_color", Style.OR)
	ou.add_child(t)


func _petit(ou: Container, txt: String) -> Label:
	var t := Label.new()
	t.text = txt
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size = Vector2(290, 0)
	t.add_theme_font_size_override("font_size", 13)
	t.add_theme_color_override("font_color", GRIS)
	ou.add_child(t)
	return t


func _ligne(gauche: String, droite: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.mouse_filter = Control.MOUSE_FILTER_PASS
	var g := Label.new()
	g.text = gauche
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(g)
	var d := Label.new()
	d.text = droite
	d.add_theme_color_override("font_color", Style.PARCHEMIN)
	h.add_child(d)
	_detail.add_child(h)
	return h
