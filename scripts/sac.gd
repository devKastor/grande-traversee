extends RefCounted
## Le paquetage : plusieurs compartiments (le sac, les herbes, les soins, le minerai…), chacun ses places,
## 99 objets par place. Les quantités vivent dans l'état des quêtes (sauvegardé) : « potions », « sac_branche ».
## Une place de plus s'achète partout, d'un clic sur la case « + » au bout de chaque compartiment, sans plafond :
## seul le prix, qui grimpe à chaque place, garde un défi.

const PAR_PLACE := 99    # une pile par place (l'auteur : 5, c'était trop peu)
## [id, nom, icône, places de départ, métier qui en vend les places ("" : le marchand du village), qui les vend]
const COMPARTIMENTS := [
	["sac", "Sac", "sac", 4, "", "le marchand du village"],
	["herbes", "Herbes", "trefle", 3, "herbo", "Nadia, l'herboriste"],
	["soins", "Soins", "potion", 4, "alchimie", "Ilyas, l'alchimiste"],
	["minerai", "Minerai", "fer", 3, "minage", "Dagna, la mineuse"],
	["forge", "Forge", "lingot_fer", 2, "forge", "Kadir, le forgeron"],
	["arcanes", "Arcanes", "eclat_fil", 2, "enchant", "Cassien, l'enchanteur"],
	["materiaux", "Matériaux", "branche", 3, "", "le marchand du village"],
]
## Où se range chaque objet ; ce qui n'est pas listé va dans le sac (objets de quête, curiosités).
const RANGEMENT := {
	"potions": "soins", "sac_the": "soins", "sac_onguent": "soins",
	"sac_p_trefle": "soins", "sac_p_palme": "soins", "sac_p_cendre": "soins", "sac_p_ambre": "soins", "sac_p_remede": "soins",
	"sac_p_lotus": "soins", "sac_p_fougere": "soins", "sac_p_lune": "soins", "sac_p_algue": "soins", "sac_p_veilleuse": "soins",
	"sac_p_lichen": "soins", "sac_p_azur": "soins", "sac_p_ilyas": "soins",
	"sac_p_grand_lotus": "soins", "sac_p_braise": "soins", "sac_p_orage": "soins",
	"sac_mousse": "herbes", "sac_palme": "herbes", "sac_racine": "herbes", "sac_armoise": "herbes", "sac_pollen": "herbes",
	"sac_trefle": "herbes", "sac_lotus": "herbes", "sac_sauge": "herbes", "sac_fougere_argent": "herbes", "sac_lunaire": "herbes",
	"sac_veilleuse": "herbes", "sac_fleur_azur": "herbes", "sac_lichen_givre": "herbes", "sac_algue_greve": "herbes",
	"sac_cuivre": "minerai", "sac_fer": "minerai", "sac_arcanium": "minerai", "sac_obsidienne": "minerai",
	"sac_argent_roche": "minerai", "sac_pierre_givre": "minerai", "sac_sel": "minerai",
	"sac_fiole": "forge", "sac_lingot_cuivre": "forge", "sac_lingot_fer": "forge", "sac_lingot_arcanium": "forge", "sac_lingot_argent": "forge",
	"sac_eclat_fil": "arcanes", "sac_encre_runique": "arcanes", "sac_eclat_envers": "arcanes",
	"sac_branche": "materiaux", "sac_argile": "materiaux", "sac_laine": "materiaux", "sac_indigo": "materiaux",
	"sac_plume_hurlevent": "materiaux", "sac_dent_scorbrase": "materiaux",
	"sac_perle_cendre": "arcanes", "sac_ambre_dune": "arcanes", "sac_coeur_braise": "arcanes", "sac_verre_foudre": "arcanes",
	"sac_eclat_etoile": "arcanes",
}
## [clé dans l'état, nom, icône]
const OBJETS := [["potions", "Potion de soin", "potion"],
	["sac_p_trefle", "Onguent de trèfle", "trefle"], ["sac_p_palme", "Élixir de palme", "palme"],
	["sac_p_cendre", "Baume de cendre", "perle_cendre"], ["sac_p_ambre", "Élixir d'ambre", "ambre_dune"],
	["sac_p_remede", "Remède des dunes", "racine"], ["sac_p_lotus", "Eau de lotus", "lotus"],
	["sac_p_fougere", "Baume de fougère", "fougere_argent"], ["sac_p_lune", "Philtre de lune", "lunaire"],
	["sac_p_algue", "Bouillon d'algue", "algue_greve"], ["sac_p_veilleuse", "Larme de veilleuse", "veilleuse"],
	["sac_p_lichen", "Infusion de lichen", "lichen_givre"], ["sac_p_azur", "Élixir d'azur", "fleur_azur"], ["sac_p_ilyas", "Élixir d'Ilyas", "potion"],
	["sac_p_grand_lotus", "Grande eau de lotus", "p_grand_lotus"], ["sac_p_braise", "Élixir de braise-vive", "p_braise"], ["sac_p_orage", "Rosée d'orage", "p_orage"], ["sac_branche", "Branche de lande", "branche"],
	["sac_mousse", "Mousse lumineuse", "mousse"], ["sac_palme", "Palme d'aube", "palme"],
	["sac_racine", "Racine-de-mirage", "racine"], ["sac_argile", "Argile de l'oued", "argile"],
	["sac_epices", "Paquet d'épices", "epices"], ["sac_gourde", "Gourde de Nour", "fiole"], ["sac_sel", "Fleur de sel", "sel"],
	["sac_armoise", "Armoise des dunes", "armoise"], ["sac_the", "Thé du désert", "the"], ["sac_huile", "Huile de graine des dunes", "huile"], ["sac_meche", "Mèche de coton tressé", "meche"], ["sac_pollen", "Pollen de fleur-luciole", "pollen"], ["sac_onguent", "Onguent de veille", "onguent"], ["sac_laine", "Toison de chameau", "laine"], ["sac_indigo", "Pain d'indigo de Néfra", "indigo"], ["sac_trefle", "Trèfle des landes", "trefle"], ["sac_lotus", "Lotus du lac", "lotus"], ["sac_ecaille", "Écaille de Khamsin", "ecaille"], ["sac_sauge", "Sauge-du-vent", "sauge"], ["sac_fougere_argent", "Fougère d'argent", "fougere_argent"], ["sac_lunaire", "Lunaire", "lunaire"], ["sac_veilleuse", "Veilleuse", "veilleuse"], ["sac_argent_roche", "Argent-de-roche", "argent_roche"], ["sac_pierre_givre", "Pierre de givre", "pierre_givre"], ["sac_feuille", "Feuille scellée de la Sylve", "feuille"],
	["sac_cuivre", "Cuivre", "cuivre"], ["sac_fer", "Minerai de fer", "fer"],
	["sac_arcanium", "Éclat d'arcanium", "arcanium"], ["sac_obsidienne", "Obsidienne", "obsidienne"],
	["sac_fiole", "Fiole de verre", "fiole"], ["sac_lingot_cuivre", "Lingot de cuivre", "lingot_cuivre"],
	["sac_lingot_fer", "Lingot de fer", "lingot_fer"], ["sac_lingot_arcanium", "Lingot d'arcanium", "lingot_arcanium"],
	["sac_lingot_argent", "Lingot d'argent-de-roche", "lingot_argent"],
	["sac_eclat_fil", "Éclat du Fil", "eclat_fil"], ["sac_fleur_azur", "Fleur d'azur", "fleur_azur"],
	["sac_encre_runique", "Encre runique", "encre_runique"], ["sac_lichen_givre", "Lichen de givre", "lichen_givre"], ["sac_algue_greve", "Algue des grèves", "algue_greve"],
	["sac_plume_hurlevent", "Plume de hurlevent", "plume_hurlevent"], ["sac_dent_scorbrase", "Dent de scorbrase", "dent_scorbrase"],
	["sac_perle_cendre", "Perle de cendre", "perle_cendre"], ["sac_ambre_dune", "Ambre des dunes", "ambre_dune"],
	["sac_coeur_braise", "Cœur de braise", "coeur_braise"], ["sac_verre_foudre", "Verre de foudre", "verre_foudre"],
	["sac_eclat_etoile", "Éclat d'étoile", "eclat_etoile"], ["sac_eclat_envers", "Éclat de l'Envers", "eclat_envers"]]


## La petite note affichée au survol d'un objet du sac : d'où il vient, à quoi il sert.
const NOTES := {
	"sac_plume_hurlevent": "Une rémige tombée d'un hurlevent, raide comme une lame. Les archers d'Ambiosse en empennent leurs flèches.",
	"sac_dent_scorbrase": "Un croc de scorbrase, encore chaud au bout. Les Marcheurs en font des pendentifs contre la soif.",
	"sac_perle_cendre": "Une perle grise née dans la cendre du volcan. Ilyas en tire un baume qui durcit la peau : deux doses.",
	"sac_ambre_dune": "Une goutte d'ambre où dort un insecte d'avant les dunes. Ilyas en fait un élixir qui attise la force : deux doses.",
	"sac_coeur_braise": "Une pierre qui bat comme un cœur, et qui chauffe la main. Cassien dit qu'une rune y tiendrait pour toujours.",
	"sac_verre_foudre": "Là où la foudre frappe le sable, elle laisse une branche de verre. Les marchands de Sablerive en rêvent.",
	"sac_eclat_etoile": "Un éclat tombé du ciel, qui luit sans flamme. On n'en trouve pas deux dans une vie. Ou peut-être que si.",
	"sac_the": "Le thé de Fadil, armoise et fleur de sel. À boire (clic) : soigne un peu, et le pas porte mieux dans le sable.",
	"potions": "Rend 25 PV à une créature, en combat ou depuis l'onglet Équipe.",
	"sac_branche": "Du bois de lande de La Hurlante. Charpentiers et bâtisseurs en demandent.",
	"sac_mousse": "Elle luit dans la jungle du sud. Les herboristes en font des onguents.",
	"sac_palme": "Une palme qui ne s'ouvre qu'à l'aube, à la palmeraie de Sablerive.",
	"sac_racine": "Elle brille sous le sable des dunes. Un ingrédient d'alchimiste.",
	"sac_argile": "L'argile rouge de l'oued : on en fait des briques, et des forges.",
	"sac_epices": "Le paquet d'épices à livrer. Ce n'est pas à toi.",
	"sac_gourde": "La gourde de Nour, à lui rapporter.",
	"sac_huile": "L'huile pressée par Nadia, pour la lanterne du quai. Elle brûle clair et sans fumée.",
	"sac_meche": "La mèche tressée par Zineb, pour la lanterne du quai. Trois brins : un pour chaque vent.",
	"sac_pollen": "Cueilli la nuit, dans la palmeraie de Sablerive : il luit encore dans la bourse.",
	"sac_onguent": "Sur les paupières, la nuit s'éclaircit autour de toi pendant trois minutes. Inutile en plein jour.",
	"sac_laine": "Tondue sur Pistache ou Datte, les chamelles de Fadil. Chaude, rêche, et elle sent le chameau.",
	"sac_indigo": "La teinture des Marcheurs, pressée en pain à Néfra. Elle ne passe jamais au soleil.",
	"sac_sel": "Fleur de sel des grèves : verre, conserves, et quelques remèdes.",
	"sac_armoise": "Herbe amère des dunes. Les alchimistes la distillent.",
	"sac_trefle": "Un trèfle des landes : base de bien des potions.",
	"sac_lotus": "Lotus du lac de mana. On dit qu'il garde un peu de sa lueur.",
	"sac_ecaille": "Une écaille du dragon des sables. Précieuse, et elle le sait.",
	"sac_sauge": "La sauge que le vent des Steppes couche dans l'herbe.",
	"sac_fougere_argent": "Une fougère aux reflets d'argent, du sous-bois de la Sylve.",
	"sac_lunaire": "Elle ne fleurit que sous la lune. Les enchanteurs l'aiment.",
	"sac_veilleuse": "Une petite fleur qui luit la nuit, dans les clairières.",
	"sac_argent_roche": "Du minerai des pentes de Khazdur. La forge en tire des lingots d'argent.",
	"sac_pierre_givre": "Une pierre froide comme l'hiver du Nordhal.",
	"sac_feuille": "La feuille scellée de la Sylve, à remettre. On ne l'ouvre pas.",
	"sac_cuivre": "Du cuivre de l'oued. La forge en fait des lingots.",
	"sac_fer": "Du minerai des Dents Rouges : à fondre à la forge, ou à livrer.",
	"sac_arcanium": "De la magie figée dans la roche. Il faut être compagnon pour la détacher.",
	"sac_obsidienne": "Le verre noir du volcan. On en souffle des fioles.",
	"sac_fiole": "Une fiole soufflée à la forge, pour les alchimistes.",
	"sac_lingot_cuivre": "Un lingot de cuivre, prêt pour l'artisan.",
	"sac_lingot_fer": "Un lingot de fer : armes, armures, et palissades.",
	"sac_lingot_arcanium": "Un lingot d'arcanium. Les lames qui en sont faites ne s'émoussent pas.",
	"sac_lingot_argent": "Un lingot d'argent-de-roche, le métal des nains.",
	"sac_eclat_fil": "Un éclat du Fil, tiède au toucher. Les enchanteurs en rêvent.",
	"sac_fleur_azur": "Une fleur des jardins d'Azuréa, d'un bleu impossible.",
	"sac_encre_runique": "L'encre des runes, pour enchanter.",
	"sac_lichen_givre": "Un lichen qui pousse sur la glace du Nordhal.",
	"sac_algue_greve": "Une algue des grèves des Sept Mers.",
	"sac_eclat_envers": "Un éclat de l'Envers. Froid, violet. Mieux vaut ne pas le garder trop longtemps.",
}


## Ce qu'un marchand donne pour une unité ; 0 : objet de quête, il ne se vend pas.
## Ce qui s'utilise depuis le sac (clic : « Boire », « Appliquer »… ou « Jeter ») : [bouton, question].
const BOISSONS := {"sac_the": ["Boire", "le boire"], "sac_onguent": ["Appliquer", "l'appliquer"]}
const QUETE := ["sac_epices", "sac_gourde", "sac_feuille", "sac_huile", "sac_meche"]
const PRECIEUX := ["sac_ecaille", "sac_arcanium", "sac_eclat_fil", "sac_eclat_envers", "sac_encre_runique", "sac_lingot_arcanium", "sac_lingot_argent"]
## Ce qu'on fait d'un objet : les ouvrages de tous les métiers qui le demandent (pièces de forge comprises)
## et les quêtes qui le réclament. Chargé à la demande (load) : sac.gd reste sans dépendance au chargement.
static func usages(cle: String) -> Array:
	var l: Array = []
	var recettes: Dictionary = load("res://scripts/metiers.gd").RECETTES
	for m in recettes:
		for rec in recettes[m]:
			if rec[3].has(cle) and not l.has(rec[1]):
				l.append(rec[1])
	var eq = load("res://scripts/equipement.gd")
	for f in eq.FORGE:
		if f[1].has(cle) and not l.has(eq.PIECES[f[0]][0]):
			l.append(eq.PIECES[f[0]][0])
	for q in load("res://scripts/quetes.gd").QUETES:
		var demande: bool = q.get("compte", "") == cle or q.get("aussi", []).any(func(a): return a[0] == cle)
		if demande and not l.has("quête « %s »" % q["titre"]):
			l.append("quête « %s »" % q["titre"])
	return l


## « Sert à : a, b, c… » en une ligne (au plus n usages), ou "" si l'objet ne sert à rien de fabriqué.
static func utilite(cle: String, n := 4) -> String:
	var u := usages(cle)
	if u.is_empty():
		return ""
	var plus := u.size() > n
	return "Sert à : " + ", ".join(u.slice(0, n)) + ("…" if plus else ".")


## La fiche d'un objet pour une bulle : son nom, ce qu'on en dit, son effet de potion, à quoi il sert, sa valeur.
static func fiche_objet(cle: String) -> String:
	var t := ""
	for o in OBJETS:
		if o[0] == cle:
			t = o[1]
	if cle == "potions":
		t = "Potion de soin"
	if NOTES.has(cle):
		t += "\n" + str(NOTES[cle])
	var pot: Dictionary = load("res://scripts/potions.gd").CATALOGUE
	if pot.has(cle) and not NOTES.has(cle):
		t += "\nEn combat : " + load("res://scripts/potions.gd").texte(cle)
		if pot[cle].has("soin") or pot[cle].has("soin_pct"):
			t += "\nSoigne aussi hors combat (fiche C, onglet Équipe)."
	var u := utilite(cle, 8)
	if u != "":
		t += "\n" + u
	elif not pot.has(cle) and not cle in QUETE:
		t += "\nNe sert à aucun ouvrage : il se vend."
	if valeur(cle) > 0:
		t += "\nSe vend %d pièce%s." % [valeur(cle), "s" if valeur(cle) > 1 else ""]
	return t


static func valeur(cle: String) -> int:
	if cle in QUETE:
		return 0
	if cle == "potions":
		return 5
	if cle.begins_with("sac_p_"):    # les potions d'alchimie : plus chères qu'une potion de soin, sans plus
		return maxi(9, preload("res://scripts/rarete.gd").prix(cle))    # les grands soins, au prix de leur rareté
	var r: int = preload("res://scripts/rarete.gd").prix(cle)    # la rareté fixe le prix plancher
	if cle in PRECIEUX:
		return maxi(12, r)
	if cle.begins_with("sac_lingot") or cle == "sac_fiole":
		return maxi(6, r)
	return r


static func compartiment(cle: String) -> String:
	return RANGEMENT.get(cle, "sac")


static func fiche(comp: String) -> Array:
	for c in COMPARTIMENTS:
		if c[0] == comp:
			return c
	return COMPARTIMENTS[0]


static func places(etat: Dictionary, comp := "sac") -> int:
	return int(etat.get("places_" + comp, fiche(comp)[3]))


static func utilisees(etat: Dictionary, comp := "sac") -> int:
	var n := 0
	for o in OBJETS:
		if compartiment(o[0]) == comp:
			n += ceili(int(etat.get(o[0], 0)) / float(PAR_PLACE))
	return n


## Vrai si on peut ajouter un objet de cette sorte sans dépasser les places de son compartiment.
static func peut_ajouter(etat: Dictionary, cle: String) -> bool:
	var q := int(etat.get(cle, 0))
	if q % PAR_PLACE != 0:
		return true
	var comp := compartiment(cle)
	return utilisees(etat, comp) < places(etat, comp)


## Chaque place coûte un peu plus que la précédente du même compartiment : 30 pièces la première
## achetée, puis 45, 60… (l'exponentiel montait à 9 500 : trop, selon l'auteur).
static func prix_place(etat: Dictionary, comp := "sac") -> int:
	var n := places(etat, comp) - int(fiche(comp)[3])
	var p := 30.0 + 10.0 * n + 0.5 * n * n
	return int(round(p / 5.0)) * 5


## Ajoute des places à un compartiment.
static func agrandir(etat: Dictionary, comp: String, n := 1) -> void:
	etat["places_" + comp] = places(etat, comp) + n


## Une partie d'avant les compartiments : les places achetées vont au sac, et aucun compartiment
## n'a moins de places que ce qu'il contient déjà (rien ne se perd au passage).
static func migrer(etat: Dictionary) -> void:
	if not etat.has("sac_places"):
		return
	var achetees := maxi(0, int(etat["sac_places"]) - 6)
	etat.erase("sac_places")
	etat["places_sac"] = int(fiche("sac")[3]) + achetees
	for c in COMPARTIMENTS:
		etat["places_" + c[0]] = maxi(places(etat, c[0]), utilisees(etat, c[0]))
