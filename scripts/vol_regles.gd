extends RefCounted
## Le parcours d'un palier du vol de Ressac, sans affichage : vol.gd le joue, les tests prouvent qu'il passe.
## Un chenal suit un « chemin » invisible. Autour de ce chemin, un disque de rayon couloir(d) reste toujours
## libre des parois et des îlots (les pierres qui tombent en laissent 82 %) : il y a donc toujours un passage.
## Tout se durcit avec la distance, sans jamais redescendre : vitesse, étroitesse, virages, pierres.
## Le même palier donne toujours le même parcours : on l'apprend en recommençant.

const PAS := 20.0            # un relevé des parois tous les 20 pixels
const RAYON := 32.0          # le corps de Ressac ; le bout des ailes passe par-dessus la roche
const LATERAL := 430.0       # sa vitesse de côté, en pixels par seconde
const CHUTE := 380.0         # une pierre touche l'eau quand elle est à cette distance devant
const LARGEUR := 1280.0

## Un palier commence au moins aussi dur que la fin du précédent.
## vitesse, couloir, virage (vitesse de côté exigée), pierres (distance entre deux) : [au début, à la fin]
const PALIERS := [
	{"nom": "Les falaises", "longueur": 18500.0, "graine": 11, "vitesse": [300.0, 440.0], "couloir": [128.0, 88.0],
		"virage": [190.0, 285.0], "pierres": [1150.0, 460.0]},
]

var p: Dictionary
var doux := false
var chemin := PackedFloat32Array()
var gauche := PackedFloat32Array()
var droite := PackedFloat32Array()
var ilots: Array = []        # [x, distance, rayon]
var pierres: Array = []      # [x, distance, rayon]


func _init(palier: int, p_doux := false) -> void:
	p = PALIERS[palier]
	doux = p_doux
	var alea := RandomNumberGenerator.new()
	alea.seed = p["graine"]
	_tracer(alea)
	_parois(alea)
	_pierres(alea)


func longueur() -> float:
	return p["longueur"]


func _monte(cle: String, d: float) -> float:
	return lerpf(p[cle][0], p[cle][1], clampf(d / longueur(), 0.0, 1.0))


func vitesse(d: float) -> float:
	return _monte("vitesse", d) * (0.82 if doux else 1.0)


func couloir(d: float) -> float:
	return _monte("couloir", d) * (1.2 if doux else 1.0)


func _tracer(alea: RandomNumberGenerator) -> void:
	var n := int((longueur() + 2400.0) / PAS)    # un peu de chenal après l'arrivée
	chemin.resize(n)
	var d0 := 0.0
	var x0 := LARGEUR / 2.0
	var i := 0
	while i < n:
		var l := lerpf(430.0, 330.0, clampf(d0 / longueur(), 0.0, 1.0))
		var dx := 2.0 * l / PI * _monte("virage", d0) / _monte("vitesse", d0) * alea.randf_range(0.65, 1.0)
		var sens := 1.0 if alea.randf() < 0.5 else -1.0
		if x0 + sens * dx < 300.0 or x0 + sens * dx > LARGEUR - 300.0:
			sens = -sens
		var x1 := x0 + sens * dx
		while i < n and i * PAS < d0 + l:
			chemin[i] = lerpf(x0, x1, 0.5 - 0.5 * cos(PI * (i * PAS - d0) / l))
			i += 1
		d0 += l
		x0 = x1


## Les parois : le couloir, plus des renfoncements qui raccourcissent et se font rares.
func _parois(alea: RandomNumberGenerator) -> void:
	for cote in [-1.0, 1.0]:
		var bords := PackedFloat32Array()
		bords.resize(chemin.size())
		var bosse := 7    # un angle de roche tous les 140 pixels
		var a := 120.0
		var i := 0
		while i < chemin.size():
			var k := clampf(i * PAS / longueur(), 0.0, 1.0)
			var b := 0.0 if alea.randf() < lerpf(0.4, 0.6, k) else alea.randf_range(25.0, lerpf(210.0, 120.0, k))
			for j in bosse:
				if i + j < chemin.size():
					bords[i + j] = chemin[i + j] + cote * (couloir((i + j) * PAS) + lerpf(a, b, j / float(bosse)))
			if b > 105.0 and i * PAS > 600.0 and i + bosse < chemin.size():    # un îlot dans le renfoncement
				var r := alea.randf_range(26.0, 36.0)
				ilots.append([chemin[i + bosse] + cote * (couloir((i + bosse) * PAS) + r + 6.0), (i + bosse) * PAS, r])
			a = b
			i += bosse
		if cote < 0.0:
			gauche = bords
		else:
			droite = bords


func _pierres(alea: RandomNumberGenerator) -> void:
	var d := 1300.0
	while d < longueur():
		var r := alea.randf_range(30.0, 38.0)
		var cote := -1.0 if alea.randf() < 0.5 else 1.0
		pierres.append([_lire(chemin, d) + cote * (couloir(d) * 0.82 + r), d, r])
		d += _monte("pierres", d) * alea.randf_range(0.8, 1.2)


func _lire(t: PackedFloat32Array, d: float) -> float:
	var f := clampf(d / PAS, 0.0, t.size() - 1.001)
	return lerpf(t[int(f)], t[int(f) + 1], f - int(f))


func passage(d: float) -> float:
	return _lire(chemin, d)


## La pierre est-elle déjà tombée ? « avance » est la distance parcourue par le vol.
static func tombee(pierre: Array, avance: float) -> bool:
	return avance >= float(pierre[1]) - CHUTE


## Un disque de rayon r, en x à la distance d, touche-t-il la roche ?
func touche(x: float, d: float, avance: float, r := RAYON) -> bool:
	for k in range(-3, 4):
		var dy := r * k / 3.0
		var w := sqrt(maxf(0.0, r * r - dy * dy))
		if x - w < _lire(gauche, d + dy) or x + w > _lire(droite, d + dy):
			return true
	for o in ilots:
		if absf(o[1] - d) < 90.0 and Vector2(o[0] - x, o[1] - d).length() < o[2] + r:
			return true
	for o in pierres:
		if absf(o[1] - d) < 90.0 and tombee(o, avance) and Vector2(o[0] - x, o[1] - d).length() < o[2] + r:
			return true
	return false
