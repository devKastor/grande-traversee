extends "res://scripts/ile.gd"
## Sablerive, premier bloc de l'Illgarde : le port des caravanes de Khar-Ashan, au bord du Grand Désert.
## Même base que La Hurlante (tuiles, relief, rendu, village et quai) ; seuls le terrain,
## les sentiers et les noms des lieux changent.


func _init() -> void:
	region = "sablerive"


func _generer(graine: int) -> void:
	super(graine)
	# Le village du port porte le nom de Sablerive, pas celui d'Ambiosse.
	for i in W * H:
		if zone[i] == Zone.AMBIOSSE:
			zone[i] = Zone.SABLERIVE


func _terrain(graine: int) -> void:
	var n1 := FastNoiseLite.new()
	n1.seed = graine
	n1.frequency = 0.03
	n1.fractal_octaves = 4
	var n2 := FastNoiseLite.new()
	n2.seed = graine + 1
	n2.frequency = 0.08
	var n3 := FastNoiseLite.new()
	n3.seed = graine + 2
	n3.frequency = 0.05
	n3.fractal_octaves = 2
	# L'oasis de la palmeraie, au milieu des terres ; l'oued à sec serpente d'ouest en est.
	var oasis := Vector2(W * 0.52, H * 0.62)
	for y in H:
		for x in W:
			var b := n1.get_noise_2d(x, y)
			var f := n2.get_noise_2d(x, y)
			# La mer à l'est et au sud-est : la côte des caravanes.
			var mer := float(x) / W + maxf(0.0, float(y) / H - 0.75) * 0.6 + b * 0.06
			var oued_y := H * 0.78 + sin(x * 0.07) * 5.0 + b * 4.0
			var d_oasis := Vector2(x, y).distance_to(oasis) + f * 3.0
			var s: int
			var z: int
			if mer > 0.95:
				s = Sol.EAU_PROFONDE; z = Zone.MER
			elif mer > 0.9:
				s = Sol.EAU; z = Zone.MER
			elif mer > 0.86:
				s = Sol.SABLE; z = Zone.SABLERIVE
			elif d_oasis < 3.5:
				s = Sol.EAU; z = Zone.PALMERAIE
			elif d_oasis < 11.0:
				s = Sol.JUNGLE if d_oasis < 7.5 else Sol.PRAIRIE
				z = Zone.PALMERAIE
			elif x < W * 0.3 + b * 12.0:
				# Les Dents Rouges : des mesas de roche dans la terre rouge.
				s = Sol.ROCHE if n3.get_noise_2d(x, y) > 0.28 else Sol.TERRE_ARIDE
				z = Zone.DENTS_ROUGES
			elif absf(y - oued_y) < 2.2:
				s = Sol.TERRE_ARIDE; z = Zone.OUED
			elif y > oued_y:
				s = Sol.HERBE_SECHE; z = Zone.OUED
			elif y < H * 0.38 + b * 10.0:
				s = Sol.SABLE; z = Zone.DUNES
			else:
				s = Sol.HERBE_SECHE if f > -0.2 else Sol.SABLE
				z = Zone.SABLERIVE
			var i := idx(x, y)
			sol[i] = s
			zone[i] = z


## La route des caravanes part du port vers l'ouest ; une piste monte aux dunes, une autre
## descend à la palmeraie.
func _chemins() -> void:
	for x in range(vx - 15, 2, -1):
		if not _sentier(x, vy + int(sin(x * 0.11) * 2.0)):
			break
	var jx := vx - 30
	for y in range(vy - 2, 2, -1):
		if not _sentier(jx + int(sin(y * 0.13) * 4.0), y):
			break
	for y in range(vy + 2, int(H * 0.62)):
		if not _sentier(int(W * 0.52) + int(sin(y * 0.2) * 3.0) + 12, y):
			break
