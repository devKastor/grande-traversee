extends "res://scripts/interieur.gd"
## Les Ruines de Tal-Ashir : une cité de grès engloutie par le sable. Chaque salle est une pièce
## fermée (même interface que l'intérieur d'une maison) : des gardiens « défaits » par une petite
## fissure de la Brèche barrent le passage ; une fois tombés, la grille du fond se lève.
## Deux étages de deux salles, puis le cœur, où dort le Gardien ensablé.

## [créature, niveau, case x, case y]
const SALLES := [
	{"nom": "Tal-Ashir — la rue engloutie", "etage": 1,
		"texte": "Le sable a tout pris, sauf les colonnes. Une statue tourne la tête vers toi.",
		"gardiens": [["garde_gres", 6, 7, 5]], "coffre": null,
		"colonnes": [[2, 4], [11, 4], [2, 8], [11, 8]], "rochers": [[4, 7], [9, 6]]},
	{"nom": "Tal-Ashir — le marché des scribes", "etage": 1,
		"texte": "Des tablettes brisées jonchent les étals. Quelque chose gratte sous le sable.",
		"gardiens": [["scarabee_defait", 6, 4, 5], ["garde_gres", 7, 10, 5]], "coffre": [12, 8],
		"colonnes": [[2, 4], [7, 8]], "rochers": [[1, 7], [10, 8], [5, 8]]},
	{"nom": "Tal-Ashir — les citernes", "etage": 2,
		"texte": "Tu descends. L'air est frais, l'eau a disparu depuis longtemps. Une lueur violette danse au fond.",
		"gardiens": [["scarabee_defait", 7, 3, 6], ["ombre_citerne", 7, 10, 6]], "coffre": null,
		"colonnes": [[4, 4], [9, 4], [4, 8], [9, 8]], "rochers": [[1, 5], [12, 5]]},
	{"nom": "Tal-Ashir — la salle des gardes", "etage": 2,
		"texte": "Des lances rouillées, un banc renversé. Les gardes de pierre n'ont jamais quitté leur poste.",
		"gardiens": [["garde_gres", 8, 4, 5], ["ombre_citerne", 8, 9, 5], ["scarabee_defait", 8, 7, 7]],
		"coffre": [1, 8], "colonnes": [[3, 4], [10, 4]], "rochers": [[12, 7], [6, 8]]},
	{"nom": "Tal-Ashir — le cœur de la fissure", "etage": 2,
		"texte": "Au milieu de la salle, le sol est fendu. Une lumière violette en suinte, lente, comme une respiration.",
		"gardiens": [["gardien_ensable", 11, 7, 4]], "coffre": null, "boss": true,
		"colonnes": [[2, 4], [11, 4], [2, 8], [11, 8]], "rochers": []},
]
## Ce que chaque coffre garde, la première fois.
const TRESORS := {1: "cimeterre", 3: "bottes"}

## Les Citernes englouties, sous le lac de Néfra : la source du fond du monde.
const CITERNES := [
	{"nom": "Citernes — l'escalier des fontainiers", "etage": 1,
		"texte": "Des marches usées descendent sous le lac. L'air sent la pierre mouillée ; l'eau chante quelque part.",
		"gardiens": [["fontainier", 13, 7, 5]], "coffre": null,
		"colonnes": [[2, 4], [11, 4], [2, 8], [11, 8]], "rochers": [[5, 7]]},
	{"nom": "Citernes — la salle des vannes", "etage": 1,
		"texte": "De grandes vannes de bronze, fermées depuis des siècles. Derrière, l'eau gronde.",
		"gardiens": [["ombre_citerne", 13, 4, 5], ["fontainier", 14, 10, 6]], "coffre": [12, 8],
		"colonnes": [[3, 4], [10, 4]], "rochers": [[1, 7], [7, 8]]},
	{"nom": "Citernes — le bassin noir", "etage": 2,
		"texte": "Un bassin sans fond, noir comme l'encre. Une lueur violette y dort, très loin dessous.",
		"gardiens": [["ombre_citerne", 14, 3, 6], ["scarabee_defait", 14, 10, 6], ["fontainier", 15, 7, 4]], "coffre": [1, 8],
		"colonnes": [[4, 4], [9, 4]], "rochers": [[12, 6]]},
	{"nom": "Citernes — la source du fond du monde", "etage": 2,
		"texte": "L'eau monte d'une fente dans la roche, claire et froide. Mais au bord de la fente, la lumière est violette.",
		"gardiens": [["gardienne_source", 17, 7, 4]], "coffre": null, "boss": true,
		"colonnes": [[2, 4], [11, 4], [2, 8], [11, 8]], "rochers": []},
]
const TRESORS_CITERNES := {1: "anneau", 2: "casque_cuivre"}

## Les Racines de l'Aïeul, sous le plus vieil arbre de la Sylve : la Brèche y a touché la sève.
const RACINES := [
	{"nom": "Racines de l'Aïeul — la descente", "etage": 1,
		"texte": "Tu descends entre deux racines grosses comme des maisons. La terre sent la sève, et le fer.",
		"gardiens": [["rongeracine", 19, 7, 5]], "coffre": null,
		"colonnes": [[2, 4], [11, 4], [3, 8], [10, 8]], "rochers": [[5, 7]]},
	{"nom": "Racines de l'Aïeul — les galeries rongées", "etage": 1,
		"texte": "Des galeries partout, rondes et lisses. Quelque chose les a creusées en mangeant le bois vivant.",
		"gardiens": [["seve_noire", 19, 4, 5], ["rongeracine", 20, 10, 6]], "coffre": [12, 8],
		"colonnes": [[3, 4], [10, 4]], "rochers": [[1, 7], [7, 8]]},
	{"nom": "Racines de l'Aïeul — la sève qui remonte", "etage": 2,
		"texte": "La sève coule le long des racines, mais vers le haut. Elle est noire, et elle luit violet.",
		"gardiens": [["seve_noire", 20, 3, 6], ["rongeracine", 20, 10, 6], ["seve_noire", 21, 7, 4]], "coffre": [1, 8],
		"colonnes": [[4, 4], [9, 4]], "rochers": [[12, 6]]},
	{"nom": "Racines de l'Aïeul — la plus vieille racine", "etage": 2,
		"texte": "Au fond, la plus vieille racine s'est fendue. Une ronce violette en sort, et elle respire.",
		"gardiens": [["coeur_ronce", 22, 7, 4]], "coffre": null, "boss": true,
		"colonnes": [[2, 4], [11, 4], [2, 8], [11, 8]], "rochers": []},
]
const TRESORS_RACINES := {1: "gants_ecorce", 2: "tunique_fougere"}

## La mine de l'est, sous les pentes de Khazdur : fermée depuis qu'on y entend gratter.
const MINE := [
	{"nom": "Mine de l'est — la galerie d'entrée", "etage": 1,
		"texte": "Des rails rouillés, des étais rongés. Au loin, quelque chose gratte, puis se tait quand tu t'arrêtes.",
		"gardiens": [["ronge_etai", 23, 7, 5]], "coffre": null,
		"colonnes": [[2, 4], [11, 4], [3, 8], [10, 8]], "rochers": [[5, 7], [9, 6]]},
	{"nom": "Mine de l'est — le puits aux wagonnets", "etage": 1,
		"texte": "Les wagonnets sont renversés, leur minerai répandu. Il luit violet par endroits.",
		"gardiens": [["ronge_etai", 23, 4, 5], ["bulle_fil", 24, 10, 6]], "coffre": [12, 8],
		"colonnes": [[3, 4], [10, 4]], "rochers": [[1, 7], [7, 8]]},
	{"nom": "Mine de l'est — la veine du Fil", "etage": 2,
		"texte": "Une veine de lumière bleue court dans la paroi : le Fil, qui porte la magie du monde. Elle est fendue de violet.",
		"gardiens": [["bulle_fil", 24, 3, 6], ["ronge_etai", 24, 10, 6], ["bulle_fil", 25, 7, 4]], "coffre": [1, 8],
		"colonnes": [[4, 4], [9, 4]], "rochers": [[12, 6]]},
	{"nom": "Mine de l'est — le cœur du filon", "etage": 2,
		"texte": "Au fond, la roche s'est levée. Un géant de pierre et de Fil, fendu en deux, garde la fissure de son corps.",
		"gardiens": [["fendu", 26, 7, 4]], "coffre": null, "boss": true,
		"colonnes": [[2, 4], [11, 4], [2, 8], [11, 8]], "rochers": []},
]
const TRESORS_MINE := {1: "torche_galeries", 2: "bottes_ferrees"}

## Les Voûtes du Fil, sous les ruines d'Azuréa : les salles des bâtisseurs des arches, où le Fil se défait.
const VOUTES := [
	{"nom": "Voûtes du Fil — l'escalier des runes", "etage": 1,
		"texte": "Des marches blanches, des runes à chaque palier. Plus bas, certaines ne luisent plus : elles saignent violet.",
		"gardiens": [["glyphe_defait", 26, 7, 5]], "coffre": null,
		"colonnes": [[2, 4], [11, 4], [3, 8], [10, 8]], "rochers": [[5, 7], [9, 6]]},
	{"nom": "Voûtes du Fil — la salle des inscriptions", "etage": 1,
		"texte": "Les murs sont couverts d'écriture. Aubin donnerait tout pour la lire ; toi, tu entends quelque chose qui colle au sol.",
		"gardiens": [["trame_noire", 26, 4, 5], ["glyphe_defait", 27, 10, 6]], "coffre": [12, 8],
		"colonnes": [[3, 4], [10, 4]], "rochers": [[1, 7], [7, 8]]},
	{"nom": "Voûtes du Fil — la trame déchirée", "etage": 2,
		"texte": "Le Fil court au sol en grandes lignes bleues, comme les fils d'un métier à tisser. Plusieurs sont rompus.",
		"gardiens": [["trame_noire", 27, 3, 6], ["glyphe_defait", 27, 10, 6], ["trame_noire", 28, 7, 4]], "coffre": [1, 8],
		"colonnes": [[4, 4], [9, 4]], "rochers": [[12, 6]]},
	{"nom": "Voûtes du Fil — le métier brisé", "etage": 2,
		"texte": "Au fond, un grand métier de pierre et de lumière. Celui qui le tient tisse à l'envers, et la fissure grandit à chaque passe.",
		"gardiens": [["tisserand", 29, 7, 4]], "coffre": null, "boss": true,
		"colonnes": [[2, 4], [11, 4], [2, 8], [11, 8]], "rochers": []},
]
const TRESORS_VOUTES := {1: "chapeau_azur", 2: "robe_trame"}

## La Caverne figée, sous les glaces du Guet du Nord : le froid de la Brèche y dort, gardé par les Guerriers.
const CAVERNE := [
	{"nom": "Caverne figée — la bouche de glace", "etage": 1,
		"texte": "Des glaçons comme des crocs. Le froid, ici, ne mord pas : il serre, et il ne lâche plus.",
		"gardiens": [["fige", 30, 7, 5]], "coffre": null,
		"colonnes": [[2, 4], [11, 4], [3, 8], [10, 8]], "rochers": [[5, 7], [9, 6]]},
	{"nom": "Caverne figée — la salle des chasseurs", "etage": 1,
		"texte": "Des silhouettes dans la glace des murs : des bêtes, des chasseurs, la lance levée. Personne ne les a jamais dégagés.",
		"gardiens": [["pilier_givre", 30, 4, 5], ["fige", 31, 10, 6]], "coffre": [12, 8],
		"colonnes": [[3, 4], [10, 4]], "rochers": [[1, 7], [7, 8]]},
	{"nom": "Caverne figée — le lac sous la glace", "etage": 2,
		"texte": "Sous tes pieds, un lac pris dans la glace. Quelque chose y luit, violet, comme un œil qui ne cligne pas.",
		"gardiens": [["fige", 31, 3, 6], ["pilier_givre", 31, 10, 6], ["fige", 32, 7, 4]], "coffre": [1, 8],
		"colonnes": [[4, 4], [9, 4]], "rochers": [[12, 6]]},
	{"nom": "Caverne figée — le cœur de l'hiver", "etage": 2,
		"texte": "Au fond, la fissure, prise dans la glace. Devant elle, ce qui en est sorti : un froid qui a pris forme, et qui s'éveille.",
		"gardiens": [["coeur_fige", 33, 7, 4]], "coffre": null, "boss": true,
		"colonnes": [[2, 4], [11, 4], [2, 8], [11, 8]], "rochers": []},
]
const TRESORS_CAVERNE := {1: "collier_givre", 2: "bottes_fourrees"}
const FAILLE := [
	{"nom": "Faille aux Disparus — la descente", "etage": 1,
		"texte": "L'échelle des éclaireurs s'arrête ici. Plus bas, la roche est noire, lisse, et elle bourdonne doucement.",
		"gardiens": [["venturne_defaite", 40, 4, 5], ["harfroid_defait", 40, 10, 6]], "coffre": null,
		"colonnes": [[2, 4], [11, 4]], "rochers": [[5, 8], [9, 7]]},
	{"nom": "Faille aux Disparus — le bivouac abandonné", "etage": 1,
		"texte": "Trois couvertures, un feu froid, des cartes clouées à la paroi. Les éclaireurs ont campé ici. Puis ils sont descendus.",
		"gardiens": [["sablovore_defait", 41, 3, 6], ["gueulombre_defaite", 41, 10, 5]], "coffre": [12, 8],
		"colonnes": [[3, 4], [10, 4]], "rochers": [[1, 8]], "bivouac": true},
	{"nom": "Faille aux Disparus — le puits des échos", "etage": 2,
		"texte": "Une voix t'appelle par ton nom. Puis une autre, puis la tienne. Rien de ce qui parle ici n'a de bouche.",
		"gardiens": [["echo_envers", 42, 3, 5], ["azurine_defaite", 42, 10, 6], ["echo_envers", 43, 7, 4]], "coffre": [1, 8],
		"colonnes": [[4, 4], [9, 4]], "rochers": [[12, 6]]},
	{"nom": "Faille aux Disparus — le seuil", "etage": 2,
		"texte": "La fissure s'ouvre au fond, et elle respire. Devant elle, ce qui imite les voix des disparus se déplie, et se tourne vers toi.",
		"gardiens": [["appeleur", 45, 7, 4]], "coffre": null, "boss": true,
		"colonnes": [[2, 4], [11, 4], [2, 8], [11, 8]], "rochers": []},
]
const TRESORS_FAILLE := {1: "cape_eclaireur", 2: "anneau_echo"}
## Le Seuil, premier étage sous la Brèche (acte II, provisoire) : derrière la porte du Bastion.
const SEUIL := [
	{"nom": "Le Seuil — la rampe des pieux", "etage": 1,
		"texte": "Les éclaireurs ont planté des pieux tout le long de la rampe, comme une rampe d'escalier. Plus bas, les couleurs s'effacent.",
		"gardiens": [["harfroid_defait", 46, 3, 5], ["venturne_defaite", 46, 10, 6]], "coffre": null,
		"colonnes": [[2, 4], [11, 4]], "rochers": [[6, 8]]},
	{"nom": "Le Seuil — la salle sans couleur", "etage": 2,
		"texte": "Ici, même ta torche brûle gris. Le mana tremble dans l'air comme une corde trop tendue.",
		"gardiens": [["echo_envers", 47, 3, 5], ["gueulombre_defaite", 47, 10, 5], ["echo_envers", 48, 7, 4]], "coffre": [12, 8],
		"colonnes": [[4, 4], [9, 4]], "rochers": [[1, 8], [12, 6]], "bivouac": true},
	{"nom": "Le Seuil — là où Aubert attendait", "etage": 2,
		"texte": "Une voix connue t'appelle par ton nom. Tu l'as déjà fait taire une fois. Elle a appris de nouvelles voix.",
		"gardiens": [["appeleur", 50, 7, 4]], "coffre": null, "boss": true,
		"colonnes": [[2, 4], [11, 4], [2, 8], [11, 8]], "rochers": []},
	{"nom": "Le Seuil — les marches taillées", "etage": 3,
		"texte": "Derrière le cœur, la roche cède la place à des marches. Taillées, usées au milieu par des pas que personne n'a vus.",
		"gardiens": [["harfroid_defait", 52, 3, 5], ["echo_envers", 52, 10, 5], ["sablovore_defait", 53, 7, 7]], "coffre": [1, 8],
		"colonnes": [[3, 4], [10, 4]], "rochers": [[12, 8]]},
	{"nom": "Le Seuil — la salle des porteurs de lampe", "etage": 3,
		"texte": "Une salle ronde, comme balayée. Au fond, une frise. Ici, rien n'attaque : on dirait qu'on t'attendait.",
		"gardiens": [], "coffre": null, "lire": [7, 3, "frise_porteurs", "La frise des porteurs de lampe"],
		"colonnes": [[2, 4], [11, 4], [2, 8], [11, 8]], "rochers": []},
]
const TRESORS_SEUIL := {1: "anneau", 3: "bottes"}
## Ce que chaque donjon dit de lui-même : son nom, le premier butin du cœur, les coffres, la chute.
const RECITS := {
	"tal_ashir": {"nom": "les Ruines de Tal-Ashir", "butin": "masque", "coffre": "Le coffre d'un scribe de Tal-Ashir : %s.",
		"boss": "Le Gardien s'effondre, la fissure se tait. +%d pièces", "tombe": "%s retourne au sable.",
		"sortie": "Tu remontes à l'air libre. Le vent du désert efface déjà tes traces."},
	"citernes": {"nom": "les Citernes englouties", "butin": "perle_source", "coffre": "Le coffre d'un fontainier de Néfra : %s.",
		"boss": "La Gardienne s'apaise, l'eau s'éclaircit. +%d pièces", "tombe": "%s retourne au sable.",
		"sortie": "Tu remontes au bord du lac. L'eau, ici, est claire et tiède."},
	"racines": {"nom": "les Racines de l'Aïeul", "butin": "baton_aieul", "coffre": "Une cache de Sylvain, entre deux racines : %s.",
		"boss": "La ronce se fane, la sève redescend. L'Aïeul soupire. +%d pièces", "tombe": "%s retourne à la terre.",
		"sortie": "Tu remontes entre les racines. Là-haut, les feuilles de l'Aïeul bruissent."},
	"mine_est": {"nom": "la mine de l'est", "butin": "marteau_fil", "coffre": "Une caisse de mineur, oubliée : %s.",
		"boss": "Le Fendu s'effondre en éboulis ; la veine du Fil se referme, bleue. +%d pièces", "tombe": "%s se tait dans la roche.",
		"sortie": "Tu remontes au jour. Le vent des pentes sent la neige ; derrière toi, plus rien ne gratte."},
	"voutes": {"nom": "les Voûtes du Fil", "butin": "grimoire_azur", "coffre": "Une niche des bâtisseurs, scellée d'une rune : %s.",
		"boss": "Le Tisserand s'immobilise ; les fils bleus se renouent un à un. +%d pièces", "tombe": "%s se défait en poussière de lumière.",
		"sortie": "Tu remontes entre les arches. Le lac luit au loin ; sous tes pieds, le Fil chante de nouveau juste."},
	"caverne_givre": {"nom": "la Caverne figée", "butin": "hache_hiver", "coffre": "Le paquetage d'un chasseur, pris dans la glace : %s.",
		"boss": "Le Cœur figé se fend ; la fissure se referme sous une glace claire, enfin ordinaire. +%d pièces", "tombe": "%s se brise en éclats de givre.",
		"sortie": "Tu remontes dans les glaces. Le vent souffle, mais c'est un froid d'ici : il passera."},
	"faille_envers": {"nom": "la Faille aux Disparus", "butin": "lame_seuil", "coffre": "Le paquetage d'un éclaireur, laissé au bivouac : %s.",
		"boss": "L'Appeleur se replie dans la fissure, et les voix se taisent d'un coup. +%d pièces", "tombe": "%s se défait en poussière grise.",
		"sortie": "Tu remontes l'échelle. Là-haut, le vent des marches te semble presque doux.",
		"suite": "Contre la paroi, deux éclaireurs s'éveillent, hagards. Le troisième, Aubert, n'est pas là : ses traces descendent plus bas, au-delà du seuil."},
	"seuil": {"nom": "le Seuil", "butin": "broche_aubert", "coffre": "Une cache d'éclaireur, sous une pierre grise : %s.",
		"boss": "L'Appeleur se défait cette fois pour de bon, en poussière de voix. +%d pièces", "tombe": "%s se défait en poussière grise.",
		"sortie": "Tu remontes la rampe des pieux. Au-dessus, les feux du Bastion t'attendent.",
		"suite": "Contre la paroi du fond, Aubert, vivant, amaigri, sa broche d'éclaireur à la main : « Une voix m'a dit d'attendre. Pas celle-là. Une voix plus vieille, plus calme. Elle savait mon nom avant moi. »"},
}
## Teinte de la pierre de chaque donjon (le grès doré de Tal-Ashir, la pierre bleue des citernes).
const PIERRE := {"tal_ashir": [0.085, 0.4, 0.28], "citernes": [0.57, 0.22, 0.12], "racines": [0.075, 0.62, 0.22, 0.62], "mine_est": [0.6, 0.12, 0.04, 0.7], "voutes": [0.6, 0.1, 0.3, 1.15], "caverne_givre": [0.56, 0.3, 0.2, 1.2], "faille_envers": [0.76, 0.18, 0.02, 0.62], "seuil": [0.8, 0.08, 0.04, 0.68]}   # [teinte, saturation, ajout, clarté]


## La frise des porteurs de lampe, gravée au mur du fond : une file qui descend, des lampes bleues.
func _frise(cx: int) -> void:
	var x0 := (cx - 2) * T
	var w := 5 * T
	image.fill_rect(Rect2i(x0 - 4, 24, w + 8, 64), Color("2a2630"))
	image.fill_rect(Rect2i(x0, 28, w, 56), Color("6a6470"))
	image.fill_rect(Rect2i(x0, 28, w, 3), Color("8a8490"))
	for k in 9:
		# Chaque porteur un marche plus bas que le précédent : l'escalier.
		var px := x0 + 10 + k * 16
		var py := 40 + k * 3
		image.fill_rect(Rect2i(px, py + 6, 6, 16), Color("3a3640"))       # le corps
		image.fill_rect(Rect2i(px + 1, py, 4, 5), Color("3a3640"))        # la tête
		image.fill_rect(Rect2i(px + 6, py + 6, 3, 2), Color("3a3640"))    # le bras tendu
		image.fill_rect(Rect2i(px + 8, py + 3, 4, 4), Color("6ab0ff"))    # la lampe, d'un bleu qui brille encore
		image.fill_rect(Rect2i(px + 9, py + 4, 2, 2), Color("d8ecff"))
	image.fill_rect(Rect2i(x0 + w - 18, 46, 12, 32), Color("1e1a22"))     # la porte inachevée
	for k in 6:
		image.fill_rect(Rect2i(x0 + 12 + k * 22, 78, 14, 2), Color("4a4650"))    # l'écriture effacée


static func salles(id: String) -> Array:
	match id:
		"citernes": return CITERNES
		"racines": return RACINES
		"mine_est": return MINE
		"voutes": return VOUTES
		"caverne_givre": return CAVERNE
		"faille_envers": return FAILLE
		"seuil": return SEUIL
	return SALLES


static func tresors(id: String) -> Dictionary:
	match id:
		"citernes": return TRESORS_CITERNES
		"racines": return TRESORS_RACINES
		"mine_est": return TRESORS_MINE
		"voutes": return TRESORS_VOUTES
		"caverne_givre": return TRESORS_CAVERNE
		"faille_envers": return TRESORS_FAILLE
		"seuil": return TRESORS_SEUIL
	return TRESORS

var n := 0
var donjon := "tal_ashir"
var haut := Vector2i(-1, -1)        # la première des deux cases de la porte du fond (-1 : cul-de-sac)
var torches: Array = []             # points des flambeaux, pour leur lueur
var fissure := Vector2.ZERO         # centre de la fissure (salle du cœur)


static func nombre() -> int:
	return SALLES.size()


func construire_salle(num: int, p_origine: Vector2, p_donjon := "tal_ashir") -> void:
	n = num
	donjon = p_donjon
	origine = p_origine
	var def: Dictionary = salles(donjon)[num]
	lw = 14
	lh = 10
	bloque.resize(lw * lh)
	bloque.fill(0)
	for x in lw:
		for y in 3:
			bloque[y * lw + x] = 1
	porte = Vector2i(lw / 2, lh - 1)
	haut = Vector2i(lw / 2 - 1, 2) if num < salles(donjon).size() - 1 else Vector2i(-1, -1)
	var rng := RandomNumberGenerator.new()
	rng.seed = 700 + num
	image = Image.create(lw * T, lh * T + 24, false, Image.FORMAT_RGBA8)
	image.fill(Color("0d0a08"))
	var sol := _gres(_planche("castlefloors"), 1.0)
	var mur := _gres(_planche("dungeon"), 0.95 if def["etage"] == 1 else 0.72)
	# Le dallage : des pavés de grès, une allée de dalles gravées au milieu.
	for y in range(3, lh):
		for x in lw:
			var src := Rect2i(224 if (x * 7 + y * 3) % 5 else 160, 160, T, T)
			if x == lw / 2 or x == lw / 2 - 1:
				src = Rect2i(64, 64, T, T)
			image.blit_rect(sol, src, Vector2i(x * T, y * T))
	# Le mur du fond : trois rangées de briques ; plus sombre au second étage.
	for x in lw:
		var sx := 0 if x == 0 else (64 if x == lw - 1 else 32)
		image.blend_rect(mur, Rect2i(sx, 0, T, 96), Vector2i(x * T, 0))
	# Le sable entré par les brèches : des congères claires, au hasard mais toujours les mêmes.
	for k in 7:
		var c := Vector2(rng.randf_range(0, lw * T), rng.randf_range(3 * T + 8, lh * T - 4))
		_congere(c, rng.randf_range(18, 40), rng.randf_range(8, 16))
	if donjon == "racines":
		_racines(rng)
	elif donjon == "mine_est":
		_galerie(rng)
	elif donjon == "voutes":
		_trame(rng)
	elif donjon == "caverne_givre":
		_givre(rng)
	elif donjon == "faille_envers" or donjon == "seuil":
		_envers(rng, def.get("bivouac", false))
	if def.has("lire"):
		_frise(int(def["lire"][0]))
	# La porte du fond : une arche de grès, noire dedans.
	if haut.x >= 0:
		var px := haut.x * T
		image.fill_rect(Rect2i(px + 6, 22, 52, 74), Color("08060a"))
		for k in 8:
			var a := Color("d9b47a").darkened(0.08 * (k % 2))
			image.fill_rect(Rect2i(px + 2, 20 + k * 9, 5, 8), a)
			image.fill_rect(Rect2i(px + 57, 20 + k * 9, 5, 8), a)
		image.fill_rect(Rect2i(px, 12, 64, 10), Color("c9a064"))
		image.fill_rect(Rect2i(px + 26, 8, 12, 16), Color("e6c48a"))     # la clé de voûte
		image.fill_rect(Rect2i(px + 6, 92, 52, 4), Color("3a2a18"))
	# Les flambeaux, de part et d'autre.
	for tx in ([2, lw - 3] if def["etage"] == 1 else [3, lw - 4]):
		var p := Vector2i(tx * T + 12, 40)
		image.fill_rect(Rect2i(p.x + 2, p.y + 10, 4, 14), Color("4a3220"))
		image.fill_rect(Rect2i(p.x - 2, p.y + 8, 12, 4), Color("2e2016"))
		image.fill_rect(Rect2i(p.x, p.y, 8, 9), Color("ff9a2a"))
		image.fill_rect(Rect2i(p.x + 2, p.y - 4, 4, 8), Color("ffd27a"))
		torches.append(origine + Vector2(p.x + 4, p.y + 2))
	# Les colonnes (une case au sol, le fût monte devant le mur ou dans la salle) et les éboulis.
	var colonne := _gres(_planche("castlewalls"), 1.05)
	for c in def["colonnes"]:
		if c[1] <= 4:
			image.blend_rect(colonne, Rect2i(0, 16, T, 144), Vector2i(c[0] * T, (c[1] + 1) * T - 144))
		else:
			# Au milieu de la salle, les colonnes sont brisées : le fût s'arrête net, en dents.
			var bas := Vector2i(c[0] * T, (c[1] + 1) * T)
			var fut := colonne.get_region(Rect2i(0, 104, T, 56))
			for k in 8:
				fut.fill_rect(Rect2i(k * 4, 0, 4, rng.randi_range(0, 7)), Color(0, 0, 0, 0))
			image.blend_rect(fut, Rect2i(0, 0, T, 56), bas - Vector2i(0, 56))
			image.fill_rect(Rect2i(bas.x + 26, bas.y - 6, 9, 5), Color("c9a064"))
			image.fill_rect(Rect2i(bas.x - 4, bas.y - 4, 6, 4), Color("b8935a"))
		_bloquer(c[0], c[1])
	var roc := _gres(_planche("rock"), 0.9)
	for c in def["rochers"]:
		image.blend_rect(roc, Rect2i((c[0] % 2) * T, 0, T, T), Vector2i(c[0] * T, c[1] * T))
		_bloquer(c[0], c[1])
	if def["coffre"] != null:
		coffre = Vector2i(def["coffre"][0], def["coffre"][1])
		image.blend_rect(_planche("chests"), Rect2i(0, 0, T, T), Vector2i(coffre.x * T, coffre.y * T))
		_bloquer(coffre.x, coffre.y)
	if def.get("boss", false):
		fissure = origine + Vector2(lw / 2 * T, 6 * T + 16)
		_fendre(Vector2(lw / 2 * T, 6 * T + 16), rng)
	# Le seuil : une marche de grès qui remonte vers la lumière.
	image.fill_rect(Rect2i(porte.x * T - 4, lh * T, T + 8, 24), Color("3a2a1c"))
	image.fill_rect(Rect2i(porte.x * T, lh * T, T, 24), Color("e2c58e"))


## La grille de fer qui ferme l'arche tant que les gardiens tiennent.
func grille() -> Image:
	var g := Image.create(52, 74, false, Image.FORMAT_RGBA8)
	for x in range(2, 52, 8):
		g.fill_rect(Rect2i(x, 0, 3, 74), Color("4b4f57"))
		g.fill_rect(Rect2i(x, 0, 1, 74), Color("7d838d"))
	for y in [10, 38, 64]:
		g.fill_rect(Rect2i(0, y, 52, 4), Color("3b3e45"))
	return g


## Le point devant l'arche du fond, où l'on passe à la salle suivante.
func seuil_haut() -> Vector2:
	return origine + Vector2((haut.x + 1) * T, 3 * T + 10)


func grille_px() -> Vector2:
	return origine + Vector2(haut.x * T + 6, 22)


func _bloquer(x: int, y: int) -> void:
	if x >= 0 and y >= 0 and x < lw and y < lh:
		bloque[y * lw + x] = 1


## Les planches LPC, ramenées au grès doré de la cité (les gris deviennent ocre).
func _gres(src: Image, clarte: float) -> Image:
	var img: Image = src.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			var c := img.get_pixel(x, y)
			if c.a == 0.0:
				continue
			var t: Array = PIERRE.get(donjon, PIERRE["tal_ashir"])
			var v := c.v * clarte * 1.15 * (float(t[3]) if t.size() > 3 else 1.0)
			img.set_pixel(x, y, Color.from_hsv(t[0], clampf(c.s * t[1] + t[2], 0.0, 0.62), clampf(v, 0.0, 1.0), c.a))
	return img


func _congere(c: Vector2, rx: float, ry: float) -> void:
	for y in range(int(c.y - ry), int(c.y + ry)):
		for x in range(int(c.x - rx), int(c.x + rx)):
			if x < 0 or y < 3 * T or x >= lw * T or y >= lh * T:
				continue
			var d := pow((x - c.x) / rx, 2) + pow((y - c.y) / ry, 2)
			if d < 1.0:
				var fond := image.get_pixel(x, y)
				if donjon == "caverne_givre":
					# Des plaques de glace au sol, un reflet clair sur le bord haut ; violettes au second étage.
					var gl := Color("a8d0ec") if d < 0.7 else Color("c8e4f6")
					if d > 0.5 and d < 0.75 and y < c.y:
						gl = Color("f0faff")
					if n >= 2 and d < 0.25:
						gl = Color("9a7ad8")
					image.set_pixel(x, y, fond.lerp(gl, 0.8))
					continue
				if donjon == "faille_envers" or donjon == "seuil":
					# Des éclats noirs tombés de la voûte, une arête violette ; plus vifs au second étage.
					var ec := Color("1e1428") if d < 0.6 else Color("3a2a48")
					if absf(x - c.x) < 1.5 and y < c.y:
						ec = Color("b884ff") if n >= 2 else Color("8a5ac8")
					image.set_pixel(x, y, fond.lerp(ec, 0.75))
					continue
				if donjon == "voutes":
					# Des éclats de pierre blanche tombés des voûtes, quelques-uns encore runés.
					var eclat := Color("d8dce8") if d < 0.6 else Color("b8bccc")
					image.set_pixel(x, y, fond.lerp(eclat, 0.6 * (1.0 - d * 0.5)))
					if (x * 11 + y * 5) % 53 == 0:
						image.set_pixel(x, y, Color("8ad0ff"))
					continue
				if donjon == "mine_est":
					# Du minerai répandu : du gravier sombre, et des éclats qui luisent.
					var gravier := Color("3a363c") if d < 0.6 else Color("4a4650")
					image.set_pixel(x, y, fond.lerp(gravier, 0.75 * (1.0 - d * 0.5)))
					if (x * 13 + y * 7) % 47 == 0:
						image.set_pixel(x, y, Color("8a6ae0") if (x + y) % 3 else Color("8ad0ff"))
					continue
				if donjon == "racines":
					# La mousse des galeries, plus claire au cœur.
					var mousse := Color("4e6e34") if d < 0.5 else Color("3a5428")
					image.set_pixel(x, y, fond.lerp(mousse, 0.7 * (1.0 - d * 0.5)))
					continue
				if donjon == "citernes":
					# Des flaques d'eau dormante, un reflet clair sur le bord haut.
					var eau := Color("2a4a66") if d < 0.7 else Color("3c6280")
					if d > 0.55 and d < 0.8 and y < c.y:
						eau = Color("8fc4e0")
					image.set_pixel(x, y, fond.lerp(eau, 0.8))
					continue
				var sable := Color("e8cf98") if d < 0.5 else Color("d8bb80")
				image.set_pixel(x, y, fond.lerp(sable, 0.75 * (1.0 - d * 0.6)))


## Les racines de l'Aïeul : de grosses racines qui descendent du mur et rampent sur le sol,
## l'écorce claire sur le dessus, l'ombre dessous ; quelques-unes suintent la sève noire.
func _racines(rng: RandomNumberGenerator) -> void:
	for k in 6:
		var p := Vector2(rng.randf_range(0, lw * T), rng.randf_range(10, 60))
		var dir := Vector2(rng.randf_range(-0.6, 0.6), 1.0).normalized()
		var e := rng.randf_range(4.0, 7.0)
		var noire := k % 3 == 0
		for pas in 140:
			p += dir * 2.0
			dir = dir.rotated(rng.randf_range(-0.12, 0.12))
			if p.y > 3 * T + 10:
				dir = dir.lerp(Vector2(signf(dir.x + 0.01), 0.25).normalized(), 0.05)
			if p.x < 0 or p.x >= lw * T or p.y >= lh * T - 6:
				break
			var r := int(e)
			image.fill_rect(Rect2i(int(p.x) - r, int(p.y) - r, r * 2, r * 2), Color("2e1e12"))
			image.fill_rect(Rect2i(int(p.x) - r + 1, int(p.y) - r, r * 2 - 2, r), Color("6e4e30"))
			image.fill_rect(Rect2i(int(p.x) - r + 2, int(p.y) - r, r - 1, 1), Color("9a7448"))
			if noire and pas % 9 == 0:
				image.fill_rect(Rect2i(int(p.x) - 1, int(p.y) + r - 1, 2, 3), Color("8a4ad8"))
			e = maxf(2.0, e - 0.03)


## La mine : des étais de bois contre le mur du fond, une voie de rails au milieu de la salle,
## et la veine du Fil, bleue, qui court dans la paroi (fendue de violet à l'étage du bas).
func _galerie(rng: RandomNumberGenerator) -> void:
	for x in range(1, lw, 3):
		var px := x * T + 12
		image.fill_rect(Rect2i(px, 14, 8, 84), Color("2a1a10"))
		image.fill_rect(Rect2i(px + 1, 14, 6, 84), Color("7a5232"))
		image.fill_rect(Rect2i(px + 1, 14, 2, 84), Color("9a7048"))
	image.fill_rect(Rect2i(0, 10, lw * T, 8), Color("2a1a10"))
	image.fill_rect(Rect2i(0, 11, lw * T, 6), Color("6e4a2c"))
	var y := rng.randf_range(40, 70)
	for x in lw * T:
		y = clampf(y + rng.randf_range(-1.2, 1.2), 30.0, 80.0)
		image.fill_rect(Rect2i(x, int(y), 1, 3), Color("4ab0ff"))
		image.set_pixel(x, int(y) + 1, Color("c8f0ff"))
		if n >= 2 and x % 23 < 5:
			image.fill_rect(Rect2i(x, int(y) - 1, 1, 5), Color("8a4ad8"))
	for rx in [lw / 2 * T - 22, lw / 2 * T + 54]:
		image.fill_rect(Rect2i(rx, 3 * T, 4, (lh - 3) * T), Color("6a6a74"))
	for ry in range(3 * T + 6, lh * T, 12):
		image.fill_rect(Rect2i(lw / 2 * T - 26, ry, 86, 4), Color("4a3020"))


## Les Voûtes : des frises de runes bleues sur le mur, et la trame du Fil au sol, en longues lignes
## comme les fils d'un métier ; au second étage, des fils rompus, ourlés de violet.
func _trame(rng: RandomNumberGenerator) -> void:
	for x in range(8, lw * T - 8, 14):
		var y := 30 + (x / 14) % 2 * 4
		image.fill_rect(Rect2i(x, y, 2, 8), Color("6ec8ff"))
		image.fill_rect(Rect2i(x + 2, y + 3, 4, 2), Color("6ec8ff"))
	image.fill_rect(Rect2i(0, 26, lw * T, 2), Color("9adcff"))
	image.fill_rect(Rect2i(0, 44, lw * T, 2), Color("9adcff"))
	for k in 5:
		var y0 := 3 * T + 16 + k * ((lh - 3) * T - 32) / 4
		var rompu := n >= 2 and rng.randf() < 0.6
		var coupe := rng.randf_range(0.3, 0.7) * lw * T
		for x in lw * T:
			if rompu and absf(x - coupe) < 18:
				if absf(x - coupe) > 14:
					image.fill_rect(Rect2i(x, y0 - 1, 1, 4), Color("8a4ad8"))
				continue
			var fond := image.get_pixel(x, y0)
			image.set_pixel(x, y0, fond.lerp(Color("4ab0ff"), 0.8))
			image.set_pixel(x, y0 + 1, fond.lerp(Color("c8f0ff"), 0.6))


## La Caverne figée : du givre sur le mur, des glaçons qui pendent du haut, et dans la glace des
## murs, des silhouettes de bêtes et de chasseurs figés.
func _givre(rng: RandomNumberGenerator) -> void:
	for x in lw * T:
		var h := 4 + int(absf(sin(x * 0.7)) * 3.0)
		for y in range(0, h):
			image.set_pixel(x, y + 8, image.get_pixel(x, y + 8).lerp(Color("e8f6ff"), 0.85))
	for x in range(6, lw * T - 6, 9):
		var l := rng.randi_range(8, 22)
		for y in l:
			var w := maxi(1, 3 - y * 3 / l)
			image.fill_rect(Rect2i(x - w / 2, 14 + y, w, 1), Color("d8f0ff") if y < l - 2 else Color("ffffff"))
	for k in 3:
		var sx := rng.randi_range(1, lw - 2) * T
		var col := Color(0.25, 0.32, 0.45, 0.55)
		image.fill_rect(Rect2i(sx + 8, 40, 14, 10), col.lightened(0.1))
		image.fill_rect(Rect2i(sx + 10, 50, 10, 30), col)
		image.fill_rect(Rect2i(sx + 4, 52, 4, 20), col)
		image.fill_rect(Rect2i(sx + 22, 46, 3, 30), col)   # la lance levée


## La Faille : des veines violettes dans la roche du fond ; au bivouac, les couvertures et le feu froid.
func _envers(rng: RandomNumberGenerator, bivouac: bool) -> void:
	for k in 5:
		var p := Vector2(rng.randf_range(10, lw * T - 10), rng.randf_range(14, 30))
		for i in 14:
			var q := p + Vector2(rng.randf_range(-6, 6), rng.randf_range(3, 7))
			for t in 6:
				var m := p.lerp(q, t / 6.0)
				if m.x >= 0 and m.x < lw * T and m.y < 3 * T:
					image.set_pixel(int(m.x), int(m.y), Color("a070f0"))
					if int(m.x) + 1 < lw * T:
						image.set_pixel(int(m.x) + 1, int(m.y), Color("4a2a78"))
			p = q
			if p.y > 3 * T - 4:
				break
	if not bivouac:
		return
	# Trois couvertures roulées, un cercle de pierres noircies, des cartes clouées au mur.
	for k in 3:
		var c := Vector2i((4 + k * 3) * T + 6, 4 * T + 10 + (k % 2) * 6)
		image.fill_rect(Rect2i(c.x, c.y, 22, 9), [Color("6a5a44"), Color("5a6a58"), Color("7a4a3a")][k])
		image.fill_rect(Rect2i(c.x, c.y, 22, 2), Color(1, 1, 1, 0.18))
		image.fill_rect(Rect2i(c.x + 4, c.y, 2, 9), Color("3a2a1c"))
	var f := Vector2i(7 * T, 7 * T)
	for k in 8:
		var a := k * TAU / 8.0
		image.fill_rect(Rect2i(f.x + int(cos(a) * 11) - 2, f.y + int(sin(a) * 6) - 2, 5, 4), Color("4a4448"))
	image.fill_rect(Rect2i(f.x - 6, f.y - 2, 12, 4), Color("1a1414"))
	image.fill_rect(Rect2i(f.x - 4, f.y - 1, 3, 2), Color("5a3a2a"))
	for k in 2:
		var cx := (2 + k * 8) * T + 4
		image.fill_rect(Rect2i(cx, 34, 20, 16), Color("d8c8a0"))
		image.fill_rect(Rect2i(cx + 3, 38, 12, 1), Color("8a6a4a"))
		image.fill_rect(Rect2i(cx + 3, 42, 9, 1), Color("8a6a4a"))
		image.fill_rect(Rect2i(cx + 9, 35, 2, 2), Color("5a4a3a"))


## La fissure de la Brèche : une fente sombre, ourlée de violet.
func _fendre(c: Vector2, rng: RandomNumberGenerator) -> void:
	var points: Array = [c + Vector2(-90, -6)]
	while points[-1].x < c.x + 90:
		var q: Vector2 = points[-1] + Vector2(rng.randf_range(6, 12), rng.randf_range(-5, 5))
		q.y = clampf(q.y, c.y - 16, c.y + 16)
		points.append(q)
	# Deux passes : le halo violet d'abord, la fente noire par-dessus (sinon le halo la recouvre).
	for passe in 2:
		for i in points.size() - 1:
			var p: Vector2 = points[i]
			var q: Vector2 = points[i + 1]
			var pas := int(p.distance_to(q))
			for k in pas:
				var m := p.lerp(q, float(k) / pas)
				var e := maxi(0, 2 - int(absf(m.x - c.x) / 36.0))
				if passe == 0:
					image.fill_rect(Rect2i(int(m.x) - 1, int(m.y) - e - 2, 3, e * 2 + 5), Color("8a4ad8"))
				else:
					image.fill_rect(Rect2i(int(m.x), int(m.y) - e, 1, e * 2 + 1), Color("12061c"))
					if e > 0:
						image.set_pixel(int(m.x), int(m.y), Color("d8a8ff"))
