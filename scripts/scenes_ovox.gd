extends RefCounted
## Les deux scènes d'Ovox : le rite de passage des Exilés, puis Ovox qui relève l'aventurier tombé.
## Textes provisoires, à valider par l'auteur.

# Ovox en pèlerin : bure grise, bâton, sans chapeau (lore : « un pèlerin en bure grise, un bâton de chêne à la main »).
const OVOX := {"nom": "Ovox", "sexe": "homme", "classe": "pretre", "peau": "light", "coiffure": "ch_longue",
	"cheveux": "white", "yeux": "blue", "barbe": "barbe_hiver", "tenue": "gray", "style": "normale", "fantaisie": ""}
const ALDRIC := {"nom": "Aldric", "sexe": "homme", "classe": "pretre", "peau": "light", "coiffure": "ch_courte",
	"cheveux": "gray", "yeux": "brown", "barbe": "barbe_courte", "tenue": "maroon", "style": "normale", "fantaisie": ""}

const ENCOURAGEMENTS := [
	"Tu es tombé. C'est ainsi qu'on apprend à marcher dans ce monde.",
	"Héréga n'a pas besoin de héros qui ne tombent jamais. Il a besoin de ceux qui se relèvent.",
	"Ta route est longue, et elle n'est pas finie. Bois, et repars.",
	"Ne garde pas ta colère contre la bête. Elle ne faisait que vivre.",
]


static func rite(aventurier: Dictionary) -> Array:
	var nom: String = aventurier["nom"]
	return [
		{"fond": ["1a1020", "3a2418"]},
		{"acteur": "aldric", "apparence": ALDRIC, "x": 0.62, "dir": 1},
		{"acteur": "moi", "apparence": aventurier, "x": 0.4, "dir": 3},
		{"acteur": "ovox", "apparence": OVOX, "x": 0.5, "y": 0.5, "dir": 2, "echelle": 3.6, "cache": true, "halo": true},
		{"jour": 1.2},
		{"qui": "Frère Aldric", "dit": "Agenouille-toi, %s. Les Exilés n'envoient personne sur les routes d'Héréga sans le rite." % nom},
		{"qui": "Frère Aldric", "dit": "Celui qui part doit d'abord mourir à sa vie d'avant. Ferme les yeux. N'aie pas peur."},
		{"dit": "La lame de cérémonie brille à la lueur des cierges. Elle descend."},
		{"eclair": true},
		{"pause": 1.0},
		{"dit": "Il n'y a plus rien. Ni froid, ni chaud. Seulement une lumière très lointaine qui s'approche."},
		{"fond": ["05060f", "101830"]},
		{"etoiles": true},
		{"part": "aldric"},
		{"jour": 1.5},
		{"apparait": "ovox"},
		{"qui": "Ovox", "dit": "Je ne réclame aucun sacrifice, voyageur. Mais le rite des Exilés m'appelle, et je réponds toujours."},
		{"qui": "Ovox", "dit": "Je suis Ovox. J'ai noué les fils de ce monde, et je marche encore parmi eux."},
		{"cercle": true},
		{"qui": "Ovox", "dit": "Je lie ma volonté à la tienne. Où que tu tombes, %s, je saurai où te trouver." % nom},
		{"qui": "Ovox", "dit": "Va. Voyage. On ne devient pas fort en se battant : on devient fort en voyageant."},
		{"cercle": false},
		{"part": "ovox"},
		{"part": "moi"},
		{"noir": 1.2},
		{"acteur": "moi2", "apparence": aventurier, "x": 0.4, "dir": 3},
		{"fond": ["40301e", "8a6a3a"]},
		{"acteur": "aldric2", "apparence": ALDRIC, "x": 0.62, "dir": 1},
		{"jour": 1.2},
		{"qui": "Frère Aldric", "dit": "Te voilà revenu. Tes yeux ont changé : il t'a vu, n'est-ce pas ?"},
		{"qui": "Frère Aldric", "dit": "Désormais, quand tu tomberas, il viendra. Ne le fais pas attendre trop souvent."},
	]


static func releve(aventurier: Dictionary, phrase: int) -> Array:
	return [
		{"fond": ["05060f", "1a2438"]},
		{"etoiles": true},
		{"acteur": "moi", "apparence": aventurier, "x": 0.45, "dir": 3},
		{"acteur": "ovox", "apparence": OVOX, "x": 0.62, "dir": 1, "cache": true, "halo": true},
		{"jour": 1.0},
		{"dit": "Le monde se tait. Une silhouette en bure grise s'avance, appuyée sur un bâton de chêne."},
		{"apparait": "ovox"},
		{"qui": "Ovox", "dit": "Je t'ai trouvé. Bois ceci."},
		{"son": "ramasser"},
		{"dit": "Une main ridée te tend une potion, puis le bras. Il te relève sans effort."},
		{"qui": "Ovox", "dit": ENCOURAGEMENTS[phrase % ENCOURAGEMENTS.size()]},
		{"ombre": true},
		{"dit": "Une ombre immense passe sur vous. Les vagues grondent : Thalassia, la Matriarche des Abysses, est venue le chercher."},
		{"qui": "Ovox", "dit": "On m'attend. Reprends ta route, voyageur."},
		{"part": "ovox"},
		{"pause": 0.6},
	]


## La première traversée : la cogue quitte Ambiosse pour l'Illgarde (encore à bâtir).
static func traversee(aventurier: Dictionary, cogue: Texture2D) -> Array:
	return [
		{"fond": ["7fb2d9", "1d4e89"]},
		{"vagues": true},
		{"image": "cogue", "texture": cogue, "x": 0.25, "y": 0.6, "echelle": 3.0, "berce": true},
		{"jour": 1.0},
		{"qui": "Bastien", "dit": "Larguez les amarres ! Tiens-toi au bastingage, %s, la houle forcit au large." % aventurier["nom"]},
		{"bouge": "cogue", "x": 0.75, "duree": 9.0, "attendre": false},
		{"dit": "La Hurlante rapetisse derrière vous. Le volcan fume encore, comme pour vous saluer."},
		{"dit": "Trois jours de mer. Des dauphins de lumière suivent la coque la nuit, puis disparaissent."},
		{"fond": ["c9a46a", "2a5a8a"]},
		{"cote": true},
		{"qui": "Bastien", "dit": "Terre ! Là-bas, la côte de l'Illgarde. La grande terre, celle que nous avons fuie."},
		{"dit": "Le voyage vers l'Illgarde n'est pas encore tracé. Bastien vire de bord : il te ramènera quand la route sera prête."},
		{"noir": 1.0},
	]


## La passe de nuit (tâche 129) : la lanterne du quai rallumée, Bastien traverse de nuit vers La Hurlante.
static func passe_nuit(aventurier: Dictionary, cogue: Texture2D, meduse: Texture2D, bete: Texture2D) -> Array:
	return [
		{"fond": ["0c1838", "020610"]},
		{"etoiles": true},
		{"vagues": true},
		{"image": "cogue", "texture": cogue, "x": 0.25, "y": 0.6, "echelle": 3.0, "berce": true},
		{"jour": 1.2},
		{"qui": "Bastien", "dit": "Tu vois la lanterne de Rahim, derrière nous ? Tant qu'on la voit, on tient le chenal. Après, on suit les étoiles."},
		{"bouge": "cogue", "x": 0.7, "duree": 16.0, "attendre": false},
		{"meduses": true, "texture": meduse, "nombre": 16},
		{"dit": "Autour de la coque, l'eau noire s'allume : des méduses, par dizaines, qui montent vers le fanal de proue."},
		{"qui": "Bastien", "dit": "Des cloches-de-lune. Elles ne piquent pas. Elles nous escortent jusqu'au large, et puis elles redescendent dormir."},
		{"qui": aventurier["nom"], "dit": "On dirait qu'elles connaissent la route."},
		{"qui": "Bastien", "dit": "Mieux que moi, %s. Mieux que moi." % aventurier["nom"]},
		{"image": "bete", "texture": bete, "x": 0.08, "y": 0.64, "echelle": 3.2},
		{"apparait": "bete"},
		{"dit": "Dans le sillage, une grande forme plate glisse sous la surface. Des taches pâles s'allument sur son dos, une à une."},
		{"qui": "Bastien", "dit": "Une fondelune. On ne les voit que la nuit. Elle suit les fanaux, comme une bête suit un berger."},
		{"bouge": "bete", "x": 0.42, "duree": 5.0},
		{"qui": "Bastien", "dit": "Si elle nous suit jusqu'au port, tu la trouveras à l'aube, sur la grève, à se chauffer les ailes."},
		{"dit": "Le ciel pâlit. La Hurlante se lève sur l'eau, le volcan rougeoyant ; dans l'écume de la grève, quelque chose luit encore."},
		{"noir": 1.0},
	]


## La lunette de Soraya, du toit de la capitainerie : la mer de nuit, et très loin, la Matriarche.
static func lunette(aventurier: Dictionary, matriarche: Texture2D, cache: Texture2D) -> Array:
	return [
		{"fond": ["0a1430", "02050e"]},
		{"etoiles": true},
		{"vagues": true},
		{"image": "matriarche", "texture": matriarche, "x": 0.4, "y": 0.57, "echelle": 2.0},
		{"image": "cache", "texture": cache, "x": 0.5, "y": 0.5, "echelle": 4.0},
		{"jour": 1.0},
		{"qui": "Soraya", "dit": "L'œil droit, pas le gauche. Voilà. Laisse tes yeux s'habituer. Ne cherche rien : la mer te montrera."},
		{"bouge": "matriarche", "x": 0.6, "duree": 18.0, "attendre": false},
		{"dit": "D'abord, rien que la houle d'argent. Puis, bien plus loin que les Rocs, une échine sombre fend l'eau sans bruit."},
		{"qui": "Soraya", "dit": "La Matriarche. Trois cogues de long, et elle ne se presse jamais. Elle ne vient pas plus près. Personne ne sait pourquoi."},
		{"qui": aventurier["nom"], "dit": "Ses ailes... on dirait des voiles qu'on a rentrées pour la nuit."},
		{"qui": "Soraya", "dit": "C'est ce que dit Nassim, n'est-ce pas ? Pour une fois, il n'exagère pas."},
		{"dit": "La silhouette s'enfonce lentement. Il ne reste que le sillage, une traînée pâle qui s'efface sous les étoiles."},
		{"qui": "Soraya", "dit": "Garde la lunette. Ailleurs, regarde plutôt le ciel : chaque pays a ses étoiles, et elles te diront où tu es."},
		{"noir": 1.0},
	]


const HESPER := {"nom": "Hesper", "sexe": "femme", "classe": "pretre", "peau": "taupe", "coiffure": "ch_chignon",
	"cheveux": "white", "yeux": "gray", "barbe": "", "tenue": "white", "style": "normale", "fantaisie": ""}


## La fin du premier acte : la Doyenne s'incline, le feu du dais monte, Ovox paraît au Conclave.
const SARKAN := {"nom": "Sarkan", "sexe": "homme", "classe": "paladin", "peau": "brown", "coiffure": "ch_rase", "cheveux": "black", "yeux": "yellow", "barbe": "barbe_courte", "tenue": "yellow", "style": "normale", "fantaisie": ""}
const ISELDE := {"nom": "Iselde", "sexe": "femme", "classe": "archer", "peau": "bronze", "coiffure": "ch_tresse", "cheveux": "chestnut", "yeux": "green", "barbe": "", "tenue": "forest", "style": "normale", "fantaisie": "", "centaure": "alezan"}
const BROM := {"nom": "Brom", "sexe": "homme", "classe": "barbare", "peau": "light", "coiffure": "ch_courte", "cheveux": "gray", "yeux": "brown", "barbe": "barbe_hiver", "tenue": "gray", "style": "normale", "fantaisie": ""}
const VAELLE := {"nom": "Vaëlle", "sexe": "femme", "classe": "mage", "peau": "light", "coiffure": "ch_longue_raie", "cheveux": "platinum", "yeux": "purple", "barbe": "", "tenue": "blue", "style": "normale", "fantaisie": "oreilles_elfiques"}


## Le conseil du Conclave, après la Faille : les Gardiens entendent le récit de Garance.
## La suite est annoncée (suivre Aubert sous le seuil) sans rien dire de ce qui a ouvert la Brèche.
static func conseil(aventurier: Dictionary) -> Array:
	var nom: String = aventurier["nom"]
	return [
		{"fond": ["0a0814", "1e1a2a"]},
		{"etoiles": true},
		{"acteur": "hesper", "apparence": HESPER, "x": 0.4, "dir": 2},
		{"acteur": "sarkan", "apparence": SARKAN, "x": 0.25, "dir": 3},
		{"acteur": "iselde", "apparence": ISELDE, "x": 0.58, "y": 0.6, "dir": 1, "echelle": 2.6},
		{"acteur": "brom", "apparence": BROM, "x": 0.76, "dir": 1},
		{"acteur": "vaelle", "apparence": VAELLE, "x": 0.9, "dir": 1},
		{"acteur": "moi", "apparence": aventurier, "x": 0.1, "dir": 3},
		{"jour": 1.0},
		{"qui": "Hesper", "dit": "Garance a écrit. Deux éclaireurs vivants, une voix qui imite les morts, et des traces qui descendent sous le seuil."},
		{"qui": "Brom", "dit": "Sous le seuil, il n'y a rien. Il n'y a jamais rien eu. C'est ce qu'on nous a appris au Nordhal."},
		{"qui": "Vaëlle", "dit": "Les plus vieux livres d'Azuréa parlent d'un seuil, et de marches taillées dessous. Ils ne disent pas qui les a taillées."},
		{"qui": "Sarkan", "dit": "Alors quelqu'un est descendu avant nous. Il y a très longtemps."},
		{"qui": "Hesper", "dit": "Ou quelque chose est monté."},
		{"dit": "Personne ne répond. Iselde frappe la dalle d'un sabot, une fois."},
		{"qui": "Iselde", "dit": "Les Vents ont une règle : on ne suit pas une trace qu'on ne sait pas lire. Apprenons à la lire, d'abord."},
		{"pause": 0.6},
		{"qui": "Hesper", "dit": "%s, tu as ramené ceux qu'on croyait perdus. Le Conclave te demandera de descendre encore. Pas aujourd'hui." % nom},
		{"qui": "Hesper", "dit": "Deviens plus fort. Remplis ton bestiaire. Quand le seuil s'ouvrira, il faudra plus qu'un seul voyageur."},
		{"noir": 1.4},
		{"dit": "La suite du voyage : sous le seuil, sur les traces d'Aubert."},
	]


static func acte1(aventurier: Dictionary) -> Array:
	var nom: String = aventurier["nom"]
	return [
		{"fond": ["0a0814", "2a1a20"]},
		{"etoiles": true},
		{"acteur": "hesper", "apparence": HESPER, "x": 0.64, "dir": 1},
		{"acteur": "moi", "apparence": aventurier, "x": 0.4, "dir": 3},
		{"acteur": "ovox", "apparence": OVOX, "x": 0.52, "y": 0.5, "dir": 2, "echelle": 3.6, "cache": true, "halo": true},
		{"jour": 1.2},
		{"qui": "Hesper", "dit": "Quatre Gardiens, et moi. Tu as tenu, %s. Le Conclave n'avait pas vu cela depuis l'ouverture de la Brèche." % nom},
		{"dit": "Le feu du dais monte d'un coup, blanc, jusqu'aux étoiles. Les Gardiens reculent d'un pas."},
		{"eclair": true},
		{"apparait": "ovox"},
		{"qui": "Ovox", "dit": "Six peuples réunis autour d'un seul feu. Je me souviens de la dernière fois. Il y a très longtemps."},
		{"qui": "Ovox", "dit": "Tu ne t'es pas battu pour gagner, %s. Tu as voyagé, et les peuples t'ont reconnu. C'est pour cela que tu es fort." % nom},
		{"cercle": true},
		{"qui": "Ovox", "dit": "Mais regarde au nord-est, là où la terre devient grise. La Brèche ne dort pas. Elle s'élargit."},
		{"qui": "Ovox", "dit": "Les marches de la Brèche t'attendent. Ce que tu y trouveras, je ne peux pas te le dire. Pas encore."},
		{"cercle": false},
		{"part": "ovox"},
		{"pause": 0.8},
		{"qui": "Hesper", "dit": "Va. Le Conclave gardera le feu pour toi. Et quand tu reviendras, les six pierres se souviendront de ton nom."},
		{"noir": 1.4},
		{"dit": "Fin du premier acte."},
	]
