# La passe de nuit : la méduse lumineuse (cinématique) et la Fondelune, la raie des hauts-fonds
# (3 pas × 4 directions, 40×40 : haut, gauche, bas, droite).
import sys, math
from PIL import Image, ImageDraw
R = sys.argv[1] if len(sys.argv) > 1 else "."
TRAIT=(18,16,40); CORPS=(46,52,104); DOS=(66,76,140); VENTRE=(30,34,74); TACHE=(140,240,236); TACHE2=(220,255,250)

def contour(img):
    p = img.load(); W,H = img.size
    bord = [(x,y) for y in range(H) for x in range(W) if p[x,y][3]==0 and any(
        0<=x+dx<W and 0<=y+dy<H and p[x+dx,y+dy][3]>0 and p[x+dx,y+dy][:3]!=TRAIT for dx,dy in ((1,0),(-1,0),(0,1),(0,-1)))]
    for x,y in bord: p[x,y]=TRAIT+(255,)

def raie(pas):
    """Vue de dessus, tournée vers le haut : deux ailes qui ondulent, une longue queue."""
    img = Image.new("RGBA",(40,40),(0,0,0,0)); d = ImageDraw.Draw(img)
    a = [0,2,-1][pas]                    # battement des ailes
    corps = [(20,9),(31,16+a),(36,22+a),(28,25),(22,28),(18,28),(12,25),(4,22+a),(9,16+a)]
    d.polygon(corps, fill=CORPS)
    d.polygon([(20,11),(27,17),(24,24),(16,24),(13,17)], fill=DOS)          # le dos bombé
    d.line([(20,28),(20+[0,1,-1][pas],33),(20+[1,0,-1][pas],38)], fill=VENTRE, width=2)   # la queue
    d.ellipse((17,9,19,11), fill=TACHE2); d.ellipse((21,9,23,11), fill=TACHE2)  # les yeux
    for x,y in ((14,19),(26,19),(20,16),(10,21+a),(30,21+a),(17,23),(23,23)):  # les taches qui luisent
        d.point((x,y), fill=TACHE); d.point((x+1,y), fill=TACHE)
    contour(img)
    return img

feuille = Image.new("RGBA",(120,160),(0,0,0,0))
for pas in range(3):
    base = raie(pas)
    for ligne, angle in ((0,0),(1,90),(2,180),(3,-90)):    # dessinée tournée vers le haut
        feuille.alpha_composite(base.rotate(angle), (pas*40, ligne*40))
feuille.save(R + "/assets/creatures/fondelune_ia.png")

# La méduse : une cloche qui luit, quatre filaments.
m = Image.new("RGBA",(16,20),(0,0,0,0)); d = ImageDraw.Draw(m)
d.pieslice((1,1,15,15), 180, 360, fill=(150,230,255,220))
d.rectangle((1,8,15,9), fill=(150,230,255,220))
d.arc((3,3,13,13), 200, 340, fill=(235,255,255,255))
for x in (3,6,10,13):
    for y in range(10,19):
        if (x+y)%3: m.putpixel((x + (1 if y%4<2 else 0), y), (190,170,255,190))
m.save(R + "/assets/decor/meduse.png")
m.resize((64,80), Image.NEAREST).save("/tmp/claude-1000/s/813751127744/scratchpad/meduse_x4.png")
feuille.resize((480,640), Image.NEAREST).save("/tmp/claude-1000/s/813751127744/scratchpad/fondelune_x4.png")
