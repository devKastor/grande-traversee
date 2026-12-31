extends Node2D
## Le monde : La Hurlante, l'aventurier, les habitants d'Ambiosse, la caméra, la carte et les dialogues.

const Ile = preload("res://scripts/ile.gd")
const Joueur = preload("res://scripts/joueur.gd")
const Pnj = preload("res://scripts/pnj.gd")
const Artisans = preload("res://scripts/artisans.gd")
const Portrait = preload("res://scripts/portrait.gd")
const Dialogue = preload("res://scripts/dialogue.gd")
const Apparence = preload("res://scripts/apparence.gd")
const Hud = preload("res://scripts/hud.gd")
const Sauvegarde = preload("res://scripts/sauvegarde.gd")
const Quetes = preload("res://scripts/quetes.gd")
const HautsFaits = preload("res://scripts/hauts_faits.gd")
const Objet = preload("res://scripts/objet.gd")
const Creature = preload("res://scripts/creature.gd")
const Cortege = preload("res://scripts/cortege.gd")
const Combat = preload("res://scripts/combat.gd")
const Cinematique = preload("res://scripts/cinematique.gd")
const ScenesOvox = preload("res://scripts/scenes_ovox.gd")
const ChoixLien = preload("res://scripts/choix_lien.gd")
const Liens = preload("res://scripts/liens.gd")
const Regles = preload("res://scripts/regles_combat.gd")
const Sac = preload("res://scripts/sac.gd")
const PanneauSac = preload("res://scripts/panneau_sac.gd")
const PanneauAventurier = preload("res://scripts/panneau_aventurier.gd")
const PanneauBestiaire = preload("res://scripts/panneau_bestiaire.gd")
const PanneauRanch = preload("res://scripts/panneau_ranch.gd")
const ChoixCapture = preload("res://scripts/choix_capture.gd")
const Ranch = preload("res://scripts/ranch.gd")
const Suivi = preload("res://scripts/suivi.gd")
const Interieur = preload("res://scripts/interieur.gd")
const Donjon = preload("res://scripts/donjon.gd")
const Arene = preload("res://scripts/arene.gd")
const Duels = preload("res://scripts/duels.gd")
const Commis = preload("res://scripts/commis.gd")
const Rarete = preload("res://scripts/rarete.gd")
const PanneauCommis = preload("res://scripts/panneau_commis.gd")
const Equipement = preload("res://scripts/equipement.gd")
const Peuples = preload("res://scripts/peuples.gd")
const Metiers = preload("res://scripts/metiers.gd")
const Froid = preload("res://scripts/froid.gd")
const VOLS := [preload("res://scripts/vol.gd"), preload("res://scripts/vol_vents.gd")]    # les paliers bâtis, dans l'ordre
const Recolte = preload("res://scripts/recolte.gd")
const PanneauAtelier = preload("res://scripts/panneau_atelier.gd")
const SAC_DE := {"bois_ramasse": "sac_branche", "mousses_ramassees": "sac_mousse", "palmes_ramassees": "sac_palme",
	"racines_ramassees": "sac_racine", "argile_ramassee": "sac_argile", "sel_ramasse": "sac_sel", "ecailles_ramassees": "sac_ecaille"}
const EQUIPE_MAX := 6
const LIEUX_CARTE := ["NORD", "SUD", "OUEST", "VOLCAN"]
const PORTEE := 44.0
## Chaque région : son générateur de carte et ses habitants.
const REGIONS := {
	"hurlante": ["res://scripts/ile.gd", "res://donnees/pnj.json"],
	"sablerive": ["res://scripts/sablerive.gd", "res://donnees/pnj_sablerive.json"],
	"nefra": ["res://scripts/nefra.gd", "res://donnees/pnj_nefra.json"],
	"orvent": ["res://scripts/orvent.gd", "res://donnees/pnj_orvent.json"],
	"elenwe": ["res://scripts/elenwe.gd", "res://donnees/pnj_elenwe.json"],
	"khazdur": ["res://scripts/khazdur.gd", "res://donnees/pnj_khazdur.json"],
	"azurea": ["res://scripts/azurea.gd", "res://donnees/pnj_azurea.json"],
	"nordhal": ["res://scripts/nordhal.gd", "res://donnees/pnj_nordhal.json"],
	"septmers": ["res://scripts/septmers.gd", "res://donnees/pnj_septmers.json"],
	"conclave": ["res://scripts/conclave.gd", "res://donnees/pnj_conclave.json"],
	"marches": ["res://scripts/marches.gd", "res://donnees/pnj_marches.json"],
}

var region := "hurlante"
var dedans = null              # l'intérieur où se trouve l'aventurier, ou null dehors
var _piece: Node2D             # le dessin de la pièce
var _hote = null               # l'habitant, chez lui
var _porte_active: Dictionary = {}
var _retour := Vector2.ZERO    # où ressortir
var _portes: Array = []        # {n, genre, px, qui, nom}
var _porte_proche: Dictionary = {}
var _pres_coffre := false
var _lecture: Array = []        # l'objet à lire tout près, dans une pièce : [x, y, id, nom]
var _lectures := {}             # donnees/lectures.json : les objets à lire, par genre de pièce
var _salle := -1               # la salle du donjon où l'on se trouve (-1 : pas dans un donjon)
var gardiens: Array = []       # les gardiens de cette salle
var _grille: Sprite2D = null
var _donjon := "tal_ashir"     # quel donjon : tal_ashir, citernes ou racines
var _tempete := 0.0              # secondes avant la prochaine tempête (positif) ou restantes (négatif)
var _voile_tempete: CanvasLayer = null
var _sable_tempete: CPUParticles2D = null    # les grains de la tempête, dans le monde
var _khamsin := 0.0             # secondes avant que l'ombre du dragon repasse
var _arene_pnj: Array = []      # les fiches des dresseurs, qui vivent dans l'arène
var _dresseurs: Array = []     # leurs personnages, quand on est dedans
var recoltes: Array = []       # plantes et filons
var _recolte_proche = null
var _forge: Node2D             # le chantier puis la forge de Kadir, à Sablerive

var ile
var joueur
var donnees: Dictionary
var habitants: Array = []
var hud
var dialogue
var zone_actuelle := -1
var proche = null
var quetes: Dictionary = {}
var objets: Array = []
var _places_objets: Array = []    # [def, case, id] : où chaque objet à ramasser pousse, pour qu'il repousse
const REPOUSSE_OBJET := 600.0     # secondes de jeu avant qu'un objet cueilli revienne
var entites: Node2D
var fiches_creatures: Dictionary = {}
var sauvages: Array = []
var _flairee := false          # le message « elles ont flairé ta marque » n'est dit qu'une fois par carte
var equipe: Array = []        # [{id, niveau}] : les créatures qui suivent l'aventurier (6 au plus)
var compagnes: Array = []
var morceaux: Array = []     # [texture, position] : la carte, pour le décor des combats
var _voile_devant: ShaderMaterial    # la couche des cimes et des toits, éclaircie autour de l'aventurier
var _dessus: Array = []      # [texture, position] : relief et objets d'une région aux sols peints (pour le plan)
var aventurier_etat: Dictionary = {"niveau": 1, "xp": 0}
var combat = null
var _repit := 0.0             # quelques secondes sans rencontre après un combat
var _seve := 0.0
var _sac_plein_dit := 0.0
var _trace: Array = []        # positions passées de l'aventurier, pour la file des compagnes
var _avant_dialogue: Dictionary = {}
var ranch: Array = []          # créatures au ranch : {id, niveau, xp}
var ranch_lieu = null          # le pré clos, une fois l'aventurier établi
var _ranch_betes: Array = []
var _pres_du_ranch := false
var froid                      # le froid et la parole donnée (froid.gd)
var suivi                      # le suivi de quête, sous la carte ronde
var auto_marche := false
var _astar: AStarGrid2D
var _cible_auto := Vector2.INF
var _essais_auto := 0
var _sable_noir: Array = []    # cases de la côte noire, pour la quête de Corentin
var _coins: Dictionary = {}    # un point de chaque coin de l'île à voir, pour celle d'Anouk
var _arbre_proche := Vector2i(-1, -1)  # sapin des landes à portée de hache
var _arbres_coupes: Dictionary = {}    # case du tronc -> heure où la branche a repoussé
var _coupe := 0.0                      # l'aventurier coupe : il ne bouge pas pendant ce temps
const REPOUSSE := 120.0


func preparer(d: Dictionary, partie: Dictionary = {}) -> void:
	donnees = d.duplicate()
	quetes = partie.get("quetes", {})
	Sac.migrer(quetes)    # une partie d'avant les compartiments du paquetage
	Regles.eveil_dragons = int(quetes.get("sceaux", 0))
	_maj_marque()
	equipe = partie.get("equipe", [])
	ranch = partie.get("ranch", [])
	aventurier_etat = partie.get("aventurier", aventurier_etat)
	Equipement.distinguer(aventurier_etat)    # les doublons forgés avant le correctif reçoivent leur numéro
	region = partie.get("region", "hurlante")
	if not REGIONS.has(region):
		region = "hurlante"
	# Après le premier acte, la route des marches : en cours tant qu'on n'y a pas mis les pieds.
	if int(quetes.get("acte1", 0)) == 1 and not quetes.has("vers_marches") and int(quetes.get("bastion", 0)) == 0:
		quetes["vers_marches"] = 1
	if region == "marches" and int(quetes.get("vers_marches", 0)) == 1:
		quetes["marches_atteintes"] = 1
		quetes["vers_marches"] = 2
	for c in Apparence.CLASSES:
		if c[0] == donnees["classe"]:
			donnees["classe_nom"] = c[1]
	ile = load(REGIONS[region][0]).new()
	if region == "marches" and int(quetes.get("bastion", 0)) >= 2:
		ile.bastion = true
		ile.variante = "bastion"
	ile.generer(7)
	# Sols peints : le shader des sols, puis le relief et les objets par-dessus ; sinon la carte LPC entière.
	var sols_peints: Node2D = ile.noeud_sols() if not ile.dessus.is_empty() else null
	if sols_peints:
		add_child(sols_peints)
		for m in ile.dessus:
			var s := Sprite2D.new()
			s.texture = ImageTexture.create_from_image(m[0])
			s.centered = false
			s.position = m[1]
			add_child(s)
			_dessus.append([s.texture, m[1]])
		_voile_devant = ShaderMaterial.new()
		_voile_devant.shader = preload("res://scripts/devant.gdshader")
		for m in ile.devant:    # cimes et toits par-dessus les personnages : on se voit passer derrière
			var s := Sprite2D.new()
			s.material = _voile_devant
			s.texture = ImageTexture.create_from_image(m[0])
			s.centered = false
			s.position = m[1]
			s.z_index = 20
			add_child(s)
	for m in ile.morceaux:
		var tex := ImageTexture.create_from_image(m[0])
		if sols_peints == null:
			var s := Sprite2D.new()
			s.texture = tex
			s.centered = false
			s.position = m[1]
			add_child(s)
		morceaux.append([tex, m[1]])
	ile.morceaux.clear()
	ile.dessus.clear()
	ile.devant.clear()

	# Personnages triés par profondeur : qui est plus bas passe devant.
	entites = Node2D.new()
	entites.y_sort_enabled = true
	add_child(entites)

	joueur = Joueur.new()
	joueur.ile = ile
	joueur.donnees = donnees
	joueur.position = ile.depart
	if partie.has("position"):
		var p: Array = partie["position"]
		var pos := Vector2(float(p[0]), float(p[1]))
		if ile.marchable_px(pos):
			joueur.position = pos
	elif partie.get("arrivee", "") != "":
		joueur.position = ile.lieu(partie["arrivee"], -1, 1)
	entites.add_child(joueur)

	var fiches = JSON.parse_string(FileAccess.get_file_as_string(REGIONS[region][1]))
	fiches.append_array(Artisans.pour(region, quetes))    # un métier d'atelier appris : son artisan dans chaque village
	for f in fiches:
		if f.has("si") and int(quetes.get(f["si"][0], 0)) < int(f["si"][1]):
			continue    # pas encore là : il arrive avec l'histoire (ex. Aubert, une fois ramené du Seuil)
		if f["lieu"][0] == "arene":
			_arene_pnj.append(f)
			continue
		if f["id"] == "ewen" and int(quetes.get("commis", 0)) >= 2:
			continue    # il voyage avec l'aventurier (_poser_commis)
		if f.has("sauf") and int(quetes.get(f["sauf"][0], 0)) >= int(f["sauf"][1]):
			continue    # parti ailleurs (les rivaux, après un premier duel)
		var h = Pnj.new()
		h.donnees = f
		h.ile = ile
		var l: Array = f["lieu"]
		h.position = ile.lieu(l[0], int(l[1]), int(l[2]))
		h.maison = h.position
		entites.add_child(h)
		habitants.append(h)
	_poser_objets()
	_poser_recoltes()
	_poser_forge()
	_poser_puits()
	_poser_empreintes()
	_poser_jarres()
	_poser_malle()
	_poser_pousse()
	_poser_borne_cogue()
	_poser_jumelle()
	_poser_cretes()
	_poser_lanterne()
	_poser_fleurs()
	_poser_greve(true)
	_lister_portes()
	_reperes()
	_poser_creatures()
	_poser_commis()
	_poser_fondelune()

	var cam := Camera2D.new()
	cam.zoom = Vector2(2, 2)
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = ile.W * Ile.T
	cam.limit_bottom = ile.H * Ile.T
	# Caméra fixée sur l'aventurier, sans amorti : avec le rendu accroché au pixel, l'amorti arrondissait la caméra
	# et les objets différemment d'une image à l'autre, et tout ondulait d'un pixel pendant une marche continue.
	cam.position_smoothing_enabled = false
	joueur.add_child(cam)

	_hud()
	froid = Froid.new()
	add_child(froid)
	froid.preparer(self)


func _hud() -> void:
	hud = Hud.new()
	add_child(hud)
	_traces_connues()
	hud.preparer(ile, "%s — %s" % [donnees["nom"], donnees.get("classe_nom", "")])
	# Le plan zoomable : la même carte que le monde, sols peints compris.
	hud.plan_vue.garnir(morceaux, ile.noeud_sols() if not _dessus.is_empty() else null, _dessus)
	hud.testeur_demande.connect(func():
		quetes["testeur"] = 0 if int(quetes.get("testeur", 0)) == 1 else 1
		hud.mettre_testeur(int(quetes["testeur"]) == 1)
		hud.dire("Mode testeur " + ("allumé : M, clic droit sur le plan pour s'y téléporter ; clic sur une région du monde pour y aller." if int(quetes["testeur"]) == 1 else "éteint."), "lieu")
		sauver())
	hud.teleporter.connect(_teleporter)
	hud.plan_vue.fournir_creatures = gps_creatures
	hud.plan_vue.niveau_heros.connect(fixer_niveau_heros)
	hud.plan_vue.niveau_actuel = func(): return int(aventurier_etat["niveau"])
	hud.plan_vue.regenerer.connect(func():
		regenerer_creatures()
		hud.plan_vue.maj_gps())
	hud.voyager_vers.connect(func(r):
		if int(quetes.get("testeur", 0)) == 1 and REGIONS.has(r) and r != region:
			hud.basculer_plan()
			_voyager(r))
	hud.mettre_testeur(OS.is_debug_build() and int(quetes.get("testeur", 0)) == 1)
	_appliquer_lien()
	hud.quitter.connect(func():
		sauver()
		get_tree().quit())
	hud.accueil.connect(_retour_accueil)
	hud.journal_demande.connect(func(): hud.basculer_journal(Quetes.journal(quetes, _quete_suivie().get("id", "")), _pages_journal()))
	hud.meta_journal.connect(_meta_journal)
	hud.sac_demande.connect(func(): if combat == null and not dialogue.visible: _ouvrir_sac(false))
	hud.etabli_demande.connect(_etabli_portatif)
	hud.vol_demande.connect(func(palier):
		hud.basculer_menu()
		_voler(palier))
	hud.apparence_demande.connect(_ajuster_apparence)
	hud.sauvegarder.connect(func():
		hud.dire("Partie sauvegardée." if sauver() else "La sauvegarde a échoué.", "sauver")
		hud.basculer_menu())
	suivi = Suivi.new()
	hud.add_child(suivi)
	suivi.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	suivi.offset_left = -264
	suivi.offset_right = -14
	suivi.offset_top = 14 + 196 + 52
	suivi.grow_horizontal = Control.GROW_DIRECTION_BEGIN    # s'il s'élargit, c'est vers la gauche, jamais hors de l'écran
	suivi.aller_demande.connect(_basculer_auto)
	suivi.journal_demande.connect(func():    # un clic sur le bandeau : toutes les quêtes
		if not hud.journal.visible and combat == null and not dialogue.visible:
			hud.basculer_journal(Quetes.journal(quetes, _quete_suivie().get("id", "")), _pages_journal()))
	suivi.visible = false
	dialogue = Dialogue.new()
	hud.add_child(dialogue)
	dialogue.ferme.connect(_fin_dialogue)


func _poser_objets() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for def in Quetes.OBJETS:
		var cases: Array = []
		var z: int = Ile.Zone[def[2]]
		var sol_voulu: int = Ile.Sol[def[3]]
		for y in ile.H:
			for x in ile.W:
				var i: int = ile.idx(x, y)
				if ile.zone[i] == z and ile.sol[i] == sol_voulu and ile.deco[i] == Ile.Deco.RIEN and ile.pied[i] == 0:
					cases.append(Vector2i(x, y))
		for n in mini(def[4], cases.size()):
			var c: Vector2i = cases[rng.randi_range(0, cases.size() - 1)]
			_places_objets.append([def, c, "%s_%d" % [def[0], n]])
	_repousser_objets()


## Ce qu'on cueille repousse : une palme, une branche ou un cristal pris revient à sa place dix minutes
## de jeu plus tard. Sans quoi une quête qui en redemande (Hamid et ses palmes) devient impossible.
func _repousser_objets() -> void:
	var t := float(quetes.get("temps_jeu", 0.0))
	var presents := {}
	for o in objets:
		presents[o.id] = true
	for p in _places_objets:
		var def: Array = p[0]
		var id: String = p[2]
		if presents.has(id) or float(quetes.get("pris_" + id, 0.0)) > t:
			continue
		var o = Objet.new()
		o.id = id
		o.compteur = def[0]
		o.nom = def[1]
		o.couleur = def[5]
		o.icone = def[6]
		o.position = Vector2(p[1]) * ile.T + Vector2(16, 20)
		entites.add_child(o)
		objets.append(o)


func _poser_creatures() -> void:
	for f in JSON.parse_string(FileAccess.get_file_as_string("res://donnees/creatures.json")):
		fiches_creatures[f["id"]] = f
	_semer_sauvages(11)
	_former_equipe()
	_installer_ranch()
	if region == "marches":
		_terres_grises()
	_chasse.call_deferred()


## Les bêtes de la nature : chaque espèce dans sa zone et sur ses sols, sa rareté tirée au sort.
## graine 11 au chargement (mêmes places) ; le testeur peut tout ressemer avec une autre graine.
func _semer_sauvages(graine: int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = graine
	for f in fiches_creatures.values():
		if f.get("donjon", false):
			continue    # les gardiens des donjons n'errent pas dans la nature
		var z: int = Ile.Zone[f["zone"]]
		var sols: Array = []
		for s in f["sols"]:
			sols.append(Ile.Sol[s])
		var cases: Array = []
		for i in ile.W * ile.H:
			if ile.zone[i] == z and ile.sol[i] in sols and ile.deco[i] == Ile.Deco.RIEN and ile.pied[i] == 0:
				cases.append(i)
		if cases.is_empty():
			continue
		for n in int(f["nombre"]):
			var i: int = cases[rng.randi_range(0, cases.size() - 1)]
			var c = Creature.new()
			c.fiche = f
			c.ile = ile
			c.niveau = rng.randi_range(f["niveaux"][0], f["niveaux"][1])
			if f.get("capturable", true):    # les défaites de la Brèche aussi : les marches ont leurs bêtes d'exception
				c.rarete = Regles.tirer_rarete(randf())    # une sur 12 normale, sur 40 rare, sur 150 épique
			c.position = Vector2(i % ile.W, i / ile.W) * ile.T + Vector2(16, 24)
			c.gite = c.position
			c.set_meta("semee", true)
			entites.add_child(c)
			sauvages.append(c)


## Testeur : les bêtes de la nature ressemées (autres places, autres raretés) ; gardiens et bêtes de quête restent.
func regenerer_creatures() -> void:
	if int(quetes.get("testeur", 0)) != 1 or not OS.is_debug_build() or combat != null:
		return
	for c in sauvages.duplicate():
		if is_instance_valid(c) and c.has_meta("semee"):
			sauvages.erase(c)
			c.queue_free()
	_semer_sauvages(randi())
	_chasse()
	hud.dire("Créatures ressemées : %d bêtes." % sauvages.size(), "lieu")


## Testeur : le GPS du plan. [position, rareté, nom, niveau, traquée] des bêtes de la nature.
## Le niveau des bêtes de la région : le plus haut niveau des bêtes qui y errent (sert de repère au rattrapage).
func niveau_region() -> int:
	var n := 1
	for f in fiches_creatures.values():
		if str(f.get("region", "")) == region and int(f.get("nombre", 0)) > 0:
			n = maxi(n, int(f["niveaux"][1]))
	return n


## De l'expérience pour l'aventurier hors combat (une quête rendue) ; ses niveaux montent comme au combat.
func _xp_aventurier(gain: int, pourquoi: String) -> void:
	var a := aventurier_etat
	a["xp"] = int(a.get("xp", 0)) + gain
	var avant := int(a["niveau"])
	while int(a["xp"]) >= Regles.seuil(int(a["niveau"])):
		a["xp"] = int(a["xp"]) - Regles.seuil(int(a["niveau"]))
		a["niveau"] = int(a["niveau"]) + 1
		a["points"] = int(a.get("points", 0)) + Regles.POINTS_PAR_NIVEAU
	var monte := int(a["niveau"]) - avant
	hud.dire("« %s » : +%d d'expérience pour %s.%s" % [pourquoi, gain, donnees["nom"],
		(" Niveau %d ! %d points d'attribut à répartir." % [int(a["niveau"]), monte * Regles.POINTS_PAR_NIVEAU]) if monte > 0 else ""], "quete")


## Testeur : fixe le niveau de l'aventurier (les points d'attribut suivent, l'expérience repart de zéro).
func fixer_niveau_heros(n: int) -> void:
	var a := aventurier_etat
	var avant := int(a["niveau"])
	n = clampi(n, 1, 99)
	a["niveau"] = n
	a["xp"] = 0
	a["points"] = maxi(0, int(a.get("points", 0)) + (n - avant) * Regles.POINTS_PAR_NIVEAU)
	a.erase("pv")    # PV pleins au nouveau niveau
	hud.dire("Testeur : %s passe au niveau %d." % [donnees["nom"], n], "quete")
	sauver()


func gps_creatures() -> Array:
	var l: Array = []
	for c in sauvages:
		if is_instance_valid(c) and c.visible:
			l.append([c.position, int(c.rarete), str(c.fiche["nom"]), int(c.niveau), c.has_meta("traquee")])
	return l


func _prime(c) -> void:
	quetes["chasse_%s_%d" % [region, int(c.get_meta("traquee"))]] = 1
	var prime: int = 20 + int(c.niveau) * 4
	quetes["pieces"] = int(quetes.get("pieces", 0)) + prime
	var d := Peuples.gagner(quetes, Peuples.de_region(region), 8)
	hud.dire("Chasse réussie : %d pièces de prime.%s" % [prime, " %s : te voilà %s." % [Peuples.PEUPLES[Peuples.de_region(region)][0], d] if d != "" else ""], "piece")


## La chasse du jour : dans chaque région, une bête rare que les gens du coin ont vue rôder.
## Une par région et par jour de jeu ; la vaincre ou l'apprivoiser rapporte pièces et réputation.
func _chasse() -> void:
	var jour := int(float(quetes.get("temps_jeu", 0.0)) / (JOUR_SECONDES + NUIT_SECONDES))
	if quetes.has("chasse_%s_%d" % [region, jour]) or Peuples.de_region(region) == "":
		return
	var l: Array = sauvages.filter(func(c): return c.fiche.get("capturable", true) and not gardiens.has(c))
	if l.is_empty():
		return
	var c = l[absi(hash("%s%d" % [region, jour])) % l.size()]
	c.fixer_rarete(maxi(2, int(c.rarete)))
	c.set_meta("traquee", jour)
	await get_tree().create_timer(2.5).timeout
	if is_instance_valid(c) and hud != null:
		hud.dire("On parle d'un %s rare qui rôde %s. Une prime pour qui le traque." % [c.fiche["nom"], _cote(c.position - joueur.position)], "quete")


## Les Terres grises (acte II, provisoire) : au nord-est des marches, le monde déteint à mesure qu'on
## avance, et une bête défaite blessée attend, sans fuir ni attaquer. Rien n'est tranché sur ce qu'on
## pourra faire pour elle : la question « apaiser » est posée à l'auteur.
var _gris: CanvasModulate = null
var _blessee = null
func _terres_grises() -> void:
	_gris = CanvasModulate.new()
	add_child(_gris)
	# Le halo de la Lampe de porteur : une lueur bleue autour de l'aventurier, quand il la porte.
	var g := Gradient.new()
	g.set_color(0, Color(0.42, 0.69, 1.0, 0.42))
	g.set_color(1, Color(0.42, 0.69, 1.0, 0.0))
	g.add_point(0.55, Color(0.42, 0.69, 1.0, 0.16))
	var tex := GradientTexture2D.new()
	tex.gradient = g
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 256
	tex.height = 256
	_halo_lampe = Sprite2D.new()
	_halo_lampe.texture = tex
	_halo_lampe.scale = Vector2(1.2, 0.9)
	_halo_lampe.position = Vector2(0, 8)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_halo_lampe.material = mat
	_halo_lampe.show_behind_parent = true
	_halo_lampe.visible = false
	joueur.add_child(_halo_lampe)
	var but := Vector2i(int(ile.W * 0.8), int(ile.H * 0.32))
	for r in 30:
		for k in 16:
			var p: Vector2 = Vector2(but) * ile.T + Vector2(16, 24) + Vector2.from_angle(k * TAU / 16.0) * r * ile.T
			if ile.marchable_px(p):
				var c = Creature.new()
				c.fiche = fiches_creatures["harfroid_defait"]
				c.ile = ile
				c.niveau = 44
				c.position = p
				c.gite = p
				c.blessee = true
				entites.add_child(c)
				c._etiquette.text = "%s\nune plaie grise au flanc" % c.fiche["nom"]
				c._etiquette.size = Vector2(160, 24)
				c._etiquette.position.x = -80.0
				_blessee = c
				return


var _borne4_vue := false

# ------------------------------------------------------------------ La caravane de Fadil (Sablerive)
var _caravane: Array = []          # le chemin (points) de la route du sel, calculé une fois
var _caravane_i := 0.0             # où en est Fadil sur ce chemin
var _caravane_sens := 1.0
const HALTE_SECONDES := 45.0      # « une nuit » au relais du désert, à l'échelle du jeu
var _halte := 0.0                 # secondes de halte qui restent à Fadil
var _feu_halte: Node2D = null
var _invites_feu: Array = []      # les voyageurs qui rejoignent le feu, le temps de la halte
## [fiche, place autour du feu] : un nain de Khazdur qui descend vendre ses runes, une relayeuse d'Orvent.
const INVITES_FEU := [
	[{"id": "bodrik_feu", "nom": "Bodrik", "role": "graveur de runes de Khazdur", "rayon": 0,
		"apparence": {"sexe": "homme", "classe": "paladin", "peau": "light", "coiffure": "ch_courte", "cheveux": "ginger",
			"yeux": "gray", "barbe": "barbe_pleine", "tenue": "brown", "style": "normale", "fantaisie": ""}}, Vector2(-58, -4)],
	[{"id": "yselle_feu", "nom": "Yselle", "role": "relayeuse centaure d'Orvent", "rayon": 0,
		"apparence": {"sexe": "femme", "classe": "archer", "peau": "olive", "coiffure": "ch_tresse", "cheveux": "chestnut",
			"yeux": "green", "barbe": "", "tenue": "forest", "style": "normale", "fantaisie": "", "centaure": "bai"}}, Vector2(34, 64)],
]
var _chameaux: Array = []


## Le chemin de la route du sel, d'étape en étape, en contournant les maisons (A* sur la carte).
func _preparer_caravane() -> void:
	var fadil = habitants.filter(func(h): return h.donnees["id"] == "fadil")
	quetes["fadil_halte"] = 0    # une halte ne survit pas à un départ : Fadil reprend la route au retour
	if region != "sablerive" or fadil.is_empty():
		return
	var g := AStarGrid2D.new()
	g.region = Rect2i(0, 0, ile.W, ile.H)
	g.cell_size = Vector2(ile.T, ile.T)
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.update()
	for y in ile.H:
		for x in ile.W:
			g.set_point_solid(Vector2i(x, y), not joueur._libre(Vector2(x, y) * ile.T + Vector2(16, 22)))
			var s: int = ile.sol[ile.idx(x, y)]
			g.set_point_weight_scale(Vector2i(x, y), 1.0 if s in [Ile.Sol.CHEMIN, Ile.Sol.PAVE] else 2.5)
	var etapes: Array = TRACES["sablerive"][1]
	for k in range(1, etapes.size()):
		var a := Vector2i(ile.lieu(etapes[k - 1], 0, 2) / float(ile.T))
		var b := Vector2i(ile.lieu(etapes[k], 0, 2) / float(ile.T))
		g.set_point_solid(a, false)
		g.set_point_solid(b, false)
		for id in g.get_id_path(a, b, true):
			_caravane.append(Vector2(id) * ile.T + Vector2(16, 22))
	var tex := ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://assets/tuiles/desert_chameau.png")))
	for n in 2:
		var c := Sprite2D.new()
		c.texture = tex
		c.offset = Vector2(0, -tex.get_height() / 2.0 + 6)
		entites.add_child(c)
		_chameaux.append(c)


## À chaque image : Fadil avance (aller-retour), ses chameaux le suivent ; il s'arrête près du voyageur.
var _caravane_prete := false


func _vivre_caravane(delta: float) -> void:
	if not _caravane_prete and dedans == null:
		_caravane_prete = true
		_preparer_caravane()
	if _caravane.size() < 2:
		return
	var fadil = habitants.filter(func(h): return h.donnees["id"] == "fadil")[0]
	fadil.pause = 1.0    # sa propre flânerie est suspendue : c'est la route qui le mène
	var arret: bool = fadil.occupe or dialogue.visible or joueur.position.distance_to(fadil.position) < 70.0
	if _halte > 0.0:    # la nuit au relais : on ne repart qu'à la fin, et pas au milieu d'une histoire
		arret = true
		if not dialogue.visible:
			_halte -= delta
			if _halte <= 0.0:
				_fin_halte()
	elif not arret:
		_caravane_i += _caravane_sens * delta * 1.1    # environ une case par seconde : un pas de chameau
		if _caravane_i >= _caravane.size() - 1 or _caravane_i <= 0.0:
			if _caravane_i >= _caravane.size() - 1:
				_debut_halte(fadil)    # au bout de la route du sel, le relais : Fadil y passe la nuit
			_caravane_sens = -_caravane_sens
			_caravane_i = clampf(_caravane_i, 0.0, _caravane.size() - 1.0)
	var avant: Vector2 = fadil.position
	fadil.position = _point_caravane(_caravane_i)
	fadil.perso.marche = not arret
	var v: Vector2 = fadil.position - avant
	if v.length() > 0.01:
		if absf(v.x) > absf(v.y):
			fadil.perso.direction = 3 if v.x > 0.0 else 1
		else:
			fadil.perso.direction = 2 if v.y > 0.0 else 0
	for n in _chameaux.size():
		var c: Sprite2D = _chameaux[n]
		var p := _point_caravane(_caravane_i - _caravane_sens * (1.8 + n * 2.6))    # un chameau fait deux cases de long
		if absf(p.x - c.position.x) > 0.05:
			c.flip_h = p.x < c.position.x    # l'image regarde à droite : on la retourne quand la caravane va vers l'ouest
		c.position = p
		c.z_index = int(p.y) - int(fadil.position.y)    # tri simple : les chameaux restent derrière ou devant selon la hauteur


## Fadil arrive au relais : il allume un feu, et qui l'attend là entend une histoire de la route.
func _debut_halte(fadil) -> void:
	_halte = HALTE_SECONDES
	quetes["fadil_halte"] = 1
	_feu_halte = Node2D.new()
	_feu_halte.position = fadil.position + Vector2(-54, 14)
	var img := Image.load_from_file(ProjectSettings.globalize_path("res://assets/tuiles/nordhal_feu.png"))
	var s := Sprite2D.new()
	s.texture = ImageTexture.create_from_image(img)
	s.offset = Vector2(0, -img.get_height() / 2.0 + 4)
	s.scale = Vector2(0.5, 0.5)    # un feu de colporteur, pas le grand feu des gens du Nord
	_feu_halte.add_child(s)
	var lueur := Sprite2D.new()
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(0.5, 0.0)
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color(1.0, 0.65, 0.25, 0.5))
	g.gradient.set_color(1, Color(1.0, 0.45, 0.1, 0.0))
	g.width = 128
	g.height = 96
	lueur.texture = g
	lueur.position = Vector2(0, -6)
	lueur.material = CanvasItemMaterial.new()
	lueur.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_feu_halte.add_child(lueur)
	var tw := _feu_halte.create_tween().set_loops()
	tw.tween_property(lueur, "modulate:a", 0.6, 0.3)
	tw.tween_property(lueur, "modulate:a", 1.0, 0.4)
	entites.add_child(_feu_halte)
	for inv in INVITES_FEU:    # d'autres voyageurs voient le feu et s'en approchent
		var h = Pnj.new()
		h.donnees = inv[0].duplicate(true)
		h.ile = ile
		h.position = _feu_halte.position + inv[1]
		h.maison = h.position
		entites.add_child(h)
		habitants.append(h)
		h.regarder(_feu_halte.position)
		_invites_feu.append(h)
	if dedans == null and joueur.position.distance_to(fadil.position) < 360.0:
		hud.dire("Fadil fait halte au relais pour la nuit. Il allume un feu ; deux voyageurs s'en approchent.", "lieu")
		quetes["halte_vue"] = 1    # Idris, du haut du guet, en reparle


func _fin_halte() -> void:
	_halte = 0.0
	quetes["fadil_halte"] = 0
	if _feu_halte != null:
		_feu_halte.queue_free()
		_feu_halte = null
	for h in _invites_feu:    # au matin, chacun reprend sa route
		habitants.erase(h)
		h.queue_free()
	_invites_feu.clear()


func _point_caravane(i: float) -> Vector2:
	var k := clampf(i, 0.0, _caravane.size() - 1.0)
	var a := int(floor(k))
	var b := mini(a + 1, _caravane.size() - 1)
	return _caravane[a].lerp(_caravane[b], k - a)
const COURSE_SECONDES := 60
var _course_debut := -1
var _chrono: Label = null


## Le pari de Lucan : un compte à rebours de l'entrée des marches jusqu'à la troisième borne.
func _vivre_course() -> void:
	if int(quetes.get("course", 0)) != 1:
		if _chrono:
			_chrono.visible = false
		_course_debut = -1
		return
	if _course_debut < 0:
		_course_debut = Time.get_ticks_msec()
		if _chrono == null:
			_chrono = Label.new()
			_chrono.set_meta("chiffres", true)    # garde la police courante : en pixel, un 5 ressemble à un S
			_chrono.add_theme_font_size_override("font_size", 30)
			_chrono.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
			_chrono.add_theme_constant_override("outline_size", 6)
			_chrono.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
			_chrono.offset_left = -120
			_chrono.offset_right = 120
			_chrono.offset_top = 64
			_chrono.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			hud.add_child(_chrono)
	var reste := COURSE_SECONDES - (Time.get_ticks_msec() - _course_debut) / 1000.0
	_chrono.visible = true
	_chrono.text = "%.1f s" % maxf(reste, 0.0)
	_chrono.add_theme_color_override("font_color", Color("f3dc8e") if reste > 15.0 else Color("ff7a5a"))
	if dedans == null and ile.lieux.has("borne3") \
			and joueur.position.distance_to(Vector2(ile.lieux["borne3"]) * ile.T + Vector2(16, 0)) < 56.0:
		quetes["course"] = 2
		Style.jouer("quete", -4.0)
		hud.dire("La troisième borne, avec %.1f secondes d'avance ! Va le dire à Lucan." % reste, "quete")
	elif reste <= 0.0:
		quetes["course"] = 0
		Style.jouer("rate", -6.0)
		hud.dire("Le temps est écoulé. Lucan doit déjà sourire. Retourne le voir pour une revanche.", "lieu")
var _halo_lampe: Sprite2D = null

## Les sentiers appris, pointillés sur la carte (ile.traces) : par région, la clé qui l'apprend et ses étapes.
const RELAIS := ["camp", "gue", "collines", "sud"]
const TRACES := {
	"marches": ["bornes", ["camp", "borne1", "borne2", "borne3"]],    # le sentier de Tilda (quête des bornes rendue : 2)
	"sablerive": ["trace_sel", ["capitainerie", "souk", "puits", "dents_rouges", "relais"]],    # la route du sel, de Hamid
	"orvent": ["trace_chasseurs", ["foyer", "camp", "gue", "riviere", "collines"]],    # les sentiers de Korrun
}


func _traces_connues() -> void:
	ile.traces = []
	_traces_cles = []
	_traces_relais()
	if not TRACES.has(region):
		return
	var cle: String = TRACES[region][0]
	if int(quetes.get(cle, 0)) < (2 if cle == "bornes" else 1):
		return
	var t: Array = []
	for l in TRACES[region][1]:
		if ile.lieux.has(l):
			t.append(ile.lieux[l])
	if region == "marches" and quetes.has("borne4_relevee") and ile.lieux.has("borne4"):
		t.append(ile.lieux["borne4"])
	if t.size() >= 2:
		ile.traces.append(t)
		_traces_cles.append(cle)


## Le carnet de route : chaque case franchie le long d'un sentier appris compte un pas, par sentier.
var _traces_cles: Array = []      # la clé de chaque trace de ile.traces (« trace_sel », « bornes », « relais »…)
var _case_pas := Vector2i(-1, -1)
const PAS_CARAVANIER := 2000


func _compter_pas() -> void:
	if dedans != null or ile.traces.is_empty():
		return
	var c := Vector2i(joueur.position / float(ile.T))
	if c == _case_pas:
		return
	var premier := _case_pas == Vector2i(-1, -1)
	_case_pas = c
	if premier:
		return    # l'arrivée dans la région n'est pas un pas
	var p := Vector2(c)
	var compte := false
	for i in ile.traces.size():
		var t: Array = ile.traces[i]
		for k in range(1, t.size()):
			var q := Geometry2D.get_closest_point_to_segment(p, Vector2(t[k - 1]), Vector2(t[k]))
			if p.distance_to(q) <= 2.0:    # à deux cases du tracé : on suit le sentier
				var cle := "pas_" + str(_traces_cles[i] if i < _traces_cles.size() else "sentier")
				quetes[cle] = int(quetes.get(cle, 0)) + 1
				compte = true
				break
	if compte:
		quetes["pas_sentiers"] = int(quetes.get("pas_sentiers", 0)) + 1


## Orvent : chaque relais de poste visité trace la piste des courriers depuis le relais du camp.
func _traces_relais() -> void:
	if region != "orvent" or not ile.lieux.has("relais_camp"):
		return
	for r in RELAIS:
		if r != "camp" and quetes.has("relais_" + r) and ile.lieux.has("relais_" + r):
			ile.traces.append([ile.lieux["relais_camp"], ile.lieux["relais_" + r]])
			_traces_cles.append("relais")


## Ce qui change les traces : on redessine la carte quand cette empreinte bouge.
func _empreinte_traces(etat: Dictionary) -> String:
	var e := str(etat.get(TRACES.get(region, [""])[0], 0))
	for r in RELAIS:
		e += str(etat.get("relais_" + r, 0))
	return e

## La quatrième borne (signalée par le croquis de Tilda) : une inscription de porteur de lampe, et la
## cache creusée dessous.
func _relever_borne4() -> void:
	quetes["borne4_relevee"] = 1
	quetes["pieces"] = int(quetes.get("pieces", 0)) + 60
	Equipement.ajouter(aventurier_etat, "lampe_porteur")
	Style.jouer("ramasser", -4.0)
	_traces_connues()
	hud.maj_carte()
	_lire([0, 0, "borne_quatre", "La quatrième borne"])
	hud.dire("Sous la borne, une cache : 60 pièces et une Lampe de porteur.", "piece")
	sauver()


func _vivre_terres_grises() -> void:
	if _gris == null:
		return
	var n: Vector2 = joueur.position / Vector2(ile.W * ile.T, ile.H * ile.T)
	var t := clampf((n.x - 0.5) / 0.3, 0.0, 1.0) * clampf((0.62 - n.y) / 0.3, 0.0, 1.0)
	_vivre_course()
	var lampe: bool = aventurier_etat.get("porte", {}).get("bijou", "") == "lampe_porteur"
	if lampe and dedans == null:
		t *= 0.55    # la lampe des porteurs fait reculer le gris autour de qui la porte
		quetes["lampe_allumee"] = 1
	if _halo_lampe:
		_halo_lampe.visible = lampe and dedans == null
		_halo_lampe.modulate.a = 0.85 + 0.15 * sin(Time.get_ticks_msec() / 400.0)
	_gris.color = Color.WHITE if dedans != null else Color.WHITE.lerp(Color(0.66, 0.66, 0.72), t)
	if _voile_nuit != null and dedans == null:
		_gris.color *= Color(0.55, 0.55, 0.65)    # un seul voile s'applique : la nuit des marches s'ajoute au gris
		_voile_nuit.visible = false
	if dedans == null and int(quetes.get("bornes", 0)) == 1:
		for k in 3:
			var cle := "borne%d" % (k + 1)
			if quetes.has(cle + "_relevee") or not ile.lieux.has(cle):
				continue
			if joueur.position.distance_to(Vector2(ile.lieux[cle]) * ile.T + Vector2(16, 0)) < 56.0:
				quetes[cle + "_relevee"] = 1
				quetes["bornes_relevees"] = int(quetes.get("bornes_relevees", 0)) + 1
				Style.jouer("quete", -6.0)
				hud.dire("Borne relevée (%d/3) : une lampe bleue gravée, à moitié effacée, et un chiffre que Tilda saura lire." % quetes["bornes_relevees"], "journal")
	if dedans == null and ile.lieux.has("borne4") and not quetes.has("borne4_relevee") \
			and joueur.position.distance_to(Vector2(ile.lieux["borne4"]) * ile.T + Vector2(16, 0)) < 56.0:
		if int(quetes.get("bornes", 0)) >= 2:
			_relever_borne4()
		elif not _borne4_vue:
			_borne4_vue = true
			hud.dire("Une pierre levée, rongée par la lueur. Sans plan, impossible d'y voir autre chose qu'une pierre.", "lieu")
	if _blessee == null or dedans != null:
		return
	var d: float = _blessee.position.distance_to(joueur.position)
	_blessee.montrer_nom(d < 120.0)
	if d < 70.0 and not quetes.has("bete_blessee"):
		quetes["bete_blessee"] = 1
		hud.dire("La bête ne fuit pas. Une plaie grise au flanc. Ni peur ni colère : elle te regarde, et elle attend.", "lieu")


## Le ranch, si l'aventurier s'est établi (Maëlle) : le pré clos et ses bêtes qui paissent.
func _installer_ranch() -> void:
	# Le ranch est à Ambiosse : on ne le voit que sur La Hurlante.
	if int(quetes.get("ranch", 0)) < 1 or region != "hurlante":
		return
	if ranch_lieu == null:
		ranch_lieu = Ranch.new()
		add_child(ranch_lieu)
		ranch_lieu.batir(ile, ile.terrain_ranch(), entites, str(donnees.get("nom", "")))
	_poser_tapis()
	for h in habitants:    # Ewen attend à la porte du ranch, tant qu'il ne voyage pas avec toi
		if h.donnees["id"] == "ewen" and not h.suit:
			h.position = ranch_lieu.centre_px() + Vector2(48, ranch_lieu.rect.size.y * ile.T / 2.0 + 20)
			h.maison = h.position
	for b in _ranch_betes:
		b.queue_free()
	_ranch_betes.clear()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for e in ranch:
		if not fiches_creatures.has(e["id"]):
			continue
		var c = Creature.new()
		c.fiche = fiches_creatures[e["id"]]
		c.ile = ile
		c.niveau = int(e["niveau"])
		c.rarete = int(e.get("rarete", 0))
		c.position = ranch_lieu.centre_px() + Vector2(rng.randf_range(-60, 60), rng.randf_range(-30, 30))
		if not ile.marchable_px(c.position):
			c.position = ranch_lieu.centre_px()
		c.gite = ranch_lieu.centre_px()
		c.set_meta("entree", e)
		entites.add_child(c)
		_ranch_betes.append(c)
		_maj_repos(c)


func _maj_repos(b) -> void:
	var e: Dictionary = b.get_meta("entree")
	var c := Regles.creature(b.fiche, int(e["niveau"]), int(e.get("pv", -1)), int(e.get("rarete", 0)))
	b.maj_repos(int(c["pv"]), int(c["pv_max"]))


func _ouvrir_ranch() -> void:
	var p = PanneauRanch.new()
	combat = p
	add_child(p)
	p.ouvrir(equipe, ranch, fiches_creatures, str(donnees.get("nom", "")), quetes)
	await p.ferme
	combat = null
	_repit = 0.5
	_former_equipe()
	_installer_ranch()
	sauver()


## (Re)crée les compagnes qui suivent l'aventurier, dans l'ordre de l'équipe.
func _former_equipe() -> void:
	for c in compagnes:
		c.queue_free()
	compagnes.clear()
	for e in equipe.slice(0, Cortege.nombre(quetes, mini(equipe.size(), EQUIPE_MAX))):
		if not fiches_creatures.has(e["id"]):
			continue
		var c = Creature.new()
		c.reduction = Cortege.taille(quetes)
		c.fiche = fiches_creatures[e["id"]]
		c.ile = ile
		c.niveau = int(e["niveau"])
		c.rarete = int(e.get("rarete", 0))
		c.compagne = true
		c.position = joueur.position
		c.cible = joueur.position
		entites.add_child(c)
		compagnes.append(c)


func _suivre_compagnes() -> void:
	if _trace.is_empty() or _trace[0].distance_to(joueur.position) > 3.0:
		_trace.push_front(joueur.position)
		if _trace.size() > 240:
			_trace.pop_back()
	# Le cortège choisi par le joueur (onglet « Cortège ») : la file suit la trace, chacune espacée selon sa
	# taille ; les autres formes tiennent des places autour de l'aventurier, tournées dans le sens de sa marche.
	# La première laisse de la place à l'aventurier, et au chameau quand il est en selle.
	var recul := 46.0 if joueur.monture != null else 18.0
	var esp := Cortege.espace(quetes)
	var red := Cortege.taille(quetes)
	var forme := str(Cortege.reglage(quetes, "cortege_forme"))
	var cote := str(Cortege.reglage(quetes, "cortege_cote"))
	var pas := 0.0
	for c in compagnes:
		pas = maxf(pas, maxf(c.fiche["cadre"][0], c.fiche["cadre"][1]) * float(c.fiche["echelle"]) * 0.8 * red)
	if _dir_cortege == Vector2.ZERO:    # à l'arrêt, au début : le sens où regarde l'aventurier
		_dir_cortege = [Vector2.UP, Vector2.LEFT, Vector2.DOWN, Vector2.RIGHT][clampi(int(joueur.perso.direction), 0, 3)]
	# Le sens de la marche sur un bon bout de trace (60 px), et tourné lentement : un zigzag des touches
	# ne fait pas onduler tout le cortège.
	var j := mini(20, _trace.size() - 1)
	if _trace[0].distance_to(_trace[j]) > 24.0:
		var d: Vector2 = (_trace[0] - _trace[j]).normalized()
		_dir_cortege = d if _dir_cortege == Vector2.ZERO else _dir_cortege.slerp(d, 0.05)
	var poses := Cortege.places(forme, cote, compagnes.size(), (pas + 6.0) * esp, _dir_cortege, recul)
	var fin := recul    # là où le cortège s'arrête derrière l'aventurier : Ewen marche après
	for k in compagnes.size():
		if poses.is_empty():
			var f: Dictionary = compagnes[k].fiche
			var taille: float = maxf(f["cadre"][0], f["cadre"][1]) * float(f["echelle"]) * 0.8 * red
			recul += taille / 2.0 * esp
			compagnes[k].cible = _trace[mini(roundi(recul / 3.0), _trace.size() - 1)]
			recul += (taille / 2.0 + 4.0) * esp
			fin = recul
		else:
			# Une place dans l'eau ou un mur : elle se rapproche de l'aventurier, sinon elle reprend la trace.
			var cible: Vector2 = _trace[mini(roundi(poses[k].length() / 3.0), _trace.size() - 1)]
			for f in [1.0, 0.7, 0.45]:
				var p: Vector2 = joueur.position + poses[k] * f
				if ile.marchable_px(p):
					cible = p
					break
			compagnes[k].cible = cible
			if cote == "derriere" or forme in ["flancs", "cercle"]:
				fin = maxf(fin, -poses[k].dot(_dir_cortege))
	_fin_cortege = fin + 14.0
	_suivre_commis()


var _ewen = null    # Ewen, quand il voyage avec l'aventurier
var _dir_cortege := Vector2.ZERO    # le sens de la marche, lissé : le cortège se tourne avec l'aventurier
var _fin_cortege := 18.0            # la distance derrière l'aventurier où finit le cortège : la place d'Ewen
var _fondelune = null    # la raie des hauts-fonds, sur la grève d'Ambiosse au matin d'une passe de nuit


## La passe de nuit : la cogue traverse vers La Hurlante, escortée de méduses ; une fondelune suit le sillage.
func _passe_nuit() -> void:
	quetes["passe_nuit"] = 1
	quetes["passes_nuit"] = int(quetes.get("passes_nuit", 0)) + 1
	await _cinematique(_etapes_passe_nuit(), "aventure")
	_voyager("hurlante")


func _etapes_passe_nuit() -> Array:
	var feuille := ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://assets/creatures/fondelune_ia.png")))
	var bete := AtlasTexture.new()
	bete.atlas = feuille
	bete.region = Rect2(40, 120, 40, 40)    # tournée vers la droite, ailes à mi-battement
	var meduse := ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://assets/decor/meduse.png")))
	return ScenesOvox.passe_nuit(donnees, ImageTexture.create_from_image(ile._bateau()), meduse, bete)


## La case de sable la plus proche du quai qui touche l'eau : là où l'écume la dépose.
func _greve_pres_du_quai() -> Vector2:
	var q: Vector2 = ile.lieu("quai", 0, 0)
	var c0 := Vector2i(q / ile.T)
	var meilleur := Vector2.INF
	for dy in range(-24, 25):
		for dx in range(-24, 25):
			var x := c0.x + dx
			var y := c0.y + dy
			if not ile.dans(x, y) or ile.sol[ile.idx(x, y)] not in [Ile.Sol.SABLE, Ile.Sol.SABLE_NOIR] or ile.deco[ile.idx(x, y)] != Ile.Deco.RIEN:
				continue
			var mouille := false
			for v in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if ile.dans(x + v.x, y + v.y) and ile.sol[ile.idx(x + v.x, y + v.y)] == Ile.Sol.EAU:
					mouille = true
			var p: Vector2 = Vector2(x, y) * ile.T + Vector2(16, 20)
			if mouille and (meilleur == Vector2.INF or p.distance_to(q) < meilleur.distance_to(q)):
				meilleur = p
	return meilleur if meilleur != Vector2.INF else ile.lieu("quai", -3, 4)


## Au matin d'une passe de nuit, la fondelune se chauffe sur la grève, près du quai d'Ambiosse.
func _poser_fondelune() -> void:
	if region != "hurlante" or int(quetes.get("passe_nuit", 0)) != 1 or not fiches_creatures.has("fondelune"):
		return
	var c = Creature.new()
	c.fiche = fiches_creatures["fondelune"]
	c.ile = ile
	c.niveau = randi_range(c.fiche["niveaux"][0], c.fiche["niveaux"][1])
	c.position = _greve_pres_du_quai()
	c.gite = c.position
	entites.add_child(c)
	sauvages.append(c)
	_fondelune = c


## Ewen, le commis du ranch, une fois sa quête faite : il marche en queue de file, dans toutes les terres.
func _poser_commis() -> void:
	if int(quetes.get("commis", 0)) < 2 or _ewen != null:
		return
	var fiches = JSON.parse_string(FileAccess.get_file_as_string(REGIONS["hurlante"][1]))
	for f in fiches:
		if f["id"] != "ewen":
			continue
		for h in habitants.duplicate():    # celui qui attendait au ranch part avec toi
			if h.donnees["id"] == "ewen":
				habitants.erase(h)
				h.queue_free()
		_ewen = Pnj.new()
		_ewen.donnees = f
		_ewen.ile = ile
		_ewen.suit = true
		_ewen.position = joueur.position + Vector2(-20, 24)
		_ewen.maison = _ewen.position
		entites.add_child(_ewen)
		habitants.append(_ewen)


## En chemin, Ewen ramasse ce qui pousse ou se mine là où l'on passe : une trouvaille par région et par jour du jeu.
var _ewen_cherche := 30.0

func _ewen_trouve(delta: float) -> void:
	if _ewen == null or not _ewen.visible or dedans != null or combat != null or dialogue.visible:
		return
	_ewen_cherche -= delta
	if _ewen_cherche > 0.0:
		return
	_ewen_cherche = 40.0
	var jour := int(float(quetes.get("temps_jeu", 0.0)) / (JOUR_SECONDES + NUIT_SECONDES))
	var cle := "ewen_trouve_" + region
	if int(quetes.get(cle, -1)) == jour or randf() > 0.5:
		return
	var zone: String = Ile.Zone.keys()[ile.zone_px(joueur.position)]
	var ici: Array = Metiers.RESSOURCES.filter(func(r): return r[3] == zone)
	if ici.is_empty():
		return    # rien à ramasser dans ce coin : il cherchera plus loin
	var r: Array = ici[randi() % ici.size()]
	if not Sac.peut_ajouter(quetes, "sac_" + str(r[0])):
		return
	var n := 1 + randi() % 2
	quetes["sac_" + str(r[0])] = int(quetes.get("sac_" + str(r[0]), 0)) + n
	quetes[cle] = jour
	Style.jouer("ramasser", -6.0)
	hud.dire("Ewen : « Regarde ce que j'ai trouvé ! » — %s × %d" % [r[1], n], str(r[0]))
	sauver()


func _suivre_commis() -> void:
	if _ewen == null:
		return
	_ewen.visible = dedans == null and not Commis.en_route(quetes)
	# En selle, Ewen suit son chameau au pas de Dune ; il monte et descend avec l'aventurier.
	if (_ewen.monture != null) != (joueur.monture != null):
		_ewen.monter(joueur.monture != null)
	# Il marche juste après le cortège, quelle que soit sa forme (l'ancien compte par bête le perdait au milieu).
	var j := mini(roundi((_fin_cortege + (34.0 if _ewen.monture else 14.0)) / 3.0), _trace.size() - 1)
	if j < 0:
		return
	var v: Vector2 = _trace[j] - _ewen.position
	if not _ewen.visible:
		# Parti au ranch (ou l'aventurier dedans) : sa place le suit, il réapparaît là, sans traverser la carte.
		_ewen.position = _trace[j]
		_ewen.perso.marche = false
		return
	if v.length() > 320.0:
		_ewen.position = _trace[j]
	elif v.length() > 6.0:
		_ewen.position += v.normalized() * minf(v.length() * 4.0, 340.0) * get_process_delta_time()
		_ewen.perso.marche = true
		if absf(v.x) > absf(v.y):
			_ewen.perso.direction = 3 if v.x > 0.0 else 1
		else:
			_ewen.perso.direction = 2 if v.y > 0.0 else 0
	else:
		_ewen.perso.marche = false


## Le panneau d'Ewen : ce qu'il porte au coffre du ranch, ce qu'il en rapporte.
func _ouvrir_commis() -> void:
	var dist := 0.0
	if region == "hurlante":
		dist = joueur.position.distance_to(Vector2(ile.terrain_ranch().get_center()) * ile.T)
	var p = PanneauCommis.new()
	combat = p
	add_child(p)
	p.ouvrir(quetes, Commis.duree(region, dist))
	await p.ferme
	combat = null
	_repit = 0.5
	if Commis.en_route(quetes):
		hud.dire("Ewen part vers le ranch, le bât sur l'épaule. Retour dans %s." % Commis.temps(Commis.reste(quetes)), "sac")
		sauver()


func _retour_commis() -> void:
	if not Commis.en_route(quetes) or Commis.reste(quetes) > 0.0:
		return
	var r := Commis.arriver(quetes)
	var t := "Ewen est de retour du ranch."
	if int(r[0]) > 0:
		t += " %d objet%s au coffre." % [r[0], "s" if int(r[0]) > 1 else ""]
	if int(r[1]) > 0:
		t += " Il te rend %d objet%s." % [r[1], "s" if int(r[1]) > 1 else ""]
	if int(r[2]) > 0:
		t += " Ton sac était plein : %d sont restés au coffre." % r[2]
	Style.jouer("quete", -6.0)
	hud.dire(t, "sac")
	sauver()


func _voir_creatures() -> void:
	var marque_ := int(quetes.get("marque", 0)) == 1
	# Au ranch, les bêtes se serrent : seule la plus proche montre son nom (et ses PV), sans chevauchement.
	var proche = null
	var d_min := 110.0
	for b in _ranch_betes:
		var d: float = b.position.distance_to(joueur.position)
		if d < d_min:
			d_min = d
			proche = b
	for b in _ranch_betes:
		b.montrer_nom(b == proche)
	for c in sauvages:
		var dist: float = c.position.distance_to(joueur.position)
		# La marque de la Brèche attire les bêtes défaites : elles la sentent de loin et viennent.
		if marque_ and c.fiche.get("defaite", false) and dist < 280.0:
			c.traque = joueur.position
			if not _flairee:
				_flairee = true
				hud.dire("Les bêtes défaites ont flairé ta marque. Elles viennent.", "lieu")
		else:
			c.traque = Vector2.INF
		# Dans les hautes herbes d'Orvent, une bête ne se voit que de près : l'herbe frémit, c'est tout.
		if ile.steppe and ile.zone_px(c.position) == Ile.Zone.HAUTES_HERBES:
			c.modulate.a = clampf((150.0 - dist) / 90.0, 0.18, 1.0)
			c.montrer_nom(dist < 70.0)
			continue
		c.montrer_nom(dist < 110.0)
		if dist < 140.0 and not quetes.has("vu_" + c.fiche["id"]):
			quetes["vu_" + c.fiche["id"]] = 1
			quetes["especes_vues"] = int(quetes.get("especes_vues", 0)) + 1
			hud.dire("Nouvelle créature : %s" % c.fiche["nom"], "journal")
			Style.jouer("quete", -10.0)


func _rencontre(c) -> void:
	combat = Combat.new()
	Style.musique("combat")
	hud.visible = false
	add_child(combat)
	combat.fini.connect(_fin_combat.bind(c))
	combat.commencer(self, c)


func _fin_combat(resultat: String, c) -> void:
	combat = null
	if c == _fondelune:    # qu'on l'ait apprivoisée, vaincue ou fuie, elle regagne les hauts-fonds
		quetes["passe_nuit"] = 2
		_fondelune = null
	hud.visible = true
	_repit = 2.5
	Style.musique(_piste_zone(zone_actuelle))
	match resultat:
		"victoire", "capture":
			quetes["victoires_lien"] = int(quetes.get("victoires_lien", 0)) + 1
			if c.has_meta("traquee"):    # la chasse du jour : la prime, vaincue ou apprivoisée
				_prime(c)
			if resultat == "victoire":
				var tues := "vaincu_" + str(c.fiche["id"])
				quetes[tues] = int(quetes.get(tues, 0)) + 1
				if c.fiche.get("defaite", false):
					quetes["defaites_vaincues"] = int(quetes.get("defaites_vaincues", 0)) + 1
					if int(quetes.get("repentir", 0)) == 1:
						quetes["repentir_vaincues"] = int(quetes.get("repentir_vaincues", 0)) + 1
				var gain: int = (2 + int(c.niveau) * 3) * (1 + int(c.rarete))    # une bête rare paie mieux
				if int(c.rarete) > 0:    # chasser une bête d'exception rend service au peuple de ces terres
					var d := Peuples.gagner(quetes, Peuples.de_region(region), 3 * int(c.rarete))
					if d != "":
						hud.dire("%s : te voilà %s." % [Peuples.PEUPLES[Peuples.de_region(region)][0], d], "quete")
				quetes["pieces"] = int(quetes.get("pieces", 0)) + gain
				hud.dire("+%d pièces" % gain, "piece")
				_butin_nature()
				_butin_creature(c)
			sauvages.erase(c)
			var fiche: Dictionary = c.fiche
			var gite: Vector2 = c.gite
			var garde: bool = gardiens.has(c)
			gardiens.erase(c)
			c.queue_free()
			if garde:
				_gardien_tombe(fiche)
				sauver()
				return
			if resultat == "capture":
				if not quetes.has("pris_creature_" + fiche["id"]):
					carnet("%s me suit désormais. La première de son espèce." % fiche["nom"])
				quetes["pris_creature_" + fiche["id"]] = 1
				if equipe.size() < EQUIPE_MAX:
					equipe.append(_entree_capture(c))
					_former_equipe()
					hud.dire("%s rejoint ton équipe." % fiche["nom"], "quete")
				elif int(quetes.get("ranch", 0)) >= 1:    # le ranch est à Ambiosse, mais les bêtes savent y aller de partout
					_place_capture(_entree_capture(c), fiche)
				else:
					# Ne devrait pas arriver : sans ranch, le combat refuse d'apprivoiser quand l'équipe est pleine.
					hud.dire("Ton équipe est complète : %s retourne à la nature." % fiche["nom"], "quete")
			if c == _bete_puits:    # la bête du vieux puits ne revient pas : le fond est libre
				_bete_puits = null
				quetes["puits_bete"] = 1
				hud.dire("Le fond du puits est libre. Sous le sable, la terre est humide : la source n'est pas morte. Va le dire à Hamid.", "quete")
				Style.jouer("quete", -4.0)
				sauver()
				return
			# La nature reprend ses droits : une autre créature revient au gîte plus tard.
			get_tree().create_timer(90.0).timeout.connect(_repeupler.bind(fiche, gite))
		"fuite":
			_repit = 4.0
		"defaite":
			_releve_par_ovox()
	if c == _bete_puits:    # fuite ou défaite : elle redescend au fond, et attendra la prochaine visite
		c.queue_free()
		_bete_puits = null
	sauver()


## Équipe pleine : la nouvelle créature rejoint l'équipe (un équipier part au ranch) ou part au ranch.
func _place_capture(nouvelle: Dictionary, fiche: Dictionary) -> void:
	var p = ChoixCapture.new()
	combat = p
	add_child(p)
	p.ouvrir(nouvelle, fiche, equipe, fiches_creatures)
	var i: int = await p.choisi
	combat = null
	_repit = 0.5
	if i < 0:
		ranch.append(nouvelle)
		hud.dire("%s part rejoindre ton ranch : les créatures savent toujours où il est." % fiche["nom"], "quete")
	else:
		var partant: Dictionary = equipe[i]
		partant.erase("pv")
		ranch.append(partant)
		equipe[i] = nouvelle
		_former_equipe()
		hud.dire("%s rejoint ton équipe ; %s part se reposer au ranch." % [fiche["nom"], fiches_creatures.get(partant["id"], {}).get("nom", partant["id"])], "quete")
	_installer_ranch()    # sur La Hurlante, la nouvelle venue paraît tout de suite dans le pré
	sauver()


func _repeupler(fiche: Dictionary, gite: Vector2) -> void:
	if not is_instance_valid(self):
		return
	var c = Creature.new()
	c.fiche = fiche
	c.ile = ile
	c.niveau = randi_range(fiche["niveaux"][0], fiche["niveaux"][1])
	c.position = gite
	c.gite = gite
	entites.add_child(c)
	sauvages.append(c)


func _ouvrir_sac(boutique: bool, colporteur := false, epices := false, places_metier := "", yara := false) -> void:
	var p = PanneauSac.new()
	combat = p
	add_child(p)
	p.aventurier = aventurier_etat
	p.ventes = preload("res://scripts/equipement.gd").SOUK if region == "sablerive" else [["dague", 25]]
	if region == "sablerive":
		p.nom_boutique = "Le souk de Saïna"
	elif region == "nefra":
		p.ventes = [["sandales", 30], ["bottes", 55], ["anneau", 70], ["cimeterre", 90], ["amulette", 120]]
		p.nom_boutique = "Le marché du sel de Baraka"
		p.matieres = [["sac_indigo", "Pain d'indigo de Néfra", 12, "indigo"]]
	elif region == "marches":
		p.ventes = []
		p.matieres = [["sac_fer", "Minerai de fer", 12, "fer"], ["sac_branche", "Branche de vrai bois", 6, "branche"]]
		p.nom_boutique = "L'atelier de Merrick"
	if colporteur:    # la caravane de Fadil, sur la route du sel
		p.ventes = [["sandales", 28], ["turban", 42]]
		p.matieres = [["sac_sel", "Fleur de sel", 8, "sel"], ["sac_argile", "Argile de l'oued", 5, "argile"], ["sac_fer", "Minerai de fer", 14, "fer"], ["sac_indigo", "Pain d'indigo de Néfra", 18, "indigo"]]
		p.nom_boutique = "Les bosses de Fadil"
	if epices:    # le comptoir de Mansour, rouvert grâce aux jarres retrouvées
		p.ventes = []
		p.matieres = [["sac_armoise", "Armoise des dunes", 6, "armoise"], ["sac_sel", "Fleur de sel", 7, "sel"], ["sac_the", "Thé du désert", 20, "the"]]
		p.nom_boutique = "Le comptoir d'épices de Mansour"
	if yara:    # les curiosités de Yara, au souk de nuit : une seule pièce à vendre, et les objets rares rachetés plus cher
		p.ventes = []
		p.matieres = []
		p.potion_en_vente = false
		p.rachat_rare = 1.25
		p.nom_boutique = "Les curiosités de Yara"
		if _yara_offre != "":
			for o in Sac.OBJETS:
				if o[0] == _yara_offre:
					p.matieres = [[o[0], "%s (%s)" % [o[1], Rarete.nom(o[0]).to_lower()], Rarete.PRIX[Rarete.degre(o[0])] * 3, o[2]]]
	if places_metier != "":    # un maître de métier : son compartiment ouvert, la case « + » pour l'agrandir
		var comp: Array = Sac.fiche(places_metier)
		p.ventes = []
		p.matieres = []
		p.potion_en_vente = false
		p.onglet = places_metier
		p.nom_boutique = "%s — %s" % [comp[1], str(comp[5])]
	if marque() and region != "hurlante":
		p.surcout = 1.5    # la marque de la Brèche : les marchands haussent leurs prix ; les Exilés, eux, restent neutres
	p.bu.connect(_boire)
	p.ouvrir(quetes, boutique)
	await p.ferme
	combat = null
	_repit = 0.5


func _ouvrir_fiche(onglet := 0) -> void:
	var p = PanneauAventurier.new()
	combat = p
	add_child(p)
	p.metiers_etat = quetes
	p.ouvrir(donnees, aventurier_etat, equipe, ranch, fiches_creatures, ranch_lieu != null, onglet)
	await p.ferme
	combat = null
	_repit = 0.5
	joueur.bonus_vitesse = _vitesse(false)    # des points d'agilité ont pu changer le pas
	_former_equipe()
	_installer_ranch()
	sauver()


func _ouvrir_bestiaire(onglet := 0) -> void:
	var p = PanneauBestiaire.new()
	combat = p
	add_child(p)
	p.ouvrir(fiches_creatures, quetes, onglet)
	await p.ferme
	combat = null
	_repit = 0.5


func _choisir_lien() -> void:
	quetes["lien_choix"] = 0
	var c = ChoixLien.new()
	combat = c
	add_child(c)
	c.ouvrir(fiches_creatures, lien())
	var id: String = await c.choisi
	combat = null
	quetes["lien"] = id
	quetes["victoires_lien"] = 0
	_appliquer_lien()
	hud.dire("Ton lien fort : les %s." % Liens.nom(id), "quete")
	sauver()


# ------------------------------------------------------------------ Suivi des quêtes

## Les quêtes à suivre, dans l'ordre : le fil du voyage (accueil, rite, lien, traversée), puis les quêtes
## des Exilés en cours. Chacune dit son objectif et où aller : le but, ou la personne à qui la rendre.
func _a_suivre() -> Array:
	var l: Array = []
	if not quetes.has("tuto_fait"):
		l.append({"id": "accueil", "titre": "Bienvenue à Ambiosse", "but": "Parle à Maëlle, la doyenne des Exilés.", "qui": "Maëlle"})
	if int(quetes.get("rite", 0)) == 1:
		l.append({"id": "rite", "titre": "Le rite de passage", "but": "Frère Aldric t'attend à la chapelle.", "qui": "Frère Aldric"})
	if int(quetes.get("lien_etape", 0)) == 1:
		l.append({"id": "lien", "titre": "Le lien fort", "but": "Observe des créatures de l'île, puis retourne voir Ysolde.", "qui": "Ysolde"})
	if int(quetes.get("bois", 0)) == 2 and int(quetes.get("rite", 0)) == 3 and int(quetes.get("traversee", 0)) == 0:
		l.append({"id": "traversee", "titre": "La traversée", "but": "La cogue est prête : parle à Bastien, sur le quai.", "qui": "Bastien"})
	for q in Quetes.QUETES:
		if int(quetes.get(q["id"], 0)) != 1:
			continue
		if Quetes.finie(q, quetes):
			l.append({"id": q["id"], "titre": q["titre"], "but": "C'est fait : retourne voir %s." % q["qui"], "qui": q["qui"]})
		else:
			l.append({"id": q["id"], "titre": q["titre"], "but": "%s %s" % [q["but"], Quetes.progres(q, quetes)],
				"qui": Quetes.vers(q, quetes), "def": q})
	return l


## Où aller pour une quête suivie : la personne à qui parler, ou l'objectif le plus proche.
func _cible(q: Dictionary) -> Vector2:
	if q["qui"] != "":
		for h in habitants:
			if h.donnees["nom"] == q["qui"]:
				return h.position + Vector2(0, 30)
		if q.has("def") and q["def"].has("cap") and dedans == null:
			return ile.lieu(q["def"]["cap"], 0, 3)    # la personne vit à l'intérieur : on mène à sa porte
		return Vector2.INF
	var meilleur := Vector2.INF
	match q["id"]:
		"bois", "mousses":
			var compteur := "bois_ramasse" if q["id"] == "bois" else "mousses_ramassees"
			for o in objets:
				if is_instance_valid(o) and o.compteur == compteur and joueur.position.distance_to(o.position) < joueur.position.distance_to(meilleur):
					meilleur = o.position
		"feux_veille" when region == "nordhal":    # le feu éteint le plus proche
			return froid.cible()
		"empreintes" when region == "sablerive":    # l'empreinte suivante, puis l'écaille
			var n := int(quetes.get("empreintes_suivies", 0))
			if n < _empreintes.size():
				return _empreintes[n].position
			if _ecaille_tombee != null:
				return _ecaille_tombee.position
		"tapis" when region == "sablerive" and int(quetes.get("sac_laine", 0)) < 2:    # les chamelles, ou Fadil pour la permission
			if int(quetes.get("tonte_ok", 0)) == 1:
				for n in _chameaux.size():
					if not quetes.has("tondue_%d" % n):
						return _chameaux[n].position
			for h in habitants:
				if h.donnees["id"] == "fadil":
					return h.position
		"fleurs_lune" when region == "sablerive":    # la fleur ouverte la plus proche, sinon la palmeraie
			for f in _fleurs:
				if f[2] and joueur.position.distance_to(f[0].position) < joueur.position.distance_to(meilleur):
					meilleur = f[0].position
			if meilleur == Vector2.INF and ile.lieux.has("palmeraie"):
				meilleur = ile.lieu("palmeraie", 0, 3)
			return meilleur
		"chant_dunes" when region == "sablerive":    # la crête pas encore écoutée la plus proche
			for c in _cretes:
				if not quetes.has(c[1]) and joueur.position.distance_to(c[0].position) < joueur.position.distance_to(meilleur):
					meilleur = c[0].position
			if meilleur != Vector2.INF:
				return meilleur
		"etoiles" when region == "sablerive" and _eclat != null:
			return _eclat.position
		"malle_perdue" when region == "sablerive" and _malle != null:
			return _malle.position
		"jarres" when region == "sablerive":    # la jarre restante la plus proche
			for j in _jarres:
				if joueur.position.distance_to(j[0].position) < joueur.position.distance_to(meilleur):
					meilleur = j[0].position
			if meilleur != Vector2.INF:
				return meilleur
		"coquilles" when region == "sablerive":    # les coquillages dorment dans le fer : au filon prêt le plus proche
			for r in recoltes:
				if r.def[0] == "fer" and r.pret() and joueur.position.distance_to(r.position) < joueur.position.distance_to(meilleur):
					meilleur = r.position
			if meilleur == Vector2.INF and ile.lieux.has("dents_rouges"):
				meilleur = ile.lieu("dents_rouges", 0, 3)
		"puits_sec" when region == "sablerive":
			for p in _pierres_puits:
				if joueur.position.distance_to(p[0].position) < joueur.position.distance_to(meilleur):
					meilleur = p[0].position
			if meilleur == Vector2.INF and ile.lieux.has("puits_sec"):
				return ile.lieu("puits_sec", 1, 2)    # éboulis dégagés : à la margelle, voir le fond
		"forge" when region == "sablerive":
			# Le fer d'abord : sans pioche, on mène à Dagna ; ensuite, au filon de fer prêt le plus proche.
			if Metiers.rang(quetes, "minage") < 1:
				for h in habitants:
					if h.donnees["nom"] == "Dagna":
						return h.position + Vector2(0, 30)
			for r in recoltes:
				if r.def[0] == "fer" and r.pret() and joueur.position.distance_to(r.position) < joueur.position.distance_to(meilleur):
					meilleur = r.position
			if meilleur == Vector2.INF and ile.lieux.has("dents_rouges"):
				meilleur = ile.lieu("dents_rouges", 0, 3)    # tous piochés : au pied des mesas, le temps qu'ils repoussent
		_ when q.has("def") and q["def"].get("region", region) != region:
			return Vector2.INF
		_ when q.has("def") and q["def"].has("noeud"):
			for r in recoltes:
				if r.def[2] == q["def"]["noeud"] and r.pret() and Metiers.rang(quetes, r.def[2]) >= int(r.def[7]) \
						and joueur.position.distance_to(r.position) < joueur.position.distance_to(meilleur):
					meilleur = r.position
		_ when q.has("def") and q["def"].has("cap"):
			return ile.lieu(q["def"]["cap"], 0, 3)    # un lieu où aller, sans que s'y rendre suffise
		_ when q.has("def") and q["def"].has("lieu"):
			return ile.lieu(q["def"]["lieu"], 0, 0)
		_ when q.has("def") and q["def"]["id"] not in ["poissons", "carte"]:
			for o in objets:
				if is_instance_valid(o) and o.compteur == q["def"]["compte"] and joueur.position.distance_to(o.position) < joueur.position.distance_to(meilleur):
					meilleur = o.position
		"poissons":
			for p in _sable_noir:
				if joueur.position.distance_to(p) < joueur.position.distance_to(meilleur):
					meilleur = p
		"carte":
			for z in _coins:
				if not quetes.has("vu_" + z) and joueur.position.distance_to(_coins[z]) < joueur.position.distance_to(meilleur):
					meilleur = _coins[z]
	return meilleur


func _quete_suivie() -> Dictionary:
	var l := _a_suivre()
	if l.is_empty():
		return {}
	for q in l:
		if q["id"] == quetes.get("suivie", ""):
			return q
	for q in l:    # rien de choisi : la première quête qui a une cible ici
		if _cible(q) != Vector2.INF:
			return q
	return l[0]


func _changer_suivie() -> void:
	var l := _a_suivre()
	if l.size() < 2:
		return
	var k := 0
	for i in l.size():
		if l[i]["id"] == _quete_suivie().get("id", ""):
			k = i
	quetes["suivie"] = l[(k + 1) % l.size()]["id"]
	_arreter_auto()
	Style.jouer("avance", -10.0)


func _maj_suivi() -> void:
	var q := _quete_suivie()
	if q.is_empty() or combat != null:
		suivi.visible = false
		return
	# Sans cible ici (autre région, filons tous piochés…), le suivi reste affiché, sans flèche.
	var c := _cible(q)
	var ailleurs := ""
	var r_q: String = q.get("def", {}).get("region", region)
	if c == Vector2.INF and r_q != region:
		ailleurs = PanneauBestiaire.REGIONS.get(r_q, r_q.capitalize())
	suivi.montrer(q["titre"], q["but"], c - joueur.position if c != Vector2.INF else Vector2.INF, auto_marche, _a_suivre().size() > 1, ailleurs,
		_conseil(q) if c == Vector2.INF and ailleurs == "" else "")


## Une quête qui attend un moment (la nuit, une étoile) : le suivi dit quoi faire, au lieu de « rien à viser ».
func _conseil(q: Dictionary) -> String:
	match str(q.get("def", {}).get("id", "")):
		"etoiles":
			if not _cycle_nuit:
				var reste := JOUR_SECONDES - fmod(_horloge, JOUR_SECONDES + NUIT_SECONDES)
				return "Attends la nuit (dans %d s), hors des rues pavées : une étoile peut tomber près de toi." % maxi(1, roundi(reste))
			if _sur_les_paves():
				return "Quitte les rues pavées : les lanternes cachent le ciel."
			if _etoile_t < 0.0:
				return "Pas d'étoile cette nuit : le ciel reste muet. Retente la nuit prochaine."
			return "Guette le ciel, loin des lanternes : une étoile va tomber."
	return ""


## Repères des quêtes de lieu, calculés une fois : la côte noire, et le cœur de chaque coin de l'île.
func _reperes() -> void:
	var sommes := {}
	for i in ile.W * ile.H:
		var p: Vector2 = Vector2(i % ile.W, i / ile.W) * ile.T + Vector2(16, 22)
		if ile.sol[i] == Ile.Sol.SABLE_NOIR and joueur._libre(p):
			_sable_noir.append(p)
		var nom: String = Ile.Zone.keys()[ile.zone[i]]
		if nom in LIEUX_CARTE and joueur._libre(p):
			if not sommes.has(nom):
				sommes[nom] = [Vector2.ZERO, 0, []]
			sommes[nom][0] += p
			sommes[nom][1] += 1
			sommes[nom][2].append(p)
	# Pour chaque coin, la case libre la plus proche de son centre.
	for nom in sommes:
		var centre: Vector2 = sommes[nom][0] / float(sommes[nom][1])
		var proche := Vector2.INF
		for p in sommes[nom][2]:
			if p.distance_to(centre) < proche.distance_to(centre):
				proche = p
		_coins[nom] = proche


# ------------------------------------------------------------------ Marche automatique

func _basculer_auto() -> void:
	if auto_marche:
		_arreter_auto()
		hud.dire("Tu reprends la route à ta guise.", "lieu")
	else:
		_essais_auto = 0
		_partir_auto()


func _arreter_auto() -> void:
	auto_marche = false
	joueur.chemin.clear()
	_cible_auto = Vector2.INF


func _partir_auto() -> void:
	var c := _cible(_quete_suivie())
	if c == Vector2.INF:
		return
	if _astar == null:
		_astar = AStarGrid2D.new()
		_astar.region = Rect2i(0, 0, ile.W, ile.H)
		_astar.cell_size = Vector2(ile.T, ile.T)
		_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		_astar.update()
	# La grille suit le monde tel qu'il est (le ranch ajoute une clôture, par exemple).
	for y in ile.H:
		for x in ile.W:
			_astar.set_point_solid(Vector2i(x, y), not joueur._libre(Vector2(x, y) * ile.T + Vector2(16, 22)))
			# Un voyageur préfère les sentiers et les pavés aux herbes hautes.
			var sol_case: int = ile.sol[ile.idx(x, y)]
			_astar.set_point_weight_scale(Vector2i(x, y), 1.0 if sol_case in [Ile.Sol.CHEMIN, Ile.Sol.PAVE, Ile.Sol.PONTON] else 1.8)
	var de := Vector2i(joueur.position / float(ile.T))
	var vers := Vector2i(c / float(ile.T))
	_astar.set_point_solid(de, false)
	var ids := _astar.get_id_path(de, vers, true)
	if ids.size() < 2:
		hud.dire("Je ne trouve pas de chemin jusque-là.", "lieu")
		_arreter_auto()
		return
	var points := PackedVector2Array()
	for id in ids.slice(1):
		points.append(Vector2(id) * ile.T + Vector2(16, 22))
	joueur.chemin = points
	joueur.annule = false
	auto_marche = true
	_cible_auto = c


## À chaque image : suit la marche automatique, la relance si le but bouge, l'arrête à l'arrivée.
func _suivre_auto() -> void:
	if not auto_marche:
		return
	if joueur.annule:
		_arreter_auto()
		return
	var q := _quete_suivie()
	var c := _cible(q) if not q.is_empty() else Vector2.INF
	if c == Vector2.INF:
		_arreter_auto()
		return
	var arrive: bool = joueur.position.distance_to(c) < 30.0
	if arrive and q["qui"] != "":
		_arreter_auto()
		hud.dire("Te voilà près de %s." % q["qui"], "quete")
		return
	if joueur.chemin.is_empty() or c.distance_to(_cible_auto) > 48.0:
		# Le but a bougé (personne qui se promène, objet ramassé) ou le chemin est fini : on recalcule.
		_essais_auto += 1
		if _essais_auto > 40:
			_arreter_auto()
			return
		_partir_auto()


func lien() -> String:
	return str(quetes.get("lien", ""))


func _appliquer_lien() -> void:
	joueur.bonus_vitesse = _vitesse(false)
	var titre := str(quetes.get("titre", ""))
	var t := "%s%s — %s" % [donnees["nom"], (", " + titre) if titre != "" else "", donnees.get("classe_nom", "")]
	if lien() != "":
		t += "  ·  lien : %s" % Liens.nom(lien())
	if marque():
		t += "  ·  ✶ marque de la Brèche"
	hud.qui.text = t


func _traversee() -> void:
	quetes["traversee"] = 2
	await _cinematique(ScenesOvox.traversee(donnees, ImageTexture.create_from_image(ile._bateau())), "aventure")
	_voyager("sablerive")


## Change de région : la partie est sauvée sans position, et le monde renaît au quai d'arrivée.
func _voyager(dest: String) -> void:
	var region_avant := region
	region = dest
	var partie := _partie()
	partie.erase("position")
	# On arrive par où l'on voyage : au quai par la cogue, au camp des caravanes par la piste.
	partie["arrivee"] = "caravane" if dest == "nefra" else ("relais" if region_avant == "nefra" else "quai")
	if dest == "elenwe":
		partie["arrivee"] = "arche"
	elif dest == "khazdur":
		partie["arrivee"] = {"azurea": "borne", "nordhal": "nordhal"}.get(region_avant, "col")
	elif dest == "nordhal":
		partie["arrivee"] = "cairn"
	elif dest == "azurea":
		partie["arrivee"] = {"septmers": "lac", "conclave": "tour"}.get(region_avant, "borne")
	elif dest == "conclave":
		partie["arrivee"] = "porte"
	elif dest == "marches":
		partie["arrivee"] = "camp" if region_avant == "marches" or int(quetes.get("bornes", 0)) >= 2 else "entree"    # le sentier de Tilda mène droit au camp
	elif dest == "septmers":
		partie["arrivee"] = "route"
	elif dest == "orvent":
		partie["arrivee"] = {"elenwe": "lisiere", "khazdur": "col"}.get(region_avant, "porte")
	elif region_avant == "orvent":
		partie["arrivee"] = "porte_orvent"
	Sauvegarde.ecrire(partie)
	var m = get_script().new()
	get_parent().add_child(m)
	m.preparer(partie["apparence"], partie)
	const ACCUEIL := {"sablerive": "La cogue accoste. Bienvenue à Sablerive.", "hurlante": "La cogue accoste. Bienvenue à Ambiosse.",
		"nefra": "Six jours de piste. Les palmes de Néfra se lèvent sur l'horizon.",
		"orvent": "La Porte d'Orvent. Derrière, l'herbe ondule jusqu'au bout du monde.",
		"elenwe": "Sous l'arche, l'air change : résine, mousse, et un silence très ancien.",
		"khazdur": "Deux jours de montée. Le vent coupe, la neige crisse : voici les Monts Khazdur.",
		"azurea": "La route des crêtes descend vers un lac qui luit. Au bord, une tour blanche : Azuréa.",
		"nordhal": "Passé le cairn, le vent change de voix. Une fumée monte au-dessus des sapins : le Guet du Nord.",
		"septmers": "Trois jours de route vers l'est. L'air sent le sel ; au bout des landes, la mer : la côte des Sept Mers.",
		"conclave": "Ansel ouvre la porte avec les six sceaux. Une allée de feux monte vers un plateau : le Conclave des Gardiens.",
		"marches": "Quatre jours vers le nord-est. L'herbe perd sa couleur, puis les oiseaux se taisent : les marches de la Brèche."}
	if dest == "khazdur" and region_avant == "nordhal":
		m.hud.dire("Eskil te raccompagne jusqu'au cairn, sans un mot. Les Monts, de nouveau.", "lieu")
	elif dest == "conclave" and region_avant == "marches":
		m.hud.dire("Ansel t'attend à la porte. Il ne demande rien ; il regarde tes mains, puis tes yeux.", "lieu")
	elif dest == "azurea" and region_avant == "conclave":
		m.hud.dire("Ansel te ramène au pied de la Tour d'Azur. Derrière toi, la porte se referme sans bruit.", "lieu")
	elif dest == "azurea" and region_avant == "septmers":
		m.hud.dire("Erwan te raccompagne jusqu'au lac. Les tours blanches, de nouveau.", "lieu")
	elif dest == "khazdur" and region_avant == "azurea":
		m.hud.dire("Oriane te raccompagne jusqu'à la borne. La neige, de nouveau.", "lieu")
	elif dest == "orvent" and region_avant == "khazdur":
		m.hud.dire("Grimma te redescend jusqu'au col. L'herbe, et le vent tiède.", "lieu")
	elif dest == "orvent" and region_avant == "elenwe":
		m.hud.dire("Faëlis te raccompagne jusqu'à la lisière. L'herbe, de nouveau.", "lieu")
	elif dest == "nefra" and region_avant == "orvent":
		m.hud.dire("Elkan te ramène à la Porte. Le sable, de nouveau.", "lieu")
	elif dest == "sablerive" and region_avant == "nefra":
		m.hud.dire("La caravane de Hamid entre dans Sablerive, chargée de sel.", "lieu")
	else:
		m.hud.dire(ACCUEIL[dest], "lieu")
	queue_free()


func _rite() -> void:
	quetes["rite"] = 3
	await _cinematique(ScenesOvox.rite(donnees))
	hud.dire("Ovox connaît désormais ton chemin.", "quete")
	Style.jouer("quete", -4.0)
	sauver()


## Une cinématique par-dessus le monde ; l'aventurier reste immobile pendant ce temps.
func _cinematique(etapes: Array, piste := "rite") -> void:
	Style.musique(piste)
	var c = Cinematique.new()
	combat = c
	hud.visible = false
	add_child(c)
	c.jouer(etapes)
	await c.fini
	combat = null
	hud.visible = true
	Style.musique(_piste_zone(ile.zone_px(joueur.position)))


## Le vol de Ressac, par-dessus le monde (en lui parlant sur son rocher des Sept Mers, ou depuis le menu du testeur).
func _voler(depart := 0, automate := false) -> void:
	if combat != null or dialogue.visible:
		return
	_arreter_auto()
	Style.musique("aventure")
	hud.visible = false
	visible = false    # rien à dessiner dessous : le vol reste fluide
	for n in range(depart, VOLS.size()):    # d'un palier au suivant sans toucher le sol
		var v = VOLS[n].new()
		v.palier = n
		v.suite = n + 1 < VOLS.size()
		v.automate = automate
		combat = v
		add_child(v)
		var resultat: String = await v.fini
		v.queue_free()
		if resultat != "arrive":
			break
		quetes["vol_palier"] = maxi(int(quetes.get("vol_palier", 0)), n + 1)
	combat = null
	visible = true
	hud.visible = true
	Style.musique(_piste_zone(ile.zone_px(joueur.position)))


## La piste de chaque coin de l'île ; le large garde celle d'où l'on vient.
func _piste_zone(z: int) -> String:
	match z:
		Ile.Zone.AMBIOSSE, Ile.Zone.ORVENT, Ile.Zone.ELENWE, Ile.Zone.KHAZDUR, Ile.Zone.AZUREA, Ile.Zone.NORDHAL, Ile.Zone.SEPTMERS, Ile.Zone.CONCLAVE, Ile.Zone.CAMP_ECLAIREURS: return "village"
		Ile.Zone.SABLERIVE, Ile.Zone.PALMERAIE, Ile.Zone.NEFRA: return "desert"
		Ile.Zone.DUNES, Ile.Zone.DENTS_ROUGES, Ile.Zone.OUED, Ile.Zone.GRAND_ERG, Ile.Zone.ROCS_KHAMSIN: return "dunes"
		Ile.Zone.SUD, Ile.Zone.LISIERE_ELENWE, Ile.Zone.SYLVE_PROFONDE, Ile.Zone.CLAIRIERES: return "jungle"
		Ile.Zone.VOLCAN: return "volcan"
		Ile.Zone.MER: return ""
	return "aventure"


## Défaite contre la nature : après le rite, Ovox vient relever l'aventurier ; avant, les Exilés le ramènent.
func _releve_par_ovox() -> void:
	if dedans != null:
		_sortir()
	joueur.position = ile.depart
	_trace.clear()
	_soigner_tous("")
	quetes["potions"] = int(quetes.get("potions", 0)) + 1
	if int(quetes.get("rite", 0)) == 3:
		var n := int(quetes.get("releve", 0))
		quetes["releve"] = n + 1
		await _cinematique(ScenesOvox.releve(donnees, n))
		hud.dire("Ovox t'a laissé une potion de soin.", "potion")
	else:
		hud.dire("Des pêcheurs t'ont trouvé et ramené à Ambiosse. Ils t'ont laissé une potion.", "potion")


func _soigner_tous(message: String) -> void:
	var blesse := aventurier_etat.has("pv")
	aventurier_etat.erase("pv")
	for e in equipe:
		if e.has("pv"):
			blesse = true
			e.erase("pv")
	if blesse and message != "":
		hud.dire(message, "potion")


## Ce que E ferait ici, ou ce qu'on voit à ses pieds.
func _indice() -> String:
	if proche:
		if proche.donnees.get("objet", false):
			return Touches.texte("{parler} : examiner %s") % proche.donnees["nom"].to_lower()
		return Touches.texte("{parler} : parler à %s") % proche.donnees["nom"]
	if _pres_du_ranch:
		return Touches.texte("{parler} : t'occuper de ton ranch")
	if _recolte_proche != null:
		return _indice_recolte(_recolte_proche)
	if froid.proche() >= 0:
		return Touches.texte("{parler} : rallumer le feu de veille")
	if _pres_borne_cogue():
		return Touches.texte("{parler} : examiner — %s") % BORNE_COGUE[3]
	if _pres_epave():
		return Touches.texte("{parler} : examiner — %s") % EPAVE_LIRE[3]
	if _pres_jumelle():
		return Touches.texte("{parler} : allumer la lanterne jumelle de Loïg")
	if dedans != null:
		if _pres_coffre:
			return Touches.texte("{parler} : ouvrir le coffre" + ("" if _salle >= 0 else " du voyageur"))
		if not _lecture.is_empty():
			return Touches.texte("{parler} : examiner — %s") % _lecture[3]
		if _salle >= 0:
			if not gardiens.is_empty():
				return "Les gardiens barrent le passage. Le seuil, en bas, ramène à l'air libre"
			if dedans.haut.x >= 0:
				return "La grille est levée : l'arche du fond mène plus loin"
			return "Le seuil, en bas : pour remonter à l'air libre"
		return "Le seuil, en bas : pour sortir"
	if not _porte_proche.is_empty():
		return Touches.texte("{parler} : entrer — %s") % _porte_proche["nom"]
	if _arbre_proche.x >= 0:
		if _arbres_coupes.get(_arbre_proche, 0.0) > Time.get_ticks_msec() / 1000.0:
			return "Ce sapin a déjà donné une branche. Elle repoussera."
		return Touches.texte("{parler} : couper une branche")
	for o in objets:
		if is_instance_valid(o) and o.position.distance_to(joueur.position) < 70.0:
			return "%s : marche dessus pour la ramasser" % o.nom
	return ""


## Un sapin des landes (les arbres penchés par le vent) au pied duquel se tient l'aventurier.
func _chercher_arbre() -> Vector2i:
	if ile.zone_px(joueur.position) != Ile.Zone.OUEST:
		return Vector2i(-1, -1)
	var meilleur := Vector2i(-1, -1)
	var dist := 46.0
	for a in ile.arbres:
		if a[0] != Ile.Deco.SAPIN:
			continue
		var pied_arbre := Vector2(int(a[1]) * ile.T + 16, int(a[2]) * ile.T + 28)
		var d: float = pied_arbre.distance_to(joueur.position)
		if d < dist:
			dist = d
			meilleur = Vector2i(int(a[1]), int(a[2]))
	return meilleur


## Couper une branche : deux coups de hache, puis la branche va au sac. Le sapin repousse en deux minutes.
func _couper() -> void:
	var maintenant := Time.get_ticks_msec() / 1000.0
	var arbre := _arbre_proche
	if _arbres_coupes.get(arbre, 0.0) > maintenant:
		hud.dire("Ce sapin a déjà donné une branche. Elle repoussera.", "branche")
		return
	if not Sac.peut_ajouter(quetes, "sac_branche"):
		hud.dire("Ton sac est plein. %s vend des places en plus." % ("Le souk de Saïna" if region == "sablerive" else "La Halle d'Ambiosse"), "sac")
		Style.jouer("rate", -8.0)
		return
	_coupe = 0.9
	var vers: Vector2 = Vector2(arbre.x * ile.T + 16, arbre.y * ile.T + 28) - joueur.position
	joueur.perso.direction = (3 if vers.x > 0 else 1) if absf(vers.x) > absf(vers.y) else (2 if vers.y > 0 else 0)
	for k in 2:
		var tw := create_tween()
		tw.tween_property(joueur.perso, "position", vers.normalized() * 5.0, 0.08)
		tw.tween_property(joueur.perso, "position", Vector2.ZERO, 0.14)
		Style.jouer("coup", -8.0)
		await tw.finished
		await get_tree().create_timer(0.15).timeout
	_arbres_coupes[arbre] = maintenant + REPOUSSE
	quetes["sac_branche"] = int(quetes.get("sac_branche", 0)) + 1
	quetes["bois_ramasse"] = int(quetes.get("bois_ramasse", 0)) + 1
	if lien() == "Gelées" and randf() < 0.3 and Sac.peut_ajouter(quetes, "sac_branche"):
		quetes["sac_branche"] = int(quetes["sac_branche"]) + 1
		quetes["bois_ramasse"] = int(quetes["bois_ramasse"]) + 1
	hud.dire("Branche de lande coupée (%d)" % quetes["bois_ramasse"], "branche")
	Style.jouer("ramasser", -4.0)


func _ramasser(o) -> void:
	var cle: String = SAC_DE.get(o.compteur, "")
	if cle != "" and not Sac.peut_ajouter(quetes, cle):
		if _sac_plein_dit <= 0.0:
			hud.dire("Ton sac est plein. %s vend des places en plus." % ("Le souk de Saïna" if region == "sablerive" else "La Halle d'Ambiosse"), "sac")
			Style.jouer("rate", -8.0)
			_sac_plein_dit = 3.0
		return
	if cle != "":
		quetes[cle] = int(quetes.get(cle, 0)) + 1
	objets.erase(o)
	quetes["pris_" + o.id] = float(quetes.get("temps_jeu", 0.0)) + REPOUSSE_OBJET
	quetes[o.compteur] = int(quetes.get(o.compteur, 0)) + 1
	if lien() == "Gelées" and randf() < 0.3:
		quetes[o.compteur] = int(quetes[o.compteur]) + 1
	if lien() == "Insectes" and randf() < 0.2 and Sac.peut_ajouter(quetes, "potions"):
		quetes["potions"] = int(quetes.get("potions", 0)) + 1
		hud.dire("%s ramassée… et une potion cachée dessous !" % o.nom, "potion")
	else:
		hud.dire("%s ramassée (%d dans le sac)" % [o.nom, int(quetes.get(cle, quetes[o.compteur]))] if cle != "" else "%s ramassée (%d)" % [o.nom, quetes[o.compteur]], o.icone)
	Style.jouer("ramasser", -4.0)
	o.queue_free()


var _etiquette_niveau: Label = null


## « Niv. 11 » au-dessus de la tête de l'aventurier.
func _maj_niveau_joueur() -> void:
	if _etiquette_niveau == null:
		_etiquette_niveau = Label.new()
		_etiquette_niveau.set_meta("chiffres", true)
		_etiquette_niveau.add_theme_font_size_override("font_size", 8)    # la caméra double tout : 16 px à l’écran
		_etiquette_niveau.add_theme_color_override("font_color", Color("f3e6c4"))
		_etiquette_niveau.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
		_etiquette_niveau.add_theme_constant_override("outline_size", 4)
		_etiquette_niveau.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_etiquette_niveau.size = Vector2(60, 16)
		_etiquette_niveau.position = Vector2(-30, -58)
		_etiquette_niveau.z_index = 30
		joueur.add_child(_etiquette_niveau)
	_etiquette_niveau.position.y = -58 + (joueur.perso.position.y if joueur.monture != null else 0.0)    # en selle, elle monte avec le cavalier
	var t := "Niv. %d" % int(aventurier_etat.get("niveau", 1))
	if _etiquette_niveau.text != t:
		_etiquette_niveau.text = t


func sauver() -> bool:
	return Sauvegarde.ecrire(_partie())


func _partie() -> Dictionary:
	var app := donnees.duplicate()
	app.erase("classe_nom")
	var pos: Vector2 = _retour if dedans != null else joueur.position
	return {"apparence": app, "position": [pos.x, pos.y], "region": region,
		"quetes": quetes, "equipe": equipe, "aventurier": aventurier_etat, "ranch": ranch}


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and joueur != null:
		sauver()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.is_pressed() and not event.is_echo()):
		return
	if dialogue.visible:
		return
	if event.physical_keycode == KEY_ESCAPE:
		if hud.commandes_ouvertes():
			return
		if hud.journal.visible:
			hud.basculer_journal("")
		elif hud.plan.visible:
			hud.basculer_plan()
		else:
			hud.basculer_menu()
	elif hud.commandes_ouvertes():
		return
	elif Touches.appui(event, "plan"):
		hud.basculer_plan()
	elif Touches.appui(event, "journal"):
		hud.basculer_journal(Quetes.journal(quetes, _quete_suivie().get("id", "")), _pages_journal())
	elif Touches.appui(event, "sac"):
		if not hud.ouvert():
			_ouvrir_sac(false)
	elif Touches.appui(event, "quete"):
		if not hud.ouvert() and combat == null:
			_changer_suivie()
	elif Touches.appui(event, "monture"):
		if combat == null and not hud.ouvert() and not dialogue.visible:
			_basculer_monture()
	elif Touches.appui(event, "aller"):
		if not hud.ouvert() and combat == null:
			_basculer_auto()
	elif Touches.appui(event, "aventurier"):
		if not hud.ouvert() and combat == null:
			_ouvrir_fiche()
	elif Touches.appui(event, "bestiaire"):
		if not hud.ouvert() and combat == null:
			_ouvrir_bestiaire()
	elif Touches.appui(event, "parler"):
		if proche != null and not hud.ouvert():
			parler(proche)
		elif _pres_du_ranch and not hud.ouvert() and combat == null:
			_ouvrir_ranch()
		elif froid.proche() >= 0 and not hud.ouvert() and combat == null:
			froid.allumer(froid.proche())
		elif _recolte_proche != null and not hud.ouvert() and combat == null and _coupe <= 0.0:
			_recolter(_recolte_proche)
		elif dedans != null and _pres_coffre and not hud.ouvert():
			_fouiller()
		elif dedans != null and not _lecture.is_empty() and not hud.ouvert():
			_lire(_lecture)
		elif _pres_borne_cogue() and not hud.ouvert() and combat == null:
			_lire(BORNE_COGUE)
		elif _pres_epave() and not hud.ouvert() and combat == null:
			_lire(EPAVE_LIRE)
		elif _pres_jumelle() and not hud.ouvert() and combat == null:
			_allumer_jumelle()
		elif dedans == null and not _porte_proche.is_empty() and not hud.ouvert() and combat == null:
			_entrer(_porte_proche)
		elif _arbre_proche.x >= 0 and not hud.ouvert() and combat == null and _coupe <= 0.0:
			_couper()


func parler(h) -> void:
	joueur.bloque = true
	h.occupe = true
	h.regarder(joueur.position)
	hud.indice.text = ""
	if h.donnees.has("artisan"):
		# L'artisan du village : un mot, et son atelier s'ouvre.
		var m: String = h.donnees["artisan"]
		hud.dire("%s : « %s »" % [h.donnees["nom"], h.donnees["salut"]], "quete")
		await _ouvrir_atelier(m, Artisans.ATELIERS[m] % h.donnees["nom"])
		joueur.bloque = false
		h.occupe = false
		return
	_marquer_tete(true)
	_avant_dialogue = quetes.duplicate()
	dialogue.ouvrir(h.donnees, donnees, quetes)


## La première créature de l'équipe, pour que les habitants la remarquent : « tete_<élément> »,
## « tete_dragon » et {creature} dans les répliques. Retiré à la fin de la conversation.
func _marquer_tete(oui: bool) -> void:
	for k in quetes.keys():
		if str(k).begins_with("tete_"):
			quetes.erase(k)
	donnees.erase("creature")
	if not oui or equipe.is_empty() or not fiches_creatures.has(equipe[0]["id"]):
		return
	var f: Dictionary = fiches_creatures[equipe[0]["id"]]
	quetes["tete_" + str(f["element"])] = 1
	quetes["tete_" + str(equipe[0]["id"])] = 1    # l'espèce aussi : « tete_chantesable »
	if f["famille"] == "Dragons":
		quetes["tete_dragon"] = 1
	donnees["creature"] = str(f["nom"])


## Lire un objet dans une pièce : le panneau de dialogue montre son texte (dialogues/lire_<id>.dialogue).
func _lire(l: Array) -> void:
	joueur.bloque = true
	hud.indice.text = ""
	_avant_dialogue = quetes.duplicate()
	if not quetes.has("lu_" + str(l[2])):
		quetes["lu_" + str(l[2])] = 1
		quetes["lectures"] = int(quetes.get("lectures", 0)) + 1
		if str(l[2]).begins_with("cogue_"):
			quetes["cogues_lues"] = int(quetes.get("cogues_lues", 0)) + 1
	dialogue.ouvrir({"id": "lire_" + str(l[2]), "nom": str(l[3]), "role": "une histoire au coin du feu" if str(l[2]).begins_with("conte_") else "à examiner", "apparence": donnees,
		"salut": ""}, donnees, quetes)


func _fin_dialogue() -> void:
	joueur.bloque = false
	_marquer_tete(false)
	for q in Quetes.QUETES:
		var avant := int(_avant_dialogue.get(q["id"], 0))
		var apres := int(quetes.get(q["id"], 0))
		if apres != avant:
			if apres == 2:
				carnet("J'ai mené à bien « %s », pour %s." % [q["titre"], q["qui"]])
				_xp_aventurier(Regles.xp_quete(int(aventurier_etat["niveau"]), niveau_region()), q["titre"])
			hud.dire(("Nouvelle quête : %s  (J : journal)" if apres == 1 else "Quête accomplie : %s") % q["titre"], "quete")
			Style.jouer("quete", -4.0)
	if int(quetes.get("ranch", 0)) == 1 and ranch_lieu == null:
		_installer_ranch()
	# Le message une seule fois : quand ce dialogue vient d'établir le ranch (pas à chaque conversation hors de La Hurlante).
	if int(quetes.get("ranch", 0)) == 1 and int(_avant_dialogue.get("ranch", 0)) != 1:
		hud.dire("Ton ranch est prêt, au sud-ouest du village. Tes créatures en trop y vivront.", "quete")
		Style.jouer("quete", -4.0)
		sauver()
	if _empreinte_traces(_avant_dialogue) != _empreinte_traces(quetes):
		_traces_connues()
		hud.maj_carte()
		sauver()
	# Les quatre relais vus : les relayeurs confient un sac de messager (deux places de plus).
	if region == "orvent" and not quetes.has("sac_messager") and RELAIS.all(func(r): return quetes.has("relais_" + r)):
		quetes["sac_messager"] = 1
		Sac.agrandir(quetes, "sac", 2)
		hud.dire("Les relayeurs te confient un sac de messager, cousu de cuir de course : deux places de plus dans ton sac.", "sac")
		Style.jouer("quete", -4.0)
		sauver()
	if int(quetes.get("rite", 0)) == 2:
		_rite()
	if int(quetes.get("lien_choix", 0)) == 1:
		_choisir_lien()
	if int(quetes.get("atelier", 0)) > 0:
		var quel: String = ["", "forge", "alchimie", "enchant"][clampi(int(quetes["atelier"]), 1, 3)]
		quetes["atelier"] = 0
		_ouvrir_atelier(quel)
	if int(quetes.get("forge", 0)) == 2 and int(_avant_dialogue.get("forge", 0)) == 1:
		_batir_forge()
	for m in Artisans.METIERS:
		if Artisans.appris(quetes, m) and not Artisans.appris(_avant_dialogue, m):
			hud.dire("%s apprise : dans chaque village d'Héréga, un artisan t'ouvre désormais son atelier." % Metiers.METIERS[m], "quete")
	if int(quetes.get("message_yselle", 0)) == 2 and int(_avant_dialogue.get("message_yselle", 0)) == 1:
		Equipement.ajouter(aventurier_etat, "plume_relayeuse")
		hud.dire("Pour Yselle, Rahim te remet une Plume de relayeuse (I : équipement).", "quete")
		_poser_greve(false)    # la harde arrive dès la nuit suivante : la première nuit, c'est celle-ci
	if int(quetes.get("course_greve", 0)) == 1 and _course_greve < 0.0:
		_depart_course_greve()
	if int(quetes.get("rune_demande", 0)) == 1:
		quetes["rune_demande"] = 0
		_graver_rune()
	if int(quetes.get("lanterne_allumee", 0)) == 1:    # Rahim et l'aventurier vont l'allumer : la nuit tombe sur le port
		quetes["lanterne_allumee"] = 2
		_allumer_lanterne.call_deferred()
	if quetes.has("lu_conte_fadil") and not quetes.has("empreintes"):    # au sortir du conte : les dunes du nord
		quetes["empreintes"] = 1
		hud.dire("Nouvelle quête : Les empreintes de Khamsin  (J : journal)", "quete")
		Style.jouer("quete", -4.0)
		_poser_empreintes()
	if int(quetes.get("coquilles", 0)) == 2 and int(_avant_dialogue.get("coquilles", 0)) == 1:
		Equipement.ajouter(aventurier_etat, "collier_coquilles")
		hud.dire("Dagna t'offre un Collier de coquilles (I : équipement).", "quete")
	if int(quetes.get("graines_plantees", 0)) == 1 and int(_avant_dialogue.get("graines_plantees", 0)) == 0:
		quetes["pousse_t"] = int(float(quetes.get("temps_jeu", 0.0)))    # le jour où la graine des Exilés est entrée dans la terre
		_poser_pousse()
		Style.jouer("quete", -4.0)
	if int(quetes.get("malle_perdue", 0)) == 1 and int(_avant_dialogue.get("malle_perdue", 0)) == 0:
		_poser_malle()    # le cinquième conte de Nassim : la malle attend au bout des dunes
	if int(quetes.get("fadil_conte", 0)) == 1:    # Fadil commence son histoire : on l'écoute comme on lit
		quetes["fadil_conte"] = 2
		_lire.call_deferred([0, 0, "conte_fadil", "Le conte du sel"])
	if int(quetes.get("puits_sec", 0)) == 2 and int(_avant_dialogue.get("puits_sec", 0)) == 1:
		_poser_puits()
		hud.dire("La nuit suivante, les garçons de Hamid creusent la rigole. L'eau revient au relais du désert.", "lieu")
	if int(quetes.get("vol_ressac", 0)) == 1:
		quetes.erase("vol_ressac")
		_voler()
	elif int(quetes.get("vol_ressac", 0)) == 2:    # les falaises sont déjà franchies
		quetes.erase("vol_ressac")
		_voler(1)
	elif int(quetes.get("traversee", 0)) == 1:
		_traversee()
	elif int(quetes.get("caravane", 0)) == 1:
		quetes["caravane"] = 0
		_voyager("nefra" if region == "sablerive" else "sablerive")
	elif int(quetes.get("nord", 0)) == 1:
		quetes["nord"] = 0
		_voyager("nordhal" if region == "khazdur" else "khazdur")
	elif int(quetes.get("conseil_scene", 0)) == 1:
		quetes["conseil_scene"] = 0
		await _cinematique(ScenesOvox.conseil(donnees), "aventure")
		sauver()
	elif int(quetes.get("soin_infirmerie", 0)) == 1:
		quetes.erase("soin_infirmerie")
		_soigner_tous("Linette panse, frotte, bande. Toute l'équipe est sur pied.")
		Style.jouer("quete", -6.0)
	elif region == "marches" and int(quetes.get("bastion", 0)) >= 2 and not ile.bastion:
		# Le chantier de Merrick : trois jours plus tard, la palissade est fermée.
		hud.dire("Trois jours de chantier. Les pieux montent, la brèche se ferme.", "lieu")
		await get_tree().create_timer(2.0).timeout
		_voyager("marches")
	elif int(quetes.get("breche", 0)) == 1:
		quetes["breche"] = 0
		_voyager("marches" if region == "conclave" else "conclave")
	elif int(quetes.get("cercle", 0)) == 1:
		quetes["cercle"] = 0
		_voyager("conclave" if region == "azurea" else "azurea")
	elif int(quetes.get("houle", 0)) == 1:
		quetes["houle"] = 0
		_voyager("septmers" if region == "azurea" else "azurea")
	elif int(quetes.get("crete", 0)) == 1:
		quetes["crete"] = 0
		_voyager("azurea" if region == "khazdur" else "khazdur")
	elif int(quetes.get("montee", 0)) == 1:
		quetes["montee"] = 0
		_voyager("khazdur" if region == "orvent" else "orvent")
	elif int(quetes.get("sentier", 0)) == 1:
		quetes["sentier"] = 0
		_voyager("elenwe" if region == "orvent" else "orvent")
	elif int(quetes.get("passage", 0)) == 1:
		quetes["passage"] = 0
		_voyager("orvent" if region == "nefra" else "nefra")
	elif int(quetes.get("voyage", 0)) == 1:
		quetes["voyage"] = 0
		_voyager("sablerive" if region == "hurlante" else "hurlante")
	elif int(quetes.get("voyage", 0)) == 2:
		quetes["voyage"] = 0
		_passe_nuit()
	# Un habitant donne une pièce d'équipement : « set equipe_<pièce> = 1 » dans son dialogue.
	for k in quetes.keys():
		if str(k).begins_with("equipe_") and int(quetes[k]) == 1:
			var piece := str(k).substr(7)
			quetes.erase(k)
			if Equipement.existe(piece):
				Equipement.ajouter(aventurier_etat, piece)
				hud.dire("Tu reçois : %s (C : Équipement)." % Equipement.piece(piece)[0], "quete")
	# La bourse de filet d'Annaig : une place de plus dans le sac.
	if int(quetes.get("bourse_annaig", 0)) == 1:
		quetes["bourse_annaig"] = 2
		Sac.agrandir(quetes, "sac")
		hud.dire("La bourse de filet d'Annaig : une place de plus dans ton sac.", "sac")
	# Un relayeur centaure t'emmène d'un relais de poste à l'autre.
	if quetes.has("relais_aller"):
		var dest: String = ["camp", "gue", "collines", "sud"][clampi(int(quetes["relais_aller"]) - 1, 0, 3)]
		quetes.erase("relais_aller")
		joueur.position = ile.lieu("relais_" + dest, 0, 2)
		_camera(true)
		hud.dire("Un galop d'une traite, cramponné à la ceinture : relais %s." % {"camp": "du camp", "gue": "du gué", "collines": "des collines", "sud": "du sud"}.get(dest, dest), "lieu")
	if int(quetes.get("boutique", 0)) >= 1:
		var genre := int(quetes["boutique"])
		quetes["boutique"] = 0
		_ouvrir_sac(true, genre == 2, genre == 3, "", genre == 4)
	if int(quetes.get("boutique_places", 0)) >= 1:    # « Une place de plus » chez un maître de métier (rang du compartiment, à partir de 1)
		var k := int(quetes["boutique_places"]) - 1
		quetes["boutique_places"] = 0
		if k < Sac.COMPARTIMENTS.size():
			_ouvrir_sac(true, false, false, Sac.COMPARTIMENTS[k][0])
	if int(quetes.get("vol", 0)) == 1:
		quetes["vol"] = 0
		quetes["marque_jusqu"] = Time.get_unix_time_from_system() + MARQUE_DUREE
		quetes["marques"] = int(quetes.get("marques", 0)) + 1
		_maj_marque()
		_appliquer_lien()
		Style.jouer("rate", -2.0)
		hud.dire("Une brûlure froide sur le dos de ta main : la marque de la Brèche. Pour une semaine, ou jusqu'au repentir.", "quete")
	if int(quetes.get("repenti", 0)) == 1:
		quetes["repenti"] = 0
		quetes["repentir"] = 2
		quetes["marque_jusqu"] = 0
		_maj_marque()
		_appliquer_lien()
		hud.dire("La marque pâlit, puis s'efface. Ta main est de nouveau la tienne.", "quete")
	if int(quetes.get("ligue_reprendre", 0)) == 1:
		quetes["ligue_reprendre"] = 0
		quetes["defi"] = int(quetes.get("ligue_suivant", 0))
	if int(quetes.get("defi", 0)) > 0:
		var n := int(quetes["defi"])
		quetes["defi"] = 0
		_epreuve(n)
	if int(quetes.get("commis", 0)) == 2 and int(_avant_dialogue.get("commis", 0)) == 1:
		_poser_commis()
		hud.dire("Ewen se joint à ton aventure : parle-lui pour qu'il fasse la navette avec le coffre du ranch.", "quete")
	if int(quetes.get("commis_ouvrir", 0)) > 0:
		quetes["commis_ouvrir"] = 0
		_ouvrir_commis.call_deferred()
	if int(quetes.get("lunette_voir", 0)) == 1:
		quetes["lunette_voir"] = 0
		if _cycle_nuit:
			_regarder_lunette.call_deferred()
		else:
			hud.dire("Soraya : « De jour, la lunette ne montre que des mouettes. Reviens à la nuit. »", "quete")
	if int(quetes.get("duel", 0)) > 0:
		var nd := int(quetes["duel"])
		quetes["duel"] = 0
		_duel(nd)
	if int(quetes.get("potions", 0)) > int(_avant_dialogue.get("potions", 0)):
		hud.dire("Tu reçois %d potions de soin." % (int(quetes["potions"]) - int(_avant_dialogue.get("potions", 0))), "potion")
	for h in habitants:
		h.occupe = false


## Les trois onglets du journal.
func _pages_journal() -> Dictionary:
	return {"Quêtes": Quetes.journal(quetes, _quete_suivie().get("id", "")), "Hauts faits": HautsFaits.page(quetes),
		"Zones": HautsFaits.page_zones(quetes, fiches_creatures), "Lectures": HautsFaits.page_lectures(quetes, _noms_lectures()),
		"Routes": _page_routes(), "Ciel": Quetes.page_ciel(quetes), "Carnet": _page_carnet()}


## Le carnet de voyage : ce que le héros a vécu, à la première personne, une ligne datée par jour du jeu.
const CARNET_MAX := 300

func carnet(texte: String) -> void:
	var c: Array = quetes.get("carnet", [])
	var jour := int(float(quetes.get("temps_jeu", 0.0)) / (JOUR_SECONDES + NUIT_SECONDES)) + 1
	if c.is_empty() and quetes.has("rite"):
		c.append([jour, "Je commence ce carnet en route. Ce qui précède, je m'en souviens sans l'avoir écrit."])
	c.append([jour, texte])
	quetes["carnet"] = c.slice(maxi(0, c.size() - CARNET_MAX))


func _page_carnet() -> String:
	var c: Array = quetes.get("carnet", [])
	if c.is_empty():
		return "[i]Le carnet est encore vierge. Il se remplira en chemin : chaque région, chaque quête menée à bien, chaque rencontre qui compte.[/i]"
	var t := "[i]Écrit de ma main, au fil de la route. Les jours les plus récents d'abord.[/i]\n"
	var jours := {}    # jour → ses lignes, dans l'ordre où elles ont été écrites
	for e in c:
		if not jours.has(int(e[0])):
			jours[int(e[0])] = []
		jours[int(e[0])].append(str(e[1]))
	var ordre: Array = jours.keys()
	ordre.sort()
	ordre.reverse()
	for j in ordre:
		t += "\n[b][color=#e8c27a]Jour %d[/color][/b]\n" % j
		for l in jours[j]:
			t += "— %s\n" % l
	return t


## Les sentiers appris auprès des guides : [nom, région, qui l'apprend, ce qu'il relie, clé, valeur, indice].
const ROUTES := [
	["Le sentier de Tilda", "Les marches de la Brèche", "Tilda, la cartographe", "le camp des éclaireurs et les bornes anciennes du nord-est", "bornes", 2,
		"Une cartographe du camp n'ose pas rester dans le gris."],
	["La route du sel", "Sablerive", "Hamid, chef de la caravane", "le quai, le souk, le puits, les Dents Rouges et le relais du désert", "trace_sel", 1,
		"Le chef de la caravane du sel connaît la piste par cœur."],
	["Les sentiers de chasse", "Orvent", "Korrun, maître chasseur", "le foyer, le camp, le gué, la rivière et les collines", "trace_chasseurs", 1,
		"Le maître chasseur ne montre ses sentiers qu'à qui a chassé avec le clan."],
	["Les pistes des courriers", "Orvent", "les relayeurs de poste", "le relais du camp et chaque relais déjà visité", "relais_gue|relais_collines|relais_sud", 1,
		"Les centaures de la poste ont des relais dans toutes les Steppes."],
]


func _page_routes() -> String:
	var connues := ""
	var a_trouver := ""
	for r in ROUTES:
		var su := false
		for cle in str(r[4]).split("|"):
			su = su or int(quetes.get(cle, 0)) >= int(r[5])
		if su:
			var de: String = "Fadil, le colporteur (sa carte, achetée à la halte)" if r[4] == "trace_sel" and int(quetes.get("trace_sel", 0)) == 2 else r[2]
			var pas := int(quetes.get("pas_" + ("relais" if "|" in str(r[4]) else str(r[4])), 0))
			var carnet := "Pas encore foulé." if pas == 0 else ("%s pas sur ce sentier." % _milliers(pas) if pas > 1 else "Un pas sur ce sentier.")
			connues += "[b][color=#e8c27a]%s[/color][/b] — %s\nAppris de %s. Relie %s.\n[color=#b8ab8c]%s[/color]\n\n" % [r[0], r[1], de, r[3], carnet]
		else:
			a_trouver += "[color=#9a8f78]? %s — %s[/color]\n" % [r[1], r[6]]
	var t := "Les sentiers appris paraissent en pointillés clairs sur la carte (M).\n"
	var total := int(quetes.get("pas_sentiers", 0))
	t += "Carnet de route : %s pas sur des sentiers appris%s.\n\n" % [_milliers(total), "" if total >= PAS_CARAVANIER else " (Pied de caravanier à %s)" % _milliers(PAS_CARAVANIER)]
	t += connues if connues != "" else "Aucun sentier appris pour l'instant. Les guides de chaque région en connaissent.\n\n"
	if a_trouver != "":
		t += "[b]À découvrir[/b]\n" + a_trouver
	return t + _page_souffles()


## 2000 → « 2 000 » : les milliers séparés par une espace insécable, à la française.
func _milliers(n: int) -> String:
	var s := str(n)
	var r := ""
	while s.length() > 3:
		r = "\u00a0" + s.substr(s.length() - 3) + r
		s = s.substr(0, s.length() - 3)
	return s + r


## id → [x, y, id, nom] de chaque objet à lire, toutes pièces confondues.
func _toutes_lectures() -> Dictionary:
	if _lectures.is_empty():
		_lectures = JSON.parse_string(FileAccess.get_file_as_string("res://donnees/lectures.json"))
	var d := {}
	for g in _lectures:
		for l in _lectures[g]:
			d[str(l[2])] = l
	return d


func _noms_lectures() -> Dictionary:
	var d := {}
	var toutes := _toutes_lectures()
	for k in toutes:
		d[k] = str(toutes[k][3])
	return d


## Un lien du journal : « titre:<nom> » porte ce titre (vide : aucun) ; « lire:<id> » relit un objet.
func _meta_journal(m: String) -> void:
	if m.begins_with("suivre:"):    # « Suivre cette quête » : elle passe dans le bandeau sous la carte
		quetes["suivie"] = m.substr(7)
		_arreter_auto()
		Style.jouer("avance", -6.0)
		hud.pages_journal = _pages_journal()
		hud.journal_texte.text = hud.pages_journal["Quêtes"]
		sauver()
		return
	if m.begins_with("lire:"):
		var l: Array = _toutes_lectures().get(m.substr(5), [])
		if not l.is_empty() and quetes.has("lu_" + m.substr(5)):
			hud.basculer_journal("")
			_lire(l)
		return
	if m.begins_with("titre:"):
		quetes["titre"] = m.substr(6)
		_appliquer_lien()
		hud.journal_texte.text = HautsFaits.page(quetes)
		hud.pages_journal["Hauts faits"] = hud.journal_texte.text
		sauver()


## Toutes les deux secondes : les hauts faits nouvellement accomplis, avec leur bannière.
var _hf_t := 0.0
func _verifier_hauts_faits(delta: float) -> void:
	_hf_t -= delta
	if _hf_t > 0.0 or combat != null:
		return
	_hf_t = 2.0
	if not quetes.has("region_" + region):
		var lieu: String = HautsFaits.ZONES.get(region, region)    # « à Orvent », « au Guet du Nord », « aux Sept Mers »
		lieu = ("au " + lieu.substr(3)) if lieu.begins_with("le ") else (("aux " + lieu.substr(4)) if lieu.begins_with("les ") else "à " + lieu)
		carnet("J'ai posé le pied %s." % lieu)
	quetes["region_" + region] = 1
	_retour_commis()
	if dedans == null:
		_repousser_objets()
	var nouveaux := HautsFaits.verifier(quetes, fiches_creatures, equipe.size() + ranch.size())
	if nouveaux.is_empty():
		return
	if nouveaux.size() > 3:
		# Une vieille partie qui découvre les hauts faits : une seule bannière, pas une averse.
		hud.haut_fait("%d hauts faits accomplis" % nouveaux.size(), "Ouvre le journal (onglet « Hauts faits ») pour les voir.", "")
	else:
		for i in nouveaux.size():
			var h: Array = nouveaux[i]
			carnet("Un haut fait : « %s »." % h[2])
			get_tree().create_timer(i * 4.4).timeout.connect(func(): hud.haut_fait(h[2], h[3], h[6]))
	sauver()


## Toutes les vingt secondes : les créatures du ranch reprennent des forces, selon le temps écoulé
## depuis la dernière fois (jeu fermé compris).
var _repos_t := 0.0
func _reposer_ranch(delta: float) -> void:
	_repos_t -= delta
	if _repos_t > 0.0:
		return
	_repos_t = 20.0
	var maintenant := Time.get_unix_time_from_system()
	var ecoule := maintenant - float(quetes.get("ranch_heure", maintenant))
	quetes["ranch_heure"] = maintenant
	# La veillée : la nuit, sur La Hurlante, les bêtes du ranch dorment autour du feu et récupèrent deux fois plus vite.
	var feu := 2.0 if _feu_ranch != null else 1.0
	for e in ranch:
		if fiches_creatures.has(e["id"]):
			Regles.reposer(e, fiches_creatures[e["id"]], ecoule * feu)
	for b in _ranch_betes:
		_maj_repos(b)


func _process(_delta: float) -> void:
	if joueur == null:
		return
	quetes["temps_jeu"] = float(quetes.get("temps_jeu", 0.0)) + _delta    # le temps de la partie, montré à l'accueil
	if _voile_devant:
		_voile_devant.set_shader_parameter("joueur", joueur.position + Vector2(0, -22))    # le buste, pas les pieds
	_vivre_caravane(_delta)
	_maj_niveau_joueur()
	_verifier_hauts_faits(_delta)
	_reposer_ranch(_delta)
	_vivre_terres_grises()
	_vivre_puits()
	_vivre_empreintes()
	_vivre_jarres()
	_vivre_malle()
	_vivre_veillee()
	_ewen_trouve(_delta)
	_vivre_course_greve(_delta)
	_vivre_the(_delta)
	_compter_pas()
	_coupe = maxf(0.0, _coupe - _delta)
	joueur.bloque = dialogue.visible or hud.ouvert() or combat != null or _coupe > 0.0
	if combat != null:
		hud.indice.text = ""    # un panneau ou un combat est ouvert : l'indice ne transparaît pas dessous
		return
	froid.vivre(_delta)
	_repit = maxf(0.0, _repit - _delta)
	_sac_plein_dit = maxf(0.0, _sac_plein_dit - _delta)
	if dedans != null:
		_vivre_dedans()
		return
	var z: int = ile.zone_px(joueur.position)
	if z != zone_actuelle:
		zone_actuelle = z
		hud.lieu(Ile.NOMS_ZONES[z])
		Style.musique(_piste_zone(z))
		if z != Ile.Zone.MER:
			Style.jouer("lieu", -14.0)
		if z == Ile.Zone.AMBIOSSE:
			_soigner_tous("Les Exilés soignent ton équipe.")
		elif z == Ile.Zone.SABLERIVE or z == Ile.Zone.NEFRA:
			_soigner_tous("Les Marcheurs du désert offrent l'eau et l'ombre à ton équipe.")
		elif z == Ile.Zone.ELENWE:
			_soigner_tous("Les Sylvains posent des feuilles fraîches sur les plaies de ton équipe.")
		elif z == Ile.Zone.NORDHAL:
			_soigner_tous("Près du grand feu, on te tend un bol de bouillon brûlant ; ton équipe se réchauffe et se remet.")
		elif z == Ile.Zone.AZUREA:
			_soigner_tous("Une arcaniste passe la main sur ton équipe : une lueur bleue, et les plaies se ferment.")
		elif z == Ile.Zone.KHAZDUR:
			_soigner_tous("Les Nains réchauffent ton équipe près d'un brasero, avec un bol de soupe épaisse.")
		elif z == Ile.Zone.ORVENT:
			_soigner_tous("Le clan des Vents partage son feu et son lait de jument avec ton équipe.")
		var nom_zone: String = Ile.Zone.keys()[z]
		if nom_zone in LIEUX_CARTE and not quetes.has("vu_" + nom_zone):
			quetes["vu_" + nom_zone] = 1
			quetes["lieux_vus"] = int(quetes.get("lieux_vus", 0)) + 1
			if int(quetes.get("carte", 0)) == 1:
				hud.dire("Anouk sera contente : %d coin(s) de l'île sur 4." % quetes["lieux_vus"], "lieu")
	# Les quêtes « aller voir un lieu » : le puits du souk, par exemple.
	for q in Quetes.QUETES:
		if q.has("lieu") and q.get("region", region) == region and int(quetes.get(q["id"], 0)) == 1 \
				and int(quetes.get(q["compte"], 0)) < q["sur"] and joueur.position.distance_to(ile.lieu(q["lieu"], 0, 0)) < 56.0:
			quetes[q["compte"]] = q["sur"]
			hud.dire("%s : c'est fait. Retourne voir %s." % [q["titre"], q["qui"]], "quete")
			Style.jouer("quete", -4.0)
	_vivre_tapis()
	_lire_le_ciel(_delta)
	if region == "nefra":
		_meteo(_delta, z)
		_guetter_khamsin(_delta, z)
		_jour_et_nuit(_delta)
	elif region in ["hurlante", "orvent", "khazdur", "elenwe", "azurea", "nordhal", "septmers", "marches"]:
		_jour_et_nuit(_delta)
		_lire_souffle(_delta)
		if region == "septmers":
			_vivre_maree()
		if region == "elenwe":
			_remplir_bocal(_delta)
		if is_instance_valid(_lucioles):
			_lucioles.position = joueur.position
	elif region == "sablerive":
		_guetter_khamsin(_delta, z)    # au-dessus des dunes et du relais, il passe aussi, plus rarement
		_vent_des_dunes(_delta, z)
		_vent_de_khamsin(_delta)
		_jour_et_nuit(_delta)
		_guetter_etoiles(_delta)
		_lire_souffle(_delta)
		_vivre_maree()
		_vivre_fleurs()
		_vivre_tonte()
	if not quetes.has("cote_sud_vue") and ile.sol_px(joueur.position) == Ile.Sol.SABLE_NOIR:
		quetes["cote_sud_vue"] = 1
		hud.dire("L'eau de la côte noire luit d'une lueur violette…", "lieu")
	for o in objets:
		if is_instance_valid(o) and o.position.distance_to(joueur.position) < 18.0:
			_ramasser(o)
	_suivre_compagnes()
	_voir_creatures()
	if lien() == "Flores":
		_seve += _delta
		if _seve > 4.0:
			_seve = 0.0
			for e in equipe:
				if e.has("pv"):
					var max_pv: int = Regles.creature(fiches_creatures[e["id"]], int(e["niveau"]), -1, int(e.get("rarete", 0)))["pv_max"]
					e["pv"] = int(e["pv"]) + 1
					if int(e["pv"]) >= max_pv:
						e.erase("pv")
	if _repit <= 0.0 and not dialogue.visible and not hud.ouvert():
		for c in sauvages:
			if is_instance_valid(c) and c.position.distance_to(joueur.position) < 20.0:
				_rencontre(c)
				break
	hud.suivre(joueur.position)
	_suivre_auto()
	_maj_suivi()
	proche = null
	var meilleur := PORTEE
	# Le fil du voyage (accueil, rite, lien, traversée) : la personne qu'il faut voir porte aussi un « ! ».
	var fil := {}
	for q in _a_suivre():
		if q["id"] in ["accueil", "rite", "lien", "traversee"]:
			fil[q["qui"]] = true
	for h in habitants:
		var dist: float = h.position.distance_to(joueur.position)
		h.etiquette.visible = dist < 160.0
		var s := Quetes.signe(h.donnees["id"], h.donnees["nom"], quetes)
		if s == "" and fil.has(h.donnees["nom"]):
			s = "!"
		h.montrer_signe(s, dist < 110.0)
		if dist < meilleur:
			meilleur = dist
			proche = h
	_pres_du_ranch = ranch_lieu != null and proche == null and joueur.position.distance_to(ranch_lieu.porte_px()) < 48.0
	_arbre_proche = _chercher_arbre() if proche == null and not _pres_du_ranch else Vector2i(-1, -1)
	_recolte_proche = null
	if proche == null and not _pres_du_ranch and _arbre_proche.x < 0:
		var d_min := 36.0
		for r in recoltes:
			var d: float = r.position.distance_to(joueur.position)
			if d < d_min:
				d_min = d
				_recolte_proche = r
	_porte_proche = {}
	if proche == null and not _pres_du_ranch and _recolte_proche == null:
		for p in _portes:
			if joueur.position.distance_to(p["px"]) < 30.0:
				_porte_proche = p
	if not dialogue.visible:
		hud.indice.text = "" if hud.ouvert() else _indice()


# ------------------------------------------------------------------ Intérieurs

## Les portes qui s'ouvrent : chaque maison, la Halle d'Ambiosse, la capitainerie de Sablerive.
func _lister_portes() -> void:
	const DESERT := {"desert_maison": "maison", "desert_maison2": "maison2", "desert_capitainerie": "caravanserail",
		"elenwe_maison": "maison", "elenwe_maison2": "maison2", "elenwe_grand_arbre": "grand_arbre",
		"khazdur_maison": "maison", "khazdur_maison2": "maison2", "khazdur_hall": "hall_nain",
		"azurea_maison": "maison", "azurea_maison2": "maison2", "azurea_tour": "tour_azur",
		"nordhal_maison": "maison", "nordhal_maison2": "maison2", "nordhal_hall": "hall_nord",
		"houle_maison": "varech", "houle_maison2": "maison2", "houle_halle": "houle", "conclave_salle": "conclave", "breche_tente_cheffe": "tente", "breche_atelier": "atelier", "breche_infirmerie": "infirmerie", "tal_ashir": "donjon", "citernes": "donjon", "racines": "donjon", "mine_est": "donjon", "voutes": "donjon", "caverne_givre": "donjon", "faille_envers": "donjon", "seuil": "donjon", "desert_arene": "arene"}
	for i in ile.batiments.size():
		var b: Array = ile.batiments[i]
		var genre := ""
		var case := Vector2i.ZERO
		var lieu := "maison"
		match b[0]:
			"maison":
				genre = "maison" if i % 2 == 0 else "maison2"
				case = Vector2i(b[1] + 2, b[2] + 5)
			"halle":
				genre = "halle_exiles" if region == "hurlante" else "halle"
				case = Vector2i(b[1] + 3, b[2] + 6)
				lieu = "halle"
			"sprite":
				if not DESERT.has(str(b[3])):
					continue
				genre = DESERT[str(b[3])]
				case = Vector2i(b[1] + int(b[4]) / 2, b[2] + int(b[5]))
				if genre in ["halle", "conclave", "houle", "hall_nord", "hall_nain", "tour_azur", "caravanserail", "grand_arbre"]:
					lieu = "capitainerie"
				elif genre == "tente":
					lieu = "tente"
				elif genre == "atelier":
					lieu = "atelier"
				elif genre == "infirmerie":
					lieu = "infirmerie"
				elif genre == "donjon" or genre == "arene":
					var quel := str(b[3])
					_portes.append({"n": i, "genre": genre, "px": Vector2(case) * ile.T + Vector2(16, 14), "qui": null, "donjon": quel,
						"nom": Donjon.RECITS[quel]["nom"] if Donjon.RECITS.has(quel) else "l'Arène des Mirages"})
					continue
			_:
				continue
		var qui = null
		for h in habitants:
			var l: Array = h.donnees["lieu"]
			if l[0] == lieu and (lieu != "maison" or int(l[1]) == i):
				qui = h
		var nom := "chez %s" % qui.donnees["nom"] if qui != null else "une maison vide"
		if qui != null and qui.donnees["id"] == "aldric":
			genre = "chapelle"
			nom = "la maison des aveux"
		if lieu == "halle":
			nom = "la Halle des Exilés"
		elif lieu == "tente":
			nom = "la tente de Garance"
		elif lieu == "infirmerie":
			nom = "l'infirmerie du Bastion"
		elif lieu == "atelier":
			nom = "l'atelier du Bastion"
			for h in habitants:
				if h.donnees["id"] == "merrick":
					qui = h    # Merrick travaille à l'établi
		elif lieu == "capitainerie":
			nom = {"nefra": "le caravansérail", "elenwe": "le Grand Arbre du conseil", "khazdur": "le Grand Hall de Khazdur", "azurea": "la Tour d'Azur", "nordhal": "le Grand Hall du Guet du Nord", "septmers": "la Maison de la Houle", "conclave": "la Salle du Conclave"}.get(region, "la capitainerie")
		_portes.append({"n": i, "genre": genre, "px": Vector2(case) * ile.T + Vector2(16, 14), "qui": qui, "nom": nom})


func _entrer(p: Dictionary) -> void:
	_arreter_auto()
	if joueur.monture != null:
		joueur.monter(false)     # le chameau attend dehors
		joueur.bonus_vitesse = _vitesse(false)
	_porte_active = p
	_retour = joueur.position
	if p["genre"] == "donjon":
		_donjon = p.get("donjon", "tal_ashir")
		Regles.mana_seuil = ""
		if _donjon == "seuil":
			Regles.mana_seuil = Regles.MANAS.keys()[randi() % Regles.MANAS.size()]
		_entrer_salle(0)
		if Regles.mana_seuil != "":
			hud.dire(Regles.MANAS[Regles.mana_seuil], "lieu")
		return
	dedans = Arene.new() if p["genre"] == "arene" else Interieur.new()
	dedans.sylve = ile.sylve
	dedans.pierre = ile.pierre
	dedans.arcane = ile.arcane
	dedans.nord = ile.nord
	dedans.construire(p["genre"], Vector2(-8000, -8000), ile.desert)
	_piece = Node2D.new()
	var fond := ColorRect.new()
	fond.color = Color("0b0806")
	fond.size = Vector2(3000, 3000)
	fond.position = dedans.origine - Vector2(1300, 1300)
	_piece.add_child(fond)
	var s := Sprite2D.new()
	s.texture = ImageTexture.create_from_image(dedans.image)
	s.centered = false
	s.position = dedans.origine
	_piece.add_child(s)
	add_child(_piece)
	move_child(_piece, entites.get_index())
	joueur.ile = dedans
	joueur.position = dedans.case_px(Vector2i(dedans.porte.x, dedans.lh - 1))
	for c in compagnes:
		c.ile = dedans
		c.position = joueur.position + Vector2(0, 20)
	_trace.clear()
	if p["qui"] != null:
		_hote = Pnj.new()
		_hote.donnees = p["qui"].donnees
		_hote.ile = dedans
		_hote.position = dedans.place_habitant()
		_hote.maison = _hote.position
		_hote.rayon = 1
		entites.add_child(_hote)
		habitants.append(_hote)
		p["qui"].visible = false
	if p["genre"] == "arene":
		_peupler_arene(s)
	_camera(false)
	hud.lieu(p["nom"].substr(0, 1).to_upper() + p["nom"].substr(1))
	Style.jouer("ouvrir", -6.0)


func _sortir() -> void:
	Regles.mana_seuil = ""
	for h in _dresseurs:
		habitants.erase(h)
		h.queue_free()
	_dresseurs.clear()
	for g in gardiens:
		g.queue_free()
	gardiens.clear()
	_grille = null
	_salle = -1
	if _hote != null:
		habitants.erase(_hote)
		_hote.queue_free()
		_hote = null
		_porte_active["qui"].visible = true
	_piece.queue_free()
	dedans = null
	joueur.ile = ile
	joueur.position = _retour + Vector2(0, 8)
	for c in compagnes:
		c.ile = ile
		c.position = joueur.position + Vector2(0, 16)
	_trace.clear()
	_camera(true)
	zone_actuelle = -1
	Style.jouer("fermer", -6.0)


func _camera(dehors: bool) -> void:
	for c in joueur.get_children():
		if c is Camera2D:
			if dehors:
				c.limit_left = 0
				c.limit_top = 0
				c.limit_right = ile.W * Ile.T
				c.limit_bottom = ile.H * Ile.T
			else:
				# Dedans, la pièce reste cadrée : centrée si elle tient à l'écran, sinon bornée à ses murs.
				var vue: Vector2 = get_viewport_rect().size / c.zoom
				var piece := Rect2(dedans.origine - Vector2(0, 8), Vector2(dedans.lw * Ile.T, dedans.lh * Ile.T + 40))
				var marge := (vue - piece.size).max(Vector2.ZERO) / 2.0
				c.limit_left = int(piece.position.x - marge.x)
				c.limit_top = int(piece.position.y - marge.y)
				c.limit_right = int(piece.end.x + marge.x)
				c.limit_bottom = int(piece.end.y + marge.y)
			c.reset_smoothing()


func _vivre_dedans() -> void:
	if _voile_tempete != null:
		_voile(false)    # sous un toit, la tempête ne se voit plus
	if (joueur.position - dedans.origine).y > dedans.lh * ile.T + 2:
		_sortir()
		if _salle < 0 and _porte_active.get("genre", "") == "donjon":
			hud.dire(Donjon.RECITS.get(_donjon, Donjon.RECITS["tal_ashir"])["sortie"], "lieu")
		return
	if _salle >= 0:
		_vivre_salle()
		return
	proche = null
	var meilleur := PORTEE
	for h in habitants:
		var d: float = h.position.distance_to(joueur.position)
		if d < meilleur:
			meilleur = d
			proche = h
	_suivre_compagnes()
	var cle := "coffre_%s_%d" % [region, _porte_active["n"]]
	_pres_coffre = proche == null and dedans.coffre.x >= 0 and not quetes.has(cle) \
		and joueur.position.distance_to(dedans.case_px(dedans.coffre)) < 48.0
	_lecture = []
	if proche == null and not _pres_coffre:
		if _lectures.is_empty():
			_lectures = JSON.parse_string(FileAccess.get_file_as_string("res://donnees/lectures.json"))
		for l in _lectures.get(_porte_active.get("genre", ""), []):
			if joueur.position.distance_to(dedans.case_px(Vector2i(int(l[0]), int(l[1])))) < 52.0:
				_lecture = l
	if not dialogue.visible:
		hud.indice.text = "" if hud.ouvert() else _indice()


## Le coffre du voyageur : chez les Exilés comme chez les Marcheurs, chaque maison garde
## un présent pour qui passe. Une fois par maison.
func _fouiller() -> void:
	if _salle >= 0:
		_fouiller_ruines()
		return
	var n: int = _porte_active["n"]
	quetes["coffre_%s_%d" % [region, n]] = 1
	var pieces := 6 + (n * 7 + region.length()) % 11
	quetes["pieces"] = int(quetes.get("pieces", 0)) + pieces
	var texte := "%d pièces" % pieces
	if n % 2 == 0 and Sac.peut_ajouter(quetes, "potions"):
		quetes["potions"] = int(quetes.get("potions", 0)) + 1
		texte += " et une potion"
	if (n * 3 + region.length()) % 4 == 1:    # une maison sur quatre garde aussi une pièce, presque toujours commune
		var c: Array = Equipement.courantes()
		var p := Equipement.trouver(c[(n * 5 + region.length()) % c.size()], int(aventurier_etat.get("niveau", 1)), false, randf())
		Equipement.ajouter(aventurier_etat, p)
		texte += ", et %s (C : Équipement)" % Equipement.annonce(aventurier_etat, p)
	var peuple := "Marcheurs" if region == "sablerive" else "Exilés"
	hud.dire("Le coffre du voyageur : %s. Les %s y laissent toujours un présent pour qui passe." % [texte, peuple], "piece")
	Style.jouer("ramasser", -4.0)
	sauver()


# ------------------------------------------------------------------ Les tempêtes du Grand Erg

## Dans le Grand Erg, une tempête se lève de temps en temps : le sable cache tout et ralentit la
## marche. L'oasis et les maisons protègent ; la tempête passe au bout d'un moment.
func _meteo(delta: float, z: int) -> void:
	if _tempete == 0.0:
		_tempete = randf_range(70.0, 140.0)
	var abri: bool = z == Ile.Zone.NEFRA
	if _tempete > 0.0:
		_tempete = maxf(0.001, _tempete - delta)
		if _tempete <= 0.001 and not abri:
			_tempete = -randf_range(35.0, 55.0)
			hud.dire("Le vent tourne au nord : une tempête de sable se lève ! Abrite-toi à Néfra.", "lieu")
			Style.jouer("lieu", -4.0)
	else:
		_tempete += delta
		if _tempete >= 0.0:
			_tempete = randf_range(90.0, 160.0)
			hud.dire("La tempête retombe. Le Grand Erg a changé de forme.", "lieu")
	var dans_tempete: bool = _tempete < 0.0 and not abri
	joueur.bonus_vitesse = _vitesse(dans_tempete)
	_voile(dans_tempete)


func _voile(oui: bool, force := 0.62) -> void:
	if _voile_tempete == null:
		_voile_tempete = CanvasLayer.new()
		_voile_tempete.layer = 0
		var r := ColorRect.new()
		r.color = Color(0.93, 0.96, 1.0, 0.0) if ile.nord else Color(0.86, 0.68, 0.42, 0.0)
		r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_voile_tempete.add_child(r)
		var sable := CPUParticles2D.new()
		sable.amount = 260
		sable.lifetime = 1.6
		sable.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		# Les grains volent dans le monde (au zoom 2, mesures de l'écran divisées par deux) : ils ne suivent
		# pas le héros ; seul le bord d'où ils partent se tient à droite de l'écran.
		sable.emission_rect_extents = Vector2(20, 200)
		sable.direction = Vector2(-1, 0.15)
		sable.spread = 8.0
		sable.initial_velocity_min = 350.0
		sable.initial_velocity_max = 550.0
		sable.gravity = Vector2.ZERO
		sable.scale_amount_min = 1.0
		sable.scale_amount_max = 2.5
		sable.color = Color(1.0, 1.0, 1.0, 0.85) if ile.nord else Color(0.95, 0.82, 0.58, 0.7)
		sable.emitting = false
		_sable_tempete = sable
		add_child(_voile_tempete)
		var dessus := CanvasLayer.new()    # au-dessus du voile ocre, mais qui suit la caméra : des grains du monde
		dessus.follow_viewport_enabled = true
		dessus.layer = 0    # sous l'interface (couche 1)
		dessus.add_child(sable)
		add_child(dessus)
	var r: ColorRect = _voile_tempete.get_child(0)
	var cible := force if oui else 0.0
	r.color.a = move_toward(r.color.a, cible, 0.01)
	_sable_tempete.position = joueur.position + Vector2(340, 0)
	_sable_tempete.emitting = r.color.a > 0.2


# ------------------------------------------------------------------ Le chameau

## Vitesse de marche : le lien des Ailés, le chameau, la tempête.
## L'agilité allonge aussi le pas : 1 % par point, 15 % au plus, pour que le chameau (×1,7) reste le vrai gain.
const PAS_AGILITE := 0.01
const PAS_AGILITE_MAX := 0.15
func _vitesse(tempete: bool) -> float:
	var v := 1.2 if lien() == "Ailés" else 1.0
	v *= 1.0 + minf(PAS_AGILITE_MAX, int(aventurier_etat.get("attributs", {}).get("agilite", 0)) * PAS_AGILITE)
	if _the_reste > 0.0 and ile.desert:
		v *= 1.25    # le thé de Fadil : le pas porte mieux dans le sable
	if joueur.monture != null:
		v *= 1.7
		# Dans l'herbe des Steppes, Dune allonge le pas : elle galope enfin.
		if ile.steppe:
			v *= 1.2
	return v * (0.6 if tempete else 1.0)


## Le thé de Fadil : un quart de vie rendu à chacun, et trois minutes de pas allongé dans le désert.
const THE_SECONDES := 180.0
var _the_reste := 0.0


func _boire(cle: String) -> void:
	if cle == "sac_onguent":
		_appliquer_onguent()
		return
	if cle != "sac_the":
		return
	for e in equipe:
		if e.has("pv") and fiches_creatures.has(e["id"]):
			var c := Regles.creature(fiches_creatures[e["id"]], int(e["niveau"]), int(e["pv"]), int(e.get("rarete", 0)))
			e["pv"] = int(e["pv"]) + int(c["pv_max"] * 0.25)
			if int(e["pv"]) >= int(c["pv_max"]):
				e.erase("pv")
	_the_reste = THE_SECONDES
	joueur.bonus_vitesse = _vitesse(false)
	hud.dire("Le thé de Fadil, sucré et salé à la fois. L'équipe reprend un peu de forces ; dans le sable, ton pas s'allonge." if ile.desert
		else "Le thé de Fadil, sucré et salé à la fois. L'équipe reprend un peu de forces. (Son effet sur le pas ne vaut que dans le désert.)", "potion")
	sauver()


func _vivre_the(delta: float) -> void:
	if _the_reste <= 0.0:
		return
	_the_reste -= delta
	if _the_reste <= 0.0:
		_the_reste = 0.0
		joueur.bonus_vitesse = _vitesse(false)
		hud.dire("L'effet du thé se dissipe. Le sable retrouve son poids.", "lieu")


func _basculer_monture() -> void:
	if int(quetes.get("monture", 0)) < 1:
		hud.dire("Tu n'as pas encore de monture. Hamid, à Néfra, en a peut-être une pour toi.", "lieu")
		return
	if dedans != null or region == "hurlante":
		hud.dire("Pas de chameau ici." if dedans == null else "On ne fait pas entrer un chameau dans une maison.", "lieu")
		return
	joueur.monter(joueur.monture == null)
	joueur.bonus_vitesse = _vitesse(false)
	Style.jouer("ouvrir" if joueur.monture != null else "fermer", -6.0)
	hud.dire("Tu montes sur Dune." if joueur.monture != null else "Tu descends de Dune, qui s'agenouille en soupirant.", "lieu")


# ------------------------------------------------------------------ Khamsin, le dragon des sables

## Aux Rocs (et parfois dans l'erg), l'ombre immense de Khamsin passe sur le sable : on ne le voit
## jamais en entier, seulement son ombre, très haut. Un paria qui n'obéit plus à la matriarche.
func _guetter_khamsin(delta: float, z: int) -> void:
	var guet: bool = region == "sablerive" and (z == Ile.Zone.DUNES or (ile.lieux.has("relais") \
			and joueur.position.distance_to(ile.lieu("relais", 0, 0)) < 14.0 * ile.T))
	if z != Ile.Zone.ROCS_KHAMSIN and z != Ile.Zone.GRAND_ERG and not guet:
		return
	if dedans != null:
		return
	if _khamsin <= 0.0:
		_khamsin = randf_range(18.0, 40.0) if z == Ile.Zone.ROCS_KHAMSIN else randf_range(90.0, 170.0)
		return
	_khamsin -= delta
	if _khamsin <= 0.0 and combat == null and not dialogue.visible:
		_ombre_khamsin()
		_khamsin = randf_range(100.0, 160.0) if guet else randf_range(40.0, 80.0)


func _ombre_khamsin() -> void:
	var ombre := Polygon2D.new()
	# Une silhouette de dragon vue d'en dessous : corps, longue queue, deux grandes ailes.
	var pts := PackedVector2Array([Vector2(70, 0), Vector2(52, -5), Vector2(30, -7)])
	# L'aile gauche : rejetée en arrière, le bord de fuite festonné comme une voile déchirée.
	for p in [Vector2(20, -20), Vector2(4, -52), Vector2(-14, -78), Vector2(-22, -70), Vector2(-26, -56),
			Vector2(-34, -58), Vector2(-36, -44), Vector2(-44, -44), Vector2(-40, -26), Vector2(-24, -9)]:
		pts.append(p)
	for p in [Vector2(-60, -4), Vector2(-96, 2), Vector2(-112, 10), Vector2(-96, 6), Vector2(-60, 5)]:
		pts.append(p)
	for p in [Vector2(-24, 9), Vector2(-40, 26), Vector2(-44, 44), Vector2(-36, 44), Vector2(-34, 58),
			Vector2(-26, 56), Vector2(-22, 70), Vector2(-14, 78), Vector2(4, 52), Vector2(20, 20)]:
		pts.append(p)
	pts.append(Vector2(30, 7))
	pts.append(Vector2(52, 5))
	ombre.polygon = pts
	ombre.color = Color(0.05, 0.03, 0.02, 0.0)
	ombre.scale = Vector2(2.6, 2.6)
	ombre.z_index = 50
	var depart: Vector2 = joueur.position + Vector2(-700, randf_range(-140, 140))
	ombre.position = depart
	entites.add_child(ombre)
	var tw := create_tween()
	tw.tween_property(ombre, "color:a", 0.32, 0.6)
	tw.parallel().tween_property(ombre, "position", depart + Vector2(1500, randf_range(-90, 90)), 4.2)
	tw.parallel().tween_property(ombre, "scale", Vector2(3.1, 2.4), 2.1).set_trans(Tween.TRANS_SINE)
	tw.tween_property(ombre, "color:a", 0.0, 0.4)
	tw.tween_callback(ombre.queue_free)
	Style.jouer("lieu", -2.0)
	quetes["ombres_khamsin"] = int(quetes.get("ombres_khamsin", 0)) + 1    # le compte du guetteur du relais
	if not quetes.has("khamsin_vu"):
		quetes["khamsin_vu"] = 1
		hud.dire("Une ombre immense glisse sur le sable, sans un nuage dans le ciel. Khamsin.", "dragon")
	else:
		hud.dire("L'ombre de Khamsin repasse, très haut.", "dragon")
	sauver()


# ------------------------------------------------------------------ L'Arène des Mirages

## Les dresseurs prennent place sur la piste ; les braseros respirent.
func _peupler_arene(fond_piece: Sprite2D) -> void:
	for f in _arene_pnj:
		var h = Pnj.new()
		h.donnees = f
		h.ile = dedans
		h.position = dedans.case_px(Vector2i(int(f["lieu"][1]), int(f["lieu"][2])))
		h.maison = h.position
		h.rayon = 1
		entites.add_child(h)
		habitants.append(h)
		_dresseurs.append(h)
	for p in dedans.feux():
		var halo := Sprite2D.new()
		halo.texture = _halo()
		halo.position = p
		halo.scale = Vector2.ONE * 2.5
		halo.modulate = Color(1.0, 0.6, 0.25, 0.4)
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		halo.material = mat
		fond_piece.get_parent().add_child(halo)
		var tw := halo.create_tween().set_loops()
		tw.tween_property(halo, "modulate:a", 0.22, randf_range(0.5, 0.8))
		tw.tween_property(halo, "modulate:a", 0.4, randf_range(0.5, 0.8))
	hud.dire("La foule gronde en te voyant entrer. Quelqu'un crie ton nom ; quelqu'un d'autre parie contre toi.", "lieu")


## Une épreuve : le dresseur envoie ses créatures une à une, selon la règle de son épreuve.
func _epreuve(n: int) -> void:
	if equipe.is_empty():
		hud.dire("Il te faut au moins une créature : dans l'arène, ce sont elles qui se battent.", "quete")
		return
	var e: Dictionary = Arene.EPREUVES[n - 1]
	var premier = Creature.new()
	premier.fiche = fiches_creatures[e["equipe"][0][0]]
	premier.niveau = int(e["equipe"][0][1])
	_arreter_auto()
	combat = Combat.new()
	combat.epreuve = {"dresseur": e["dresseur"], "suite": e["equipe"].slice(1), "regles": e["regles"]}
	Style.musique("combat")
	hud.visible = false
	add_child(combat)
	combat.fini.connect(_fin_epreuve.bind(n, premier))
	combat.commencer(self, premier)


## Un duel d'aventuriers (scripts/duels.gd) : les créatures d'abord, puis les deux héros face à face.
func _duel(n: int) -> void:
	var r := Duels.rival(n)
	var niv := int(aventurier_etat["niveau"])
	var refus := Duels.refus(r, quetes, niv, equipe.size())
	if refus != "":
		hud.dire(refus, "quete")
		return
	var liste := Duels.equipe(r, niv, region != "sablerive")
	var premier = Creature.new()
	premier.fiche = fiches_creatures[liste[0][0]]
	premier.niveau = int(liste[0][1])
	_arreter_auto()
	combat = Combat.new()
	combat.epreuve = {"dresseur": r["nom"], "suite": liste.slice(1), "rival": Duels.heros_rival(r, niv),
		"regles": {"texte": "Mes créatures contre les tiennes. Puis toi contre moi. Le vaincu se relève, le vainqueur paie le soin."}}
	Style.musique("combat")
	hud.visible = false
	add_child(combat)
	combat.fini.connect(_fin_duel.bind(n, premier, niv))
	combat.commencer(self, premier)


func _fin_duel(resultat: String, n: int, premier, niv: int) -> void:
	var r := Duels.rival(n)
	var niv_r := Duels.niveau(r, niv)
	# Qui reste debout de chaque côté, lu avant que le combat ne s'efface.
	var miennes: int = combat.equipe.filter(func(c): return c["pv"] > 0).size()
	var pv_max: int = combat.heros["pv_max"]
	var siennes: int = 0 if combat._rival_entre else combat.epreuve["suite"].size() + (1 if combat.ennemi["pv"] > 0 else 0)
	combat = null
	hud.visible = true
	_repit = 2.5
	premier.free()
	Style.musique(_piste_zone(zone_actuelle))
	if resultat == "fuite":
		hud.dire("%s hausse les épaules : « Une autre fois, alors. »" % r["nom"], "quete")
		return
	quetes["duel_niv_" + r["id"]] = niv    # un rival ne se rejoue qu'une fois par niveau du héros
	quetes["rivalite_" + r["id"]] = int(quetes.get("rivalite_" + r["id"], 0)) + 1
	var jour := Time.get_date_string_from_system()
	if resultat == "victoire":
		quetes["potions"] = maxi(0, int(quetes.get("potions", 0)) - 1)
		quetes["duels_gagnes"] = int(quetes.get("duels_gagnes", 0)) + 1
		quetes["duel_gagne_" + r["id"]] = int(quetes.get("duel_gagne_" + r["id"], 0)) + 1
		var texte := "Tu tends une potion à %s et l'aides à se relever." % r["nom"]
		if str(quetes.get("duel_jour_" + r["id"], "")) != jour:
			quetes["duel_jour_" + r["id"]] = jour
			var gain := Duels.prime(niv_r, miennes)
			quetes["pieces"] = int(quetes.get("pieces", 0)) + gain
			texte += " Prime du duel : %d pièces (%d créature%s encore debout)." % [gain, miennes, "s" if miennes > 1 else ""]
		else:
			texte += " Pas de seconde prime aujourd'hui : l'honneur suffit."
		Style.jouer("quete", -2.0)
		hud.dire(texte, "piece")
	else:
		# Le rival relève le vaincu avec une potion, puis prend son dû.
		aventurier_etat["pv"] = mini(pv_max, maxi(int(aventurier_etat.get("pv", 1)), 1) + 25)
		quetes["duel_perdu_" + r["id"]] = int(quetes.get("duel_perdu_" + r["id"], 0)) + 1
		var du := mini(int(quetes.get("pieces", 0)), Duels.prime(niv, siennes))
		quetes["pieces"] = int(quetes.get("pieces", 0)) - du
		hud.dire("%s te tend une potion et le bras : « Debout. Tu reviendras plus fort. » Tu lui remets %d pièces." % [r["nom"], du], "potion")
	if region == "sablerive" and int(quetes["rivalite_" + r["id"]]) == 1:    # après le premier duel, il reprend la route
		await get_tree().create_timer(4.0).timeout
		hud.dire("%s ramasse son sac : « %s »" % [r["nom"], r["adieu"]], "quete")
	sauver()


func _fin_epreuve(resultat: String, n: int, premier) -> void:
	combat = null
	hud.visible = true
	_repit = 2.5
	premier.free()
	Style.musique(_piste_zone(zone_actuelle))
	var e: Dictionary = Arene.EPREUVES[n - 1]
	if resultat == "victoire":
		var premiere := not quetes.has("arene_%d" % n)
		quetes["arene_%d" % n] = 1
		var gain: int = int(e["gain"]) if premiere else int(e["gain"]) / 4
		quetes["pieces"] = int(quetes.get("pieces", 0)) + gain
		if premiere:
			var compte := "gardiens_gagnes" if n > 18 else "houles_gagnees" if n > 15 else "nords_gagnes" if n > 12 else "fils_gagnes" if n > 9 else ("enclumes_gagnees" if n > 6 else ("courses_gagnees" if n > 3 else "arenes_gagnees"))
			quetes[compte] = int(quetes.get(compte, 0)) + 1
		Style.jouer("quete", -2.0)
		# La Ligue : pas de feu du dais entre deux Gardiens, mais le temps de sortir ses potions.
		# Le suivant attend que l'on reparle à Hesper.
		if n >= 19 and n < 23 and int(quetes.get("ligue", 0)) == 1:
			quetes["ligue_suivant"] = n + 1
			hud.dire("%s s'incline. Soigne-toi avec tes potions (C, onglet Équipe), puis parle à Hesper : %s attend." % [e["dresseur"], Arene.EPREUVES[n]["dresseur"]], "quete")
			sauver()
			return
		if n == 3 and premiere:
			quetes["sceaux"] = int(quetes.get("sceaux", 0)) + 1
			quetes["sceau_marcheurs"] = 1
			quetes["sceau"] = 2
			Equipement.ajouter(aventurier_etat, "medaille")
			await _cinematique_sceau()
			hud.dire("Sceau des Marcheurs ! Niveau max. des créatures : %d. +%d pièces, une médaille."
				% [Regles.niveau_max(int(quetes["sceaux"])), gain], "quete")
		elif n == 6 and premiere:
			quetes["sceaux"] = int(quetes.get("sceaux", 0)) + 1
			quetes["sceau_vents"] = 1
			quetes["vents"] = 2
			await _cinematique_sceau(["Aëla s'incline, les deux genoux avant pliés dans l'herbe.",
				"« Le clan des Vents court avec toi, %s. »" % donnees["nom"],
				"Elle noue à ton poignet une tresse de crins des sept robes :\nle Sceau des Vents."])
			hud.dire("Sceau des Vents ! Niveau max. des créatures : %d. +%d pièces."
				% [Regles.niveau_max(int(quetes["sceaux"])), gain], "quete")
		elif n == 9 and premiere:
			quetes["sceaux"] = int(quetes.get("sceaux", 0)) + 1
			quetes["sceau_enclume"] = 1
			quetes["epreuve_enclume"] = 2
			await _cinematique_sceau(["Haldora pose son marteau sur l'enclume, et toute la place se tait.",
				"« La montagne te connaît, maintenant, %s. »" % donnees["nom"],
				"Elle frappe un anneau d'argent-de-roche, encore chaud, et le referme sur ton doigt :\nle Sceau de l'Enclume."])
			hud.dire("Sceau de l'Enclume ! Niveau max. des créatures : %d. +%d pièces."
				% [Regles.niveau_max(int(quetes["sceaux"])), gain], "quete")
		elif n == 12 and premiere:
			quetes["sceaux"] = int(quetes.get("sceaux", 0)) + 1
			quetes["sceau_fil"] = 1
			quetes["epreuve_fil"] = 2
			await _cinematique_sceau(["Corisande referme son grimoire. Sur la place, les cristaux s'allument un à un.",
				"« Le Fil t'a écouté, %s. C'est plus rare qu'on ne croit. »" % donnees["nom"],
				"Elle trace une rune dans l'air ; elle descend, bleue, et se pose sur ta main :\nle Sceau de la Tour."])
			hud.dire("Sceau de la Tour ! Niveau max. des créatures : %d. +%d pièces."
				% [Regles.niveau_max(int(quetes["sceaux"])), gain], "quete")
		elif n == 15 and premiere:
			quetes["sceaux"] = int(quetes.get("sceaux", 0)) + 1
			quetes["sceau_nord"] = 1
			quetes["epreuve_nord"] = 2
			await _cinematique_sceau(["Hrolf plante sa hache dans la neige, près du grand feu. Tout le village se lève.",
				"« Le Guet du Nord se battra à tes côtés, %s, le jour où il le faudra. »" % donnees["nom"],
				"Il te passe au cou un croc de Cornebise, lié d'un lacet de cuir :\nle Sceau du Nord."])
			hud.dire("Sceau du Nord ! Niveau max. des créatures : %d. +%d pièces."
				% [Regles.niveau_max(int(quetes["sceaux"])), gain], "quete")
		elif n == 18 and premiere:
			quetes["sceaux"] = int(quetes.get("sceaux", 0)) + 1
			quetes["sceau_houle"] = 1
			quetes["epreuve_houle"] = 2
			await _cinematique_sceau(["Nolwenn se lève. Dans la Maison de la Houle, personne ne parle ; dehors, on entend la mer.",
				"« Les Gens de la Houle te doivent une marée, %s. Nous payons toujours nos dettes. »" % donnees["nom"],
				"Elle détache de son cou un coquillage nacré, percé d'un trou, et le pose dans ta main :\nle Sceau de la Houle."])
			hud.dire("Sceau de la Houle ! Niveau max. des créatures : %d. +%d pièces."
				% [Regles.niveau_max(int(quetes["sceaux"])), gain], "quete")
		elif n == 23:
			quetes["ligue"] = 0
			quetes["ligue_suivant"] = 0
			if premiere:
				quetes["acte1"] = 1
				quetes["vers_marches"] = 1
				await _cinematique(ScenesOvox.acte1(donnees), "aventure")
				hud.dire("Fin du premier acte. Les marches de la Brèche t'attendent, au nord-est de l'Illgarde. +%d pièces." % gain, "quete")
			else:
				hud.dire("Les Gardiens s'inclinent de nouveau. Le feu du dais monte, blanc. +%d pièces." % gain, "piece")
		elif n > 18:
			hud.dire("%s s'incline devant le feu du dais. +%d pièces." % [e["dresseur"], gain], "piece")
		elif n > 15:
			hud.dire("Les marins tapent du pied sur le plancher : %s s'incline. +%d pièces." % [e["dresseur"], gain], "piece")
		elif n > 12:
			hud.dire("Les Guerriers frappent leurs boucliers : %s s'incline. +%d pièces." % [e["dresseur"], gain], "piece")
		elif n > 9:
			hud.dire("Les arcanistes applaudissent du bout des doigts : %s s'incline. +%d pièces." % [e["dresseur"], gain], "piece")
		elif n > 6:
			hud.dire("Les Nains frappent leurs chopes sur les tables : %s s'incline. +%d pièces." % [e["dresseur"], gain], "piece")
		elif n > 3:
			hud.dire("Le clan martèle le sol : %s s'incline. +%d pièces." % [e["dresseur"], gain], "piece")
		else:
			hud.dire("La foule se lève : %s est vaincu%s. +%d pièces." % [e["dresseur"], "e" if e.get("f", false) or e["dresseur"] == "Samira" else "", gain], "piece")
	elif n > 18:
		quetes["ligue"] = 0
		quetes["ligue_suivant"] = 0
		hud.dire("Hesper relève tes créatures au feu du dais. La Ligue reprendra depuis Sarkan, quand tu voudras.", "potion")
	elif n > 15:
		hud.dire("Annaig relève tes créatures d'un bouillon d'algue. %s t'attend quand tu voudras." % e["dresseur"], "potion")
	elif n > 12:
		hud.dire("Ylva relève tes créatures près du grand feu. %s t'attend quand tu voudras." % e["dresseur"], "potion")
	elif n > 9:
		hud.dire("Mirelle relève tes créatures d'une goutte d'élixir. %s t'attend quand tu voudras." % e["dresseur"], "potion")
	elif n > 6:
		hud.dire("Hilde relève tes créatures près du brasero. %s t'attend quand tu voudras." % e["dresseur"], "potion")
	elif n > 3:
		hud.dire("Ysmé relève tes créatures avec de l'eau du gué. %s t'attend quand tu voudras." % e["dresseur"], "potion")
	else:
		hud.dire("Les soigneurs de l'arène relèvent tes créatures. %s t'attend quand tu voudras." % e["dresseur"], "potion")
	_soigner_tous("")
	sauver()


## Le sceau remis devant la foule : un court moment, en mots.
func _cinematique_sceau(lignes: Array = []) -> void:
	var voile := ColorRect.new()
	voile.color = Color(0, 0, 0, 0)
	voile.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var couche := CanvasLayer.new()
	couche.layer = 6
	add_child(couche)
	couche.add_child(voile)
	var t := Label.new()
	t.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.add_theme_font_size_override("font_size", 26)
	t.add_theme_color_override("font_color", Color("f0d9a0"))
	t.modulate.a = 0.0
	couche.add_child(t)
	var tw := create_tween()
	tw.tween_property(voile, "color:a", 0.85, 0.6)
	await tw.finished
	if lignes.is_empty():
		lignes = ["Zahir pose un genou dans le sable.",
			"« Les Marcheurs du désert te reconnaissent, %s. »" % donnees["nom"],
			"Il te remet un disque de bronze frappé du soleil des caravanes :\nle Sceau des Marcheurs."]
	for ligne in lignes:
		t.text = ligne
		var a := create_tween()
		a.tween_property(t, "modulate:a", 1.0, 0.5)
		a.tween_interval(1.8)
		a.tween_property(t, "modulate:a", 0.0, 0.4)
		await a.finished
	var f := create_tween()
	f.tween_property(voile, "color:a", 0.0, 0.5)
	await f.finished
	couche.queue_free()


# ------------------------------------------------------------------ Les Ruines de Tal-Ashir

## Une salle du donjon : la pièce, ses flambeaux, sa grille et ses gardiens. On entre par le bas.
func _entrer_salle(num: int) -> void:
	for g in gardiens:
		g.queue_free()
	gardiens.clear()
	if _piece != null and is_instance_valid(_piece):
		_piece.queue_free()
	_salle = num
	dedans = Donjon.new()
	dedans.construire_salle(num, Vector2(-8000, -8000), _donjon)
	var def: Dictionary = Donjon.salles(_donjon)[num]
	_piece = Node2D.new()
	var fond := ColorRect.new()
	fond.color = Color("070504")
	fond.size = Vector2(3000, 3000)
	fond.position = dedans.origine - Vector2(1300, 1300)
	_piece.add_child(fond)
	var s := Sprite2D.new()
	s.texture = ImageTexture.create_from_image(dedans.image)
	s.centered = false
	s.position = dedans.origine
	_piece.add_child(s)
	# Les flambeaux respirent ; la fissure du cœur pulse, violette.
	var lueurs: Array = []
	for t in dedans.torches:
		lueurs.append([t, Color(1.0, 0.6, 0.25, 0.35), 2.2])
	if dedans.fissure != Vector2.ZERO:
		lueurs.append([dedans.fissure, Color(0.65, 0.3, 1.0, 0.45), 6.0])
	for l in lueurs:
		var halo := Sprite2D.new()
		halo.texture = _halo()
		halo.position = l[0]
		halo.scale = Vector2.ONE * float(l[2])
		halo.modulate = l[1]
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		halo.material = mat
		_piece.add_child(halo)
		var tw := halo.create_tween().set_loops()
		tw.tween_property(halo, "modulate:a", float(l[1].a) * 0.55, randf_range(0.5, 0.9))
		tw.tween_property(halo, "modulate:a", float(l[1].a), randf_range(0.5, 0.9))
	_grille = null
	if dedans.haut.x >= 0:
		_grille = Sprite2D.new()
		_grille.texture = ImageTexture.create_from_image(dedans.grille())
		_grille.centered = false
		_grille.position = dedans.grille_px()
		_piece.add_child(_grille)
	add_child(_piece)
	move_child(_piece, entites.get_index())
	joueur.ile = dedans
	joueur.position = dedans.case_px(Vector2i(dedans.porte.x, dedans.lh - 1))
	for c in compagnes:
		c.ile = dedans
		c.position = joueur.position + Vector2(0, 20)
	_trace.clear()
	for g in def["gardiens"]:
		var c = Creature.new()
		c.fiche = fiches_creatures[g[0]]
		c.ile = dedans
		c.niveau = int(g[1])
		c.position = dedans.case_px(Vector2i(g[2], g[3]))
		c.gite = c.position
		entites.add_child(c)
		gardiens.append(c)
	_camera(false)
	_repit = 1.5
	hud.lieu(def["nom"])
	hud.dire(def["texte"], "lieu")
	Style.musique("dunes")
	Style.jouer("ouvrir", -6.0)


var _halo_tex: ImageTexture
func _halo() -> ImageTexture:
	if _halo_tex == null:
		var img := Image.create(32, 32, false, Image.FORMAT_RGBA8)
		for y in 32:
			for x in 32:
				var d := Vector2(x - 15.5, y - 15.5).length() / 16.0
				img.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - d, 0.0, 1.0) ** 2))
		_halo_tex = ImageTexture.create_from_image(img)
	return _halo_tex


func _vivre_salle() -> void:
	_suivre_compagnes()
	proche = null
	for g in gardiens:
		var dist: float = g.position.distance_to(joueur.position)
		g.montrer_nom(dist < 120.0)
		if not quetes.has("vu_" + g.fiche["id"]):
			quetes["vu_" + g.fiche["id"]] = 1
			quetes["especes_vues"] = int(quetes.get("especes_vues", 0)) + 1
			hud.dire("Nouvelle créature : %s" % g.fiche["nom"], "journal")
		if _repit <= 0.0 and dist < 22.0 and not dialogue.visible and not hud.ouvert():
			_rencontre(g)
			return
	if gardiens.is_empty() and dedans.haut.x >= 0 and joueur.position.distance_to(dedans.seuil_haut()) < 22.0:
		_entrer_salle(_salle + 1)
		return
	_pres_coffre = dedans.coffre.x >= 0 and not quetes.has("%s_coffre_%d" % [_donjon, _salle]) \
		and joueur.position.distance_to(dedans.case_px(dedans.coffre)) < 48.0
	# Une salle peut porter un objet à lire (la frise du Seuil) : on l'examine comme dans une maison.
	var def_salle: Dictionary = Donjon.salles(_donjon)[_salle]
	_lecture = []
	if def_salle.has("lire") and gardiens.is_empty():
		var l: Array = def_salle["lire"]
		if joueur.position.distance_to(dedans.case_px(Vector2i(int(l[0]), int(l[1])))) < 56.0:
			_lecture = l
	if not dialogue.visible:
		hud.indice.text = "" if hud.ouvert() else _indice()


## Un gardien tombe : il retourne au sable. Le dernier lève la grille ; le Gardien ensablé
## laisse le trésor du cœur.
func _gardien_tombe(fiche: Dictionary) -> void:
	hud.dire(Donjon.RECITS[_donjon]["tombe"] % fiche["nom"], "lieu")
	if not gardiens.is_empty():
		return
	if fiche.get("boss", false):
		_boss_vaincu()
	if _grille != null:
		var tw := create_tween()
		tw.tween_property(_grille, "position:y", _grille.position.y - 70.0, 1.2).set_trans(Tween.TRANS_SINE)
		tw.parallel().tween_property(_grille, "modulate:a", 0.0, 1.2)
		Style.jouer("ouvrir", -2.0)
		hud.dire("Un grincement de fer : la grille du fond se lève.", "lieu")


func _boss_vaincu() -> void:
	var fois := int(quetes.get(_donjon + "_boss", 0))
	quetes[_donjon + "_boss"] = fois + 1
	if _donjon == "seuil" and Regles.mana_seuil != "" and not quetes.has("seuil_mana_" + Regles.mana_seuil):
		# Mana sauvage : chaque effet sous lequel le cœur du Seuil est tombé compte une fois.
		quetes["seuil_mana_" + Regles.mana_seuil] = 1
		quetes["seuil_manas"] = int(quetes.get("seuil_manas", 0)) + 1
	var pieces := 60 if fois == 0 else 30
	quetes["pieces"] = int(quetes.get("pieces", 0)) + pieces
	var butin := ""
	if fois == 0:
		butin = Donjon.RECITS[_donjon]["butin"]
	elif randf() < 0.35:
		var c: Array = Equipement.courantes()    # un donjon revisité : une pièce à ta mesure, jusqu'à l'épique
		butin = Equipement.trouver(c[randi() % c.size()], int(aventurier_etat.get("niveau", 1)), true, randf())
	if butin != "":
		Equipement.ajouter(aventurier_etat, butin)
	Style.jouer("quete", -2.0)
	var texte: String = Donjon.RECITS[_donjon]["boss"] % pieces
	if butin != "":
		texte += ", %s (C : Équipement)" % Equipement.annonce(aventurier_etat, butin)
	hud.dire(texte, "piece")
	var suite: String = Donjon.RECITS[_donjon].get("suite", "")
	if fois == 0 and suite != "":
		await get_tree().create_timer(3.5).timeout
		hud.dire(suite, "lieu")


## Les coffres des ruines : un trésor la première fois, puis plus rien (on les a vidés).
func _fouiller_ruines() -> void:
	quetes["%s_coffre_%d" % [_donjon, _salle]] = 1
	var id: String = Donjon.tresors(_donjon).get(_salle, "")
	var pieces := 20 + _salle * 5
	quetes["pieces"] = int(quetes.get("pieces", 0)) + pieces
	var texte := "%d pièces anciennes" % pieces
	if id != "":
		Equipement.ajouter(aventurier_etat, id)
		texte += " et %s" % Equipement.piece(id)[0]
	if randf() < 0.3:    # parfois, une pièce oubliée dans le coffre, jusqu'à l'épique
		var c: Array = Equipement.courantes()
		var p := Equipement.trouver(c[randi() % c.size()], int(aventurier_etat.get("niveau", 1)), true, randf())
		Equipement.ajouter(aventurier_etat, p)
		texte += ", %s" % Equipement.annonce(aventurier_etat, p)
	var rare := _tirer_butin(Rarete.BONUS_COFFRE, true)    # les coffres des donjons tirent bien mieux que la nature
	if rare != "":
		texte += ", et %s" % rare
	hud.dire(Donjon.RECITS[_donjon]["coffre"] % texte, "piece")
	Style.jouer("ramasser", -4.0)
	sauver()


# ------------------------------------------------------------------ Métiers de récolte

## Plantes et filons de la région, posés là où leur terrain le permet (toujours les mêmes cases).
func _poser_recoltes() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	for def in Metiers.RESSOURCES:
		if not Ile.Zone.has(def[3]):
			continue
		var z: int = Ile.Zone[def[3]]
		var sol_voulu: int = Ile.Sol[def[4]]
		var cases: Array = []
		for y in range(1, ile.H - 1):
			for x in range(1, ile.W - 1):
				var i: int = ile.idx(x, y)
				if ile.zone[i] != z or ile.sol[i] != sol_voulu or ile.deco[i] != Ile.Deco.RIEN or ile.pied[i] != 0:
					continue
				if def[8] != "" and not _voisin(x, y, def[8]):
					continue
				if ile.lieux.has("puits_sec") and Vector2(Vector2i(x, y) - ile.lieux["puits_sec"]).length() < 7.0:
					continue    # la margelle du vieux puits et ses éboulis restent dégagés
				cases.append(Vector2i(x, y))
		var poses: Array = []
		var essais := 0
		while poses.size() < int(def[6]) and essais < 400 and not cases.is_empty():
			essais += 1
			var c: Vector2i = cases[rng.randi_range(0, cases.size() - 1)]
			var loin := true
			for p in poses:
				if (p - c).length() < 5.0:
					loin = false
			if not loin:
				continue
			poses.append(c)
			var r = Recolte.new()
			r.def = def
			r.position = Vector2(c) * ile.T + Vector2(16, 26)
			entites.add_child(r)
			recoltes.append(r)


func _voisin(x: int, y: int, quoi: String) -> bool:
	# Le pied d'une falaise est infranchissable : on cherche la roche jusqu'à deux cases.
	for d in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
			Vector2i(2, 0), Vector2i(-2, 0), Vector2i(0, 2), Vector2i(0, -2)]:
		if not ile.dans(x + d.x, y + d.y):
			continue
		var s: int = ile.sol[ile.idx(x + d.x, y + d.y)]
		if quoi == "eau" and (s == Ile.Sol.EAU or s == Ile.Sol.EAU_PROFONDE):
			return true
		if quoi == "roche" and s == Ile.Sol.ROCHE:
			return true
	return false


func _indice_recolte(r) -> String:
	var metier: String = r.def[2]
	var geste := "cueillir" if metier == "herbo" else "piocher"
	if not r.pret():
		return "%s : déjà récolté ici. Ça repousse." % r.def[1]
	var rg := Metiers.rang(quetes, metier)
	if rg == 0:
		return "%s : il te faut une %s. %s te l'apprendra." % [r.def[1], Metiers.OUTILS[metier], Metiers.MAITRES[metier].split(",")[0]]
	if rg < int(r.def[7]):
		return "%s : seul un %s du %s sait l'extraire." % [r.def[1], Metiers.RANGS[int(r.def[7])], Metiers.METIERS[metier].to_lower()]
	return Touches.texte("{parler} : %s — %s") % [geste, r.def[1]]


func _recolter(r) -> void:
	var metier: String = r.def[2]
	if not r.pret() or Metiers.rang(quetes, metier) < int(r.def[7]):
		Style.jouer("rate", -8.0)
		return
	var cle: String = "sac_" + r.def[0]
	if not Sac.peut_ajouter(quetes, cle):
		hud.dire("Ton sac est plein. Dépose tes récoltes au coffre de ton ranch.", "sac")
		Style.jouer("rate", -8.0)
		return
	_coupe = 0.8
	var vers: Vector2 = r.position - joueur.position
	joueur.perso.direction = (3 if vers.x > 0 else 1) if absf(vers.x) > absf(vers.y) else (2 if vers.y > 0 else 0)
	for k in (3 if metier == "minage" else 1):
		var tw := create_tween()
		tw.tween_property(joueur.perso, "position", vers.normalized() * 4.0, 0.08)
		tw.tween_property(joueur.perso, "position", Vector2.ZERO, 0.12)
		Style.jouer("coup" if metier == "minage" else "ramasser", -9.0)
		await tw.finished
	r.pret_a = Time.get_ticks_msec() / 1000.0 + Metiers.REPOUSSE
	var n := 0
	for k in Metiers.quantite(quetes, metier, randf()):
		if Sac.peut_ajouter(quetes, cle):
			quetes[cle] = int(quetes.get(cle, 0)) + 1
			n += 1
	var compte := "plantes_cueillies" if metier == "herbo" else "filons_pioches"
	quetes[compte] = int(quetes.get(compte, 0)) + 1
	hud.dire("%s × %d" % [r.def[1], n], r.def[0])
	# La mer du conte de Fadil : le fer des Dents Rouges garde parfois un coquillage, que Dagna collectionne.
	if r.def[0] == "fer" and region == "sablerive" and int(quetes.get("coquilles", 0)) == 1 \
			and int(quetes.get("coquillages", 0)) < 5 and randf() < 0.35:
		quetes["coquillages"] = int(quetes.get("coquillages", 0)) + 1
		hud.dire("Dans le fer, un coquillage fossile, roulé comme une oreille (%d/5)." % quetes["coquillages"], "journal")
		Style.jouer("quete", -8.0)
	if r.def[0] == "eclat_envers":
		_brulure_envers()
	var nouveau := Metiers.pratiquer(quetes, metier)
	if nouveau > 0:
		hud.dire("Te voilà %s en %s !" % [Metiers.RANGS[nouveau], Metiers.METIERS[metier].to_lower()], "quete")
		Style.jouer("quete", -4.0)


## Le danger de l'éclat de l'Envers : il brûle qui le touche, et l'équipe le sent (−15 % de vie).
func _brulure_envers() -> void:
	for e in equipe:
		var c := Regles.creature(fiches_creatures[e["id"]], int(e["niveau"]), int(e.get("pv", -1)), int(e.get("rarete", 0)))
		e["pv"] = maxi(1, int(c["pv"]) - int(c["pv_max"] * 0.15))
	hud.dire("L'éclat te brûle les doigts. Tes créatures frissonnent : chacune perd un peu de sa vie.", "quete")
	Style.jouer("rate", -6.0)


# ------------------------------------------------------------------ La marque de la Brèche

const MARQUE_DUREE := 7 * 86400   # une semaine


## La marque de la Brèche : le voleur la porte une semaine, ou jusqu'à son repentir.
func marque() -> bool:
	return Time.get_unix_time_from_system() < float(quetes.get("marque_jusqu", 0))


func _maj_marque() -> void:
	quetes["marque"] = 1 if marque() else 0
	if quetes["marque"] == 0:
		quetes.erase("marque_jusqu")


# ------------------------------------------------------------------ Forge et ateliers

## Le terrain de la forge, à Sablerive : un chantier de briques, puis la forge qui rougeoie.
func _poser_forge() -> void:
	if not ile.lieux.has("forge_site"):
		return
	if _forge != null:
		_forge.queue_free()
	var site: Vector2i = ile.lieux["forge_site"]
	var batie := int(quetes.get("forge", 0)) >= 2
	var img := Image.load_from_file(ProjectSettings.globalize_path("res://assets/decor/%s.png" % ("forge" if batie else "forge_ruine")))
	var s := Sprite2D.new()
	s.texture = ImageTexture.create_from_image(img)
	s.centered = false
	_forge = Node2D.new()
	_forge.position = Vector2(site.x * ile.T + (4 * ile.T - img.get_width()) / 2, (site.y + 2) * ile.T - img.get_height() + 2)
	_forge.add_child(s)
	if batie:
		var lueur := Sprite2D.new()
		var g := GradientTexture2D.new()
		g.fill = GradientTexture2D.FILL_RADIAL
		g.fill_from = Vector2(0.5, 0.5)
		g.fill_to = Vector2(0.5, 0.0)
		g.gradient = Gradient.new()
		g.gradient.set_color(0, Color(1.0, 0.6, 0.2, 0.55))
		g.gradient.set_color(1, Color(1.0, 0.4, 0.1, 0.0))
		g.width = 96
		g.height = 64
		lueur.texture = g
		lueur.position = Vector2(36, 84)
		lueur.material = CanvasItemMaterial.new()
		lueur.material.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_forge.add_child(lueur)
		var tw := create_tween().set_loops()
		tw.tween_property(lueur, "modulate:a", 0.55, 0.35)
		tw.tween_property(lueur, "modulate:a", 1.0, 0.45)
		for h in habitants:
			if h.donnees["id"] == "kadir":
				h.maison = ile.lieu("forge", -2, 0)
				h.position = h.maison
	add_child(_forge)
	move_child(_forge, entites.get_index())


# ------------------------------------------------------------------ Le puits des Dents Rouges

const PIERRES_PUITS := [Vector2i(-3, 2), Vector2i(3, -2), Vector2i(5, 2)]    # autour de la margelle
var _pierres_puits: Array = []    # [Sprite2D, clé] des éboulis encore en place
var _abreuvoir: Sprite2D = null
var _bete_puits = null            # la bête défaite tapie au fond, le temps du combat
var _puits_vu := false            # le message de la margelle ou le combat : une fois par approche
var _abreuvoir_bu := false


func _sprite_tuile(nom: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://assets/tuiles/%s.png" % nom)))
	s.offset = Vector2(0, -s.texture.get_height() / 2.0 + 4)    # les pieds sur la case : tri en profondeur juste
	return s


## Les éboulis tant que la quête de Hamid n'est pas rendue ; l'abreuvoir du relais quand l'eau est revenue.
func _poser_puits() -> void:
	if not ile.lieux.has("puits_sec"):
		return
	for p in _pierres_puits:
		p[0].queue_free()
	_pierres_puits.clear()
	var w: Vector2i = ile.lieux["puits_sec"]
	if int(quetes.get("puits_sec", 0)) < 2:
		for k in PIERRES_PUITS.size():
			var cle := "puits_pierre%d" % (k + 1)
			if quetes.has(cle):
				continue
			var s := _sprite_tuile("eboulis")
			s.position = Vector2(w + PIERRES_PUITS[k]) * ile.T + Vector2(16, 26)
			entites.add_child(s)
			_pierres_puits.append([s, cle])
	elif _abreuvoir == null and ile.lieux.has("abreuvoir"):
		_abreuvoir = _sprite_tuile("abreuvoir")
		_abreuvoir.position = Vector2(ile.lieux["abreuvoir"]) * ile.T + Vector2(32, 26)
		entites.add_child(_abreuvoir)
		# L'eau revenue attire la Sourcelle : elle ne vient boire qu'ici, au matin de chaque arrivée.
		if fiches_creatures.has("sourcelle"):
			var c = Creature.new()
			c.fiche = fiches_creatures["sourcelle"]
			c.ile = ile
			c.niveau = randi_range(c.fiche["niveaux"][0], c.fiche["niveaux"][1])
			c.position = _abreuvoir.position + Vector2(-20, 34)
			c.gite = c.position
			entites.add_child(c)
			sauvages.append(c)


## À chaque image, à Sablerive : rouler les éboulis, réveiller ce qui dort au fond, boire à l'abreuvoir.
func _vivre_puits() -> void:
	if dedans != null or combat != null or dialogue.visible or not ile.lieux.has("puits_sec"):
		return
	if _abreuvoir != null:
		var da: float = joueur.position.distance_to(_abreuvoir.position)
		if da < 56.0 and not _abreuvoir_bu:
			_abreuvoir_bu = true
			_soigner_tous("Tes compagnons boivent à l'abreuvoir du relais. L'eau des Dents Rouges, fraîche comme une cave.")
		elif da > 140.0:
			_abreuvoir_bu = false
	if int(quetes.get("puits_sec", 0)) != 1:
		return
	for p in _pierres_puits.duplicate():
		if joueur.position.distance_to(p[0].position) < 40.0:
			quetes[p[1]] = 1
			quetes["pierres_degagees"] = int(quetes.get("pierres_degagees", 0)) + 1
			_pierres_puits.erase(p)
			var tw := create_tween()
			tw.tween_property(p[0], "position:x", p[0].position.x + signf(p[0].position.x - joueur.position.x) * 14.0, 0.4)
			tw.parallel().tween_property(p[0], "modulate:a", 0.0, 0.5)
			tw.tween_callback(p[0].queue_free)
			Style.jouer("coup", -8.0)
			hud.dire("Tu roules l'éboulis loin de la margelle (%d/3)." % quetes["pierres_degagees"], "journal")
	var puits: Vector2 = Vector2(ile.lieux["puits_sec"]) * ile.T + Vector2(32, 30)
	var d: float = joueur.position.distance_to(puits)
	if d > 110.0:
		_puits_vu = false
	if d > 56.0 or _puits_vu or quetes.has("puits_bete") or _repit > 0.0:
		return
	_puits_vu = true
	if int(quetes.get("pierres_degagees", 0)) < 3:
		hud.dire("Des éboulis encombrent la margelle. Impossible de se pencher au-dessus du trou.", "lieu")
		return
	var c = Creature.new()
	c.fiche = fiches_creatures["scorbrase_defaite"]
	c.ile = ile
	c.niveau = int(c.fiche["niveaux"][0])
	c.position = puits + Vector2(0, 6)
	c.gite = c.position
	entites.add_child(c)
	_bete_puits = c
	if not quetes.has("vu_scorbrase_defaite"):
		quetes["vu_scorbrase_defaite"] = 1
		quetes["especes_vues"] = int(quetes.get("especes_vues", 0)) + 1
	hud.dire("Du fond monte un cliquetis de pattes. Une lueur violette, là où il devrait y avoir de l'eau.", "lieu")
	_rencontre(c)


# ------------------------------------------------------------------ Les empreintes de Khamsin

## Trois empreintes vers le nord-est des dunes, puis l'écaille tombée (fractions de la carte de Sablerive).
const EMPREINTES := [Vector2(0.42, 0.3), Vector2(0.52, 0.21), Vector2(0.61, 0.13)]
const ECAILLE_TOMBEE := Vector2(0.67, 0.07)
const MOTS_EMPREINTES := ["Une empreinte grande comme un bouclier. Trois doigts, trois griffes. Elle file vers le nord-est.",
	"Une autre, plus loin. Le vent ne l'a pas encore effacée : c'était cette nuit.",
	"La troisième, plus profonde. Il a pris son élan ici. Quelque chose brille un peu plus haut."]
var _empreintes: Array = []       # Sprite2D, dans l'ordre du pas
var _ecaille_tombee: Sprite2D = null


func _case_libre_pres(n: Vector2) -> Vector2:
	var c := Vector2i(int(ile.W * n.x), int(ile.H * n.y))
	for r in 6:
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var p: Vector2 = Vector2(c + Vector2i(dx, dy)) * ile.T + Vector2(16, 22)
				if joueur._libre(p):
					return p
	return Vector2(c) * ile.T + Vector2(16, 22)


## Après le conte de Fadil : les empreintes dans le sable (sous les pieds, avant les entités), une à la fois.
func _poser_empreintes() -> void:
	for s in _empreintes:
		s.queue_free()
	_empreintes.clear()
	if _ecaille_tombee != null:
		_ecaille_tombee.queue_free()
		_ecaille_tombee = null
	if region != "sablerive" or int(quetes.get("empreintes", 0)) != 1:
		return
	var n := int(quetes.get("empreintes_suivies", 0))
	for k in EMPREINTES.size():
		var s := _sprite_tuile("empreinte_dragon")
		s.offset = Vector2.ZERO
		s.position = _case_libre_pres(EMPREINTES[k])
		s.rotation = deg_to_rad(35.0)    # les doigts vers le nord-est, là où il est parti
		s.visible = k <= n
		add_child(s)
		move_child(s, entites.get_index())
		_empreintes.append(s)
	_ecaille_tombee = Sprite2D.new()
	_ecaille_tombee.texture = Style.icone("ecaille")
	_ecaille_tombee.position = _case_libre_pres(ECAILLE_TOMBEE)
	_ecaille_tombee.visible = n >= EMPREINTES.size()
	add_child(_ecaille_tombee)
	move_child(_ecaille_tombee, entites.get_index())
	var tw := _ecaille_tombee.create_tween().set_loops()    # elle accroche le soleil, par éclats
	tw.tween_property(_ecaille_tombee, "modulate", Color(1.6, 1.6, 1.6), 0.5)
	tw.tween_property(_ecaille_tombee, "modulate", Color.WHITE, 0.9)


func _vivre_empreintes() -> void:
	if _empreintes.is_empty() or dedans != null or combat != null or dialogue.visible or int(quetes.get("empreintes", 0)) != 1:
		return
	var n := int(quetes.get("empreintes_suivies", 0))
	if n < _empreintes.size():
		if joueur.position.distance_to(_empreintes[n].position) < 48.0:
			quetes["empreintes_suivies"] = n + 1
			hud.dire("%s (%d/3)" % [MOTS_EMPREINTES[n], n + 1], "journal")
			Style.jouer("quete", -10.0)
			var suite: Sprite2D = _empreintes[n + 1] if n + 1 < _empreintes.size() else _ecaille_tombee
			suite.modulate.a = 0.0
			suite.visible = true
			create_tween().tween_property(suite, "modulate:a", 1.0, 1.2)
	elif _ecaille_tombee != null and joueur.position.distance_to(_ecaille_tombee.position) < 40.0:
		if not Sac.peut_ajouter(quetes, "sac_ecaille"):
			hud.dire("Une écaille de Khamsin, à moitié enfouie. Ton sac est plein : fais-y de la place.", "sac")
			return
		quetes["sac_ecaille"] = int(quetes.get("sac_ecaille", 0)) + 1
		quetes["empreintes_suivies"] = 4
		quetes["empreintes"] = 2
		_ecaille_tombee.queue_free()
		_ecaille_tombee = null
		for s in _empreintes:
			create_tween().tween_property(s, "modulate:a", 0.0, 3.0)    # le vent reprend ses droits
		Style.jouer("ramasser", -4.0)
		hud.dire("Écaille de Khamsin × 1. Quête accomplie : Les empreintes de Khamsin", "quete")
		_lire([0, 0, "empreintes_khamsin", "L'écaille tombée"])
		sauver()


# ------------------------------------------------------------------ La lanterne du quai et les nuits de Sablerive

## Au bout du quai, la lanterne de Rahim : éteinte depuis la tempête, rallumée par la quête.
## La nuit (la halte de Fadil, ou le soir où on l'allume), le port s'assombrit et elle brille de loin.
var _lanterne: Sprite2D = null
var _lumiere_lanterne: PointLight2D = null
var _voile_nuit: CanvasModulate = null
const NUIT := Color(0.34, 0.38, 0.62)


func _poser_lanterne() -> void:
	if _lanterne != null:
		_lanterne.queue_free()
		_lanterne = null
		_lumiere_lanterne = null
	if region != "sablerive" or not ile.lieux.has("bout_quai"):
		return
	var allumee := int(quetes.get("lanterne", 0)) == 2
	_lanterne = _sprite_tuile("lanterne_quai" if allumee else "lanterne_quai_eteinte")
	_lanterne.position = Vector2(ile.lieux["bout_quai"]) * ile.T + Vector2(16, 6)
	entites.add_child(_lanterne)
	if not allumee:
		return
	_lumiere_lanterne = PointLight2D.new()
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(0.5, 0.0)
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color(1, 1, 1, 1))
	g.gradient.set_color(1, Color(1, 1, 1, 0))
	g.width = 256
	g.height = 256
	_lumiere_lanterne.texture = g
	_lumiere_lanterne.texture_scale = 0.8
	_lumiere_lanterne.color = Color(1.0, 0.78, 0.45)
	_lumiere_lanterne.energy = 1.1
	_lumiere_lanterne.position = Vector2(9, -24)    # la lanterne, au bout de la potence
	_lumiere_lanterne.enabled = _voile_nuit != null
	_lanterne.add_child(_lumiere_lanterne)
	var tw := _lumiere_lanterne.create_tween().set_loops()    # la flamme respire
	tw.tween_property(_lumiere_lanterne, "energy", 0.9, 0.7)
	tw.tween_property(_lumiere_lanterne, "energy", 1.15, 0.9)


## La nuit tombe (ou se lève) sur toute la carte ; seules les lumières (la lanterne) percent.
func _nuit(oui: bool, duree := 2.5) -> void:
	if oui and _voile_nuit == null:
		_voile_nuit = CanvasModulate.new()
		_voile_nuit.color = Color.WHITE
		add_child(_voile_nuit)
		create_tween().tween_property(_voile_nuit, "color", NUIT, duree)
	elif not oui and _voile_nuit != null:
		var v := _voile_nuit
		_voile_nuit = null
		var tw := create_tween()
		tw.tween_property(v, "color", Color.WHITE, duree)
		tw.tween_callback(v.queue_free)
	if _lumiere_lanterne != null:
		_lumiere_lanterne.enabled = oui


## Le soir de la quête : Rahim mène au bout du quai, la nuit tombe, la flamme prend ; le matin revient ensuite.
func _allumer_lanterne() -> void:
	if _lanterne == null:
		return
	_ecran_noir_court()
	_scene_nuit = true
	await get_tree().create_timer(0.6).timeout
	joueur.position = _lanterne.position + Vector2(-40, 20)
	_camera(true)
	_nuit(true, 0.1)
	_lanterne.queue_free()
	_lanterne = null
	_poser_lanterne()
	_lumiere_lanterne.enabled = true
	_lumiere_lanterne.energy = 0.0
	create_tween().tween_property(_lumiere_lanterne, "energy", 1.1, 2.0)
	Style.jouer("quete", -4.0)
	hud.dire("Le soir tombe sur Sablerive. Rahim tend la mèche, tu verses l'huile : la flamme prend, claire et sans fumée.", "quete")
	await get_tree().create_timer(6.0).timeout
	hud.dire("Au large, une voile répond : la cogue de la Hurlante a vu la lumière. Quête accomplie : La lanterne du quai", "quete")
	await get_tree().create_timer(9.0).timeout
	_scene_nuit = false
	if _halte <= 0.0 and not _cycle_nuit:
		hud.dire("L'aube revient sur le port. La lanterne veille désormais chaque nuit.", "lieu")
	sauver()


func _ecran_noir_court() -> void:
	var c := CanvasLayer.new()
	c.layer = 50
	var r := ColorRect.new()
	r.color = Color(0, 0, 0, 0)
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(r)
	add_child(c)
	var tw := create_tween()
	tw.tween_property(r, "color:a", 1.0, 0.5)
	tw.tween_property(r, "color:a", 0.0, 0.8)
	tw.tween_callback(c.queue_free)


# ------------------------------------------------------------------ Le jour, la nuit et les fleurs-lucioles

## À Sablerive, le jour dure un peu plus de trois minutes, la nuit une minute. La halte de Fadil et le soir
## de la lanterne sont aussi des nuits. Dans la palmeraie, les fleurs-lucioles ne s'ouvrent que la nuit.
const JOUR_SECONDES := 200.0
const NUIT_SECONDES := 100.0    # assez pour le souk de nuit (tâche 132)
const FLEURS := [Vector2i(-5, 2), Vector2i(4, 1), Vector2i(-7, 7), Vector2i(7, 8), Vector2i(0, 13)]    # autour du lieu « palmeraie »
const ONGUENT_SECONDES := 180.0
var _horloge := 0.0
var _cycle_nuit := false
var _scene_nuit := false
var _fleurs: Array = []    # [Sprite2D, PointLight2D, ouverte]
var _onguent_reste := 0.0
var _halo_onguent: PointLight2D = null


var _souk_nuit_voulu := false
var _yara_offre := ""             # la curiosité que Yara vend cette nuit (une seule à la fois)
var _souk_nuit_ouvert := false
var _souk_nuit: Array = []    # lanternes, Nassim, Yara, lanternelles : tout ce qui n'existe que la nuit

const PNJ_NUIT := [
	{"id": "nassim", "nom": "Nassim", "role": "conteur du souk de nuit", "lieu": ["souk", -6, 3], "rayon": 0,
		"apparence": {"sexe": "homme", "classe": "barde", "peau": "brown", "coiffure": "ch_rase", "cheveux": "gray", "yeux": "amber",
			"barbe": "barbe_pleine", "tenue": "maroon", "style": "normale", "fantaisie": ""}},
	{"id": "yara", "nom": "Yara", "role": "marchande de curiosités", "lieu": ["souk", 7, -2], "rayon": 0,
		"apparence": {"sexe": "femme", "classe": "assassin", "peau": "bronze", "coiffure": "ch_queue_haute", "cheveux": "black", "yeux": "green",
			"barbe": "", "tenue": "purple", "style": "normale", "fantaisie": ""}},
]
const LANTERNES_SOUK := [Vector2i(-9, -3), Vector2i(9, -4), Vector2i(-10, 7), Vector2i(10, 6)]


## Le souk de nuit : à la nuit tombée, des lanternes s'allument entre les étals ; Nassim conte, Yara troque
## des curiosités contre des écailles de Khamsin ou du pollen, et des lanternelles boivent l'huile des lampes.
func _souk_de_nuit(oui: bool) -> void:
	if oui and region == "sablerive":
		quetes["veillee_ok"] = 1    # Nassim a un conte de plus à dire cette nuit
		_yara_offre = Rarete.curiosite(region, randf())[0]    # la curiosité de la nuit, chez Yara
	_souk_nuit_ouvert = oui
	for n in _souk_nuit:
		if is_instance_valid(n):
			habitants.erase(n)
			sauvages.erase(n)
			n.queue_free()
	_souk_nuit.clear()
	if oui and int(quetes.get("bocal_lucioles", 0)) >= 1:
		_lumiere_bocal()
	if oui and _jumelle != null and quetes.has("jumelle_" + region):
		_lumiere_nuit(_jumelle.position + Vector2(0, -22), Color(1.0, 0.74, 0.4), 0.7)
	if not oui:
		_fin_veillee_ranch()
	if oui and region == "hurlante":
		_nuit_ambiosse()
		_veillee_ranch()
		return
	if oui and region == "nefra":
		_nuit_oasis()
		return
	if not oui:
		_fin_veillee_sans_retour()
	if oui and region in ["orvent", "khazdur", "elenwe", "azurea", "nordhal", "septmers", "marches"]:
		_nuit_illgarde()
		if region == "orvent":
			_veillee_sans_retour()
		if region == "septmers" and ile.lieux.has("greves"):
			_maree_basse()
		return
	if not oui or region != "sablerive" or not ile.lieux.has("souk"):
		return
	_maree_basse()
	for o in LANTERNES_SOUK:
		var s := _sprite_tuile("lanterne_quai")
		s.position = ile.lieu("souk", o.x, o.y)
		var l := PointLight2D.new()
		var g := GradientTexture2D.new()
		g.fill = GradientTexture2D.FILL_RADIAL
		g.fill_from = Vector2(0.5, 0.5)
		g.fill_to = Vector2(0.5, 0.0)
		g.gradient = Gradient.new()
		g.gradient.set_color(0, Color(1, 1, 1, 1))
		g.gradient.set_color(1, Color(1, 1, 1, 0))
		l.texture = g
		l.texture_scale = 0.7
		l.color = Color(1.0, 0.72, 0.4)
		l.energy = 1.0
		l.position = Vector2(9, -24)
		s.add_child(l)
		entites.add_child(s)
		_souk_nuit.append(s)
	for f in PNJ_NUIT:
		var h = Pnj.new()
		h.donnees = f
		h.ile = ile
		h.position = ile.lieu(f["lieu"][0], int(f["lieu"][1]), int(f["lieu"][2]))
		h.maison = h.position
		entites.add_child(h)
		habitants.append(h)
		_souk_nuit.append(h)
	if fiches_creatures.has("lanternelle"):
		for k in 2:
			var c = Creature.new()
			c.fiche = fiches_creatures["lanternelle"]
			c.ile = ile
			c.niveau = randi_range(9, 11)
			c.position = ile.lieu("souk", -4 + k * 9, 6)
			c.gite = c.position
			entites.add_child(c)
			sauvages.append(c)
			_souk_nuit.append(c)


const MOTS_NUIT := {
	"sablerive": ["La nuit tombe sur Sablerive. Au sud du quai, la mer se retire et découvre la grève.", "L'aube blanchit la mer. Sablerive s'éveille."],
	"hurlante": ["Le volcan rougeoie dans le noir. Au quai d'Ambiosse, on allume la lanterne.", "L'aube monte derrière le volcan. La Hurlante s'éveille."],
	"nefra": ["La nuit tombe sur l'oasis. Des lampes s'allument au bord du lac.", "L'aube dore les palmes. Néfra s'éveille."],
	"orvent": ["La nuit tombe sur la plaine. Au camp, on ranime les feux et l'on sort les histoires.", "L'aube court sur les hautes herbes. Le camp des Vents s'éveille."],
	"khazdur": ["La nuit tombe sur les Monts. Les forges de Khazdur rougeoient plus fort dans le noir.", "L'aube blanchit les neiges. Les marteaux reprennent."],
	"elenwe": ["La nuit tombe sous la Sylve. Des lucioles montent entre les troncs.", "L'aube perce la canopée. Elenwë s'éveille."],
	"azurea": ["La nuit tombe sur Azuréa. Les glyphes de la Tour s'allument un à un.", "L'aube pâlit le lac de mana. Azuréa s'éveille."],
	"nordhal": ["La nuit tombe sur le Guet du Nord. Au-dessus des glaces, le ciel se met à onduler.", "L'aube rosit la toundra. Le Guet du Nord s'éveille."],
	"septmers": ["La nuit tombe sur les Sept Mers. Le phare de Varech s'allume.", "L'aube monte sur la mer. Varech s'éveille."],
	"marches": ["La nuit tombe sur les marches. Ici, le ciel n'a presque pas d'étoiles. Quelque chose bouge, au loin.", "Une aube grise revient sur les marches. Rien n'a changé, et c'est déjà ça."],
}


func _jour_et_nuit(delta: float) -> void:
	_horloge += delta
	var tour := fmod(_horloge, JOUR_SECONDES + NUIT_SECONDES)
	var nuit_cycle := tour >= JOUR_SECONDES
	if nuit_cycle != _cycle_nuit:
		_cycle_nuit = nuit_cycle
		if dedans == null and _halte <= 0.0 and not _scene_nuit:
			hud.dire(MOTS_NUIT.get(region, MOTS_NUIT["sablerive"])[0 if nuit_cycle else 1], "lieu")
		_ouvrir_fleurs(nuit_cycle)
		_souk_nuit_voulu = nuit_cycle
	if _souk_nuit_voulu != _souk_nuit_ouvert and not dialogue.visible and combat == null:
		_souk_de_nuit(_souk_nuit_voulu)
	var nuit := (_cycle_nuit or _halte > 0.0 or _scene_nuit) and dedans == null    # sous un toit, la lampe est allumée
	if nuit != (_voile_nuit != null):
		_nuit(nuit, 3.0)
		_ouvrir_fleurs(nuit)
	_vivre_onguent(delta)


func est_nuit() -> bool:
	return _voile_nuit != null


func _poser_fleurs() -> void:
	for f in _fleurs:
		f[0].queue_free()
	_fleurs.clear()
	if region != "sablerive" or not ile.lieux.has("palmeraie"):
		return
	var base: Vector2i = ile.lieux["palmeraie"]
	for o in FLEURS:
		var t: Vector2i = base + o
		var s := _sprite_tuile("fleur_lune_fermee")
		s.position = _case_libre_pres(Vector2((t.x + 0.5) / ile.W, (t.y + 0.5) / ile.H))
		entites.add_child(s)
		var l := PointLight2D.new()
		var g := GradientTexture2D.new()
		g.fill = GradientTexture2D.FILL_RADIAL
		g.fill_from = Vector2(0.5, 0.5)
		g.fill_to = Vector2(0.5, 0.0)
		g.gradient = Gradient.new()
		g.gradient.set_color(0, Color(1, 1, 1, 1))
		g.gradient.set_color(1, Color(1, 1, 1, 0))
		g.width = 128
		g.height = 128
		l.texture = g
		l.texture_scale = 0.7
		l.color = Color(0.75, 0.9, 1.0)
		l.energy = 0.9
		l.position = Vector2(0, -14)
		l.enabled = false
		s.add_child(l)
		_fleurs.append([s, l, false])
	_ouvrir_fleurs(est_nuit())


var _textures_fleur := {}
func _tex_fleur(nom: String) -> Texture2D:
	if not _textures_fleur.has(nom):
		_textures_fleur[nom] = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://assets/tuiles/%s.png" % nom)))
	return _textures_fleur[nom]


## La nuit, chaque fleur se rouvre (même celles déjà cueillies : le pollen revient avec la lune).
func _ouvrir_fleurs(oui: bool) -> void:
	for f in _fleurs:
		f[2] = oui
		f[0].texture = _tex_fleur("fleur_lune" if oui else "fleur_lune_fermee")
		f[1].enabled = oui


func _vivre_fleurs() -> void:
	if _fleurs.is_empty() or dedans != null or combat != null or dialogue.visible or not est_nuit():
		return
	for f in _fleurs:
		if f[2] and joueur.position.distance_to(f[0].position) < 26.0:
			if not Sac.peut_ajouter(quetes, "sac_pollen"):
				hud.dire("Une fleur-luciole, grande ouverte. Ton sac est plein : fais-y de la place.", "sac")
				return
			f[2] = false
			f[0].texture = _tex_fleur("fleur_lune_fermee")
			f[1].enabled = false
			quetes["sac_pollen"] = int(quetes.get("sac_pollen", 0)) + 1
			Style.jouer("ramasser", -6.0)
			if int(quetes.get("fleurs_lune", 0)) == 1 and int(quetes.get("pollen_cueilli", 0)) < 3:
				quetes["pollen_cueilli"] = int(quetes.get("pollen_cueilli", 0)) + 1
				var n := int(quetes["pollen_cueilli"])
				hud.dire("La fleur se referme doucement sur tes doigts. Pollen de fleur-luciole × 1 (%d/3)%s" % [n, "  Retourne voir Nadia." if n >= 3 else ""], "journal")
			else:
				hud.dire("Pollen de fleur-luciole × 1. La fleur se referme ; elle se rouvrira à la prochaine lune.", "sac")
			sauver()
			return


## L'onguent de veille : un halo pâle autour de l'aventurier, qui ne se voit que la nuit.
func _appliquer_onguent() -> void:
	_onguent_reste = ONGUENT_SECONDES
	if _halo_onguent == null:
		_halo_onguent = PointLight2D.new()
		var g := GradientTexture2D.new()
		g.fill = GradientTexture2D.FILL_RADIAL
		g.fill_from = Vector2(0.5, 0.5)
		g.fill_to = Vector2(0.5, 0.0)
		g.gradient = Gradient.new()
		g.gradient.set_color(0, Color(1, 1, 1, 1))
		g.gradient.set_color(1, Color(1, 1, 1, 0))
		g.width = 256
		g.height = 256
		_halo_onguent.texture = g
		_halo_onguent.texture_scale = 1.1
		_halo_onguent.color = Color(0.8, 0.9, 1.0)
		_halo_onguent.energy = 0.8
		_halo_onguent.position = Vector2(0, -16)
		joueur.add_child(_halo_onguent)
	_halo_onguent.enabled = true
	hud.dire("L'onguent de Nadia sur les paupières : la nuit s'éclaircit autour de toi." if est_nuit()
		else "L'onguent de Nadia sur les paupières. En plein jour, rien ne change : il attend la nuit.", "potion")
	sauver()


func _vivre_onguent(delta: float) -> void:
	if _onguent_reste <= 0.0:
		return
	_onguent_reste -= delta
	if _onguent_reste <= 0.0 and _halo_onguent != null:
		_halo_onguent.enabled = false
		hud.dire("L'onguent de veille s'est dissipé.", "potion")


# ------------------------------------------------------------------ Le tapis de Zineb

## Une toison sur chaque chamelle de Fadil, une fois sa permission donnée.
const NOMS_CHAMELLES := ["Pistache", "Datte"]
const MOTS_TONTE := ["Pistache tend le cou pour qu'on le gratte, et se laisse tondre en mâchonnant.",
	"Datte proteste, souffle, piétine… puis oublie, et se rendort pendant que tu tonds."]
var _tapis: Sprite2D = null
var _tapis_lu := false    # déjà lu depuis qu'on est monté dessus


func _vivre_tonte() -> void:
	if int(quetes.get("tonte_ok", 0)) != 1 or int(quetes.get("tapis", 0)) != 1 or dialogue.visible or combat != null:
		return
	for n in _chameaux.size():
		var cle := "tondue_%d" % n
		if quetes.has(cle) or joueur.position.distance_to(_chameaux[n].position) > 40.0:
			continue
		if not Sac.peut_ajouter(quetes, "sac_laine"):
			hud.dire("%s attend sa tonte. Ton sac est plein : fais-y de la place." % NOMS_CHAMELLES[n], "sac")
			return
		quetes[cle] = 1
		quetes["sac_laine"] = int(quetes.get("sac_laine", 0)) + 1
		Style.jouer("ramasser", -4.0)
		var c: Sprite2D = _chameaux[n]
		var tw := c.create_tween()    # la chamelle s'ébroue
		tw.tween_property(c, "rotation", 0.08, 0.1)
		tw.tween_property(c, "rotation", -0.08, 0.15)
		tw.tween_property(c, "rotation", 0.0, 0.1)
		hud.dire("%s Toison de chameau × 1." % MOTS_TONTE[n], "sac")
		if quetes.has("tondue_0") and quetes.has("tondue_1"):
			quetes["tonte_ok"] = 2
		sauver()
		return


## Au milieu du pré : le tapis de la route du sel. Marcher dessus le fait lire.
func _poser_tapis() -> void:
	if _tapis != null:
		_tapis.queue_free()
		_tapis = null
	if ranch_lieu == null or int(quetes.get("tapis_ranch", 0)) != 1:
		return
	_tapis = Sprite2D.new()
	_tapis.texture = _tex_fleur("tapis_zineb")
	_tapis.position = Vector2(ranch_lieu.rect.get_center()) * ile.T + Vector2(0, 16)
	add_child(_tapis)
	move_child(_tapis, entites.get_index())    # sous les pieds


func _vivre_tapis() -> void:
	if _tapis == null or dialogue.visible or combat != null or dedans != null:
		return
	var dessus := absf(joueur.position.x - _tapis.position.x) < 30.0 and absf(joueur.position.y - _tapis.position.y) < 18.0
	if dessus and not _tapis_lu:
		_tapis_lu = true
		_lire([0, 0, "tapis_zineb", "Le tapis de Zineb"])
	elif not dessus:
		_tapis_lu = false


# ------------------------------------------------------------------ Le chant des dunes

## Sur les dunes du nord de Sablerive, le grand vent se lève de temps en temps : le sable chante.
## Le chemin de la quête d'Anwar passe par trois crêtes marquées d'un roseau ; une fois la quête faite,
## le Chantesable sort par grand vent, et seulement alors.
const CRETES := [Vector2(0.38, 0.12), Vector2(0.55, 0.34), Vector2(0.74, 0.1)]
const ECOUTE_SECONDES := 3.0
const MOTS_CRETES := ["Le sable gronde sous tes pieds, très bas, comme une corde qu'on frotte. Puis la note monte.",
	"Ici, deux voix. L'une vient de la dune, l'autre de dessous, plus proche. Quelque chose respire dans le sable.",
	"La troisième crête chante plus fort que les autres. Le grondement suit un rythme : un battement d'ailes, très lent."]
var _vent_dunes := 0.0          # > 0 : secondes avant le grand vent ; < 0 : il souffle encore -x secondes
var _voile_vent: Node2D = null    # le voile de sable des crêtes, dans le monde
var _cretes: Array = []          # [Sprite2D, cle]
var _ecoute := 0.0
var _ecoute_pos := Vector2.INF
var _crete_muette := ""          # la crête où l'on a déjà dit que le sable se tait
var _chantesable = null
var _chant_sorti := false        # déjà sorti pendant ce coup de vent (vaincu ou apprivoisé, il ne revient qu'au prochain)


func _poser_cretes() -> void:
	for c in _cretes:
		c[0].queue_free()
	_cretes.clear()
	if region != "sablerive" or not quetes.has("chant_dunes"):
		return
	for k in CRETES.size():
		var s := _sprite_tuile("crete_chant")
		s.offset = Vector2.ZERO
		s.position = _case_libre_pres(CRETES[k])
		add_child(s)
		move_child(s, entites.get_index())
		_cretes.append([s, "crete%d" % (k + 1)])


# ------------------------------------------------------------------ Le vent de Khamsin (Sablerive, le jour)

## De temps en temps, le jour, le Khamsin souffle sur Sablerive : un voile ocre, la vue réduite, et hors
## des rues pavées le sable freine le pas. Le dragon passe dans la tempête et sème des écailles sur le
## sable ; le vent les remporte quand il retombe. Les habitants s'arrêtent, dos au vent.
const ECAILLES_VENT := 3
const SOLS_ECAILLES := [Ile.Sol.SABLE, Ile.Sol.SABLE_NOIR, Ile.Sol.TERRE_ARIDE, Ile.Sol.HERBE_SECHE]
var _vent_k := 0.0                # positif : secondes avant le prochain coup de vent ; négatif : secondes restantes
var _ecailles_vent: Array = []    # Sprite2D posés sur le sable le temps du vent


func khamsin_souffle() -> bool:
	return region == "sablerive" and _vent_k < 0.0


func _vent_de_khamsin(delta: float) -> void:
	if _vent_k == 0.0:
		_vent_k = randf_range(200.0, 340.0)
	if _vent_k > 0.0:
		if _cycle_nuit or dedans != null or combat != null or dialogue.visible:
			return    # le Khamsin est un vent de jour ; il n'interrompt personne
		_vent_k = maxf(0.001, _vent_k - delta)
		if _vent_k <= 0.001:
			_lever_khamsin(randf_range(45.0, 60.0))
	else:
		_vent_k += delta
		if _vent_k >= 0.0:
			_vent_k = randf_range(240.0, 400.0)
			hud.dire("Le Khamsin retombe. Sablerive secoue ses tapis.", "lieu")
			_abriter(false)
			for s in _ecailles_vent:
				var tw: Tween = s.create_tween()
				tw.tween_property(s, "modulate:a", 0.0, 1.5)
				tw.tween_callback(s.queue_free)
			_ecailles_vent.clear()
	var souffle: bool = _vent_k < 0.0 and dedans == null
	if souffle or _voile_tempete != null:
		var c := Vector2i(joueur.position / float(ile.T))
		var pave: bool = ile.dans(c.x, c.y) and ile.sol[ile.idx(c.x, c.y)] in [Ile.Sol.PAVE, Ile.Sol.PONTON]
		joueur.bonus_vitesse = _vitesse(souffle and not pave)
		_voile(souffle, 0.55)
	_ramasser_ecailles_vent()


func _lever_khamsin(duree: float) -> void:
	_vent_k = -duree
	_ombre_khamsin()    # le dragon passe dans la tempête : son message d'abord, celui du vent ensuite
	hud.dire("Le Khamsin se lève ! Les auvents claquent. Hors des rues pavées, le sable freine le pas.", "lieu")
	Style.jouer("lieu", -4.0)
	_abriter(true)
	# Les écailles tombent sur le sable, à quelques pas du héros, jamais sur les pavés ni dans l'eau.
	var poses := 0
	for essai in 40:
		if poses >= ECAILLES_VENT:
			break
		var p: Vector2 = joueur.position + Vector2(randf_range(-9.0, 9.0), randf_range(-6.0, 6.0)) * ile.T
		var c := Vector2i(p / float(ile.T))
		if not ile.dans(c.x, c.y) or ile.sol[ile.idx(c.x, c.y)] not in SOLS_ECAILLES \
				or ile.deco[ile.idx(c.x, c.y)] != Ile.Deco.RIEN or p.distance_to(joueur.position) < 3.0 * ile.T:
			continue
		var s := Sprite2D.new()
		s.texture = Style.icone("ecaille")
		s.position = Vector2(c) * ile.T + Vector2(16, 20)
		s.scale = Vector2(0.5, 0.5)    # l'icône du sac, à la taille d'une écaille tombée
		entites.add_child(s)
		var tw := s.create_tween().set_loops()    # elle accroche ce qui reste de soleil
		tw.tween_property(s, "modulate", Color(1.5, 1.4, 1.2), 0.4)
		tw.tween_property(s, "modulate", Color.WHITE, 0.8)
		_ecailles_vent.append(s)
		poses += 1


## Pendant le vent, ceux qui flânent s'arrêtent et tournent le dos à l'est, d'où il souffle.
func _abriter(oui: bool) -> void:
	for h in habitants:
		if h.suit or h.rayon <= 0:
			continue
		h.pause = absf(_vent_k) + 1.0 if oui else 0.5
		if oui:
			h.perso.direction = 1
			h.perso.marche = false


func _ramasser_ecailles_vent() -> void:
	if _ecailles_vent.is_empty() or combat != null or dialogue.visible:
		return
	for s in _ecailles_vent.duplicate():
		if joueur.position.distance_to(s.position) < 34.0:
			if not Sac.peut_ajouter(quetes, "sac_ecaille"):
				hud.dire("Une écaille de Khamsin dans le sable, mais ton sac est plein.", "sac")
				return
			quetes["sac_ecaille"] = int(quetes.get("sac_ecaille", 0)) + 1
			quetes["ecailles_vent"] = int(quetes.get("ecailles_vent", 0)) + 1
			_ecailles_vent.erase(s)
			s.queue_free()
			Style.jouer("ramasser", -4.0)
			hud.dire("Écaille de Khamsin × 1, tombée dans le vent.", "sac")
			sauver()
			return


# ------------------------------------------------------------------ Les étoiles filantes (Sablerive, la nuit)

## Une fois que Soraya a appris au héros à guetter, chaque nuit a une chance de voir une étoile toucher le
## sol, quelque part à quelques pas : son éclat palpite jusqu'à l'aube, puis s'éteint. Depuis les pavés,
## les lanternes mangent le ciel : on ne voit rien tomber.
const CHANCE_ETOILE := 0.6
var _etoile_nuit := false     # le tirage de cette nuit est fait
var _etoile_t := -1.0         # secondes avant la chute ; négatif : rien ne tombera cette nuit
var _eclat: Sprite2D = null


func _guetter_etoiles(delta: float) -> void:
	if int(quetes.get("etoiles", 0)) < 1:
		return
	if not _cycle_nuit:
		_etoile_nuit = false
		if _eclat != null:
			var s := _eclat
			_eclat = null
			var tw := s.create_tween()
			tw.tween_property(s, "modulate:a", 0.0, 2.0)
			tw.tween_callback(s.queue_free)
			hud.dire("L'aube éteint l'éclat d'étoile. Il n'en reste qu'un peu de verre dans le sable.", "lieu")
		return
	if not _etoile_nuit:
		_etoile_nuit = true
		_etoile_t = randf_range(12.0, 60.0) if randf() < CHANCE_ETOILE else -1.0
	var libre: bool = dedans == null and combat == null and not dialogue.visible
	if _etoile_t > 0.0 and libre and not _sur_les_paves():
		_etoile_t -= delta
		if _etoile_t <= 0.0:
			_etoile_t = -1.0
			_faire_tomber_etoile()
	if _eclat != null and libre and joueur.position.distance_to(_eclat.position) < 34.0:
		if not Sac.peut_ajouter(quetes, "sac_eclat_etoile"):
			hud.dire("L'éclat palpite à tes pieds, mais ton sac est plein.", "sac")
			return
		quetes["sac_eclat_etoile"] = int(quetes.get("sac_eclat_etoile", 0)) + 1
		quetes["eclats_etoile"] = int(quetes.get("eclats_etoile", 0)) + 1
		if int(quetes["eclats_etoile"]) == 1:
			carnet("Une étoile est tombée près de moi, cette nuit. J'en garde l'éclat, encore tiède.")
		quetes["rares_trouves"] = int(quetes.get("rares_trouves", 0)) + 1
		_eclat.queue_free()
		_eclat = null
		Style.jouer("quete", -4.0)
		hud.dire("Éclat d'étoile × 1 (légendaire !). Il est encore tiède.", "sac")
		sauver()


func _sur_les_paves() -> bool:
	var c := Vector2i(joueur.position / float(ile.T))
	return ile.dans(c.x, c.y) and ile.sol[ile.idx(c.x, c.y)] in [Ile.Sol.PAVE, Ile.Sol.PONTON]


func _faire_tomber_etoile() -> void:
	var ou := Vector2.INF
	for essai in 60:
		var p: Vector2 = joueur.position + Vector2.from_angle(randf() * TAU) * randf_range(6.0, 11.0) * ile.T
		var c := Vector2i(p / float(ile.T))
		if ile.dans(c.x, c.y) and ile.sol[ile.idx(c.x, c.y)] in SOLS_ECAILLES and ile.deco[ile.idx(c.x, c.y)] == Ile.Deco.RIEN:
			ou = Vector2(c) * ile.T + Vector2(16, 20)
			break
	if ou == Vector2.INF:
		_etoile_t = 8.0    # rien de libre autour : elle tombera un peu plus tard
		return
	# La traînée : une ligne blanche qui file en biais vers le point de chute.
	var traine := Line2D.new()
	traine.width = 3.0
	traine.default_color = Color(1.0, 0.97, 0.85)
	traine.gradient = Gradient.new()
	traine.gradient.set_color(0, Color(1, 1, 1, 0))
	traine.gradient.set_color(1, Color(1.0, 0.97, 0.85, 1))
	traine.points = PackedVector2Array([Vector2(-90, -70), Vector2.ZERO])
	traine.position = ou + Vector2(-260, -420)
	traine.z_index = 50
	add_child(traine)
	var tw := traine.create_tween()
	tw.tween_property(traine, "position", ou, 0.9).set_ease(Tween.EASE_IN)
	tw.tween_callback(traine.queue_free)
	tw.tween_callback(_poser_eclat.bind(ou))
	Style.jouer("lieu", -6.0)
	hud.dire("Une étoile file... et touche le sable, %s !" % _cote(ou - joueur.position), "lieu")


func _poser_eclat(ou: Vector2) -> void:
	if _eclat != null or not _cycle_nuit:
		return
	_eclat = Sprite2D.new()
	_eclat.texture = Style.icone("eclat_etoile")
	_eclat.scale = Vector2(0.5, 0.5)
	_eclat.position = ou
	entites.add_child(_eclat)
	var l := PointLight2D.new()
	l.texture = _texture_halo()
	l.texture_scale = 0.5
	l.color = Color(0.9, 0.95, 1.0)
	l.energy = 1.1
	_eclat.add_child(l)
	var tw := _eclat.create_tween().set_loops()    # il palpite, au ras du sol
	tw.tween_property(_eclat, "modulate", Color(1.7, 1.7, 1.9), 0.5)
	tw.tween_property(_eclat, "modulate", Color.WHITE, 0.7)


## « au nord-est », « à l'ouest »… d'après un écart sur la carte (le nord en haut).
func _cote(v: Vector2) -> String:
	var noms := ["à l'est", "au sud-est", "au sud", "au sud-ouest", "à l'ouest", "au nord-ouest", "au nord", "au nord-est"]
	return noms[int(round(v.angle() / (PI / 4.0))) % 8]


# ------------------------------------------------------------------ Les nuits d'Ambiosse et de Néfra

const LOIG := {"id": "loig", "nom": "Loïg", "role": "veilleur de la lanterne d'Ambiosse", "lieu": ["quai", 2, 1], "rayon": 0,
	"apparence": {"sexe": "homme", "classe": "barde", "peau": "light", "coiffure": "ch_rase", "cheveux": "white", "yeux": "blue",
		"barbe": "barbe_pleine", "tenue": "teal", "style": "normale", "fantaisie": ""}}


## Une lanterne de nuit : le sprite du quai et sa lumière chaude, posés et retenus pour l'aube.
func _lanterne_nuit(p: Vector2) -> void:
	var s := _sprite_tuile("lanterne_quai")
	s.position = p
	var l := PointLight2D.new()
	l.texture = _texture_halo()
	l.texture_scale = 0.7
	l.color = Color(1.0, 0.72, 0.4)
	l.position = Vector2(9, -24)
	s.add_child(l)
	entites.add_child(s)
	_souk_nuit.append(s)


## La case libre la plus proche d'un lieu (décalé), en cercles de plus en plus larges, loin des habitants.
func _pres_libre(lieu: String, dx: int, dy: int) -> Vector2:
	var base: Vector2 = ile.lieu(lieu, dx, dy)
	for r in 8:
		for k in 16:
			var p: Vector2 = base + Vector2.from_angle(k * TAU / 16.0) * r * ile.T
			if joueur._libre(p) and habitants.all(func(h): return h.position.distance_to(p) > 44.0):
				return p
	return base


## Ambiosse, la nuit : la lanterne du quai, que les Exilés allument chaque soir, et Loïg qui la veille.
func _nuit_ambiosse() -> void:    # « quai » est calculé par l'île (la côte), il n'est pas dans ile.lieux
	var h = Pnj.new()
	h.donnees = LOIG
	h.ile = ile
	h.position = _pres_libre("quai", 2, 1)
	_souffle_ambiosse = h.position + Vector2(36, -6)
	_lanterne_nuit(_souffle_ambiosse)    # la lanterne, à portée de main du veilleur
	h.maison = h.position
	entites.add_child(h)
	habitants.append(h)
	_souk_nuit.append(h)


## Néfra, la nuit : des lampes au bord du lac, et des lapelunes qui viennent boire à la source.
func _nuit_oasis() -> void:
	if not ile.lieux.has("lac"):
		return
	for o in [Vector2i(-5, 0), Vector2i(5, 0), Vector2i(0, -4), Vector2i(0, 5)]:
		_lanterne_nuit(_pres_libre("lac", o.x, o.y))
	if not fiches_creatures.has("lapelune"):
		return
	for k in 3:
		var c = Creature.new()
		c.fiche = fiches_creatures["lapelune"]
		c.ile = ile
		c.niveau = randi_range(10, 12)
		c.position = _pres_libre("lac", -7 + k * 7, 6)    # sur la rive, loin de qui arrive au bord de l'eau
		c.gite = c.position
		entites.add_child(c)
		sauvages.append(c)
		_souk_nuit.append(c)


# ------------------------------------------------------------------ Les nuits d'Orvent, de Khazdur et d'Elenwë

const PNJ_NUIT_ILLGARDE := {
	"orvent": {"id": "ardan", "nom": "Ardan", "role": "conteur du clan des Vents", "lieu": ["foyer", 2, 2], "rayon": 0,
		"apparence": {"sexe": "homme", "classe": "barde", "peau": "olive", "coiffure": "ch_longue_raie", "cheveux": "chestnut", "yeux": "green",
			"barbe": "barbe_courte", "tenue": "brown", "style": "normale", "fantaisie": ""}},
	"azurea": {"id": "ombeline", "nom": "Ombeline", "role": "veilleuse des glyphes de la Tour", "lieu": ["tour", 3, 4], "rayon": 0,
		"apparence": {"sexe": "femme", "classe": "pretre", "peau": "taupe", "coiffure": "ch_longue_raie", "cheveux": "blue", "yeux": "purple",
			"barbe": "", "tenue": "lavender", "style": "normale", "fantaisie": ""}},
	"nordhal": {"id": "halla", "nom": "Halla", "role": "conteuse du hall du Guet du Nord", "lieu": ["feu", 2, 2], "rayon": 0,
		"apparence": {"sexe": "femme", "classe": "barbare", "peau": "light", "coiffure": "ch_chignon", "cheveux": "platinum", "yeux": "blue",
			"barbe": "", "tenue": "forest", "style": "normale", "fantaisie": ""}},
	"septmers": {"id": "maiwenn", "nom": "Maïwenn", "role": "gardienne du phare de Varech", "lieu": ["phare", 2, 2], "rayon": 0,
		"apparence": {"sexe": "femme", "classe": "archer", "peau": "bronze", "coiffure": "ch_longue_raie", "cheveux": "dark_brown", "yeux": "brown",
			"barbe": "", "tenue": "navy", "style": "normale", "fantaisie": ""}},
	"khazdur": {"id": "hedda", "nom": "Hedda", "role": "veilleuse des portes de Khazdur", "lieu": ["village", 2, 3], "rayon": 0,
		"apparence": {"sexe": "femme", "classe": "paladin", "peau": "light", "coiffure": "ch_chignon", "cheveux": "ginger", "yeux": "gray",
			"barbe": "", "tenue": "gray", "style": "normale", "fantaisie": ""}},
}
const BETES_NUIT := {"orvent": ["braiseline", "collines", 0, 4], "khazdur": ["nivelune", "col", 0, 3], "elenwe": ["hulune", "clairiere", 0, 2],
	"azurea": ["stellaine", "jardins", 0, 2], "nordhal": ["aurorin", "glaces", 0, -2], "septmers": ["phosphorelle", "greves", 0, 1],
	"marches": ["rode_sans_nom", "terres", 0, 0]}
## Les lumières de nuit des dernières régions : [lieu, dx, dy, couleur, taille, sprite ou ""].
const LUMIERES_NUIT := {
	"azurea": [["tour", 0, 2, Color(0.45, 0.7, 1.0), 1.6, ""], ["lac", -4, 0, Color(0.5, 0.8, 1.0), 0.8, "azurea_cristal"], ["lac", 4, 0, Color(0.5, 0.8, 1.0), 0.8, "azurea_cristal"]],
	"nordhal": [["feu", 0, 0, Color(0.9, 0.5, 0.25), 0.9, ""], ["hall", 0, 3, Color(0.9, 0.5, 0.25), 0.8, ""]],
	"septmers": [["phare", 0, 0, Color(1.0, 0.9, 0.6), 2.4, ""], ["place", 0, 0, Color(1.0, 0.72, 0.4), 0.9, "lanterne_quai"]],
	"marches": [["feu", 0, 0, Color(1.0, 0.55, 0.3), 1.2, ""]],
}


## Une lumière seule dans le monde : un feu, une forge, retenue pour l'aube.
func _lumiere_nuit(p: Vector2, couleur: Color, taille: float) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = _texture_halo()
	l.texture_scale = taille
	l.color = couleur
	l.energy = 1.1
	l.position = p
	entites.add_child(l)
	_souk_nuit.append(l)
	return l


func _nuit_illgarde() -> void:
	match region:
		"orvent":    # les feux du camp : le grand foyer, et deux feux de veille entre les tentes
			if ile.lieux.has("foyer"):
				_lumiere_nuit(ile.lieu("foyer", 0, 0), Color(1.0, 0.6, 0.3), 1.4)
				for dx in [-4, 4]:
					var s := _sprite_tuile("orvent_foyer")
					s.position = _pres_libre("foyer", dx, 1)    # dans la clairière, entre les bancs
					entites.add_child(s)
					_souk_nuit.append(s)
					_lumiere_nuit(s.position + Vector2(0, -8), Color(1.0, 0.6, 0.3), 0.8)
		"khazdur":    # les forges : des braseros aux portes, et la lueur rouge des ateliers
			if ile.lieux.has("village"):
				for o in [Vector2i(-4, 2), Vector2i(4, 2)]:
					var s := _sprite_tuile("khazdur_brasero")
					s.position = _pres_libre("village", o.x, o.y)
					entites.add_child(s)
					_souk_nuit.append(s)
					_lumiere_nuit(s.position + Vector2(0, -14), Color(1.0, 0.45, 0.2), 0.9)
				if ile.lieux.has("hall"):
					_lumiere_nuit(ile.lieu("hall", 0, 2), Color(1.0, 0.35, 0.15), 1.6)
		"elenwe":    # les lucioles, qui montent entre les troncs autour du héros
			var luc := CPUParticles2D.new()
			luc.amount = 170
			luc.preprocess = 5.0    # déjà là quand la nuit tombe
			# Chaque luciole reste où elle est née (coordonnées du monde) ; seul le point d'où elles naissent
			# suit le héros, pour qu'il y en ait partout où il va.
			luc.local_coords = false
			luc.lifetime = 5.0
			luc.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
			luc.emission_rect_extents = Vector2(700, 420)
			luc.direction = Vector2(0, -1)
			luc.spread = 180.0
			luc.initial_velocity_min = 4.0
			luc.initial_velocity_max = 16.0
			luc.gravity = Vector2.ZERO
			luc.scale_amount_min = 3.0
			luc.scale_amount_max = 5.0
			luc.color = Color(0.9, 1.0, 0.5, 1.0)
			var fond := Gradient.new()
			fond.set_color(0, Color(1, 1, 1, 0))
			fond.add_point(0.3, Color(1, 1, 1, 1))
			fond.add_point(0.7, Color(1, 1, 1, 0.2))
			fond.set_color(fond.get_point_count() - 1, Color(1, 1, 1, 0))
			luc.color_ramp = fond
			luc.z_index = 40
			var sans_ombre := CanvasItemMaterial.new()
			sans_ombre.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED    # elles brillent malgré le voile de la nuit
			sans_ombre.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
			luc.material = sans_ombre
			luc.position = joueur.position
			add_child(luc)
			_souk_nuit.append(luc)
			_lucioles = luc
	for l in LUMIERES_NUIT.get(region, []):
		if not ile.lieux.has(l[0]):
			continue
		var p := _pres_libre(l[0], l[1], l[2])
		if l[5] != "":
			var s := _sprite_tuile(l[5])
			s.position = p
			entites.add_child(s)
			_souk_nuit.append(s)
		var lum := _lumiere_nuit(p + Vector2(0, -16), l[3], l[4])
		if region == "septmers" and l[0] == "phare":    # le phare respire, lentement
			var tw := lum.create_tween().set_loops()
			tw.tween_property(lum, "energy", 1.6, 1.4)
			tw.tween_property(lum, "energy", 0.5, 1.4)
	if region == "nordhal":
		_aurore()
	if PNJ_NUIT_ILLGARDE.has(region):
		var f: Dictionary = PNJ_NUIT_ILLGARDE[region]
		if ile.lieux.has(f["lieu"][0]):
			var h = Pnj.new()
			h.donnees = f
			h.ile = ile
			h.position = _pres_libre(f["lieu"][0], int(f["lieu"][1]), int(f["lieu"][2]))
			h.maison = h.position
			entites.add_child(h)
			habitants.append(h)
			_souk_nuit.append(h)
	var b: Array = BETES_NUIT.get(region, [])
	if b.size() > 0 and fiches_creatures.has(b[0]) and ile.lieux.has(b[1]):
		for k in 2:
			var c = Creature.new()
			c.fiche = fiches_creatures[b[0]]
			c.ile = ile
			c.niveau = randi_range(c.fiche["niveaux"][0], c.fiche["niveaux"][1])
			c.position = _pres_libre(b[1], int(b[2]) - 5 + k * 10, int(b[3]))
			c.gite = c.position
			entites.add_child(c)
			sauvages.append(c)
			_souk_nuit.append(c)


var _lucioles: CPUParticles2D = null


## L'aurore du Guet du Nord : trois voiles verts et mauves qui ondulent en haut de l'écran, la nuit.
func _aurore() -> void:
	var couche := CanvasLayer.new()
	couche.layer = 0
	var taille := get_viewport().get_visible_rect().size
	for k in 3:
		var v := Polygon2D.new()
		var pts := PackedVector2Array()
		var haut := 30.0 + k * 34.0
		for i in 17:
			pts.append(Vector2(taille.x * i / 16.0, haut + sin(i * 0.9 + k) * 18.0))
		for i in range(16, -1, -1):
			pts.append(Vector2(taille.x * i / 16.0, haut + 70.0 + sin(i * 0.7 + k * 2.0) * 22.0))
		v.polygon = pts
		v.color = [Color(0.3, 1.0, 0.6, 0.16), Color(0.5, 0.9, 1.0, 0.12), Color(0.8, 0.5, 1.0, 0.1)][k]
		var mat := CanvasItemMaterial.new()
		mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		v.material = mat
		couche.add_child(v)
		var tw := v.create_tween().set_loops()
		tw.tween_property(v, "position:x", 40.0 * (1 - 2 * (k % 2)), 6.0 + k)
		tw.tween_property(v, "position:x", -40.0 * (1 - 2 * (k % 2)), 6.0 + k)
	add_child(couche)
	_souk_nuit.append(couche)


# ------------------------------------------------------------------ La pousse des Exilés

## Au pied de l'Aïeul, la graine de Loïg : une pousse, puis, après une demi-heure de jeu, un jeune arbre
## au ruban rouge. Elle reste pour toujours.
const POUSSE_GRANDIT := 1800
var _pousse: Sprite2D = null


func _poser_pousse() -> void:
	if _pousse != null:
		_pousse.queue_free()
		_pousse = null
	if region != "elenwe" or int(quetes.get("graines_plantees", 0)) < 1 or not ile.lieux.has("vieil_arbre"):
		return
	var grand: bool = float(quetes.get("temps_jeu", 0.0)) - float(quetes.get("pousse_t", 0)) >= POUSSE_GRANDIT
	_pousse = _sprite_tuile("arbre_exiles" if grand else "pousse_exiles")
	_pousse.position = _pres_libre("vieil_arbre", -3, 1)
	entites.add_child(_pousse)


# ------------------------------------------------------------------ Les lanternes jumelles de Loïg

## Trois lanternes des Exilés, à allumer là où les cogues sont passées ; allumées, elles brillent chaque nuit.
const JUMELLES := ["sablerive", "septmers", "orvent"]
var _jumelle: Sprite2D = null


func _poser_jumelle() -> void:
	if _jumelle != null:
		_jumelle.queue_free()
		_jumelle = null
	if not region in JUMELLES:
		return
	var allumee := quetes.has("jumelle_" + region)
	if not allumee and int(quetes.get("lanternes_loig", 0)) != 1:
		return
	var p := Vector2.INF
	match region:
		"sablerive":
			if ile.lieux.has("bout_quai"):
				p = Vector2(ile.lieux["bout_quai"] + Vector2i(-2, 0)) * ile.T + Vector2(16, 6)
		"septmers":
			if ile.lieux.has("greves"):
				p = _pres_libre("greves", 0, -3)
		"orvent":
			if _borne_cogue != null:
				p = _borne_cogue.position + Vector2(30, 2)
	if p == Vector2.INF:
		return
	_jumelle = _sprite_tuile("lanterne_quai" if allumee else "lanterne_quai_eteinte")
	_jumelle.position = p
	entites.add_child(_jumelle)


func _pres_jumelle() -> bool:
	return _jumelle != null and dedans == null and not quetes.has("jumelle_" + region) \
		and joueur.position.distance_to(_jumelle.position) < 40.0


func _allumer_jumelle() -> void:
	quetes["jumelle_" + region] = 1
	quetes["lanternes_allumees"] = int(quetes.get("lanternes_allumees", 0)) + 1
	_jumelle.texture = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://assets/tuiles/lanterne_quai.png")))
	if est_nuit():
		_lumiere_nuit(_jumelle.position + Vector2(0, -22), Color(1.0, 0.74, 0.4), 0.7)
	Style.jouer("quete", -4.0)
	var n := int(quetes["lanternes_allumees"])
	hud.dire("La lanterne jumelle s'allume. %s" % ("Trois étoiles basses : Loïg doit le savoir." if n >= 3 else "%d sur 3." % n), "quete")
	sauver()


# ------------------------------------------------------------------ La veillée de la Sans-Retour (Orvent)

## Une nuit sur trois, une fois la lanterne jumelle allumée à la borne des bergers : le clan veille en cercle
## autour de la borne (Aëla, Korrun, Ysmé, Tavi), un petit feu, des poignées d'herbe déposées.
const VEILLEURS_SR := ["aela", "korrun", "ysme", "tavi"]


func _veillee_sans_retour() -> void:
	if _borne_cogue == null or not quetes.has("jumelle_orvent"):
		return
	if int(float(quetes.get("temps_jeu", 0.0)) / (JOUR_SECONDES + NUIT_SECONDES)) % 3 != 0 and not quetes.has("veillee_sr_forcee"):
		return
	quetes["veillee_sr"] = 1
	var c: Vector2 = _borne_cogue.position + Vector2(0, 44)
	var veilleurs: Array = habitants.filter(func(h): return h.donnees["id"] in VEILLEURS_SR)
	for k in veilleurs.size():
		var h = veilleurs[k]
		h.set_meta("maison_jour", h.maison)
		# un demi-cercle ouvert vers la borne : de la droite à la gauche, en passant par le bas
		h.position = c + Vector2.from_angle(k * PI / maxf(1, veilleurs.size() - 1)) * Vector2(120, 64)
		h.maison = h.position
	for k in 5:    # les poignées d'herbe au pied de la borne
		var s := _sprite_tuile("orvent_herbe")
		s.scale = Vector2(0.5, 0.5)
		s.position = _borne_cogue.position + Vector2(-16 + k * 8, 6 + (k % 2) * 3)
		entites.add_child(s)
		_souk_nuit.append(s)
	var feu := _sprite_tuile("orvent_foyer")
	feu.scale = Vector2(0.7, 0.7)
	feu.position = c
	entites.add_child(feu)
	_souk_nuit.append(feu)
	_lumiere_nuit(feu.position + Vector2(0, -6), Color(1.0, 0.62, 0.3), 0.9)


func _fin_veillee_sans_retour() -> void:
	quetes.erase("veillee_sr")
	for h in habitants:
		if h.has_meta("maison_jour"):
			h.maison = h.get_meta("maison_jour")
			h.position = h.maison
			h.remove_meta("maison_jour")


# ------------------------------------------------------------------ Le souffle des phares

## Maïwenn apprend à lire le rythme des flammes de port ; la nuit, quatre secondes devant une flamme
## suffisent à reconnaître son souffle, gardé ensuite dans l'onglet Routes du journal.
const SOUFFLES := {
	"septmers": ["le phare de Varech", "deux temps lents, comme une poitrine endormie"],
	"sablerive": ["la lanterne du quai de Sablerive", "trois éclats brefs et un long, le signal des caravanes"],
	"hurlante": ["la lanterne des Exilés, à Ambiosse", "une flamme qui ne bat pas : têtue, celle qu'on ne laisse jamais s'éteindre"]}
var _souffle_ambiosse := Vector2.INF
var _souffle_t := 0.0


func _source_souffle() -> Vector2:
	match region:
		"septmers":
			return ile.lieu("phare", 0, 0)
		"sablerive":
			return _lanterne.position if _lanterne != null and int(quetes.get("lanterne", 0)) == 2 else Vector2.INF
		"hurlante":
			return _souffle_ambiosse if _souk_nuit_ouvert else Vector2.INF
	return Vector2.INF


func _lire_souffle(delta: float) -> void:
	if int(quetes.get("souffles_appris", 0)) < 1 or not SOUFFLES.has(region) or quetes.has("souffle_" + region) \
			or not est_nuit() or dedans != null or combat != null or dialogue.visible:
		_souffle_t = 0.0
		return
	var p := _source_souffle()
	if p == Vector2.INF or joueur.position.distance_to(p) > 130.0:
		_souffle_t = 0.0
		return
	_souffle_t += delta
	if _souffle_t < 4.0:
		return
	quetes["souffle_" + region] = 1
	quetes["souffles"] = int(quetes.get("souffles", 0)) + 1
	Style.jouer("quete", -6.0)
	hud.dire("Souffle reconnu — %s : %s." % SOUFFLES[region], "journal")
	sauver()


func _page_souffles() -> String:
	if int(quetes.get("souffles_appris", 0)) < 1:
		return ""
	var t := "\n[b]Souffles des phares[/b] (appris de Maïwenn)\n"
	for r in SOUFFLES:
		if quetes.has("souffle_" + r):
			t += "[color=#e8c27a]%s[/color] — %s\n" % SOUFFLES[r]
		else:
			t += "[color=#9a8f78]? %s — à lire, une nuit, devant sa flamme[/color]\n" % SOUFFLES[r][0]
	return t


# ------------------------------------------------------------------ Le bocal de lucioles

## Avec le filet de Saule, une nuit sous la Sylve, immobile dans l'essaim : le bocal se remplit.
## Ensuite, chaque nuit et partout, une petite lumière suit le héros (elle éclaire, rien de plus).
var _bocal_t := 0.0
var _bocal_pos := Vector2.ZERO


func _remplir_bocal(delta: float) -> void:
	if int(quetes.get("filet_lucioles", 0)) < 1 or int(quetes.get("bocal_lucioles", 0)) >= 1 \
			or not est_nuit() or dedans != null or combat != null or dialogue.visible:
		_bocal_t = 0.0
		return
	if joueur.position.distance_to(_bocal_pos) > 2.0:    # elles n'entrent que si l'on ne bouge plus
		_bocal_pos = joueur.position
		_bocal_t = 0.0
		return
	_bocal_t += delta
	if _bocal_t < 5.0:
		return
	quetes["bocal_lucioles"] = 1
	_lumiere_bocal()
	Style.jouer("quete", -4.0)
	hud.dire("Les lucioles entrent une à une dans le bocal. Il luit doucement contre ta hanche.", "veilleuse")
	sauver()


func _lumiere_bocal() -> void:
	var l := PointLight2D.new()
	l.texture = _texture_halo()
	l.texture_scale = 0.8
	l.color = Color(0.85, 1.0, 0.55)
	l.energy = 0.9
	l.position = Vector2(8, -6)    # à la hanche
	joueur.add_child(l)
	_souk_nuit.append(l)
	var tw := l.create_tween().set_loops()    # le bocal respire, comme les lucioles dedans
	tw.tween_property(l, "energy", 0.65, 1.4).set_trans(Tween.TRANS_SINE)
	tw.tween_property(l, "energy", 0.95, 1.4).set_trans(Tween.TRANS_SINE)


# ------------------------------------------------------------------ La veillée du ranch

## La nuit, sur La Hurlante : un feu au milieu du pré, les bêtes du ranch qui dorment en rond autour,
## et Ewen, le commis, qui raconte ce qu'il a vu en chemin (une région que le héros a visitée).
const RECITS_EWEN := {
	"sablerive": "À Sablerive, j'ai vu un marchand vendre du sable à un autre marchand. Les deux avaient l'air contents.",
	"nefra": "L'eau de Néfra a un goût de pierre et de lune. Les bêtes l'ont bue sans me demander mon avis.",
	"orvent": "Les centaures d'Orvent m'ont appris à siffler. Les bêtes, elles, ont appris à ne pas répondre.",
	"elenwe": "Sous la Sylve, j'ai parlé tout bas sans savoir pourquoi. L'Aïeul écoute, je crois.",
	"khazdur": "À Khazdur, un nain m'a demandé si je savais porter. J'ai dit oui. J'ai encore mal au dos.",
	"azurea": "À Azuréa, même les fontaines ont l'air de lire.",
	"nordhal": "Au Guet du Nord, il faisait si froid que mes histoires gelaient avant de sortir.",
	"septmers": "Chez la Houle, ils touchent une planche pour la chance. J'ai touché aussi. On ne sait jamais.",
	"conclave": "Au Conclave, tout le monde parle en même temps, et personne ne lève la voix.",
	"marches": "Dans les marches, je n'ai pas raconté d'histoires. Personne n'en avait envie."}
var _feu_ranch: Node2D = null
var _veillee_dite := false


func _veillee_ranch() -> void:
	if ranch_lieu == null or _ranch_betes.is_empty():
		return
	var centre: Vector2 = ranch_lieu.centre_px()
	_feu_ranch = _sprite_tuile("orvent_foyer")
	_feu_ranch.position = centre
	entites.add_child(_feu_ranch)
	_souk_nuit.append(_feu_ranch)
	_lumiere_nuit(centre + Vector2(0, -6), Color(1.0, 0.62, 0.3), 1.1)
	var n := _ranch_betes.size()
	for k in n:    # en rond, à distance du feu, chacune tournée vers lui
		var p: Vector2 = centre + Vector2.from_angle(k * TAU / n + 0.3) * Vector2(74, 46)
		var b = _ranch_betes[k]
		b.position = p if ile.marchable_px(p) else centre + Vector2(0, 40)
		b.gite = b.position
		b.au_feu = true
		var vers: Vector2 = centre - b.position    # tournée vers le feu (0 haut, 1 gauche, 2 bas, 3 droite)
		b.direction = (3 if vers.x > 0 else 1) if absf(vers.x) > absf(vers.y) else (2 if vers.y > 0 else 0)
	for h in habitants:
		if h.donnees["id"] == "ewen" and not h.suit:
			h.position = centre + Vector2(40, -14)
	_veillee_dite = false


func _fin_veillee_ranch() -> void:
	_feu_ranch = null    # le sprite part avec les choses de la nuit
	if ranch_lieu != null:
		for b in _ranch_betes:
			b.gite = ranch_lieu.centre_px()
			b.au_feu = false
		for h in habitants:
			if h.donnees["id"] == "ewen" and not h.suit:
				h.position = h.maison


func _vivre_veillee() -> void:
	if _feu_ranch == null or _veillee_dite or dedans != null or dialogue.visible \
			or joueur.position.distance_to(_feu_ranch.position) > 90.0:
		return
	_veillee_dite = true
	var vues: Array = RECITS_EWEN.keys().filter(func(r): return quetes.has("region_" + r))
	var recit := "Un jour, tu me raconteras l'Illgarde, et moi je la raconterai aux bêtes."
	if not vues.is_empty():
		recit = RECITS_EWEN[vues[int(float(quetes.get("temps_jeu", 0.0)) / 300.0) % vues.size()]]
	hud.dire("Ewen, au coin du feu : « %s »" % recit, "quete")


# ------------------------------------------------------------------ La borne des bergers (Orvent)

## Une lecture au dehors : la borne où les familles des Exilés se sont arrêtées avant la mer.
const BORNE_COGUE := [0, 0, "cogue_borne", "La borne des bergers"]
var _borne_cogue: Sprite2D = null


func _poser_borne_cogue() -> void:
	if _borne_cogue != null:
		_borne_cogue.queue_free()
		_borne_cogue = null
	if region != "orvent" or not ile.lieux.has("foyer"):
		return
	_borne_cogue = _sprite_tuile("borne_ancienne")
	_borne_cogue.position = _pres_libre("foyer", -3, 7)
	entites.add_child(_borne_cogue)


func _pres_borne_cogue() -> bool:
	return _borne_cogue != null and dedans == null and joueur.position.distance_to(_borne_cogue.position) < 44.0


# ------------------------------------------------------------------ La marée basse de Sablerive

## La nuit, la mer se retire au sud du quai : du sable mouillé sur l'eau du bord, des flaques à
## coquillages qu'on fouille depuis la grève, et la carcasse d'une barque dont le coffre ne sert qu'une fois.
var _flaques: Array = []          # Sprite2D
var _coffre_barque: Sprite2D = null


## Sablerive : au sud du quai, une barque. Les Sept Mers : autour des grèves, l'épave de la Mouette-Grise.
func _maree_basse() -> void:
	_flaques.clear()
	_coffre_barque = null
	_epave = null
	var houle := region == "septmers"
	var q: Vector2 = ile.lieu("greves" if houle else "quai", 0, 0)
	var c0 := Vector2i(q / ile.T)
	var bord: Array = []    # cases d'eau qui touchent le sable (au sud du quai ; autour des grèves)
	for dy in range(0 if houle else 1, 26):
		for dx in range(-24, 25):
			var x := c0.x + dx
			var y := c0.y + dy
			if not ile.dans(x, y) or ile.sol[ile.idx(x, y)] != Ile.Sol.EAU:
				continue
			for v in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if ile.dans(x + v.x, y + v.y) and (ile.sol[ile.idx(x + v.x, y + v.y)] == Ile.Sol.SABLE
						or (houle and ile.sol[ile.idx(x + v.x, y + v.y)] != Ile.Sol.EAU)):    # la Houle : grève de galets
					bord.append(Vector2i(x, y))
					break
	if houle and not bord.is_empty():    # la mer, pas les mares : seulement le rivage le plus au sud
		var bas: int = bord.map(func(c): return c.y).max()
		bord = bord.filter(func(c): return c.y >= bas - 2)
	if bord.is_empty():
		return
	for c in bord.slice(0, 70):
		var s := _sprite_tuile("sable_mouille")
		s.offset = Vector2(0, 16)    # trié par le haut de la case : tout le monde passe devant
		s.position = Vector2(c) * ile.T + Vector2(16, 0)
		entites.add_child(s)
		_souk_nuit.append(s)
	# Les flaques : quatre, réparties le long du bord découvert.
	for k in 4:
		var c: Vector2i = bord[int((k + 0.5) * bord.size() / 4.0)]
		var pf: Vector2 = Vector2(c) * ile.T + Vector2(16, 20)
		if _flaques.any(func(f): return f.position.distance_to(pf) < 56.0):
			continue    # un rivage court : pas deux flaques l'une sur l'autre
		var f := _sprite_tuile("flaque_greve")
		f.position = pf
		entites.add_child(f)
		_souk_nuit.append(f)
		_flaques.append(f)
	# La barque, sur le sable, au point le plus au sud ; son coffre à côté, tant que la mer ne l'a pas rendu.
	var sud: Vector2i = bord[0]
	for c in bord:
		if c.y > sud.y:
			sud = c
	var greve := sud
	for v in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1)]:
		if ile.dans(sud.x + v.x, sud.y + v.y) and ile.sol[ile.idx(sud.x + v.x, sud.y + v.y)] != Ile.Sol.EAU:
			greve = sud + v
			break
	var b := _sprite_tuile("epave_mouette" if houle else "barque_echouee")
	b.position = Vector2(greve) * ile.T + Vector2(16, 22)
	entites.add_child(b)
	_souk_nuit.append(b)
	if houle:
		_epave = b
	if int(quetes.get("epave_coffre" if houle else "maree_coffre", 0)) == 0:
		_coffre_barque = _sprite_tuile("coffre_caravane")
		_coffre_barque.position = b.position + Vector2(40, 6)
		entites.add_child(_coffre_barque)
		_souk_nuit.append(_coffre_barque)


func _vivre_maree() -> void:
	if (_flaques.is_empty() and _coffre_barque == null) or dedans != null or combat != null or dialogue.visible:
		return
	for f in _flaques.duplicate():
		if not is_instance_valid(f):
			_flaques.erase(f)
		elif joueur.position.distance_to(f.position) < 44.0:
			_flaques.erase(f)
			var tw: Tween = f.create_tween()
			tw.tween_property(f, "modulate:a", 0.35, 0.5)    # fouillée : il ne reste que l'eau
			var gain := "rien que de l'eau froide"
			if Sac.peut_ajouter(quetes, "sac_algue_greve"):
				quetes["sac_algue_greve"] = int(quetes.get("sac_algue_greve", 0)) + 1
				gain = "Algue des grèves × 1"
				if randf() < 0.2:
					var o := _tirer_butin(1.0, true)
					if o != "":
						gain += ", et dans un coquillage : %s" % o
			quetes["flaques_fouillees"] = int(quetes.get("flaques_fouillees", 0)) + 1
			Style.jouer("ramasser", -4.0)
			hud.dire("La flaque : %s." % gain, "sac")
			sauver()
			return
	if _coffre_barque != null and is_instance_valid(_coffre_barque) and joueur.position.distance_to(_coffre_barque.position) < 40.0:
		var houle := region == "septmers"
		quetes["epave_coffre" if houle else "maree_coffre"] = 1
		var pieces := 90 if houle else 70
		quetes["pieces"] = int(quetes.get("pieces", 0)) + pieces
		var o := _tirer_butin(Rarete.BONUS_COFFRE, true)
		var s := _coffre_barque
		_coffre_barque = null
		var tw := s.create_tween()
		tw.tween_property(s, "modulate:a", 0.0, 0.6)
		tw.tween_callback(s.queue_free)
		Style.jouer("quete", -2.0)
		hud.dire("Le coffre %s ! %d pièces%s. La mer ne le rendra pas deux fois." % ["de la Mouette-Grise" if houle else "de la barque",
			pieces, (", " + o) if o != "" else ""], "quete")
		sauver()


## L'épave de la Mouette-Grise : on l'examine (le banc de nage, onze noms gravés).
const EPAVE_LIRE := [0, 0, "epave_noms", "Le banc de nage de la Mouette-Grise"]
var _epave: Sprite2D = null


func _pres_epave() -> bool:
	return _epave != null and is_instance_valid(_epave) and dedans == null and joueur.position.distance_to(_epave.position) < 56.0


# ------------------------------------------------------------------ La lunette de Soraya

func _etapes_lunette() -> Array:
	var tex := func(f: String) -> Texture2D:
		return ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://assets/decor/%s.png" % f)))
	return ScenesOvox.lunette(donnees, tex.call("matriarche_loin"), tex.call("lunette_cache"))


func _regarder_lunette() -> void:
	await _cinematique(_etapes_lunette(), "aventure")
	quetes["lunette_vue"] = 1
	quetes["matriarche_vue"] = int(quetes.get("matriarche_vue", 0)) + 1
	sauver()


## Avec la lunette, la première nuit passée dehors dans une région, on y reconnaît sa constellation.
var _ciel_t := 0.0

func _lire_le_ciel(delta: float) -> void:
	if int(quetes.get("lunette", 0)) < 1 or not Quetes.CONSTELLATIONS.has(region) \
			or int(quetes.get("constellation_" + region, 0)) == 1:
		return
	if not est_nuit() or dedans != null or combat != null or dialogue.visible:
		_ciel_t = 0.0
		return
	_ciel_t += delta
	if _ciel_t < 6.0:
		return
	quetes["constellation_" + region] = 1
	quetes["constellations"] = int(quetes.get("constellations", 0)) + 1
	Style.jouer("quete", -8.0)
	hud.dire("À la lunette, tu reconnais %s (J : journal)." % Quetes.CONSTELLATIONS[region][0], "journal")
	sauver()


func grand_vent() -> bool:
	return region == "sablerive" and _vent_dunes < 0.0


func _vent_des_dunes(delta: float, z: int) -> void:
	if _vent_dunes == 0.0:
		_vent_dunes = randf_range(60.0, 110.0)
	var dunes: bool = z == Ile.Zone.DUNES
	if _vent_dunes > 0.0:
		_vent_dunes = maxf(0.001, _vent_dunes - delta)
		if _vent_dunes <= 0.001:
			_vent_dunes = -randf_range(40.0, 55.0)
			if dunes:
				hud.dire("Le grand vent se lève sur les dunes. Écoute : le sable se met à chanter.", "lieu")
				Style.jouer("lieu", -8.0)
	else:
		_vent_dunes += delta
		if _vent_dunes >= 0.0:
			_vent_dunes = randf_range(90.0, 150.0)
			if dunes:
				hud.dire("Le vent retombe. Les dunes se taisent.", "lieu")
	_souffle(grand_vent() and dunes)
	_vivre_cretes(delta)
	_vivre_chantesable()


## Un voile de sable léger, en travers de l'écran : rien à voir avec les tempêtes du Grand Erg.
func _souffle(oui: bool) -> void:
	if _voile_vent == null:
		_voile_vent = Node2D.new()
		var sable := CPUParticles2D.new()
		sable.amount = 110
		sable.lifetime = 2.2
		sable.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		# Dans le monde, comme la tempête : les grains ne suivent pas le héros.
		sable.emission_rect_extents = Vector2(15, 190)
		sable.direction = Vector2(-1, 0.08)
		sable.spread = 4.0
		sable.initial_velocity_min = 210.0
		sable.initial_velocity_max = 320.0
		sable.gravity = Vector2.ZERO
		sable.scale_amount_min = 1.0
		sable.scale_amount_max = 2.0
		sable.color = Color(0.98, 0.9, 0.7, 0.6)
		sable.emitting = false
		sable.z_index = 45
		_voile_vent.add_child(sable)
		add_child(_voile_vent)
	var p: CPUParticles2D = _voile_vent.get_child(0)
	p.position = joueur.position + Vector2(340, 0)
	if p.emitting != oui:
		p.emitting = oui


func _vivre_cretes(delta: float) -> void:
	if _cretes.is_empty() or int(quetes.get("chant_dunes", 0)) != 1 or dedans != null or combat != null or dialogue.visible:
		return
	var ici: Array = []
	for c in _cretes:
		if not quetes.has(c[1]) and joueur.position.distance_to(c[0].position) < 40.0:
			ici = c
	if ici.is_empty():
		_ecoute = 0.0
		_crete_muette = ""
		return
	if not grand_vent():
		if _crete_muette != ici[1]:
			_crete_muette = ici[1]
			hud.dire("Le roseau pend, immobile. Le sable se tait : reviens quand le grand vent souffle.", "journal")
		return
	if joueur.position.distance_to(_ecoute_pos) > 2.0:    # on écoute sans bouger
		_ecoute_pos = joueur.position
		_ecoute = 0.0
		return
	_ecoute += delta
	if _ecoute < ECOUTE_SECONDES:
		return
	_ecoute = 0.0
	quetes[ici[1]] = 1
	var n := int(quetes.get("cretes_ecoutees", 0)) + 1
	quetes["cretes_ecoutees"] = n
	var k := int(String(ici[1]).right(1)) - 1
	Style.jouer("quete", -10.0)
	var s: Sprite2D = ici[0]
	var tw := s.create_tween()
	tw.tween_property(s, "modulate", Color(1.5, 1.5, 1.8), 0.3)
	tw.tween_property(s, "modulate", Color.WHITE, 0.8)
	if n < 3:
		hud.dire("%s (%d/3)" % [MOTS_CRETES[k], n], "journal")
	else:
		quetes["chant_dunes"] = 2
		hud.dire("Quête accomplie : Le chant des dunes. Sous la crête, le sable se soulève.", "quete")
		_lire([0, 0, "chant_dunes", "Le chant des dunes"])
		_chantesable_sort(s.position)
	sauver()


## Le Chantesable : il ne sort que par grand vent, une fois le chant écouté, et replonge quand le vent tombe.
func _vivre_chantesable() -> void:
	if int(quetes.get("chant_dunes", 0)) != 2 or combat != null:
		return
	if grand_vent():
		if not _chant_sorti and not _cretes.is_empty():
			_chantesable_sort(_cretes[randi() % _cretes.size()][0].position)
	else:
		_chant_sorti = false
		if _chantesable != null and is_instance_valid(_chantesable):
			sauvages.erase(_chantesable)
			_chantesable.queue_free()
		_chantesable = null


func _chantesable_sort(ou: Vector2) -> void:
	if not fiches_creatures.has("chantesable") or (_chantesable != null and is_instance_valid(_chantesable)):
		return
	var c = Creature.new()
	c.fiche = fiches_creatures["chantesable"]
	c.ile = ile
	c.niveau = randi_range(c.fiche["niveaux"][0], c.fiche["niveaux"][1])
	c.position = ou + Vector2(30, 24)
	c.gite = c.position
	entites.add_child(c)
	sauvages.append(c)
	_chantesable = c
	_chant_sorti = true


# ------------------------------------------------------------------ Les jarres de Mansour

## Là où la tempête les a roulées : dunes du nord-est, pied des Dents Rouges, steppe du sud.
const JARRES := [Vector2(0.82, 0.2), Vector2(0.34, 0.42), Vector2(0.5, 0.88)]
const MOTS_JARRES := ["Une jarre à demi ensevelie, le sceau indigo intact. Ça sent le cumin jusqu'ici.",
	"Coincée contre la roche rouge, sans une fêlure. Le potier de Mansour connaît son métier.",
	"La dernière, couchée dans l'herbe sèche. Une gerboise s'en servait d'abri ; elle te regarde, vexée."]
var _jarres: Array = []    # [Sprite2D, cle]


func _poser_jarres() -> void:
	for j in _jarres:
		j[0].queue_free()
	_jarres.clear()
	if region != "sablerive" or int(quetes.get("jarres", 0)) != 1:
		return
	for k in JARRES.size():
		var cle := "jarre%d" % (k + 1)
		if quetes.has(cle):
			continue
		var s := _sprite_tuile("jarre_epices")
		s.position = _case_libre_pres(JARRES[k])
		entites.add_child(s)
		_jarres.append([s, cle])


func _vivre_jarres() -> void:
	if _jarres.is_empty() or dedans != null or combat != null or dialogue.visible:
		return
	for j in _jarres.duplicate():
		if joueur.position.distance_to(j[0].position) < 36.0:
			var k := int(String(j[1]).right(1)) - 1
			quetes[j[1]] = 1
			quetes["jarres_trouvees"] = int(quetes.get("jarres_trouvees", 0)) + 1
			_jarres.erase(j)
			var s: Sprite2D = j[0]
			var tw := s.create_tween()
			tw.tween_property(s, "position:y", s.position.y - 10.0, 0.25)
			tw.parallel().tween_property(s, "modulate:a", 0.0, 0.4)
			tw.tween_callback(s.queue_free)
			Style.jouer("ramasser", -4.0)
			var n := int(quetes["jarres_trouvees"])
			hud.dire("%s (%d/3)%s" % [MOTS_JARRES[k], n, "  Retourne voir Mansour, au souk." if n >= 3 else ""], "journal")
			sauver()
			return


# ------------------------------------------------------------------ La malle de la caravane perdue

## Le cinquième conte de Nassim : au bout des dunes du nord-est, la malle cerclée de cuivre. De jour, le
## sable la recouvre et l'on ne voit rien ; de nuit, le cuivre rend la lumière des étoiles.
const MALLE := Vector2(0.88, 0.1)
var _malle: Sprite2D = null
var _malle_lueur: PointLight2D = null
var _malle_jour_dit := false


func _poser_malle() -> void:
	if _malle != null:
		_malle.queue_free()
		_malle = null
	if region != "sablerive" or int(quetes.get("malle_perdue", 0)) != 1 or int(quetes.get("malle_trouvee", 0)) >= 1:
		return
	_malle = _sprite_tuile("coffre_caravane")
	_malle.position = _case_libre_pres(MALLE)
	entites.add_child(_malle)
	_malle_lueur = PointLight2D.new()
	_malle_lueur.texture = _texture_halo()
	_malle_lueur.color = Color("ffd08a")
	_malle_lueur.energy = 0.9
	_malle_lueur.texture_scale = 0.6
	_malle_lueur.position = Vector2(0, -12)
	_malle.add_child(_malle_lueur)


func _texture_halo() -> GradientTexture2D:
	var g := GradientTexture2D.new()
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(0.5, 0.0)
	g.gradient = Gradient.new()
	g.gradient.set_color(0, Color(1, 1, 1, 1))
	g.gradient.set_color(1, Color(1, 1, 1, 0))
	return g


func _vivre_malle() -> void:
	if _malle == null or dedans != null or combat != null or dialogue.visible:
		return
	var nuit: bool = est_nuit()
	_malle.visible = nuit    # de jour, le désert ment
	_malle_lueur.energy = 0.7 + 0.3 * sin(_horloge * 2.4) if nuit else 0.0
	var pres: bool = joueur.position.distance_to(_malle.position) < 40.0
	if not pres:
		_malle_jour_dit = false
		return
	if not nuit:
		if not _malle_jour_dit:
			_malle_jour_dit = true
			hud.dire("Le sable est lisse, rien ne brille. « De jour, le désert ment. » Reviens de nuit.", "journal")
		return
	quetes["malle_trouvee"] = 1
	var gain := 90
	quetes["pieces"] = int(quetes.get("pieces", 0)) + gain
	var objets := {}    # deux tirages ; deux fois le même objet se dit « 2 × »
	for k in 2:
		var o := _tirer_butin(Rarete.BONUS_COFFRE, true)
		if o != "":
			objets[o] = int(objets.get(o, 0)) + 1
	var trouve := ["%d pièces" % gain]
	for o in objets:
		trouve.append(o if objets[o] == 1 else "2 × %s" % o)
	var s := _malle
	_malle = null
	var tw := s.create_tween()
	tw.tween_property(s, "modulate:a", 0.0, 0.6)
	tw.tween_callback(s.queue_free)
	Style.jouer("quete", -2.0)
	hud.dire("La malle perdue ! %s." % ", ".join(trouve), "quete")
	sauver()


## Bodrik grave une rune sur l'arme portée, contre deux éclats d'arcanium : une fois, pour toujours.
func _graver_rune() -> void:
	var arme: String = aventurier_etat.get("porte", {}).get("arme", "")
	if arme == "":
		hud.dire("Bodrik : « Une rune sur rien, ça ne tient pas. Reviens une arme à la main. »", "quete")
		return
	if int(quetes.get("sac_arcanium", 0)) < 2:
		return
	quetes["sac_arcanium"] = int(quetes["sac_arcanium"]) - 2
	if int(quetes["sac_arcanium"]) <= 0:
		quetes.erase("sac_arcanium")
	aventurier_etat["rune_bodrik"] = arme
	quetes["rune_gravee"] = 1
	Style.jouer("coup", -4.0)
	hud.dire("Bodrik grave sa rune à la lueur du feu : %s, +%d en attaque." % [Equipement.nom(aventurier_etat, arme), Equipement.RUNE_BODRIK], "quete")
	sauver()


# ------------------------------------------------------------------ La grève des centaures

const GREVE := Vector2(0.82, 0.85)        # la grève du sud, que Rahim laisse à la harde des Collines
const BUT_GREVE := Vector2(0.76, 0.95)    # le fanion, au bout de la grève
const VITESSE_YSELLE := 96.0              # un peu moins que l'aventurier : il faut courir droit pour gagner
const HARDE := [
	["harde_alezan", "Corvel", "homme", "alezan", "ch_courte", Vector2(-80, -36)],
	["harde_gris", "Maëra", "femme", "gris", "ch_tresse", Vector2(70, -56)],
	["harde_noir", "Tobbe", "homme", "noir", "ch_longue", Vector2(-30, 76)],
]
var _greve: Array = []
var _yselle_greve = null
var _fanion_greve: Sprite2D = null
var _course_greve := -1.0                 # secondes depuis le départ ; -1 : pas de course
var _chemin_greve: Array = []             # le chemin d'Yselle jusqu'au fanion : elle contourne les falaises, comme toi
var _chrono_greve: Label = null


## Trois nuits : celle où le message est remis, puis les deux arrivées suivantes à Sablerive.
func _poser_greve(compter: bool) -> void:
	if region != "sablerive" or int(quetes.get("message_yselle", 0)) != 2 or not _greve.is_empty():
		return
	if compter:
		quetes["greve_nuits"] = int(quetes.get("greve_nuits", 0)) + 1
	else:
		quetes["greve_nuits"] = maxi(1, int(quetes.get("greve_nuits", 0)))
	if int(quetes["greve_nuits"]) > 3:
		return    # la harde est rentrée aux Collines
	var base := _case_libre_pres(GREVE)
	var y = Pnj.new()
	y.donnees = {"id": "yselle_greve", "nom": "Yselle", "role": "relayeuse centaure d'Orvent", "rayon": 0,
		"apparence": INVITES_FEU[1][0]["apparence"].duplicate()}
	y.ile = ile
	y.position = base
	y.maison = base
	entites.add_child(y)
	habitants.append(y)
	_greve.append(y)
	_yselle_greve = y
	for c in HARDE:
		var h = Pnj.new()
		h.donnees = {"id": c[0], "nom": c[1], "role": "centaure de la harde des Collines", "rayon": 1,
			"apparence": {"sexe": c[2], "classe": "archer", "peau": "olive", "coiffure": c[4], "cheveux": "chestnut",
				"yeux": "green", "barbe": "", "tenue": "forest", "style": "normale", "fantaisie": "", "centaure": c[3]}}
		h.ile = ile
		h.position = base + c[5]
		h.maison = h.position
		entites.add_child(h)
		habitants.append(h)
		_greve.append(h)
	_fanion_greve = _sprite_tuile("fanion_greve")
	_fanion_greve.position = _case_libre_pres(BUT_GREVE)
	entites.add_child(_fanion_greve)


## Un chemin praticable d'un point à un autre (cases libres pour l'aventurier, falaises contournées).
func _chemin_praticable(a: Vector2, b: Vector2) -> Array:
	var g := AStarGrid2D.new()
	g.region = Rect2i(0, 0, ile.W, ile.H)
	g.cell_size = Vector2(ile.T, ile.T)
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.update()
	for y in ile.H:
		for x in ile.W:
			g.set_point_solid(Vector2i(x, y), not joueur._libre(Vector2(x, y) * ile.T + Vector2(16, 22)))
	var ca := Vector2i(a / float(ile.T))
	var cb := Vector2i(b / float(ile.T))
	g.set_point_solid(ca, false)
	g.set_point_solid(cb, false)
	var pts: Array = []
	for id in g.get_id_path(ca, cb, true):
		pts.append(Vector2(id) * ile.T + Vector2(16, 22))
	return pts


func _depart_course_greve() -> void:
	_course_greve = 0.0
	_yselle_greve.maison = _yselle_greve.position
	_chemin_greve = _chemin_praticable(_yselle_greve.position, _fanion_greve.position)
	if _chrono_greve == null:
		_chrono_greve = Label.new()
		_chrono_greve.set_meta("chiffres", true)
		_chrono_greve.add_theme_font_size_override("font_size", 30)
		_chrono_greve.add_theme_color_override("font_color", Color("f3dc8e"))
		_chrono_greve.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
		_chrono_greve.add_theme_constant_override("outline_size", 6)
		_chrono_greve.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		_chrono_greve.offset_left = -120
		_chrono_greve.offset_right = 120
		_chrono_greve.offset_top = 64
		_chrono_greve.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hud.add_child(_chrono_greve)
	_chrono_greve.visible = true
	Style.jouer("quete", -6.0)
	hud.dire("Jusqu'au fanion vert, au bout de la grève ! Yselle part au galop.", "lieu")


## La course : Yselle file droit vers le fanion ; le premier qui le touche gagne.
func _vivre_course_greve(delta: float) -> void:
	if _course_greve < 0.0 or _yselle_greve == null or _fanion_greve == null:
		return
	if dialogue.visible or combat != null:
		return
	_course_greve += delta
	_chrono_greve.text = "%.1f s" % _course_greve
	var but: Vector2 = _fanion_greve.position
	while _chemin_greve.size() > 1 and _yselle_greve.position.distance_to(_chemin_greve[0]) < 4.0:
		_chemin_greve.pop_front()
	var v: Vector2 = (_chemin_greve[0] if not _chemin_greve.is_empty() else but) - _yselle_greve.position
	_yselle_greve.pause = 1.0
	_yselle_greve.perso.marche = true
	if absf(v.x) > absf(v.y):
		_yselle_greve.perso.direction = 3 if v.x > 0.0 else 1
	else:
		_yselle_greve.perso.direction = 2 if v.y > 0.0 else 0
	_yselle_greve.position += v.limit_length(VITESSE_YSELLE * delta)
	var gagne: bool = joueur.position.distance_to(but) < 40.0
	var perdu: bool = _yselle_greve.position.distance_to(but) < 30.0
	if not gagne and not perdu:
		return
	_course_greve = -1.0
	_chrono_greve.visible = false
	_yselle_greve.perso.marche = false
	if gagne:
		quetes["course_greve"] = 2
		quetes["course_greve_gagnee"] = 1
		Style.jouer("quete", -2.0)
		hud.dire("Le fanion, le premier ! Derrière toi, Yselle éclate de rire et toute la harde frappe des sabots.", "quete")
	else:
		quetes["course_greve"] = 0
		Style.jouer("rate", -6.0)
		hud.dire("Yselle touche le fanion la première, sans même souffler. Elle t'attend pour une revanche.", "lieu")
	var tw := create_tween()    # elle revient au pas vers la harde
	tw.tween_property(_yselle_greve, "position", _yselle_greve.maison, 3.0)
	sauver()


func _batir_forge() -> void:
	joueur.bloque = true
	var voile := CanvasLayer.new()
	voile.layer = 8
	var noir := ColorRect.new()
	noir.color = Color(0, 0, 0, 0)
	noir.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	voile.add_child(noir)
	var t := Label.new()
	t.text = "Trois jours de briques, de mortier et de sueur plus tard…"
	t.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	t.grow_horizontal = Control.GROW_DIRECTION_BOTH
	t.add_theme_font_size_override("font_size", 24)
	t.add_theme_color_override("font_color", Color("f0cf7f"))
	t.modulate.a = 0.0
	voile.add_child(t)
	add_child(voile)
	var tw := create_tween()
	tw.tween_property(noir, "color:a", 1.0, 0.8)
	tw.tween_property(t, "modulate:a", 1.0, 0.5)
	await tw.finished
	Style.jouer("coup", -6.0)
	_poser_forge()
	await get_tree().create_timer(1.6).timeout
	var tw2 := create_tween()
	tw2.tween_property(t, "modulate:a", 0.0, 0.4)
	tw2.tween_property(noir, "color:a", 0.0, 0.8)
	await tw2.finished
	voile.queue_free()
	hud.dire("La forge de Kadir est debout ! Va le voir : il te doit une leçon.", "quete")
	Style.jouer("quete", -4.0)
	sauver()


func _ouvrir_atelier(quel: String, titre := "") -> void:
	var p = PanneauAtelier.new()
	combat = p
	add_child(p)
	p.aventurier = aventurier_etat
	p.region = region
	p.jour = int(float(quetes.get("temps_jeu", 0.0)) / (JOUR_SECONDES + NUIT_SECONDES))
	p.titre = titre if titre != "" else {"khazdur": {"forge": "La forge de Hilde"}, "azurea": {"alchimie": "L'alambic de Mirelle"}}.get(region, {}).get(quel, "")
	p.ouvrir(quetes, quel)
	await p.ferme
	combat = null
	_repit = 0.5
	sauver()


## Testeur : l'aventurier va là où l'on a visé sur le plan (la case marchable la plus proche), sa file avec lui.
func _teleporter(p: Vector2) -> void:
	if int(quetes.get("testeur", 0)) != 1 or not OS.is_debug_build() or combat != null:
		return
	var vise := p
	for r in 12:
		var trouve := false
		for k in 16:
			var q: Vector2 = p + Vector2.from_angle(TAU * k / 16.0) * r * ile.T
			if r == 0:
				q = p
			if ile.marchable_px(q):
				vise = q
				trouve = true
				break
		if trouve:
			break
	if not ile.marchable_px(vise):
		hud.dire("Rien de marchable par là.", "lieu")
		return
	joueur.position = vise
	joueur.chemin.clear()
	_trace.clear()
	_camera(true)
	hud.basculer_plan()
	hud.dire("Téléporté.", "lieu")


## L'établi portatif (menu Échap) : au rang compagnon d'un métier d'atelier, on fabrique où l'on veut,
## hors combat. Plusieurs métiers : on choisit lequel déplier.
func _etabli_portatif() -> void:
	if hud.menu.visible:
		hud.basculer_menu()
	if combat != null or dialogue.visible:
		return
	var m := Artisans.portatifs(quetes)
	if m.is_empty():
		hud.dire("Pas encore d'établi portatif : il vient au rang compagnon de la forge, de l'alchimie ou de l'enchantement. En attendant, l'artisan du village t'ouvre son atelier.", "quete")
	elif m.size() == 1:
		_ouvrir_atelier(m[0], "Ton établi portatif — %s" % Metiers.METIERS[m[0]].to_lower())
	else:
		joueur.bloque = true
		_avant_dialogue = quetes.duplicate()
		dialogue.ouvrir({"id": "etabli_portatif", "nom": donnees["nom"], "role": "établi portatif", "apparence": donnees, "salut": ""}, donnees, quetes)


## L'entrée d'équipe d'une bête apprivoisée : elle garde sa rareté (et ses statistiques plus fortes).
func _entree_capture(c) -> Dictionary:
	var e := {"id": c.fiche["id"], "niveau": c.niveau, "xp": 0}
	if int(c.rarete) > 0:
		e["rarete"] = int(c.rarete)
	return e


## Le butin d'une créature vaincue : une fois sur quatre, un objet tiré selon la rareté (rarete.gd) ;
## un gardien défait par la Brèche tire bien mieux.
func _butin_creature(c) -> void:
	var gardien: bool = c.fiche.get("defaite", false) or not c.fiche.get("capturable", true)
	var rare := int(c.rarete)    # une bête rare laisse toujours quelque chose, et de meilleur degré
	if not gardien and rare == 0 and randf() > Rarete.CHANCE_BUTIN:
		return
	var t := _tirer_butin((Rarete.BONUS_GARDIEN if gardien else 1.0) + rare * 1.5, gardien or rare >= 2)
	if t != "":
		hud.dire("%s laisse derrière elle : %s" % [c.fiche["nom"], t], "sac")


## Tire un objet et le met au sac ; rend son nom (avec son degré s'il est rare), ou "" (rien, ou sac plein).
## pas_commun : un coffre ou un gardien ne donne pas de simple brindille.
func _tirer_butin(bonus: float, pas_commun := false) -> String:
	var d := Rarete.tirer(bonus)
	if pas_commun:
		d = maxi(1, d)
	var cle := Rarete.objet(region, d)
	if cle == "":
		return ""
	var nom := ""
	for o in Sac.OBJETS:
		if o[0] == cle:
			nom = o[1]
	if not Sac.peut_ajouter(quetes, cle):
		hud.dire("%s, mais ton sac est plein : tu dois le laisser." % nom, "sac")
		return ""
	quetes[cle] = int(quetes.get(cle, 0)) + 1
	if Rarete.degre(cle) >= 2:
		Style.jouer("quete", -4.0)
		quetes["rares_trouves"] = int(quetes.get("rares_trouves", 0)) + 1
		return "%s (%s !)" % [nom, Rarete.nom(cle).to_lower()]
	return nom


## Le butin de la nature : rarement, une créature vaincue gardait près de son gîte une pièce
## perdue par un voyageur (jamais deux fois la même).
func _butin_nature() -> void:
	var E := preload("res://scripts/equipement.gd")
	if randf() > E.CHANCE_NATURE:
		return
	var possibles: Array = E.NATURE.get(region, E.courantes())    # partout, ce qu'un voyageur a pu perdre
	var id := E.trouver(possibles[randi() % possibles.size()], int(aventurier_etat.get("niveau", 1)), false, randf())
	E.ajouter(aventurier_etat, id)
	hud.dire("Près du gîte, à demi enfoui : %s ! (C : Équipement)" % E.annonce(aventurier_etat, id), E.icone(id))
	Style.jouer("quete", -6.0)


## Retour au feu de camp : la partie est sauvée, le monde fermé, puis l'accueil choisit une autre partie (ou en crée une).
func _retour_accueil() -> void:
	if combat != null:
		hud.dire("Pas en plein combat.", "menu")
		return
	sauver()
	var p := get_parent()
	queue_free()
	if p.has_method("_accueil"):
		p.call_deferred("_accueil")


## L'écran d'apparence en cours de partie (menu Échap) : le créateur, sans la classe ni le sexe. Le portrait des combats
## suit ; s'il n'est pas encore peint à cette image, il l'est en arrière-plan (depuis les sources seulement).
func _ajuster_apparence() -> void:
	if combat != null or dialogue.visible:
		return
	if hud.menu.visible:
		hud.basculer_menu()
	var couche := CanvasLayer.new()
	couche.layer = 60
	add_child(couche)
	var c = preload("res://scripts/creation.gd").new()
	c.ajustement = true
	c.retour_possible = true
	c.d = donnees.duplicate()
	c.d.merge(Apparence.defaut())     # les champs nés après la partie (la carrure) prennent leur valeur par défaut
	joueur.process_mode = Node.PROCESS_MODE_DISABLED
	var fermer := func():
		joueur.process_mode = Node.PROCESS_MODE_INHERIT
		couche.queue_free()
	c.termine.connect(func(nd: Dictionary):
		for k in nd:
			if k not in ["sexe", "classe"]:
				donnees[k] = nd[k]
		joueur.perso.appliquer(donnees)
		Portrait.peindre(donnees)
		sauver()
		fermer.call())
	c.retour.connect(fermer)
	couche.add_child(c)

