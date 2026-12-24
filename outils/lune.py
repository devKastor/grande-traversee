"""Dessine assets/icones/lune.png (34×34) : le croissant qui marque, dans le bestiaire,
les créatures qu'on ne croise que la nuit, et l'icône du haut fait « Noctambule »."""
from PIL import Image, ImageDraw

T = 34
im = Image.new("RGBA", (T, T), (0, 0, 0, 0))
masque = Image.new("L", (T, T), 0)
d = ImageDraw.Draw(masque)
d.ellipse((4, 3, 30, 29), fill=255)
d.ellipse((11, 0, 37, 26), fill=0)          # la morsure qui fait le croissant
pleine = Image.new("RGBA", (T, T), (0, 0, 0, 0))
p = ImageDraw.Draw(pleine)
# un dégradé simple, du pâle au doré, de haut en bas
for y in range(T):
    t = y / T
    p.line((0, y, T, y), fill=(int(250 - 30 * t), int(236 - 50 * t), int(190 - 90 * t), 255))
im.paste(pleine, (0, 0), masque)
# contour sombre d'un pixel, pour rester lisible sur les boutons clairs comme sombres
a = im.split()[3]
contour = Image.new("RGBA", (T, T), (0, 0, 0, 0))
for y in range(T):
    for x in range(T):
        if a.getpixel((x, y)) == 0 and any(0 <= x + dx < T and 0 <= y + dy < T and a.getpixel((x + dx, y + dy)) > 0
                                           for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            contour.putpixel((x, y), (40, 30, 60, 255))
im = Image.alpha_composite(contour, im)
# deux étoiles près du creux
for (x, y) in ((25, 9), (28, 17)):
    for dx, dy in ((0, 0), (1, 0), (-1, 0), (0, 1), (0, -1)):
        im.putpixel((x + dx, y + dy), (255, 250, 220, 255 if (dx, dy) == (0, 0) else 170))
im.save("assets/icones/lune.png")
