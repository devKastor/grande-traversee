extends RefCounted
## Le portrait de combat de l'aventurier : peint, à l'image de l'apparence choisie (peau, cheveux, fantaisie, carrure…).
## Sur la carte, l'aventurier reste en pixel art LPC ; en combat, c'est ce portrait qui se bat (choix de l'auteur, 2026-12-25).
## Un portrait sur mesure est gardé dans user://portraits/<clé>.webp ; une même apparence réutilise le même portrait.
## Sans portrait sur mesure : le héros peint de la classe et du sexe (assets/heros_hd/<classe>_<sexe>_face.webp).

const CHAMPS := ["sexe", "classe", "peau", "coiffure", "cheveux", "yeux", "barbe", "tenue", "style", "fantaisie", "carrure", "repeint"]
const DOSSIER := "user://portraits/"
const BASE := "res://assets/heros_hd/%s_%s_face.webp"

static var _cache := {}
static var _en_cours := {}     # clé -> pid du peintre lancé


## La clé d'une apparence : les seuls champs qui changent le portrait (le nom n'en fait pas partie).
static func cle(d: Dictionary) -> String:
	var morceaux: Array = []
	for c in CHAMPS:
		morceaux.append(str(d.get(c, "")))
	return "|".join(morceaux).md5_text().substr(0, 16)


static func chemin(d: Dictionary) -> String:
	return DOSSIER + cle(d) + ".webp"


static func sur_mesure(d: Dictionary) -> bool:
	return FileAccess.file_exists(chemin(d))


## Le portrait à montrer : sur mesure s'il existe, sinon celui de la classe ; null si aucun.
static func texture(d: Dictionary) -> Texture2D:
	var c := chemin(d) if sur_mesure(d) else BASE % [d.get("classe", ""), d.get("sexe", "")]
	if not _cache.has(c):
		var img: Image = null
		if FileAccess.file_exists(c):
			img = Image.load_from_file(ProjectSettings.globalize_path(c))
		_cache[c] = ImageTexture.create_from_image(img) if img else null
	return _cache[c]


## Peindre sur mesure n'est possible que depuis les sources, avec l'outil et une clé locale (jamais dans le jeu distribué).
static func possible() -> bool:
	return FileAccess.file_exists(_python()) and FileAccess.file_exists(_racine() + "/.env.local") \
		and FileAccess.file_exists(_racine() + "/outils/higgsfield/portrait.py")


static func en_cours(d: Dictionary) -> bool:
	var k := cle(d)
	if not _en_cours.has(k):
		return false
	if sur_mesure(d) or not OS.is_process_running(_en_cours[k]):
		_en_cours.erase(k)
		return false
	return true


## Lance la peinture en arrière-plan (environ 0,01 $, quelques secondes) ; le jeu continue pendant ce temps.
static func peindre(d: Dictionary) -> bool:
	if not possible() or sur_mesure(d) or en_cours(d):
		return false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DOSSIER))
	var traits := {}
	for c in CHAMPS:
		traits[c] = d.get(c, "")
	var pid := OS.create_process(_python(), [_racine() + "/outils/higgsfield/portrait.py", JSON.stringify(traits),
		ProjectSettings.globalize_path(chemin(d))])
	if pid <= 0:
		return false
	_en_cours[cle(d)] = pid
	return true


static func _racine() -> String:
	return ProjectSettings.globalize_path("res://").trim_suffix("/")


static func _python() -> String:
	return _racine() + "/.venv/bin/python"
