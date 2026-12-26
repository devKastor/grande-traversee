extends CanvasLayer
## Le ranch (E devant la porte) : l'équipe à gauche, les bêtes du ranch à droite.
## Un clic fait passer une créature de l'un à l'autre. Les bêtes du ranch se reposent : elles sont soignées.
## En bas, le coffre du ranch : le dépôt de l'aventurier, sans limite de place (quantités « depot_<objet> »).

signal ferme

const R = preload("res://scripts/regles_combat.gd")
const Sac = preload("res://scripts/sac.gd")
const EQUIPE_MAX := 6

var equipe: Array
var ranch: Array
var fiches: Dictionary
var _gauche: VBoxContainer
var _droite: VBoxContainer
var _note: Label
var _titres: Array = []
var etat: Dictionary = {}
var _coffre: VBoxContainer


func ouvrir(p_equipe: Array, p_ranch: Array, p_fiches: Dictionary, nom: String, p_etat: Dictionary = {}) -> void:
	etat = p_etat
	equipe = p_equipe
	ranch = p_ranch
	fiches = p_fiches
	for e in ranch:
		e.erase("pv")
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
	var titre := Label.new()
	titre.text = "Ranch de %s" % nom
	titre.add_theme_font_size_override("font_size", 26)
	titre.add_theme_color_override("font_color", Style.OR_VIF)
	col.add_child(titre)
	var sous := Label.new()
	sous.text = "Les bêtes du ranch se reposent et gardent ton pré. Clique sur une créature pour la faire changer de côté."
	sous.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sous.custom_minimum_size = Vector2(620, 0)
	sous.add_theme_font_size_override("font_size", 14)
	sous.add_theme_color_override("font_color", Color("c9b48a"))
	col.add_child(sous)
	var deux := HBoxContainer.new()
	deux.add_theme_constant_override("separation", 24)
	col.add_child(deux)
	_gauche = _colonne(deux, "Ton équipe")
	_droite = _colonne(deux, "Au ranch")
	var sep := HSeparator.new()
	col.add_child(sep)
	var tc := Label.new()
	tc.text = "Coffre du ranch"
	tc.add_theme_font_size_override("font_size", 17)
	tc.add_theme_color_override("font_color", Style.OR)
	col.add_child(tc)
	_coffre = VBoxContainer.new()
	_coffre.add_theme_constant_override("separation", 4)
	col.add_child(_coffre)
	_note = Label.new()
	_note.add_theme_font_size_override("font_size", 14)
	_note.add_theme_color_override("font_color", Color("e8a05a"))
	col.add_child(_note)
	var aide := Label.new()
	aide.text = Touches.texte("Survole un objet du coffre : à quoi il sert · {parler} ou Échap : fermer")
	aide.add_theme_font_size_override("font_size", 13)
	aide.add_theme_color_override("font_color", Color("9a8a6c"))
	col.add_child(aide)
	Style.jouer("ouvrir")
	p.modulate.a = 0.0
	create_tween().tween_property(p, "modulate:a", 1.0, 0.15)
	_maj()


func _colonne(parent: HBoxContainer, txt: String) -> VBoxContainer:
	var c := VBoxContainer.new()
	c.custom_minimum_size = Vector2(300, 0)
	c.add_theme_constant_override("separation", 6)
	parent.add_child(c)
	var t := Label.new()
	t.text = txt
	_titres.append(t)
	t.add_theme_font_size_override("font_size", 17)
	t.add_theme_color_override("font_color", Style.OR)
	c.add_child(t)
	var liste := VBoxContainer.new()
	liste.add_theme_constant_override("separation", 6)
	c.add_child(liste)
	return liste


func _maj() -> void:
	for l in [_gauche, _droite]:
		for n in l.get_children():
			n.queue_free()
	_titres[0].text = "Ton équipe (%d / %d)" % [equipe.size(), EQUIPE_MAX]
	_titres[1].text = "Au ranch (%d)" % ranch.size()
	var premier: Button = null
	for e in equipe:
		var b := _carte(_gauche, e, "%d / %d" % [equipe.size(), EQUIPE_MAX])
		b.disabled = equipe.size() <= 1
		b.tooltip_text = "Envoyer au ranch" if not b.disabled else "Garde au moins une créature avec toi"
		b.pressed.connect(_deplacer.bind(e, equipe, ranch))
		if premier == null and not b.disabled:
			premier = b
	for e in ranch:
		var b := _carte(_droite, e, "")
		b.disabled = equipe.size() >= EQUIPE_MAX
		b.tooltip_text = "Reprendre avec toi" if not b.disabled else "Ton équipe est complète"
		b.pressed.connect(_deplacer.bind(e, ranch, equipe))
		if premier == null and not b.disabled:
			premier = b
	if ranch.is_empty():
		var vide := Label.new()
		vide.text = "Le pré est vide pour l'instant."
		vide.add_theme_color_override("font_color", Color("9a8a6c"))
		_droite.add_child(vide)
	_maj_coffre()
	if premier:
		premier.grab_focus.call_deferred()


## Une ligne par sorte d'objet : ce qu'il y a dans le sac, dans le coffre, et deux gestes.
func _maj_coffre() -> void:
	for n in _coffre.get_children():
		n.queue_free()
	var rien := true
	for o in Sac.OBJETS:
		var q := int(etat.get(o[0], 0))
		var d := int(etat.get("depot_" + o[0], 0))
		if q == 0 and d == 0:
			continue
		rien = false
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		_coffre.add_child(h)
		h.tooltip_text = Sac.fiche_objet(o[0])    # ce que c'est et à quoi ça sert, au survol de la ligne
		h.mouse_filter = Control.MOUSE_FILTER_PASS
		var ic := TextureRect.new()
		ic.texture = Style.icone(o[2])
		ic.custom_minimum_size = Vector2(28, 28)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		h.add_child(ic)
		var n := Label.new()
		n.text = o[1]
		n.custom_minimum_size = Vector2(190, 0)
		if preload("res://scripts/rarete.gd").degre(o[0]) > 0:    # la couleur de sa rareté
			n.add_theme_color_override("font_color", preload("res://scripts/rarete.gd").couleur(o[0]))
		h.add_child(n)
		var c := Label.new()
		c.text = "sac %d · coffre %d" % [q, d]
		c.custom_minimum_size = Vector2(150, 0)
		c.add_theme_color_override("font_color", Color("c9b48a"))
		h.add_child(c)
		var dep := Button.new()
		dep.text = "Déposer"
		dep.disabled = q == 0
		dep.tooltip_text = "Tout mettre au coffre"
		dep.pressed.connect(_deposer.bind(o[0]))
		h.add_child(dep)
		var rep := Button.new()
		rep.text = "Reprendre"
		rep.disabled = d == 0 or not Sac.peut_ajouter(etat, o[0])
		rep.tooltip_text = "Reprendre autant que le sac en tient" if not rep.disabled else ("Ton sac est plein" if d > 0 else "")
		rep.pressed.connect(_reprendre.bind(o[0]))
		h.add_child(rep)
	if rien:
		var v := Label.new()
		v.text = "Rien dans le sac ni dans le coffre pour l'instant. Ce que tu récoltes, tu peux le garder ici."
		v.add_theme_font_size_override("font_size", 14)
		v.add_theme_color_override("font_color", Color("9a8a6c"))
		_coffre.add_child(v)


func _deposer(cle: String) -> void:
	etat["depot_" + cle] = int(etat.get("depot_" + cle, 0)) + int(etat.get(cle, 0))
	etat[cle] = 0
	Style.jouer("ramasser", -6.0)
	_maj_coffre()


func _reprendre(cle: String) -> void:
	var n := 0
	while int(etat.get("depot_" + cle, 0)) > 0 and Sac.peut_ajouter(etat, cle):
		etat["depot_" + cle] = int(etat["depot_" + cle]) - 1
		etat[cle] = int(etat.get(cle, 0)) + 1
		n += 1
	if n > 0:
		Style.jouer("ramasser", -6.0)
	_maj_coffre()


func _carte(liste: VBoxContainer, e: Dictionary, _info: String) -> Button:
	var f: Dictionary = fiches.get(e["id"], {})
	var c := R.creature(f, int(e["niveau"]), int(e.get("pv", -1)), int(e.get("rarete", 0)))
	var b := Button.new()
	b.text = "%s   niv. %d   %d/%d PV" % [f.get("nom", e["id"]), int(e["niveau"]), c["pv"], c["pv_max"]]
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size = Vector2(300, 40)
	liste.add_child(b)
	return b


func _deplacer(e: Dictionary, de: Array, vers: Array) -> void:
	de.erase(e)
	vers.append(e)
	Style.jouer("ramasser", -6.0)
	_note.text = ""
	_maj()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.is_echo() \
			and (event.physical_keycode == KEY_ESCAPE or event.physical_keycode == Touches.touche("parler")):
		get_viewport().set_input_as_handled()
		Style.jouer("fermer")
		ferme.emit()
		queue_free()
