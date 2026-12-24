extends RefCounted
## Les parties sauvegardées : une par classe, dans user://parties/<classe>.json (aventurier, position, quêtes…).
## Au lancement du jeu, chaque partie est copiée dans user://secours/ (les cinq dernières copies sont gardées),
## une partie illisible est mise de côté au lieu d'être écrasée, et l'ancienne partie unique
## (user://sauvegarde.json) devient la partie de sa classe : copiée, jamais déplacée ni modifiée.

const Apparence = preload("res://scripts/apparence.gd")
const VERSION := 1
const COPIES := 5    # copies de secours gardées par partie, la plus récente en « -1 »
## Le dossier de travail : user:// pour le jeu, un bac à sable pour les tests et les captures.
static var racine := "user://"
## Vrai pendant les essais et les captures : la vraie partie du joueur n'est jamais écrasée.
static var muette := false


static func _chemin(sous: String) -> String:
	return ProjectSettings.globalize_path(racine + sous)


static func fichier(classe: String) -> String:
	return _chemin("parties/%s.json" % classe)


## Toutes les parties lisibles, la plus récente d'abord, chacune avec sa classe (« _classe »). Une partie d'une
## version plus récente du jeu est marquée « _trop_recente » : on la montre, on ne la charge pas, on ne l'écrase pas.
static func parties() -> Array:
	var l: Array = []
	var dossier := _chemin("parties")
	if not DirAccess.dir_exists_absolute(dossier):
		return l
	for f in DirAccess.get_files_at(dossier):
		if not f.ends_with(".json"):
			continue
		var d := _lire_fichier(dossier.path_join(f))
		if d.is_empty():
			continue
		d["_classe"] = f.get_basename()
		d["_trop_recente"] = int(d.get("version", 0)) > VERSION
		l.append(d)
	l.sort_custom(func(a, b): return str(a.get("date", "")) > str(b.get("date", "")))
	return l


## La partie d'une classe, prête à jouer ({} si elle n'existe pas, est illisible ou vient d'une version plus récente).
static func lire(classe: String) -> Dictionary:
	var d := _lire_fichier(fichier(classe))
	return {} if d.is_empty() or int(d.get("version", 0)) > VERSION else d


static func ecrire(donnees: Dictionary) -> bool:
	if muette:
		return true
	var chemin := fichier(str(donnees.get("apparence", {}).get("classe", "aventurier")))
	if int(_lire_fichier(chemin).get("version", 0)) > VERSION:
		return false    # une partie d'une version plus récente du jeu : on ne l'écrase pas
	DirAccess.make_dir_recursive_absolute(chemin.get_base_dir())
	var d := donnees.duplicate(true)
	d.erase("_classe")
	d.erase("_trop_recente")
	d["version"] = VERSION
	d["date"] = Time.get_datetime_string_from_system()
	var tmp := chemin + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(d, "\t"))
	f.close()
	# Écriture en deux temps : une panne pendant l'écriture n'abîme pas l'ancienne sauvegarde.
	return DirAccess.rename_absolute(tmp, chemin) == OK


## Remonte une partie d'une ancienne version jusqu'à celle du jeu, une étape par version.
static func migrer(d: Dictionary) -> Dictionary:
	# Version 0 vers 1 : les toutes premières parties n'avaient pas de numéro ; rien d'autre ne change.
	d["version"] = VERSION
	return d


## Au lancement du jeu (jamais pendant un essai) : l'ancienne partie unique rejoint la place de sa classe, une partie
## illisible est mise de côté, et chaque partie est copiée dans secours/. Rend les messages à montrer au joueur.
static func preparer() -> Array:
	var messages: Array = []
	DirAccess.make_dir_recursive_absolute(_chemin("parties"))
	DirAccess.make_dir_recursive_absolute(_chemin("secours"))
	var ancien := _chemin("sauvegarde.json")
	if FileAccess.file_exists(ancien):
		var d := _lire_fichier(ancien)
		if d.is_empty():
			if not FileAccess.file_exists(_chemin("secours/illisible-ancienne.json")):
				DirAccess.copy_absolute(ancien, _chemin("secours/illisible-ancienne.json"))
				messages.append("L'ancienne sauvegarde est illisible : elle reste à sa place, et une copie est gardée dans « secours ».")
		elif not FileAccess.file_exists(fichier(str(d["apparence"].get("classe", "aventurier")))):
			var classe := str(d["apparence"].get("classe", "aventurier"))
			DirAccess.copy_absolute(ancien, fichier(classe))
			messages.append("Ta partie avec %s a maintenant sa place, celle %s. L'ancien fichier reste intact." % [d["apparence"].get("nom", "ton aventurier"), de_la_classe(classe)])
	var date := Time.get_datetime_string_from_system().replace(":", "-")
	for f in DirAccess.get_files_at(_chemin("parties")):
		if not f.ends_with(".json"):
			continue
		var classe := f.get_basename()
		var chemin := _chemin("parties/" + f)
		if _lire_fichier(chemin).is_empty():
			DirAccess.rename_absolute(chemin, _chemin("secours/illisible-%s-%s.json" % [classe, date]))
			messages.append("La partie %s était illisible : elle est mise de côté dans « secours », jamais écrasée." % de_la_classe(classe))
			continue
		for i in range(COPIES - 1, 0, -1):    # les copies reculent d'un cran ; la plus vieille tombe
			if FileAccess.file_exists(_chemin("secours/%s-%d.json" % [classe, i])):
				DirAccess.rename_absolute(_chemin("secours/%s-%d.json" % [classe, i]), _chemin("secours/%s-%d.json" % [classe, i + 1]))
		DirAccess.copy_absolute(chemin, _chemin("secours/%s-1.json" % classe))
	return messages


static func nom_classe(classe: String) -> String:
	for c in Apparence.CLASSES:
		if c[0] == classe:
			return str(c[1])
	return classe


## « du paladin », « de l'archer » : pour les phrases.
static func de_la_classe(classe: String) -> String:
	var n := nom_classe(classe).to_lower()
	return ("de l'" if n.left(1) in ["a", "e", "i", "o", "u", "é", "è"] else "du ") + n


static func _lire_fichier(chemin: String) -> Dictionary:
	if not FileAccess.file_exists(chemin):
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(chemin))
	if typeof(d) != TYPE_DICTIONARY or not d.has("apparence"):
		return {}
	return migrer(d) if int(d.get("version", 0)) < VERSION else d
