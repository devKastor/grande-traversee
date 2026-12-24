# Les icônes (34×34) des objets rares de la tâche 130 : plume, dent, perle, ambre, cœur de braise,
# verre de foudre, éclat d'étoile. Contour sombre, lumière en haut à gauche.
import sys
from PIL import Image, ImageDraw
R = sys.argv[1] if len(sys.argv) > 1 else "."
T = (26,18,12)

def finir(img, nom):
    p = img.load(); W,H = img.size
    bord = [(x,y) for y in range(H) for x in range(W) if p[x,y][3]==0 and any(
        0<=x+a<W and 0<=y+b<H and p[x+a,y+b][3]>0 and p[x+a,y+b][:3]!=T for a,b in ((1,0),(-1,0),(0,1),(0,-1)))]
    for x,y in bord: p[x,y] = T+(255,)
    img.save("%s/assets/icones/%s.png" % (R, nom))

def neuve(): 
    i = Image.new("RGBA",(34,34),(0,0,0,0)); return i, ImageDraw.Draw(i)

# Plume de hurlevent : grise et bleue, tige claire
i,d = neuve()
d.polygon([(8,27),(22,6),(27,8),(13,29)], fill=(150,170,196))
d.polygon([(11,25),(22,9),(24,10),(13,26)], fill=(196,214,232))
d.line([(7,29),(25,7)], fill=(240,236,220), width=1)
for k in range(4): d.line([(12+k*3,22-k*4),(16+k*3,24-k*4)], fill=(96,116,150))
finir(i, "plume_hurlevent")
# Dent de scorbrase : croc ocre, pointe rouge
i,d = neuve()
d.polygon([(11,6),(23,6),(21,18),(17,29),(13,18)], fill=(232,214,170))
d.polygon([(15,20),(19,20),(17,29)], fill=(196,72,48))
d.line([(13,8),(15,17)], fill=(255,246,220))
finir(i, "dent_scorbrase")
# Perle de cendre : sphère gris fumé, reflet rouge
i,d = neuve()
d.ellipse((8,8,26,26), fill=(84,80,92)); d.ellipse((10,10,22,22), fill=(112,106,120))
d.ellipse((12,11,16,15), fill=(232,226,240)); d.arc((9,9,25,25), 30, 120, fill=(220,96,60))
finir(i, "perle_cendre")
# Ambre des dunes : goutte dorée, un insecte dedans
i,d = neuve()
d.polygon([(17,5),(26,18),(23,27),(11,27),(8,18)], fill=(214,140,40))
d.polygon([(17,8),(23,18),(17,25),(11,18)], fill=(244,184,72))
d.point((17,17), fill=(80,48,20)); d.line([(15,16),(19,18)], fill=(80,48,20))
d.line([(13,12),(15,9)], fill=(255,236,170))
finir(i, "ambre_dune")
# Cœur de braise : pierre rouge qui luit, fissures orange
i,d = neuve()
d.polygon([(17,28),(6,15),(9,8),(15,8),(17,11),(19,8),(25,8),(28,15)], fill=(150,30,24))
d.polygon([(17,24),(10,15),(12,11),(17,15),(22,11),(24,15)], fill=(220,70,30))
d.line([(14,14),(17,20),(20,14)], fill=(255,200,90))
finir(i, "coeur_braise")
# Verre de foudre : branche de verre vitrifié, bleu pâle
i,d = neuve()
d.line([(9,28),(14,19),(11,15),(18,9),(16,6)], fill=(170,220,240), width=4)
d.line([(14,19),(22,22),(26,17)], fill=(170,220,240), width=3)
d.line([(10,27),(15,19),(12,15),(18,9)], fill=(240,252,255), width=1)
finir(i, "verre_foudre")
# Éclat d'étoile : étoile blanche et or, rayons
i,d = neuve()
pts = []
import math
for k in range(10):
    r = 13 if k % 2 == 0 else 5
    a = -math.pi/2 + k*math.pi/5
    pts.append((17+r*math.cos(a), 17+r*math.sin(a)))
d.polygon(pts, fill=(255,214,96)); d.ellipse((13,13,21,21), fill=(255,250,226))
finir(i, "eclat_etoile")
