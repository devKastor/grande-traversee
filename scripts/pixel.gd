extends RefCounted
## Le style du jeu (décision de l'auteur, 2026-12-24 : « LPC enrichi ») : un seul monde en pixel art.
## Les images peintes (sols, décor, créatures) sont ramenées à la grille du monde, 1 pixel d'image pour 1 pixel
## du monde (la caméra les grossit sans flou) : bords nets, couleurs en paliers, un contour sombre d'un pixel,
## comme les tuiles et les personnages LPC. Le héros et Dune restent en sprites LPC, avec leur vraie marche.

const ACTIF := true


## Couleurs en paliers et un peu plus franches ; alpha tout ou rien ; contour sombre autour de la silhouette.
static func pixeliser(src: Image, niveaux := 10, contour := true) -> Image:
	var img: Image = src.duplicate()
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var n := float(niveaux - 1)
	for y in h:
		for x in w:
			var c := img.get_pixel(x, y)
			if c.a < 0.45:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var s := clampf(c.s * 1.12, 0.0, 1.0)
			var v := clampf(c.v * 1.03, 0.0, 1.0)
			c = Color.from_hsv(c.h, s, v, 1.0)
			img.set_pixel(x, y, Color(roundf(c.r * n) / n, roundf(c.g * n) / n, roundf(c.b * n) / n, 1.0))
	if contour:
		var bord := Image.create(w, h, false, Image.FORMAT_RGBA8)
		bord.blit_rect(img, Rect2i(0, 0, w, h), Vector2i.ZERO)
		for y in h:
			for x in w:
				if img.get_pixel(x, y).a > 0.0:
					continue
				for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
					var q := Vector2i(x, y) + d
					if q.x >= 0 and q.y >= 0 and q.x < w and q.y < h and img.get_pixelv(q).a > 0.0:
						var c := img.get_pixelv(q)
						bord.set_pixel(x, y, Color(c.r * 0.28, c.g * 0.24, c.b * 0.22, 1.0))
						break
		img = bord
	return img


## Une texture de sol : réduite à `cote` pixels (1 pour 1 avec le monde), en paliers, sans contour.
## echelle < 1 : le motif réduit d'autant puis répété (les pavés à la taille des personnages).
static func sol(src: Image, cote: int, echelle := 1.0) -> Image:
	var img: Image = src.duplicate()
	img.convert(Image.FORMAT_RGBA8)
	var r := cote
	if echelle < 0.99:
		r = cote / 2
	img.resize(r, r, Image.INTERPOLATE_LANCZOS)
	img = pixeliser(img, 12, false)
	if r != cote:
		var plein := Image.create(cote, cote, false, Image.FORMAT_RGBA8)
		for k in 4:
			plein.blit_rect(img, Rect2i(0, 0, r, r), Vector2i((k % 2) * r, (k / 2) * r))
		img = plein
	img.convert(Image.FORMAT_RGB8)
	return img
