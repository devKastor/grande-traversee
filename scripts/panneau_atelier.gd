extends CanvasLayer
## L'atelier : la forge de Kadir ou l'alambic d'Ilyas. Chaque recette montre ce qu'elle donne,
## ce qu'il faut (ce qu'on a / ce qu'il faut) et se fabrique d'un bouton. Fabriquer fait monter le rang.

signal ferme

const Sac = preload("res://scripts/sac.gd")
const Metiers = preload("res://scripts/metiers.gd")
const Equipement = preload("res://scripts/equipement.gd")

var etat: Dictionary
var metier := "forge"
var aventurier: Dictionary = {}   # pour l'équipement forgé
var _liste: VBoxContainer
var _rang: Label
var _message: Label


func ouvrir(p_etat: Dictionary, p_metier: String) -> void:
	etat = p_etat
	metier = p_metier
	layer = 6
	var voile := ColorRect.new()
	voile.color = Color(0, 0, 0, 0.45)
	voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(voile)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(cc)
	var p := PanelContainer.new()
	p.custom_minimum_size = Vector2(760, 0)
	cc.add_child(p)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	p.add_child(col)
	var titre := Label.new()
	titre.text = Metiers.ATELIERS[metier]
	titre.add_theme_font_size_override("font_size", 26)
	titre.add_theme_color_override("font_color", Color("f0cf7f"))
	col.add_child(titre)
	_rang = Label.new()
	_rang.add_theme_font_size_override("font_size", 14)
	_rang.add_theme_color_override("font_color", Color("c8b48a"))
	col.add_child(_rang)
	_liste = VBoxContainer.new()
	_liste.add_theme_constant_override("separation", 6)
	col.add_child(_liste)
	_message = Label.new()
	_message.add_theme_font_size_override("font_size", 15)
	_message.add_theme_color_override("font_color", Color("8dffb0"))
	_message.custom_minimum_size = Vector2(0, 22)
	col.add_child(_message)
	var aide := Label.new()
	aide.text = "Flèches ou souris : choisir · Entrée : fabriquer · Échap : partir"
	aide.add_theme_font_size_override("font_size", 13)
	aide.add_theme_color_override("font_color", Color("9a8a6c"))
	col.add_child(aide)
	Style.jouer("ouvrir")
	_maj()


func _nom(cle: String) -> String:
	if cle == "potions":
		return "Potion de soin"
	for o in Sac.OBJETS:
		if o[0] == cle:
			return o[1]
	return cle


## Les recettes de l'atelier ; à la forge, suivies des pièces d'équipement (produit « eq_<pièce> »).
func _recettes() -> Array:
	var l: Array = Metiers.RECETTES[metier].duplicate()
	if metier == "forge":
		for f in Equipement.FORGE:
			var p: Array = Equipement.PIECES[f[0]]
			l.append(["eq_" + f[0], p[0], 1, f[1], f[2], "%s (%s)" % [p[4], Equipement.texte_bonus(f[0])]])
	return l


func _icone(cle: String) -> String:
	if cle.begins_with("eq_"):
		return Equipement.icone(cle.substr(3))
	for o in Sac.OBJETS:
		if o[0] == cle:
			return o[2]
	return "potion"


func _maj() -> void:
	_rang.text = Metiers.texte(etat, metier).replace("récoltes", "ouvrages")
	var focus := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	var rang_focus := -1
	if focus != null and focus.has_meta("rang"):
		rang_focus = int(focus.get_meta("rang"))
	for c in _liste.get_children():
		c.queue_free()
	var k := 0
	for r in _recettes():
		var ligne := HBoxContainer.new()
		ligne.add_theme_constant_override("separation", 10)
		var produit := TextureRect.new()
		produit.texture = Style.icone(_icone(r[0]))
		produit.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		produit.custom_minimum_size = Vector2(36, 36)
		ligne.add_child(produit)
		var nom := Label.new()
		nom.text = "%s ×%d" % [r[1], r[2]]
		nom.custom_minimum_size = Vector2(200, 0)
		nom.add_theme_font_size_override("font_size", 16)
		nom.tooltip_text = r[5]
		nom.mouse_filter = Control.MOUSE_FILTER_PASS
		ligne.add_child(nom)
		var possible := true
		for cle in r[3]:
			var a := int(etat.get(cle, 0))
			var faut: int = r[3][cle]
			var ing := TextureRect.new()
			ing.texture = Style.icone(_icone(cle))
			ing.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			ing.custom_minimum_size = Vector2(30, 30)
			ing.tooltip_text = _nom(cle)
			ligne.add_child(ing)
			var q := Label.new()
			q.text = "%d/%d" % [a, faut]
			q.add_theme_font_size_override("font_size", 14)
			q.add_theme_color_override("font_color", Color("8dffb0") if a >= faut else Color("ff8a7a"))
			ligne.add_child(q)
			possible = possible and a >= faut
		var vide := Control.new()
		vide.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ligne.add_child(vide)
		var b := Button.new()
		b.custom_minimum_size = Vector2(150, 38)
		b.set_meta("rang", k)
		var assez_rang := Metiers.rang(etat, metier) >= int(r[4])
		if not assez_rang:
			b.text = "Rang %s" % Metiers.RANGS[int(r[4])]
			b.disabled = true
		elif not possible:
			b.text = "Il manque…"
			b.disabled = true
		elif not _place(r):
			b.text = "Sac plein"
			b.disabled = true
		else:
			b.text = "Fabriquer"
		b.tooltip_text = r[5]
		b.pressed.connect(_fabriquer.bind(r))
		ligne.add_child(b)
		_liste.add_child(ligne)
		if k == rang_focus or (rang_focus < 0 and k == 0):
			b.grab_focus.call_deferred()
		k += 1


## Vrai si tout le produit tient dans le sac (les ingrédients libèrent leur place d'abord).
func _place(r: Array) -> bool:
	if str(r[0]).begins_with("eq_"):
		return true   # l'équipement va au paquetage, pas dans le sac
	var essai := etat.duplicate()
	for cle in r[3]:
		essai[cle] = int(essai.get(cle, 0)) - int(r[3][cle])
	for n in int(r[2]):
		if not Sac.peut_ajouter(essai, r[0]):
			return false
		essai[r[0]] = int(essai.get(r[0], 0)) + 1
	return true


func _fabriquer(r: Array) -> void:
	for cle in r[3]:
		etat[cle] = int(etat.get(cle, 0)) - int(r[3][cle])
	if str(r[0]).begins_with("eq_"):
		Equipement.ajouter(aventurier, str(r[0]).substr(3))
	else:
		etat[r[0]] = int(etat.get(r[0], 0)) + int(r[2])
	Style.jouer("coup" if metier == "forge" else "ramasser", -4.0)
	_message.text = "%s ×%d : c'est fait." % [r[1], r[2]]
	var nouveau := Metiers.pratiquer(etat, metier)
	if nouveau > 0:
		_message.text += "  Te voilà %s en %s !" % [Metiers.RANGS[nouveau], Metiers.METIERS[metier].to_lower()]
		Style.jouer("quete", -4.0)
	_maj()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.is_echo() and event.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		Style.jouer("fermer")
		ferme.emit()
		queue_free()
