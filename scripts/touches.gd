extends Node
## Les commandes du jeu (autoload « Touches »). Chaque action est liée à une touche par son
## emplacement physique : W A S D sont les mêmes quatre touches sur un clavier AZERTY (Z Q S D)
## ou QWERTZ. Le nom affiché suit la disposition du joueur. Le joueur peut tout changer
## (menu → Commandes) ; ses choix vont dans user://options.cfg, section « touches ».
## Échap (menu, fermer) et les flèches (marche) restent fixes.

signal change

const FICHIER := "user://options.cfg"
## [action, libellé, touche physique par défaut]
const ACTIONS := [
	["haut", "Marcher vers le haut", KEY_W],
	["gauche", "Marcher vers la gauche", KEY_A],
	["bas", "Marcher vers le bas", KEY_S],
	["droite", "Marcher vers la droite", KEY_D],
	["parler", "Parler, agir, continuer", KEY_E],
	["journal", "Journal des quêtes", KEY_J],
	["sac", "Sac", KEY_I],
	["aventurier", "Fiche et équipe", KEY_C],
	["bestiaire", "Bestiaire", KEY_B],
	["plan", "Plan de l'île", KEY_M],
	["quete", "Changer de quête suivie", KEY_T],
	["aller", "Marcher seul vers la quête", KEY_G],
	["monture", "Monter sur ton chameau, ou en descendre", KEY_R],
]
const FLECHES := {"haut": KEY_UP, "bas": KEY_DOWN, "gauche": KEY_LEFT, "droite": KEY_RIGHT}
## Touches qu'on ne peut pas prendre : elles ont déjà un rôle fixe.
const RESERVEES := [KEY_ESCAPE, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_TAB, KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]

var _touches: Dictionary = {}   # action -> touche physique


func _ready() -> void:
	for a in ACTIONS:
		_touches[a[0]] = a[2]
	var cfg := ConfigFile.new()
	if cfg.load(FICHIER) == OK:
		for a in ACTIONS:
			var k: int = int(cfg.get_value("touches", a[0], a[2]))
			if k > 0 and not k in RESERVEES:
				_touches[a[0]] = k
	_appliquer()


func touche(action: String) -> int:
	return int(_touches.get(action, KEY_NONE))


## Le nom de la touche tel qu'il est écrit sur le clavier du joueur (W devient Z en AZERTY).
func nom(action: String) -> String:
	return nom_touche(touche(action))


static func nom_touche(physique: int) -> String:
	if physique == KEY_NONE:
		return "—"
	var k: int = KEY_NONE
	if DisplayServer.get_name() != "headless":
		k = DisplayServer.keyboard_get_label_from_physical(physique)
	if k == KEY_NONE:
		k = physique
	var s := OS.get_keycode_string(k)
	return {"Space": "Espace", "Escape": "Échap", "Tab": "Tab", "Enter": "Entrée", "Shift": "Maj", "Ctrl": "Ctrl",
		"Alt": "Alt", "BackSpace": "Retour", "Delete": "Suppr", "Insert": "Inser", "Home": "Début", "End": "Fin",
		"PageUp": "Pg préc", "PageDown": "Pg suiv", "CapsLock": "Verr Maj"}.get(s, s)


## Vrai si cet événement est l'appui (sans répétition) sur la touche de l'action.
func appui(event: InputEvent, action: String) -> bool:
	return event is InputEventKey and event.is_pressed() and not event.is_echo() \
		and event.physical_keycode == touche(action)


## Remplace {action} par le nom de sa touche : « Appuie sur {parler} » → « Appuie sur E ».
func texte(t: String) -> String:
	if not "{" in t:
		return t
	for a in ACTIONS:
		t = t.replace("{%s}" % a[0], nom(a[0]))
	return t


## Lie l'action à une touche. Si une autre action l'avait, elles échangent leurs touches.
## Renvoie le libellé de l'action échangée, ou "".
func changer(action: String, physique: int) -> String:
	if physique in RESERVEES or not _touches.has(action):
		return ""
	var echange := ""
	var ancienne := touche(action)
	for a in ACTIONS:
		if a[0] != action and touche(a[0]) == physique:
			_touches[a[0]] = ancienne
			echange = a[1]
	_touches[action] = physique
	_appliquer()
	_sauver()
	return echange


func par_defaut() -> void:
	for a in ACTIONS:
		_touches[a[0]] = a[2]
	_appliquer()
	_sauver()


## Recrée les actions de l'InputMap : la touche choisie, plus la flèche pour la marche.
func _appliquer() -> void:
	for a in ACTIONS:
		if InputMap.has_action(a[0]):
			InputMap.action_erase_events(a[0])
		else:
			InputMap.add_action(a[0])
		var ev := InputEventKey.new()
		ev.physical_keycode = touche(a[0])
		InputMap.action_add_event(a[0], ev)
		if FLECHES.has(a[0]):
			var f := InputEventKey.new()
			f.keycode = FLECHES[a[0]]
			InputMap.action_add_event(a[0], f)
	change.emit()


func _sauver() -> void:
	var cfg := ConfigFile.new()
	cfg.load(FICHIER)
	for a in ACTIONS:
		cfg.set_value("touches", a[0], touche(a[0]))
	cfg.save(FICHIER)
