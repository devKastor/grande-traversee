extends RefCounted
## Le cortège : comment les créatures de l'équipe accompagnent l'aventurier sur la carte.
## Le joueur règle (onglet « Cortège » de la fiche, touche C) combien en voir, leur forme, leur côté,
## l'espace entre elles et leur taille. Les réglages vivent dans les quêtes (cortege_*), donc dans la sauvegarde.

const FORMES := {
	"file": ["File indienne", "Elles marchent dans tes pas, l'une derrière l'autre."],
	"ligne": ["Ligne", "Côte à côte, en rang, comme une garde qui défile."],
	"arc": ["Arc de cercle", "Un croissant ouvert autour de toi."],
	"damier": ["Damier", "Deux rangs en quinconce : serré, et chacune se voit."],
	"flancs": ["Flancs", "Moitié à ta gauche, moitié à ta droite, comme une escorte."],
	"cercle": ["Garde rapprochée", "Tout autour de toi, en cercle."],
}
const COTES := {"derriere": "Derrière toi", "devant": "Devant toi"}
const ESPACES := [["Serré", 0.75], ["Normal", 1.0], ["Large", 1.4]]
const TAILLES := [["Petites", 0.65], ["Moyennes", 0.82], ["Grandeur nature", 1.0]]
const DEFAUT := {"cortege_nombre": 3, "cortege_forme": "arc", "cortege_cote": "derriere",
	"cortege_espace": 1, "cortege_taille": 1}


static func reglage(quetes: Dictionary, cle: String):
	return quetes.get(cle, DEFAUT[cle])


## Combien de créatures marchent avec l'aventurier (0 : aucune ; les autres restent dans l'équipe).
static func nombre(quetes: Dictionary, equipe: int) -> int:
	return clampi(int(reglage(quetes, "cortege_nombre")), 0, equipe)


static func espace(quetes: Dictionary) -> float:
	return ESPACES[clampi(int(reglage(quetes, "cortege_espace")), 0, ESPACES.size() - 1)][1]


static func taille(quetes: Dictionary) -> float:
	return TAILLES[clampi(int(reglage(quetes, "cortege_taille")), 0, TAILLES.size() - 1)][1]


## Les places, en écart à l'aventurier, pour n créatures de cette largeur, l'aventurier regardant vers dir.
## La file indienne n'a pas de places fixes (elle suit la trace) : elle rend un tableau vide derrière lui.
## recul : la distance laissée libre autour de l'aventurier (plus grande en selle).
static func places(forme: String, cote: String, n: int, pas: float, dir: Vector2, recul: float) -> Array:
	var res: Array = []
	if n <= 0:
		return res
	dir = dir.normalized() if dir.length() > 0.01 else Vector2.DOWN
	var axe := -dir if cote == "derriere" else dir    # vers où le cortège se tient
	var travers := dir.orthogonal()
	match forme:
		"file":
			if cote == "derriere":
				return res
			for k in n:
				res.append(axe * (recul + pas * (k + 0.5)))
		"ligne":
			for k in n:
				res.append(axe * (recul + pas * 0.5) + travers * (k - (n - 1) / 2.0) * pas)
		"damier":
			var par_rang := ceili(n / 2.0)
			for k in n:
				var rang := k / par_rang
				var i := k % par_rang
				var dec := 0.5 if rang == 1 else 0.0
				res.append(axe * (recul + pas * (0.5 + rang * 0.85)) + travers * (i + dec - (par_rang - 1) / 2.0 - 0.25) * pas)
		"arc":
			# Un croissant de 150° au plus, dont le rayon grandit pour que les voisines ne se touchent pas.
			var ouverture := deg_to_rad(min(150.0, 40.0 * (n - 1)))
			var rayon := maxf(recul + pas * 0.6, pas / maxf(0.01, 2.0 * sin(ouverture / maxf(1, n - 1) / 2.0)) if n > 1 else 0.0)
			for k in n:
				var a := 0.0 if n == 1 else -ouverture / 2.0 + ouverture * k / (n - 1)
				res.append(axe.rotated(a) * rayon)
		"flancs":
			for k in n:
				var sens := 1.0 if k % 2 == 0 else -1.0
				var rang := k / 2
				res.append(travers * sens * (recul + pas * 0.5) + axe * rang * pas * 0.9)
		"cercle":
			var rayon := maxf(recul + pas * 0.6, pas * n / TAU)
			for k in n:
				res.append(axe.rotated(TAU * k / n) * rayon)
	return res
