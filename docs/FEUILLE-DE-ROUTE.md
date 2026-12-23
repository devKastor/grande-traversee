# Feuille de route — travail autonome de Claude

Feu vert de l'auteur (2026-12-22) pour tout le projet. Claude avance seul, la nuit comprise.
**À chaque relance :** lire ce fichier seulement (pas tout le dossier), prendre la première tâche non cochée,
la finir, la vérifier (godot sans erreur + capture lue), committer puis `git push` (dépôt public : rien de privé, aucun chemin perso, aucun courriel),
cocher, ajouter une ligne au journal. Ménager les jetons : lire le code ciblé, pas tout.

Règles fixes : aucun contenu repris d'un jeu existant (seulement des mécaniques) ; corps LPC non modifiés, pas de tenue sexy ;
le coffre privé du lore fait foi, rien n'y entre sans l'auteur ;
noms inventés = provisoires (liste dans le dossier de design).
Outils : vérifier licence (MIT/Apache/Unlicense/CC0/CC-BY-SA) ; addons dans `addons/`, crédits dans `CREDITS-LPC.md` ou `CREDITS.md`.

## Tâches (dans l'ordre)

- [x] 1. Corriger les sapins (feuillage décollé du tronc) dans `scripts/ile.gd` `_objets`.
- [x] 2. HUD : carte ronde ancrée au coin haut droit (suit la taille de la fenêtre), bouton menu d'options collé à la carte (Reprendre, Sauvegarder, Quitter) ; tous les éléments du HUD en ancres, pas en positions fixes.
- [x] 3. Sauvegarde `user://sauvegarde.json` : apparence, position, état des quêtes ; menu « Continuer / Nouvelle partie » au lancement.
- [x] 4. Dialogue Manager (nathanhoad, MIT) : installer dans `addons/` (vérifier compat Godot 4.3, sinon version compatible), retirer l'IA des dialogues (garder `ollama.gd` hors service), écrire `dialogues/*.dialogue` des six Exilés avec choix ; Maëlle = tutoriel.
- [x] 5. Quêtes simples suivies par le jeu (journal touche J) : bois des landes (Bastien), mousses lumineuses (Ysolde), carte de l'île (Anouk : visiter nord, sud, ouest, volcan), poissons ternes (Corentin). Objets ramassables sur la carte.
- [x] 5b. Soin de l'interface (demande de l'auteur : « les petits détails font beaucoup de différence ») : thème commun (boutons bois et or avec survol, appui et focus, panneaux, police), vraies icônes (Kenney, CC0) dans le HUD, le journal et les messages, petits sons d'interface, objets ramassables dessinés en pixel art.
- [x] 5c. Portrait de l'habitant dans le dialogue, apparition animée des panneaux, flaque du village.
- [x] 6. Relief du volcan : paliers de falaises LPC (`mountains.png`) en anneaux, rampe d'accès par le sentier ; falaises de l'Ouest en vrai relief.
- [x] 7. Créatures : 6-8 créatures de La Hurlante (art LPC/OpenGameArt libre, crédits), apparitions selon le biome, elles suivent le joueur (6 max).
- [x] 8. Combat au tour par tour 1 contre 1 (scène isolée) : types, vitesse, changement de créature, aventurier en duel final ; capture/apprivoisement ; défaite → Ovox relève.
- [x] 8b. Rituel de passage des Exilés (décision de l'auteur) : le donneur de quête accomplit le rituel, « sacrifie » l'aventurier (fondu au noir, rien de sanglant), Ovox apparaît et lie sa volonté à celle de l'aventurier ; dès lors Ovox sait où il tombe et vient le relever. Scène mythique : lumière, musique, texte soigné. Puis la scène de défaite : Ovox relève l'aventurier, lui tend une potion et un mot d'encouragement, Thalassia vient le chercher.
- [ ] 8c. Lien fort par un PNJ guide : un Exilé (ou une Exilée) apprend à l'aventurier son lien fort par une quête ; écran de choix des familles ; effets (bonus de capture, évolution facilitée, avantage propre à chaque lien). Le lien n'est pas permanent : en changer demande une quête.
- [ ] 8d. Sac : inventaire à places limitées ; acheter des places pour l'agrandir au fil du jeu ; objets utilisables en combat (potions, fruits, aliments de soin).
- [ ] 8e. Départ vers l'Illgarde : la cogue réparée part vraiment (transition soignée), même si l'Illgarde n'est pas encore bâtie.
- [ ] 8f. Musique et ambiance : pistes libres enregistrées, jamais de MIDI (demande de l'auteur) : village, jungle, volcan, combat, rituel.
- [ ] 8g. GROS CHANTIER — progression de l'aventurier : niveaux, expérience, attributs, compétences de chaque classe (furie du barbare, etc.), équilibrage et tests automatiques des règles de combat.
- [ ] 8h. GROS CHANTIER — bestiaire d'Héréga : créatures complexes et variées, inspirées de l'esprit de Pandora (faune étrange, bioluminescente, à plusieurs membres, liée à son biome) sans jamais copier une créature d'Avatar. Art libre au départ, art sur mesure ensuite.
- [ ] 9. Ranch : s'établir près d'Ambiosse (quête de Maëlle), créatures en trop envoyées au ranch.
- [ ] 10. Évaluer LDtk + importateur pour dessiner Ambiosse à la main (installer LDtk seulement si sans risque ; sinon noter pour l'auteur).
- [ ] 11. Performance : génération de l'île < 3 s (cache de la carte dans `user://`).
- [ ] 12. Détails restants : police pixel lisible (CC0), curseur de souris médiéval, son de pas selon le sol.

## Journal
- 2026-12-22 : feuille créée. État : île LPC, création de perso, 6 PNJ (IA locale), carte.
- 2026-12-22 : tâche 1 faite (grands arbres espacés sur 5 rangées : plus de feuillage sur le tronc d'un autre).
- 2026-12-22 : tâche 2 faite (scripts/hud.gd : carte ronde centrée sur le joueur, boutons Menu et Plan collés, menu Échap, ancres ; vérifié en 1600×900).
- 2026-12-22 : tâche 3 faite — sauvegarde JSON (écriture en deux temps), sauvegarde en quittant, écran Continuer / Nouvelle partie ; aller-retour testé.
- 2026-12-22 : tâche 4 faite — Dialogue Manager v4 exige Godot 4.6 (v3.3 pour 4.3 est vieille et dépend de l'importateur) : lecteur maison `dialogue_lecteur.gd` à la syntaxe de Dialogue Manager, six dialogues dans `dialogues/`, choix au clavier et à la souris, état des quêtes dans la sauvegarde. IA hors service. Les dialogues attendent déjà les compteurs de la tâche 5 : `bois_ramasse` (3), `mousses_ramassees` (5), `cote_sud_vue`, `lieux_vus` (4). À voir : une flaque d'eau et de roche bizarre à gauche du chemin, dans le village.
- 2026-12-22 : tâche 5 faite — journal sur J (`quetes.gd`), 7 branches dans les landes et 9 mousses dans la jungle, ramassées en marchant dessus et gardées dans la sauvegarde, lieux vus pour Anouk, côte noire pour Corentin, avis « Nouvelle quête » et « Quête accomplie ». Testé : ramassage (2 → 3) et capture du journal.
- 2026-12-22 : tâche 5b faite — `style.gd` (autoload) : thème bois et or fondu dans le thème par défaut (un thème à la racine ne passe pas les CanvasLayer), sons Kenney au survol, au clic, à l'ouverture des panneaux, aux quêtes et au ramassage ; icônes 7Soul1 (CC0) : boutons menu/journal/plan sous la carte avec leur touche, messages illustrés, objets au sol qui luisent, menu d'options ; création dans deux cadres, fond en lueur, flèches dorées, rôle de chaque classe sous l'aperçu.
- 2026-12-22 : tâche 5c faite — portrait de l'habitant (tête LPC dans un médaillon doré, SubViewport ×4), apparition des panneaux (léger grossissement), anse de mer comblée au bout de la rue d'Ambiosse. Police, curseur et pas reportés en tâche 12.
- 2026-12-22 : décisions de l'auteur ajoutées (8b à 8h) : rituel de passage et Ovox, lien fort par un PNJ guide et quête pour en changer, sac agrandissable, départ de la cogue, musique sans MIDI, progression et bestiaire en gros chantiers.
- 2026-12-22 : tâche 6 faite — carte des hauteurs (`niveau`) : deux paliers au volcan, falaises de l'Ouest d'un palier ; parois LPC de deux cases sous chaque bord sud, tranche de roche et ombre sur les côtés, pied de falaise infranchissable ; rampe en marches taillées sur le sentier de l'est jusqu'au bord du cratère ; pas d'arbre devant une paroi, pas d'objet à son pied. Vérifié : carte entière, capture au pied de la rampe, ramassage toujours bon.
- 2026-12-22 : tâche 7 faite — 8 créatures provisoires (`donnees/creatures.json`) tirées des monstres LPC (CharlesGabriel, CC-BY-SA 3.0), recolorées par shader et munies d'une lueur bioluminescente (silhouette additive + halo) : Braisille et Cendraile au volcan, Lucibée et Gueulombre dans la jungle, Sablovore et Sinuane au nord, Veilbrume et Hurlevent dans les landes. Errance autour d'un gîte par biome, nom et niveau à l'approche, « Nouvelle créature » au premier regard (compte pour le bestiaire), équipe de 6 au plus qui suit l'aventurier en file, gardée dans la sauvegarde. La capture viendra avec le combat (tâche 8). Noms, familles et statistiques : provisoires.
- 2026-12-22 : tâche 8 faite — combat au contact d'une créature sauvage, sur une scène isolée (la carte autour, assombrie) : `regles_combat.gd` (7 éléments et leurs forces, dégâts, capture d'autant plus facile que la bête est blessée, fuite selon la vitesse, expérience et seuils lents ; testé), `combat.gd` (ordre selon la vitesse, deux attaques par créature, changer coûte le tour, potion, apprivoiser, fuir ; quand l'équipe tombe, duel de l'aventurier, furie du barbare 3 tours ; élan, éclat, tremblement, chiffre des dégâts, sons). Blessures gardées, soin en entrant dans Ambiosse ; défaite : retour à Ambiosse, soigné, +1 potion (scène d'Ovox en 8b) ; la bête vaincue revient au gîte après 90 s. Vérifié : capture d'un tour, fin de combat (xp 14, PV gardés), défaite. Valeurs provisoires (8g).
- 2026-12-22 : tâche 8b faite — lecteur de cinématiques (`cinematique.gd` : fonds en dégradé, personnages LPC, halo, étoiles, éclair, cercle de runes, ombre immense, paroles au clavier ou au clic). Rite (`scenes_ovox.gd`) : Maëlle envoie vers Frère Aldric, qui accomplit le rite à la chapelle (éclair, rien de sanglant) ; dans le vide étoilé, Ovox apparaît (« je ne réclame aucun sacrifice… mais le rite m'appelle »), lie sa volonté par le cercle de runes, puis retour auprès d'Aldric. Défaite après le rite : Ovox en bure grise relève l'aventurier, potion, un encouragement parmi quatre, l'ombre de Thalassia l'emporte ; avant le rite, des pêcheurs te ramènent. Ovox habillé en pèlerin sans chapeau pointu (évite toute ressemblance avec un magicien connu). Textes provisoires.
