# Le grand monde : des régions vraies, variées, reliées

Demande de l'auteur, 2026-12-25 : « On a créé une carte gigantesque et pourtant chaque zone ne représente qu'un carré. »
Aujourd'hui, chaque région est un rectangle de 180 × 130 cases, bâti sur le même patron : un village, une arche
d'entrée, quelques zones de faune. Ce document fixe ce qui change. Les noms nouveaux sont provisoires ; le coffre
privé du lore fait foi.

## 1. Ce que l'auteur veut

- **La vraie forme et la vraie taille** de chaque région, d'après la carte d'Héréga (`assets/decor/carte_herega.png`) :
  Sablerive est une longue côte, la Sylve d'Elenwë couvre tout l'ouest.
- **Plusieurs lieux habités par région** : une ville, des villages, des hameaux, des camps, reliés par des chemins.
- **Des clans et des alliances** à l'intérieur d'une même région.
- **Des obstacles** qui ferment certains endroits jusqu'à une quête, un outil, un rang ou une alliance.
- **Des conditions de jeu variées** d'une région à l'autre, jamais le même patron.

## 2. La forme et la taille

- Chaque région reçoit sa **silhouette** : le polygone de sa couleur sur la carte d'Héréga, mis à l'échelle
  (environ 1,2 case par pixel de la carte). Hors de la silhouette : un bord naturel propre à la région (la mer,
  les falaises, la forêt impénétrable, les glaces, les dunes infranchissables), jamais un mur droit.
- La **taille** suit la surface : de l'ordre de 300 × 90 cases pour la côte de Sablerive, 240 × 280 pour Elenwë
  (environ trois fois la carte actuelle), plus petite pour les régions étroites.
- **Les morceaux (chunks)** : la carte est déjà découpée en morceaux de 1024 pixels ; ils seront chargés et
  déchargés autour de l'aventurier (3 × 3 morceaux), pour qu'une grande région ne coûte pas plus de mémoire
  qu'une petite. On marche d'un bout à l'autre sans écran de chargement.

## 3. Les lieux, décrits en données

Chaque région est décrite par un fichier `donnees/regions/<region>.json` plutôt que par le seul code :

- **Lieux** : ville, village, hameau, camp de clan, caravansérail, avant-poste, ruine, donjon, arène, sanctuaire ;
  chacun avec sa position dans la silhouette, son peuple ou son clan, ses maisons, ses habitants, son style.
- **Chemins** : routes pavées, pistes, sentiers, gués, ponts, cols ; tracés entre les lieux en suivant le terrain.
- **Zones** : les biomes et la faune de chaque partie de la région, avec leurs niveaux (le danger monte en
  s'éloignant de la ville).
- **Obstacles** : ce qui ferme un passage, et ce qui l'ouvre.
- **Clans** : les groupes de la région, leurs liens (alliés, rivaux), leur camp.

Le générateur lit ce fichier : la variété vient des données, pas d'un patron répété.

## 4. Les obstacles (ouvrir le monde en jouant)

| Obstacle | Ce qui l'ouvre |
|---|---|
| Rivière sans pont, gué noyé | une quête (rebâtir le pont), ou la saison sèche |
| Éboulis, galerie effondrée | la pioche et un rang de minage |
| Ronces, lianes | la serpe et un rang d'herboristerie |
| Poste de garde d'un clan | la réputation auprès du clan (« estimé ») |
| Tempête, brume, froid mortel | une potion, une monture, un objet de quête |
| Eaux profondes, île | une barque, la cogue, un passeur |
| Porte scellée, sceau | un sceau de la Brèche, une clé de donjon |

Un obstacle est toujours visible et nommé : le joueur sait ce qui l'attend et y revient plus tard.

## 5. Les clans

Chaque région a deux ou trois clans (exemples provisoires pour Sablerive : les Marcheurs du port, la caravane de
Hamid, les pilleurs des Dents Rouges). La réputation des peuples (`scripts/peuples.gd`) s'étend aux clans :
servir l'un peut fâcher l'autre ; un clan allié ouvre son camp, ses marchands, son champion en renfort.

## 6. Esquisse par région (provisoire, à valider par l'auteur)

| Région | Forme | Lieux | Obstacles, clans |
|---|---|---|---|
| Sablerive | longue côte au sud | le port (ville), un village de pêcheurs, un caravansérail à l'oasis, le camp des pilleurs, Tal-Ashir, l'Arène | l'oued en crue, le col des Dents Rouges ; port, caravane, pilleurs |
| Khar-Ashan et Néfra | grand désert central | Néfra (ville d'oasis), deux puits-relais, un village de sauniers | les tempêtes, l'erg profond ; sauniers et caravaniers |
| Orvent | bande centrale nord-sud | le camp du clan des Vents, des relais de poste, un marché aux chevaux | les rivières, les troupeaux sauvages ; deux clans centaures |
| Elenwë | tout l'ouest | plusieurs villages-troncs, le Grand Arbre, des clairières habitées, un sanctuaire | ronces, sous-bois sans lumière ; gardiens et lanterniers |
| Khazdur et Nordhal | montagnes du nord | Khazdur (cité naine), des villages miniers, le hall du jarl | éboulis, cols enneigés ; Nains et gens du Nord |
| Azuréa et les Sept Mers | nord-est | la Tour, la ville d'Azuréa, des ports de pêche | brumes, eaux profondes ; arcanistes et gens de la Houle |

## 7. Ne rien perdre

Les sauvegardes gardent tout : quêtes, équipe, objets. Une position sauvée dans une région qui a changé de
forme est ramenée au lieu le plus proche (la ville, à défaut).

## 8. L'ordre

1. M1 : la base technique (taille variable, silhouette, morceaux chargés autour de l'aventurier), essayée sur Sablerive.
2. M2 : les lieux et les chemins lus depuis les données.
3. M3 : Sablerive refaite en longue côte (port, village, caravansérail, camp, ruines).
4. M4 : les obstacles.
5. M5 : les clans.
6. Puis une région à la fois, dans l'ordre du voyage.
