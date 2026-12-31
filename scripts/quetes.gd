extends RefCounted
## Les quêtes de La Hurlante et de Sablerive : ce que le journal (touche J) affiche selon l'état des quêtes.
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
	# Sablerive
	{"id": "eau", "titre": "L'eau d'abord", "qui": "Rahim", "region": "sablerive", "lieu": "puits",
		"but": "Boire au puits, au milieu du souk.", "compte": "puits_bu", "sur": 1},
	{"id": "epices", "titre": "Les épices de Nadia", "qui": "Saïna", "region": "sablerive", "vers": "Nadia",
		"but": "Porter le paquet d'épices à Nadia, à la palmeraie.", "compte": "epices_livrees", "sur": 1},
	{"id": "palmes", "titre": "Les palmes d'aube", "qui": "Nadia", "region": "sablerive",
		"but": "Cueillir 4 palmes d'aube au cœur de la palmeraie.", "compte": "palmes_ramassees", "sur": 4},
	{"id": "argile", "titre": "L'argile de l'oued", "qui": "Oumar", "region": "sablerive",
		"but": "Rapporter 6 mottes d'argile de l'oued à sec, au sud.", "compte": "argile_ramassee", "sur": 6},
	{"id": "racines", "titre": "Les racines-de-mirage", "qui": "Ilyas", "region": "sablerive",
		"but": "Trouver 3 racines-de-mirage sous le sable des dunes, au nord.", "compte": "racines_ramassees", "sur": 3},
	{"id": "cueillette", "titre": "Premières cueillettes", "qui": "Nadia", "region": "sablerive", "noeud": "herbo",
		"but": "Cueillir 5 plantes avec la serpe (fleur de sel sur la grève, armoise dans les dunes).", "compte": "plantes_cueillies", "sur": 5},
	{"id": "forge", "titre": "La forge de Kadir", "qui": "Oumar", "region": "sablerive",
		"but": "Rapporter à Oumar 4 fers des Dents Rouges et 3 branches de lande de La Hurlante. Pour piocher, Dagna t'apprend, au pied des Dents Rouges, à l'ouest.", "compte": "sac_fer", "sur": 4, "aussi": [["sac_branche", 3, "branches"]], "nom_compte": "fers"},
	{"id": "fioles", "titre": "Des fioles pour Ilyas", "qui": "Ilyas", "region": "sablerive",
		"but": "Souffler 3 fioles à la forge (obsidienne du volcan et fleur de sel).", "compte": "sac_fiole", "sur": 3},
	{"id": "filons", "titre": "Premiers filons", "qui": "Dagna", "region": "sablerive", "noeud": "minage",
		"but": "Piocher 3 filons (fer au pied des Dents Rouges, cuivre dans l'oued).", "compte": "filons_pioches", "sur": 3},
	{"id": "ruines", "titre": "Les Ruines de Tal-Ashir", "qui": "Dagna", "region": "sablerive", "cap": "tal_ashir",
		"but": "Descendre à Tal-Ashir, au bout de la piste des dunes, et faire taire le Gardien ensablé.", "compte": "tal_ashir_boss", "sur": 1},
	{"id": "source", "titre": "La source du fond du monde", "qui": "Leïla", "region": "nefra", "cap": "citernes",
		"but": "Descendre l'escalier des fontainiers, sur la rive est du lac, et apaiser ce qui trouble la source.", "compte": "citernes_boss", "sur": 1},
	{"id": "sceau", "titre": "Le Sceau des Marcheurs", "qui": "Zahir", "region": "sablerive", "cap": "arene",
		"but": "Vaincre Samira et Tarek, puis Zahir, dans l'Arène des Mirages (à l'ouest du souk).", "compte": "arenes_gagnees", "sur": 3},
	{"id": "cristaux", "titre": "Le sel des cuvettes", "qui": "Baraka", "region": "nefra",
		"but": "Ramasser 5 cristaux de sel dans les cuvettes de terre dure du Grand Erg.", "compte": "sel_ramasse", "sur": 5},
	{"id": "gourde", "titre": "La gourde de Nour", "qui": "Nour", "region": "nefra", "vers": "Leïla",
		"but": "Porter la gourde de Nour à Leïla, au bord du lac.", "compte": "gourde_livree", "sur": 1},
	{"id": "rocs", "titre": "Les Rocs sur la carte", "qui": "Yasmina", "region": "nefra", "lieu": "rocs",
		"but": "Aller jusqu'aux Rocs du Khamsin, au nord-est, pour que Yasmina les dessine.", "compte": "rocs_vus", "sur": 1},
	{"id": "parias", "titre": "Les dragons parias", "qui": "Nour", "region": "nefra", "cap": "rocs",
		"but": "Guetter l'ombre de Khamsin aux Rocs du Khamsin, puis la raconter à Nour.", "compte": "khamsin_vu", "sur": 1},
	{"id": "ecailles", "titre": "Les écailles du paria", "qui": "Nour", "region": "nefra", "cap": "rocs",
		"but": "Ramasser 4 écailles de Khamsin autour de son nid, aux Rocs du Khamsin.", "compte": "ecailles_ramassees", "sur": 4},
	{"id": "chasse", "titre": "La fin de la Grande Chasse", "qui": "Elkan", "region": "nefra", "cap": "porte_orvent",
		"but": "Vaincre 3 Sans-Trace, les bêtes de la Brèche qui rôdent dans le Grand Erg, puis revenir voir Elkan à la Porte d'Orvent.", "compte": "vaincu_sans_trace", "sur": 3},
	{"id": "traque", "titre": "La traque des herbes", "qui": "Korrun", "region": "orvent",
		"but": "Vaincre 4 Rôdeurs des herbes, tapis dans les hautes herbes d'Orvent (regarde où l'herbe se couche).", "compte": "vaincu_rodeur_herbes", "sur": 4},
	{"id": "sauge", "titre": "La sauge-du-vent", "qui": "Ysmé", "region": "orvent", "cap": "collines",
		"but": "Cueillir 3 brins de sauge-du-vent sur les collines du Vent, au nord-ouest, pour Ysmé.", "compte": "sac_sauge", "sur": 3},
	{"id": "vents", "titre": "La Course des Vents", "qui": "Aëla", "region": "orvent", "cap": "foyer",
		"but": "Battre Borag, puis Korrun, puis Aëla à la Course des Vents, au camp du clan.", "compte": "courses_gagnees", "sur": 3},
	{"id": "lisiere", "titre": "La parole de la Sylve", "qui": "Faëlis", "region": "orvent", "vers": "Aëla",
		"but": "Porter la feuille scellée de Faëlis à Aëla, au camp, puis rapporter sa réponse sous l'arche de la lisière.", "compte": "feuille_livree", "sur": 1},
	{"id": "lunaire", "titre": "La lunaire des clairières", "qui": "Talwë", "region": "elenwe", "cap": "clairiere",
		"but": "Cueillir 3 lunaires dans les clairières de la Sylve, là où la lumière tombe entre les cimes, pour Talwë.", "compte": "sac_lunaire", "sur": 3},
	{"id": "lanternes", "titre": "Les lanternes d'Elenwë", "qui": "Orrin", "region": "elenwe",
		"but": "Rapporter 4 fougères d'argent, cueillies dans le sous-bois, à Orrin, le gardien des lanternes.", "compte": "sac_fougere_argent", "sur": 4},
	{"id": "maitrise", "titre": "L'épreuve de la veilleuse", "qui": "Talwë", "region": "elenwe",
		"but": "Cueillir 3 veilleuses, qui ne poussent que dans la mousse au bord des ruisseaux, sans en blesser une, et les montrer à Talwë.", "compte": "sac_veilleuse", "sur": 3},
	{"id": "aieul", "titre": "Les racines de l'Aïeul", "qui": "Saule", "region": "elenwe", "cap": "vieil_arbre",
		"but": "Descendre entre les racines de l'Aïeul, au nord de la Sylve, et trouver ce qui ronge sa sève.", "compte": "racines_boss", "sur": 1},
	{"id": "col", "titre": "Le col de Khazdur", "qui": "Grimma", "region": "orvent", "cap": "col",
		"but": "Vaincre 3 Pierrebises, qui descendent des monts et bloquent la piste des collines du Vent, puis revenir voir Grimma au col.", "compte": "vaincu_pierrebise", "sur": 3},
	{"id": "filon", "titre": "L'argent des pentes", "qui": "Brann", "region": "khazdur", "cap": "mine_ouest",
		"but": "Piocher 4 éclats d'argent-de-roche au pied des éperons, sur les pentes de Khazdur, pour Brann.", "compte": "sac_argent_roche", "sur": 4},
	{"id": "maitrise_mine", "titre": "L'épreuve du givre", "qui": "Brann", "region": "khazdur",
		"but": "Piocher 3 pierres de givre, au pied des rochers des neiges, au nord, et les montrer à Brann sans en fendre une.", "compte": "sac_pierre_givre", "sur": 3},
	{"id": "enclume", "titre": "Le feu de Hilde", "qui": "Hilde", "region": "khazdur",
		"but": "Forger 2 lingots d'argent-de-roche (à la forge de Kadir, ou chez Hilde) et les porter à Hilde, la forgeronne de Khazdur.", "compte": "sac_lingot_argent", "sur": 2},
	{"id": "epreuve_enclume", "titre": "L'Épreuve de l'Enclume", "qui": "Haldora", "region": "khazdur", "cap": "village",
		"but": "Battre Torvi, puis Ulrike, puis Haldora à l'Épreuve de l'Enclume, sur la place de Khazdur.", "compte": "enclumes_gagnees", "sur": 3},
	{"id": "mine_est", "titre": "Ce qui gratte dans la mine", "qui": "Brann", "region": "khazdur", "cap": "mine_est",
		"but": "Descendre dans la mine de l'est, fermée depuis qu'on y entend gratter, et trouver ce qui ronge ses étais.", "compte": "mine_est_boss", "sur": 1},
	{"id": "borne", "titre": "La borne des crêtes", "qui": "Oriane", "region": "khazdur", "cap": "borne",
		"but": "Rapporter 3 éclats d'arcanium (des Dents Rouges de Sablerive ou des Rocs du Khamsin) à Oriane, pour rallumer la borne des crêtes, à l'est des Monts.", "compte": "sac_arcanium", "sur": 3},
	{"id": "runes", "titre": "Les éclats du Fil", "qui": "Cassien", "region": "azurea", "cap": "ruines",
		"but": "Ramasser 3 éclats du Fil au pied des arches, dans les ruines au sud d'Azuréa, et les porter à Cassien, à la Tour d'Azur.", "compte": "sac_eclat_fil", "sur": 3},
	{"id": "jardins", "titre": "Les fleurs d'azur", "qui": "Pell", "region": "azurea", "cap": "jardins",
		"but": "Cueillir 4 fleurs d'azur dans les jardins suspendus, au nord de la cité, pour Pell.", "compte": "sac_fleur_azur", "sur": 4},
	{"id": "voutes", "titre": "Le métier brisé", "qui": "Aubin", "region": "azurea", "cap": "voutes",
		"but": "Descendre dans les Voûtes du Fil, sous la grande arche des ruines, et trouver ce qui défait le Fil.", "compte": "voutes_boss", "sur": 1},
	{"id": "epreuve_fil", "titre": "L'Épreuve du Fil", "qui": "Corisande", "region": "azurea", "cap": "village",
		"but": "Battre Thibaut, puis Solène, puis Corisande à l'Épreuve du Fil, sur la place d'Azuréa.", "compte": "fils_gagnes", "sur": 3},
	{"id": "conclave", "titre": "Le Conclave des Gardiens", "qui": "Ansel", "region": "azurea",
		"but": "Réunir les sceaux de six peuples pour que s'ouvre la porte du Conclave, au cœur de l'Illgarde.", "compte": "sceaux", "sur": 6},
	{"id": "chasse", "titre": "Le grand gibier", "qui": "Astrid", "region": "nordhal", "cap": "taiga",
		"but": "Vaincre 3 Cornebises dans la taïga, autour du village, pour la chasse d'Astrid.", "compte": "vaincu_cornebise", "sur": 3},
	{"id": "lichen", "titre": "Le lichen de la toundra", "qui": "Ylva", "region": "nordhal",
		"but": "Cueillir 4 lichens de givre dans les touffes d'herbe gelée de la toundra, au sud, pour Ylva.", "compte": "sac_lichen_givre", "sur": 4},
	{"id": "feux_veille", "titre": "Les feux de veille", "qui": "Halvard", "region": "nordhal",
		"but": "Rallumer les trois feux de veille : dans la taïga, au bord du lac gelé et sur les glaces. Le froid mord : passe d'un feu à l'autre.", "compte": "feux_allumes", "sur": 3},
	{"id": "epreuve_nord", "titre": "L'Épreuve du Guet du Nord", "qui": "Hrolf", "region": "nordhal", "cap": "feu",
		"but": "Battre Halvard, puis Brynja, puis le jarl Hrolf à l'Épreuve du Guet du Nord, autour du grand feu.", "compte": "nords_gagnes", "sur": 3},
	{"id": "repentir", "titre": "Le repentir", "qui": "Frère Aldric", "region": "hurlante",
		"but": "Vaincre 5 bêtes défaites dans les marches de la Brèche, puis rapporter 3 éclats de l'Envers à Frère Aldric, qui les scellera.", "compte": "repentir_vaincues", "sur": 5},
	{"id": "ligue", "titre": "La Ligue du Conclave", "qui": "Hesper", "region": "conclave", "cap": "dais",
		"but": "Battre à la suite Sarkan, Iselde, Brom, Vaëlle, puis Hesper, la Doyenne. Entre deux, pas de feu du dais : tes potions seulement, puis reparle à Hesper.", "compte": "gardiens_gagnes", "sur": 5},
	{"id": "epreuve_houle", "titre": "L'Épreuve de la Houle", "qui": "Nolwenn", "region": "septmers", "cap": "capitainerie",
		"but": "Battre Gwenn, puis Morgane, puis Nolwenn, la Mère de la Houle, à l'Épreuve de la Houle.", "compte": "houles_gagnees", "sur": 3},
	{"id": "mailles", "titre": "Les mailles d'Annaig", "qui": "Annaig", "region": "septmers", "cap": "greves",
		"but": "Vaincre 3 Pincegrèves sur les grèves, au sud de Varech, pour que les filets d'Annaig tiennent.", "compte": "vaincu_pincegreve", "sur": 3},
	{"id": "algues", "titre": "La cueillette des grèves", "qui": "Loïc", "region": "septmers", "cap": "greves",
		"but": "Cueillir 4 algues des grèves sur le sable, au sud de Varech, pour Loïc.", "compte": "sac_algue_greve", "sur": 4},
	{"id": "caverne", "titre": "Le cœur de l'hiver", "qui": "Hrolf", "region": "nordhal", "cap": "caverne",
		"but": "Descendre dans la Caverne figée, au nord-est des glaces, et y affronter le froid de la Brèche qui s'éveille.", "compte": "caverne_givre_boss", "sur": 1},
	{"id": "conseil", "titre": "Le récit de la Faille", "qui": "Hesper", "region": "conclave", "cap": "dais",
		"but": "Porter au Conclave le récit de la Faille : Hesper et les Gardiens attendent au dais.", "compte": "conseil_tenu", "sur": 1},
	{"id": "vers_marches", "titre": "Les marches de la Brèche", "qui": "Ansel", "region": "conclave",
		"but": "Ovox l'a dit devant le feu : la Brèche s'élargit, au nord-est. Au Conclave, demande à Ansel, à la porte, de te mener aux marches ; Lucan t'attendra à l'entrée.", "compte": "marches_atteintes", "sur": 1},
	{"id": "bastion", "titre": "Le Bastion des Marches", "qui": "Merrick", "region": "marches", "cap": "camp",
		"but": "Rapporter à Merrick 8 branches de vrai bois (pas les troncs gris d'ici) et 4 fers, pour fermer la palissade.", "compte": "sac_branche", "sur": 8, "aussi": [["sac_fer", 4, "fers"]], "nom_compte": "branches"},
	{"id": "message_yselle", "titre": "Le message d'Yselle", "qui": "", "region": "sablerive", "cap": "capitainerie",
		"but": "Porter le message d'Yselle, la relayeuse d'Orvent, à Rahim, le maître du port, à la capitainerie de Sablerive.", "compte": "message_remis", "sur": 1},
	{"id": "tapis", "titre": "Le tapis de Zineb", "qui": "Zineb", "region": "sablerive",
		"but": "Rapporter à Zineb deux toisons de chameau (tondues sur Pistache et Datte, avec la permission de Fadil) et un pain d'indigo de Néfra (Fadil en vend, Baraka aussi).",
		"compte": "sac_laine", "sur": 2, "aussi": [["sac_indigo", 1, "indigo"]], "nom_compte": "toisons"},
	{"id": "fleurs_lune", "titre": "Les fleurs-lucioles", "qui": "Nadia", "region": "sablerive",
		"but": "La nuit, dans la palmeraie de Sablerive, cueillir le pollen de trois fleurs-lucioles ouvertes, puis le rapporter à Nadia.",
		"compte": "pollen_cueilli", "sur": 3, "nom_compte": "fleurs"},
	{"id": "lanterne", "titre": "La lanterne du quai", "qui": "Rahim", "region": "sablerive", "cap": "capitainerie",
		"but": "Rapporter à Rahim de quoi rallumer la lanterne du bout du quai : l'huile de graine des dunes de Nadia, à la palmeraie, et une mèche tressée par Zineb, la tisserande du souk.",
		"compte": "lanterne_pieces", "sur": 2, "nom_compte": "pièces"},
	{"id": "jarres", "titre": "Les jarres de Mansour", "qui": "Mansour", "region": "sablerive",
		"but": "La tempête a semé trois jarres d'épices scellées : dans les dunes du nord-est, au pied des Dents Rouges et dans la steppe du sud. Les retrouver, puis revoir Mansour au souk.", "compte": "jarres_trouvees", "sur": 3, "nom_compte": "jarres"},
	{"id": "malle_perdue", "titre": "La malle de la caravane perdue", "qui": "Nassim", "region": "sablerive",
		"but": "Au bout des dunes du nord-est, là où trois crêtes se touchent, une malle cerclée de cuivre brille sous les étoiles. La chercher de nuit seulement, puis dire à Nassim comment finit son conte.", "compte": "malle_trouvee", "sur": 1, "nom_compte": "malle"},
	{"id": "etoiles", "titre": "Les étoiles de Soraya", "qui": "Soraya", "region": "sablerive",
		"but": "Par nuit claire, loin des rues pavées, guetter une étoile filante qui touche le sol et ramasser son éclat avant que l'aube ne l'éteigne. Le montrer à Soraya, à la capitainerie.", "compte": "eclats_etoile", "sur": 1, "nom_compte": "éclat"},
	{"id": "lunette", "titre": "La lunette de Soraya", "qui": "Soraya", "region": "sablerive",
		"but": "Une nuit, demander à Soraya, à la capitainerie, de regarder la mer à la lunette.", "compte": "lunette_vue", "sur": 1, "nom_compte": "regard"},
	{"id": "graines_loig", "titre": "Les graines de Loïg", "qui": "Loïg", "region": "elenwe",
		"but": "Planter les graines des Exilés au pied de l'Aïeul, dans la Sylve d'Elenwë (Saule, le veilleur, aidera), et écouter en chemin ceux qui se souviennent des Exilés : à Sablerive, chez les Vents d'Orvent, sous la Sylve. Puis le raconter à Loïg, la nuit, au quai d'Ambiosse.",
		"compte": "graines_plantees", "sur": 1, "nom_compte": "graines", "aussi": [["souvenirs_exil", 3, "souvenirs"]]},
	{"id": "lanternes_loig", "titre": "Les lanternes jumelles", "qui": "Loïg", "region": "hurlante",
		"but": "Allumer les trois lanternes jumelles de Loïg là où les Exilés sont passés : au bout du quai de Sablerive, sur la grève de la Houle, près de la borne des bergers d'Orvent. Puis le dire à Loïg, la nuit, au quai d'Ambiosse.",
		"compte": "lanternes_allumees", "sur": 3, "nom_compte": "lanternes"},
	{"id": "chanson_monts", "titre": "La chanson des Monts", "qui": "Annaig", "region": "hurlante",
		"but": "Retrouver les trois couplets perdus de la chanson des Monts auprès des anciens d'Ambiosse : Maëlle, frère Aldric, et Loïg, la nuit au quai. Puis revenir voir Annaig, devant la halle.",
		"compte": "couplets_monts", "sur": 3, "nom_compte": "couplets"},
	{"id": "lettres_annaig", "titre": "Les lettres d'Annaig", "qui": "Annaig", "region": "septmers",
		"but": "Porter les lettres entre Annaig, aux filets de Varech, et Maëlle, devant la halle d'Ambiosse : trois lettres, dans un sens puis dans l'autre.",
		"compte": "lettres_portees", "sur": 3, "nom_compte": "lettres"},
	{"id": "chant_dunes", "titre": "Le chant des dunes", "qui": "Anwar", "region": "sablerive",
		"but": "Par grand vent, monter sur les trois crêtes des dunes du nord où les caravaniers ont planté un roseau, et s'y tenir immobile pour écouter le sable.", "compte": "cretes_ecoutees", "sur": 3, "nom_compte": "crêtes"},
	{"id": "empreintes", "titre": "Les empreintes de Khamsin", "qui": "", "region": "sablerive",
		"but": "Suivre les empreintes géantes dans les dunes, au nord de Sablerive : le dragon a laissé quelque chose au bout.", "compte": "empreintes_suivies", "sur": 4},
	{"id": "coquilles", "titre": "La mer dans le fer", "qui": "Dagna", "region": "sablerive",
		"but": "Piocher le fer des Dents Rouges : il y dort parfois un coquillage fossile. En rapporter cinq à Dagna.", "compte": "coquillages", "sur": 5},
	{"id": "commis", "titre": "Le commis du ranch", "qui": "Ewen", "region": "hurlante",
		"but": "Rapporter à Ewen 6 branches de lande pour un bât, et 3 mousses lumineuses pour retrouver sa route la nuit.",
		"compte": "sac_branche", "sur": 6, "aussi": [["sac_mousse", 3, "mousses"]], "nom_compte": "branches"},
	{"id": "puits_sec", "titre": "Le puits des Dents Rouges", "qui": "Hamid", "region": "sablerive", "cap": "puits_sec",
		"but": "Dégager les trois éboulis autour du vieux puits des mineurs, au sud des Dents Rouges, puis voir ce qui l'a tari.",
		"compte": "pierres_degagees", "sur": 3, "nom_compte": "éboulis", "aussi": [["puits_bete", 1, "le fond"]]},
	{"id": "bornes", "titre": "Les bornes de Tilda", "qui": "Tilda", "region": "marches", "cap": "borne1",
		"but": "Relever les trois bornes anciennes au nord-est des marches, là où le monde perd ses couleurs, pour la carte de Tilda.", "compte": "bornes_relevees", "sur": 3},
	{"id": "seuil", "titre": "Sous le seuil", "qui": "Merrick", "region": "marches", "cap": "seuil",
		"but": "Descendre au Seuil, derrière la porte du Bastion, et ramener Aubert, le troisième éclaireur.", "compte": "seuil_boss", "sur": 1},
	{"id": "faille", "titre": "Les disparus de la Faille", "qui": "Garance", "region": "marches", "cap": "faille",
		"but": "Descendre l'échelle des éclaireurs dans la Faille aux Disparus, au nord des marches, et trouver ce qui les a pris.", "compte": "faille_envers_boss", "sur": 1},
	{"id": "maitrise_alchimie", "titre": "L'épreuve de l'encre", "qui": "Mirelle", "region": "azurea",
		"but": "Fabriquer 2 encres runiques de ta main (fleur d'azur, éclat du Fil, une fiole) et les montrer à Mirelle.", "compte": "sac_encre_runique", "sur": 2},
	{"id": "chameau", "titre": "Un chameau pour la route", "qui": "Hamid", "region": "nefra",
		"but": "Rapporter à Hamid 3 palmes d'aube de la palmeraie de Sablerive (et 80 pièces pour Dune).", "compte": "sac_palme", "sur": 3},
	{"id": "fer_nain", "titre": "Du fer pour Khazdur", "qui": "Orvald", "region": "nefra",
		"but": "Rapporter 2 lingots de fer (forgés chez Kadir, à Sablerive) à Orvald, au caravansérail.", "compte": "sac_lingot_fer", "sur": 2},
]

## Objets à ramasser : [compteur, nom affiché, zone, sol, nombre posé, couleur de la lueur, icône]
const OBJETS := [
	["bois_ramasse", "Branche de lande", "OUEST", "LANDE", 7, Color("e8c27a"), "branche"],
	["mousses_ramassees", "Mousse lumineuse", "SUD", "JUNGLE", 9, Color("8dffb0"), "mousse"],
	["palmes_ramassees", "Palme d'aube", "PALMERAIE", "JUNGLE", 7, Color("ffb38a"), "palme"],
	["racines_ramassees", "Racine-de-mirage", "DUNES", "SABLE", 8, Color("ffd24a"), "racine"],
	["argile_ramassee", "Argile de l'oued", "OUED", "TERRE_ARIDE", 12, Color("e0806a"), "argile"],
	["sel_ramasse", "Cristal de sel", "GRAND_ERG", "TERRE_ARIDE", 10, Color("f4f4ff"), "sel"],
	["ecailles_ramassees", "Écaille de Khamsin", "ROCS_KHAMSIN", "TERRE_ARIDE", 8, Color("6ad0d8"), "ecaille"],
]


## Qui donne chaque quête, lu dans les dialogues : la quête est donnée là où un dialogue écrit
## « set <quête> = 1 ». On retient aussi le graphe des nœuds (qui mène où, sous quelle condition), pour
## ne montrer le « ! » que si ce nœud est atteignable depuis « debut » avec l'état du moment.
## {pnj: {"donne": [[quête, nœud], …], "vers": {nœud: [[nœud source, condition ou null], …]}}}
static var _donneurs := {}


static func donneurs() -> Dictionary:
	if not _donneurs.is_empty():
		return _donneurs
	var ids := {}
	for q in QUETES:
		ids[q["id"]] = true
	var re_si := RegEx.create_from_string("^\\[si (\\w+) (==|!=|>=|<=|>|<) (-?\\d+)\\]")
	var re_set := RegEx.create_from_string("^set (\\w+) = 1$")
	var re_bool := RegEx.create_from_string("^\\[si (!?)(\\w+)\\]")    # [si clé] (non nulle), [si !clé] (nulle)
	for f in DirAccess.get_files_at("res://dialogues"):
		if not f.ends_with(".dialogue"):
			continue
		var pnj := f.get_basename()
		var noeud := ""
		var gardes := []          # les détours « [si …] => ailleurs » vus avant, dans ce nœud : le « set » n'a lieu que s'ils sont faux
		var donne := []           # [quête, nœud, gardes]
		var vers := {}            # nœud -> [condition ou null, …]
		for ligne in FileAccess.get_file_as_string("res://dialogues/" + f).split("\n"):
			ligne = ligne.strip_edges()
			if ligne.begins_with("~ "):
				noeud = ligne.substr(2).strip_edges()
				gardes = []
				continue
			var m := re_set.search(ligne)
			# « trop tôt » : le dialogue note la quête, mais la personne n'a encore rien à confier (pas de « ! »).
			if m and ids.has(m.get_string(1)) and not noeud.begins_with("trop_tot"):
				donne.append([m.get_string(1), noeud, gardes.duplicate()])
			var i := ligne.find("=> ")
			if i >= 0:
				var cible := ligne.substr(i + 3).strip_edges()
				var c := re_si.search(ligne)
				var cond = [c.get_string(1), c.get_string(2), int(c.get_string(3))] if c else null
				var b := re_bool.search(ligne) if c == null else null
				if b:
					cond = [b.get_string(2), "==" if b.get_string(1) == "!" else "!=", 0]
				if not vers.has(cible):
					vers[cible] = []
				vers[cible].append([noeud, cond])
				if cond != null and ligne.find("] - ") < 0:
					gardes.append(cond)    # un détour (pas un choix de réponse) : s'il est pris, le « set » plus bas n'a pas lieu
		if not donne.is_empty():
			_donneurs[pnj] = {"donne": donne, "vers": vers}
	return _donneurs


## Un nœud est atteignable s'il est « debut », ou si un nœud atteignable y mène sous une condition vraie.
static func _atteint(noeud: String, vers: Dictionary, etat: Dictionary, vus: Dictionary) -> bool:
	if noeud == "debut":
		return true
	if vus.has(noeud):
		return false
	vus[noeud] = true
	for r in vers.get(noeud, []):
		if (r[1] == null or _vrai(r[1], etat)) and _atteint(r[0], vers, etat, vus):
			return true
	return false


static func _vrai(c: Array, etat: Dictionary) -> bool:
	var v := int(etat.get(c[0], 0))
	match c[1]:
		"==": return v == c[2]
		"!=": return v != c[2]
		">=": return v >= c[2]
		"<=": return v <= c[2]
		">": return v > c[2]
		"<": return v < c[2]
	return false


## Une quête à plusieurs compteurs (« aussi » : [clé, combien, nom]) n'est finie que lorsque tous sont atteints.
static func finie(q: Dictionary, etat: Dictionary) -> bool:
	if int(etat.get(q["compte"], 0)) < int(q["sur"]):
		return false
	for a in q.get("aussi", []):
		if int(etat.get(a[0], 0)) < int(a[1]):
			return false
	return true


## « (2/4) », ou « (fers 2/4 · branches 5/3) » quand la quête compte plusieurs choses.
static func progres(q: Dictionary, etat: Dictionary) -> String:
	var n := mini(int(etat.get(q["compte"], 0)), int(q["sur"]))
	if not q.has("aussi"):
		return "(%d/%d)" % [n, q["sur"]]
	var morceaux: Array = ["%s %d/%d" % [q.get("nom_compte", ""), n, q["sur"]]]
	for a in q["aussi"]:
		morceaux.append("%s %d/%d" % [a[2], mini(int(etat.get(a[0], 0)), int(a[1])), a[1]])
	return "(%s)" % " · ".join(morceaux)


## Le signe au-dessus d'un habitant : « ? » s'il attend une quête finie, « ! » s'il en offre une, sinon "".
## Les lettres d'Annaig : qui attend la lettre en main (1 et 3 : celles d'Annaig ; 2 : celle de Maëlle).
const LETTRES_POUR := {1: "Maëlle", 2: "Annaig", 3: "Maëlle"}


## Vers qui mène le suivi d'une quête en cours : son « vers », ou le destinataire de la lettre en main.
static func vers(q: Dictionary, etat: Dictionary) -> String:
	if q["id"] == "lettres_annaig":
		return LETTRES_POUR.get(int(etat.get("lettre_en_main", 0)), q["qui"])
	return q.get("vers", "")


static func signe(pnj_id: String, nom: String, etat: Dictionary) -> String:
	if int(etat.get("lettres_annaig", 0)) == 1 and LETTRES_POUR.get(int(etat.get("lettre_en_main", 0)), "") == nom:
		return "?"    # une lettre attend son destinataire
	for q in QUETES:
		if q["qui"] == nom and int(etat.get(q["id"], 0)) == 1 and finie(q, etat):
			return "?"
	var g: Dictionary = donneurs().get(pnj_id, {})
	for d in g.get("donne", []):
		if int(etat.get(d[0], 0)) == 0 and _atteint(d[1], g["vers"], etat, {}) \
				and not d[2].any(func(c): return _vrai(c, etat)):    # un détour pris avant le « set » : rien à confier
			return "!"
	return ""


## suivie : l'id de la quête affichée dans le bandeau sous la carte (les autres ont un lien « Suivre »).
## Une constellation par région, reconnue à la lunette la première nuit qu'on y passe dehors.
const CONSTELLATIONS := {
	"hurlante": ["la Lanterne des Exilés", "quatre étoiles en losange, et une cinquième qui vacille au-dessus"],
	"sablerive": ["le Chameau d'argent", "deux bosses d'étoiles et une longue patte qui pointe vers Néfra"],
	"nefra": ["la Source", "un cercle presque fermé, et une étoile bleue au milieu"],
	"orvent": ["le Cerf-volant", "un losange au bout d'une longue traîne d'étoiles pâles"],
	"elenwe": ["l'Aïeul", "un tronc de six étoiles, et des branches qui s'ouvrent vers le haut"],
	"khazdur": ["l'Enclume", "un bloc d'étoiles serrées, et une étincelle rouge qui en jaillit"],
	"azurea": ["le Fuseau", "une ligne fine qui se tord, comme un fil qu'on file"],
	"nordhal": ["la Hache du Nord", "un manche droit et un fer large, toujours au-dessus de l'horizon"],
	"septmers": ["la Voile", "trois étoiles en triangle, et une traînée qui file vers le large"],
	"marches": ["l'Œil fermé", "un arc d'étoiles ternes, sous lequel le ciel semble vide"],
}


static func constellations(etat: Dictionary) -> String:
	var vues: Array = []
	for r in CONSTELLATIONS:
		if int(etat.get("constellation_" + r, 0)) == 1:
			vues.append(CONSTELLATIONS[r][0])
	if vues.is_empty():
		return ""
	return "\n[b]Constellations reconnues[/b] (%d/%d)\n%s\n" % [vues.size(), CONSTELLATIONS.size(), ", ".join(vues)]


## L'onglet « Ciel » : les dix constellations en petits dessins (ternes tant qu'on ne les a pas reconnues),
## le compte des éclats d'étoile et des visions de la Matriarche.
static func page_ciel(etat: Dictionary) -> String:
	var n := 0
	for r in CONSTELLATIONS:
		n += int(etat.get("constellation_" + r, 0))
	var t := "[b][color=#e8c27a]Le ciel d'Héréga[/color][/b]\n"
	t += "Éclats d'étoile ramassés : [b]%d[/b]   ·   Matriarche aperçue : [b]%d[/b] fois   ·   Constellations : [b]%d/%d[/b]\n" % [
		int(etat.get("eclats_etoile", 0)), int(etat.get("matriarche_vue", 0)), n, CONSTELLATIONS.size()]
	if int(etat.get("lunette", 0)) < 1:
		t += "[color=#9a8f78]Sans lunette, le ciel n'est qu'une poussière. Soraya, à la capitainerie de Sablerive, en prête une à qui sait guetter les étoiles.[/color]\n"
	t += "\n[table=2]"
	for r in CONSTELLATIONS:
		var vue := int(etat.get("constellation_" + r, 0)) == 1
		var img := "res://assets/ciel/%s%s.png" % [r, "" if vue else "_inconnue"]
		var nom: String = CONSTELLATIONS[r][0]
		var texte: String = ("[b]%s[/b]\n[color=#c9bfa8]%s.[/color]" % [nom.left(1).to_upper() + nom.substr(1), CONSTELLATIONS[r][1].left(1).to_upper() + CONSTELLATIONS[r][1].substr(1)]) if vue \
			else "[color=#7d745f]Pas encore reconnue. Une nuit dehors, la lunette à l'œil.[/color]"
		t += "[cell][img=120x80]%s[/img][/cell][cell]%s\n[/cell]" % [img, texte]
	return t + "[/table]"


## Les six sceaux des peuples (les champions des arènes) : [clé, nom, peuple].
const SCEAUX := [["sceau_marcheurs", "Sceau des Marcheurs", "les Marcheurs des sables"], ["sceau_vents", "Sceau des Vents", "le clan des Vents"],
	["sceau_enclume", "Sceau de l'Enclume", "les Nains de Khazdur"], ["sceau_fil", "Sceau de la Tour", "les Arcanistes d'Azuréa"],
	["sceau_nord", "Sceau du Nord", "les gens du Guet"], ["sceau_houle", "Sceau de la Houle", "les gens des Sept Mers"]]


## Le détail des sceaux sous la quête du Conclave : obtenus en vert, à faire en gris.
static func liste_sceaux(etat: Dictionary) -> String:
	var l: Array = []
	for sc in SCEAUX:
		if int(etat.get(sc[0], 0)) >= 1:
			l.append("[color=#8dffb0]✓ %s[/color]" % sc[1])
		else:
			l.append("[color=#8a8478]○ %s (%s)[/color]" % [sc[1], sc[2]])
	return "\n".join(l) + "\n"


static func journal(etat: Dictionary, suivie := "") -> String:
	var en_cours := ""
	var faites := ""
	for q in QUETES:
		var v := int(etat.get(q["id"], 0))
		if v == 1:
			var fini := finie(q, etat)
			var suivre: String = "[color=#8dffb0]◆ Suivie dans le bandeau[/color]" if q["id"] == suivie \
				else "[url=suivre:%s][color=#e8c27a]▸ Suivre cette quête[/color][/url]" % q["id"]
			var bloc := "[b][color=#e8c27a]%s[/color][/b] — %s\n%s %s\n%s%s\n\n" % [q["titre"], q["qui"], q["but"],
				("[color=#8dffb0]Fait : retourne voir %s.[/color]" % q["qui"]) if fini else progres(q, etat),
				liste_sceaux(etat) if q.get("compte", "") == "sceaux" else "", suivre]
			en_cours = (bloc + en_cours) if q["id"] == suivie else (en_cours + bloc)    # la suivie en tête
		elif v == 2:
			faites += "[color=#9a8f78]✓ %s — %s[/color]\n" % [q["titre"], q["qui"]]
	if en_cours == "" and faites == "":
		return "Aucune quête pour l'instant. Parle aux habitants : chacun a besoin d'un coup de main."
	return en_cours + ("[b]Accomplies[/b]\n" + faites if faites != "" else "") + preload("res://scripts/duels.gd").tableau(etat) + constellations(etat) + questions_ouvertes(etat)


## L'acte II est provisoire : ses questions ouvertes, telles que les gens du Bastion se les posent,
## pour que l'auteur les retrouve en jouant. Elles apparaissent quand l'acte II a commencé.
static func questions_ouvertes(etat: Dictionary) -> String:
	if int(etat.get("faille_envers_boss", 0)) < 1 and int(etat.get("bastion", 0)) < 1:
		return ""
	var t := "\n[b]Ce que le Conclave se demande[/b]\n"
	t += "[color=#c9b48a]· Les bêtes défaites : faut-il les chasser, ou peut-on les apaiser ?"
	if etat.has("bete_blessee"):
		t += " (Celle des Terres grises attend toujours.)"
	t += "\n· Où porter son repentir, quand frère Aldric est si loin du Bastion ?"
	t += "\n· Et au-delà des mers : quelle terre, la première, faudra-t-il rejoindre ?[/color]\n"
	return t
