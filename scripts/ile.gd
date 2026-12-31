extends RefCounted
## La Hurlante : île volcanique, générée selon les règles du dossier de design (section 15).
## Volcan au centre ; nord aride (vent du Grand Désert) ; sud tropical (à l'abri du volcan) ;
## landes et falaises venteuses à l'ouest ; Ambiosse et son port à l'est.
## Rendu avec les tuiles LPC (assets/tuiles) : transitions calculées par coins (grille duale).

const T := 32
const Pixel = preload("res://scripts/pixel.gd")
var W := 180   # la taille de la région, en cases : chaque région peut la changer (le grand monde, M1)
var H := 130
const MORCEAU := 1024  # taille des textures de la carte, en pixels

enum Sol { EAU_PROFONDE, EAU, SABLE, SABLE_NOIR, HERBE_SECHE, TERRE_ARIDE, JUNGLE, PRAIRIE,
	LANDE, FALAISE, ROCHE, ROCHE_VOLC, LAVE, CHEMIN, PAVE, PONTON }
enum Deco { RIEN, ARBRE_ROND, SAPIN, BUISSON_SEC, ROCHER, OCCUPE, TRONC }
enum Zone { MER, AMBIOSSE, NORD, SUD, OUEST, VOLCAN, EST,
	SABLERIVE, DUNES, PALMERAIE, DENTS_ROUGES, OUED,
	NEFRA, GRAND_ERG, ROCS_KHAMSIN,
	ORVENT, HAUTES_HERBES, COLLINES_ORVENT, LISIERE_ELENWE,
	ELENWE, SYLVE_PROFONDE, CLAIRIERES,
	KHAZDUR, CONTREFORTS, PENTES_KHAZDUR, NEIGES_KHAZDUR,
	AZUREA, LAC_MANA, JARDINS_AZUR, RUINES_FIL,
	NORDHAL, TOUNDRA, TAIGA, GLACES,
	SEPTMERS, GREVES, LANDES_SALEES, FALAISES_EMBRUNS,
	CONCLAVE, PLATEAU_CONCLAVE,
	CAMP_ECLAIREURS, TERRES_GRISES, FISSURES, CONFINS_GRIS }

const NOMS_ZONES := {
	Zone.MER: "Le large",
	Zone.AMBIOSSE: "Ambiosse — port des Exilés de l'Illgarde",
	Zone.NORD: "Nord de La Hurlante — vent du Grand Désert",
	Zone.SUD: "Sud de La Hurlante — forêt tropicale",
	Zone.OUEST: "Landes et falaises de l'Ouest",
	Zone.VOLCAN: "Le volcan de La Hurlante",
	Zone.EST: "Côte est de La Hurlante",
	Zone.SABLERIVE: "Sablerive — port des caravanes de Khar-Ashan",
	Zone.DUNES: "Les dunes du nord",
	Zone.PALMERAIE: "La palmeraie",
	Zone.DENTS_ROUGES: "Les Dents Rouges",
	Zone.OUED: "L'oued à sec",
	Zone.NEFRA: "Néfra — l'oasis des caravanes",
	Zone.GRAND_ERG: "Le Grand Erg de Khar-Ashan",
	Zone.ROCS_KHAMSIN: "Les Rocs du Khamsin",
	Zone.ORVENT: "Le camp du clan des Vents",
	Zone.HAUTES_HERBES: "Les hautes herbes d'Orvent",
	Zone.COLLINES_ORVENT: "Les collines du Vent",
	Zone.LISIERE_ELENWE: "La lisière de la Sylve d'Elenwë",
	Zone.ELENWE: "Elenwë — le village des Sylvains",
	Zone.SYLVE_PROFONDE: "Le sous-bois de la Sylve",
	Zone.CLAIRIERES: "Les clairières de lumière",
	Zone.KHAZDUR: "Khazdur — la cité des Nains",
	Zone.CONTREFORTS: "Les contreforts de Khazdur",
	Zone.PENTES_KHAZDUR: "Les pentes de Khazdur",
	Zone.NEIGES_KHAZDUR: "Les neiges de Khazdur",
	Zone.AZUREA: "Azuréa — la cité des Arcanistes",
	Zone.LAC_MANA: "Le lac de mana",
	Zone.JARDINS_AZUR: "Les jardins suspendus",
	Zone.RUINES_FIL: "Les ruines du Fil",
	Zone.NORDHAL: "Le Guet du Nord — le village des Guerriers du Nord",
	Zone.TOUNDRA: "La toundra du Guet du Nord",
	Zone.TAIGA: "La taïga",
	Zone.GLACES: "Les glaces du Guet du Nord",
	Zone.SEPTMERS: "Varech — le port des Gens de la Houle",
	Zone.GREVES: "Les grèves des Sept Mers",
	Zone.LANDES_SALEES: "Les landes salées",
	Zone.FALAISES_EMBRUNS: "Les falaises des embruns",
	Zone.CONCLAVE: "Le Conclave des Gardiens",
	Zone.PLATEAU_CONCLAVE: "Le plateau du Conclave",
	Zone.CAMP_ECLAIREURS: "Le dernier campement des éclaireurs",
	Zone.TERRES_GRISES: "Les terres grises",
	Zone.FISSURES: "Les fissures de la Brèche",
	Zone.CONFINS_GRIS: "Les confins gris",
}

const BLOQUANTS := [Sol.EAU_PROFONDE, Sol.EAU, Sol.FALAISE, Sol.LAVE]

## Couches de terrain, de la plus basse à la plus haute : [sol, fichier, teinte]
## teinte = [décalage de teinte, facteur de saturation, facteur de luminosité] ou []
const COUCHES := [
	[Sol.SABLE_NOIR, "lavarock", []],
	[Sol.SABLE, "dirt2", [0.03, 0.75, 1.3]],
	[Sol.PAVE, "cement", []],
	[Sol.CHEMIN, "dirt", []],
	[Sol.TERRE_ARIDE, "dirt", [-0.01, 1.15, 1.1]],
	[Sol.HERBE_SECHE, "grass", [-0.14, 0.62, 1.18]],
	[Sol.PRAIRIE, "grass", []],
	[Sol.LANDE, "grass", [0.02, 0.45, 0.92]],
	[Sol.JUNGLE, "grassalt", [0.02, 1.2, 0.82]],
	[Sol.FALAISE, "dirt", [0.0, 0.15, 0.85]],
	[Sol.ROCHE, "dirt", [0.0, 0.35, 0.55]],
	[Sol.ROCHE_VOLC, "lavarock", []],
	[Sol.LAVE, "lava", []],
]

var sol := PackedByteArray()
var deco := PackedByteArray()
var zone := PackedByteArray()
var niveau := PackedByteArray()   # hauteur de chaque case : 0 plaine, 1 et 2 paliers du volcan, 1 falaises
var rampe := PackedByteArray()    # cases du sentier qui grimpent d'un palier à l'autre
var pied := PackedByteArray()     # pied de falaise : infranchissable, sauf sur la rampe
var morceaux: Array = []  # [Image, position en pixels]
var dessus: Array = []    # [Image, position] : relief, quai et objets seuls (fond transparent), si les sols sont peints
## Le haut des objets (cimes, toits, Ressac…), au-dessus de leur pied : le monde le pose par-dessus les personnages,
## pour qu'on se voie passer derrière. [Image rognée, position] ; vide sans sols peints.
var devant: Array = []
var _devant: Image
const PIED_DEVANT := 32    # ce qui dépasse le pied d'un objet de plus d'une case passe devant qui marche derrière
var depart := Vector2.ZERO
var rng := RandomNumberGenerator.new()
var batiments: Array = []  # [type, x tuile, y tuile, variante]
var arbres: Array = []     # [type, x tuile, y tuile]


## Cache de la carte : la génération prend plusieurs secondes, la relecture beaucoup moins.
## La clé change dès que le générateur ou une tuile change : le cache ne ment jamais.
const CACHE := "user://carte_cache"
## Chaque région garde son propre cache : changer de région ne fait pas tout régénérer.
var region := "hurlante"
## Texture de certains sols propre à la région (remplace le fichier de COUCHES).
var fichiers := {}
## Teinte de certains sols propre à la région (remplace celle de COUCHES).
var teintes := {}
## Décor du désert : palmiers au lieu des arbres ronds, buissons épineux.
var desert := false
var steppe := false   # les Steppes : les buissons deviennent de l'herbe haute
var sylve := false    # la Sylve : les buissons deviennent des fougères
var buisson := ""     # une image de tuiles/ qui remplace les buissons (Azuréa : des fleurs d'azur)
var pierre := false   # les Monts : les maisons sont de pierre, dedans comme dehors
var nord := false     # le Guet du Nord : des maisons de bois, dedans comme dehors
var arcane := false   # Azuréa : des dalles blanches et des cristaux qui luisent dans les maisons
var couleurs_carte := {}   # les couleurs propres à une région sur la carte du coin (la neige des Monts)
## Lieux nommés de la région (nom -> case), en plus de ceux d'Ambiosse.
var lieux := {}
var traces: Array = []     # des sentiers à pointiller sur la carte (listes de cases), ex. celui de Tilda


## Une variante de la même carte (ex. « bastion » : le camp fortifié) : elle a son propre cache.
var variante := ""


func generer(graine: int) -> void:
	var cle := _cle_cache(graine)
	if _lire_cache(cle):
		return
	_generer(graine)
	_ecrire_cache(cle)


func _cle_cache(graine: int) -> String:
	var empreinte := "%d|%s|%s|%s" % [graine, variante, FileAccess.get_md5("res://scripts/ile.gd"),
		FileAccess.get_md5(get_script().resource_path)]
	var dossier := DirAccess.open("res://assets/tuiles")
	if dossier:
		var noms := Array(dossier.get_files())
		noms.sort()
		for n in noms:
			if n.ends_with(".png"):
				empreinte += "|" + FileAccess.get_md5("res://assets/tuiles/" + n)
	# Les dessins du pixel art (bâtiments, Ressac…) : leur date suffit, les relire tous coûterait trop.
	var px := DirAccess.open("res://assets/pixel")
	if px:
		var noms := Array(px.get_files())
		noms.sort()
		for n in noms:
			if n.ends_with(".webp"):
				empreinte += "|%s:%d" % [n, FileAccess.get_modified_time("res://assets/pixel/" + n)]
	return region + "_" + empreinte.md5_text()


func _lire_cache(cle: String) -> bool:
	var chemin := "%s/%s" % [CACHE, cle]
	var f := FileAccess.open(chemin + "/donnees.bin", FileAccess.READ)
	if f == null:
		return false
	var d = f.get_var()
	f.close()
	if not d is Dictionary or not d.has("morceaux"):
		return false
	var images: Array = []
	for k in d["morceaux"].size():
		var img := Image.load_from_file(ProjectSettings.globalize_path("%s/morceau_%d.png" % [chemin, k]))
		if img == null:
			return false
		images.append([img, d["morceaux"][k]])
	sol = d["sol"]; deco = d["deco"]; zone = d["zone"]; niveau = d["niveau"]; rampe = d["rampe"]; pied = d["pied"]
	depart = d["depart"]; batiments = d["batiments"]; arbres = d["arbres"]
	vx = d["vx"]; vy = d["vy"]; cote = d["cote"]; lieux = d.get("lieux", {})
	morceaux = images
	dessus.clear()
	if sols_peints():
		for k in d["morceaux"].size():
			var img := Image.load_from_file(ProjectSettings.globalize_path("%s/dessus_%d.png" % [chemin, k]))
			if img == null:
				return false
			dessus.append([img, d["morceaux"][k]])
	devant.clear()
	for k in d.get("devant", []).size():
		var img := Image.load_from_file(ProjectSettings.globalize_path("%s/devant_%d.png" % [chemin, k]))
		if img == null:
			return false
		devant.append([img, d["devant"][k]])
	return true


func _ecrire_cache(cle: String) -> void:
	# Un seul cache gardé par région : les anciens (autre générateur, autres tuiles) sont effacés,
	# comme ceux d'avant les régions (sans préfixe).
	var racine := DirAccess.open("user://")
	if racine == null:
		return
	if racine.dir_exists("carte_cache"):
		var vieux := DirAccess.open(CACHE)
		for n in vieux.get_directories():
			if n != cle and (n.begins_with(region + "_") or not "_" in n):
				var d := DirAccess.open("%s/%s" % [CACHE, n])
				for fichier in d.get_files():
					d.remove(fichier)
				vieux.remove(n)
	var chemin := "%s/%s" % [CACHE, cle]
	DirAccess.make_dir_recursive_absolute(chemin)
	var positions: Array = []
	for k in morceaux.size():
		(morceaux[k][0] as Image).save_png("%s/morceau_%d.png" % [chemin, k])
		if k < dessus.size():
			(dessus[k][0] as Image).save_png("%s/dessus_%d.png" % [chemin, k])
		positions.append(morceaux[k][1])
	var pos_devant: Array = []
	for k in devant.size():
		(devant[k][0] as Image).save_png("%s/devant_%d.png" % [chemin, k])
		pos_devant.append(devant[k][1])
	# Le fichier de données est écrit en dernier : s'il existe, les images sont complètes.
	var f := FileAccess.open(chemin + "/donnees.bin", FileAccess.WRITE)
	if f == null:
		return
	f.store_var({"sol": sol, "deco": deco, "zone": zone, "niveau": niveau, "rampe": rampe, "pied": pied,
		"depart": depart, "batiments": batiments, "arbres": arbres, "vx": vx, "vy": vy, "cote": cote, "lieux": lieux,
		"morceaux": positions, "devant": pos_devant})
	f.close()


func _generer(graine: int) -> void:
	rng.seed = graine
	sol.resize(W * H)
	deco.resize(W * H)
	zone.resize(W * H)
	niveau.resize(W * H)
	rampe.resize(W * H)
	pied.resize(W * H)
	deco.fill(Deco.RIEN)
	_terrain(graine)
	_ambiosse()
	_chemins()
	_relief()
	_decor()
	_rendre()


func idx(x: int, y: int) -> int:
	return y * W + x


func dans(x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < W and y < H


func marchable_px(p: Vector2) -> bool:
	var x := int(floor(p.x / T))
	var y := int(floor(p.y / T))
	if not dans(x, y):
		return false
	var i := idx(x, y)
	return deco[i] == Deco.RIEN and pied[i] == 0 and not (sol[i] in BLOQUANTS)


func sol_px(p: Vector2) -> int:
	var x := int(floor(p.x / T))
	var y := int(floor(p.y / T))
	return sol[idx(x, y)] if dans(x, y) else Sol.EAU_PROFONDE


func zone_px(p: Vector2) -> int:
	var x := int(floor(p.x / T))
	var y := int(floor(p.y / T))
	if not dans(x, y):
		return Zone.MER
	return zone[idx(x, y)]


# ---------------------------------------------------------------- Terrain

func _terrain(graine: int) -> void:
	var n1 := FastNoiseLite.new()
	n1.seed = graine
	n1.frequency = 0.037
	n1.fractal_octaves = 4
	var n2 := FastNoiseLite.new()
	n2.seed = graine + 1
	n2.frequency = 0.07
	var n3 := FastNoiseLite.new()
	n3.seed = graine + 2
	n3.frequency = 0.025
	n3.fractal_octaves = 3
	var cx := W * 0.5
	var cy := H * 0.5
	for y in H:
		for x in W:
			var nx := (x - cx) / (W * 0.42)
			var ny := (y - cy) / (H * 0.42)
			var d := sqrt(nx * nx + ny * ny)
			var e := 1.0 - d + n1.get_noise_2d(x, y) * 0.35
			var dv := Vector2(x - cx, y - cy).length()
			var b := n2.get_noise_2d(x, y)
			var f := n3.get_noise_2d(x, y)
			var ouest := nx < -0.5 + f * 0.6 + b * 0.1
			var nord := ny + n3.get_noise_2d(x + 500, y) * 0.6 + b * 0.1 < -0.08
			var s: int
			var z: int
			if e < -0.1:
				s = Sol.EAU_PROFONDE; z = Zone.MER
			elif e < 0.0:
				s = Sol.EAU; z = Zone.MER
			elif dv < 3.5:
				s = Sol.LAVE; z = Zone.VOLCAN
			elif dv < 7.5 + b * 1.5:
				s = Sol.ROCHE_VOLC; z = Zone.VOLCAN
			elif dv < 14.0 + b * 3.0:
				s = Sol.ROCHE; z = Zone.VOLCAN
			elif e < 0.08:
				if ouest:
					s = Sol.FALAISE; z = Zone.OUEST
				elif nord:
					s = Sol.SABLE; z = Zone.NORD
				else:
					s = Sol.SABLE_NOIR; z = Zone.SUD
			elif ouest:
				s = Sol.LANDE; z = Zone.OUEST
			elif nord:
				s = Sol.HERBE_SECHE if b > -0.15 else Sol.TERRE_ARIDE
				z = Zone.NORD
			elif nx > 0.25 + f * 0.3 and absf(ny) < 0.14 + b * 0.1:
				s = Sol.PRAIRIE; z = Zone.EST
			else:
				s = Sol.JUNGLE; z = Zone.SUD
			var i := idx(x, y)
			sol[i] = s
			zone[i] = z


func _est_eau(x: int, y: int) -> bool:
	if not dans(x, y):
		return true
	var s := sol[idx(x, y)]
	return s == Sol.EAU or s == Sol.EAU_PROFONDE


# ---------------------------------------------------------------- Ambiosse

var vx := 0
var vy := 0
var cote := 0


func _poser(x: int, y: int, s: int, z: int = Zone.AMBIOSSE) -> void:
	if dans(x, y):
		var i := idx(x, y)
		sol[i] = s
		zone[i] = z
		deco[i] = Deco.RIEN


func _occuper(x0: int, y0: int, w: int, h: int) -> void:
	for y in range(y0, y0 + h):
		for x in range(x0, x0 + w):
			if dans(x, y):
				if _est_eau(x, y):
					_poser(x, y, Sol.PRAIRIE)
				deco[idx(x, y)] = Deco.OCCUPE


func _ambiosse() -> void:
	vy = int(H * 0.5)
	cote = W - 1
	for x in range(W - 1, 0, -1):
		if not _est_eau(x, vy):
			cote = x
			break
	vx = cote - 15
	# Terrain du village : on comble les anses entre les maisons.
	# Les rangées du bord sont comblées aussi : sinon une anse de mer remontait jusqu'au bout de la rue.
	for y in range(vy - 12, vy + 14):
		for x in range(vx - 14, cote + 1):
			var bord := absi(y - vy) > 11 and _est_eau(x, y)
			if dans(x, y) and not bord:
				_poser(x, y, Sol.PRAIRIE)
	# Rue principale vers le quai, rue transversale
	for x in range(vx - 14, cote + 1):
		_poser(x, vy, Sol.PAVE)
		_poser(x, vy + 1, Sol.PAVE)
	for y in range(vy - 9, vy + 11):
		_poser(vx, y, Sol.PAVE)
		_poser(vx + 1, y, Sol.PAVE)
	# Quai (sur l'eau)
	for x in range(cote + 1, cote + 9):
		for y in [vy, vy + 1]:
			if dans(x, y):
				var i := idx(x, y)
				sol[i] = Sol.PONTON
				zone[i] = Zone.AMBIOSSE
	# Maisons (5 × 5 tuiles : toit 3, murs 2) et Halle des Exilés (7 × 6)
	var maisons := [[vx - 12, vy - 6], [vx - 6, vy - 6], [vx + 3, vy - 6], [vx + 9, vy - 6],
		[vx - 12, vy + 3], [vx - 6, vy + 3]]
	var v := 0
	for m in maisons:
		_occuper(m[0], m[1], 5, 5)
		batiments.append(["maison", m[0], m[1], v])
		v += 1
	_occuper(vx + 3, vy + 3, 7, 6)
	batiments.append(["halle", vx + 3, vy + 3, 0])
	for c in [[cote - 1, vy - 1], [cote, vy - 1], [cote, vy + 2]]:
		_occuper(c[0], c[1], 1, 1)
		batiments.append(["tonneau", c[0], c[1], 0])
	_occuper(vx - 14, vy - 1, 1, 1)
	batiments.append(["tonneau", vx - 14, vy - 1, 0])
	batiments.append(["bateau", cote + 4, vy + 2, 0])
	depart = Vector2((vx - 4) * T + 16, vy * T + 28)


# ---------------------------------------------------------------- Chemins

# ---------------------------------------------------------------- Relief

func _relief() -> void:
	for i in W * H:
		match sol[i]:
			Sol.ROCHE, Sol.FALAISE: niveau[i] = 1
			Sol.ROCHE_VOLC, Sol.LAVE: niveau[i] = 2
			_: niveau[i] = 0
	# Une case touchant un palier plus haut est un pied de falaise : on ne passe que par la rampe.
	for y in H:
		for x in W:
			var i := idx(x, y)
			if rampe[i] == 1:
				continue
			for v in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
				if dans(x + v.x, y + v.y) and niveau[idx(x + v.x, y + v.y)] > niveau[i]:
					pied[i] = 1
					# Une paroi face au sud a deux cases de haut.
					if v.y == -1 and dans(x, y + 1) and rampe[idx(x, y + 1)] == 0 and niveau[idx(x, y + 1)] <= niveau[i]:
						pied[idx(x, y + 1)] = 1
					break


## Vrai si une paroi est sur la case ou juste au-dessus : un arbre y cacherait la falaise.
func _pres_paroi(x: int, y: int) -> bool:
	for yy in range(y - 3, y + 2):
		for xx in range(x - 1, x + 2):
			if dans(xx, yy) and (pied[idx(xx, yy)] == 1 or rampe[idx(xx, yy)] == 1):
				return true
	return false


func _haut(x: int, y: int) -> int:
	return niveau[idx(x, y)] if dans(x, y) else 0


## Dessine le relief : un mur de roche sous chaque bord sud d'un palier, une ombre sur les côtés,
## des marches taillées sur la rampe.
func _dessiner_relief(image: Image) -> void:
	var mont := _tuile("mountains")
	# Paroi de la planche LPC « mountains » (x 184 à 230, y 72 à 112), en deux variantes décalées.
	var mur_brun := Image.create(64, 68, false, Image.FORMAT_RGBA8)
	mur_brun.blit_rect(mont, Rect2i(184, 72, 32, 68), Vector2i.ZERO)
	mur_brun.blit_rect(mont, Rect2i(198, 72, 32, 68), Vector2i(32, 0))
	var murs := {1: _teinter(mur_brun, [0.0, 0.3, 0.72]), 2: _teinter(mur_brun, [0.0, 0.2, 0.42])}
	var ombre := Color(0, 0, 0, 0.32)
	for y in H:
		for x in W:
			var n := _haut(x, y)
			var px := Vector2i(x * T, y * T)
			var dessus := _haut(x, y - 1)
			if dessus > n and dessus > 0:
				var src: Image = murs[mini(dessus, 2)]
				if rampe[idx(x, y)] == 1:
					_marches(image, px, true)
				else:
					# Le mur commence un peu au-dessus de la case : la lèvre du palier déborde.
					image.blend_rect(src, Rect2i(((x * 7 + y) % 2) * 32, 0, 32, 68), px - Vector2i(0, 6))
				continue
			for c in [[-1, 0], [1, 0]]:
				var cote_haut := _haut(x + c[0], y)
				if cote_haut > n:
					if rampe[idx(x, y)] == 1:
						_marches(image, px, false)
					else:
						# Paroi de côté : une tranche de roche de 10 px, puis l'ombre qu'elle porte.
						var src: Image = murs[mini(cote_haut, 2)]
						var bx: int = px.x if c[0] < 0 else px.x + T - 10
						image.blend_rect(src, Rect2i(10 + (y % 2) * 6, 14, 10, T), Vector2i(bx, px.y))
						var ox: int = px.x + 10 if c[0] < 0 else px.x + T - 17
						image.blend_rect(_aplat(7, T, ombre), Rect2i(0, 0, 7, T), Vector2i(ox, px.y))
			if _haut(x, y + 1) > n and rampe[idx(x, y)] == 0:
				image.blend_rect(_aplat(T, 6, ombre), Rect2i(0, 0, T, 6), Vector2i(px.x, px.y + T - 6))


var _aplats := {}


func _aplat(w: int, h: int, c: Color) -> Image:
	var k := "%d_%d" % [w, h]
	if not _aplats.has(k):
		var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
		for yy in h:
			# Dégradé : l'ombre s'efface en s'éloignant de la paroi.
			for xx in w:
				var t := float(xx) / w if w < h else float(yy) / h
				img.set_pixel(xx, yy, Color(c, c.a * (1.0 - t * 0.7)))
		_aplats[k] = img
	return _aplats[k]


func _marches(image: Image, px: Vector2i, horizontales: bool) -> void:
	# Marches taillées dans la roche, jointives d'une case à l'autre (la rampe a deux cases de large).
	var pierre := Color("665c53")
	var arete := Color("8f8273")
	var creux := Color("3b332d")
	for k in 4:
		var o := k * 8
		if horizontales:
			image.fill_rect(Rect2i(px.x, px.y + o, T, 8), pierre)
			image.fill_rect(Rect2i(px.x, px.y + o, T, 2), arete)
			image.fill_rect(Rect2i(px.x, px.y + o + 6, T, 2), creux)
		else:
			image.fill_rect(Rect2i(px.x + o, px.y, 8, T), pierre)
			image.fill_rect(Rect2i(px.x + o, px.y, 2, T), arete)
			image.fill_rect(Rect2i(px.x + o + 6, px.y, 2, T), creux)


## Un lieu habité de plus dans la région (le grand monde) : une place dégagée, des bâtiments posés autour d'un centre.
## poses : [image, dx, dy, largeur, hauteur occupée] ; les bâtiments s'ajoutent à la fin (les maisons d'avant gardent leur numéro).
func _hameau(cle: String, centre: Vector2i, poses: Array, sol_place: int, zone_place := -1) -> void:
	var r := Rect2i(centre, Vector2i.ONE)
	for p in poses:
		r = r.merge(Rect2i(centre.x + int(p[1]), centre.y + int(p[2]), int(p[3]), int(p[4]) + 1))
	r = r.grow(3)
	for y in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			if dans(x, y) and not _est_eau(x, y) and sol[idx(x, y)] != Sol.FALAISE:
				_poser(x, y, sol_place, zone_place if zone_place >= 0 else zone[idx(x, y)])
				deco[idx(x, y)] = Deco.RIEN
	for p in poses:
		_occuper(centre.x + int(p[1]), centre.y + int(p[2]), int(p[3]), int(p[4]))
		batiments.append(["sprite", centre.x + int(p[1]), centre.y + int(p[2]), p[0], int(p[3]), int(p[4])])
	lieux[cle] = centre


## Un chemin qui suit le terrain d'un point à un autre (contourne l'eau, les falaises, la lave et les bâtiments) ;
## courbe : de légers détours pour qu'il ne soit pas tiré au cordeau. Rend faux si aucun passage n'existe.
func _route(de: Vector2i, a: Vector2i) -> bool:
	var g := AStarGrid2D.new()
	g.region = Rect2i(0, 0, W, H)
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	g.update()
	for y in H:
		for x in W:
			var i := idx(x, y)
			if sol[i] in BLOQUANTS or sol[i] == Sol.FALAISE or deco[i] == Deco.OCCUPE:
				g.set_point_solid(Vector2i(x, y))
			elif sol[i] == Sol.ROCHE:
				g.set_point_weight_scale(Vector2i(x, y), 4.0)    # on évite la roche quand on peut
	g.set_point_solid(de, false)
	g.set_point_solid(a, false)
	var l := g.get_id_path(de, a)
	if l.is_empty():
		return false
	for p in l:
		_sentier(p.x, p.y)
	return true


func _sentier(x: int, y: int) -> bool:
	## Pose deux tuiles de sentier ; renvoie faux si on touche l'eau, une falaise ou la lave.
	if not dans(x, y) or _est_eau(x, y):
		return false
	var s := sol[idx(x, y)]
	if s == Sol.FALAISE or s == Sol.LAVE:
		return false
	for yy in [y, y + 1]:
		if dans(x, yy) and not _est_eau(x, yy):
			var i := idx(x, yy)
			if sol[i] in [Sol.PAVE, Sol.PONTON, Sol.ROCHE, Sol.ROCHE_VOLC, Sol.FALAISE] or deco[i] == Deco.OCCUPE:
				continue
			sol[i] = Sol.CHEMIN
			deco[i] = Deco.RIEN
	return true


func _chemins() -> void:
	var cx := int(W * 0.5)
	for x in range(vx - 15, cx, -1):
		var y: int = vy + int(sin(x * 0.15) * 2.0)
		# Le sentier grimpe le volcan jusqu'au bord du cratère : ses cases servent de rampe.
		var dv := Vector2(x - cx, y - int(H * 0.5)).length()
		if dv < 5.5:
			break
		if dv < 20.0:
			for yy in [y, y + 1]:
				if dans(x, yy):
					rampe[idx(x, yy)] = 1
		if sol[idx(x, y)] == Sol.ROCHE_VOLC:
			continue
		if not _sentier(x, y):
			break
	var jx := vx - 26
	for dir in [-1, 1]:
		var y: int = vy + dir * 2
		while dans(jx, y):
			var x: int = jx + int(sin(y * 0.12) * 4.0)
			if not _sentier(x, y):
				break
			_sentier(x + 1, y)
			y += dir
	var y2 := vy - 19
	for x in range(jx, 0, -1):
		var yy: int = y2 + int(sin(x * 0.1) * 3.0)
		if not _sentier(x, yy):
			break


# ---------------------------------------------------------------- Décor

func _libre_autour(x: int, y: int, r: int, rv: int = -1) -> bool:
	if rv < 0:
		rv = r
	for yy in range(y - rv, y + rv + 1):
		for xx in range(x - r, x + r + 1):
			if dans(xx, yy):
				var dd := deco[idx(xx, yy)]
				if dd != Deco.RIEN and (dd == Deco.TRONC or absi(yy - y) <= 1):
					return false
				var s := sol[idx(xx, yy)]
				if s in [Sol.CHEMIN, Sol.PAVE, Sol.PONTON] and absi(xx - x) <= 1 and absi(yy - y) <= 1:
					return false
	return true


func _decor() -> void:
	for y in range(5, H):
		for x in range(1, W - 1):
			var i := idx(x, y)
			if deco[i] != Deco.RIEN or zone[i] == Zone.AMBIOSSE or _pres_paroi(x, y):
				continue
			# Une marge sans arbres autour d'Ambiosse
			if x >= vx - 17 and x <= cote + 2 and y >= vy - 13 and y <= vy + 15:
				continue
			var r := rng.randf()
			var dd: int = Deco.RIEN
			match sol[i]:
				Sol.JUNGLE:
					if r < 0.22: dd = Deco.ARBRE_ROND
				Sol.PRAIRIE:
					if r < 0.05: dd = Deco.ARBRE_ROND
				Sol.LANDE:
					if r < 0.08: dd = Deco.SAPIN
					elif r < 0.11: dd = Deco.ROCHER
				Sol.HERBE_SECHE, Sol.TERRE_ARIDE:
					if r < 0.05: dd = Deco.BUISSON_SEC
					elif r < 0.07: dd = Deco.ROCHER
				Sol.SABLE, Sol.SABLE_NOIR:
					if r < 0.02: dd = Deco.ROCHER
				Sol.ROCHE:
					if r < 0.06: dd = Deco.ROCHER
			if dd == Deco.RIEN:
				continue
			# Au désert, les buissons épineux sont gros : moins nombreux, pour que l'herbe sèche respire.
			if desert and dd == Deco.BUISSON_SEC and rng.randf() < 0.6:
				continue
			var grand := dd == Deco.ARBRE_ROND or dd == Deco.SAPIN
			# Un grand arbre fait 5 tuiles de haut : pas d'autre arbre dans sa colonne,
			# sinon un feuillage recouvre le tronc d'un autre et semble flotter.
			if not _libre_autour(x, y, 2 if grand else 1, 5 if grand else 1):
				continue
			deco[i] = Deco.TRONC if grand else dd
			arbres.append([dd, x, y])


# ---------------------------------------------------------------- Rendu

var tuiles := {}   # fichier -> Image


func _tuile(nom: String) -> Image:
	if not tuiles.has(nom):
		var img := Image.load_from_file(ProjectSettings.globalize_path("res://assets/tuiles/%s.png" % nom))
		img.convert(Image.FORMAT_RGBA8)
		tuiles[nom] = img
	return tuiles[nom]


static func _miroir(src: Image) -> Image:
	var img: Image = src.duplicate()
	img.flip_x()
	return img


static func _teinter(src: Image, t: Array) -> Image:
	var img: Image = src.duplicate()
	if t.is_empty():
		return img
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var h := fposmod(c.h + float(t[0]), 1.0)
			var s := clampf(c.s * float(t[1]), 0.0, 1.0)
			var v := clampf(c.v * float(t[2]), 0.0, 1.0)
			img.set_pixel(x, y, Color.from_hsv(h, s, v, c.a))
	return img


## Pièces d'un terrain au format LPC (3 × 6 tuiles) selon les quatre coins présents.
## Coins : 1 = haut-gauche, 2 = haut-droite, 4 = bas-gauche, 8 = bas-droite.
const PIECES := {
	8: [[0, 2]], 4: [[2, 2]], 2: [[0, 4]], 1: [[2, 4]],
	12: [[1, 2]], 3: [[1, 4]], 5: [[2, 3]], 10: [[0, 3]],
	7: [[1, 0]], 11: [[2, 0]], 13: [[1, 1]], 14: [[2, 1]],
	9: [[2, 4], [0, 2]], 6: [[0, 4], [2, 2]],
}


func _rendre() -> void:
	var image := Image.create(W * T, H * T, false, Image.FORMAT_RGBA8)
	var r := RandomNumberGenerator.new()
	r.seed = 99
	# Fond : l'eau partout
	var eau := _tuile("water")
	for y in H:
		for x in W:
			var fx := (r.randi() % 3) * T
			image.blit_rect(eau, Rect2i(fx, 5 * T, T, T), Vector2i(x * T, y * T))
	# Rang de chaque case selon sa couche (0 = eau)
	var rang := {}
	for k in COUCHES.size():
		rang[COUCHES[k][0]] = k + 1
	var rangs := PackedInt32Array()
	rangs.resize(W * H)
	for i in W * H:
		rangs[i] = rang.get(sol[i], 0)
	# Chaque couche, en grille duale : la tuile (x, y) couvre les centres des cases (x, y) à (x+1, y+1).
	for k in COUCHES.size():
		var niveau := k + 1
		var tex := _teinter(_tuile(fichiers.get(COUCHES[k][0], COUCHES[k][1])), teintes.get(COUCHES[k][0], COUCHES[k][2]))
		for y in range(-1, H):
			for x in range(-1, W):
				var m := 0
				if _rang(rangs, x, y) >= niveau: m |= 1
				if _rang(rangs, x + 1, y) >= niveau: m |= 2
				if _rang(rangs, x, y + 1) >= niveau: m |= 4
				if _rang(rangs, x + 1, y + 1) >= niveau: m |= 8
				if m == 0:
					continue
				var dest := Vector2i(x * T + T / 2, y * T + T / 2)
				if m == 15:
					image.blend_rect(tex, Rect2i(T, 3 * T, T, T), dest)
				else:
					for p in PIECES[m]:
						image.blend_rect(tex, Rect2i(p[0] * T, p[1] * T, T, T), dest)
	# Sols peints : tout ce qui se pose sur le sol va sur une couche à part, que le monde pose
	# par-dessus le shader des sols ; l'image complète (sols LPC compris) reste pour le combat et la vérification.
	var haut := Image.create(W * T, H * T, false, Image.FORMAT_RGBA8) if sols_peints() else image
	_dessiner_relief(haut)
	_quai(haut)
	devant.clear()
	_devant = Image.create(W * T, H * T, false, Image.FORMAT_RGBA8) if haut != image else null
	_objets(haut)
	if haut != image:
		image.blend_rect(haut, Rect2i(0, 0, W * T, H * T), Vector2i.ZERO)
	# Découpe en morceaux pour des textures de taille raisonnable
	for my in range(0, H * T, MORCEAU):
		for mx in range(0, W * T, MORCEAU):
			var w := mini(MORCEAU, W * T - mx)
			var h := mini(MORCEAU, H * T - my)
			morceaux.append([image.get_region(Rect2i(mx, my, w, h)), Vector2(mx, my)])
			if haut != image:
				dessus.append([haut.get_region(Rect2i(mx, my, w, h)), Vector2(mx, my)])
			if _devant != null:    # rognée à ce qui est dessiné : la plupart des morceaux n'ont presque rien devant
				var dv := _devant.get_region(Rect2i(mx, my, w, h))
				var u := dv.get_used_rect()
				if u.size.x > 0:
					devant.append([dv.get_region(u), Vector2(mx + u.position.x, my + u.position.y)])
	_devant = null


## Les régions dont les sols sont peints (assets/sols/) ; les autres gardent les tuiles LPC.
## Les intérieurs et les autres régions héritent de ce script : seule La Hurlante elle-même pour l'instant.
func sols_peints() -> bool:
	# Pixel art (Pixel.ACTIF) : toutes les régions, dehors ; les intérieurs (variante) gardent leurs tuiles.
	return variante == "" and (Pixel.ACTIF or get_script().resource_path == "res://scripts/ile.gd")


## Pixel art : le style des objets de la région (palmiers du désert, maisons de pierre des Monts, tentes des Steppes…).
func style_region() -> String:
	if desert: return "desert"
	if pierre: return "pierre"
	if nord: return "nord"
	if arcane: return "azur"
	if sylve: return "sylve"
	if steppe: return "steppe"
	return ""


static func px_existe(nom: String) -> bool:
	return FileAccess.file_exists("res://assets/pixel/%s.webp" % nom)


## L'image pixel art propre au style de la région si elle existe (desert_arbre_1), sinon la commune (arbre_1).
func px_nom(nom: String) -> String:
	var st := style_region()
	return "%s_%s" % [st, nom] if st != "" and Pixel.ACTIF and px_existe("%s_%s" % [st, nom]) else nom


## Les sols peints : la carte des sols (une case = un texel, rang de couche et eau profonde) lue par
## un shader qui mêle les textures peintes avec des bords irréguliers, l'écume au rivage et l'eau qui bouge.
func noeud_sols() -> Node2D:
	var noms: Array = ["eau"]
	for c in COUCHES:
		noms.append(str(Sol.keys()[c[0]]).to_lower())
	var images: Array[Image] = []
	var sortes: Array = [Sol.EAU]
	for c in COUCHES:
		sortes.append(c[0])
	for i in noms.size():
		var n: String = noms[i]
		var teinte: Array = []
		var chemin := "res://assets/sols/%s.webp" % n
		if Pixel.ACTIF:
			# Le pixel art LPC enrichi (outils/higgsfield/pixel_hd.py) : le sol propre à la région (nordhal_sable : la neige),
			# sinon celui de son fichier de tuiles (glace, dalles_azur), sinon le commun, teinté comme la région le veut.
			for cand in ["%s_%s" % [region, n], "%s_%s" % [style_region(), n] if style_region() != "" else "", str(fichiers.get(sortes[i], "")), n]:
				if cand != "" and px_existe(cand):
					chemin = "res://assets/pixel/%s.webp" % cand
					teinte = teintes.get(sortes[i], []) if cand == n else []
					break
		if not FileAccess.file_exists(chemin) and not FileAccess.file_exists(chemin + ".import"):
			return null
		var img := Image.load_from_file(ProjectSettings.globalize_path(chemin))
		if Pixel.ACTIF:
			# Pixel art : 256 pixels de texture pour 256 pixels du monde.
			img = Pixel.sol(img, 256)
			if not teinte.is_empty():
				img = _teinter(img, teinte)
		else:
			img.convert(Image.FORMAT_RGB8)
			img.generate_mipmaps()
		images.append(img)
	var tableau := Texture2DArray.new()
	tableau.create_from_images(images)
	var rang := {}
	for k in COUCHES.size():
		rang[COUCHES[k][0]] = k + 1
	var carte := Image.create(W, H, false, Image.FORMAT_RGBA8)
	for y in H:
		for x in W:
			var s: int = sol[idx(x, y)]
			carte.set_pixel(x, y, Color8(int(rang.get(s, 0)), 255 if s == Sol.EAU_PROFONDE else 0, 0))
	var n := Sprite2D.new()
	n.texture = ImageTexture.create_from_image(carte)
	n.centered = false
	n.scale = Vector2(T, T)
	n.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var m := ShaderMaterial.new()
	m.shader = preload("res://scripts/sols_pixel.gdshader") if Pixel.ACTIF else preload("res://scripts/sols.gdshader")
	m.set_shader_parameter("sols", tableau)
	m.set_shader_parameter("couches", COUCHES.size())
	m.set_shader_parameter("cases", Vector2(W, H))
	m.set_shader_parameter("T", float(T))
	# Les pierres des pavés et du basalte, peintes grosses, sont resserrées à la taille des personnages.
	var echelles := PackedFloat32Array()
	echelles.resize(14)
	for k in noms.size():
		echelles[k] = 1.0 if Pixel.ACTIF else {"pave": 0.55, "roche_volc": 0.7, "lave": 0.8}.get(noms[k], 1.0)
	m.set_shader_parameter("echelles", echelles)
	n.material = m
	return n


func image_reduite(facteur: int) -> Image:
	## Carte entière réduite, pour vérifier la génération (--carte).
	var img := Image.create(W * T / facteur, H * T / facteur, false, Image.FORMAT_RGBA8)
	for m in morceaux:
		var part: Image = m[0].duplicate()
		part.resize(part.get_width() / facteur, part.get_height() / facteur, Image.INTERPOLATE_BILINEAR)
		var pos: Vector2 = m[1]
		img.blit_rect(part, Rect2i(Vector2i.ZERO, part.get_size()), Vector2i(pos / facteur))
	return img


## Couleurs de la carte du coin de l'écran
const COULEURS_CARTE := {
	Sol.EAU_PROFONDE: Color("1d4e89"), Sol.EAU: Color("2f78b5"), Sol.SABLE: Color("e3c27a"),
	Sol.SABLE_NOIR: Color("3b3638"), Sol.HERBE_SECHE: Color("c2b062"), Sol.TERRE_ARIDE: Color("c08850"),
	Sol.JUNGLE: Color("2f7a32"), Sol.PRAIRIE: Color("5aa64a"), Sol.LANDE: Color("7c8f6a"),
	Sol.FALAISE: Color("8a8580"), Sol.ROCHE: Color("5a5048"), Sol.ROCHE_VOLC: Color("2a2422"),
	Sol.LAVE: Color("ff6a1b"), Sol.CHEMIN: Color("d8b888"), Sol.PAVE: Color("a8a49c"),
	Sol.PONTON: Color("8a5a2b"),
}


func carte_mini() -> Image:
	var img := Image.create(W, H, false, Image.FORMAT_RGBA8)
	for y in H:
		for x in W:
			var i := idx(x, y)
			var c: Color = couleurs_carte.get(sol[i], COULEURS_CARTE[sol[i]])
			if deco[i] == Deco.TRONC:
				c = c.darkened(0.35)
			elif deco[i] == Deco.OCCUPE:
				c = Color("8a3a2a")
			img.set_pixel(x, y, c)
	# Les sentiers connus : un pointillé clair, et un point bleu à chaque étape (les bornes).
	for t: Array in traces:
		for k in range(1, t.size()):
			var a := Vector2(t[k - 1])
			var b := Vector2(t[k])
			var n := int(a.distance_to(b))
			for s in n:
				if s % 4 < 2:
					var p := Vector2i(a.lerp(b, float(s) / n).round())
					if dans(p.x, p.y):
						img.set_pixel(p.x, p.y, Color("f3dc8e"))
		for k in range(1, t.size()):
			var p: Vector2i = t[k]
			for d: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]:
				if dans(p.x + d.x, p.y + d.y):
					img.set_pixel(p.x + d.x, p.y + d.y, Color("6ab0ff"))
	return img


## Le pré du ranch : un rectangle libre (herbe, sans arbre) près d'Ambiosse, cherché en spirale
## à partir du sud-ouest du village. Le même à chaque partie : la carte est la même.
func terrain_ranch(l := 9, h := 7) -> Rect2i:
	var centre := Vector2i(vx - 10, vy + 13)
	for r in 22:
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				if maxi(absi(dx), absi(dy)) != r:
					continue
				var o := centre + Vector2i(dx, dy)
				if _pre_libre(o.x, o.y, l, h):
					return Rect2i(o.x, o.y, l, h)
	return Rect2i(vx - 10, vy + 13, l, h)


func _pre_libre(x0: int, y0: int, l: int, h: int) -> bool:
	# Une case de marge tout autour pour que la porte reste accessible, et cinq sous le pré :
	# la cime d’un arbre déborde de plusieurs cases au-dessus de son tronc et cacherait la porte.
	for y in range(y0 - 1, y0 + h + 5):
		for x in range(x0 - 1, x0 + l + 1):
			if not dans(x, y):
				return false
			var i := idx(x, y)
			if deco[i] != Deco.RIEN or pied[i] != 0 or not (sol[i] in [Sol.PRAIRIE, Sol.HERBE_SECHE, Sol.LANDE]):
				return false
	return true


## Position (en pixels) d'un habitant : lieu de base + décalage en tuiles.
func lieu(nom: String, dx: int, dy: int) -> Vector2:
	var base := Vector2i(vx, vy)
	if lieux.has(nom):
		base = lieux[nom]
	match nom:
		"halle": base = Vector2i(vx + 3, vy + 3)
		"quai": base = Vector2i(cote, vy)
		"maison":
			var b: Array = batiments[dx]
			base = Vector2i(b[1] + 2, b[2] + 5)
			dx = 0
	var t := base + Vector2i(dx, dy)
	for r in 4:
		for yy in range(t.y - r, t.y + r + 1):
			for xx in range(t.x - r, t.x + r + 1):
				var p := Vector2(xx * T + 16, yy * T + 28)
				if marchable_px(p):
					return p
	return depart


func _rang(rangs: PackedInt32Array, x: int, y: int) -> int:
	if not dans(x, y):
		return 0
	return rangs[idx(x, y)]


func _quai(image: Image) -> void:
	var ponts := _tuile("bridges")
	for y in H:
		for x in W:
			if sol[idx(x, y)] == Sol.PONTON:
				image.blend_rect(ponts, Rect2i(0, 3 * T, T, T), Vector2i(x * T, y * T))


func _objets(image: Image) -> void:
	# Tout ce qui dépasse vers le haut, trié par rangée pour que le devant recouvre le fond.
	var liste: Array = []
	for a in arbres:
		liste.append(["arbre", a[1], a[2], a[0]])
	for b in batiments:
		var bas: int = b[2]
		match b[0]:
			"maison": bas += 4
			"halle": bas += 5
			"sprite": bas += int(b[5]) - 1
		liste.append([b[0], b[1], bas, b])
	liste.sort_custom(func(a, b): return a[2] < b[2])
	var haut := _tuile("treetop")
	var tronc := _tuile("trunk")
	var roc := _tuile("rock")
	var mont := _tuile("mountains")
	var peint := sols_peints() and FileAccess.file_exists("res://assets/decor/arbre_1.webp")
	for e in liste:
		var x: int = e[1]
		var y: int = e[2]
		if e[0] == "arbre":
			var px := x * T - T
			var py := y * T
			if peint:
				_poser_peint(image, e[3], x, y)
				continue
			match e[3]:
				Deco.ARBRE_ROND when desert:
					var p := _tuile("desert_palmier")
					if (x * 7 + y) % 2 == 1:
						p = _miroir(p)
					image.blend_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(x * T + 16 - p.get_width() / 2, y * T + 30 - p.get_height()))
				Deco.ARBRE_ROND:
					var v := (x + y) % 2
					image.blend_rect(tronc, Rect2i(v * 3 * T, 0, 3 * T, 3 * T), Vector2i(px, py - 2 * T))
					image.blend_rect(haut, Rect2i(v * 3 * T, 0, 3 * T, 3 * T), Vector2i(px, py - 4 * T))
				Deco.SAPIN:
					var v := (x * 3 + y) % 2
					image.blend_rect(tronc, Rect2i(v * 3 * T, 0, 3 * T, 3 * T), Vector2i(px, py - 2 * T))
					image.blend_rect(haut, Rect2i(v * 3 * T, 3 * T, 3 * T, 4 * T), Vector2i(px, py - 5 * T))
				Deco.ROCHER:
					var v := (x + y) % 2
					image.blend_rect(roc, Rect2i(v * T, 0, T, T), Vector2i(x * T, y * T))
				Deco.BUISSON_SEC when buisson != "":
					var p := _tuile(buisson)
					if (x * 5 + y) % 2 == 1:
						p = _miroir(p)
					image.blend_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(x * T + 16 - p.get_width() / 2, y * T + 30 - p.get_height()))
				Deco.BUISSON_SEC when sylve:
					var p := _tuile("elenwe_fougere")
					if (x * 5 + y) % 2 == 1:
						p = _miroir(p)
					image.blend_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(x * T + 16 - p.get_width() / 2, y * T + 30 - p.get_height()))
				Deco.BUISSON_SEC when steppe:
					var p := _tuile("orvent_herbe")
					if (x * 5 + y) % 2 == 1:
						p = _miroir(p)
					image.blend_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(x * T + 16 - p.get_width() / 2, y * T + 30 - p.get_height()))
				Deco.BUISSON_SEC when desert:
					var p := _tuile("desert_buisson")
					image.blend_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), Vector2i(x * T + 16 - p.get_width() / 2, y * T + 30 - p.get_height()))
				Deco.BUISSON_SEC:
					image.blend_rect(mont, Rect2i(0, 8 * T, T, T), Vector2i(x * T, y * T))
		else:
			_batiment(image, e[3])


## Le décor peint (assets/decor/) : deux images par sorte, deux tailles, en miroir une fois sur deux,
## posées par le pied au bas de leur case, une ombre douce dessous. Les cases bloquées ne changent pas.
const DECOR_PEINT := {
	Deco.ARBRE_ROND: [["arbre_1", "arbre_2"], 118.0, true, 0.62],
	Deco.SAPIN: [["sapin_1", "sapin_2"], 158.0, true, 0.5],
	Deco.ROCHER: [["rocher_1", "rocher_2"], 40.0, false, 0.9],
	Deco.BUISSON_SEC: [["buisson_1"], 34.0, false, 0.85],
}
var _peints := {}


func _poser_peint(image: Image, sorte: int, x: int, y: int) -> void:
	if not DECOR_PEINT.has(sorte):
		return
	var d: Array = DECOR_PEINT[sorte]
	var h := (x * 7349 + y * 1931) & 0xffff
	var nom: String = px_nom(d[0][h % d[0].size()])
	if Pixel.ACTIF and sorte == Deco.BUISSON_SEC and buisson != "" and px_existe(buisson):
		nom = buisson     # les buissons propres à la région : givre du Guet du Nord, fleurs d'azur, ronces de la Brèche…
	# Les arbres se règlent sur la hauteur, rochers et buissons sur la largeur ; une taille sur deux un peu plus grande.
	var but: float = float(d[1]) * (1.1 if (h >> 3) % 2 == 1 else 1.0)
	var pi: Array = _peinture(nom, but, d[2], (h >> 5) % 2 == 1, float(d[3]))
	_poser_image(image, pi, Vector2i(x * T + T / 2, y * T + T - 2), 0.5)


## Les maisons peintes d'Ambiosse : [image, fraction de la largeur où tombe le milieu de la porte].
## La porte peinte est posée sur la case de la porte du jeu, pour qu'on entre là où on la voit.
const MAISONS_PEINTES := [["maison_1", 0.41], ["maison_2", 0.42], ["maison_3", 0.41]]
const HALLE_PEINTE := ["halle_1", 0.56]
# Pixel art (Pixel.ACTIF) : chaque bâtiment porte sa cour de terre ; [nom, porte en x, part de l'image sous la porte, largeur].
const MAISONS_PIXEL := [["maison_1", 0.49, 0.10, 6 * T + 16], ["maison_2", 0.53, 0.12, 6 * T + 16], ["maison_3", 0.51, 0.10, 6 * T + 16]]
const HALLE_PIXEL := ["halle_1", 0.5, 0.13, 8 * T + 16]
## Les maisons des villages des régions (sprites de tuiles/) et leur dessin pixel art (assets/pixel/).
const SPRITES_PIXEL := {"desert_maison": "desert_maison_1", "desert_maison2": "desert_maison_2",
	"desert_capitainerie": "desert_halle_1", "nordhal_maison": "nord_maison_1", "nordhal_maison2": "nord_maison_2",
	"nordhal_hall": "nord_halle_1", "khazdur_maison": "pierre_maison_1", "khazdur_maison2": "pierre_maison_3",
	"khazdur_hall": "pierre_halle_1", "azurea_maison": "azur_maison_1", "azurea_maison2": "azur_maison_2",
	"elenwe_maison": "sylve_maison_1", "elenwe_maison2": "sylve_maison_3", "orvent_tente": "steppe_maison_1",
	"orvent_tente2": "steppe_maison_2", "orvent_conseil": "steppe_halle_1", "houle_maison": "maison_2",
	"houle_maison2": "maison_1", "houle_halle": "halle_1", "dragon_paria": "dragon_paria"}
## Les bâtiments des régions : où tombe le milieu de leur porte (part de la largeur), relevé sur chaque image.
const PORTES_PIXEL := {"desert_maison_1": 0.40, "desert_maison_2": 0.57, "desert_maison_3": 0.41,
	"pierre_maison_1": 0.36, "pierre_maison_2": 0.52, "pierre_maison_3": 0.63, "pierre_halle_1": 0.49,
	"nord_maison_1": 0.46, "nord_maison_2": 0.46, "nord_maison_3": 0.48, "nord_halle_1": 0.59,
	"azur_maison_1": 0.5, "azur_maison_2": 0.5, "azur_maison_3": 0.51, "sylve_maison_1": 0.53,
	"sylve_maison_2": 0.49, "sylve_maison_3": 0.55, "steppe_maison_1": 0.5, "steppe_maison_2": 0.5, "steppe_maison_3": 0.5}


## base : le bas de l'emprise au sol (les maisons peintes débordent dessous avec leur cour) ; par défaut, le pied.
func _poser_image(image: Image, pi: Array, pied: Vector2i, porte: float, ombre := true, base := -1) -> void:
	var p: Image = pi[0]
	var o: Image = pi[1]
	# Pas d'ombre ovale sous les bâtiments (retour de l'auteur : elle les faisait flotter) ; la peinture porte son appui.
	if ombre:
		image.blend_rect(o, Rect2i(Vector2i.ZERO, o.get_size()), pied - Vector2i(o.get_width() / 2, o.get_height() / 2 + 1))
	var coin := pied - Vector2i(roundi(p.get_width() * porte), p.get_height())
	image.blend_rect(p, Rect2i(Vector2i.ZERO, p.get_size()), coin)
	if _devant != null:    # le haut de l'objet, aussi sur la couche qui passe devant les personnages
		var h := (pied.y if base < 0 else base) - PIED_DEVANT - coin.y
		if h > 0:
			_devant.blend_rect(p, Rect2i(0, 0, p.get_width(), mini(h, p.get_height())), coin)


## Une peinture du décor réduite (sur la hauteur ou la largeur), en miroir au besoin, et son ombre ; mise en cache.
func _peinture(nom: String, but: float, sur_hauteur: bool, miroir: bool, large_ombre: float) -> Array:
	var cle := "%s|%d|%d" % [nom, roundi(but), int(miroir)]
	if not _peints.has(cle):
		var dossier := "pixel" if Pixel.ACTIF and FileAccess.file_exists("res://assets/pixel/%s.webp" % nom) else "decor"
		var img := Image.load_from_file(ProjectSettings.globalize_path("res://assets/%s/%s.webp" % [dossier, nom]))
		img.convert(Image.FORMAT_RGBA8)
		var e := but / float(img.get_height() if sur_hauteur else img.get_width())
		img.resize(maxi(1, roundi(img.get_width() * e)), maxi(1, roundi(img.get_height() * e)), Image.INTERPOLATE_LANCZOS)
		if Pixel.ACTIF:
			img = Pixel.pixeliser(img)
		if miroir:
			img.flip_x()
		# L'ombre : une ellipse douce, plus large que le pied, sous la ramure, la pierre ou le mur.
		var lw := roundi(img.get_width() * large_ombre)
		var lh := maxi(4, roundi(lw * 0.28))
		var ombre := Image.create(lw, lh, false, Image.FORMAT_RGBA8)
		for oy in lh:
			for ox in lw:
				var q := Vector2((ox + 0.5) / lw * 2.0 - 1.0, (oy + 0.5) / lh * 2.0 - 1.0).length()
				if q < 1.0:
					ombre.set_pixel(ox, oy, Color(0.01, 0.03, 0.01, 0.5 * (1.0 - q * q)))
		_peints[cle] = [img, ombre]
	return _peints[cle]


func _batiment(image: Image, b: Array) -> void:
	var x: int = b[1] * T
	var y: int = b[2] * T
	if sols_peints() and FileAccess.file_exists("res://assets/decor/maison_1.webp"):
		match b[0]:
			"maison" when Pixel.ACTIF and (style_region() == "" or px_existe(style_region() + "_maison_1")):
				var mx: Array = MAISONS_PIXEL[int(b[3]) % MAISONS_PIXEL.size()]
				var nm := px_nom(mx[0])
				var pm: Array = _peinture(nm, mx[3], false, false, 0.95)
				_poser_image(image, pm, Vector2i(x + 5 * T / 2, y + 5 * T + roundi(pm[0].get_height() * mx[2])), PORTES_PIXEL.get(nm, mx[1]), false, y + 5 * T)
				return
			"halle" when Pixel.ACTIF and (style_region() == "" or px_existe(style_region() + "_halle_1")):
				var nh := px_nom(HALLE_PIXEL[0])
				var ph: Array = _peinture(nh, HALLE_PIXEL[3], false, false, 0.95)
				_poser_image(image, ph, Vector2i(x + 7 * T / 2, y + 6 * T + roundi(ph[0].get_height() * HALLE_PIXEL[2])), PORTES_PIXEL.get(nh, HALLE_PIXEL[1]), false, y + 6 * T)
				return
			"maison" when not Pixel.ACTIF:
				var mp: Array = MAISONS_PEINTES[int(b[3]) % MAISONS_PEINTES.size()]
				_poser_image(image, _peinture(mp[0], 5 * T + 8, false, false, 0.95), Vector2i(x + 5 * T / 2, y + 5 * T), mp[1], false)
				return
			"halle" when not Pixel.ACTIF:
				_poser_image(image, _peinture(HALLE_PEINTE[0], 7 * T + 12, false, false, 0.95), Vector2i(x + 7 * T / 2, y + 6 * T), HALLE_PEINTE[1], false)
				return
			"tonneau":
				_poser_image(image, _peinture("tonneau_1", 24, false, (b[1] + b[2]) % 2 == 1, 0.9), Vector2i(x + T / 2, y + T - 2), 0.5, false)
				return
	match b[0]:
		"maison":
			image.blend_rect(_maison(5, 3, 2, int(b[3])), Rect2i(0, 0, 5 * T, 5 * T), Vector2i(x, y))
		"halle":
			image.blend_rect(_maison(7, 3, 3, 99), Rect2i(0, 0, 7 * T, 6 * T), Vector2i(x, y))
		"tonneau":
			image.blend_rect(_tuile("barrel"), Rect2i(0, 0, T, 2 * T), Vector2i(x, y - T))
		"panneau":
			image.blend_rect(_tuile("signs"), Rect2i(0, 0, T, T), Vector2i(x, y))
		"sprite" when Pixel.ACTIF and sols_peints() and SPRITES_PIXEL.has(str(b[3])) and px_existe(SPRITES_PIXEL[str(b[3])]):
			# Pixel art : la maison du village remplacée par son dessin LPC enrichi, cour comprise ; la porte peinte au
			# milieu du bas de l'emprise, là où le jeu fait entrer.
			var nom: String = SPRITES_PIXEL[str(b[3])]
			var w: int = int(b[4]) * T
			var pp: Array = _peinture(nom, roundi(w * 1.28) + 8, false, false, 0.95)
			var dessous := 0.13 if nom.ends_with("halle_1") else 0.11
			_poser_image(image, pp, Vector2i(x + w / 2, y + int(b[5]) * T + roundi(pp[0].get_height() * dessous)), PORTES_PIXEL.get(nom, 0.5), false, y + int(b[5]) * T)
		"sprite":
			# [« sprite », x, y, image, largeur, hauteur occupée] : posé au bas de son emprise, centré.
			var p := _tuile(str(b[3]))
			var w: int = int(b[4]) * T
			image.blend_rect(p, Rect2i(Vector2i.ZERO, p.get_size()),
				Vector2i(x + (w - p.get_width()) / 2, y + int(b[5]) * T - p.get_height() + 2))
		"bateau":
			var bat := _bateau()
			image.blend_rect(bat, Rect2i(0, 0, bat.get_width(), bat.get_height()), Vector2i(x, y))


func _maison(w: int, h_toit: int, h_mur: int, variante: int) -> Image:
	## Maison LPC : toit d'ardoise (9 tranches) sur des murs de brique à coins de pierre.
	var src := _tuile("house")
	var img := Image.create(w * T, (h_toit + h_mur) * T, false, Image.FORMAT_RGBA8)
	for ty in h_toit:
		var sy := 3 if ty == 0 else (6 if ty == h_toit - 1 else 4)
		for tx in w:
			var sx := 3 if tx == 0 else (5 if tx == w - 1 else 4)
			img.blend_rect(src, Rect2i(sx * T, sy * T, T, T), Vector2i(tx * T, ty * T))
	for ty in h_mur:
		var sy := 0 if ty == 0 else (2 if ty == h_mur - 1 else 1)
		for tx in w:
			var sx := 0 if tx == 0 else (2 if tx == w - 1 else 1)
			img.blend_rect(src, Rect2i(sx * T, sy * T, T, T), Vector2i(tx * T, (h_toit + ty) * T))
	var porte := 3 if variante % 2 == 0 else 5
	img.blend_rect(src, Rect2i(porte * T, 0, T, 2 * T), Vector2i((w / 2) * T, (h_toit + h_mur - 2) * T))
	for fx in [1, w - 2]:
		if fx != w / 2:
			img.blend_rect(src, Rect2i(7 * T, 0, T, T), Vector2i(fx * T, (h_toit + h_mur - 2) * T + 8))
	if variante != 99:
		img.blend_rect(src, Rect2i(6 * T, 0, T, 2 * T), Vector2i((1 + variante % (w - 2)) * T, 0))
	return img


func _bateau() -> Image:
	## Cogue médiévale amarrée au quai d'Ambiosse (dessinée par le code, en attendant une vraie image).
	var img := Image.create(160, 96, false, Image.FORMAT_RGBA8)
	for y in range(60, 84):
		var retrait := (y - 60) / 2
		img.fill_rect(Rect2i(12 + retrait, y, 136 - retrait * 2, 1), Color("7a4a24").darkened(0.15 * float(y - 60) / 24.0))
	for y in range(64, 84, 6):
		img.fill_rect(Rect2i(16, y, 128, 1), Color("4a2a14"))
	img.fill_rect(Rect2i(12, 60, 136, 4), Color("5a3418"))
	img.fill_rect(Rect2i(8, 52, 20, 10), Color("7a4a24"))
	img.fill_rect(Rect2i(132, 52, 20, 10), Color("7a4a24"))
	img.fill_rect(Rect2i(77, 4, 6, 58), Color("5a3a22"))
	img.fill_rect(Rect2i(48, 10, 64, 40), Color("e8e0c8"))
	img.fill_rect(Rect2i(48, 10, 64, 2), Color("c8c0a8"))
	img.fill_rect(Rect2i(48, 26, 64, 8), Color("2d4a8f"))
	img.fill_rect(Rect2i(83, 0, 16, 8), Color("2d4a8f"))
	return img
