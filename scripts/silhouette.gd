extends RefCounted
## La silhouette d'une région : sa forme sur la carte d'Héréga (assets/decor/carte_herega.png), mise aux
## dimensions de la région en cases. Chaque case vaut DEDANS (la région), MER (le fond de la carte : la mer)
## ou TERRE (une autre région : un bord naturel, falaise, dunes ou forêt, selon la région).

enum { MER, DEDANS, TERRE }
const CARTE := "res://assets/decor/carte_herega.png"
const FOND := Color8(192, 178, 142)    # la mer, sur la carte


## couleur : celle de la région sur la carte ; cadre : le rectangle (en pixels de carte) à mettre aux dimensions w × h.
static func masque(couleur: Color, cadre: Rect2i, w: int, h: int) -> PackedByteArray:
	var img := Image.load_from_file(ProjectSettings.globalize_path(CARTE))
	var m := PackedByteArray()
	m.resize(w * h)
	for y in h:
		for x in w:
			var px := cadre.position.x + int((x + 0.5) * cadre.size.x / float(w))
			var py := cadre.position.y + int((y + 0.5) * cadre.size.y / float(h))
			m[y * w + x] = _case(img, couleur, px, py)
	return m


## Une case de la carte : dedans si un pixel voisin a la couleur (les pointillés des frontières comptent dedans).
static func _case(img: Image, couleur: Color, px: int, py: int) -> int:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var x := clampi(px + dx, 0, img.get_width() - 1)
			var y := clampi(py + dy, 0, img.get_height() - 1)
			if _proche(img.get_pixel(x, y), couleur, 0.14):
				return DEDANS
	return MER if _proche(img.get_pixel(clampi(px, 0, img.get_width() - 1), clampi(py, 0, img.get_height() - 1)), FOND, 0.08) else TERRE


static func _proche(a: Color, b: Color, seuil: float) -> bool:
	return absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b) < seuil
