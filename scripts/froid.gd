extends Node
## L'essai de l'acte II (tâche N1), joué au Guet du Nord : le froid, le blizzard, les feux de veille et une
## parole donnée avec un délai. Il ne vit que pendant la quête « Les feux de veille » de Halvard : le reste de
## l'acte I ne change pas.
## La parole (quetes.parole_feux) : 0 rien, 1 donnée, 2 tenue, 3 rompue, 4 rompue puis réparée.

const Peuples = preload("res://scripts/peuples.gd")
const R = preload("res://scripts/froid_regles.gd")

const QUETE := "feux_veille"
const FEUX := [["taiga", 0, 0], ["lac", 0, 0], ["glaces", 0, 0]]
const RAYON := 95.0              # la chaleur d'un feu, en pixels
const RECHAUFFE := 28.0          # chaleur rendue par seconde, près d'un feu
const BLIZZARD := Vector2(22.0, 32.0)     # durée d'un blizzard, en secondes (de … à …)
const ACCALMIE := Vector2(25.0, 40.0)

var monde
var chaleur := 100.0
var souffle := 14.0              # avant le prochain blizzard (positif), ou ce qu'il en reste (négatif)
var feux: Array = []             # [numéro, Sprite2D, PointLight2D, la case libre à côté]
var refuge := Vector2.INF        # le dernier feu où l'on s'est réchauffé
var _seuil := 100                # le dernier avertissement donné (50, puis 25)
var _actif := false
var _boite: PanelContainer
var _barre: ProgressBar
var _style_barre: StyleBoxFlat
var _etat: Label
var _parole: Label
var _givre: TextureRect


func preparer(p_monde) -> void:
	monde = p_monde
	_interface()
	if monde.region == "nordhal" and int(monde.quetes.get("feux_allumes", 0)) > 0:
		_poser()    # une partie rechargée : les feux déjà rallumés brûlent encore


func en_cours() -> bool:
	return monde.region == "nordhal" and int(monde.quetes.get(QUETE, 0)) == 1 \
		and int(monde.quetes.get("feux_allumes", 0)) < FEUX.size()


func blizzard() -> bool:
	return _actif and souffle < 0.0


## À chaque image, dehors comme sous un toit. Un menu, un dialogue ou un combat arrêtent le froid et le délai.
func vivre(delta: float) -> void:
	if monde.joueur.bloque:
		return
	var q: Dictionary = monde.quetes
	if int(q.get("parole_feux", 0)) == 1 and not q.has("parole_feux_reste"):
		q["parole_feux_reste"] = R.DELAI
		monde.carnet("J'ai donné ma parole à Halvard : trois feux de veille, rallumés avant %d heures." % R.heures(R.DELAI))
	if R.user_delai(q, delta):
		_rompre()
	if en_cours() != _actif:
		_basculer(not _actif)
	_montrer()
	if not _actif:
		return
	var dehors: bool = monde.dedans == null
	_vent(delta, dehors)
	if not dehors or _au_chaud():
		chaleur = minf(100.0, chaleur + RECHAUFFE * delta)
		if chaleur > 60.0:
			_seuil = 100
		return
	chaleur -= R.perte(blizzard(), monde.est_nuit(), _fourrure(), _bete_de_feu()) * delta
	for s in [50, 25]:
		if chaleur < s and _seuil > s:
			_seuil = s
			monde.hud.dire("Tes doigts s'engourdissent. Cherche un feu." if s == 50 else "Tu ne sens plus tes mains. Vite, un feu !", "pierre_givre")
			Style.jouer("lieu", -6.0)
			break
	if chaleur <= 0.0:
		_tomber()


## Près du grand feu, dans le village, ou près d'un feu de veille rallumé.
func _au_chaud() -> bool:
	if monde.ile.zone_px(monde.joueur.position) == monde.Ile.Zone.NORDHAL:
		refuge = monde.ile.lieu("feu", 0, 2)
		return true
	for f in feux:
		if _allume(f[0]) and monde.joueur.position.distance_to(f[1].position) < RAYON:
			refuge = f[3]
			return true
	return false


func _allume(n: int) -> bool:
	return int(monde.quetes.get("feu_veille_%d" % n, 0)) == 1


func _fourrure() -> bool:
	return str(monde.aventurier_etat.get("porte", {}).get("torse", "")).begins_with("cape_fourrure")


func _bete_de_feu() -> bool:
	return monde.equipe.any(func(e): return monde.fiches_creatures.get(e["id"], {}).get("element", "") == "feu")


func _vent(delta: float, dehors: bool) -> void:
	var avant := souffle < 0.0
	if avant:
		souffle += delta
		if souffle >= 0.0:
			souffle = randf_range(ACCALMIE.x, ACCALMIE.y)
			monde.hud.dire("Le vent retombe. On voit de nouveau les sapins.", "lieu")
	else:
		souffle -= delta
		if souffle <= 0.0:
			souffle = -randf_range(BLIZZARD.x, BLIZZARD.y)
			monde.hud.dire("Le blizzard se lève ! Il ralentit le pas et vole la chaleur.", "pierre_givre")
			Style.jouer("lieu", -4.0)
	if dehors:
		monde.joueur.bonus_vitesse = monde._vitesse(blizzard())
		monde._voile(blizzard(), 0.5)


## Le froid gagne : on se réveille au dernier feu, sans rien perdre d'autre que du temps.
func _tomber() -> void:
	monde._arreter_auto()
	if refuge == Vector2.INF:
		refuge = monde.ile.lieu("feu", 0, 2)
	monde.joueur.position = refuge
	monde._trace.clear()
	monde._repit = 4.0
	monde._ecran_noir_court()
	chaleur = 60.0
	_seuil = 100
	souffle = ACCALMIE.x
	var parole := int(monde.quetes.get("parole_feux", 0)) == 1
	if R.user_delai(monde.quetes, R.RETARD):
		_rompre()
	else:
		monde.hud.dire("Quelqu'un t'a traîné jusqu'au feu. %d heures ont passé%s." % [R.heures(R.RETARD), ", et ta parole attend" if parole else ""], "lieu")
	monde.sauver()


func _rompre() -> void:
	Peuples.gagner(monde.quetes, "nordiques", -10)
	monde.carnet("Je n'ai pas tenu ma parole à Halvard. Au Guet, tout le monde le sait déjà.")
	monde.hud.dire("Le délai est passé : ta parole est rompue. Le Guet le sait déjà. Les feux, eux, restent à rallumer.", "quete")
	Style.jouer("rate", -4.0)
	monde.sauver()


## Le feu éteint à portée de main, ou -1.
func proche() -> int:
	if _actif and monde.dedans == null:
		for f in feux:
			if not _allume(f[0]) and monde.joueur.position.distance_to(f[1].position) < 52.0:
				return f[0]
	return -1


## Où mène le suivi de quête : le feu éteint le plus proche.
func cible() -> Vector2:
	var m := Vector2.INF
	for f in feux:
		if not _allume(f[0]) and monde.joueur.position.distance_to(f[1].position) < monde.joueur.position.distance_to(m):
			m = f[3]
	return m


func allumer(n: int) -> void:
	var tenue := R.rallumer(monde.quetes, n)
	_poser()
	Style.jouer("quete", -4.0)
	var k := int(monde.quetes["feux_allumes"])
	if tenue:
		Peuples.gagner(monde.quetes, "nordiques", 15)
		monde.carnet("Les trois feux de veille brûlent, et j'ai tenu ma parole à Halvard.")
		monde.hud.dire("Les trois feux brûlent : ta parole est tenue. Retourne voir Halvard.", "quete")
	elif k >= FEUX.size():
		monde.hud.dire("Les trois feux brûlent. Retourne voir Halvard.", "quete")
	else:
		monde.hud.dire("Le feu prend. Du village, on doit le voir (%d sur %d)." % [k, FEUX.size()], "veilleuse")
	monde.sauver()


func _basculer(oui: bool) -> void:
	_actif = oui
	if oui:
		chaleur = 100.0
		souffle = 14.0
		_seuil = 100
		_poser()
	else:
		monde.joueur.bonus_vitesse = monde._vitesse(false)
		if monde._voile_tempete != null:
			create_tween().tween_property(monde._voile_tempete.get_child(0), "color:a", 0.0, 1.5)
			monde._sable_tempete.emitting = false


## Les trois feux de veille, éteints ou rallumés selon la quête. Ils restent là une fois la quête finie.
func _poser() -> void:
	if feux.is_empty():
		for n in FEUX.size():
			var s: Sprite2D = monde._sprite_tuile("nordhal_feu_eteint")
			s.position = monde._pres_libre(FEUX[n][0], FEUX[n][1], FEUX[n][2])
			var l := PointLight2D.new()
			l.texture = monde._texture_halo()
			l.texture_scale = 1.3
			l.color = Color(1.0, 0.6, 0.3)
			l.position = Vector2(0, -16)
			s.add_child(l)
			monde.entites.add_child(s)
			var c := Vector2i(s.position / float(monde.ile.T))
			monde.ile.deco[monde.ile.idx(c.x, c.y)] = monde.Ile.Deco.OCCUPE    # on contourne le feu, on ne marche pas dedans
			feux.append([n, s, l, _a_cote(c)])
	for f in feux:
		f[1].texture = _image("nordhal_feu" if _allume(f[0]) else "nordhal_feu_eteint")
		f[2].enabled = _allume(f[0])


func _image(nom: String) -> Texture2D:
	return ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://assets/tuiles/%s.png" % nom)))


## La case libre qui touche un feu, d'abord celle du sud : on s'y tient, et on s'y réveille.
func _a_cote(c: Vector2i) -> Vector2:
	for d in [Vector2i(0, 1), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, 1)]:
		var p: Vector2 = Vector2(c + d) * monde.ile.T + Vector2(16, 22)
		if monde.joueur._libre(p):
			return p
	return monde.ile.lieu("feu", 0, 2)


# ------------------------------------------------------------------ L'affichage

func _interface() -> void:
	var couche := CanvasLayer.new()    # le givre au bord de l'écran, sous l'interface
	couche.layer = 0
	add_child(couche)
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 1.0)
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color(0.85, 0.94, 1.0, 0.0))
	g.gradient.add_point(0.5, Color(0.85, 0.94, 1.0, 0.0))
	g.gradient.set_color(g.gradient.get_point_count() - 1, Color(0.85, 0.94, 1.0, 1.0))
	_givre = TextureRect.new()
	_givre.texture = g
	_givre.stretch_mode = TextureRect.STRETCH_SCALE
	_givre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_givre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_givre.modulate.a = 0.0
	couche.add_child(_givre)
	_boite = PanelContainer.new()
	var s := Style.boite(Color(0.09, 0.06, 0.04, 0.82), Color("7a5a32"), 2, 6)
	s.set_content_margin_all(10)
	_boite.add_theme_stylebox_override("panel", s)
	_boite.position = Vector2(14, 44)
	_boite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boite.visible = false
	monde.hud.add_child(_boite)
	monde.hud.move_child(_boite, 0)    # sous les panneaux et les dialogues
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 5)
	_boite.add_child(col)
	_etat = _ligne(col, Style.PARCHEMIN)
	_barre = ProgressBar.new()
	_barre.show_percentage = false
	_barre.custom_minimum_size = Vector2(210, 12)
	_barre.add_theme_stylebox_override("background", Style.boite(Color("1d1712"), Color("4a3a28"), 1, 4))
	_style_barre = Style.boite(Color("ff9a3a"), Color("ff9a3a"), 0, 4)
	_barre.add_theme_stylebox_override("fill", _style_barre)
	col.add_child(_barre)
	_parole = _ligne(col, Style.OR_VIF)


func _ligne(col: VBoxContainer, couleur: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", 14)
	l.add_theme_color_override("font_color", couleur)
	col.add_child(l)
	return l


func _montrer() -> void:
	var parole := int(monde.quetes.get("parole_feux", 0)) == 1
	_boite.visible = _actif or parole
	_givre.modulate.a = move_toward(_givre.modulate.a, clampf((45.0 - chaleur) / 45.0, 0.0, 0.9) if _actif and monde.dedans == null else 0.0, 0.02)
	if not _boite.visible:
		return
	_etat.visible = _actif
	_barre.visible = _actif
	_parole.visible = parole
	if _actif:
		var abri: bool = monde.dedans != null or _au_chaud()
		_etat.text = "Chaleur : %d %%  ·  %s" % [ceili(chaleur), "au chaud" if abri else ("blizzard" if blizzard() else "froid")]
		_barre.value = chaleur
		_style_barre.bg_color = Color("6fb8ff").lerp(Color("ff9a3a"), clampf((chaleur - 20.0) / 50.0, 0.0, 1.0))
	if parole:
		var h := R.heures(float(monde.quetes.get("parole_feux_reste", R.DELAI)))
		_parole.text = "Parole donnée à Halvard : %d heure%s" % [h, "s" if h > 1 else ""]
	_boite.reset_size()
