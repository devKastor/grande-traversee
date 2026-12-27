# La Grande Traversée — plan de livraison sur Steam

Écrit le 2026-12-25 à la demande de l'auteur (« prompt définitif et final ») : rendre un jeu fini, soigné, vendable sur Steam, avec Godot, Higgsfield (Muse Image 2.0, Seedance) et Claude Code. Ce plan fixe l'ordre ; la feuille de route (`FEUILLE-DE-ROUTE.md`, tâches S1 à S20) le découpe en tâches vérifiables.

## 1. Ce qui existe déjà

- Un monde de onze régions (La Hurlante et les dix blocs de l'Illgarde), en pixel art « LPC enrichi » sur la carte et en peinture en combat.
- 113 créatures peintes, huit familles, sept éléments ; combats au tour par tour, potions d'alchimie, attaques de famille animées.
- Six métiers (herboristerie, minage, forge, alchimie, enchantement, et la récolte), des ateliers dans chaque village, l'établi portatif.
- Des quêtes, des arènes, des donjons, des duels, le ranch, Ewen le commis, Dune la monture, les hauts faits, le carnet.

## 2. Les systèmes à approfondir

### 2.1 La rareté, partout la même (S1, S2, S4)

Cinq degrés, une couleur, les mêmes noms pour les objets, l'équipement et les créatures :

| Degré | Couleur | Équipement : facteur de puissance | Créature : facteur de stats |
|---|---|---|---|
| Commun | gris | ×1,00 | ×1,00 |
| Peu commun | vert | ×1,25 | ×1,10 |
| Rare | bleu | ×1,55 | ×1,20 |
| Épique | violet | ×1,90 | ×1,35 |
| Légendaire | orange | ×2,40 | ×1,55 |

Une pièce d'équipement a désormais un **niveau d'objet** (celui du héros quand elle naît) et un **degré**. Ses statistiques suivent la formule `budget = (2 + 0,6 × niveau) × facteur du degré`, réparti selon le profil de la pièce (une épée : attaque ; une cuirasse : défense et PV). Les pièces uniques des quêtes gardent leurs valeurs écrites à la main.

**Où l'on trouve quoi** (chance de chaque degré) :

| Source | Commun | Peu commun | Rare | Épique | Légendaire |
|---|---|---|---|---|---|
| Nature (rare : 4 % des victoires, et les trésors de la carte) | 80 % | 18 % | 2 % | — | — |
| Donjons (coffres, gardiens) | 35 % | 35 % | 22 % | 8 % | — |
| Forge, héros niv. 1 à 10 | 85 % | 15 % | — | — | — |
| Forge, niv. 11 à 20 | 55 % | 35 % | 10 % | — | — |
| Forge, niv. 21 à 30 | 30 % | 40 % | 25 % | 5 % | — |
| Forge, niv. 31 à 40 | 15 % | 35 % | 35 % | 15 % | — |
| Forge, niv. 41 à 49 | 5 % | 25 % | 42 % | 28 % | — |
| Forge, niv. 50 et plus | — | 20 % | 40 % | 32 % | 8 % |

Le rang du forgeron (apprenti, compagnon, maître) déplace la chance d'un cran vers le haut (une part du commun passe au degré suivant). **Aucune pièce légendaire avant le niveau 50**, où qu'on la cherche. Le niveau maximal est 15 + 10 × sceaux : le légendaire arrive avec le quatrième sceau.

**Les créatures rares** (S4) : une créature sauvage sur 12 naît peu commune, une sur 40 rare, une sur 150 épique (la légendaire : seulement les gardiens et, au-delà du niveau 50, une rencontre par région). Son nom se colore, une aura de sa couleur l'entoure sur la carte, ses stats montent, son butin aussi, et elle s'apprivoise plus difficilement.

### 2.2 Les métiers, plus profonds (S3, S5, S6)

- **Savoir ce qu'on fabrique** : chaque recette montre l'objet, sa fourchette de stats au niveau du héros, ses chances de degré, ce qu'il demande et ce qu'on a (S3).
- **Les quêtes de métier** (S5) : à chaque rang (apprenti, compagnon, maître), un maître du métier confie une quête qui raconte son art dans le lore (le fer des Dents Rouges, l'ambre des dunes, les runes d'Azuréa) ; la réussir donne le rang et une recette signature.
- **Les commandes** (S6) : les villages passent des commandes (trois potions de lichen pour la garde du Nordhal, une lame pour un éclaireur de la Brèche) contre pièces, réputation et matériaux rares ; renouvelées chaque jour de jeu.
- **La réparation et le recyclage** : démonter une pièce rend une partie de ses matériaux ; une pièce épique démontée donne un éclat rare.

### 2.3 De nouvelles stratégies (S7 à S10)

- **Les alliances** (S7) : les PNJ croisés en chemin (Korrun du clan des Vents, Hrolf du Nordhal, les éclaireurs de la Brèche…) peuvent devenir des alliés. Un allié a sa réputation (de méfiant à frère d'armes) ; à « allié », il vient en renfort une fois par combat difficile (un tour d'attaque ou un soin), il ouvre une boutique ou un secret de sa région.
- **La réputation des peuples** (S8) : chaque peuple (Exilés, caravaniers, centaures, Nains, Arcanistes, Sylvains, gens du Nord, gens des Sept Mers) suit ce que l'on fait pour lui ; elle ouvre des quêtes, des prix et des recettes.
- **Les rencontres rares et les chasses** (S9) : des chasses affichées aux tableaux des villages, une créature rare ou épique à traquer dans une zone, avec ses indices.
- **Le défi du donjon** (S10) : des étages tirés au sort, des affixes (brume, colère, marée), un coffre de fin selon le temps et la difficulté.

### 2.4 Un jeu fini et soigné (S11 à S16)

- **Les menus** (S11) : un écran-titre (Nouvelle partie, Continuer, Options, Crédits, Quitter), des options (volume musique, effets, plein écran, taille du texte, vitesse du texte, touches), une pause propre, une confirmation avant de quitter.
- **L'accueil du joueur** (S12) : une première heure guidée par l'histoire, sans écran d'aide de plus de deux lignes ; chaque nouvel écran explique ce qu'il fait au premier passage.
- **La mise en scène** (S13) : les cinématiques des actes, les portraits des habitants dans les dialogues (A8), la musique par région, les ambiances.
- **La manette** (S14) : jouable entièrement à la manette (Steam Deck vérifié).
- **L'accessibilité** (S15) : texte agrandissable, contrastes, sous-titres de tous les sons importants, pas d'information portée par la couleur seule (le degré écrit aussi en toutes lettres).
- **La qualité** (S16) : le joueur automatique (tâches 169 et 170) mène l'acte I sans blocage ; aucune erreur dans la console sur une partie complète ; sauvegardes à l'épreuve d'une coupure.

### 2.5 Steam (S17 à S20)

- **Le légal** (S17) :
  - Le code est sous GPL-3.0 : la vente est permise. Lier le SDK de Steam (propriétaire) à du code GPL demande une **exception de liaison** que l'auteur, titulaire du code, peut ajouter à `LICENSE` ; pour le code des contributeurs, leur accord (ou le retrait de leurs lignes). Sinon : vendre sans SDK (pas de succès Steam).
  - Les personnages LPC sont sous CC-BY-SA 3.0, GPL 3.0 et OGA-BY : la vente est permise, mais avec un écran de crédits complet (déjà dans `CREDITS-LPC.md`) et les images dérivées restent sous la même licence (elles le sont : le dépôt est public).
  - L'univers d'Héréga reste réservé (`LICENSE-UNIVERS.md`) ; vérifier que le nom « Héréga » est libre comme marque au Canada avant la page du magasin.
  - Steam exige de **déclarer le contenu généré par IA** (images Higgsfield) dans le questionnaire de contenu ; à faire honnêtement.
  - Les tenues audacieuses des portraits : déclarer « contenu suggestif léger » si Valve le demande ; rien de nu ni d'explicite.
- **Le magasin** (S18) : capsules (en-tête, petite, principale, bibliothèque), cinq captures, une bande-annonce de 60 à 90 secondes (montée à partir de captures et de quelques plans Seedance), description en français et en anglais.
- **La construction** (S19) : exports Windows et Linux (Steam Deck), GodotSteam (MIT) pour les succès et Steam Cloud, numéro de version visible, un canal bêta pour les testeurs.
- **La sortie** (S20) : page « à venir » au moins deux semaines avant (règle de Steam), liste de souhaits, démo optionnelle (l'acte I), sortie, correctifs la première semaine.

## 3. Les coûts

| Poste | Estimation | Notes |
|---|---|---|
| Images déjà payées (Higgsfield) | 5,30 $ US | jusqu'au 2026-12-25 |
| Images à venir | 15 à 25 $ US | icônes des pièces (≈ 80), portraits des habitants (≈ 110), repères LPC restants (≈ 40), capsules du magasin (≈ 10) |
| Bande-annonce | 6 à 10 $ US | 10 à 15 plans Seedance à 0,60 $ |
| Musique et sons | 0 à 150 $ | pistes CC0 / CC-BY (gratuites) ou une licence de pack |
| Steamworks (frais par jeu) | 100 $ US | remboursés après 1 000 $ US de ventes brutes |
| Vérification de marque | 0 à 300 $ | recherche gratuite à l'OPIC ; dépôt optionnel plus tard |
| **Total à sortir** | **≈ 130 à 600 $ US** | selon musique et marque |

Le temps de développement passe par Claude Code (abonnement déjà payé par l'auteur) : il n'est pas compté ici.

**Coût de revient par copie** : nul en images (tout est payé une fois) ; Steam garde 30 % ; les taxes de vente sont gérées par Steam. Les portraits sur mesure, s'ils sont offerts aux joueurs (voir 4), coûtent 0,01 $ chacun.

**Prix conseillé** : 14,99 $ US (≈ 19,99 $ CA) ; 20 % de rabais au lancement. Revenu net par copie ≈ 10,50 $ US avant impôt. Seuil de rentabilité : de 15 à 60 copies selon les dépenses retenues.

**Décision de l'auteur du 2026-12-26 : le jeu en actes.** Le jeu de base (l'Illgarde, acte I) se vend
à très petit prix pour attirer du monde. Chaque continent suivant est une extension (DLC) à petit prix :
le Nordhal (acte II), puis le Réhème (acte III). Le multijoueur vient après, quand une communauté existe.
Plan : `docs/gdd/04-actes-et-monde-ouvert.md`. Le prix conseillé plus haut est à revoir dans ce sens
(proposition : de 4,99 à 7,99 $ US pour le jeu de base, de 3,99 à 5,99 $ US par extension).

## 4. Et si l'offre devenait en ligne ?

| Option | Ce que ça demande | Coût mensuel | Verdict |
|---|---|---|---|
| Steam Cloud (sauvegardes partagées entre ordinateurs) | GodotSteam | 0 $ | **Oui**, dès la sortie |
| Portraits sur mesure pour tous | un petit serveur garde la clé Higgsfield (Cloudflare Worker), 10 portraits par joueur au plus | ≈ 0 $ de serveur + 0,01 $ par portrait (≤ 0,10 $ par joueur) | **Oui**, après la sortie (le coût reste minime même à 10 000 joueurs : ≤ 1 000 $ une fois) |
| Duels entre joueurs | réseau pair-à-pair de Steam (relais gratuits), règles déjà déterministes | 0 $ | **Plus tard** (mise à jour gratuite, bon argument de vente) |
| Échanges de créatures | idem, avec vérification | 0 $ | **Plus tard** |
| Monde partagé (MMO) | serveurs autoritaires, modération, triche | 200 $ et plus, et du travail continu | **Non** : hors de portée d'un projet à une personne |

## 5. L'ordre

1. Rareté et équipement (S1 à S4) — le cœur du butin.
2. Métiers profonds (S5, S6).
3. Stratégies (S7 à S10).
4. Finition (S11 à S16), en même temps que la fin de l'acte II.
5. Steam (S17 à S20).

Chaque tâche suit la règle de la feuille de route : vérifiée (Godot sans erreur, capture lue, tests verts), poussée, notée au journal.
