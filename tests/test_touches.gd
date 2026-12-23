extends SceneTree
## Test des commandes : godot --headless --path . -s tests/test_touches.gd (code 1 si échec). Remet les touches par défaut.
func _init() -> void:
	await process_frame
	var T = root.get_node("Touches")
	var err := 0
	T.par_defaut()
	if T.nom("parler") != "E": err += 1; print("nom parler ", T.nom("parler"))
	var ech: String = T.changer("parler", KEY_F)
	if T.touche("parler") != KEY_F or ech != "": err += 1; print("changer F")
	ech = T.changer("parler", KEY_J)
	if T.touche("parler") != KEY_J or T.touche("journal") != KEY_F or ech != "Journal des quêtes": err += 1; print("échange ", ech)
	if T.changer("parler", KEY_ESCAPE) != "" or T.touche("parler") != KEY_J: err += 1; print("réservée")
	if T.texte("{parler} : agir") != "J : agir": err += 1; print("texte ", T.texte("{parler} : agir"))
	var ev := InputEventKey.new(); ev.physical_keycode = KEY_J; ev.pressed = true
	if not T.appui(ev, "parler") or not ev.is_action("parler"): err += 1; print("appui")
	var f := InputEventKey.new(); f.keycode = KEY_UP; f.pressed = true
	if not f.is_action("haut"): err += 1; print("flèche")
	T.par_defaut()
	if T.touche("parler") != KEY_E or T.touche("journal") != KEY_J: err += 1; print("défaut")
	print("TOUCHES_ERREURS=", err)
	quit(err)
