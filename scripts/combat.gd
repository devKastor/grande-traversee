extends CanvasLayer
const Rarete = preload("res://scripts/rarete.gd")
## Le combat au tour par tour, 1 contre 1, sur une scène isolée qui reprend le décor de la carte.
## Les créatures de l'équipe se battent d'abord ; quand toutes sont tombées, l'aventurier entre
## en duel (le barbare entre en furie). Actions : deux attaques, changer de créature (coûte le tour),
## potion, apprivoiser, fuir. Résultat : « victoire », « capture », « fuite » ou « defaite ».

signal fini(resultat: String)

const R = preload("res://scripts/regles_combat.gd")
const EQUIPE_MAX := 6
const Creature = preload("res://scripts/creature.gd")
const BeteHD = preload("res://scripts/bete_hd.gd")
const HerosCombat = preload("res://scripts/heros_combat.gd")
const Potions = preload("res://scripts/potions.gd")
const Peuples = preload("res://scripts/peuples.gd")
const Ile = preload("res://scripts/ile.gd")
const Personnage = preload("res://scripts/personnage.gd")
const Bestiaire = preload("res://scripts/panneau_bestiaire.gd")
const ELEMENTS: Dictionary = preload("res://scripts/regles_combat.gd").NOMS_ELEMENTS    # les seize éléments, nommés au même endroit

var monde
var _actives: Array = []     # les potions qui agissent encore : [{cle, cible (« equipe » ou le combattant), tours}], trois au plus
var equipe: Array = []      # combattants (dictionnaires de regles_combat) de l'équipe
var heros: Dictionary       # l'aventurier
var ennemi: Dictionary
var actif: Dictionary       # qui se bat de notre côté
var occupe := false
var _fin := ""
## Une épreuve d'arène : {dresseur, suite: [[créature, niveau]…], regles: {trois, sans_potion, interdit, texte}}.
## Vide pour une rencontre sauvage. Dans l'arène, seules les créatures se battent.
var epreuve: Dictionary = {}
var _vaincus := 0
var _appel_fait := false      # l'allié ne vient qu'une fois par combat
var _rival_entre := false       # duel d'aventuriers : le héros rival s'est avancé
var _participants: Array = []   # les créatures entrées en combat : elles gagnent l'expérience pleine

var scene: Node2D
var vue_ennemi
var vue_actif
var info_ennemi: Dictionary
var info_actif: Dictionary
var texte: RichTextLabel
var _droite: VBoxContainer    # les boutons ; caché quand il n'y en a pas, pour que le texte prenne toute la largeur
var actions: GridContainer
var liste: VBoxContainer


func commencer(p_monde, sauvage) -> void:
	monde = p_monde
	R.eveil_dragons = int(monde.quetes.get("sceaux", 0))
	layer = 5
	for e in monde.equipe:
		var c := R.creature(monde.fiches_creatures[e["id"]], int(e["niveau"]), int(e.get("pv", -1)), int(e.get("rarete", 0)))
		c["entree"] = e
		equipe.append(c)
	var a: Dictionary = monde.aventurier_etat
	heros = R.aventurier(monde.donnees["nom"], monde.donnees["classe"], int(a["niveau"]), int(a.get("pv", -1)), a.get("attributs", {}),
		preload("res://scripts/equipement.gd").bonus(a))
	ennemi = R.creature(sauvage.fiche, sauvage.niveau, -1, int(sauvage.rarete))
	if epreuve.get("regles", {}).get("trois", false) and equipe.size() > 3:
		equipe.resize(3)    # l'épreuve du nombre : les trois premières de l'équipe
	# Lien fort : avantages de combat de l'équipe.
	for c in equipe:
		if monde.lien() == "Vers":
			c["defense"] = int(c["defense"] * 1.15)
		if monde.lien() == "Reptiles":
			c["vitesse"] += 3
	_decor()
	_interface()
	actif = _premier_debout()
	_montrer_ennemi()
	_montrer_actif()
	var arrivee := "Un %s sauvage surgit !" % ennemi["nom"] if not _feminin(ennemi) else "Une %s sauvage surgit !" % ennemi["nom"]
	if int(ennemi.get("rarete", 0)) > 0:    # une bête d'exception : son degré dit dans sa couleur
		var d: Array = Rarete.DEGRES[int(ennemi["rarete"])]
		arrivee = "%s [color=#%s](%s)[/color] te barre la route !" % [ennemi["nom"], d[2].to_html(false), d[1].to_lower()]
	if not epreuve.is_empty():
		await _dire("[b]%s[/b] : « %s »" % [epreuve["dresseur"], epreuve["regles"]["texte"]])
		arrivee = "%s envoie %s !" % [epreuve["dresseur"], ennemi["nom"]]
	await _dire(arrivee)
	if actif == heros:
		await _entrer_en_duel()
	_menu()


func _feminin(c: Dictionary) -> bool:
	return str(c["nom"]).ends_with("e")


# ------------------------------------------------------------------ Décor et interface

func _decor() -> void:
	# Fond : la carte autour de l'aventurier, agrandie et assombrie, sur un fond opaque.
	var base := ColorRect.new()
	base.color = Color("0e0b08")
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(base)
	var fond := TextureRect.new()
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var peint := _fond_peint()
	_fond_hd = peint != null
	fond.texture = peint if peint else _vue_carte()
	fond.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fond.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fond.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR if peint else CanvasItem.TEXTURE_FILTER_NEAREST
	fond.modulate = Color(0.92, 0.9, 0.9) if peint else Color(0.55, 0.55, 0.6)
	add_child(fond)
	var voile := TextureRect.new()
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 1.0)
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color(0, 0, 0, 0))
	g.gradient.set_color(1, Color(0, 0, 0, 0.5 if peint else 0.75))
	voile.texture = g
	voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	voile.stretch_mode = TextureRect.STRETCH_SCALE
	voile.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	add_child(voile)
	scene = Node2D.new()
	add_child(scene)


## Le fond peint du lieu du combat (assets/fonds_combat/<zone, donjon ou maison>.webp), ou null s'il manque.
func _fond_peint() -> Texture2D:
	var cle := ""
	if monde.dedans != null:
		cle = str(monde.dedans.get("donjon")) if monde.dedans.get("donjon") != null else "maison"
	elif monde.ile != null:
		cle = String(Ile.Zone.keys()[monde.ile.zone_px(monde.joueur.position)])
	var chemin := "res://assets/fonds_combat/%s.webp" % cle.to_lower()
	if cle == "" or not FileAccess.file_exists(chemin):
		return null
	return ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path(chemin)))


func _vue_carte() -> Texture2D:
	var p: Vector2 = monde.joueur.position
	var img := Image.create(480, 270, false, Image.FORMAT_RGBA8)
	var coin := Vector2i(p) - Vector2i(240, 135)
	img.fill(Color("1b2a1b"))
	if monde.dedans != null:
		# Dans une maison ou une salle de donjon : le fond, c'est la pièce elle-même.
		img.fill(Color("0d0a08"))
		var piece: Image = monde.dedans.image
		var o := Vector2i(monde.dedans.origine)
		coin.y = clampi(coin.y, o.y, maxi(o.y, o.y + piece.get_height() - 270))
		coin.x = o.x + (piece.get_width() - 480) / 2
		var r := Rect2i(o, piece.get_size()).intersection(Rect2i(coin, Vector2i(480, 270)))
		if r.size.x > 0 and r.size.y > 0:
			img.blit_rect(piece, Rect2i(r.position - o, r.size), r.position - coin)
		return ImageTexture.create_from_image(img)
	for m in monde.morceaux:
		var im: Image = m[0].get_image()
		var o: Vector2i = Vector2i(m[1])
		var r := Rect2i(o, im.get_size()).intersection(Rect2i(coin, Vector2i(480, 270)))
		if r.size.x > 0 and r.size.y > 0:
			img.blit_rect(im, Rect2i(r.position - o, r.size), r.position - coin)
	return ImageTexture.create_from_image(img)


var _fond_hd := false    # un fond peint : pas de socles dessinés, les bêtes ont leur propre ombre


func _socle(pos: Vector2, rayon: float) -> void:
	if _fond_hd:
		return
	var s := Node2D.new()
	s.position = pos
	s.draw.connect(func():
		s.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.32))
		s.draw_circle(Vector2.ZERO, rayon, Color(0, 0, 0, 0.35))
		s.draw_arc(Vector2.ZERO, rayon, 0, TAU, 48, Color(0.9, 0.75, 0.45, 0.35), 3.0))
	scene.add_child(s)


func _interface() -> void:
	var taille := get_viewport().get_visible_rect().size
	_socle(Vector2(taille.x * 0.72, taille.y * 0.42), 110)
	_socle(Vector2(taille.x * 0.27, taille.y * 0.7), 130)
	info_ennemi = _fiche_vie(Vector2(40, 40), true)
	info_actif = _fiche_vie(Vector2.ZERO, false)
	# Ton cadre : collé au bord droit, juste au-dessus du panneau d'actions ; il grandit vers le haut et la gauche.
	var pa: PanelContainer = info_actif["panneau"]
	pa.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	pa.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	pa.grow_vertical = Control.GROW_DIRECTION_BEGIN
	pa.offset_right = -24
	pa.offset_bottom = -198
	pa.offset_left = -24
	pa.offset_top = -198
	_survol(info_ennemi, false)
	_survol(info_actif, true)
	var bas := PanelContainer.new()
	bas.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bas.offset_top = -190
	bas.offset_left = 24
	bas.offset_right = -24
	bas.offset_bottom = -16
	add_child(bas)
	var rangee := HBoxContainer.new()
	rangee.add_theme_constant_override("separation", 18)
	bas.add_child(rangee)
	texte = RichTextLabel.new()
	texte.bbcode_enabled = true
	texte.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	texte.add_theme_font_size_override("normal_font_size", 20)
	texte.add_theme_font_size_override("bold_font_size", 20)
	texte.add_theme_color_override("default_color", Color("f3e6c4"))
	rangee.add_child(texte)
	var droite := VBoxContainer.new()
	droite.custom_minimum_size.x = 780
	rangee.add_child(droite)
	_droite = droite
	actions = GridContainer.new()
	actions.columns = 4    # première rangée : les quatre attaques ; ensuite les actions
	actions.add_theme_constant_override("h_separation", 8)
	actions.add_theme_constant_override("v_separation", 8)
	droite.add_child(actions)
	liste = VBoxContainer.new()
	droite.add_child(liste)


## Le cadre de vie d'une bête : son nom, son niveau à part dans une pastille lisible, ses PV.
func _fiche_vie(pos: Vector2, adversaire: bool) -> Dictionary:
	var p := PanelContainer.new()
	p.position = pos
	p.custom_minimum_size = Vector2(360, 0)
	add_child(p)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 2)
	p.add_child(col)
	var ligne := HBoxContainer.new()
	ligne.add_theme_constant_override("separation", 6)
	col.add_child(ligne)
	var icone := TextureRect.new()
	icone.custom_minimum_size = Vector2(24, 24)
	icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icone.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ligne.add_child(icone)
	var nom := Label.new()
	nom.add_theme_font_size_override("font_size", 20)
	nom.add_theme_color_override("font_color", Color("f0cf7f"))
	nom.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nom.clip_text = true    # un nom long se coupe d'une ellipse, le cadre ne s'élargit pas
	nom.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	ligne.add_child(nom)
	var pastille := PanelContainer.new()    # le niveau, en chiffres lisibles (pas la police pixel des titres)
	var sp := StyleBoxFlat.new()
	sp.bg_color = Color(0.05, 0.03, 0.02, 0.8)
	sp.set_corner_radius_all(5)
	sp.set_border_width_all(1)
	sp.border_color = Color("8a6a3a")
	sp.content_margin_left = 8
	sp.content_margin_right = 8
	pastille.add_theme_stylebox_override("panel", sp)
	ligne.add_child(pastille)
	var niveau := Label.new()
	niveau.set_meta("chiffres", true)
	niveau.add_theme_font_size_override("font_size", 19)
	pastille.add_child(niveau)
	var barre := ProgressBar.new()
	barre.show_percentage = false
	barre.custom_minimum_size = Vector2(330, 16)
	var fond := StyleBoxFlat.new()
	fond.bg_color = Color(0.05, 0.03, 0.02, 0.75)
	fond.set_corner_radius_all(5)
	fond.set_border_width_all(1)
	fond.border_color = Color("8a6a3a")    # un filet de laiton autour du creux
	barre.add_theme_stylebox_override("background", fond)
	var plein := StyleBoxFlat.new()
	plein.bg_color = Color("6fd46a")
	plein.set_corner_radius_all(5)
	plein.border_width_top = 5             # le reflet clair sur le haut de la barre
	plein.border_color = Color("6fd46a").lightened(0.35)
	plein.expand_margin_top = -1
	plein.expand_margin_bottom = -1
	barre.add_theme_stylebox_override("fill", plein)
	col.add_child(barre)
	var chiffres := Label.new()
	chiffres.add_theme_font_size_override("font_size", 14)
	chiffres.add_theme_color_override("font_color", Color("c9b48a"))
	chiffres.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART    # les états reviennent à la ligne, dans le cadre
	chiffres.custom_minimum_size = Vector2(330, 0)
	col.add_child(chiffres)
	return {"panneau": p, "nom": nom, "icone": icone, "barre": barre, "plein": plein, "chiffres": chiffres,
		"niveau": niveau, "pastille": sp, "adversaire": adversaire}


func _maj_vie(info: Dictionary, c: Dictionary, anime := true) -> void:
	info["icone"].texture = Style.icone_element(str(c["element"]))
	info["icone"].tooltip_text = ELEMENTS.get(c["element"], "")
	var etats: Array = []
	for e in [["furie", "furie"], ["bouclier", "bouclier"], ["garde", "garde"], ["sommeil", "endormi"],
			["brulure", "brûlé"], ["poison", "empoisonné"], ["affaibli", "affaibli"], ["ralenti", "ralenti"], ["etourdi", "étourdi"],
			["epuise", "épuisé"]]:
		if int(c.get(e[0], 0)) > 0:
			etats.append(e[1])
	var deg := int(c.get("rarete", 0))
	info["nom"].text = "%s%s" % [c["nom"], "  · %s" % Rarete.DEGRES[deg][1].to_lower() if deg > 0 else ""]
	info["nom"].tooltip_text = info["nom"].text
	info["niveau"].text = "Niv. %d" % int(c["niveau"])
	# L'adversaire : sa pastille rougit s'il te dépasse de 3 niveaux ou plus, verdit s'il est 3 niveaux sous la tienne.
	var ecart := int(c["niveau"]) - int(actif.get("niveau", c["niveau"])) if info.get("adversaire", false) else 0
	info["niveau"].add_theme_color_override("font_color", Color("ff8a70") if ecart >= 3 else (Color("9be08f") if ecart <= -3 else Color("fff4d6")))
	info["niveau"].tooltip_text = ("Niveau %d : %s" % [int(c["niveau"]), "plus fort que ta créature" if ecart >= 3 else ("plus faible que ta créature" if ecart <= -3 else "à peu près ton niveau")]) if info.get("adversaire", false) else "Niveau %d" % int(c["niveau"])
	info["niveau"].mouse_filter = Control.MOUSE_FILTER_PASS
	if deg > 0:
		info["nom"].add_theme_color_override("font_color", Rarete.DEGRES[deg][2])
	else:
		info["nom"].remove_theme_color_override("font_color")
	info["barre"].max_value = c["pv_max"]
	var ratio := float(c["pv"]) / float(c["pv_max"])
	info["plein"].bg_color = Color("5cc456") if ratio > 0.5 else (Color("e8b947") if ratio > 0.2 else Color("d9473a"))
	info["plein"].border_color = info["plein"].bg_color.lightened(0.35)
	info["chiffres"].text = "%d / %d PV" % [c["pv"], c["pv_max"]] + ("   ·   %s" % ", ".join(etats) if etats else "")
	if anime:
		create_tween().tween_property(info["barre"], "value", c["pv"], 0.35)
	else:
		info["barre"].value = c["pv"]


func _montrer_ennemi() -> void:
	var taille := get_viewport().get_visible_rect().size
	var peint := "res://assets/heros_hd/rival_%s.webp" % ennemi.get("id_rival", "")
	if ennemi.get("aventurier", false) and FileAccess.file_exists(peint):
		# Le rival d'un duel, peint comme l'aventurier en combat, tourné vers lui.
		vue_ennemi = HerosCombat.new()
		vue_ennemi.hauteur = taille.y * 0.36
		scene.add_child(vue_ennemi)
		var img := Image.load_from_file(ProjectSettings.globalize_path(peint))
		img.generate_mipmaps()
		vue_ennemi.montrer(ImageTexture.create_from_image(img), true)
		vue_ennemi.position = Vector2(taille.x * 0.72, taille.y * 0.48)    # les pieds au-dessus du cadre de vie de l'aventurier
		_maj_vie(info_ennemi, ennemi, false)
		return
	if ennemi.get("aventurier", false):    # le héros rival d'un duel
		vue_ennemi = Personnage.new()
		scene.add_child(vue_ennemi)
		vue_ennemi.appliquer(ennemi["apparence"])
		vue_ennemi.direction = 2
		vue_ennemi.scale = Vector2(3, 3)
		vue_ennemi.position = Vector2(taille.x * 0.72, taille.y * 0.46)
		_maj_vie(info_ennemi, ennemi, false)
		return
	var hd := BeteHD.existe(str(ennemi["fiche"]["id"]))
	vue_ennemi = BeteHD.new() if hd else Creature.new()
	vue_ennemi.fiche = ennemi["fiche"]
	vue_ennemi.niveau = ennemi["niveau"]
	vue_ennemi.rarete = int(ennemi.get("rarete", 0))
	vue_ennemi.en_combat = true
	vue_ennemi.direction = 2
	vue_ennemi.position = Vector2(taille.x * 0.72, taille.y * (0.47 if hd else 0.42))
	if hd:
		vue_ennemi.hauteur = taille.y * 0.30 * float(ennemi["fiche"].get("echelle", 1.0))
	else:
		vue_ennemi.scale = Vector2(3, 3)
	scene.add_child(vue_ennemi)
	_maj_vie(info_ennemi, ennemi, false)


func _montrer_actif() -> void:
	if not _participants.has(actif):
		_participants.append(actif)
	if vue_actif:
		vue_actif.queue_free()
	var taille := get_viewport().get_visible_rect().size
	if actif.get("aventurier", false) and HerosCombat.existe(monde.donnees):
		# En combat, l'aventurier est peint (son portrait sur mesure, sinon celui de sa classe) ; en pixel art sur la carte.
		vue_actif = HerosCombat.new()
		vue_actif.hauteur = taille.y * 0.42
		scene.add_child(vue_actif)
		vue_actif.appliquer(monde.donnees)
	elif actif.get("aventurier", false):
		vue_actif = Personnage.new()
		scene.add_child(vue_actif)
		vue_actif.appliquer(monde.donnees)
		vue_actif.direction = 0
		vue_actif.scale = Vector2(3, 3)
	else:
		var hd := BeteHD.existe(str(actif["fiche"]["id"]))
		vue_actif = BeteHD.new() if hd else Creature.new()
		vue_actif.fiche = actif["fiche"]
		vue_actif.niveau = actif["niveau"]
		vue_actif.en_combat = true
		vue_actif.direction = 0
		if hd:
			vue_actif.hauteur = taille.y * 0.38 * float(actif["fiche"].get("echelle", 1.0))
		else:
			vue_actif.scale = Vector2(3.4, 3.4)
		scene.add_child(vue_actif)
	vue_actif.position = Vector2(taille.x * 0.27, taille.y * 0.7)
	_maj_vie(info_actif, actif, false)


# ------------------------------------------------------------------ Menus

func _vider() -> void:
	for b in actions.get_children():
		b.queue_free()
	for b in liste.get_children():
		b.queue_free()
	_droite.visible = false


func _bouton(parent: Control, txt: String, f: Callable, actif_ := true, icone := "") -> Button:
	_droite.visible = true
	var b := Button.new()
	b.text = txt
	b.disabled = not actif_
	b.custom_minimum_size = Vector2(188, 40)
	if icone != "":
		b.icon = Style.icone(icone)
		b.expand_icon = true
		b.add_theme_constant_override("icon_max_width", 22)
		if icone.begins_with("elements/"):
			b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		# Un nom long ne doit pas écraser l'icône : le texte se coupe avec des points de suspension.
		b.clip_text = true
		b.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		b.tooltip_text = txt
	b.pressed.connect(f)
	parent.add_child(b)
	return b


func _menu() -> void:
	_vider()
	texte.text = "Que fait [b]%s[/b] ?" % actif["nom"]
	if monde.equipe.size() >= EQUIPE_MAX and int(monde.quetes.get("ranch", 0)) < 1 and not ennemi.get("aventurier", false):
		texte.text += "\n[color=#9a8a6c][font_size=15]Équipe complète et pas encore de ranch : établis-toi pour en apprivoiser d'autres.[/font_size][/color]"
	for att in actif["attaques"]:
		var a: Array = att
		var permise: bool = str(a[1]) != str(epreuve.get("regles", {}).get("interdit", ""))
		var ba := _bouton(actions, a[0], func(): _tour({"type": "attaque", "attaque": a}), permise, "elements/" + str(a[1]))
		var ef := R.efficacite(str(a[1]), str(ennemi["element"])) if a[1] != "soin" else 1.0
		ba.tooltip_text = "%s — %s%s" % [a[0], _decrire(a),
			"\nTrès efficace contre %s" % ennemi["nom"] if ef > 1.0 else ("\nPeu efficace contre %s" % ennemi["nom"] if ef < 1.0 else "")]
		ba.add_theme_font_size_override("font_size", 15)
		if not permise:
			ba.tooltip_text = "Interdit dans cette épreuve : %s" % epreuve["regles"]["texte"]
	var comp := R.competence(str(heros.get("classe", "")), int(heros["niveau"])) if actif == heros else {}
	if not comp.is_empty():
		var libre: bool = not heros.get("competence_faite", false) and not (comp["effet"] == "furie" and heros["furie"] > 0)
		var b := _bouton(actions, "★ %s" % comp["nom"], func(): _tour({"type": "competence"}), libre)
		b.tooltip_text = comp["texte"] + ("" if libre else " (déjà utilisée dans ce combat)")
	var debout := _debout().filter(func(c): return c != actif)
	_bouton(actions, "Changer", func(): _choisir_creature(false), not debout.is_empty() and not actif.get("aventurier", false))
	var potions := 0
	for k in Potions.CATALOGUE:
		potions += int(monde.quetes.get(k, 0))
	var sans_potion: bool = epreuve.get("regles", {}).get("sans_potion", false)
	var bp := _bouton(actions, "Potion (%d)" % potions, _choisir_potion, potions > 0 and not sans_potion, "potion")
	if sans_potion:
		bp.tooltip_text = "Pas de potion dans cette épreuve."
	elif not _actives.is_empty():
		bp.tooltip_text = "Potions actives (%d/%d) : %s" % [_actives.size(), Potions.MAX_ACTIVES,
			", ".join(_actives.map(func(a): return "%s, %d tour(s)" % [Potions.CATALOGUE[a["cle"]]["nom"], a["tours"]]))]
	# Six créatures au plus : équipe pleine, la nouvelle (ou une ancienne) part au ranch, s'il y en a un.
	var place: bool = monde.equipe.size() < EQUIPE_MAX or int(monde.quetes.get("ranch", 0)) >= 1
	var libre: bool = ennemi.get("fiche", {}).get("capturable", true) and epreuve.is_empty()
	var ap := _bouton(actions, "Apprivoiser", func(): _tour({"type": "capture"}), place and libre, "mousse")
	if not epreuve.is_empty():
		ap.tooltip_text = "On n'apprivoise pas la créature d'un dresseur : elle a déjà quelqu'un."
	elif not libre:
		ap.tooltip_text = "Un gardien défait par la Brèche ne se laisse pas apprivoiser : il ne sait plus suivre personne."
	elif not place:
		ap.tooltip_text = "Ton équipe est complète (%d) et tu n'as pas encore de ranch où l'envoyer." % EQUIPE_MAX
	var qui := Peuples.allie(monde.quetes, str(monde.region))
	if qui != "" and epreuve.is_empty():    # un allié d'un peuple : une fois par combat, sans coûter le tour
		var p: Array = Peuples.PEUPLES[qui]
		var ba := _bouton(actions, "Appeler %s" % p[1], _appeler.bind(qui), not _appel_fait, "quete")
		ba.tooltip_text = "%s, %s (%s) : %s. Une fois par combat, sans perdre ton tour." % [p[1], p[2], p[0],
			"frappe l'adversaire sans l'achever" if p[3] == "frappe" else "soigne toute l'équipe"]
	_bouton(actions, "Abandonner" if not epreuve.is_empty() else "Fuir", func(): _tour({"type": "fuite"}))
	(actions.get_child(0) as Button).grab_focus.call_deferred()


## Le renfort d'un allié : il frappe (jamais le coup fatal : la victoire reste à l'équipe) ou il soigne.
func _appeler(qui: String) -> void:
	_appel_fait = true
	_vider()
	var p: Array = Peuples.PEUPLES[qui]
	var f := Peuples.force(monde.quetes, qui)
	Style.jouer("quete", -4.0)
	if p[3] == "frappe":
		var d := maxi(1, roundi(f * float(ennemi["pv_max"])))
		ennemi["pv"] = maxi(1, int(ennemi["pv"]) - d)
		_secouer(vue_ennemi, 10.0, 0.3)
		_maj_vie(info_ennemi, ennemi)
		await _dire("%s surgit à tes côtés et frappe %s !" % [p[1], ennemi["nom"]])
	else:
		for c in (equipe + [heros]).filter(func(c): return c["pv"] > 0):
			c["pv"] = mini(c["pv_max"], c["pv"] + roundi(f * float(c["pv_max"])))
		_maj_vie(info_actif, actif)
		await _dire("%s arrive et soigne toute ton équipe." % p[1])
	_menu()


## Le choix d'une potion : toutes celles du sac, chacune avec ce qu'elle fait ; boire coûte le tour.
## Trois effets durables au plus en même temps, et la même potion ne se cumule pas (Potions.refus).
func _choisir_potion() -> void:
	_vider()
	texte.text = "Quelle potion ? (elle coûte le tour)\n[color=#9a8a6c][font_size=15]Effets actifs : %d sur %d.[/font_size][/color]" \
		% [_actives.size(), Potions.MAX_ACTIVES]
	var blesse_equipe := false
	for c in equipe + [heros]:
		if c["pv"] > 0 and c["pv"] < c["pv_max"]:
			blesse_equipe = true
	var mal := int(actif.get("brulure", 0)) > 0 or int(actif.get("poison", 0)) > 0 or int(actif.get("sommeil", 0)) > 0
	var premier: Button = null
	for k in Potions.CATALOGUE:
		var n := int(monde.quetes.get(k, 0))
		if n <= 0:
			continue
		var cle: String = k
		var p: Dictionary = Potions.CATALOGUE[k]
		var non := Potions.refus(cle, _actives, actif["pv"] < actif["pv_max"], blesse_equipe, mal)
		var b := _bouton(actions, "%s (%d)" % [p["nom"], n], func(): _tour({"type": "potion", "cle": cle}), non == "", p["icone"])
		b.tooltip_text = Potions.texte(cle) + ("" if non == "" else "\n" + non)
		b.add_theme_font_size_override("font_size", 14)
		if premier == null and non == "":
			premier = b
	_bouton(actions, "Retour", _menu)
	if premier != null:
		premier.grab_focus.call_deferred()


## Une potion bue : soin tout de suite, ou effet qui dure (compté parmi les trois).
func _boire(cle: String) -> void:
	var p: Dictionary = Potions.CATALOGUE[cle]
	monde.quetes[cle] = int(monde.quetes.get(cle, 0)) - 1
	Style.jouer("ramasser")
	var cibles: Array = [actif]
	if p["cible"] == "equipe":
		cibles = (equipe + ([heros] if heros["pv"] > 0 else [])).filter(func(c): return c["pv"] > 0)
	for c in cibles:
		var soin := int(p.get("soin", 0)) + roundi(float(p.get("soin_pct", 0.0)) * float(c["pv_max"]))
		if R.mana_seuil == "soins":
			soin = soin / 2
		if soin > 0:
			c["pv"] = mini(c["pv_max"], c["pv"] + soin)
		if p.get("guerit", false):
			for etat in ["brulure", "poison", "sommeil"]:
				c.erase(etat)
	_maj_vie(info_actif, actif)
	if Potions.dure(cle):
		_actives.append({"cle": cle, "cible": "equipe" if p["cible"] == "equipe" else actif, "neuve": true,
			"tours": int(p.get("renfort", [0, 0, 0])[2]) if p.has("renfort") else int(p.get("regen", [0, 0])[1]) if p.has("regen") else int(p.get("protege", 0))})
	var qui: String = "toute l'équipe" if p["cible"] == "equipe" else str(actif["nom"])
	await _dire("%s : %s." % [p["nom"], Potions.texte(cle).split(" : ")[1].trim_suffix(".")] if p["cible"] == "equipe"
		else ("%s boit %s." if actif.get("aventurier", false) else "Tu donnes %s à %s.") % ([actif["nom"], p["nom"].to_lower()]
			if actif.get("aventurier", false) else [p["nom"].to_lower(), qui]))


## Le choix d'une créature : deux colonnes de trois, chacune avec sa vignette dans un cadre arrondi.
## Un clic sur la vignette montre sa fiche (stats, attaques, forces et faiblesses face à l'adversaire).
func _choisir_creature(force: bool) -> void:
	_vider()
	texte.text = ("Qui envoies-tu au combat ?" if force else "Qui prend la relève ? (changer coûte le tour)") \
		+ "\n[color=#9a8a6c][font_size=15]Clique sur une image pour voir la fiche de la créature.[/font_size][/color]"
	var grille := GridContainer.new()
	grille.columns = 2
	grille.add_theme_constant_override("h_separation", 14)
	grille.add_theme_constant_override("v_separation", 4)
	liste.add_child(grille)
	_droite.visible = true
	var premier: Button = null
	for c in equipe:
		var cc: Dictionary = c
		var rang := HBoxContainer.new()
		rang.add_theme_constant_override("separation", 6)
		grille.add_child(rang)
		rang.add_child(_vignette(cc))
		var b := _bouton(rang, "%s  niv. %d   %d/%d PV" % [cc["nom"], cc["niveau"], cc["pv"], cc["pv_max"]],
			func():
				if force:
					_envoyer(cc)
				else:
					_tour({"type": "changer", "vers": cc}), cc["pv"] > 0 and cc != actif)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(300, 40)
		if premier == null and not b.disabled:
			premier = b
	if not force:
		var r := _bouton(liste, "Retour", _menu)
		r.custom_minimum_size = Vector2(188, 30)
	if premier != null:
		premier.grab_focus.call_deferred()


## La vignette d'une créature : son visage dans un cadre arrondi ; un clic montre sa fiche.
func _vignette(c: Dictionary) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(46, 40)
	b.focus_mode = Control.FOCUS_NONE
	b.tooltip_text = "Voir la fiche de %s" % c["nom"]
	for etat in ["normal", "hover", "pressed"]:
		var st := StyleBoxFlat.new()
		st.bg_color = Color("3a2a1c") if etat != "hover" else Color("4a3826")
		st.border_color = Color("e8c27a") if etat == "hover" else Color("8a6a40")
		st.set_border_width_all(2)
		st.set_corner_radius_all(12)
		b.add_theme_stylebox_override(etat, st)
	if c.has("fiche"):
		var v := Bestiaire.visage(c["fiche"], true)
		v.size = Vector2(34, 34)
		v.position = Vector2(6, 3)
		if c["pv"] <= 0:
			v.modulate = Color(0.45, 0.45, 0.45)
		b.add_child(v)
	b.pressed.connect(func(): _fiche_creature(c))
	return b


## La fiche d'une créature, dans le cadre du texte : stats, attaques, et ce qu'elle vaut face à l'adversaire.
func _fiche_creature(c: Dictionary) -> void:
	texte.text = _texte_fiche(c, ennemi)


## La fiche, face à un adversaire (face) : stats (avec les renforts des potions), attaques et leur efficacité,
## et le danger que représente l'adversaire. Sert au clic sur une vignette et au survol des cadres de vie.
func _texte_fiche(c: Dictionary, face: Dictionary) -> String:
	var mien := _de_mon_cote(c)
	var st := {}
	for k in ["attaque", "defense", "vitesse"]:
		st[k] = roundi(c[k] * (Potions.facteur(_actives, c, k) if mien else 1.0))
	var t := "[b]%s[/b]  niv. %d · %s · %d/%d PV\n" % [c["nom"], c["niveau"], ELEMENTS.get(c["element"], c["element"]), c["pv"], c["pv_max"]]
	t += "[font_size=15]Attaque %d · Défense %d · Vitesse %d" % [st["attaque"], st["defense"], st["vitesse"]]
	t += " — %s" % ("plus rapide que %s" % face["nom"] if st["vitesse"] > face["vitesse"] else "plus lente que %s" % face["nom"])
	var lignes: Array = []
	for att in c["attaques"]:
		var a: Array = att
		var ef := R.efficacite(str(a[1]), str(face["element"])) if a[1] != "soin" else 1.0
		var note := "[color=#8dffb0]très efficace[/color]" if ef > 1.0 else ("[color=#ff9a8a]peu efficace[/color]" if ef < 1.0 else "normal")
		lignes.append("%s (%s, %s)" % [a[0], _decrire(a), note if a[1] != "soin" else "soigne"])
	t += "\n" + "\n".join(lignes)
	var pire := 1.0
	var subi := 1.0
	for att in face.get("attaques", []):
		if att[1] != "soin":
			pire = maxf(pire, R.efficacite(str(att[1]), str(c["element"])))
			subi = minf(subi, R.efficacite(str(att[1]), str(c["element"])))
	if pire > 1.0:
		t += "\n[color=#ff9a8a]Faiblesse : %s a une attaque très efficace contre elle.[/color]" % face["nom"]
	elif subi < 1.0:
		t += "\n[color=#8dffb0]Force : elle résiste aux attaques de %s.[/color]" % face["nom"]
	if mien:
		var siennes := _actives.filter(func(a): return a["cible"] is String or a["cible"] == c)
		if not siennes.is_empty():
			t += "\n[color=#c9a8ff]Potions : %s[/color]" % ", ".join(siennes.map(func(a): return "%s (%d tour(s))" % [Potions.CATALOGUE[a["cle"]]["nom"], a["tours"]]))
	return t + "[/font_size]"


## Le survol d'un cadre de vie : la fiche du combattant dans une bulle, sans toucher au texte du combat.
var _bulle: PanelContainer
var _bulle_texte: RichTextLabel


func _survol(info: Dictionary, a_moi: bool) -> void:
	var panneau: Control = info["panneau"]
	panneau.mouse_filter = Control.MOUSE_FILTER_STOP
	panneau.tooltip_text = ""
	for n in panneau.find_children("*", "Control", true, false):
		(n as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE    # la bulle ne clignote pas en passant sur la barre
	panneau.mouse_entered.connect(func():
		var c: Dictionary = actif if a_moi else ennemi
		if c.is_empty() or (actif.is_empty() or ennemi.is_empty()):
			return
		if _bulle == null:
			_bulle = PanelContainer.new()
			_bulle.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_bulle_texte = RichTextLabel.new()
			_bulle_texte.bbcode_enabled = true
			_bulle_texte.fit_content = true
			_bulle_texte.custom_minimum_size = Vector2(520, 0)
			_bulle_texte.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_bulle.add_child(_bulle_texte)
			add_child(_bulle)
		_bulle_texte.text = _texte_fiche(c, ennemi if a_moi else actif)
		_bulle.reset_size()
		var taille := get_viewport().get_visible_rect().size
		var pos := panneau.global_position + Vector2(0, panneau.size.y + 6)
		var dim := _bulle.get_combined_minimum_size()
		_bulle.position = Vector2(clampf(pos.x, 8, taille.x - dim.x - 8), clampf(pos.y, 8, taille.y - dim.y - 8))
		_bulle.visible = true)
	panneau.mouse_exited.connect(func():
		if _bulle:
			_bulle.visible = false)


# ------------------------------------------------------------------ Déroulement

func _tour(action: Dictionary) -> void:
	if occupe:
		return
	occupe = true
	_vider()
	var riposte := _choix_ennemi()
	var face := ennemi    # si l'adversaire tombe et qu'un autre arrive, le nouveau venu ne frappe pas ce tour-ci
	if action["type"] == "competence":
		var comp := R.competence(str(heros["classe"]), int(heros["niveau"]))
		heros["competence_faite"] = true
		if comp["effet"] == "attaque":
			action = {"type": "attaque", "attaque": comp["attaque"]}
	# Qui frappe d'abord : une attaque prioritaire (Piqué) passe devant ; sinon la plus rapide (ralentie, renforcée).
	var ma_vitesse: float = R.vitesse(actif) * Potions.facteur(_actives, actif, "vitesse")
	var sa_vitesse: float = R.vitesse(ennemi)
	var ma_prio: bool = action["type"] == "attaque" and action["attaque"].size() > 3 and action["attaque"][3] == "priorite"
	var sa_prio: bool = riposte.size() > 3 and riposte[3] == "priorite"
	# Une attaque lente (les plus fortes) passe en dernier : comme une priorité à l'envers.
	var mon_rang: int = (1 if ma_prio else 0) - (1 if action["type"] == "attaque" and action["attaque"].size() > 3 and action["attaque"][3] == "lent" else 0)
	var son_rang: int = (1 if sa_prio else 0) - (1 if riposte.size() > 3 and riposte[3] == "lent" else 0)
	var moi_d_abord: bool = action["type"] != "attaque" or mon_rang > son_rang or (mon_rang == son_rang
		and (ma_vitesse > sa_vitesse or (ma_vitesse == sa_vitesse and randf() < 0.5)))
	if moi_d_abord:
		await _agir(action)
		if _fin == "" and ennemi["pv"] > 0 and ennemi == face:
			await _riposter(riposte)
	else:
		await _riposter(riposte)
		if _fin == "" and actif["pv"] > 0:
			await _agir(action)
	if _fin == "":
		await _apres_tour()
	occupe = false
	if _fin != "":
		await _terminer()
	elif actif["pv"] > 0:
		_menu()


## « Feu · puissance 30 · brûlure (40 %) » : ce que fait une attaque, au survol de son bouton.
func _decrire(a: Array) -> String:
	if a[1] == "soin":
		return "Soin · rend 35 % des points de vie"
	var t := "%s · puissance %d" % [ELEMENTS.get(a[1], a[1]), a[2]]
	var effet: String = a[3] if a.size() > 3 else ""
	if effet != "":
		t += " · " + str(R.NOMS_EFFETS.get(effet, effet))
		if R.CHANCE_EFFET.has(effet):
			t += " (%d %%)" % roundi(R.chance_effet(a) * 100)
	return t


## Un combattant endormi ou étourdi perd son tour. Renvoie vrai s'il ne peut pas agir.
func _empeche(c: Dictionary) -> bool:
	var info: Dictionary = info_actif if c == actif else info_ennemi
	if int(c.get("sommeil", 0)) > 0:
		c["sommeil"] -= 1
		_maj_vie(info, c, false)
		await _dire("%s dort profondément." % c["nom"] if c["sommeil"] > 0 else "%s se réveille en sursaut." % c["nom"])
		return true
	if int(c.get("etourdi", 0)) > 0:
		c["etourdi"] = 0
		_maj_vie(info, c, false)
		await _dire("%s est étourdi et ne peut pas agir." % c["nom"])
		return true
	return false


func _agir(action: Dictionary) -> void:
	if action["type"] in ["attaque", "competence"] and await _empeche(actif):
		return
	match action["type"]:
		"attaque":
			await _attaquer(actif, ennemi, action["attaque"], true)
		"changer":
			await _dire("%s revient. %s, à toi !" % [actif["nom"], action["vers"]["nom"]])
			actif = action["vers"]
			_montrer_actif()
		"potion":
			await _boire(str(action.get("cle", "potions")))
		"competence":
			await _competence()
		"capture":
			await _apprivoiser()
		"fuite":
			if not epreuve.is_empty():
				await _dire("Tu lèves la main : tu abandonnes l'épreuve.")
				_fin = "fuite"
			elif randf() < R.chance_fuite(actif, ennemi):
				await _dire("Tu t'éloignes sans te retourner.")
				_fin = "fuite"
			else:
				await _dire("Impossible de fuir !")


## L'adversaire endormi perd son tour ; il se réveille quand le sommeil s'épuise.
func _riposter(riposte: Array) -> void:
	if await _empeche(ennemi):
		return
	await _attaquer(ennemi, actif, riposte, false)


## Compétence de classe de l'aventurier (hors attaques spéciales, traitées comme des attaques).
func _competence() -> void:
	var comp := R.competence(str(heros["classe"]), int(heros["niveau"]))
	var couleur := Color(1.6, 1.6, 2.2)
	match comp["effet"]:
		"bouclier", "garde", "furie":
			heros[comp["effet"]] = int(comp["tours"]) + 1
			couleur = {"bouclier": Color(1.2, 1.6, 2.4), "garde": Color(2.2, 2.0, 1.2), "furie": Color(2.2, 0.8, 0.6)}[comp["effet"]]
		"soin":
			heros["pv"] = mini(heros["pv_max"], heros["pv"] + int(heros["pv_max"] * float(comp["part"])))
			couleur = Color(1.8, 2.2, 1.6)
		"sommeil":
			ennemi["sommeil"] = int(comp["tours"])
			_maj_vie(info_ennemi, ennemi, false)
	Style.jouer("quete", -6.0)
	var tw := create_tween()
	tw.tween_property(vue_actif, "modulate", couleur, 0.2)
	tw.tween_property(vue_actif, "modulate", Color.WHITE, 0.5)
	_maj_vie(info_actif, heros)
	var phrases := {
		"bouclier": "%s tisse un bouclier de mana : les coups perdent la moitié de leur force.",
		"garde": "%s lève sa garde sacrée : sa défense double.",
		"furie": "%s laisse monter la furie : sa force grimpe pour trois tours !",
		"soin": "%s reçoit une bénédiction : ses blessures se referment.",
		"sommeil": "%s fredonne une berceuse…",
	}
	await _dire(phrases[comp["effet"]] % heros["nom"])
	if comp["effet"] == "sommeil":
		await _dire("%s s'endort." % ennemi["nom"])


func _apprivoiser() -> void:
	await _dire("Tu tends la main vers %s, doucement…" % ennemi["nom"])
	# La bête hésite : elle tremble autour de sa propre échelle (×3 pour le dessin LPC, ×1 pour la peinture).
	var base: Vector2 = vue_ennemi.scale
	var tw := create_tween().set_loops(3)
	tw.tween_property(vue_ennemi, "scale", base * Vector2(0.9, 1.1), 0.18)
	tw.tween_property(vue_ennemi, "scale", base, 0.18)
	await tw.finished
	var bonus := 0.15 if ennemi["fiche"]["famille"] == monde.lien() else 0.0
	if monde.marque():
		bonus -= 0.15   # la marque de la Brèche : les créatures se fient moins au voleur
	if randf() < R.chance_capture(ennemi, heros["niveau"]) + bonus:
		Style.jouer("capture", -4.0)
		var t2 := create_tween()
		t2.tween_property(vue_ennemi, "modulate", Color(2, 2, 1.6), 0.25)
		t2.tween_property(vue_ennemi, "modulate", Color.WHITE, 0.4)
		await t2.finished
		await _dire("%s t'accepte. Désormais, %s te suit." % [ennemi["nom"], "elle" if _feminin(ennemi) else "il"])
		_fin = "capture"
	else:
		Style.jouer("rate", -6.0)
		await _dire("%s se dérobe. Affaiblis-%s encore un peu." % [ennemi["nom"], "la" if _feminin(ennemi) else "le"])


func _choix_ennemi() -> Array:
	var cible := actif
	var meilleur: Array = ennemi["attaques"][0]
	for a in ennemi["attaques"]:
		if R.degats(ennemi, cible, a) > R.degats(ennemi, cible, meilleur):
			meilleur = a
	return meilleur if randf() > 0.3 else ennemi["attaques"][randi() % ennemi["attaques"].size()]


var _maree_tours := 0   # Épreuve de la Houle : les tours comptés pour la marée


func _attaquer(att: Dictionary, def: Dictionary, attaque: Array, de_mon_cote: bool) -> void:
	var vue_att = vue_actif if de_mon_cote else vue_ennemi
	var vue_def = vue_ennemi if de_mon_cote else vue_actif
	var info_def: Dictionary = info_ennemi if de_mon_cote else info_actif
	if attaque[1] == "soin":
		att["pv"] = mini(att["pv_max"], att["pv"] + int(att["pv_max"] * 0.35))
		_maj_vie(info_actif if de_mon_cote else info_ennemi, att)
		Style.jouer("ramasser")
		await _dire("%s prie : une lumière douce referme ses blessures." % att["nom"])
		return
	await _dire("%s utilise [b]%s[/b] !" % [att["nom"], attaque[0]], false)
	var special: String = attaque[3] if attaque.size() > 3 else ""
	# Les attaques à distance ont leur geste (boule de feu, rafales, rayon, crachat, âmes) ; les autres, l'élan.
	if attaque[1] in ["feu", "air", "lumiere", "poison", "esprit", "eau", "glace", "foudre", "ombre", "arcane", "dragon", "fusion", "plasma"]:
		await _animer(vue_att, vue_def, str(attaque[1]))
	elif vue_att.has_method("attaquer"):
		await vue_att.attaquer(vue_def.position).finished
	else:
		var depart: Vector2 = vue_att.position
		var vers: Vector2 = depart.lerp(vue_def.position, 0.18)
		var tw := create_tween()
		tw.tween_property(vue_att, "position", vers, 0.12).set_ease(Tween.EASE_OUT)
		tw.tween_property(vue_att, "position", depart, 0.18)
		await tw.finished
	# Les renforts des potions (ton côté seulement) : attaque de qui frappe, défense de qui encaisse.
	att["mod_attaque"] = Potions.facteur(_actives, att, "attaque") if _de_mon_cote(att) else 1.0
	def["mod_defense"] = Potions.facteur(_actives, def, "defense") if _de_mon_cote(def) else 1.0
	if special == "imprecis" and randf() >= R.PRECISION_IMPRECIS:    # une attaque forte mais hasardeuse
		await _dire("%s manque son coup !" % att["nom"])
		return
	var coups := randi_range(2, 4) if special == "multi" else 1
	var n := 0
	for k in coups:
		if k > 0:     # l'essaim revient à la charge : un coup de plus, plus vite
			var flash := create_tween()
			flash.tween_property(vue_def, "modulate", Color(2.2, 2.2, 2.2), 0.04)
			flash.tween_property(vue_def, "modulate", Color.WHITE, 0.1)
			_eclat(vue_def, str(attaque[1]))
			await _secouer(vue_def, 6.0, 0.14)
		n += R.degats(att, def, attaque, randf_range(0.85, 1.0))
	if attaque[1] == "terre":
		_secouer(scene, 9.0, 0.3)     # la terre tremble sous le coup
	if epreuve.get("regles", {}).get("maree", false):
		n = maxi(1, roundi(n * R.maree(_maree_tours, de_mon_cote)))
	def["pv"] = maxi(0, def["pv"] - n)
	Style.jouer("coup", -4.0)
	_eclat(vue_def, str(attaque[1]))
	_toucher(vue_def, n)
	_maj_vie(info_def, def)
	await get_tree().create_timer(0.45).timeout
	# Le drain rend la vie dès le coup porté, même quand il met l'adversaire à terre (sinon le coup fatal ne soignait pas).
	if attaque.size() > 3 and attaque[3] == "drain":
		att["pv"] = mini(att["pv_max"], att["pv"] + maxi(1, n / 2))
		_maj_vie(info_actif if de_mon_cote else info_ennemi, att)
		await _dire("%s reprend des forces." % att["nom"])
	if coups > 1:
		await _dire("Touché %d fois !" % coups)
	var e := R.efficacite(attaque[1], def["element"])
	if e > 1.0:
		await _dire("C'est très efficace !")
	elif e < 1.0:
		await _dire("Ce n'est pas très efficace…")
	if def["pv"] <= 0:
		Style.jouer("ko", -8.0)
		var t2 := create_tween().set_parallel()
		t2.tween_property(vue_def, "modulate:a", 0.0, 0.5)
		t2.tween_property(vue_def, "position:y", vue_def.position.y + 20, 0.5)
		await t2.finished
		await _dire("%s est à terre." % def["nom"])
		if def == ennemi and not await _ennemi_suivant():
			_fin = "victoire"
		return
	await _effet(att, def, attaque, n, de_mon_cote)


## L'effet d'une attaque, après les dégâts : il ne se cumule pas avec lui-même.
func _effet(att: Dictionary, def: Dictionary, attaque: Array, n: int, de_mon_cote: bool) -> void:
	var effet: String = attaque[3] if attaque.size() > 3 else ""
	if effet == "" or effet in ["perce", "critique"]:
		return
	if effet == "recul" and n > 0:    # la contrepartie d'une attaque forte : un quart des dégâts pour soi
		att["pv"] = maxi(1, int(att["pv"]) - maxi(1, roundi(n * R.PART_RECUL)))
		_maj_vie(info_actif if de_mon_cote else info_ennemi, att)
		await _dire("%s se blesse dans l'élan." % att["nom"])
		return
	if effet == "epuise":
		att["epuise"] = 3
		_maj_vie(info_actif if de_mon_cote else info_ennemi, att, false)
		await _dire("%s s'épuise : ses coups faiblissent." % att["nom"])
		return
	if effet in ["imprecis", "lent"]:
		return
	if R.CHANCE_EFFET.has(effet) and randf() >= R.chance_effet(attaque):
		return
	var info_def: Dictionary = info_ennemi if de_mon_cote else info_actif
	if effet in ["brulure", "poison", "sommeil"] and _de_mon_cote(def) and Potions.protege(_actives):
		await _dire("L'infusion protège %s." % def["nom"])
		return
	match effet:
		"brulure":
			if int(def.get("brulure", 0)) > 0:
				return
			def["brulure"] = 3
			await _dire("%s est brûlé !" % def["nom"])
		"poison":
			if int(def.get("poison", 0)) > 0:
				return
			def["poison"] = 4
			await _dire("%s est empoisonné !" % def["nom"])
		"sommeil":
			if int(def.get("sommeil", 0)) > 0:
				return
			def["sommeil"] = 2
			await _dire("%s s'endort." % def["nom"])
		"etourdi":
			def["etourdi"] = 1
			await _dire("%s est étourdi." % def["nom"])
		"ralentir":
			var lent := int(def.get("ralenti", 0)) > 0
			def["ralenti"] = 3
			if not lent:
				await _dire("%s est ralenti." % def["nom"])
		"affaiblir":
			var deja := int(def.get("affaibli", 0)) > 0
			def["affaibli"] = 3
			if not deja:
				await _dire("La défense de %s faiblit." % def["nom"])
		"drain":
			return     # déjà rendu au moment du coup (_attaquer)
	_maj_vie(info_def, def, false)


const COULEURS_ELEMENTS := {"feu": "ff7a2a", "air": "cfe8ff", "lumiere": "fff0a0", "plante": "8fe06a", "terre": "c8a070",
		"poison": "b46aff", "esprit": "7ad8ff", "eau": "3a8cff", "glace": "bff4ff", "foudre": "ffe94a", "combat": "ff5a4a",
		"ombre": "6a3a9a", "arcane": "9a7aff", "dragon": "3ad0a0", "fusion": "ff9a3a", "plasma": "ff6ae8"}


## L'éclat de l'élément sur la cible touchée : une gerbe d'étincelles de sa couleur.
func _eclat(vue: Node2D, element: String) -> void:
	var p := CPUParticles2D.new()
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = 36
	p.lifetime = 0.7
	p.spread = 180.0
	p.initial_velocity_min = 120.0
	p.initial_velocity_max = 320.0
	p.gravity = Vector2(0, 260 if element in ["terre", "plante"] else -40)
	p.damping_min = 120.0
	p.damping_max = 220.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 5.0
	var c := Color(COULEURS_ELEMENTS.get(element, "ffffff"))
	var g := Gradient.new()
	g.set_color(0, c.lightened(0.5))
	g.set_color(1, Color(c, 0.0))
	p.color_ramp = g
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	p.material = m
	p.position = vue.position + Vector2(0, -float(vue.get("hauteur")) * 0.45 if vue.get("hauteur") != null else -60.0)
	scene.add_child(p)
	p.emitting = true
	get_tree().create_timer(1.2).timeout.connect(p.queue_free)


func _toucher(vue: Node2D, n: int) -> void:
	var tw := create_tween()
	tw.tween_property(vue, "modulate", Color(3, 3, 3), 0.05)
	tw.tween_property(vue, "modulate", Color.WHITE, 0.15)
	var x := vue.position.x
	var t2 := create_tween()
	for k in 3:
		t2.tween_property(vue, "position:x", x + 8, 0.04)
		t2.tween_property(vue, "position:x", x - 8, 0.04)
	t2.tween_property(vue, "position:x", x, 0.04)
	# Chiffre des dégâts qui s'envole.
	var l := Label.new()
	l.text = "-%d" % n
	l.add_theme_font_size_override("font_size", 30)
	l.add_theme_color_override("font_color", Color("ffe08a"))
	l.add_theme_color_override("font_outline_color", Color("2a1208"))
	l.add_theme_constant_override("outline_size", 8)
	l.position = vue.position + Vector2(-20, -float(vue.get("hauteur")) * 0.95 if vue.get("hauteur") != null else -150.0)
	add_child(l)
	var t3 := create_tween().set_parallel()
	t3.tween_property(l, "position:y", l.position.y - 50, 0.8)
	t3.tween_property(l, "modulate:a", 0.0, 0.8).set_delay(0.3)
	t3.chain().tween_callback(l.queue_free)


func _apres_tour() -> void:
	if epreuve.get("regles", {}).get("maree", false):
		_maree_tours += 1
		if _maree_tours % 2 == 0:
			await _dire("La marée tourne : l'avantage passe %s." % ("de ton côté" if R.maree(_maree_tours, true) > 1.0 else "à l'adversaire"))
	for c0 in [actif, ennemi]:    # le héros rival d'un duel use aussi ses états
		for etat in ["furie", "bouclier", "garde"]:
			if int(c0.get(etat, 0)) > 0:
				c0[etat] -= 1
				_maj_vie(info_actif if c0 == actif else info_ennemi, c0, false)
	# Les potions qui durent : la régénération soigne, puis chacune s'use d'un tour.
	for a in _actives.duplicate():
		var p: Dictionary = Potions.CATALOGUE[a["cle"]]
		if p.has("regen") and a["cible"] is Dictionary and a["cible"]["pv"] > 0:
			var c: Dictionary = a["cible"]
			c["pv"] = mini(c["pv_max"], c["pv"] + maxi(1, roundi(float(p["regen"][0]) * c["pv_max"])))
			if c == actif:
				_maj_vie(info_actif, actif)
		if a.get("neuve", false):    # le tour où on la boit ne compte pas : « 3 tours », ce sont trois attaques de ta créature
			a["neuve"] = false
			continue
		a["tours"] -= 1
		if a["tours"] <= 0:
			_actives.erase(a)
			await _dire("L'effet de %s s'épuise." % p["nom"].to_lower())
	# Brûlure et poison blessent à la fin du tour ; l'affaiblissement s'use.
	for c in [actif, ennemi]:
		if c["pv"] <= 0:
			continue
		var info: Dictionary = info_actif if c == actif else info_ennemi
		for b in [["brulure", 12, "%s souffre de sa brûlure."], ["poison", 10, "Le poison ronge %s."]]:
			if int(c.get(b[0], 0)) > 0 and c["pv"] > 0:
				c[b[0]] -= 1
				c["pv"] = maxi(0, c["pv"] - maxi(1, int(c["pv_max"]) / int(b[1])))
				_maj_vie(info, c)
				await _dire(b[2] % c["nom"])
		for etat in ["affaibli", "ralenti", "epuise"]:
			if int(c.get(etat, 0)) > 0:
				c[etat] -= 1
				_maj_vie(info, c, false)
	if ennemi["pv"] <= 0:
		Style.jouer("ko", -8.0)
		var t2 := create_tween()
		t2.tween_property(vue_ennemi, "modulate:a", 0.0, 0.5)
		await t2.finished
		await _dire("%s est à terre." % ennemi["nom"])
		if await _ennemi_suivant():
			return
		_fin = "victoire"
		return
	if actif["pv"] > 0:
		return
	if not _debout().is_empty():
		occupe = false
		_choisir_creature(true)
		occupe = true
		await _attendre_envoi()
	elif actif != heros and (epreuve.is_empty() or epreuve.has("rival")):
		actif = heros
		_montrer_actif()
		await _entrer_en_duel()
	else:
		_fin = "defaite"


## L'adversaire est à terre : le dresseur envoie sa créature suivante, ou, dans un duel d'aventuriers,
## le héros rival s'avance. Vrai si le combat continue.
func _ennemi_suivant() -> bool:
	if not epreuve.get("suite", []).is_empty():
		var suivante: Array = epreuve["suite"].pop_front()
		_vaincus += 1
		vue_ennemi.queue_free()
		ennemi = R.creature(monde.fiches_creatures[suivante[0]], int(suivante[1]))
		_montrer_ennemi()
		await _dire("%s envoie %s !" % [epreuve["dresseur"], ennemi["nom"]])
		return true
	if epreuve.has("rival") and not _rival_entre:
		_rival_entre = true
		_vaincus += 1
		vue_ennemi.queue_free()
		ennemi = epreuve["rival"]
		_montrer_ennemi()
		await _dire("Plus une créature debout pour %s. [b]%s[/b] s'avance lui-même !" % [ennemi["nom"], ennemi["nom"]]
			if ennemi["apparence"].get("sexe", "") != "femme" else "Plus une créature debout pour %s. [b]%s[/b] s'avance elle-même !" % [ennemi["nom"], ennemi["nom"]])
		if actif != heros:
			await _dire("%s rappelle %s : entre aventuriers, on se fait face." % [heros["nom"], actif["nom"]])
			actif = heros
			_montrer_actif()
		await _capacite_rival()
		if heros.get("classe") == "barbare" and heros["furie"] <= 0:
			heros["furie"] = 3
			_maj_vie(info_actif, heros, false)
			await _dire("La furie du barbare s'éveille : sa force grimpe pour trois tours !")
		return true
	return false


## Le héros rival ouvre le face-à-face avec la compétence de sa classe.
func _capacite_rival() -> void:
	var comp := R.competence(str(ennemi["classe"]), int(ennemi["niveau"]))
	if comp.is_empty():
		return
	match comp["effet"]:
		"bouclier", "garde", "furie":
			ennemi[comp["effet"]] = int(comp["tours"])
			_maj_vie(info_ennemi, ennemi, false)
			var tw := create_tween()
			tw.tween_property(vue_ennemi, "modulate", {"bouclier": Color(1.2, 1.6, 2.4), "garde": Color(2.2, 2.0, 1.2),
				"furie": Color(2.2, 0.8, 0.6)}[comp["effet"]], 0.2)
			tw.tween_property(vue_ennemi, "modulate", Color.WHITE, 0.5)
			await _dire("%s : [b]%s[/b] ! %s" % [ennemi["nom"], comp["nom"], comp["texte"]])
		"sommeil":
			heros["sommeil"] = int(comp["tours"])
			_maj_vie(info_actif, heros, false)
			await _dire("%s chante une [b]%s[/b] : %s s'endort." % [ennemi["nom"], comp["nom"], heros["nom"]])
		"attaque":
			ennemi["attaques"] = ennemi["attaques"] + [comp["attaque"]]
			await _dire("%s garde en réserve son [b]%s[/b]." % [ennemi["nom"], comp["nom"]])


var _envoye := false


func _envoyer(c: Dictionary) -> void:
	actif = c
	_montrer_actif()
	_envoye = true


func _attendre_envoi() -> void:
	_envoye = false
	while not _envoye:
		await get_tree().process_frame
	await _dire("%s, à toi !" % actif["nom"])


func _entrer_en_duel() -> void:
	await _dire("Plus aucune créature debout. [b]%s[/b] s'avance pour le duel !" % heros["nom"])
	if heros.get("classe") == "barbare" and heros["pv"] > 0:
		heros["furie"] = 3
		_maj_vie(info_actif, heros, false)
		var tw := create_tween()
		tw.tween_property(vue_actif, "modulate", Color(2.2, 0.8, 0.6), 0.2)
		tw.tween_property(vue_actif, "modulate", Color.WHITE, 0.5)
		await _dire("La furie du barbare s'éveille : sa force grimpe pour trois tours !")


func _terminer() -> void:
	_vider()
	if _fin == "victoire" or _fin == "capture":
		var gain := R.experience(ennemi["niveau"]) * (1 + _vaincus)
		if monde.lien() == "Esprits":
			gain = int(gain * 1.25)
		if monde.marque():
			gain = int(gain * 0.75)   # la marque de la Brèche : moins d'expérience
		var monte: Array = []
		var plafond := R.niveau_max(int(monde.quetes.get("sceaux", 0)))
		# Une équipe reste une équipe : celles qui ont combattu gagnent tout, les autres la moitié.
		# L'aventurier gagne tout (la moitié dans une épreuve, où ses créatures se battent),
		# avec le rattrapage s'il est sous le niveau de la bête.
		var reste := int(gain * R.PART_EQUIPE)
		var qui: Array = equipe.duplicate()
		qui.append(heros)
		var gain_heros := int(gain * (2.0 if epreuve.has("rival") else (1.0 if epreuve.is_empty() else R.PART_HEROS_EPREUVE))
			* R.rattrapage(int(heros["niveau"]), int(ennemi["niveau"])))
		for c in qui:
			if c["pv"] <= 0 and c != heros:
				continue
			var entree: Dictionary = c["entree"] if c.has("entree") else monde.aventurier_etat
			# Un duel d'aventuriers fait grandir le héros deux fois plus : c'est lui qu'on y mesure.
			var part := gain_heros if c == heros else (gain if _participants.has(c) else reste)
			entree["xp"] = int(entree.get("xp", 0)) + part
			if c != heros and int(entree["niveau"]) >= plafond:
				# Les sceaux des peuples fixent la limite de niveau des créatures.
				entree["xp"] = mini(int(entree["xp"]), R.seuil(int(entree["niveau"])) - 1)
				monte.append("%s a atteint la limite de tes sceaux (niv. %d). Un Sceau des peuples la relèvera." % [c["nom"], plafond])
				continue
			while int(entree["xp"]) >= R.seuil(int(entree["niveau"])) and (c == heros or int(entree["niveau"]) < plafond):
				entree["xp"] = int(entree["xp"]) - R.seuil(int(entree["niveau"]))
				entree["niveau"] = int(entree["niveau"]) + 1
				monte.append("%s passe au niveau %d !" % [c["nom"], entree["niveau"]])
				for nouvelle in R.nouvelles_attaques(c, int(entree["niveau"])):
					monte.append("%s apprend [b]%s[/b] !" % [c["nom"], nouvelle[0]])
				if c == heros:
					entree["points"] = int(entree.get("points", 0)) + R.POINTS_PAR_NIVEAU
					monte.append(Touches.texte("%d points d'attribut à répartir : touche {aventurier}.") % R.POINTS_PAR_NIVEAU)
		var repos := equipe.filter(func(c): return c["pv"] > 0 and not _participants.has(c)).size()
		await _dire(("Victoire ! " if _fin == "victoire" else "") + "Ceux qui ont combattu gagnent %d points d'expérience" % gain
			+ (", le reste de l'équipe %d." % reste if repos > 0 else ".") + (" %s : %d." % [heros["nom"], gain_heros] if gain_heros != gain else ""))
		for m in monte:
			Style.jouer("quete", -6.0)
			await _dire(m)
	elif _fin == "defaite":
		await _dire("%s vacille et pose un genou au sol : le duel est perdu." % heros["nom"] if epreuve.has("rival")
			else "Tes créatures sont à terre : l'épreuve est perdue." if not epreuve.is_empty()
			else "Ta vue se brouille… tout devient noir.")
	# Les blessures restent : on garde les PV de chacun.
	for c in equipe:
		c["entree"]["pv"] = c["pv"]
	monde.aventurier_etat["pv"] = heros["pv"]
	var voile := ColorRect.new()
	voile.color = Color(0, 0, 0, 0)
	voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(voile)
	await create_tween().tween_property(voile, "color:a", 1.0, 0.45).finished
	fini.emit(_fin)
	queue_free()


func _dire(t: String, attendre := true) -> void:
	texte.text = t
	texte.visible_ratio = 0.0
	var tw := create_tween()
	tw.tween_property(texte, "visible_ratio", 1.0, clampf(t.length() * 0.018, 0.2, 0.9))
	await tw.finished
	if attendre:
		await get_tree().create_timer(0.75).timeout


func _premier_debout() -> Dictionary:
	var d := _debout()
	return d[0] if not d.is_empty() else heros


func _debout() -> Array:
	return equipe.filter(func(c): return c["pv"] > 0)


func _de_mon_cote(c: Dictionary) -> bool:
	return c == heros or c in equipe


# ------------------------------------------------------------------ Gestes des attaques

## Le centre du corps d'une vue de combat (peinte : selon sa hauteur ; dessin LPC : un peu au-dessus des pieds).
func _centre(vue: Node2D) -> Vector2:
	var h = vue.get("hauteur")
	return vue.position + Vector2(0, -float(h) * 0.45 if h != null else -60.0)


## Le geste d'une attaque à distance, jusqu'à l'impact (l'éclat de l'élément suit, dans _attaquer).
func _animer(vue_att: Node2D, vue_def: Node2D, element: String) -> void:
	var a := _centre(vue_att)
	var b := _centre(vue_def)
	# Elle se ramasse avant de lancer.
	var tw := create_tween()
	tw.tween_property(vue_att, "position", vue_att.position + (a - b).normalized() * 10.0, 0.1)
	tw.tween_property(vue_att, "position", vue_att.position, 0.12)
	match element:
		"feu":
			Style.jouer("coup", -10.0)
			await _projectile(a, b, Color(1.0, 0.45, 0.1), 50.0, 22.0, 0.42)
		"poison":
			await _projectile(a, b, Color(0.65, 0.3, 1.0), 110.0, 12.0, 0.45)    # un crachat qui retombe
		"air":
			for k in 3:     # trois rafales coupantes, l'une après l'autre
				_projectile(a + Vector2(0, (k - 1) * 18.0), b + Vector2(0, (k - 1) * 14.0), Color(0.85, 0.95, 1.0), 0.0, 6.0, 0.22)
				await get_tree().create_timer(0.08).timeout
			await get_tree().create_timer(0.2).timeout
			var recul := create_tween()
			recul.tween_property(vue_def, "position", vue_def.position + (b - a).normalized() * 18.0, 0.08)
			recul.tween_property(vue_def, "position", vue_def.position, 0.2)
		"lumiere":
			var rayon := Line2D.new()
			rayon.points = PackedVector2Array([a, b])
			rayon.width = 14.0
			rayon.default_color = Color(1.0, 0.95, 0.6, 0.0)
			rayon.material = _additif()
			scene.add_child(rayon)
			var t2 := create_tween()
			t2.tween_property(rayon, "default_color:a", 1.0, 0.08)
			t2.tween_property(rayon, "width", 4.0, 0.25)
			t2.parallel().tween_property(rayon, "default_color:a", 0.0, 0.25)
			_eclair(Color(1, 1, 0.9, 0.45), 0.3)
			await get_tree().create_timer(0.12).timeout
			t2.finished.connect(rayon.queue_free)
		"esprit":
			_eclair(Color(0.05, 0.0, 0.12, 0.4), 0.6)    # l'air s'assombrit
			for k in 6:     # des âmes qui convergent sur la cible
				var depart := b + Vector2.from_angle(TAU * k / 6.0) * 120.0
				_projectile(depart, b, Color(0.55, 0.85, 1.0), 0.0, 7.0, 0.4)
			await get_tree().create_timer(0.42).timeout
		"eau":
			for k in 3:     # un jet, puis deux gouttes qui suivent
				_projectile(a, b + Vector2(0, (k - 1) * 10.0), Color(0.25, 0.6, 1.0), 40.0, 14.0 - k * 3.0, 0.36)
				await get_tree().create_timer(0.06).timeout
			await get_tree().create_timer(0.3).timeout
		"glace":
			for k in 3:     # trois éclats de givre, droits et rapides
				_projectile(a + Vector2(0, (k - 1) * 14.0), b + Vector2(0, (k - 1) * 10.0), Color(0.8, 0.97, 1.0), 0.0, 6.0, 0.2)
				await get_tree().create_timer(0.07).timeout
			await get_tree().create_timer(0.18).timeout
		"foudre":
			var arc := Line2D.new()     # un éclair en zigzag, d'un coup
			var pts := PackedVector2Array([a])
			for k in range(1, 7):
				pts.append(a.lerp(b, k / 7.0) + Vector2(randf_range(-10, 10), randf_range(-22, 22)))
			pts.append(b)
			arc.points = pts
			arc.width = 5.0
			arc.default_color = Color(1.0, 0.95, 0.4)
			arc.material = _additif()
			scene.add_child(arc)
			_eclair(Color(1, 1, 0.7, 0.5), 0.2)
			Style.jouer("coup", -8.0)
			var t3 := create_tween()
			t3.tween_property(arc, "default_color:a", 0.0, 0.3)
			t3.finished.connect(arc.queue_free)
			await get_tree().create_timer(0.15).timeout
		"ombre":
			_eclair(Color(0.0, 0.0, 0.0, 0.5), 0.6)    # la lumière s'éteint un instant
			for k in 5:     # des griffes d'ombre qui se referment
				_projectile(b + Vector2.from_angle(TAU * k / 5.0 + 0.6) * 100.0, b, Color(0.45, 0.2, 0.65), 0.0, 8.0, 0.34)
			await get_tree().create_timer(0.36).timeout
		"arcane":
			_eclair(Color(0.5, 0.4, 1.0, 0.25), 0.4)
			await _projectile(a, b, Color(0.65, 0.5, 1.0), 70.0, 12.0, 0.5)    # un trait qui décrit une courbe
		"dragon":
			_secouer(scene, 6.0, 0.25)
			await _projectile(a, b, Color(0.2, 0.85, 0.65), 20.0, 26.0, 0.42)    # un souffle lourd
		"fusion":
			await _projectile(a, b, Color(1.0, 0.55, 0.15), 120.0, 18.0, 0.5)    # une motte de magma qui retombe
			_secouer(scene, 5.0, 0.2)
		"plasma":
			var faisceau := Line2D.new()
			faisceau.points = PackedVector2Array([a, b])
			faisceau.width = 18.0
			faisceau.default_color = Color(1.0, 0.45, 0.95, 0.0)
			faisceau.material = _additif()
			scene.add_child(faisceau)
			var t4 := create_tween()
			t4.tween_property(faisceau, "default_color:a", 1.0, 0.06)
			t4.tween_property(faisceau, "width", 3.0, 0.3)
			t4.parallel().tween_property(faisceau, "default_color:a", 0.0, 0.3)
			t4.finished.connect(faisceau.queue_free)
			_eclair(Color(1, 0.6, 1, 0.35), 0.25)
			await get_tree().create_timer(0.14).timeout


## Une boule lumineuse et sa traînée, de a à b (arc : hauteur de la courbe).
func _projectile(a: Vector2, b: Vector2, couleur: Color, arc: float, taille: float, duree: float) -> void:
	var boule := Polygon2D.new()
	var pts := PackedVector2Array()
	for k in 12:
		pts.append(Vector2.from_angle(TAU * k / 12.0) * taille)
	boule.polygon = pts
	boule.color = couleur
	boule.material = _additif()
	scene.add_child(boule)
	var trainee := CPUParticles2D.new()
	trainee.amount = 40
	trainee.lifetime = 0.35
	trainee.local_coords = false
	trainee.gravity = Vector2.ZERO
	trainee.spread = 180.0
	trainee.initial_velocity_min = 5.0
	trainee.initial_velocity_max = 25.0
	trainee.scale_amount_min = taille * 0.25
	trainee.scale_amount_max = taille * 0.5
	trainee.color = couleur
	var fondu := Gradient.new()
	fondu.set_color(0, couleur)
	fondu.set_color(1, Color(couleur, 0.0))
	trainee.color_ramp = fondu
	trainee.material = _additif()
	boule.add_child(trainee)
	var tw := create_tween()
	tw.tween_method(func(t: float): boule.position = a.lerp(b, t) + Vector2(0, -sin(t * PI) * arc), 0.0, 1.0, duree)
	await tw.finished
	trainee.emitting = false
	boule.color.a = 0.0
	get_tree().create_timer(0.5).timeout.connect(boule.queue_free)


## Un voile de couleur sur tout l'écran, qui s'efface (éclair de lumière, ombre de l'esprit).
func _eclair(couleur: Color, duree: float) -> void:
	var voile := ColorRect.new()
	voile.color = couleur
	voile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(voile)
	var tw := create_tween()
	tw.tween_property(voile, "color:a", 0.0, duree)
	tw.finished.connect(voile.queue_free)


## Une secousse : la scène entière (séisme) ou une seule vue (coup de l'essaim).
func _secouer(n: Node2D, force: float, duree: float) -> void:
	var depart := n.position
	var tw := create_tween()
	for k in 6:
		tw.tween_property(n, "position", depart + Vector2(randf_range(-force, force), randf_range(-force, force) * 0.5), duree / 6.0)
	tw.tween_property(n, "position", depart, 0.04)
	await tw.finished


func _additif() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m

