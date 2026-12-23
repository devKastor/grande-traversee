# Évaluation : LDtk pour dessiner Ambiosse à la main

*Tâche 10 de la feuille de route, décembre 2026.*

## Les outils

| Outil | Licence | État | Compatible |
|---|---|---|---|
| [LDtk](https://github.com/deepnight/ldtk) (éditeur de niveaux 2D, par l'auteur de *Dead Cells*) | MIT | actif (dernière version publiée 1.5.3, code mis à jour en novembre 2026) | tuiles de 32 px, couches automatiques par règles |
| [godot-ldtk-importer](https://github.com/heygleeson/godot-ldtk-importer) (heygleeson) | MIT | version 2.0.1, faite pour Godot 4.3 et LDtk 1.5.3 | importe un fichier `.ldtk` en `TileMapLayer` et en entités |

Les deux licences sont libres et compatibles avec la GPL-3.0 du jeu.

## Ce que ça apporterait

- **Un village dessiné case par case.** Ambiosse est aujourd'hui posé par le code : maisons alignées, place pavée, quai. Dans LDtk, on placerait chaque maison, chaque clôture, chaque fleur, avec les tuiles LPC qu'on a déjà.
- **Les habitants et les objets placés à la main.** LDtk gère des « entités » (Maëlle, un tonneau, un objet de quête) avec leurs propriétés ; l'importateur les transforme en nœuds Godot.
- **Plus tard, les intérieurs** (Halle, chapelle, maisons) et les villes de l'Illgarde.

## Ce que ça coûterait

- **Un mélange à prévoir.** Le reste de La Hurlante est généré (biomes, volcan, relief). Il faudrait « tamponner » le village dessiné par-dessus l'île générée, et garder les cases bloquantes (`deco`, `pied`) en accord avec le dessin.
- **Deux façons de poser le terrain.** Le jeu utilise une grille double (coins) pour raccorder les sols. Les couches automatiques de LDtk peuvent faire la même chose, mais il faudra réécrire les règles une fois.
- **Un éditeur à installer chez l'auteur** (application de bureau). Je ne l'installe pas moi-même : c'est un outil pour dessiner, il sert à la personne qui dessine.

## Recommandation

1. **Pas maintenant pour l'île entière.** La génération tient et se change vite.
2. **Oui pour Ambiosse et les intérieurs, quand l'auteur voudra dessiner lui-même.** Il installe LDtk ; j'ajoute l'importateur dans `addons/` et le « tampon » du village sur l'île (une tâche de taille moyenne).
3. Pour les villes de l'Illgarde, décider au moment de les bâtir : dessinées dans LDtk ou générées comme La Hurlante.

## Pour l'auteur

Si tu veux dessiner Ambiosse : installe LDtk depuis https://ldtk.io, crée un projet avec une grille de 32 px, et dis-le-moi. Je prépare le tampon et les tuiles LPC dans le bon format.
