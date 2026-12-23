"""Une image Gemini d'après une consigne, puis (au choix) passée en pixel art détouré.

Usage : python3 outils/gemini_image.py SORTIE_BRUTE.png "consigne" [HAUTEUR SORTIE_JEU.png]
  La consigne demande un fond uni magenta (#FF00FF) ; FOND=… pour une autre couleur.
  Avec HAUTEUR et SORTIE_JEU : détourage, réduction à HAUTEUR px, 28 couleurs, contour sombre
  (les mêmes étapes que outils/creatures_ia.py).
  Une sortie brute déjà présente n'est pas refaite (environ 0,04 $US l'image).
  CLE_GEMINI : fichier de la clé (défaut ~/.config/grande-traversee/gemini.key, hors du dépôt).
"""
import base64
import json
import os
import sys
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from creatures_ia import contourer, detourer, reduire  # noqa: E402
from PIL import Image  # noqa: E402

URL = "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-image:generateContent"
FOND = (" Fond uni " + os.environ.get("FOND", "magenta pur (#FF00FF)") + ", sujet centré et entier, sans texte, "
        "sans cadre, sans ombre portée. Pixel art de jeu vidéo 16 bits, contour sombre net, couleurs vives.")


def generer(consigne: str) -> bytes:
    cle = open(os.path.expanduser(os.environ.get("CLE_GEMINI", "~/.config/grande-traversee/gemini.key"))).read().strip()
    corps = json.dumps({"contents": [{"parts": [{"text": consigne + FOND}]}],
                        "generationConfig": {"responseModalities": ["IMAGE"]}}).encode()
    req = urllib.request.Request(URL, data=corps, headers={"x-goog-api-key": cle, "Content-Type": "application/json"})
    with urllib.request.urlopen(req, timeout=180) as r:
        d = json.load(r)
    for p in d.get("candidates", [{}])[0].get("content", {}).get("parts", []):
        if "inlineData" in p:
            return base64.b64decode(p["inlineData"]["data"])
    raise SystemExit("pas d'image")


def main() -> None:
    brute, consigne = sys.argv[1], sys.argv[2]
    if not os.path.exists(brute):
        os.makedirs(os.path.dirname(os.path.abspath(brute)), exist_ok=True)
        open(brute, "wb").write(generer(consigne))
    if len(sys.argv) > 4:
        hauteur, sortie = int(sys.argv[3]), sys.argv[4]
        im = contourer(reduire(detourer(Image.open(brute)), hauteur))
        im.save(sortie)
        print(sortie, im.size)


if __name__ == "__main__":
    main()
