# Contribuer / Contributing

*[English below](#english)*

Merci de vouloir aider ! Les idées sont les bienvenues, tant qu'elles servent la direction du jeu.

## La direction (ce qui ne change pas)

1. **On devient fort en voyageant.** Toute mécanique doit pousser à explorer de nouvelles régions.
2. **Les créatures accompagnent l'aventurier**, qui combat lui aussi.
3. **Un jeu respectueux** : aucune tenue sexualisée, aucun corps modifié pour ça ; des personnages pour tout le monde.
4. **Original** : on peut reprendre des mécaniques connues (capture, tour par tour), jamais le contenu d'un autre jeu (noms, créatures, cartes, images, musique).
5. **L'univers d'Héréga appartient à l'auteur.** Les nouveaux noms, lieux et personnages restent *provisoires* jusqu'à son accord.
6. **Médiéval fantastique, pixel art 32 px, style LPC.**

## Comment aider

- **Une idée ?** Ouvre une *issue* : décris le besoin du joueur avant la solution.
- **Du code ?** Prends une tâche de [`docs/FEUILLE-DE-ROUTE.md`](docs/FEUILLE-DE-ROUTE.md) ou une *issue*, puis propose une *pull request* petite et ciblée.
- **De l'art ?** Seulement des images libres (CC0, CC-BY, CC-BY-SA, OGA-BY, GPL), avec leurs crédits dans `CREDITS-LPC.md`.
- **Les tests** doivent passer avant une *pull request* : `godot --headless --path . -s tests/test_regles.gd`, puis `tests/test_dialogues.gd` et `tests/test_touches.gd` de la même façon. Ils tournent aussi seuls sur GitHub, à chaque poussée et à chaque *pull request*.
- **Godot 4.3**, GDScript. Le code et les commentaires sont en français ; l'anglais est accepté dans les échanges.
- En envoyant une contribution, tu acceptes qu'elle soit publiée sous GPL-3.0 (code) ou sous la licence de l'image (art), et que les éléments d'univers deviennent partie de l'univers d'Héréga (voir `LICENSE-UNIVERS.md`).

---

## English

Thanks for wanting to help! Ideas are welcome as long as they serve the game's direction.

### The direction (non-negotiable)

1. **You grow strong by travelling.** Every mechanic should push players to explore new regions.
2. **Creatures travel with the adventurer**, who fights as well.
3. **Respectful game**: no sexualized outfits, no bodies altered for that purpose; characters for everyone.
4. **Original**: well-known mechanics (catching, turn-based combat) are fine; another game's content (names, creatures, maps, art, music) is not.
5. **The Héréga setting belongs to the author.** New names, places and characters stay *provisional* until approved.
6. **Medieval fantasy, 32 px pixel art, LPC style.**

### How to help

- **An idea?** Open an issue: describe the player's need before the solution.
- **Code?** Pick a task from `docs/FEUILLE-DE-ROUTE.md` or an issue, and send a small, focused pull request.
- **Art?** Free licenses only (CC0, CC-BY, CC-BY-SA, OGA-BY, GPL), credited in `CREDITS-LPC.md`.
- **Tests** must pass before a pull request: `godot --headless --path . -s tests/test_regles.gd`, then `tests/test_dialogues.gd` and `tests/test_touches.gd` the same way. They also run on GitHub, on every push and pull request.
- **Godot 4.3**, GDScript. Code and comments are in French; English is fine in discussions.
- By contributing, you agree your work is published under GPL-3.0 (code) or the art's license, and that setting elements become part of the Héréga setting (see `LICENSE-UNIVERS.md`).
