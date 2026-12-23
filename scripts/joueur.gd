extends Node2D
## L'aventurier : déplacement libre au WASD (ou aux flèches), collisions sur la grille de l'île.

const Personnage = preload("res://scripts/personnage.gd")
const VITESSE := 110.0
var bonus_vitesse := 1.0   # lien fort des Ailés : +20 %

var ile
var donnees: Dictionary
var perso
var bloque := false
var _foulee := 30.0         # distance depuis le dernier pas entendu
## Marche automatique vers une quête : la suite des points à atteindre, en pixels.
var chemin := PackedVector2Array()
var annule := false          # une touche de direction a interrompu la marche automatique
var _coince := 0.0


var monture: Sprite2D = null    # le chameau, quand l'aventurier est en selle
var _bercement := 0.0


## En selle : le chameau sous l'aventurier, qui monte d'un cran ; à pied : on le range.
func monter(oui: bool) -> void:
	if oui and monture == null:
		monture = Sprite2D.new()
		monture.texture = ImageTexture.create_from_image(Image.load_from_file(ProjectSettings.globalize_path("res://assets/decor/chameau.png")))
		monture.position = Vector2(0, -26)
		monture.scale = Vector2(1.5, 1.5)
		monture.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(monture)
		move_child(monture, 0)
		perso.position.y = -26
	elif not oui and monture != null:
		monture.queue_free()
		monture = null
		perso.position.y = 0


func _ready() -> void:
	perso = Personnage.new()
	add_child(perso)
	perso.appliquer(donnees)


func _process(delta: float) -> void:
	var dir := Vector2.ZERO
	if bloque:
		perso.marche = false
		return
	# Actions de l'autoload Touches : la touche choisie par le joueur, ou la flèche.
	if Input.is_action_pressed("haut"):
		dir.y -= 1
	if Input.is_action_pressed("bas"):
		dir.y += 1
	if Input.is_action_pressed("gauche"):
		dir.x -= 1
	if Input.is_action_pressed("droite"):
		dir.x += 1
	if dir != Vector2.ZERO and not chemin.is_empty():
		chemin.clear()
		annule = true
	if dir == Vector2.ZERO and not chemin.is_empty():
		var vers := chemin[0] - position
		if vers.length() < 6.0:
			chemin.remove_at(0)
			_coince = 0.0
		else:
			dir = vers.normalized()
	var avant := position
	perso.marche = dir != Vector2.ZERO
	if perso.marche:
		if absf(dir.x) > absf(dir.y):
			perso.direction = 3 if dir.x > 0.0 else 1
		else:
			perso.direction = 2 if dir.y > 0.0 else 0
		if monture != null:
			# Le chameau regarde où il va, et tangue à chaque pas.
			if dir.x != 0.0:
				monture.flip_h = dir.x < 0.0
			_bercement += delta * 9.0
			perso.position.y = -26 + sin(_bercement) * 1.5
		var dep := dir.normalized() * VITESSE * bonus_vitesse * delta
		var np := position + Vector2(dep.x, 0)
		if _libre(np):
			position = np
		np = position + Vector2(0, dep.y)
		if _libre(np):
			position = np
		_foulee += dep.length()
		if _foulee > 38.0:
			_foulee = 0.0
			Style.pas(_genre_sol())
	else:
		_foulee = 30.0
	# Coincé contre un coin pendant la marche automatique : on saute au point suivant.
	if not chemin.is_empty() and position.distance_to(avant) < 0.2:
		_coince += delta
		if _coince > 0.4:
			_coince = 0.0
			chemin.remove_at(0)


## Le bruit du pas selon le sol sous les pieds.
func _genre_sol() -> String:
	var s: int = ile.sol_px(position)
	if s in [ile.Sol.PAVE, ile.Sol.ROCHE, ile.Sol.ROCHE_VOLC, ile.Sol.PONTON]:
		return "dur"
	return "doux"


func _libre(p: Vector2) -> bool:
	for o in [Vector2(-8, -6), Vector2(8, -6), Vector2(-8, 0), Vector2(8, 0)]:
		if not ile.marchable_px(p + o):
			return false
	return true
