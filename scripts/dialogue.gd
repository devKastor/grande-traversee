extends PanelContainer
## Conversation avec un habitant. L'IA locale joue le personnage, à partir du lore d'Héréga
## et de sa fiche (donnees/pnj.json). Sans IA, l'habitant répond par ses répliques de secours.
## La mémoire de chaque habitant est gardée dans user://pnj/<id>.json.

signal ferme

const Ollama = preload("res://scripts/ollama.gd")
const MEMOIRE := 16

var ollama
var lore := ""
var pnj: Dictionary
var joueur: Dictionary
var historique: Array = []
var lignes: Array = []
var en_cours := false
var secours_i := 0
var titre: Label
var journal: RichTextLabel
var saisie: LineEdit
var aide: Label


func _ready() -> void:
	ollama = Ollama.new()
	add_child(ollama)
	ollama.morceau.connect(_morceau)
	ollama.fini.connect(_fini)
	ollama.prechauffer()
	lore = FileAccess.get_file_as_string("res://donnees/lore.txt")

	set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	offset_top = -250
	offset_left = 24
	offset_right = -24
	offset_bottom = -16
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.13, 0.1, 0.08, 0.93)
	style.border_color = Color("b8924a")
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(14)
	add_theme_stylebox_override("panel", style)
	var col := VBoxContainer.new()
	add_child(col)
	titre = Label.new()
	titre.add_theme_font_size_override("font_size", 20)
	titre.add_theme_color_override("font_color", Color("e8c27a"))
	col.add_child(titre)
	journal = RichTextLabel.new()
	journal.bbcode_enabled = true
	journal.scroll_following = true
	journal.size_flags_vertical = Control.SIZE_EXPAND_FILL
	journal.add_theme_color_override("default_color", Color("f3e6c4"))
	journal.add_theme_font_size_override("normal_font_size", 17)
	journal.add_theme_font_size_override("bold_font_size", 17)
	col.add_child(journal)
	saisie = LineEdit.new()
	saisie.placeholder_text = "Écris ce que tu dis, puis Entrée"
	saisie.max_length = 200
	saisie.text_submitted.connect(_dire)
	col.add_child(saisie)
	aide = Label.new()
	aide.text = "Entrée : parler · Échap : partir"
	aide.add_theme_font_size_override("font_size", 13)
	aide.add_theme_color_override("font_color", Color("b8a888"))
	col.add_child(aide)
	visible = false


func ouvrir(p: Dictionary, j: Dictionary) -> void:
	pnj = p
	joueur = j
	historique = _charger()
	lignes.clear()
	titre.text = "%s — %s" % [p["nom"], p["role"]]
	var salut: String = p["salut"]
	if not historique.is_empty():
		salut = "Ah, te revoilà, %s." % j["nom"]
	lignes.append([p["nom"], salut])
	_afficher()
	visible = true
	saisie.text = ""
	saisie.grab_focus()


func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event.is_pressed() and event is InputEventKey and event.keycode == KEY_ESCAPE:
		fermer()
		get_viewport().set_input_as_handled()


func _input(event: InputEvent) -> void:
	if visible and event.is_pressed() and event is InputEventKey and event.keycode == KEY_ESCAPE:
		fermer()
		get_viewport().set_input_as_handled()


func fermer() -> void:
	visible = false
	saisie.release_focus()
	ferme.emit()


func _dire(txt: String) -> void:
	txt = txt.strip_edges()
	if en_cours or txt == "":
		return
	saisie.text = ""
	lignes.append([joueur["nom"], txt])
	historique.append({"role": "user", "content": txt})
	lignes.append([pnj["nom"], "…"])
	_afficher()
	en_cours = true
	var messages: Array = [{"role": "system", "content": _consigne()}]
	messages.append_array(historique.slice(maxi(0, historique.size() - 10)))
	ollama.demander(messages)


func _morceau(t: String) -> void:
	lignes[-1][1] = _nettoyer(t) + " …"
	_afficher()


func _fini(t: String, ok: bool) -> void:
	en_cours = false
	var rep := _nettoyer(t)
	if not ok or rep == "":
		var sec: Array = pnj["secours"]
		rep = str(sec[secours_i % sec.size()])
		secours_i += 1
		aide.text = "IA locale injoignable : réplique toute faite · Entrée : parler · Échap : partir"
	else:
		aide.text = "Entrée : parler · Échap : partir"
	lignes[-1][1] = rep
	historique.append({"role": "assistant", "content": rep})
	_sauver()
	_afficher()


func _nettoyer(t: String) -> String:
	t = t.strip_edges()
	for prefixe in [pnj["nom"] + " :", pnj["nom"] + ":", "**" + pnj["nom"] + "** :"]:
		if t.begins_with(prefixe):
			t = t.substr(prefixe.length()).strip_edges()
	if t.begins_with("\"") and t.ends_with("\"") and t.length() > 1:
		t = t.substr(1, t.length() - 2)
	return t


func _afficher() -> void:
	var s := ""
	for l in lignes.slice(maxi(0, lignes.size() - 8)):
		var couleur := "e8c27a" if l[0] == pnj.get("nom", "") else "9fc2e8"
		s += "[b][color=#%s]%s :[/color][/b] %s\n" % [couleur, l[0], str(l[1]).replace("[", "(")]
	journal.text = s


func _consigne() -> String:
	return lore + """

# Ton rôle
Tu es %s, %s, à Ambiosse.
Caractère : %s
Ce qui te fait vivre : %s
Ton quotidien : %s

# La personne devant toi
%s, %s, un aventurier qui vient d'arriver à Ambiosse pour commencer son voyage dans Héréga.

# Règles
- Réponds toujours en français, en 1 à 3 phrases courtes, avec ta propre voix. Tutoie le voyageur.
- Tu vis dans Héréga, monde médiéval fantastique : tu ne connais rien du monde moderne. Ne dis jamais que tu es une IA ou un personnage de jeu.
- Tu ne sais pas qui a ouvert la Brèche.
- Si on te demande une chose que tu ignores, dis-le simplement ; n'invente pas de grands faits sur le monde.
- Tu peux parler de ce qui te fait vivre et demander de l'aide au voyageur.
- N'écris que ta réplique, sans ton nom devant.""" % [pnj["nom"], pnj["role"], pnj["personnalite"],
		pnj["raison"], pnj["quotidien"], joueur["nom"], joueur.get("classe_nom", joueur["classe"])]


func _fichier() -> String:
	return "user://pnj/%s.json" % pnj["id"]


func _charger() -> Array:
	if not FileAccess.file_exists(_fichier()):
		return []
	var d = JSON.parse_string(FileAccess.get_file_as_string(_fichier()))
	return d if d is Array else []


func _sauver() -> void:
	DirAccess.make_dir_recursive_absolute("user://pnj")
	var f := FileAccess.open(_fichier(), FileAccess.WRITE)
	f.store_string(JSON.stringify(historique.slice(maxi(0, historique.size() - MEMOIRE))))
