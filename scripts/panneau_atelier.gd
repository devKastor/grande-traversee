extends CanvasLayer
## L'atelier : une forge, un alambic ou la table runique des enchanteurs. Chaque recette montre ce qu'elle donne,
## ce qu'il faut (ce qu'on a / ce qu'il faut) et se fabrique d'un bouton. Fabriquer fait monter le rang.

signal ferme

const Sac = preload("res://scripts/sac.gd")
const Potions = preload("res://scripts/potions.gd")
const Metiers = preload("res://scripts/metiers.gd")
const Equipement = preload("res://scripts/equipement.gd")
const Rarete = preload("res://scripts/rarete.gd")
const Commandes = preload("res://scripts/commandes.gd")
const Peuples = preload("res://scripts/peuples.gd")

var etat: Dictionary
var metier := "forge"
var aventurier: Dictionary = {}   # pour l'équipement forgé ou enchanté
var titre := ""                   # le nom de l'atelier, s'il n'est pas celui de Metiers.ATELIERS
var _liste: VBoxContainer
var _rang: Label
var _message: Label
var region := ""                 # pour la commande du jour
var jour := 0
var _demandes: VBoxContainer     # les quêtes de métier et la commande du jour, au-dessus des recettes
var _forgee := ""                 # la dernière pièce sortie de la forge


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
	var t := Label.new()
	t.text = titre if titre != "" else Metiers.ATELIERS[metier]
	t.add_theme_font_size_override("font_size", 26)
	t.add_theme_color_override("font_color", Color("f0cf7f"))
	col.add_child(t)
	_rang = Label.new()
	_rang.add_theme_font_size_override("font_size", 14)
	_rang.add_theme_color_override("font_color", Color("c8b48a"))
	col.add_child(_rang)
	_demandes = VBoxContainer.new()
	_demandes.add_theme_constant_override("separation", 6)
	col.add_child(_demandes)
	_defile = ScrollContainer.new()    # la liste défile : la forge a plus de recettes que l'écran n'a de place
	_defile.custom_minimum_size = Vector2(0, 330)
	_defile.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_defile.follow_focus = true
	col.add_child(_defile)
	var marge := MarginContainer.new()    # de l'air entre les boutons et la barre de défilement
	marge.add_theme_constant_override("margin_right", 16)
	marge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_defile.add_child(marge)
	_liste = VBoxContainer.new()
	_liste.add_theme_constant_override("separation", 6)
	_liste.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	marge.add_child(_liste)
	_message = Label.new()
	_message.add_theme_font_size_override("font_size", 15)
	_message.add_theme_color_override("font_color", Color("8dffb0"))
	_message.custom_minimum_size = Vector2(0, 22)
	col.add_child(_message)
	var aide := Label.new()
	aide.text = "Flèches ou souris : choisir · Entrée : %s · Échap : partir" % ("enchanter" if metier == "enchant" else "fabriquer")
	aide.add_theme_font_size_override("font_size", 13)
	aide.add_theme_color_override("font_color", Color("9a8a6c"))
	col.add_child(aide)
	Style.jouer("ouvrir")
	_maj()


## L'effet de ce que la recette produit, en une ligne : les bonus d'une pièce de forge à ton niveau, l'effet
## d'une potion en combat, ou, pour un matériau, les ouvrages qui s'en servent.
func _effet(r: Array) -> String:
	var cle := str(r[0])
	if cle.begins_with("eq_"):
		return Equipement.texte_bonus(Equipement.creer(cle.substr(3), int(aventurier.get("niveau", 1)), 0)) + " (au plus commun)"
	if cle.begins_with("en_") or cle.begins_with("de_"):
		return ""    # l'enchantement et le démontage disent déjà leur effet dans leur nom et leur bulle
	if Potions.CATALOGUE.has(cle):
		return Potions.texte(cle)
	var usages := _usages(cle)
	if not usages.is_empty():
		return "Sert à : " + ", ".join(usages) + ("" if usages[-1].ends_with("…") else ".")
	return str(r[5])    # le thé, l'onguent… : leur effet est dans leur description


## Les ouvrages de tous les métiers qui demandent cet objet (forge comprise), sans doublon.
func _usages(cle: String) -> Array:
	var l: Array = []
	for m in Metiers.RECETTES:
		for rec in Metiers.RECETTES[m]:
			if rec[3].has(cle) and not l.has(rec[1]):
				l.append(rec[1])
	for f in Equipement.FORGE:
		if f[1].has(cle) and l.size() < 8:
			var n: String = Equipement.PIECES[f[0]][0]
			if not l.has(n):
				l.append(n)
	if l.size() > 4:    # quatre suffisent pour savoir à quoi il sert ; la bulle de l'ingrédient en dit autant
		l = l.slice(0, 4)
		l[3] = l[3] + "…"
	return l


## La bulle d'un ingrédient : son nom, ce qu'on en dit, et à quoi d'autre il sert.
func _fiche_ingredient(cle: String) -> String:
	var t := _nom(cle)
	if Sac.NOTES.has(cle):
		t += "\n" + str(Sac.NOTES[cle])
	var u := _usages(cle)
	if not u.is_empty():
		t += "\nSert à : " + ", ".join(u) + ("" if u[-1].ends_with("…") else ".")
	return t


func _nom(cle: String) -> String:
	if cle == "potions":
		return "Potion de soin"
	for o in Sac.OBJETS:
		if o[0] == cle:
			return o[1]
	return cle


## Les recettes de l'atelier ; à la forge, suivies des pièces d'équipement (produit « eq_<pièce> »).
func _recettes() -> Array:
	# Une recette qui porte une clé (7e case) ne paraît qu'une fois apprise (ex. le thé de Fadil).
	var l: Array = Metiers.RECETTES[metier].filter(func(r): return r.size() < 7 or int(etat.get(r[6], 0)) >= 1)
	if metier == "forge":
		for f in Equipement.FORGE:
			if f.size() > 3 and int(etat.get(f[3], 0)) < 1:
				continue    # une pièce de signature : apprise par une quête de métier
			l.append(["eq_" + f[0], Equipement.PIECES[f[0]][0], 1, f[1], f[2], _fiche_forge(f[0])])
		var vues: Array = []
		for id in aventurier.get("equipements", []):    # démonter : rendre une part des matériaux
			if vues.has(id) or not Equipement.existe(id):
				continue
			vues.append(id)
			var rend := Commandes.demontage(id, Equipement.FORGE)
			var t: Array = []
			for cle in rend:
				t.append("%s ×%d" % [_nom(cle), rend[cle]])
			l.append(["de_" + id, "Démonter : " + Equipement.annonce(aventurier, id), 0, {}, 1,
				"Défaire la pièce au marteau. Elle rend : %s." % ", ".join(t)])
	elif metier == "enchant":
		# Les pièces du paquetage, portées d'abord ; le rang requis suit le niveau visé (+1 apprenti…).
		var vues: Array = []
		for id in aventurier.get("porte", {}).values() + aventurier.get("equipements", []):
			if vues.has(id) or not Equipement.existe(id):
				continue
			vues.append(id)
			var n := Equipement.niveau_enchant(aventurier, id) + 1
			var s := Equipement.stat_enchant(id)
			var gain := "+%d %s" % [3 if s == "pv_max" else 1, Equipement.NOMS_STATS[s]]
			if n > Equipement.ENCHANT_MAX:
				l.append(["en_" + id, Equipement.nom(aventurier, id), 0, {}, 0, "Les runes ne tiennent pas davantage sur cette pièce."])
			else:
				l.append(["en_" + id, "%s → +%d" % [Equipement.piece(id)[0], n], 0, Equipement.cout_enchant(n), n,
					"Graver une rune de plus : %s (%s)." % [gain, Equipement.texte_bonus(id)]])
	return l


## Ce que la forge te donnera : la pièce à ton niveau, du commun au meilleur degré possible, et les chances.
func _fiche_forge(b: String) -> String:
	var niv := int(aventurier.get("niveau", 1))
	var ch := Equipement.chances_forge(niv, Metiers.rang(etat, "forge"))
	var emp := ""
	for e in Equipement.EMPLACEMENTS:
		if e[0] == Equipement.PIECES[b][1]:
			emp = e[1]
	var l: Array = ["%s · %s · forgée à ton niveau (%d)" % [Equipement.PIECES[b][0], emp, niv], ""]
	for d in ch.size():
		if float(ch[d]) > 0.0:
			l.append("%s (%d %%) : %s" % [Rarete.DEGRES[d][1], roundi(float(ch[d]) * 100.0),
				Equipement.texte_bonus(Equipement.creer(b, niv, d))])
	if niv < Equipement.NIVEAU_LEGENDAIRE:
		l.append("Légendaire : pas avant le niveau %d." % Equipement.NIVEAU_LEGENDAIRE)
	l.append("")
	l.append(Equipement.PIECES[b][4])
	return "\n".join(l)


func _icone(cle: String) -> String:
	if cle.begins_with("eq_") or cle.begins_with("en_") or cle.begins_with("de_"):
		return Equipement.icone(cle.substr(3))
	for o in Sac.OBJETS:
		if o[0] == cle:
			return o[2]
	return "potion"


func _maj() -> void:
	_rang.text = Metiers.texte(etat, metier).replace("récoltes", "ouvrages")
	_maj_demandes()
	var focus := get_viewport().gui_get_focus_owner() if is_inside_tree() else null
	var rang_focus := -1
	if focus != null and focus.has_meta("rang"):
		rang_focus = int(focus.get_meta("rang"))
	var haut := _defile.scroll_vertical if _defile else 0
	for c in _liste.get_children():
		_liste.remove_child(c)    # retirée tout de suite : sinon l'ancienne liste reste une image sous la nouvelle et le défilement saute en bas
		c.queue_free()
	if _defile:
		_garder_defilement.call_deferred(haut)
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
		nom.text = r[1] if int(r[2]) <= 1 or str(r[0]).begins_with("eq_") else "%s ×%d" % [r[1], r[2]]    # « ×1 » ne dit rien
		nom.custom_minimum_size = Vector2(200, 0)
		nom.add_theme_font_size_override("font_size", 16)
		nom.tooltip_text = r[5]
		produit.tooltip_text = r[5]
		produit.mouse_filter = Control.MOUSE_FILTER_PASS
		nom.mouse_filter = Control.MOUSE_FILTER_PASS
		# Sous le nom : ce que l'on fabrique fait vraiment (bonus de la pièce, effet de la potion, usage du matériau).
		var bloc := VBoxContainer.new()
		bloc.add_theme_constant_override("separation", 0)
		bloc.custom_minimum_size = Vector2(270, 0)
		bloc.add_child(nom)
		var effet := _effet(r)
		if effet != "":
			var e := Label.new()
			e.text = effet
			e.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			e.custom_minimum_size = Vector2(270, 0)
			e.add_theme_font_size_override("font_size", 12)
			e.add_theme_color_override("font_color", Color("9fd8a0"))
			e.mouse_filter = Control.MOUSE_FILTER_PASS
			e.tooltip_text = r[5]
			bloc.add_child(e)
		ligne.add_child(bloc)
		var possible := true
		for cle in r[3]:
			var a := int(etat.get(cle, 0))
			var faut: int = r[3][cle]
			var ing := TextureRect.new()
			ing.texture = Style.icone(_icone(cle))
			ing.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
			ing.custom_minimum_size = Vector2(30, 30)
			ing.tooltip_text = _fiche_ingredient(cle)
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
		if str(r[0]).begins_with("en_") and r[3].is_empty():
			b.text = "Au plus haut"
			b.disabled = true
		elif not assez_rang:
			b.text = "Rang %s" % Metiers.RANGS[int(r[4])]
			b.disabled = true
		elif not possible:
			b.text = "Il manque…"
			b.disabled = true
		elif not _place(r):
			b.text = "Sac plein"
			b.disabled = true
		else:
			b.text = "Enchanter" if metier == "enchant" else ("Démonter" if str(r[0]).begins_with("de_") else "Fabriquer")
		b.tooltip_text = r[5]
		b.pressed.connect(_fabriquer.bind(r))
		ligne.add_child(b)
		_liste.add_child(ligne)
		if k == rang_focus or (rang_focus < 0 and k == 0):
			b.grab_focus.call_deferred()
		k += 1


## Après fabrication, la liste reste où on la regardait.
var _defile: ScrollContainer


func _garder_defilement(haut: int) -> void:
	await get_tree().process_frame
	_defile.scroll_vertical = haut


## Les demandes de l'atelier : les quêtes de métier (une carte avec le récit du maître), puis la commande du jour.
func _maj_demandes() -> void:
	for c in _demandes.get_children():
		c.queue_free()
	for q in Commandes.quetes(etat, metier):
		_carte("Quête de métier · %s — %s" % [q[2], q[3]], q[4], q[5], Color("f0cf7f"), func():
			Commandes.retirer(etat, aventurier, q[5])
			etat["qm_%s_%d" % [q[0], q[1]]] = 1
			_reputation(Peuples.MAITRES.get(q[2], ""), 12)
			_message.add_theme_color_override("font_color", Color("f0cf7f"))
			_message.text = "%s est content%s de toi : %s.%s" % [q[2], "e" if q[2] in ["Dagna", "Nadia", "Hilde", "Mirelle", "Talwë"] else "", _recompenser(q[6]), _rep_msg]
			_rep_msg = ""
			Style.jouer("quete", -2.0)
			_maj())
	var c := Commandes.commande(etat, metier, region, jour)
	if not c.is_empty():
		var gain := Commandes.gain_commande(c)
		_carte("Commande du jour · %s" % c[3], "%s demande %d × %s, contre %d pièces." % [c[3], c[1], _nom_demande(str(c[0])), gain],
			{c[0]: c[1]}, Color("9fd8ff"), func():
				Commandes.retirer(etat, aventurier, {c[0]: c[1]})
				etat[Commandes.cle_commande(metier, region, jour)] = 1
				_reputation(Peuples.de_region(region), 6)
				var objets := {}
				if randf() < 0.25:    # un client généreux : un matériau rare en plus
					objets = {["sac_ambre_dune", "sac_perle_cendre", "sac_eclat_fil"][randi() % 3]: 1}
				_message.add_theme_color_override("font_color", Color("9fd8ff"))
				_message.text = "Commande livrée : %s. Une autre demain.%s" % [_recompenser({"pieces": gain, "objets": objets}), _rep_msg]
				_rep_msg = ""
				Style.jouer("piece", -4.0)
				_maj())


## La réputation gagnée, dite si elle franchit un degré (le message suit celui de la remise).
func _reputation(peuple: String, n: int) -> void:
	var d := Peuples.gagner(etat, peuple, n)
	if d != "":
		_rep_msg = "  %s : te voilà %s." % [Peuples.PEUPLES[peuple][0], d]


var _rep_msg := ""


func _nom_demande(cle: String) -> String:
	return Equipement.PIECES[cle.substr(3)][0] if cle.begins_with("eq_") else _nom(cle)


## Donne la récompense et la décrit : « 40 pièces, la recette de Lame de Kadir ».
func _recompenser(r: Dictionary) -> String:
	var l: Array = []
	if int(r.get("pieces", 0)) > 0:
		etat["pieces"] = int(etat.get("pieces", 0)) + int(r["pieces"])
		l.append("%d pièces" % int(r["pieces"]))
	for cle in r.get("objets", {}):
		etat[cle] = int(etat.get(cle, 0)) + int(r["objets"][cle])    # une récompense passe même sac plein
		l.append("%s ×%d" % [_nom(cle), int(r["objets"][cle])])
	if r.has("recette"):
		etat[r["recette"]] = 1
		var nom := ""
		for f in Equipement.FORGE:
			if f.size() > 3 and f[3] == r["recette"]:
				nom = Equipement.PIECES[f[0]][0]
		for rc in Metiers.RECETTES["alchimie"]:
			if rc.size() > 6 and rc[6] == r["recette"]:
				nom = rc[1]
		l.append("la recette : %s" % nom)
	if r.has("piece"):
		Equipement.ajouter(aventurier, r["piece"])
		l.append(Equipement.PIECES[r["piece"]][0])
	return ", ".join(l)


func _carte(titre_c: String, texte_c: String, demande: Dictionary, couleur: Color, remettre: Callable) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", Style.boite(Color(0, 0, 0, 0.3), couleur.darkened(0.3), 1, 6))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 2)
	h.add_child(v)
	var t := Label.new()
	t.text = titre_c
	t.add_theme_font_size_override("font_size", 15)
	t.add_theme_color_override("font_color", couleur)
	v.add_child(t)
	var r := Label.new()
	r.text = texte_c
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r.custom_minimum_size = Vector2(520, 0)
	r.add_theme_font_size_override("font_size", 13)
	r.add_theme_color_override("font_color", Color("e8dcc0"))
	v.add_child(r)
	var ing := HBoxContainer.new()
	ing.add_theme_constant_override("separation", 6)
	v.add_child(ing)
	for cle in demande:
		var a := Commandes.possede(etat, aventurier, cle)
		var i := TextureRect.new()
		i.texture = Style.icone(_icone(cle))
		i.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		i.custom_minimum_size = Vector2(28, 28)
		i.tooltip_text = _nom_demande(cle)
		ing.add_child(i)
		var q := Label.new()
		q.text = "%d/%d" % [a, int(demande[cle])]
		q.add_theme_font_size_override("font_size", 13)
		q.add_theme_color_override("font_color", Color("8dffb0") if a >= int(demande[cle]) else Color("ff8a7a"))
		ing.add_child(q)
	var b := Button.new()
	b.text = "Remettre"
	b.custom_minimum_size = Vector2(130, 36)
	b.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	b.disabled = not Commandes.peut_remettre(etat, aventurier, demande)
	b.pressed.connect(remettre)
	h.add_child(b)
	_demandes.add_child(p)


## Vrai si tout le produit tient dans le sac (les ingrédients libèrent leur place d'abord).
func _place(r: Array) -> bool:
	if str(r[0]).begins_with("eq_") or str(r[0]).begins_with("en_"):
		return true   # l'équipement va au paquetage, pas dans le sac
	if str(r[0]).begins_with("de_"):
		var essai := etat.duplicate()
		var rend := Commandes.demontage(str(r[0]).substr(3), Equipement.FORGE)
		for cle in rend:
			for n in int(rend[cle]):
				if not Sac.peut_ajouter(essai, cle):
					return false
				essai[cle] = int(essai.get(cle, 0)) + 1
		return true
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
		var p := Equipement.forger(str(r[0]).substr(3), int(aventurier.get("niveau", 1)), Metiers.rang(etat, "forge"), randf())
		Equipement.ajouter(aventurier, p)
		_forgee = p
	elif str(r[0]).begins_with("en_"):
		Equipement.enchanter(aventurier, str(r[0]).substr(3))
	elif str(r[0]).begins_with("de_"):
		var id := str(r[0]).substr(3)
		for cle in Commandes.demontage(id, Equipement.FORGE):
			etat[cle] = int(etat.get(cle, 0)) + int(Commandes.demontage(id, Equipement.FORGE)[cle])
		aventurier["equipements"].erase(id)
	else:
		etat[r[0]] = int(etat.get(r[0], 0)) + int(r[2])
	Style.jouer("coup" if metier == "forge" else ("quete" if metier == "enchant" else "ramasser"), -4.0)
	_message.add_theme_color_override("font_color", Color("8dffb0"))
	if str(r[0]).begins_with("eq_"):    # le nom prend la couleur de son degré
		_message.text = "Sorti de la forge : %s." % Equipement.annonce(aventurier, _forgee)
		_message.add_theme_color_override("font_color", Equipement.couleur(_forgee))
		if Equipement.degre(_forgee) >= 3:    # épique ou légendaire : la forge éclate, le message bat
			Style.jouer("quete", 0.0)
			_message.pivot_offset = _message.size / 2.0
			var tw := create_tween()
			tw.tween_property(_message, "scale", Vector2(1.25, 1.25), 0.15)
			tw.tween_property(_message, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_ELASTIC)
	elif str(r[0]).begins_with("de_"):
		_message.text = "Défaite au marteau : %s." % str(r[1]).trim_prefix("Démonter : ")
	elif str(r[0]).begins_with("en_"):
		_message.text = "Les runes s'allument : %s." % Equipement.nom(aventurier, str(r[0]).substr(3))
	else:
		_message.text = "%s ×%d : c'est fait." % [r[1], r[2]]
	var nouveau := Metiers.pratiquer(etat, metier)
	if nouveau > 0:
		_message.text += "  Te voilà %s en %s !" % [Metiers.RANGS[nouveau], Metiers.METIERS[metier].to_lower()]
		if nouveau == 2:
			_message.text += " Ton établi portatif te suit désormais (Échap : Établi portatif)."
		Style.jouer("quete", -4.0)
	_maj()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed() and not event.is_echo() and event.physical_keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		Style.jouer("fermer")
		ferme.emit()
		queue_free()
