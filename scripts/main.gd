extends Node
## Point d'entrée : menu de création, puis La Hurlante.
## Outils de vérification (après « -- ») :
##   --carte <fichier.png>             exporte la carte de l'île
##   --capture-creation <fichier.png>  capture le menu de création
##   --capture-monde <fichier.png>     capture le départ à Ambiosse

const Ile = preload("res://scripts/ile.gd")
const Monde = preload("res://scripts/monde.gd")
const Creation = preload("res://scripts/creation.gd")
const Apparence = preload("res://scripts/apparence.gd")


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if "--carte" in args:
		var ile = Ile.new()
		ile.generer(7)
		ile.image_reduite(4).save_png(args[args.find("--carte") + 1])
		get_tree().quit()
		return
	if "--capture-creation" in args:
		_ouvrir_creation()
		for cle in ["classe", "sexe", "coiffure", "fantaisie", "style"]:
			var n := args.find("--" + cle)
			if n >= 0:
				var c = get_child(0)
				c.d[cle] = args[n + 1]
				c.apercu.montrer(c.d)
		await _capturer(args[args.find("--capture-creation") + 1])
		return
	if "--capture-menu" in args:
		var mm = _lancer_monde(Apparence.defaut())
		get_window().size = Vector2i(1600, 900)
		mm.hud.basculer_menu()
		await _capturer(args[args.find("--capture-menu") + 1])
		return
	if "--capture-monde" in args:
		var d: Dictionary = Apparence.defaut()
		d["classe"] = "archer"
		d["fantaisie"] = "oreilles_elfiques"
		_lancer_monde(d)
		await _capturer(args[args.find("--capture-monde") + 1])
		return
	if "--capture-dialogue" in args:
		var d: Dictionary = Apparence.defaut()
		var m = _lancer_monde(d)
		for i in 10:
			await get_tree().process_frame
		var h = m.habitants[0]
		m.joueur.position = h.position + Vector2(0, 30)
		m.parler(h)
		m.dialogue._dire("Bonjour ! Pourquoi les Exilés ont-ils quitté l'Illgarde ?")
		var attente := 0.0
		while m.dialogue.en_cours and attente < 80.0:
			await get_tree().create_timer(0.5).timeout
			attente += 0.5
		await _capturer(args[args.find("--capture-dialogue") + 1])
		return
	_ouvrir_creation()


func _ouvrir_creation() -> void:
	var c = Creation.new()
	c.termine.connect(func(d: Dictionary):
		c.queue_free()
		_lancer_monde(d))
	add_child(c)


func _lancer_monde(d: Dictionary):
	var m = Monde.new()
	add_child(m)
	m.preparer(d)
	return m


func _capturer(chemin: String) -> void:
	for i in 30:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(chemin)
	get_tree().quit()
