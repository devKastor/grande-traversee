# L'art peint de la Grande Traversée

*Ce que c'est, comment on le fabrique, ce que ça coûte.*

Le jeu quitte peu à peu le pixel art pour une peinture numérique en 2D : le décor et les créatures d'abord, les menus ensuite, les héros en dernier (décision de l'auteur, 2026-12-24). Les images sont générées par IA, puis détourées, réduites et intégrées par les outils de `outils/higgsfield/`.

## Le modèle choisi

Un banc d'essai a comparé Muse Image 2.0, Z-Image Turbo, Recraft V4.1 et Qwen Image 3 sur la même créature et le même fond. **Muse Image 2.0** l'emporte : il respecte un fond vert uni (détourage propre), la créature est la plus vivante, le fond laisse le sol libre pour le combat, et il coûte 0,01 $ l'image en 2K. Les autres restent disponibles dans l'atelier.

## Les règles du style

- Peinture numérique, lumière de contour douce, couleurs riches, silhouette lisible.
- Faune originale, inspirée des bêtes exotiques d'un monde vivant ; jamais une copie d'une œuvre existante.
- Créatures : vue de trois quarts tournée vers la gauche (le jeu les retourne côté héros), corps entier, fond vert pur, sans ombre ni sol ; corps larges et bas, jamais une colonne lisse dressée.
- Une créature n'a pas à ressembler à son ancienne image : elle est redessinée d'après son texte, sa famille, son élément et sa région.
- Quand deux créatures se ressemblent, on leur impose une silhouette (`FORMES` dans `creatures_hd.py`) : un animal précis, une pose, une palette.
- Les bêtes passées par la Brèche s'effilochent en fils violets et noirs.
- Fonds de combat : 16:9, sans personnage, sol dégagé dans la moitié basse, détails sur les bords et au loin.

## Les outils

| Outil | Rôle |
|---|---|
| `hf.py` | Estimation du prix (gratuite) puis génération, téléchargement dans `sources/hf/` (non versionné), dépense notée. Un plafond par image empêche toute surprise. |
| `creatures_hd.py` | Une créature par fiche de `donnees/creatures.json` → `assets/creatures_hd/<id>.webp` (512 px). |
| `fonds_hd.py` | Un fond par zone, donjon ou intérieur → `assets/fonds_combat/<clé>.webp` (1920 × 1080). |
| `sols_hd.py` | Une texture de sol vue de dessus par type de sol, rendue raccordable → `assets/sols/<sol>.webp` (512 px). |
| `decor_hd.py` | Arbres, sapins, rochers, buissons de la carte, détourés → `assets/decor/<sorte>_<n>.webp`. |
| `heros_hd.py` | Un héros par classe et sexe : face générée, dos et profil tirés de la face par l'édition → `assets/heros_hd/`. |
| `dune_hd.py` | Dune, le chameau sellé, en profil, face et dos. |
| `marche_video.py` | Une pose devient une marche sur place (vidéo Seedance), découpée en 8 images dans un même cadre. |
| `detourer.py` | Retire le fond vert : masque doux, vert retiré des bords, recadrage. |
| `planche.py` | Planche de contrôle pour relire une série d'un coup d'œil. |

La clé de l'API vit dans `.env.local`, ignoré par Git. Lancer depuis la racine : `.venv/bin/python outils/higgsfield/creatures_hd.py`.

## Dans le jeu

- `scripts/bete_hd.gd` : la créature peinte au combat. Elle respire, les ailées et les esprits planent au-dessus de leur ombre, une poussière de la couleur de leur lueur monte autour d'elles ; l'attaque se ramasse puis bondit, étirée.
- Le combat prend le fond peint du lieu (zone, donjon ou maison) ; sans fond peint, il garde la vue de la carte.
- La carte : les créatures y portent leur peinture (`creature.gd`), et les sols des régions peintes passent par `scripts/sols.gdshader` (une case = un texel de la carte des sols, textures mêlées, eau qui bouge, écume) ; le décor se pose par-dessus sur une couche à part.
- Chaque coup fait jaillir une gerbe d'étincelles de la couleur de son élément.
- L'interface : `Style.peint()` découpe `assets/ui/cadre.webp` et `assets/ui/bouton.webp` en neuf morceaux pour tous les panneaux et boutons ; les icônes d'élément sont des médaillons peints (`assets/icones/elements/`).
- Une créature sans image peinte garde son ancien dessin : rien ne casse pendant le chantier.

## Ce que ça a coûté

| Lot | Images | Coût |
|---|---|---|
| Banc d'essai | 7 | 0,09 $ |
| Créatures | 103 + 4 essais | 1,03 $ |
| Fonds de combat | 53 | 0,53 $ |
| Accueil (3 essais) | 3 | 0,03 $ |
| Variété (A2) | 27 | 0,27 $ |
| Interface (A3) : cadres, boutons, médaillons | 16 | 0,11 $ |
| Sols de La Hurlante (A7) | 14 | 0,14 $ |
| Décor de La Hurlante (A7) : arbres, rochers, buisson | 7 | 0,07 $ |
| Maisons, halle et tonneau d'Ambiosse (A7) | 5 | 0,05 $ |
| Héros (A10) : 14 × 3 vues, deux lots, plus Dune | 87 | 0,87 $ |
| Poses de pas (héros et Dune) | 90 | 0,90 $ |
| Marche par vidéo, essai (paladine, profil) | 1 vidéo de 5 s | 0,60 $ |

## Licence des images

Les images peintes ont été générées pour ce projet avec Muse Image 2.0 (Meta), par l'intermédiaire de Higgsfield. Elles suivent la licence de l'univers d'Héréga (voir `LICENSE-UNIVERS.md`), sous réserve des conditions d'utilisation du service. Les images LPC encore en place gardent leurs licences (`CREDITS-LPC.md`).
