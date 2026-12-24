"""Essai de l'API Higgsfield : une vidéo de 5 s avec Seedance 2.5.

La clé vit dans .env.local, à la racine du projet (ignoré par Git),
sous la forme HF_KEY=identifiant:secret. Ce script ne l'affiche jamais.

Lancer depuis la racine du projet :
    .venv/bin/python outils/higgsfield/main.py
Chaque lancement est une génération facturée.
"""
import sys
from pathlib import Path

from dotenv import load_dotenv

RACINE = Path(__file__).resolve().parents[2]
load_dotenv(RACINE / ".env.local")

import higgsfield_client  # noqa: E402  (après le chargement de la clé)
from higgsfield_client import Cancelled, Completed, Failed, NSFW  # noqa: E402
from higgsfield_client.exceptions import (  # noqa: E402
    CredentialsMissedError,
    HiggsfieldClientError,
)

MODELE = "bytedance/seedance-2.5/text-to-video"
ARGUMENTS = {
    "prompt": "A cinematic scene at sunset",
    "duration": 5,
    "resolution": "720p",
    "aspect_ratio": "16:9",
}


def main() -> int:
    dernier = {"etat": None}

    def suivi(etat):
        # subscribe rend la réponse même quand la demande échoue :
        # on garde le dernier état pour juger nous-mêmes.
        dernier["etat"] = etat
        print("État :", type(etat).__name__, flush=True)

    try:
        resultat = higgsfield_client.subscribe(
            MODELE,
            arguments=ARGUMENTS,
            on_enqueue=lambda rid: print("Demande en file :", rid, flush=True),
            on_queue_update=suivi,
        )
    except CredentialsMissedError:
        print("Clé absente : ajoute HF_KEY=identifiant:secret dans .env.local.")
        return 2
    except HiggsfieldClientError as erreur:
        print("Refus de l'API :", erreur)
        return 1

    etat = dernier["etat"]
    statut = str((resultat or {}).get("status", "")).lower()
    if isinstance(etat, NSFW) or statut == "nsfw":
        print("Demande refusée par la modération.")
        return 1
    if isinstance(etat, Cancelled) or statut in ("canceled", "cancelled"):
        print("Demande annulée.")
        return 1
    if isinstance(etat, Failed) or statut == "failed":
        print("Génération échouée.")
        return 1

    url = ((resultat or {}).get("video") or {}).get("url")
    if not isinstance(etat, Completed) or not url:
        print("Aucune vidéo rendue. Clés de la réponse :", sorted((resultat or {}).keys()))
        return 1
    print("Vidéo :", url)
    return 0


if __name__ == "__main__":
    sys.exit(main())
