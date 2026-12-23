"""Génère avec Gemini les trois vues d'une créature (face, puis dos et profil gauche d'après la face)
à partir des descriptions de docs/art/CREATURES-IA.md. Environ 0,04 $US l'image, 3 images par créature.

Usage : python3 outils/creatures_gemini.py [ID ...]        (sans ID : les douze)
  CLE_GEMINI : fichier de la clé (défaut ~/.config/grande-traversee/gemini.key, hors du dépôt)
  DEPOT      : dossier des images brutes (défaut ~/Téléchargements/grande-traversee/creatures)
  FOND       : couleur du fond demandé (défaut magenta ; prendre vert ou gris foncé si la créature est rose ou violette)
Une vue déjà présente n'est pas refaite : effacer le fichier pour la régénérer.
Ensuite : python3 outils/creatures_ia.py DEPOT ID HAUTEUR.
"""
import base64, json, os, sys, urllib.request, re, concurrent.futures as cf
URL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-image:generateContent"
cle = open(os.path.expanduser(os.environ.get("CLE_GEMINI", "~/.config/grande-traversee/gemini.key"))).read().strip()
doc = open(os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "docs", "art", "CREATURES-IA.md"), encoding="utf-8").read()
desc = {m[0]: m[1] for m in re.findall(r"\| `(\w+)\.png` \|[^|]*\|[^|]*\| ([^|]+) \|", doc)}
OUT = os.path.expanduser(os.environ.get("DEPOT", "~/Téléchargements/grande-traversee/creatures"))
FOND = (" Fond uni " + os.environ.get("FOND", "magenta pur (#FF00FF)") + ", une seule créature centrée, entière, sans texte, sans décor, sans ombre portée, sans cadre. "
 "Pixel art de jeu vidéo 16 bits, vue de dessus à trois quarts, contour sombre net, couleurs vives, gros pixels lisibles en petit.")
FACE = ("Créature fantastique originale pour un jeu de rôle en pixel art, faune extraterrestre bioluminescente aux motifs lumineux. "
 "UNE SEULE vue, de face (tournée vers le spectateur)." + FOND + " La créature : ")
VUES = {"dos": "Redessine EXACTEMENT la même créature (mêmes couleurs, mêmes formes, même style, même taille), mais vue de DOS : on voit son arrière, pas ses yeux ni son visage." + FOND,
        "gauche": "Redessine EXACTEMENT la même créature (mêmes couleurs, mêmes formes, même style, même taille), mais vue de PROFIL, tournée vers la GAUCHE de l'image." + FOND}

def appel(parts):
    corps = json.dumps({"contents": [{"parts": parts}], "generationConfig": {"responseModalities": ["IMAGE"]}}).encode()
    req = urllib.request.Request(URL, data=corps, headers={"x-goog-api-key": cle, "Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=180) as r:
        d = json.load(r)
    for p in d.get("candidates", [{}])[0].get("content", {}).get("parts", []):
        if "inlineData" in p:
            return base64.b64decode(p["inlineData"]["data"])

def creature(ident):
    face = os.path.join(OUT, ident + "_face.png")
    if not os.path.exists(face):
        b = appel([{"text": FACE + desc[ident]}])
        if not b: return ident + " : pas de face"
        open(face, "wb").write(b)
    ref = base64.b64encode(open(face, "rb").read()).decode()
    for v, t in VUES.items():
        f = os.path.join(OUT, "%s_%s.png" % (ident, v))
        if os.path.exists(f): continue
        b = appel([{"text": t}, {"inlineData": {"mimeType": "image/png", "data": ref}}])
        if not b: return ident + " : pas de " + v
        open(f, "wb").write(b)
    return ident + " ok"

ids = sys.argv[1:] or list(desc)
with cf.ThreadPoolExecutor(4) as ex:
    for r in ex.map(creature, ids):
        print(r, flush=True)
