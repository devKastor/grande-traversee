extends RefCounted
## Choix du menu de création et « recette » de l'aventurier : quelles pièces LPC empiler, et en quelles couleurs.

const SEXES := [["femme", "Femme"], ["homme", "Homme"]]
const CLASSES := [["mage", "Mage"], ["pretre", "Prêtre"], ["barde", "Barde"], ["barbare", "Barbare"],
	["paladin", "Paladin"], ["assassin", "Assassin"], ["archer", "Archer"]]
const PEAUX := [["light", "Claire"], ["amber", "Ambrée"], ["olive", "Olive"], ["taupe", "Taupe"],
	["bronze", "Bronze"], ["brown", "Brune"], ["black", "Ébène"], ["lavender", "Lavande (fée)"],
	["blue", "Bleue (ondine)"], ["pale_green", "Vert pâle (sylvaine)"]]
const COIFFURES := [["ch_longue", "Longue"], ["ch_longue_raie", "Longue à la raie"], ["ch_tresse", "Tresse"],
	["ch_queue", "Queue de cheval"], ["ch_queue_haute", "Queue haute"], ["ch_chignon", "Chignon"],
	["ch_carre", "Carré"], ["ch_bouclee", "Bouclée"], ["ch_courte", "Courte"], ["ch_ebouriffee", "Ébouriffée"],
	["ch_afro", "Afro"], ["ch_crete", "Crête"], ["ch_rase", "Rasée"]]
const CHEVEUX := [["black", "Noirs"], ["dark_brown", "Bruns"], ["chestnut", "Châtains"],
	["light_brown", "Châtain clair"], ["blonde", "Blonds"], ["platinum", "Platine"], ["ginger", "Roux"],
	["red", "Rouges"], ["white", "Blancs"], ["gray", "Gris"], ["purple", "Violets"], ["blue", "Bleus"],
	["green", "Verts"], ["pink", "Roses"]]
const YEUX := [["blue", "Bleus"], ["green", "Verts"], ["brown", "Bruns"], ["gray", "Gris"],
	["purple", "Violets"], ["red", "Rouges"], ["yellow", "Dorés"], ["orange", "Ambrés"]]
const BARBES := [["", "Aucune"], ["barbe_courte", "Courte"], ["barbe_pleine", "Pleine"], ["barbe_hiver", "Grande"]]
const TENUES := [["red", "Rouge"], ["maroon", "Bordeaux"], ["blue", "Bleue"], ["navy", "Marine"],
	["teal", "Sarcelle"], ["forest", "Forêt"], ["green", "Verte"], ["purple", "Violette"],
	["lavender", "Lavande"], ["brown", "Brune"], ["black", "Noire"], ["white", "Blanche"],
	["gray", "Grise"], ["yellow", "Jaune"]]
const STYLES := [["normale", "Normale"], ["legere", "Légère"]]
const FANTAISIES := [["", "Aucune"], ["oreilles_elfiques", "Oreilles elfiques"], ["cornes", "Cornes"],
	["ailes_plumes", "Ailes à plumes"], ["ailes_chauve_souris", "Ailes de chauve-souris"],
	["elfe_ailee", "Oreilles elfiques et ailes"]]
## La carrure : seulement pour le portrait peint des combats (les corps LPC de la carte ne changent pas).
const CARRURES := [["", "Selon la classe"], ["mince", "Mince"], ["athletique", "Athlétique"],
	["genereuse", "Généreuse"], ["musclee", "Musclée"]]

## Couleur de tenue -> variante la plus proche pour les pièces qui n'existent qu'en variantes.
const PROCHES := {
	"maroon": ["maroon", "red"], "navy": ["navy", "blue"], "teal": ["teal", "blue"],
	"forest": ["forest", "forest_green", "green"], "green": ["green", "forest_green", "forest"],
	"lavender": ["lavender", "purple"], "gray": ["gray", "light_gray", "dark_gray"],
	"yellow": ["yellow", "brown"], "black": ["black", "charcoal"],
}
const BOUCLIERS := {"blue": "kite_blue_blue", "navy": "kite_blue_gray", "red": "kite_red_gray",
	"maroon": "kite_red_gray", "green": "kite_green_gray", "forest": "kite_gray_green",
	"yellow": "kite_orange", "brown": "kite_gray_orange"}


static func defaut() -> Dictionary:
	return {"nom": "Voyageuse", "sexe": "femme", "classe": "mage", "peau": "light",
		"coiffure": "ch_longue", "cheveux": "chestnut", "yeux": "green", "barbe": "",
		"tenue": "blue", "style": "normale", "fantaisie": "", "carrure": ""}


static func variante(variantes: Array, couleur: String, repli: String) -> String:
	var essais: Array = PROCHES.get(couleur, [couleur])
	for v in essais:
		if v in variantes:
			return v
	if couleur in variantes:
		return couleur
	return repli if repli in variantes else str(variantes[0])


## Renvoie la liste des pièces : [id, couleurs] où couleurs est soit un nom de variante (String),
## soit une liste de palettes cibles, une par matériau de la pièce.
static func recette(d: Dictionary) -> Array:
	var femme: bool = d["sexe"] == "femme"
	var t: String = d["tenue"]
	var peau: String = d["peau"]
	var r: Array = []
	var fant: String = d["fantaisie"]
	var ailes := ""
	if fant in ["ailes_plumes", "ailes_chauve_souris"]:
		ailes = fant
	elif fant == "elfe_ailee":
		ailes = "ailes_plumes"
	if ailes != "":
		r.append([ailes, "@cheveux"])
	r.append(["corps", [peau]])
	r.append(["tete_femme" if femme else "tete_homme", [peau, d["yeux"]]])
	if fant in ["oreilles_elfiques", "elfe_ailee"]:
		r.append(["oreilles_elfiques", [peau]])
	var capuche := false
	if d.get("style", "normale") == "legere":
		capuche = _legere(r, d["classe"], femme, t)
	else:
		capuche = _normale(r, d["classe"], femme, t)
	if not capuche:
		r.append([d["coiffure"], [d["cheveux"]]])
	if d["barbe"] != "":
		r.append([d["barbe"], [d["cheveux"]]])
	if fant == "cornes":
		r.append(["cornes", ["fur_white"]])
	return r


## Tenue légère : bras et jambes à l'air, mêmes coiffes et armes que la tenue normale.
static func _legere(r: Array, classe: String, femme: bool, t: String) -> bool:
	var haut := func(): r.append(["camisole" if femme else "veste_ouverte", "@" + t])
	match classe:
		"mage":
			r.append(["jupe_fendue" if femme else "pagne", [t]])
			haut.call()
			r.append(["sandales", ["brown"]])
			r.append(["chapeau_mage", "@" + t])
			r.append(["baton_noueux", "medium"])
		"pretre":
			r.append(["jupe_fendue" if femme else "pagne", ["white"]])
			r.append(["camisole" if femme else "veste_ouverte", "white"])
			r.append(["sandales", ["brown"]])
			r.append(["baton_simple", "simple"])
		"barde":
			r.append(["short", ["brown"]])
			haut.call()
			r.append(["sandales", ["brown"]])
			r.append(["cape", [t]])
			r.append(["chapeau_barde", "@" + t])
			r.append(["dague", "dagger"])
		"barbare":
			r.append(["pagne", ["leather"]])
			if femme:
				r.append(["camisole", "leather"])
			r.append(["sandales", ["leather"]])
			r.append(["brassards", ["iron"]])
			r.append(["ceinture", "leather"])
			r.append(["hache", "waraxe"])
		"paladin":
			r.append(["pagne", [t]])
			haut.call()
			r.append(["sandales", ["brown"]])
			r.append(["brassards", ["steel"]])
			r.append(["cape", [t]])
			r.append(["epee_longue", "longsword"])
			r.append(["bouclier", BOUCLIERS.get(t, "kite_gray")])
		"assassin":
			r.append(["short", ["black"]])
			r.append(["camisole" if femme else "veste_ouverte", "black"])
			r.append(["sandales", ["black"]])
			r.append(["brassards", ["iron"]])
			r.append(["capuche", [t]])
			r.append(["dague", "dagger"])
			return true
		"archer":
			r.append(["carquois", "quiver"])
			r.append(["short", ["brown"]])
			haut.call()
			r.append(["sandales", ["brown"]])
			r.append(["brassards", ["brass"]])
			r.append(["capuche", [t]])
			r.append(["dague", "dagger"])
			return true
	return false


static func _normale(r: Array, classe: String, femme: bool, t: String) -> bool:
	var capuche := false
	match classe:
		"mage":
			if femme:
				r.append(["robe", "@" + t])
			else:
				r.append(["pantalon", [t]])
				r.append(["manches_longues", [t]])
				r.append(["cape", [t]])
			r.append(["bottes", ["brown"]])
			r.append(["chapeau_mage", "@" + t])
			r.append(["baton_noueux", "medium"])
		"pretre":
			if femme:
				r.append(["robe", "white"])
			else:
				r.append(["pantalon", ["white"]])
				r.append(["manches_longues", ["white"]])
			r.append(["bottes", ["brown"]])
			r.append(["tabard", "@" + t])
			r.append(["baton_simple", "simple"])
		"barde":
			r.append(["pantalon", ["brown"]])
			if femme:
				r.append(["tunique", "@" + t])
			else:
				r.append(["manches_longues", ["white"]])
				r.append(["veste", "@" + t])
			r.append(["bottes", ["brown"]])
			r.append(["cape", [t]])
			r.append(["chapeau_barde", "@" + t])
			r.append(["dague", "dagger"])
		"barbare":
			r.append(["pantalon", ["leather"]])
			if femme:
				r.append(["sans_manches", [t]])
			r.append(["bottes", ["leather"]])
			r.append(["ceinture", "leather"])
			r.append(["hache", "waraxe"])
		"paladin":
			r.append(["pantalon", ["gray"]])
			r.append(["manches_longues", ["gray"]])
			r.append(["bottes", ["gray"]])
			r.append(["armure_plaques", ["steel"]])
			r.append(["cape", [t]])
			r.append(["epee_longue", "longsword"])
			r.append(["bouclier", BOUCLIERS.get(t, "kite_gray")])
		"assassin":
			r.append(["pantalon", ["black"]])
			r.append(["manches_longues", ["black"]])
			r.append(["bottes", ["black"]])
			r.append(["armure_cuir", ["black", "iron"]])
			r.append(["capuche", [t]])
			r.append(["dague", "dagger"])
			capuche = true
		"archer":
			r.append(["carquois", "quiver"])
			r.append(["pantalon", ["brown"]])
			r.append(["manches_longues", [t]])
			r.append(["bottes", ["brown"]])
			r.append(["armure_cuir", ["leather", "brass"]])
			r.append(["capuche", [t]])
			r.append(["dague", "dagger"])
			capuche = true
	return capuche
