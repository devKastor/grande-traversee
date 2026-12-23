# Créatures : images générées par IA

*Méthode choisie par l'auteur le 2026-12-23 pour la tâche 8h2. Les douze créatures ont été faites ainsi le même jour.*

## Comment ça marche

1. `python3 outils/creatures_gemini.py ID` demande à Gemini une vue de face d'après la description ci-dessous, puis le dos et le profil gauche en lui redonnant la face (la créature reste la même). Fond uni magenta, ou vert ou gris foncé pour une créature rose ou violette. Environ 0,04 $US l'image.
2. `python3 outils/creatures_ia.py DEPOT ID HAUTEUR` détoure, réduit en pixel art (contraste et saturation relevés, 28 couleurs), ajoute un contour sombre, fait le profil droit en miroir et trois images de marche (base, rebond, écrasement), avec une marge pour la lueur.
3. Mettre `ID_ia` et le cadre affiché dans `donnees/creatures.json` (échelle 1, teinte neutre).
4. Regarder le résultat de près : du fond resté à l'intérieur (bouche, reflets) se voit tout de suite ; régénérer alors sur un autre fond.

Hauteurs retenues : 26 à 30 px pour les petites bêtes, 36 à 44 pour les moyennes, 52 à 54 pour Gueulombre et Vitrogarde.

## Le style commun (à coller avant chaque description)

> Créature fantastique originale pour un jeu vidéo en pixel art, vue de trois quarts face, légèrement du dessus, une seule créature centrée, fond uni gris clair, sans texte, sans décor, sans ombre portée. Style de faune extraterrestre bioluminescente : formes étranges, plusieurs membres, motifs lumineux sur le corps. Couleurs vives, contours nets, lisible en petit.

Ne jamais nommer un autre jeu ou un film dans le texte : la créature doit rester originale.

## Les douze créatures de La Hurlante

| Fichier | Famille · élément | Lieu | Description à coller après le style |
|---|---|---|---|
| `braisille.png` | Gelées · feu | volcan | Une goutte de lave vivante qui rampe, corps translucide orange et rouge, cœur incandescent visible, petites bulles de chaleur à la surface, deux yeux noirs ronds. |
| `cendraile.png` | Ailés · air | volcan | Une petite créature volante aux ailes membraneuses couleur de cendre, bord des ailes rougeoyant comme des braises, yeux orange lumineux, queue fine en fumée. |
| `lucibee.png` | Insectes · lumière | jungle | Un gros insecte volant à quatre ailes transparentes, abdomen rond qui brille comme une lanterne turquoise, antennes plumeuses, pattes fines. |
| `gueulombre.png` | Flores · plante | jungle | Une fleur carnivore qui marche sur ses racines, grande corolle violette en forme de gueule avec des dents de pétales, taches luisantes roses, feuilles en bras. |
| `sablovore.png` | Vers · terre | nord aride | Un grand ver des sables qui sort du sol, corps annelé couleur sable et ocre, bouche ronde à plusieurs mâchoires, plaques dures sur le dos. |
| `sinuane.png` | Reptiles · poison | nord aride | Un serpent aux écailles dorées, crête de membranes sur la tête, motifs vert-jaune luisants le long du dos, crocs violets. |
| `veilbrume.png` | Esprits · esprit | landes | Un grand œil qui flotte dans la brume, iris bleu pâle, voiles vaporeux et filaments lumineux qui pendent dessous comme une méduse. |
| `hurlevent.png` | Esprits · air | landes | Un esprit du vent, silhouette fantomatique blanche et bleu pâle, bouche ouverte qui hurle, traînées d'air en spirale autour du corps, sans jambes. |
| `vitrogarde.png` | Esprits · terre | volcan | Un golem de verre volcanique noir, corps de cristaux pointus, veines violettes lumineuses qui battent sous la surface, grande pointe de cristal sur la tête, bras massifs. |
| `plumaube.png` | Ailés · lumière | jungle | Un oiseau de proie aux plumes turquoise et or qui luisent, longues plumes de queue lumineuses comme une traînée d'étoiles, ailes déployées. |
| `brumaile.png` | Ailés · air | landes | Un oiseau planeur blanc aux ailes très longues, huppe lumineuse bleu pâle sur la tête, plumes effilées comme de la brume. |
| `sabluisant.png` | Vers · lumière | nord aride | Un petit ver des sables qui sort la tête du sol, corps annelé ocre, deux longues antennes terminées par des boules lumineuses jaunes. |

## Les six créatures de Sablerive (tâche 22)

| Fichier | Famille · élément | Lieu | Description à coller après le style |
|---|---|---|---|
| `dunerale.png` | Reptiles · terre | dunes | Un lézard des sables trapu qui nage dans le sable, écailles ocre, collerette dépliée de plaques ambrées lumineuses autour du cou, six pattes larges en pelles. |
| `mirajelle.png` | Gelées · lumière | dunes | Une gelée transparente qui ondule comme l'air chaud du désert, reflets irisés arc-en-ciel, petit noyau doré qui brille au centre, deux yeux blancs. |
| `scorbrase.png` | Insectes · feu | Dents Rouges | Un scarabée-scorpion rouge sombre à carapace de roche, queue recourbée terminée par une braise incandescente, pinces épaisses, fentes orange lumineuses. |
| `palmisseau.png` | Ailés · air | palmeraie | Un petit oiseau dodu aux ailes en palmes vertes et dorées, longue queue en éventail, ventre crème, yeux noirs vifs, plumes du front lumineuses. |
| `oaselia.png` | Flores · plante | palmeraie | Une fleur d'eau qui marche sur des racines fines, grande corolle turquoise et blanche, cœur lumineux, gouttes d'eau scintillantes sur ses pétales, feuilles rondes en bras. |
| `sirocombre.png` | Esprits · esprit | oued | Un esprit de tourbillon de poussière en forme d'entonnoir, très large en haut et pointu en bas, spirales de sable ocre et violet, petits cailloux qui tournent autour, un masque de pierre blanc avec deux yeux lumineux mauves au centre. |

## Ce que je vérifie avant d'intégrer

- La créature ressemble à sa description et ne ressemble à aucune créature connue d'un autre jeu ou film.
- Elle reste lisible en 32 à 64 px sur la carte.
- Les couleurs restent proches de l'élément (feu chaud, esprit pâle, poison vert-jaune…).
