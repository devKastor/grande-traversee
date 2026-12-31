extends RefCounted
## Les artisans des villages (demande de l'auteur, 2026-12-24) : un métier d'atelier appris (forge, alchimie,
## enchantement), et chaque village d'Héréga a désormais quelqu'un qui en tient l'atelier. Ce n'est pas
## séquentiel : appris à Sablerive, on forge aussi à Ambiosse, à Néfra, au Guet du Nord… Là où le maître du métier
## vit déjà (Kadir et Ilyas à Sablerive, Hilde à Khazdur, Mirelle et Cassien à Azuréa), pas de doublon.
## Leur parler ouvre l'atelier tout de suite. Noms provisoires (liste du dossier de design).

const METIERS := ["forge", "alchimie", "enchant"]

## Le métier qui ouvre chaque atelier : le rang 1, donné par le maître à la fin de sa quête.
static func appris(etat: Dictionary, metier: String) -> bool:
	return int(etat.get(metier + "_rang", 0)) >= 1


## L'établi portatif : au rang compagnon d'un métier d'atelier, on fabrique partout.
static func portatifs(etat: Dictionary) -> Array:
	return METIERS.filter(func(m): return int(etat.get(m + "_rang", 0)) >= 2)


## Par région : le lieu où ils se tiennent, puis [métier, nom, rôle, apparence] ; décalés d'un pas l'un de l'autre.
const VILLAGES := {
	"hurlante": ["carrefour", [
		["forge", "Gaël", "forgeron des Exilés", {"sexe": "homme", "classe": "barbare", "peau": "light", "coiffure": "ch_rase", "cheveux": "ginger", "yeux": "blue", "barbe": "barbe_pleine", "tenue": "brown"}],
		["alchimie", "Rozenn", "alchimiste des Exilés", {"sexe": "femme", "classe": "pretre", "peau": "olive", "coiffure": "ch_tresse", "cheveux": "dark_brown", "yeux": "green", "barbe": "", "tenue": "forest"}],
		["enchant", "Tifenn", "graveuse de runes des Exilés", {"sexe": "femme", "classe": "mage", "peau": "light", "coiffure": "ch_carre", "cheveux": "platinum", "yeux": "gray", "barbe": "", "tenue": "navy"}]]],
	"sablerive": ["souk", [
		["enchant", "Samira", "graveuse de runes du souk", {"sexe": "femme", "classe": "mage", "peau": "amber", "coiffure": "ch_longue", "cheveux": "black", "yeux": "amber", "barbe": "", "tenue": "teal"}]]],
	"nefra": ["marche", [
		["forge", "Tarek", "forgeron des Marcheurs", {"sexe": "homme", "classe": "barbare", "peau": "brown", "coiffure": "ch_courte", "cheveux": "black", "yeux": "brown", "barbe": "barbe_courte", "tenue": "maroon"}],
		["alchimie", "Yasmina", "alchimiste du marché du sel", {"sexe": "femme", "classe": "pretre", "peau": "bronze", "coiffure": "ch_queue_haute", "cheveux": "black", "yeux": "amber", "barbe": "", "tenue": "yellow"}],
		["enchant", "Nour", "graveur de runes des caravanes", {"sexe": "homme", "classe": "mage", "peau": "amber", "coiffure": "ch_longue_raie", "cheveux": "gray", "yeux": "yellow", "barbe": "barbe_courte", "tenue": "purple"}]]],
	"orvent": ["foyer", [
		["forge", "Torvak", "forgeron du clan des Vents", {"sexe": "homme", "classe": "barbare", "peau": "bronze", "coiffure": "ch_queue", "cheveux": "dark_brown", "yeux": "brown", "barbe": "barbe_pleine", "tenue": "brown", "centaure": "bai"}],
		["alchimie", "Ilsa", "herboriste-alchimiste du clan", {"sexe": "femme", "classe": "pretre", "peau": "olive", "coiffure": "ch_tresse", "cheveux": "blonde", "yeux": "green", "barbe": "", "tenue": "green", "centaure": "alezan"}],
		["enchant", "Maëron", "graveur de runes du clan", {"sexe": "homme", "classe": "mage", "peau": "taupe", "coiffure": "ch_longue", "cheveux": "white", "yeux": "blue", "barbe": "barbe_hiver", "tenue": "gray", "centaure": "gris"}]]],
	"elenwe": ["village", [
		["forge", "Caelan", "forgeron sylvain", {"sexe": "homme", "classe": "paladin", "peau": "light", "coiffure": "ch_longue_raie", "cheveux": "chestnut", "yeux": "green", "barbe": "", "tenue": "forest", "fantaisie": "oreilles_elfiques"}],
		["alchimie", "Liriel", "alchimiste sylvaine", {"sexe": "femme", "classe": "pretre", "peau": "light", "coiffure": "ch_longue", "cheveux": "blonde", "yeux": "green", "barbe": "", "tenue": "white", "fantaisie": "oreilles_elfiques"}],
		["enchant", "Aerwyn", "graveuse de runes sylvaine", {"sexe": "femme", "classe": "mage", "peau": "olive", "coiffure": "ch_chignon", "cheveux": "platinum", "yeux": "purple", "barbe": "", "tenue": "teal", "fantaisie": "oreilles_elfiques"}]]],
	"khazdur": ["village", [
		["alchimie", "Dorna", "alchimiste naine", {"sexe": "femme", "classe": "pretre", "peau": "taupe", "coiffure": "ch_tresse", "cheveux": "red", "yeux": "brown", "barbe": "", "tenue": "maroon"}],
		["enchant", "Bodvar", "graveur de runes nain", {"sexe": "homme", "classe": "paladin", "peau": "light", "coiffure": "ch_rase", "cheveux": "gray", "yeux": "gray", "barbe": "barbe_hiver", "tenue": "gray"}]]],
	"azurea": ["village", [
		["forge", "Aurèle", "forgeron des Arcanistes", {"sexe": "homme", "classe": "paladin", "peau": "olive", "coiffure": "ch_courte", "cheveux": "dark_brown", "yeux": "blue", "barbe": "barbe_courte", "tenue": "blue"}]]],
	"nordhal": ["feu", [
		["forge", "Ragnhild", "forgeronne du Guet du Nord", {"sexe": "femme", "classe": "barbare", "peau": "light", "coiffure": "ch_tresse", "cheveux": "blonde", "yeux": "blue", "barbe": "", "tenue": "gray"}],
		["alchimie", "Torstein", "rebouteux du Guet du Nord", {"sexe": "homme", "classe": "pretre", "peau": "light", "coiffure": "ch_longue", "cheveux": "ginger", "yeux": "gray", "barbe": "barbe_pleine", "tenue": "brown"}],
		["enchant", "Sölvi", "graveuse de runes du Guet du Nord", {"sexe": "femme", "classe": "mage", "peau": "light", "coiffure": "ch_queue", "cheveux": "white", "yeux": "blue", "barbe": "", "tenue": "navy"}]]],
	"septmers": ["capitainerie", [
		["forge", "Morvan", "forgeron du port", {"sexe": "homme", "classe": "barbare", "peau": "taupe", "coiffure": "ch_ebouriffee", "cheveux": "black", "yeux": "gray", "barbe": "barbe_courte", "tenue": "navy"}],
		["alchimie", "Soazig", "alchimiste des grèves", {"sexe": "femme", "classe": "pretre", "peau": "light", "coiffure": "ch_bouclee", "cheveux": "chestnut", "yeux": "blue", "barbe": "", "tenue": "teal"}],
		["enchant", "Riwal", "graveur de runes des marins", {"sexe": "homme", "classe": "mage", "peau": "olive", "coiffure": "ch_queue", "cheveux": "gray", "yeux": "green", "barbe": "", "tenue": "blue"}]]],
	"marches": ["camp", [
		["forge", "Hedda", "forgeronne des éclaireurs", {"sexe": "femme", "classe": "paladin", "peau": "brown", "coiffure": "ch_queue_haute", "cheveux": "black", "yeux": "brown", "barbe": "", "tenue": "gray"}],
		["alchimie", "Oswin", "apothicaire des éclaireurs", {"sexe": "homme", "classe": "pretre", "peau": "light", "coiffure": "ch_courte", "cheveux": "chestnut", "yeux": "green", "barbe": "barbe_courte", "tenue": "green"}],
		["enchant", "Bertille", "graveuse de runes des éclaireurs", {"sexe": "femme", "classe": "mage", "peau": "taupe", "coiffure": "ch_carre", "cheveux": "red", "yeux": "gray", "barbe": "", "tenue": "purple"}]]],
	"conclave": ["porte", [
		["forge", "Théodric", "forgeron du Conclave", {"sexe": "homme", "classe": "paladin", "peau": "bronze", "coiffure": "ch_rase", "cheveux": "gray", "yeux": "amber", "barbe": "barbe_pleine", "tenue": "maroon"}],
		["alchimie", "Isaure", "alchimiste du Conclave", {"sexe": "femme", "classe": "pretre", "peau": "amber", "coiffure": "ch_chignon", "cheveux": "white", "yeux": "gray", "barbe": "", "tenue": "white"}],
		["enchant", "Amaury", "graveur de runes du Conclave", {"sexe": "homme", "classe": "mage", "peau": "light", "coiffure": "ch_longue_raie", "cheveux": "platinum", "yeux": "purple", "barbe": "", "tenue": "purple"}]]],
}

const SALUTS := {
	"forge": "Le feu est chaud et l'enclume attend. Qu'est-ce qu'on forge ?",
	"alchimie": "L'alambic chante déjà. Montre-moi ce que tu as cueilli.",
	"enchant": "Les runes se tiennent tranquilles… pour l'instant. Quelle pièce veux-tu éveiller ?",
}
const ATELIERS := {"forge": "L'enclume de %s", "alchimie": "L'alambic de %s", "enchant": "La table runique de %s"}


## Les fiches d'habitant des artisans de la région dont le métier est appris.
static func pour(region: String, etat: Dictionary) -> Array:
	var liste: Array = []
	if not VILLAGES.has(region):
		return liste
	var v: Array = VILLAGES[region]
	var k := 0
	for a in v[1]:
		k += 1
		if not appris(etat, a[0]):
			continue
		var ap: Dictionary = {"style": "normale", "fantaisie": ""}
		ap.merge(a[3], true)
		liste.append({"id": "artisan_%s_%s" % [region, a[0]], "artisan": a[0], "nom": a[1], "role": a[2],
			"lieu": [v[0], -4 + k * 2, 5], "rayon": 1, "apparence": ap, "salut": SALUTS[a[0]]})
	return liste
