#!/usr/bin/env python3
"""Extrait du générateur LPC les pièces de personnage du jeu (animation de marche).

Usage : python3 -I outils/lpc_extraire.py sources/lpc-perso
Produit assets/lpc/ (planches PNG), assets/lpc/catalogue.json et CREDITS-LPC.md.
Seules les images sont copiées ; aucun code du dépôt n'est exécuté.
"""
import json, os, shutil, sys

RACINE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.abspath(sys.argv[1])
DEFS = os.path.join(SRC, "sheet_definitions")
SHEETS = os.path.join(SRC, "spritesheets")
SORTIE = os.path.join(RACINE, "assets", "lpc")

# id du jeu -> définition LPC
PIECES = {
    "corps": "body/body.json",
    "tete_femme": "head/heads/human/heads_human_female.json",
    "tete_homme": "head/heads/human/heads_human_male.json",
    # Coiffures
    "ch_longue": "hair/long/hair_long.json",
    "ch_longue_raie": "hair/long/hair_long_center_part.json",
    "ch_tresse": "hair/braids/hair_braid.json",
    "ch_queue": "hair/braids/hair_ponytail.json",
    "ch_queue_haute": "hair/braids/hair_high_ponytail.json",
    "ch_chignon": "hair/braids/hair_bangs_bun.json",
    "ch_carre": "hair/bob/hair_bob.json",
    "ch_bouclee": "hair/curly/hair_curly_long.json",
    "ch_courte": "hair/short/hair_plain.json",
    "ch_ebouriffee": "hair/short/hair_messy1.json",
    "ch_afro": "hair/afro/hair_afro.json",
    "ch_crete": "hair/bald/hair_longhawk.json",
    "ch_rase": "hair/bald/hair_buzzcut.json",
    # Barbes
    "barbe_courte": "hair/beards/beards_trimmed.json",
    "barbe_pleine": "hair/beards/beards_beard.json",
    "barbe_hiver": "hair/beards/beards_winter.json",
    # Fantaisie
    "oreilles_elfiques": "head/ears/head_ears_elven.json",
    "cornes": "head/appendages/head_horns_curled.json",
    "ailes_plumes": "body/wings/wings_feathered.json",
    "ailes_chauve_souris": "body/wings/wings_bat.json",
    # Vêtements
    "pantalon": "legs/pants/legs_pants.json",
    "bottes": "feet/boots/feet_boots_revised.json",
    "robe": "torso/shirts/torso_clothes_robe.json",
    "manches_longues": "torso/shirts/longsleeve/torso_clothes_longsleeve.json",
    "tunique": "torso/shirts/torso_clothes_tunic.json",
    "veste": "torso/vest/torso_clothes_vest.json",
    "sans_manches": "torso/shirts/sleeveless/torso_clothes_sleeveless2.json",
    "armure_cuir": "torso/armour/torso_armour_leather.json",
    "armure_plaques": "torso/armour/torso_armour_plate.json",
    "tabard": "torso/jacket/torso_jacket_tabard.json",
    "cape": "torso/cape/cape_solid.json",
    "ceinture": "torso/waist/belt_leather.json",
    "capuche": "headwear/coverings/hoods/hat_hood_cloth.json",
    "chapeau_mage": "headwear/hats/magic/hat_magic_wizard.json",
    "chapeau_barde": "headwear/hats/caps/hat_cap_leather_feather.json",
    # Tenue légère
    "camisole": "torso/shirts/sleeveless/torso_clothes_sleeveless_tanktop.json",
    "veste_ouverte": "torso/vest/torso_clothes_vest_open.json",
    "short": "legs/shorts/legs_shorts.json",
    "jupe_fendue": "legs/skirts/legs_skirts_slit.json",
    "pagne": "legs/skirts/legs_skirts_legion.json",
    "sandales": "feet/feet_sandals.json",
    "brassards": "arms/wrists/arms_bracers.json",
    # Armes
    "baton_noueux": "weapons/magic/weapon_magic_gnarled.json",
    "baton_simple": "weapons/magic/weapon_magic_simple.json",
    "hache": "weapons/blunt/weapon_blunt_waraxe.json",
    "masse": "weapons/blunt/weapon_blunt_mace.json",
    "dague": "weapons/sword/weapon_sword_dagger.json",
    "epee_longue": "weapons/sword/weapon_sword_longsword.json",
    "carquois": "torso/backpack/quiver.json",
    "bouclier": "weapons/shields/shield_kite.json",
}

SEXES = {"femme": "female", "homme": "male"}


def charger(p):
    with open(p, encoding="utf-8") as f:
        return json.load(f)


def base_materiau(mat):
    meta = os.path.join(SRC, "palette_definitions", mat, f"meta_{mat}.json")
    return charger(meta)["base"]


def materiaux(d):
    rec = d.get("recolors")
    if not rec:
        return []
    if "material" in rec:
        rec = {"color_1": rec}
    out = []
    for k in sorted(rec):
        c = rec[k]
        if isinstance(c, dict) and c.get("material"):
            out.append([c["material"], c.get("base") or base_materiau(c["material"])])
    return out


def main():
    if os.path.isdir(SORTIE):
        shutil.rmtree(SORTIE)
    os.makedirs(SORTIE)
    catalogue = {"pieces": {}, "palettes": {}}
    utilises = []
    credits = []
    for pid, rel in PIECES.items():
        d = charger(os.path.join(DEFS, rel))
        variantes = [v.replace(" ", "_") for v in d.get("variants") or []]
        piece = {"nom": d.get("name"), "materiaux": materiaux(d), "variantes": variantes, "couches": {}}
        for sexe, cle in SEXES.items():
            couches = []
            for lk in sorted(k for k in d if k.startswith("layer_")):
                L = d[lk]
                if L.get("custom_animation") or not L.get(cle):
                    continue
                base = L[cle]
                dest_dir = os.path.join(SORTIE, pid, sexe)
                if variantes:
                    trouve = []
                    for v in variantes:
                        f = os.path.join(SHEETS, base, "walk", v + ".png")
                        if os.path.exists(f):
                            os.makedirs(dest_dir, exist_ok=True)
                            shutil.copy(f, os.path.join(dest_dir, f"{lk}_{v}.png"))
                            trouve.append(v)
                    if not trouve:
                        continue
                    piece["variantes"] = trouve
                    fichier = f"res://assets/lpc/{pid}/{sexe}/{lk}_{{v}}.png"
                else:
                    f = os.path.join(SHEETS, base, "walk.png")
                    if not os.path.exists(f):
                        continue
                    os.makedirs(dest_dir, exist_ok=True)
                    shutil.copy(f, os.path.join(dest_dir, f"{lk}.png"))
                    fichier = f"res://assets/lpc/{pid}/{sexe}/{lk}.png"
                couches.append({"z": L.get("zPos", 0), "fichier": fichier})
                utilises.append(base.rstrip("/"))
            if couches:
                piece["couches"][sexe] = couches
        if not piece["couches"]:
            print("ABSENT :", pid, rel)
            continue
        catalogue["pieces"][pid] = piece
        for c in d.get("credits", []):
            credits.append(c)
    for mat in ["body", "hair", "cloth", "metal", "eye"]:
        catalogue["palettes"][mat] = charger(os.path.join(SRC, "palette_definitions", mat, f"{mat}_ulpc.json"))
    with open(os.path.join(SORTIE, "catalogue.json"), "w", encoding="utf-8") as f:
        json.dump(catalogue, f, ensure_ascii=False, indent=1)
    # Crédits : seulement les entrées qui couvrent un fichier utilisé
    vus, lignes = set(), []
    for c in credits:
        fic = c.get("file", "")
        if not any(u.startswith(fic) or fic.startswith(u) for u in utilises):
            continue
        cle = (fic, tuple(c.get("authors", [])))
        if cle in vus:
            continue
        vus.add(cle)
        lignes.append(f"- **{fic}** — {', '.join(c.get('authors', []))} — {', '.join(c.get('licenses', []))}"
                      + (f"\n  {' '.join(c.get('urls', []))}" if c.get("urls") else ""))
    with open(os.path.join(RACINE, "CREDITS-LPC.md"), "w", encoding="utf-8") as f:
        f.write("# Crédits des images de personnages (LPC)\n\n"
                "Tirées du Universal LPC Spritesheet Character Generator "
                "(https://github.com/LiberatedPixelCup/Universal-LPC-Spritesheet-Character-Generator).\n"
                "Licences des artistes ci-dessous (CC-BY-SA 3.0, GPL 3.0, OGA-BY, CC0…).\n\n")
        f.write("\n".join(lignes) + "\n")
    print(len(catalogue["pieces"]), "pièces,", len(lignes), "crédits")


main()
