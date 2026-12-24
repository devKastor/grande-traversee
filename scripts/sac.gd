extends RefCounted
## Le sac : des places limitées, 5 objets par place. Les quantités vivent dans l'état des quêtes
## (sauvegardé) : « potions », « sac_branche », « sac_mousse ». On achète des places à la Halle.

const PAR_PLACE := 5
const PLACES_DEPART := 6
const PLACES_MAX := 36    # six rangées ; le prix grimpe vite (prix_place) pour garder un défi
## [clé dans l'état, nom, icône]
const OBJETS := [["potions", "Potion de soin", "potion"], ["sac_branche", "Branche de lande", "branche"],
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
	["sac_encre_runique", "Encre runique", "encre_runique"], ["sac_lichen_givre", "Lichen de givre", "lichen_givre"], ["sac_algue_greve", "Algue des grèves", "algue_greve"], ["sac_eclat_envers", "Éclat de l'Envers", "eclat_envers"]]


## La petite note affichée au survol d'un objet du sac : d'où il vient, à quoi il sert.
const NOTES := {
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
static func valeur(cle: String) -> int:
	if cle in QUETE:
		return 0
	if cle == "potions":
		return 5
	if cle in PRECIEUX:
		return 12
	if cle.begins_with("sac_lingot") or cle == "sac_fiole":
		return 6
	return 2


static func places(etat: Dictionary) -> int:
	return int(etat.get("sac_places", PLACES_DEPART))


static func utilisees(etat: Dictionary) -> int:
	var n := 0
	for o in OBJETS:
		n += ceili(int(etat.get(o[0], 0)) / float(PAR_PLACE))
	return n


## Vrai si on peut ajouter un objet de cette sorte sans dépasser les places.
static func peut_ajouter(etat: Dictionary, cle: String) -> bool:
	var q := int(etat.get(cle, 0))
	if q % PAR_PLACE != 0:
		return true
	return utilisees(etat) < places(etat)


## Chaque place coûte un peu plus que la précédente, sans s'emballer : 30 pièces la 7e,
## environ 180 la 17e, 430 la 27e, 740 la 36e (l'exponentiel montait à 9 500 : trop, selon l'auteur).
static func prix_place(etat: Dictionary) -> int:
	var n := places(etat) - PLACES_DEPART
	var p := 30.0 + 10.0 * n + 0.5 * n * n
	return int(round(p / 5.0)) * 5
