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


func _ready() -> void:
	perso = Personnage.new()
	add_child(perso)
	perso.appliquer(donnees)


func _process(delta: float) -> void:
	var dir := Vector2.ZERO
	if bloque:
		perso.marche = false
		return
	if Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		dir.y -= 1
	if Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		dir.y += 1
	if Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir.x -= 1
	if Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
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
