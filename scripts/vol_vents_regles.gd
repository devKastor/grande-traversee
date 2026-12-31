extends RefCounted
## Le palier 2 du vol de Ressac, sans affichage : monter au-dessus de la tempête (vol_vents.gd le montre).
## Vue de côté. L'altitude h monte. Planer ne coûte rien mais descend ; battre des ailes vide le souffle ;
## plonger donne de la vitesse, rendue en hauteur quand on relâche. Seules les colonnes de vent rendent le souffle.
## Tout durcit avec la plus haute altitude atteinte, jamais avec un retour en arrière.

const HAUT := 11000.0            # percer les nuages
const LARGEUR := 1280.0
const BORD := 70.0
const PLANER := -75.0            # vitesses verticales, en pixels par seconde
const BATTRE := 230.0
const PORTE := 340.0             # dans une colonne
const PIQUE := -540.0
const COTE := 340.0              # vitesse de côté, et en plongeant
const COTE_PIQUE := 580.0
const SOUFFLE_SECONDES := 2.3    # battre des ailes sans arrêt : le souffle tient ce temps-là
const FRAPPE := 46.0             # demi-largeur d'un éclair
const ANNONCE := 1.1             # le nuage s'illumine ce temps-là avant
const SAUF := 1.8                # secondes sans danger après un choc

var doux := false
var colonnes: Array = []         # {x, l, h0, h1, derive, phase, eteint}
var x := 640.0
var h := 0.0
var vx := 0.0
var vh := 0.0
var souffle := 1.0
var sommet := 0.0                # la plus haute altitude atteinte
var orage := -420.0
var temps := 0.0
var sauf := 0.0
var pique := false
var colonne := -1                # celle qui porte Ressac, ou -1
var foudre := {}                 # {x, t} : t secondes avant la frappe ; vide sinon
var rafale := {}                 # {sens, t, duree} : t négatif pendant l'annonce

var _elan := 0.0
var _foudre_dans := 3.2
var _rafale_dans := 6.0
var _alea := RandomNumberGenerator.new()


func _init(p_doux := false) -> void:
	doux = p_doux
	_alea.seed = 23
	var cx := 640.0
	var h1 := 260.0
	var sens := 1.0
	while h1 < HAUT + 500.0:
		var k := clampf(h1 / HAUT, 0.0, 1.0)
		cx += sens * lerpf(380.0, 600.0, k) * _alea.randf_range(0.85, 1.0)
		if cx < 210.0 or cx > LARGEUR - 210.0:
			cx = clampf(cx, 210.0, LARGEUR - 210.0)
		sens = -sens if (_alea.randf() < 0.7 or cx < 420.0 or cx > 860.0) else sens
		if cx < 420.0:
			sens = 1.0
		elif cx > 860.0:
			sens = -1.0
		var h0 := h1 + lerpf(-240.0, 80.0, k)
		h1 = h0 + lerpf(620.0, 520.0, k)
		colonnes.append({"x": cx, "l": lerpf(105.0, 64.0, k) * (1.25 if doux else 1.0), "h0": h0, "h1": h1,
			"derive": lerpf(0.0, 105.0, clampf((k - 0.3) / 0.7, 0.0, 1.0)), "phase": _alea.randf() * TAU,
			"eteint": lerpf(0.0, 1.9, clampf((k - 0.5) / 0.5, 0.0, 1.0))})


func progres() -> float:
	return clampf(sommet / HAUT, 0.0, 1.0)


# Ce qui durcit, selon la part du ciel déjà montée.
static func vitesse_orage(k: float) -> float:
	return lerpf(95.0, 165.0, k)


## L'orage ne se laisse jamais distancer plus que ça.
static func avance_max(k: float) -> float:
	return lerpf(620.0, 430.0, k)


static func delai_foudre(k: float) -> float:
	return lerpf(4.6, 2.5, k)


static func force_rafale(k: float) -> float:
	return lerpf(90.0, 190.0, k)


static func delai_rafale(k: float) -> float:
	return lerpf(6.5, 3.8, k)


func x_colonne(c: Dictionary, t: float) -> float:
	return c["x"] + sin(t * 1.1 + c["phase"]) * c["derive"]


## 1 : elle souffle ; 0 : éteinte. Elle faiblit une demi-seconde avant de s'éteindre.
func force_colonne(c: Dictionary, t: float) -> float:
	if c["eteint"] <= 0.0:
		return 1.0
	var p := fposmod(t + c["phase"], 6.0)
	return clampf(minf((6.0 - c["eteint"] - p) / 0.5, 1.0), 0.0, 1.0)


## Un pas de temps. commande : x de -1 à 1 (de côté), y : 1 battre des ailes, -1 plonger.
## Renvoie ce qui vient d'arriver : "", "eclair" (tombé à côté), "foudroye", "orage" ou "haut".
func avancer(dt: float, commande: Vector2) -> String:
	temps += dt
	sauf = maxf(0.0, sauf - dt)
	var k := progres()
	var fait := ""
	colonne = -1
	for n in colonnes.size():
		var c: Dictionary = colonnes[n]
		if h >= c["h0"] and h <= c["h1"] and absf(x - x_colonne(c, temps)) <= c["l"] and force_colonne(c, temps) > 0.0:
			colonne = n
	# De haut en bas.
	var plonge := commande.y < 0.0
	if pique and not plonge and vh < -160.0:
		vh = -vh * 0.82                      # l'élan du plongeon, rendu d'un coup
		_elan = 0.8
	pique = plonge
	if plonge:
		vh = move_toward(vh, PIQUE, 1500.0 * dt)
	elif colonne >= 0:
		vh = move_toward(vh, PORTE, 1100.0 * dt)
	elif commande.y > 0.0 and souffle > 0.0:
		vh = move_toward(vh, maxf(vh, BATTRE), 1000.0 * dt) if vh < BATTRE else move_toward(vh, BATTRE, 420.0 * dt)
		souffle = maxf(0.0, souffle - dt / SOUFFLE_SECONDES)
	else:
		vh = move_toward(vh, PLANER, 420.0 * dt)
	if colonne >= 0 and not plonge:
		souffle = minf(1.0, souffle + 1.1 * dt)
	h += vh * dt
	# De côté.
	_elan = maxf(0.0, _elan - dt)
	vx = move_toward(vx, commande.x * (COTE_PIQUE if plonge or _elan > 0.0 else COTE), 2300.0 * dt)
	var pousse := 0.0
	_rafale_dans -= dt
	if not rafale.is_empty():
		rafale["t"] += dt
		if rafale["t"] > rafale["duree"]:
			rafale = {}
		elif rafale["t"] > 0.0:
			pousse = rafale["sens"] * force_rafale(k)
	elif _rafale_dans <= 0.0 and k > 0.12:
		rafale = {"sens": -1.0 if _alea.randf() < 0.5 else 1.0, "t": -0.8, "duree": 1.5}
		_rafale_dans = delai_rafale(k)
	x = clampf(x + (vx + pousse) * dt, BORD, LARGEUR - BORD)
	# La foudre vise là où il est, au moment où le nuage s'illumine.
	if foudre.is_empty():
		_foudre_dans -= dt
		if _foudre_dans <= 0.0:
			foudre = {"x": x, "t": ANNONCE}
			_foudre_dans = delai_foudre(k) * (1.4 if doux else 1.0) - ANNONCE
	else:
		foudre["t"] -= dt
		if foudre["t"] <= 0.0:
			fait = "foudroye" if absf(x - foudre["x"]) < FRAPPE + 22.0 and sauf <= 0.0 else "eclair"
			foudre = {}
			if fait == "foudroye":
				sauf = SAUF
				vh = minf(vh, -120.0)
	# L'orage monte.
	sommet = maxf(sommet, h)
	orage = maxf(orage + vitesse_orage(k) * (0.75 if doux else 1.0) * dt, sommet - avance_max(k) * (1.25 if doux else 1.0))
	if h < orage + 24.0:
		fait = "orage" if sauf <= 0.0 else fait
		if sauf <= 0.0:
			sauf = SAUF
		vh = 720.0                           # le souffle de l'orage le recrache vers le haut
		souffle = 1.0
		orage -= 160.0
	if h >= HAUT:
		return "haut"
	return fait


## Un pilote prudent, sans plongeon : il prouve qu'une route existe, et il joue les vérifications.
func pilote() -> Vector2:
	var but: Dictionary = colonnes[-1]
	for c in colonnes:
		if c["h1"] - 50.0 > h:
			but = c
			break
	var bx := x_colonne(but, temps + 0.15)
	var d := Vector2(clampf((bx - x) / 30.0, -1.0, 1.0), 0.0)
	if not foudre.is_empty() and foudre["t"] < 0.75 and absf(x - foudre["x"]) < FRAPPE + 55.0:
		# Du côté où il est déjà ; sinon, de celui où la colonne reste la plus proche.
		var s := signf(x - foudre["x"]) if absf(x - foudre["x"]) > 12.0 else signf(bx - foudre["x"])
		s = s if s != 0.0 else 1.0
		if foudre["x"] + s * 130.0 < BORD or foudre["x"] + s * 130.0 > LARGEUR - BORD:
			s = -s
		d.x = s
	elif not foudre.is_empty() and foudre["t"] < 0.75 and absf(bx - foudre["x"]) < FRAPPE + 40.0:
		d.x = 0.0                            # attendre à côté que ça frappe
	if colonne < 0 and (h < but["h0"] + 70.0 or h < orage + 170.0):
		d.y = 1.0
	return d
