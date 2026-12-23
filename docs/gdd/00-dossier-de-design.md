# Héréga : la Grande Traversée — dossier de design

Nom de travail. Version 0.1 du 2026-12-22, tirée d'une discussion entre l'auteur (devKastor) et Claude.

Le lore de référence est le coffre privé de l'auteur (hors dépôt). Il fait foi. Tout ce que ce dossier invente (la Ligue, les liens forts, la marque de la Brèche comme règle de jeu…) n'entre dans le coffre qu'avec l'accord de l'auteur.

---

## 1. Le jeu en une phrase

**On devient fort en voyageant dans Héréga, et en retissant ce que l'Envers a défait.**

Un jeu de rôle en 2D pixelisée, vu du dessus, où l'on capture et élève des créatures. Il est pensé dès le départ pour devenir multijoueur. Le combat se joue au tour par tour.

## 2. Le monde

- Les trois continents du lore : l'**Illgarde** (centre), le **Nordhal** (givre), le **Réhème** (aride, à l'ouest). S'y ajoutent les archipels et les sept mers de Thalassia.
- Chaque lieu est un biome qui a sa propre faune : la Sylve d'Elenwë, les Pics de Braise, les Steppes d'Orvent, la Banquise du Silence, les Fjords de Nacre, la Mer des Murmures, etc.
- Les cartes sont très grandes et soignées. La 2D pixelisée ne doit pas les rendre pauvres.
- **Les voyages entre les régions** : à pied ou à cheval sur un continent, en bateau sur les mers, et en vol de dragon pour les grands sauts (voir le lien fort des dragons).

## 3. Le départ

1. **Ovox présente le monde** dans le tutoriel. Il est l'archimage qui vit au **Berceau**, le cratère de la comète, au sud-ouest de l'Illgarde.
2. Le joueur **choisit sa région de départ** sur la carte du monde.
3. Il crée son **aventurier** : sa classe (mage, prêtre, barde, barbare, paladin, assassin, archer, d'autres à venir) et son **lien fort**.
4. Parmi les premières missions, il est invité à **s'établir** là où il commence : c'est là que sera son **ranch**.

Le niveau des créatures sauvages et des épreuves s'adapte au nombre de régions explorées, peu importe la région de départ.

## 4. L'aventurier

- Il **monte de niveau** et améliore ses propres attributs. Le jeu est prévu pour être long : la montée est lente.
- Il **se bat aux côtés de ses créatures**. Ce n'est pas un simple dresseur.
- Chaque classe a son style, et elle peut renverser un combat (exemple : un barbare qui a perdu toutes ses créatures déclenche un effet berserker pendant quelques tours).

## 5. Le lien fort

Le lien fort est une **affinité avec une famille de créatures** (les batraciens, les dragons, les oiseaux…). Il n'est pas figé, et on peut en changer.

Ce qu'il donne :
- un petit bonus de capture pour cette famille ;
- une évolution plus facile des créatures de cette famille ;
- **un avantage propre à chaque lien, très différent d'un lien à l'autre**. Ces avantages ne se comparent pas entre eux :
  - récolter et farmer plus facilement ;
  - se déplacer plus vite sur un continent ;
  - trouver plus de trésors sur la carte ;
  - voler entre les régions (dragons) ;
  - et d'autres à imaginer.

**Le cas des dragons.** Les dragons sont des légendes d'Héréga. Ceux qu'un joueur peut rallier sont des **parias** : ils n'obéissent plus à la Matriarche, **Thalassia**. Au début, un dragon est faible et n'apporte aucun avantage. Il apprend à vivre avec son statut et regagne sa force au rythme de l'avancée du héros. Les grands dragons ne s'approchent pas des novices. Ils reconnaissent la valeur des voyageurs qui aident à réguler le monde.

**But d'équilibre** : une fois remonté, un dragon est **égal** aux autres en force. Son atout, c'est le vol entre les régions, pas une puissance supérieure.

## 6. Les créatures

- **Pas de balle.** Les créatures capturées suivent l'aventurier, **6 au plus**.
- **Équipe pleine (6) : on ne peut plus apprivoiser** (décision du 2026-12-23). Il faut d'abord laisser une créature au ranch. Le ranch est aussi le **dépôt d'objets** de l'aventurier (coffre sans limite).
- On capture en combattant, mais aussi en **apprivoisant** : on lui offre ce qu'elle aime, on l'observe. Le lore parle déjà d'un « code de régulation de la faune » d'Eldera, et Corvin a un lien psychique avec les oiseaux.
- **Les bêtes défaites** : près des fissures de la Brèche, l'Envers « défait » les bêtes. En capturer une, c'est la **retisser** et la rendre à elle-même.
- Chaque créature a un type, des forces et des faiblesses.
- But : un **bestiaire** à remplir (voir Ovox, section 11).
- **L'équipe** se gère dans la fiche (touche C, onglet « Équipe ») : l'ordre de combat (la première entre en premier), le détail de chaque créature et l'échange avec le ranch, de partout, puisque les créatures savent où il est.
- **Les attaques** : **quatre au plus** par créature. Elle en apprend en grandissant (prototype : une attaque avancée de son élément au niveau 12). À venir : choisir laquelle oublier quand elle en connaît déjà quatre, des **parchemins** trouvés ou achetés, et des **maîtres** qui enseignent des attaques rares, souvent liés au lien fort.

À préciser : n'afficher qu'une ou deux créatures en ville, et les 6 en nature, pour que l'écran reste lisible quand il y a du monde.

## 7. Le combat

- Il se joue en **1 contre 1**, sur une **scène isolée** qui reprend le décor de la carte.
- Le combat suit la logique des jeux de capture classiques : **tour par tour**, types et faiblesses, ordre des actions selon la vitesse. Changer de créature coûte le tour : si la créature d'en face est plus rapide, on peut encaisser deux attaques.
- **On ne peut pas viser l'aventurier adverse tant qu'il lui reste des créatures.** Quand elles sont toutes tombées, vient le **duel final** entre aventuriers. Un aventurier assez fort peut encore gagner ce duel.

**À chiffrer** : l'aventurier ne doit pas rendre les créatures inutiles. Proposition : un aventurier seul bat au mieux 1 ou 2 créatures de son niveau.

## 8. La défaite

- **Contre la nature** : Ovox apparaît. Il apporte une potion, tend le bras, relève l'aventurier et lui adresse un mot d'encouragement. Puis Thalassia vient le chercher, et il reprend sa promenade. Pas d'écran « Game Over ».
- **Contre un joueur** : le perdant reste au minimum de vie. **Le gagnant doit lui offrir un soin** (potion, fruit, aliment, peu importe). Sans soin sur lui, on ne peut pas défier un autre joueur.

## 9. Le JcJ

- On ne défie que des joueurs **à 5 niveaux d'écart au plus**.
- **La prime** : le perdant paie en ressources. Il compose lui-même la prime, mais selon une **valeur fixe**. Cette valeur grandit avec le nombre de créatures qui restaient au gagnant (6 créatures debout : grosse prime ; une seule : petite prime).
- **Une prime par jour** par adversaire.
- **Les rivaux** : deux joueurs qui s'affrontent souvent deviennent rivaux. Entre rivaux, on ne s'affronte plus qu'**une fois par niveau de joueur**. Ça empêche les arrangements entre amis.

À trancher : que se passe-t-il si le perdant n'a pas assez de ressources pour payer la prime ?

## 10. Le ranch et la marque de la Brèche

**Le ranch**
- Les créatures du ranch le **protègent**. Elles sont chez elles, et ça leur donne un avantage sur les attaquants.
- D'autres joueurs peuvent l'attaquer et tenter de **voler** des créatures, après les avoir battues.
- La règle des 5 niveaux porte sur les **aventuriers**. Une créature peut être plus faible qu'un aventurier, mais pas l'inverse.
- **Un raid par jour** au plus.
- **Bouclier hors ligne** : un ranch est protégé pendant que son propriétaire est hors ligne. Il y a aussi un nombre limité de tentatives pendant qu'il est en ligne.
- L'équipe qui suit l'aventurier n'est jamais volable.

**La marque de la Brèche**

Voler, c'est la cupidité qui a mené à l'Envers. Personne n'est obligé de voler, mais le voleur reçoit la marque de la Brèche.
- C'est un **gros malus** : moins d'XP, des créatures moins fidèles, des bêtes défaites attirées vers lui.
- Elle dure **une semaine**.
- Elle est **visible** par les autres joueurs, et le marqué devient une **proie plus facile**. Proposition : il perd son bouclier hors ligne, et la limite de 5 niveaux ne le protège plus (à valider par l'auteur).
- **La seule façon de s'en laver, c'est le repentir** : aller à la cathédrale, avouer le vol, accepter le jugement et accomplir la quête complexe du prêtre.
- Voler devient donc un **choix réfléchi**, presque une stratégie. Un lien fort sans avantage immédiat (le dragon) combiné à la marque, c'est très dur : on y pense à deux fois.

## 11. Ovox et la fin du jeu

- Ovox vit au Berceau. Une **barrière** entoure le cratère.
- Il n'invite à la source de mana que les aventuriers qui ont rempli **plus de 95 % du bestiaire**, quand il juge que le moment est venu de relever leur force.
- **Le combat contre Ovox** demande **au moins 45 joueurs**. Seul, c'est impossible.
- **Ovox ne meurt pas.** Sur le point d'être vaincu, il déclenche une répulsion ultime qui chasse tout le monde du cratère, et la barrière se referme. Il annonce que les aventuriers sont encore loin de pouvoir le battre. Les joueurs restent avec l'inconfort d'un combat inachevé, et **une nouvelle région s'ouvre**.
- **Ressort du lore** : Ovox cache un mystère, gardé par l'auteur pour la toute fin du jeu.

## 12. Les guildes et la construction

Les dragons respectent ceux qui rassemblent le monde. Ça ouvre la porte aux **guildes**, à la récolte de ressources et à la construction (ranch, bâtiments). À préciser plus tard.

## 13. Ce qui manque encore

- **La Ligue.** Elle n'existe pas dans le lore. Il faut un équivalent : un tournoi des peuples, ou un conseil des gardiens de la faune. On y accède après le premier voyage, mais on ne peut pas la gagner avant d'avoir exploré environ 5 régions.
- La liste des familles de créatures, et l'avantage propre à chaque lien fort.
- La liste des types et la table des forces et des faiblesses.
- Les capacités de chaque classe d'aventurier.
- La courbe d'XP (aventurier et créatures) et la règle qui adapte les niveaux aux régions explorées.

## 14. Le plan de construction

Le MMO est le genre le plus dur à bâtir : serveur permanent, synchronisation, protection contre la triche, et assez de joueurs pour faire vivre le monde. On le bâtit donc en couches. Le code prévoit le réseau dès le début, sans le bâtir tout de suite.

1. **Prototype solo** : une région, 5 à 8 créatures, le combat au tour par tour avec l'aventurier, le lien fort, la défaite relevée par Ovox, l'établissement du ranch. Le jeu doit être amusant seul.
2. **Entre amis** : 2 à 8 joueurs sur un petit serveur. On se croise, on se défie, on attaque des ranchs, on teste la marque.
3. **Le MMO** : des guildes, plusieurs régions, et le combat à 45 contre Ovox.

Le moteur reste à choisir. Godot convient bien à la 2D par tuiles. L'art (créatures et tuiles) sera le goulot.

## 15. La région du prototype : La Hurlante

Décision de l'auteur du 2026-12-22 : le prototype ne se passe sur aucun des trois continents. Il se passe sur **la petite île au sud-est de la carte**, à l'est du Grand Désert.

- **Petite** : une seule région, à la mesure d'un prototype.
- **Déjà habitée** : une population vit sur place, avec ses coutumes et sa faune.
- **Un port** : c'est la porte vers la grande terre. Le premier voyage mène en bateau vers l'**Illgarde**, et donc vers la Ligue (section 13).

Elle sert de région de départ pour le prototype. Plus tard, elle deviendra l'une des régions de départ possibles.

**Géographie** (décision de l'auteur, 2026-12-22)
- **Île volcanique**, avec un volcan bien au centre qui crée les reliefs.
- **Le nord** reçoit le vent chaud du Grand Désert : il est sec et aride.
- **Le sud** est à l'abri derrière le volcan, qui bloque les vents : il est tropical.
- **L'ouest** : des falaises venteuses.
- **L'est** : le port, d'où part le bateau vers l'Illgarde.

**Noms** (auteur, 2026-12-22) : l'île s'appelle **La Hurlante**, et son village portuaire **Ambiosse**.

L'île réunit donc plusieurs biomes en peu d'espace : aride, tropical, falaises et volcan. Ça permet une faune variée dès le départ.

**Le peuple : les Exilés de l'Illgarde**
- Ils ont quitté le continent à cause de l'influence de la Brèche. Ils croient qu'une petite communauté aux valeurs respectueuses du monde n'aura pas à vivre sous sa menace.
- Ils sont **neutres** et ne peuvent pas être attaqués.
- Ils mettent leur savoir au service des voyageurs qui débutent : ce sont eux qui donnent les **tutoriels**, avec Ovox.
- Ressort d'histoire possible : la Brèche finit quand même par les rejoindre (une petite fissure sur l'île, une première bête défaite). Leur croyance est mise à l'épreuve.

**Déplacement** : le joueur se déplace librement avec WASD.

À créer encore avec l'auteur, puis à ajouter au coffre :
- les 5 à 8 créatures de départ, réparties entre les biomes ;
- le lieu où l'aventurier établit son ranch.

## 16. La taille du monde

Vision de l'auteur : une carte **démesurée**. Dans l'univers, Héréga est 1,5 fois plus grande que la Terre. Le jeu est long parce que le monde est immense.

Conséquence technique : un monde de cette taille ne peut pas être dessiné entièrement à la main. Il faut :
- **une génération procédurale guidée** : le terrain, la végétation et les routes sont générés selon des règles par biome. Les lieux importants (villes, ports, donjons, sanctuaires) sont dessinés à la main et posés dessus ;
- **un chargement par morceaux** : seuls les morceaux de carte autour du joueur sont chargés en mémoire, et le serveur fait pareil. Choix de l'auteur : on découpe le monde en **cartes de taille variable reliées par leurs bords**. Un village est une petite carte, une grande ville une carte plus grande, et une route relie les deux. Les cartes voisines se chargent d'avance, pour que le joueur passe de l'une à l'autre en marchant, sans écran de chargement. Ces cartes servent aussi d'unité de travail : on les dessine et on les teste une à une ;
- **une échelle de jeu, pas une échelle réelle** : traverser une vraie planète à pied prendrait des années. Le monde doit *paraître* gigantesque, sans être vide. Les moyens de voyage (bateau, monture, vol de dragon, liens forts de déplacement) gardent le rythme.

Le prototype n'a pas besoin de tout ça. Mais l'île doit déjà être bâtie avec ces outils, pour qu'ils servent ensuite au reste du monde.


## 17. État du prototype (2026-12-22)

Projet Godot 4.3 dans ce dossier. Lancer : `godot --path ~/Donnees/Projets/grande-traversee`.

- **Art LPC** (Liberated Pixel Cup, choix de l'auteur) : personnages et tuiles en 32 px, médiéval fantastique. Crédits obligatoires : `CREDITS-LPC.md` (CC-BY-SA 3.0, GPL 3.0, OGA-BY).
- **Menu de création** : nom, sexe, classe (7, chacune avec sa tenue et son arme), peau (dont trois teintes féeriques), yeux, 13 coiffures, cheveux, barbe, tenue normale ou légère (bras et jambes à l’air, sandales, pour les deux sexes), couleur, fantaisie (oreilles elfiques, cornes, ailes à plumes ou de chauve-souris). Aperçu qui marche et se tourne.
- **Personnage** (`scripts/personnage.gd`) : couches LPC empilées, recolorées par `scripts/palette.gdshader`. Recette des tenues : `scripts/apparence.gd`.
- **Pièces LPC** : extraites par `outils/lpc_extraire.py` depuis `sources/lpc-perso` (clone partiel du générateur, hors git) vers `assets/lpc/`.
- **La Hurlante** (`scripts/ile.gd`, graine 7, 180 × 130 tuiles) : transitions de terrain par coins (grille duale) ; volcan et lave, nord sec, jungle au sud, sable noir, landes et sapins à l'ouest, Ambiosse (maisons LPC, Halle des Exilés, quai, cogue).
- **Déplacement** libre au WASD ou aux flèches, 4 directions animées ; nom du lieu en entrant dans une zone.
- Manques connus : la cogue reste dessinée par le code ; l'archer n'a pas d'arc (l'arc LPC n'a pas d'animation de marche simple) ; la génération prend ~8 s au lancement.
- **Carte** en haut à droite (M pour l'agrandir), point rouge sur le joueur.
- **Habitants d'Ambiosse** (`donnees/pnj.json`) : Maëlle (doyenne), Corentin (pêcheur), Bastien (charpentier de la cogue), Ysolde (guérisseuse), Frère Aldric (prêtre), Anouk (apprentie cartographe). Chacun flâne autour de son coin, a un caractère, un quotidien et une raison de vivre (un besoin qui peut devenir une quête). **Noms et fiches provisoires : à valider par l'auteur avant d'entrer au coffre du lore.**
- **Dialogues par IA locale** : E pour parler ; Ollama sur la machine du joueur (`qwen2.5:3b-instruct`, 127.0.0.1), réponse affichée au fil de l'écriture (~10-15 s sur ce processeur). Consigne = `donnees/lore.txt` (résumé du coffre, sans le secret d'Ovox) + fiche du PNJ. Mémoire par habitant dans `user://pnj/`. Sans Ollama, répliques toutes faites.
- Pas encore là : créatures, combat, quêtes suivies par le jeu, découpage en cartes reliées (section 16).


## 18. Décisions du 2026-12-22

- **Rituel de passage des Exilés.** Au début du voyage, un Exilé accomplit le rituel et « sacrifie » l'aventurier. Ovox apparaît et lie sa volonté à la sienne : c'est pourquoi Ovox sait où chaque aventurier tombe et vient le relever. La scène est mythique, jamais sanglante.
- **Lien fort.** Un PNJ guide l'apprend à l'aventurier par une quête. Le lien n'est pas permanent ; en changer demande une autre quête.
- **Sac.** Places limitées, agrandies par achat au fil du jeu.
- **Bestiaire.** Héréga est un monde à la faune riche et étrange, dans l'esprit de Pandora (créatures complexes, liées à leur biome, souvent lumineuses), sans jamais copier une créature existante.
- **Musique.** Pistes enregistrées, jamais de MIDI.
