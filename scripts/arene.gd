extends "res://scripts/interieur.gd"
## L'Arène des Mirages : une piste de sable cernée de gradins pleins de spectateurs.
## Même interface qu'une pièce (marchable_px, case_px…) ; les dresseurs y attendent les défis.

## Les épreuves, dans l'ordre : chacune impose sa règle. La dernière, celle du champion, donne
## le Sceau des Marcheurs.
const EPREUVES := [
	{"dresseur": "Samira", "gain": 40, "equipe": [["dunerale", 9], ["mirajelle", 10]],
		"regles": {"trois": true, "texte": "L'épreuve du nombre : trois créatures, pas une de plus. Choisis bien."}},
	{"dresseur": "Tarek", "gain": 50, "equipe": [["palmisseau", 10], ["scorbrase", 11]],
		"regles": {"sans_potion": true, "texte": "L'épreuve de la soif : ni potion ni remède. Tes créatures tiennent, ou tombent."}},
	{"dresseur": "Zahir", "gain": 100, "equipe": [["mirajelle", 12], ["sirocombre", 12], ["dunerale", 13]],
		"regles": {"trois": true, "interdit": "lumiere",
			"texte": "L'épreuve des mirages : trois créatures, et pas de lumière. La lumière nourrit les mirages."}},
	# La Course des Vents, à ciel ouvert dans les Steppes d'Orvent : la dernière donne le Sceau des Vents.
	{"dresseur": "Borag", "gain": 60, "equipe": [["sautegrillon", 15], ["venturne", 16]],
		"regles": {"sans_potion": true, "texte": "La course du gué : on ne s'arrête pas pour boire. Ni potion ni remède."}},
	{"dresseur": "Korrun", "gain": 70, "equipe": [["sinuherbe", 16], ["herbeline", 16], ["sautegrillon", 17]],
		"regles": {"trois": true, "texte": "La traque : trois créatures, comme trois chasseurs. Pas une de plus."}},
	{"dresseur": "Aëla", "f": true, "gain": 120, "equipe": [["venturne", 17], ["brumeval", 18], ["pierrebise", 18]],
		"regles": {"trois": true, "interdit": "terre",
			"texte": "L'épreuve des Vents : trois créatures, et rien qui pèse. Pas d'attaque de terre."}},
	# L'Épreuve de l'Enclume, sur la place de Khazdur : la dernière donne le Sceau de l'Enclume.
	{"dresseur": "Torvi", "gain": 80, "equipe": [["roccaille", 20], ["picassier", 21]],
		"regles": {"sans_potion": true, "texte": "L'épreuve du marteau : on ne pose pas le marteau pour boire. Ni potion ni remède."}},
	{"dresseur": "Ulrike", "f": true, "gain": 90, "equipe": [["congere", 21], ["grottaile", 21], ["roccaille", 22]],
		"regles": {"trois": true, "texte": "L'épreuve du soufflet : trois créatures, comme les trois souffles du feu."}},
	{"dresseur": "Haldora", "f": true, "gain": 150, "equipe": [["glacivore", 22], ["roccaille", 23], ["givrelin", 23]],
		"regles": {"trois": true, "interdit": "air",
			"texte": "L'épreuve de l'Enclume : trois créatures, et rien qui s'envole. La pierre ne craint pas le vent : pas d'attaque d'air."}},
	# L'Épreuve du Fil, devant la Tour d'Azur : la dernière donne le Sceau de la Tour.
	{"dresseur": "Thibaut", "gain": 90, "equipe": [["azurine", 24], ["filandre", 25]],
		"regles": {"sans_potion": true, "texte": "L'épreuve du silence : on ne boit pas pendant qu'on lit le Fil. Ni potion ni remède."}},
	{"dresseur": "Solène", "f": true, "gain": 100, "equipe": [["petalune", 25], ["lacrimel", 25], ["glyphelin", 26]],
		"regles": {"trois": true, "interdit": "feu", "texte": "L'épreuve des livres : trois créatures, et pas de feu près des grimoires."}},
	{"dresseur": "Corisande", "f": true, "gain": 170, "equipe": [["mantelac", 26], ["glyphelin", 27], ["lacrimel", 27]],
		"regles": {"trois": true, "interdit": "poison",
			"texte": "L'épreuve du Fil : trois créatures, et rien qui défasse. Pas d'attaque de poison : le poison défait le Fil, comme la Brèche."}},
	# L'Épreuve du Guet du Nord, autour du grand feu : la dernière donne le Sceau du Nord.
	{"dresseur": "Halvard", "gain": 100, "equipe": [["harfroid", 28], ["cornebise", 29]],
		"regles": {"sans_potion": true, "texte": "L'épreuve du froid : dans les glaces, on n'a rien à boire. Ni potion ni remède."}},
	{"dresseur": "Brynja", "f": true, "gain": 110, "equipe": [["sapinelle", 29], ["mousseneige", 29], ["scorgivre", 30]],
		"regles": {"trois": true, "interdit": "lumiere", "texte": "L'épreuve de la nuit polaire : trois créatures, et pas de lumière. L'hiver, ici, le soleil ne se lève pas."}},
	{"dresseur": "Hrolf", "gain": 190, "equipe": [["cornebise", 30], ["brumelaine", 31], ["scorgivre", 31]],
		"regles": {"trois": true, "sans_potion": true,
			"texte": "L'épreuve du Guet du Nord : trois créatures, ni potion ni remède. Le froid et le nombre, comme dans une vraie bataille."}},
	# L'Épreuve de la Houle, à la Maison de la Houle : la dernière donne le Sceau de la Houle.
	{"dresseur": "Gwenn", "f": true, "gain": 110, "equipe": [["goelame", 30], ["pincegreve", 31]],
		"regles": {"maree": true, "texte": "L'épreuve de la marée : l'avantage change de camp tous les deux tours. Frappe quand la mer est avec toi."}},
	{"dresseur": "Morgane", "f": true, "gain": 120, "equipe": [["meduselle", 31], ["embrunelle", 31], ["varechine", 32]],
		"regles": {"trois": true, "interdit": "terre", "texte": "L'épreuve du large : trois créatures, et pas de terre. En mer, il n'y en a pas."}},
	{"dresseur": "Nolwenn", "f": true, "gain": 200, "equipe": [["embrunelle", 32], ["pincegreve", 32], ["meduselle", 33]],
		"regles": {"maree": true, "sans_potion": true,
			"texte": "L'épreuve de la Houle : la marée, et ni potion ni remède. La mer ne fait pas de cadeau, elle reprend ce qu'elle donne."}},
	# La Ligue du Conclave : les quatre Gardiens puis la Doyenne, à la suite, sans soin entre deux.
	{"dresseur": "Sarkan", "gain": 150, "equipe": [["dunerale", 34], ["sabluisant", 35], ["sirocombre", 35]],
		"regles": {"texte": "Le Gardien des sables : rien d'imposé. Le désert t'a déjà tout appris ; montre-le."}},
	{"dresseur": "Iselde", "f": true, "gain": 160, "equipe": [["venturne", 35], ["brumeval", 35], ["ventrille", 36], ["ecaillon", 36]],
		"regles": {"trois": true, "texte": "La Gardienne des vents : trois créatures, pas une de plus. On court mieux léger."}},
	{"dresseur": "Brom", "gain": 170, "equipe": [["roccaille", 36], ["congere", 36], ["cornebise", 37]],
		"regles": {"trois": true, "interdit": "air", "texte": "Le Gardien de la pierre : trois créatures, et pas de vent. Le vent n'a jamais rien bâti."}},
	{"dresseur": "Vaëlle", "f": true, "gain": 180, "equipe": [["glyphelin", 36], ["lacrimel", 37], ["filandre", 37]],
		"regles": {"trois": true, "interdit": "poison", "texte": "La Gardienne du Fil : trois créatures, et rien qui défasse. Pas de poison."}},
	{"dresseur": "Hesper", "f": true, "gain": 300, "equipe": [["mantelac", 37], ["brumelaine", 37], ["gouttelune", 38], ["ondelin", 38]],
		"regles": {"sans_potion": true, "texte": "La Doyenne : ni potion ni remède. Ce que tu as gardé jusqu'ici, c'est tout ce que tu as."}},
]
const TEINTES_FOULE := ["b03a2e", "2e5fa8", "d9a23a", "4f8a3a", "7a3a8a", "e0d2b0", "3a2a22", "c86a2a"]
const PEAUX := ["f1c9a0", "d9a77a", "a8744a", "7a4a2a"]


func construire(_genre: String, p_origine: Vector2, _desert: bool) -> void:
	origine = p_origine
	lw = 16
	lh = 11
	bloque.resize(lw * lh)
	bloque.fill(0)
	for x in lw:
		for y in 3:
			bloque[y * lw + x] = 1
	porte = Vector2i(lw / 2, lh - 1)
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	image = Image.create(lw * T, lh * T + 24, false, Image.FORMAT_RGBA8)
	image.fill(Color("120d0a"))
	# La piste : du sable ratissé, un grand cercle plus sombre, le soleil des Marcheurs au centre.
	var c := Vector2(lw * T / 2.0, (lh + 3) * T / 2.0)
	for y in range(3 * T, lh * T):
		for x in lw * T:
			var base := Color("e2c690").darkened(rng.randf_range(0.0, 0.06))
			if (y / 3) % 2 == 0 and rng.randf() < 0.25:
				base = base.darkened(0.05)    # les traces du râteau
			var d := Vector2((x - c.x) / 200.0, (y - c.y) / 120.0).length()
			if absf(d - 1.0) < 0.025:
				base = Color("b8935a")
			image.set_pixel(x, y, base)
	for k in 12:
		var a := TAU * k / 12.0
		for r in range(10, 34):
			var p := c + Vector2(cos(a), sin(a) * 0.6) * r
			image.fill_rect(Rect2i(int(p.x), int(p.y), 2, 2), Color("c9963a"))
	for y in range(-12, 13):
		for x in range(-20, 21):
			if Vector2(x / 20.0, y / 12.0).length() < 1.0:
				image.set_pixel(int(c.x) + x, int(c.y) + y, Color("d9a23a"))
	# Les gradins : trois rangées de grès, et la foule qui regarde.
	for rang in 3:
		var y0 := rang * T
		image.fill_rect(Rect2i(0, y0, lw * T, T), Color("b88d55").darkened(0.12 * (2 - rang)))
		image.fill_rect(Rect2i(0, y0 + T - 6, lw * T, 6), Color("8a6438").darkened(0.1 * (2 - rang)))
		image.fill_rect(Rect2i(0, y0, lw * T, 2), Color("d9b47a"))
		var x := rng.randi_range(2, 8)
		while x < lw * T - 8:
			_spectateur(Vector2i(x, y0 + T - 7), rng)
			x += rng.randi_range(9, 16)
	# Les oriflammes des peuples, accrochées au bord des gradins.
	for k in 5:
		var bx := int((k + 0.5) * lw * T / 5.0) - 8
		var coul := Color(["b03a2e", "2e5fa8", "d9a23a", "4f8a3a", "7a3a8a"][k])
		image.fill_rect(Rect2i(bx, 3 * T - 4, 16, 30), coul)
		image.fill_rect(Rect2i(bx, 3 * T - 4, 16, 3), Color("e6c48a"))
		for t in 8:
			image.fill_rect(Rect2i(bx + t * 2, 3 * T + 26 + (t % 2) * 2, 2, 4 - (t % 2) * 2), coul)
		image.fill_rect(Rect2i(bx + 5, 3 * T + 8, 6, 6), Color("e6c48a"))
	# Deux braseros de part et d'autre de la porte.
	for bx in [porte.x - 3, porte.x + 3]:
		var p := Vector2i(bx * T + 6, (lh - 2) * T + 6)
		image.fill_rect(Rect2i(p.x, p.y + 10, 20, 12), Color("4a3a2a"))
		image.fill_rect(Rect2i(p.x - 2, p.y + 6, 24, 6), Color("6a5236"))
		image.fill_rect(Rect2i(p.x + 3, p.y - 2, 14, 9), Color("ff8a2a"))
		image.fill_rect(Rect2i(p.x + 7, p.y - 8, 6, 8), Color("ffd27a"))
		bloque[(lh - 2) * lw + bx] = 1
	# Le seuil.
	image.fill_rect(Rect2i(porte.x * T - 4, lh * T, T + 8, 24), Color("3a2a1c"))
	image.fill_rect(Rect2i(porte.x * T, lh * T, T, 24), Color("e2c58e"))


## Les braseros, pour leur lueur.
func feux() -> Array:
	return [origine + Vector2((porte.x - 3) * T + 16, (lh - 2) * T + 2), origine + Vector2((porte.x + 3) * T + 16, (lh - 2) * T + 2)]


func _spectateur(pied: Vector2i, rng: RandomNumberGenerator) -> void:
	var tunique := Color(TEINTES_FOULE[rng.randi() % TEINTES_FOULE.size()])
	var peau := Color(PEAUX[rng.randi() % PEAUX.size()])
	image.fill_rect(Rect2i(pied.x, pied.y - 8, 6, 8), tunique)
	image.fill_rect(Rect2i(pied.x + 1, pied.y - 13, 4, 5), peau)
	if rng.randf() < 0.5:
		image.fill_rect(Rect2i(pied.x, pied.y - 14, 6, 2), Color(TEINTES_FOULE[rng.randi() % TEINTES_FOULE.size()]))   # un turban
	if rng.randf() < 0.2:
		image.fill_rect(Rect2i(pied.x - 2, pied.y - 16, 2, 6), peau)    # un bras levé
