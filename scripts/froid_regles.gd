extends RefCounted
## Les règles du froid et de la parole donnée (tâche N1), sans affichage : froid.gd les joue, les tests les vérifient.

const HEURE := 12.5              # secondes de jeu : un jour et une nuit durent 300 s, donc 24 heures
const DELAI := 16.0 * HEURE      # « avant seize heures »
const RETARD := 8.0 * HEURE      # tomber de froid : huit heures perdues
const FEUX := 3


## Chaleur perdue par seconde, dehors et loin d'un feu.
static func perte(blizzard: bool, nuit: bool, fourrure: bool, bete_de_feu: bool) -> float:
	return 1.3 * (2.0 if blizzard else 1.0) * (1.25 if nuit else 1.0) * (0.7 if fourrure else 1.0) * (0.8 if bete_de_feu else 1.0)


## Le temps qui reste, en heures de jeu, toujours arrondi vers le haut.
static func heures(secondes: float) -> int:
	return ceili(maxf(0.0, secondes) / HEURE)


## Le délai avance (ou un retard le ronge). Rend vrai si la parole vient d'être rompue.
static func user_delai(etat: Dictionary, secondes: float) -> bool:
	if int(etat.get("parole_feux", 0)) != 1:
		return false
	etat["parole_feux_reste"] = float(etat.get("parole_feux_reste", DELAI)) - secondes
	if float(etat["parole_feux_reste"]) > 0.0:
		return false
	etat["parole_feux"] = 3
	etat.erase("parole_feux_reste")
	return true


## Un feu de plus est rallumé. Rend vrai si c'était le dernier et que la parole est tenue.
static func rallumer(etat: Dictionary, n: int) -> bool:
	if int(etat.get("feu_veille_%d" % n, 0)) == 1:
		return false
	etat["feu_veille_%d" % n] = 1
	etat["feux_allumes"] = int(etat.get("feux_allumes", 0)) + 1
	if int(etat["feux_allumes"]) < FEUX or int(etat.get("parole_feux", 0)) != 1:
		return false
	etat["parole_feux"] = 2
	etat.erase("parole_feux_reste")
	return true
