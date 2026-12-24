# Dessine le chameau de monture : 4 directions × 4 pas, 64×64 par image (haut, gauche, bas, droite).
# Deux feuilles : le chameau entier (sous le cavalier) et le devant de la selle (par-dessus ses jambes).
import sys, math
from PIL import Image, ImageDraw
OUT = sys.argv[1]
F = 64
BASE=(201,146,88); OMBRE=(158,108,62); CLAIR=(228,184,126); TRAIT=(64,38,22); LOIN=(170,118,70)
SABOT=(52,34,22); MUSEAU=(222,178,122)
TAPIS=[(176,40,52),(232,180,64),(176,40,52),(40,92,150)]; FRANGE=(240,206,110); CUIR=(120,72,40)

def colorer(img, masque, ox, oy, base=BASE, ombre=OMBRE, clair=CLAIR, ventre=None):
    """Peint un masque (L) : contour sombre, lumière en haut à gauche, ombre en bas à droite."""
    W,H = masque.size
    m = masque.load(); p = img.load()
    def dans(x,y): return 0<=x<W and 0<=y<H and m[x,y]>0
    for y in range(H):
        for x in range(W):
            if dans(x,y):
                c = base
                if ventre is not None and y >= ventre: c = ombre
                if not dans(x+1,y+1) or not dans(x,y+2): c = ombre
                if not dans(x-1,y-1) and c == base: c = clair
                p[ox+x,oy+y] = c+(255,)
            elif any(dans(x+dx,y+dy) for dx,dy in ((1,0),(-1,0),(0,1),(0,-1))):
                if p[ox+x,oy+y][3] == 0 or True:
                    p[ox+x,oy+y] = TRAIT+(255,)

def courbe(d, pts, r):
    for i in range(41):
        t=i/40
        x=(1-t)**2*pts[0][0]+2*(1-t)*t*pts[1][0]+t*t*pts[2][0]
        y=(1-t)**2*pts[0][1]+2*(1-t)*t*pts[1][1]+t*t*pts[2][1]
        rr = r[0]+(r[1]-r[0])*t
        d.ellipse((x-rr,y-rr,x+rr,y+rr),fill=255)

def jambe(d, x, haut, pied, genou_dx=0, w=3):
    gy=(haut+pied)//2+1
    d.line((x,haut,x+genou_dx,gy),fill=255,width=w+1)
    d.line((x+genou_dx,gy,x,pied),fill=255,width=w)

def profil(img, ox, oy, pas, gauche=True):
    """Le chameau de profil, tourné vers la gauche (miroir pour la droite)."""
    cadre = Image.new("RGBA",(F,F),(0,0,0,0))
    rebond = 1 if pas in (1,3) else 0
    ph = [0,3,0,-3][pas]
    # jambes du côté loin, plus sombres
    ml = Image.new("L",(F,F),0); d=ImageDraw.Draw(ml)
    jambe(d, 24-ph, 36, 57, 1); jambe(d, 46+ph, 36, 57, -1)
    colorer(cadre, ml, 0, 0, LOIN, OMBRE, BASE)
    # corps, cou, tête
    m = Image.new("L",(F,F),0); d=ImageDraw.Draw(m)
    d.ellipse((17,24-rebond,52,40-rebond),fill=255)          # corps
    d.ellipse((26,15-rebond,44,30-rebond),fill=255)          # bosse
    courbe(d, [(22,31-rebond),(13,30-rebond),(12,17-rebond)], (4.2,3.0))   # cou
    d.ellipse((4,11-rebond,15,18-rebond),fill=255)           # tête
    d.ellipse((1,13-rebond,8,19-rebond),fill=255)            # museau
    d.polygon([(11,12-rebond),(13,7-rebond),(14,12-rebond)],fill=255)  # oreille
    d.line((51,28-rebond,54,36-rebond),fill=255,width=2)     # queue
    jambe(d, 21+ph, 36-rebond, 57, 1); jambe(d, 43-ph, 36-rebond, 57, -1)
    colorer(cadre, m, 0, 0, ventre=37-rebond)
    p = cadre.load()
    for x0 in (21+ph-1, 43-ph-1, 24-ph-1, 46+ph-1):          # sabots
        for x in range(x0, x0+4):
            for y in (56,57):
                if 0<=x<F: p[x,y]=SABOT+(255,)
    dc = ImageDraw.Draw(cadre)
    dc.point((7,13-rebond),fill=TRAIT)                       # œil
    dc.point((2,16-rebond),fill=TRAIT)                       # naseau
    dc.line((3,18-rebond,6,18-rebond),fill=OMBRE)           # bouche
    dc.line((8,15-rebond,26,24-rebond),fill=FRANGE)          # bride
    # tapis de selle rayé, avec frange
    for i,yy in enumerate(range(18-rebond,34-rebond,4)):
        e = (yy-(18-rebond))//4
        dc.rectangle((27-e,yy,42+e,yy+3),fill=TAPIS[i%4])
    dc.line((27,18-rebond,24,33-rebond),fill=TRAIT); dc.line((42,18-rebond,45,33-rebond),fill=TRAIT)
    dc.line((27,18-rebond,42,18-rebond),fill=TRAIT); dc.line((24,33-rebond,45,33-rebond),fill=TRAIT)
    for x in range(25,45,2): dc.point((x,34-rebond),fill=FRANGE)
    dc.rectangle((28,13-rebond,41,18-rebond),fill=CUIR,outline=TRAIT)   # siège
    if not gauche: cadre = cadre.transpose(Image.FLIP_LEFT_RIGHT)
    img.alpha_composite(cadre,(ox,oy))

def face(img, ox, oy, pas, dos=False):
    cadre = Image.new("RGBA",(F,F),(0,0,0,0))
    rebond = 1 if pas in (1,3) else 0
    ph = [0,2,0,-2][pas]
    ml = Image.new("L",(F,F),0); d=ImageDraw.Draw(ml)            # pattes arrière (loin)
    jambe(d, 27, 36, 55-max(0,-ph)); jambe(d, 37, 36, 55-max(0,ph))
    colorer(cadre, ml, 0, 0, LOIN, OMBRE, BASE)
    m = Image.new("L",(F,F),0); d=ImageDraw.Draw(m)
    d.ellipse((20,21-rebond,44,41-rebond),fill=255)               # corps vu de face
    d.ellipse((24,15-rebond,40,30-rebond),fill=255)               # bosse
    jambe(d, 25, 37-rebond, 57-max(0,ph)); jambe(d, 39, 37-rebond, 57-max(0,-ph))
    if dos:
        d.ellipse((28,6-rebond,36,14-rebond),fill=255)            # nuque derrière la bosse
        d.line((32,39-rebond,32,46-rebond),fill=255,width=2)      # queue
    colorer(cadre, m, 0, 0, ventre=37-rebond)
    p = cadre.load()
    for x0,yb in ((24,57-max(0,ph)),(38,57-max(0,-ph)),(26,55-max(0,-ph)),(36,55-max(0,ph))):
        for x in range(x0,x0+3):
            p[x,yb]=SABOT+(255,); p[x,yb-1]=SABOT+(255,)
    dc = ImageDraw.Draw(cadre)
    for i,yy in enumerate(range(19-rebond,35-rebond,4)):           # tapis vu de face, qui tombe des deux côtés
        dc.rectangle((22,yy,42,yy+3),fill=TAPIS[i%4])
    dc.rectangle((22,19-rebond,42,34-rebond),outline=TRAIT)
    for x in range(23,42,2): dc.point((x,35-rebond),fill=FRANGE)
    dc.rectangle((27,15-rebond,37,20-rebond),fill=CUIR,outline=TRAIT)
    if not dos:
        tete_face(cadre, rebond)
    img.alpha_composite(cadre,(ox,oy))


def tete_face(cadre, rebond):
    """Vu de face, la tête du chameau, à hauteur du ventre du cavalier : elle passe devant lui sans cacher son visage."""
    m = Image.new("L",(F,F),0); d=ImageDraw.Draw(m)
    y = 12 - rebond
    d.ellipse((27,y+6,37,y+16),fill=255)            # tête
    d.ellipse((28,y+12,36,y+19),fill=255)           # museau
    d.polygon([(26,y+8),(23,y+5),(28,y+7)],fill=255)
    d.polygon([(38,y+8),(41,y+5),(36,y+7)],fill=255)
    t = Image.new("RGBA",(F,F),(0,0,0,0))
    colorer(t, m, 0, 0)
    dc = ImageDraw.Draw(t)
    dc.point((29,y+10),fill=TRAIT); dc.point((35,y+10),fill=TRAIT)
    dc.point((30,y+16),fill=TRAIT); dc.point((34,y+16),fill=TRAIT)
    dc.line((28,y+14,36,y+14),fill=FRANGE)
    cadre.alpha_composite(t)

def selle(img, ox, oy, pas, dir_):
    """Le devant de la selle : ce qui passe par-dessus les jambes du cavalier."""
    rebond = 1 if pas in (1,3) else 0
    d = ImageDraw.Draw(img)
    if dir_ in (1,3):
        x0,x1 = (25,44)
        for i,yy in enumerate(range(22-rebond,34-rebond,4)):
            d.rectangle((ox+x0,oy+yy,ox+x1,oy+yy+3),fill=TAPIS[(i+1)%4]+(255,))
        d.rectangle((ox+x0,oy+22-rebond,ox+x1,oy+33-rebond),outline=TRAIT+(255,))
        for x in range(x0+1,x1,2): d.point((ox+x,oy+34-rebond),fill=FRANGE+(255,))
        px = ox+(27 if dir_==1 else 36)
        d.rectangle((px,oy+11-rebond,px+3,oy+16-rebond),fill=CUIR+(255,),outline=TRAIT+(255,))  # pommeau
    else:
        for i,yy in enumerate(range(23-rebond,35-rebond,4)):
            d.rectangle((ox+22,oy+yy,ox+42,oy+yy+3),fill=TAPIS[(i+1)%4]+(255,))
        d.rectangle((ox+22,oy+23-rebond,ox+42,oy+34-rebond),outline=TRAIT+(255,))
        for x in range(23,42,2): d.point((ox+x,oy+35-rebond),fill=FRANGE+(255,))
        if dir_ == 2:    # la tête passe devant le cavalier
            t = Image.new("RGBA",(F,F),(0,0,0,0)); tete_face(t, rebond)
            img.alpha_composite(t,(ox,oy))

feuille = Image.new("RGBA",(F*4,F*4),(0,0,0,0))
devant = Image.new("RGBA",(F*4,F*4),(0,0,0,0))
for pas in range(4):
    face(feuille, pas*F, 0, pas, dos=True)
    profil(feuille, pas*F, F, pas, True)
    face(feuille, pas*F, 2*F, pas)
    profil(feuille, pas*F, 3*F, pas, False)
    for r in range(4):
        selle(devant, pas*F, r*F, pas, r)
feuille.save(OUT+"/chameau_marche.png"); devant.save(OUT+"/chameau_selle.png")
feuille.resize((F*8,F*8),Image.NEAREST).save(OUT+"/apercu_chameau.png")
