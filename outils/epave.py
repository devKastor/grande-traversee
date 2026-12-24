"""Dessine assets/tuiles/epave_mouette.png (96 × 56) : l'épave de la Mouette-Grise, la deuxième cogue
des Exilés, que la marée basse découvre la nuit sur les grèves de la Houle. Coque ouverte, membrures
nues comme des côtes, le banc de nage encore en place, une mouette grise peinte à la proue."""
from PIL import Image, ImageDraw

im = Image.new("RGBA", (96, 56), (0, 0, 0, 0))
d = ImageDraw.Draw(im)
d.ellipse([4, 40, 92, 54], fill=(70, 70, 64, 130))                          # l'ombre et l'eau qui reste
d.polygon([(6, 30), (88, 22), (84, 44), (14, 46)], fill=(70, 48, 32, 255))  # la coque, couchée
d.polygon([(6, 30), (88, 22), (86, 27), (9, 35)], fill=(104, 72, 44, 255))  # le plat-bord
d.polygon([(30, 30), (62, 27), (60, 42), (32, 44)], fill=(34, 26, 22, 255)) # la coque éventrée
for x in (24, 36, 48, 60, 72):    # les membrures qui se dressent hors de la coque
    d.line([(x, 28), (x - 3, 8 + (x % 7))], fill=(120, 96, 70, 255), width=2)
    d.line([(x - 3, 8 + (x % 7)), (x - 1, 6 + (x % 7))], fill=(150, 124, 92, 255))
d.rectangle([38, 33, 58, 36], fill=(140, 104, 64, 255))                    # le banc de nage, gravé
for x in range(40, 57, 2):
    d.point((x, 34), fill=(70, 48, 30, 255))
d.line([(62, 26), (74, 4)], fill=(96, 66, 40, 255), width=3)               # le tronçon de mât
d.line([(10, 31), (86, 23)], fill=(150, 112, 70, 255))
# la mouette grise peinte à la proue, à moitié effacée
for (x, y) in ((80, 30), (81, 29), (82, 30), (83, 29), (84, 30), (82, 31)):
    d.point((x, y), fill=(178, 182, 186, 255))
for (x, y, c) in ((20, 44, (60, 110, 60)), (52, 46, (54, 100, 56)), (70, 43, (64, 116, 62))):    # algues
    d.line([(x, y), (x + 2, y - 5)], fill=c + (255,), width=2)
im.save("assets/tuiles/epave_mouette.png")
