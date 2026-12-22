extends Node2D
## Aventurier LPC : une pile de couches (planches de marche 9 × 4 images de 64 px),
## recolorées par le shader de palette. Les pieds sont à l'origine.

const Apparence = preload("res://scripts/apparence.gd")
const SHADER = preload("res://scripts/palette.gdshader")
const IMG := 64

static var catalogue: Dictionary = {}
static var textures: Dictionary = {}

var couches: Array = []
var direction := 2  # 0 haut, 1 gauche, 2 bas, 3 droite (ordre des rangées LPC)
var marche := false
var t := 0.0


static func _charger_catalogue() -> void:
	if catalogue.is_empty():
		var f := FileAccess.open("res://assets/lpc/catalogue.json", FileAccess.READ)
		catalogue = JSON.parse_string(f.get_as_text())


static func _texture(chemin: String) -> Texture2D:
	if not textures.has(chemin):
		# Chargement direct du PNG : pas besoin de l'importateur de l'éditeur.
		var img := Image.load_from_file(ProjectSettings.globalize_path(chemin))
		textures[chemin] = ImageTexture.create_from_image(img)
	return textures[chemin]


func appliquer(d: Dictionary) -> void:
	_charger_catalogue()
	for c in couches:
		c.queue_free()
	couches.clear()
	var sexe: String = d["sexe"]
	var pieces: Dictionary = catalogue["pieces"]
	var palettes: Dictionary = catalogue["palettes"]
	var liste: Array = []  # [z, fichier, materiaux, cibles]
	for e in Apparence.recette(d):
		var pid: String = e[0]
		if not pieces.has(pid):
			continue
		var p: Dictionary = pieces[pid]
		var parSexe: Dictionary = p["couches"]
		if not parSexe.has(sexe):
			continue
		var var_nom := ""
		var cibles: Array = []
		if e[1] is String:
			var spec: String = e[1]
			if spec == "@cheveux":
				var_nom = Apparence.variante(p["variantes"], d["cheveux"], "white")
			elif spec.begins_with("@"):
				var_nom = Apparence.variante(p["variantes"], spec.substr(1), "brown")
			else:
				var_nom = spec
		else:
			cibles = e[1]
		for c in parSexe[sexe]:
			var fichier: String = c["fichier"]
			fichier = fichier.replace("{v}", var_nom)
			liste.append([float(c["z"]), fichier, p["materiaux"], cibles])
	liste.sort_custom(func(a, b): return a[0] < b[0])
	for e in liste:
		var s := Sprite2D.new()
		s.texture = _texture(e[1])
		s.hframes = 9
		s.vframes = 4
		s.centered = false
		s.offset = Vector2(-IMG / 2, -IMG + 2)
		var mats: Array = e[2]
		var cibles: Array = e[3]
		if not cibles.is_empty() and not mats.is_empty():
			var m := ShaderMaterial.new()
			m.shader = SHADER
			for k in mini(2, mats.size()):
				var mat: String = mats[k][0]
				var base: String = mats[k][1]
				var cible: String = cibles[k] if k < cibles.size() else base
				var pal: Dictionary = palettes[mat]
				var cle_pal := mat
				if not pal.has(cible):
					# Cible d'un autre matériau (ex. cornes en ivoire) : chercher dans toutes les palettes.
					for autre in palettes:
						if palettes[autre].has(cible):
							cle_pal = autre
							break
				var src: Array = pal[base]
				var dst: Array = palettes[cle_pal].get(cible, src)
				var a := PackedColorArray()
				var b := PackedColorArray()
				for i in 8:
					a.append(Color(src[mini(i, src.size() - 1)]))
					b.append(Color(dst[mini(i, dst.size() - 1)]))
				var n: int = mini(src.size(), dst.size())
				m.set_shader_parameter("src%d" % (k + 1), a)
				m.set_shader_parameter("dst%d" % (k + 1), b)
				m.set_shader_parameter("n%d" % (k + 1), n)
			s.material = m
		add_child(s)
		couches.append(s)
	_image()


func _process(delta: float) -> void:
	if marche:
		t += delta
	else:
		t = 0.0
	_image()


func _image() -> void:
	var f := 0
	if marche:
		f = 1 + int(t * 10.0) % 8
	for s in couches:
		s.frame = direction * 9 + f
