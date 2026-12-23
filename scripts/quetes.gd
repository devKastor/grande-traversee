extends RefCounted
## Les quêtes de La Hurlante : ce que le journal (touche J) affiche selon l'état des quêtes.
## L'état vit dans monde.quetes (sauvegardé) ; les dialogues le changent avec « set ».
## Valeur de chaque quête : 0 = inconnue, 1 = en cours, 2 = accomplie.

const QUETES := [
	{"id": "bois", "titre": "Du bois pour la cogue", "qui": "Bastien",
		"but": "Rapporter 3 branches de lande, dans les landes de l'Ouest.", "compte": "bois_ramasse", "sur": 3},
	{"id": "mousses", "titre": "Les mousses lumineuses", "qui": "Ysolde",
		"but": "Cueillir 5 mousses lumineuses dans la forêt du sud.", "compte": "mousses_ramassees", "sur": 5},
	{"id": "poissons", "titre": "Les poissons ternes", "qui": "Corentin",
		"but": "Aller voir la côte de sable noir, au sud.", "compte": "cote_sud_vue", "sur": 1},
	{"id": "carte", "titre": "La carte de La Hurlante", "qui": "Anouk",
		"but": "Voir le nord, le sud, l'ouest et le volcan.", "compte": "lieux_vus", "sur": 4},
]

## Objets à ramasser : [compteur, nom affiché, zone, sol, nombre posé, couleur de la lueur, icône]
const OBJETS := [
	["bois_ramasse", "Branche de lande", "OUEST", "LANDE", 7, Color("e8c27a"), "branche"],
	["mousses_ramassees", "Mousse lumineuse", "SUD", "JUNGLE", 9, Color("8dffb0"), "mousse"],
]


static func journal(etat: Dictionary) -> String:
	var en_cours := ""
	var faites := ""
	for q in QUETES:
		var v := int(etat.get(q["id"], 0))
		if v == 1:
			var n := mini(int(etat.get(q["compte"], 0)), q["sur"])
			var fini: bool = n >= q["sur"]
			en_cours += "[b][color=#e8c27a]%s[/color][/b] — %s\n%s %s\n\n" % [q["titre"], q["qui"], q["but"],
				("[color=#8dffb0]Fait : retourne voir %s.[/color]" % q["qui"]) if fini else "(%d/%d)" % [n, q["sur"]]]
		elif v == 2:
			faites += "[color=#9a8f78]✓ %s — %s[/color]\n" % [q["titre"], q["qui"]]
	if en_cours == "" and faites == "":
		return "Aucune quête pour l'instant. Parle aux Exilés d'Ambiosse : chacun a besoin d'un coup de main."
	return en_cours + ("[b]Accomplies[/b]\n" + faites if faites != "" else "")
