"""Atelier d'images Higgsfield pour la Grande Traversée.

Chaque génération passe par ici : estimation du prix d'abord, génération ensuite,
image téléchargée dans sources/hf/ (non versionné), dépense notée dans
sources/hf/depenses.jsonl. La clé vit dans .env.local (ignoré par Git) et
n'est jamais affichée.

    .venv/bin/python outils/higgsfield/hf.py estimer MODELE '{"prompt": "..."}'
    .venv/bin/python outils/higgsfield/hf.py generer MODELE '{"prompt": "..."}' nom
    .venv/bin/python outils/higgsfield/hf.py total
"""
import json
import sys
import time
from pathlib import Path

import httpx
from dotenv import load_dotenv

RACINE = Path(__file__).resolve().parents[2]
load_dotenv(RACINE / ".env.local")

import higgsfield_client  # noqa: E402
from higgsfield_client import Cancelled, Completed, Failed, NSFW  # noqa: E402
from higgsfield_client.auth import get_credential_key  # noqa: E402

SORTIE = RACINE / "sources" / "hf"
JOURNAL = SORTIE / "depenses.jsonl"
API = "https://api.higgsfield.ai"


def estimer(modele: str, arguments: dict) -> float | None:
    """Prix annoncé par Higgsfield pour cette demande, en dollars US (None si inconnu)."""
    try:
        r = httpx.post(f"{API}/estimate/{modele}", json=arguments, timeout=30,
                       headers={"Authorization": f"Key {get_credential_key()}"})
        if r.status_code != 200:
            return None
        return float(r.json().get("usd"))
    except (httpx.HTTPError, ValueError, TypeError):
        return None


def televerser(chemin: Path) -> str:
    """Envoie une image de référence et rend son adresse publique."""
    return higgsfield_client.upload_file(chemin)


def generer(modele: str, arguments: dict, nom: str, plafond: float = 0.5) -> list[Path]:
    """Génère, télécharge, note la dépense. Refuse si l'estimation dépasse le plafond."""
    prix = estimer(modele, arguments)
    if prix is not None and prix > plafond:
        raise RuntimeError(f"{modele} : {prix} $ dépasse le plafond de {plafond} $")
    dernier = {}
    resultat = higgsfield_client.subscribe(modele, arguments=arguments,
                                           on_queue_update=lambda e: dernier.update(e=e))
    etat = dernier.get("e")
    statut = str((resultat or {}).get("status", "")).lower()
    if isinstance(etat, (NSFW, Cancelled, Failed)) or statut in ("nsfw", "failed", "canceled", "cancelled"):
        raise RuntimeError(f"{modele} : demande refusée ou échouée ({statut or type(etat).__name__})")
    urls = [i["url"] for i in (resultat or {}).get("images", []) if i.get("url")]
    if not urls and (resultat or {}).get("video", {}).get("url"):
        urls = [resultat["video"]["url"]]
    if not isinstance(etat, (Completed, type(None))) or not urls:
        raise RuntimeError(f"{modele} : rien de rendu (clés {sorted((resultat or {}).keys())})")
    SORTIE.mkdir(parents=True, exist_ok=True)
    fichiers = []
    for k, url in enumerate(urls):
        ext = Path(url.split("?")[0]).suffix or ".png"
        f = SORTIE / (f"{nom}{ext}" if len(urls) == 1 else f"{nom}_{k}{ext}")
        f.write_bytes(httpx.get(url, timeout=120, follow_redirects=True).content)
        fichiers.append(f)
    with JOURNAL.open("a", encoding="utf-8") as j:
        j.write(json.dumps({"t": time.strftime("%Y-%m-%d %H:%M"), "modele": modele, "nom": nom,
                            "usd": prix, "prompt": arguments.get("prompt", "")[:160]}, ensure_ascii=False) + "\n")
    return fichiers


def total() -> float:
    if not JOURNAL.exists():
        return 0.0
    return sum(float(json.loads(l).get("usd") or 0) for l in JOURNAL.read_text(encoding="utf-8").splitlines() if l.strip())


if __name__ == "__main__":
    action = sys.argv[1] if len(sys.argv) > 1 else "total"
    if action == "estimer":
        print(estimer(sys.argv[2], json.loads(sys.argv[3])))
    elif action == "generer":
        for f in generer(sys.argv[2], json.loads(sys.argv[3]), sys.argv[4]):
            print(f.relative_to(RACINE))
    else:
        print(f"{total():.3f} $")
