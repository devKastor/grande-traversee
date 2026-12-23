extends RefCounted
## Sauvegarde de la partie dans user://sauvegarde.json : aventurier, position, état des quêtes.

const FICHIER := "user://sauvegarde.json"
const VERSION := 1
## Vrai pendant les essais et les captures : la vraie partie du joueur n'est jamais écrasée.
static var muette := false


static func existe() -> bool:
	return FileAccess.file_exists(FICHIER)


static func ecrire(donnees: Dictionary) -> bool:
	if muette:
		return true
	var d := donnees.duplicate(true)
	d["version"] = VERSION
	d["date"] = Time.get_datetime_string_from_system()
	var tmp := FICHIER + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(d, "\t"))
	f.close()
	# Écriture en deux temps : une panne pendant l'écriture n'abîme pas l'ancienne sauvegarde.
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(FICHIER)) == OK


static func lire() -> Dictionary:
	if not existe():
		return {}
	var d = JSON.parse_string(FileAccess.get_file_as_string(FICHIER))
	if typeof(d) != TYPE_DICTIONARY or not d.has("apparence"):
		return {}
	return d
