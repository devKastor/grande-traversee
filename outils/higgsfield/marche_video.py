"""La marche par vidéo (A9) : une pose peinte devient un cycle de marche sur place (Seedance 2.5, image vers vidéo),
puis la vidéo est découpée en images détourées.

    .venv/bin/python outils/higgsfield/marche_video.py <source> <nom> [images] [début] [longueur du cycle]
      <source> : l'image brute de sources/hf/ (ex. heros_paladin_femme_profil)
      <nom>    : préfixe de sortie dans assets/heros_hd/ (ex. paladin_femme_profil) -> <nom>_marche_<k>.webp
Coût : 0,12 $ la seconde en 480p (5 s : environ 0,60 $). Demande imageio-ffmpeg dans le venv.
"""
import subprocess
import sys
from pathlib import Path

import imageio_ffmpeg

sys.path.insert(0, str(Path(__file__).parent))
import hf  # noqa: E402
from detourer import boite_commune, detourer  # noqa: E402

DEST = hf.RACINE / "assets" / "heros_hd"
MODELE = "bytedance/seedance-2.5/image-to-video"
CONSIGNE = ("The same character walks in place on the spot: a smooth, natural, looping walk cycle, both legs stepping "
            "alternately, arms swinging, clothes and hair moving with the steps. Static camera, fixed framing, the "
            "character stays centered and does not travel across the frame, same viewing angle as the image. "
            "The flat pure green background stays perfectly unchanged, no shadow, no ground.")


def main() -> None:
    source, nom = sys.argv[1], sys.argv[2]
    n = int(sys.argv[3]) if len(sys.argv) > 3 else 8
    deja = sorted(hf.SORTIE.glob(f"marche_{nom}.mp4"))
    if deja:
        video = deja[0]    # déjà générée (payée) : on ne fait que la redécouper
    else:
        img = next(iter(sorted(hf.SORTIE.glob(f"{source}.*"))))
        url = hf.televerser(img)
        video = hf.generer(MODELE, {"prompt": CONSIGNE, "image_url": url, "duration": 5, "resolution": "480p",
                                    "aspect_ratio": "1:1"}, f"marche_{nom}", plafond=0.7)[0]
    print("vidéo :", video)
    # Toutes les images de la vidéo, gardées dans sources/hf/ (non versionné) pour choisir le cycle à l'œil.
    garde = hf.SORTIE / f"marche_{nom}"
    garde.mkdir(exist_ok=True)
    if not any(garde.glob("i_*.png")):
        subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(), "-loglevel", "error", "-i", str(video),
                        f"{garde}/i_%04d.png"], check=True)
    toutes = sorted(garde.glob("i_*.png"))
    print(len(toutes), "images dans la vidéo")
    # Le cycle choisi : première image et longueur (en images) passées en option, sinon une seconde au milieu.
    debut = int(sys.argv[4]) if len(sys.argv) > 4 else len(toutes) // 3
    longueur = int(sys.argv[5]) if len(sys.argv) > 5 else len(toutes) // 5
    choisies = [str(toutes[debut + k * longueur // n]) for k in range(n)]
    cadre = boite_commune(choisies)    # un seul cadre : le corps ne bouge pas d'une image à l'autre
    for k, f in enumerate(choisies):
        detourer(f, str(DEST / f"{nom}_marche_{k}.webp"), boite_fixe=cadre)
    print(f"dépense totale : {hf.total():.3f} $")


if __name__ == "__main__":
    main()
