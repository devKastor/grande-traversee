extends RefCounted
## Les liens forts : une affinité avec une famille de créatures. Chaque lien donne +15 % pour
## apprivoiser les bêtes de sa famille, plus un avantage propre, très différent d'un lien à l'autre,
## pour que personne ne choisisse les dragons par réflexe. Valeurs provisoires (tâche 8g).

const LIENS := [
	{"id": "Gelées", "nom": "Gelées", "avantage": "Récolte : un objet ramassé compte parfois double."},
	{"id": "Ailés", "nom": "Ailés", "avantage": "Voyage : tu marches 20 % plus vite sur les routes d'Héréga."},
	{"id": "Insectes", "nom": "Insectes", "avantage": "Trésors : en ramassant, tu trouves parfois une potion."},
	{"id": "Flores", "nom": "Flores", "avantage": "Sève : tes créatures blessées guérissent peu à peu en marchant."},
	{"id": "Vers", "nom": "Vers", "avantage": "Carapace : tes créatures encaissent mieux (+15 % de défense)."},
	{"id": "Reptiles", "nom": "Reptiles", "avantage": "Sang-froid : tes créatures agissent plus vite (+3 de vitesse)."},
	{"id": "Esprits", "nom": "Esprits", "avantage": "Mémoire : tes victoires rapportent 25 % d'expérience en plus."},
	{"id": "Dragons", "nom": "Dragons", "avantage": "Aucun avantage au départ. Les dragons sont des parias, loin de leur Matriarche : ils reprennent leur force à mesure que tu grandis. Un choix pour les patients."},
]


static func nom(id: String) -> String:
	for l in LIENS:
		if l["id"] == id:
			return l["nom"]
	return ""
