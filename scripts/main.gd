extends Node
## Point d'entrée : menu de création, puis La Hurlante.
## Outils de vérification (après « -- ») :
##   --carte <fichier.png>             exporte la carte de l'île
##   --capture-creation <fichier.png>  capture le menu de création
##   --capture-monde <fichier.png>     capture le départ à Ambiosse

const Sac = preload("res://scripts/sac.gd")
const Ile = preload("res://scripts/ile.gd")
const Monde = preload("res://scripts/monde.gd")
const Creation = preload("res://scripts/creation.gd")
const Apparence = preload("res://scripts/apparence.gd")
const Sauvegarde = preload("res://scripts/sauvegarde.gd")
const Metiers = preload("res://scripts/metiers.gd")
const FeuDeCamp = preload("res://scripts/feu_de_camp.gd")


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	Sauvegarde.muette = not args.is_empty()
	if "--parties" in args:     # un bac à sable de parties, pour les captures : --parties res://tests/_essai_feu/
		Sauvegarde.racine = args[args.find("--parties") + 1]
	if "--carte" in args:
		var ile = load("res://scripts/%s.gd" % args[args.find("--region") + 1].replace("hurlante", "ile")).new() if "--region" in args else Ile.new()
		if "--bastion" in args:
			ile.bastion = true
			ile.variante = "bastion"
		ile.generer(7)
		ile.image_reduite(4).save_png(args[args.find("--carte") + 1])
		get_tree().quit()
		return
	if "--capture-creation" in args:
		_ouvrir_creation()
		for cle in ["classe", "sexe", "coiffure", "fantaisie", "style"]:
			var n := args.find("--" + cle)
			if n >= 0:
				var c = get_child(0)
				c.d[cle] = args[n + 1]
				c.apercu.montrer(c.d)
				for k in c.valeurs:
					c._afficher(k)
				c._role()
		await _capturer(args[args.find("--capture-creation") + 1])
		return
	if "--capture-menu" in args:
		var mm = _lancer_monde(Apparence.defaut())
		get_window().size = Vector2i(1600, 900)
		mm.hud.basculer_menu()
		if "--commandes" in args:
			await get_tree().process_frame
			mm.hud._ouvrir_commandes()
			await get_tree().process_frame
			mm.hud._commandes._attendre("parler")
			await get_tree().create_timer(0.5).timeout
		await _capturer(args[args.find("--capture-menu") + 1])
		return
	if "--capture-monde" in args:
		var d: Dictionary = Apparence.defaut()
		d["classe"] = "archer"
		d["fantaisie"] = "oreilles_elfiques"
		var m = _lancer_monde(d)
		if "--retour" in args:     # le bouton « Retour à l'accueil » du menu : le feu de camp revient
			for i in 20:
				await get_tree().process_frame
			m._retour_accueil()
		if "--creatures" in args:
			# Trois compagnes de test, et l'aventurier au milieu des Lucibées (sans rencontre).
			for i in 10:
				await get_tree().process_frame
			m._repit = 9999.0
			m.equipe = [{"id": "braisille", "niveau": 5}, {"id": "hurlevent", "niveau": 4}, {"id": "sinuane", "niveau": 3}]
			if "--equipe" in args:
				m.equipe = []
				for id in args[args.find("--equipe") + 1].split(","):
					m.equipe.append({"id": id, "niveau": 5})
			m._former_equipe()
			for c in m.sauvages:
				if c.fiche["id"] == "lucibee":
					m.joueur.position = c.position + Vector2(-60, 10)
					break
			for i in 60:
				m.joueur.position.x += 4
				await get_tree().process_frame
			for i in 30:
				await get_tree().process_frame
		if "--forge" in args:
			# La forge bâtie, et (avec --atelier forge|alchimie) l'atelier ouvert, sac garni pour l'essai.
			for i in 10:
				await get_tree().process_frame
			m.quetes["forge"] = 2
			m._poser_forge()
			if "--atelier" in args:
				m.quetes.merge({"sac_obsidienne": 2, "sac_sel": 3, "sac_fer": 5, "sac_cuivre": 1, "sac_armoise": 2,
					"sac_fiole": 1, "sac_trefle": 1, "forge_rang": 1, "alchimie_rang": 1, "forge_xp": 3, "alchimie_xp": 1,
					"enchant_rang": 1, "sac_encre_runique": 2, "sac_eclat_fil": 3})
				if "--niveau" in args:    # un héros de ce niveau, assez de fer pour forger
					m.aventurier_etat["niveau"] = int(args[args.find("--niveau") + 1])
					m.quetes.merge({"sac_lingot_fer": 9, "sac_lingot_cuivre": 6}, true)
				if "--maitre" in args:    # rang maître, de quoi faire un grand soin ; la liste défile jusqu'en bas
					m.quetes.merge({"alchimie_rang": 3, "sac_lotus": 4, "sac_veilleuse": 2, "sac_perle_cendre": 2, "sac_ambre_dune": 1}, true)
				if args[args.find("--atelier") + 1] == "enchant":
					m.aventurier_etat["porte"] = {"arme": "epee_fer", "tete": "casque_cuivre"}
					m.aventurier_etat["equipements"] = ["gants_cuir"]
				m._ouvrir_atelier(args[args.find("--atelier") + 1])
				await get_tree().process_frame
				if "--maitre" in args:
					await get_tree().process_frame
					var at := get_tree().root.find_children("*", "ScrollContainer", true, false)
					for sc in at:
						sc.scroll_vertical = 100000
				if "--fabriquer" in args:
					if "--defiler" in args:    # la liste défilée : elle doit rester là après la fabrication
						for i in 4:
							await get_tree().process_frame
						m.combat._defile.scroll_vertical = 150
						await get_tree().process_frame
						print("MAX=", m.combat._defile.get_v_scroll_bar().max_value)
						print("AVANT=", m.combat._defile.scroll_vertical)
					m.combat._fabriquer(m.combat._recettes()[0])
					if "--defiler" in args:
						for i in 4:
							await get_tree().process_frame
						print("APRES=", m.combat._defile.scroll_vertical)
				if "--remettre" in args:    # la première quête de métier remise
					await get_tree().process_frame
					for b in m.combat._demandes.get_child(0).find_children("*", "Button", true, false):
						b.pressed.emit()
					await get_tree().process_frame
					print("REMIS=", m.combat._message.text, " SIG=", m.quetes.get("sig_lame_kadir"))
				if "--fiche" in args:    # la fiche d'une pièce de forge, et cinq pièces sorties de la forge
					var rs: Array = m.combat._recettes().filter(func(r): return str(r[0]).begins_with("eq_"))
					print("FICHE=\n", rs[0][5])
					for i in 5:
						m.combat._fabriquer(rs[0])
						print("FORGEE=", m.combat._message.text)
				await get_tree().create_timer(0.6).timeout
				print("FIOLES=", m.quetes.get("sac_fiole"), " POTIONS=", m.quetes.get("potions"), " XP=", m.quetes.get("forge_xp"), " ENCHANT=", m.aventurier_etat.get("enchant", {}), " ENCRE=", m.quetes.get("sac_encre_runique"))
		if "--recolte" in args:
			# Devant le premier filon ou la première plante du métier donné, appris, puis une récolte.
			for i in 10:
				await get_tree().process_frame
			var metier: String = args[args.find("--recolte") + 1]
			m.quetes[metier + "_rang"] = 1
			for r in m.recoltes:
				if r.def[2] == metier and int(r.def[7]) == 1 and ("--ressource" not in args or r.def[0] == args[args.find("--ressource") + 1]):
					m.joueur.position = r.position + Vector2(-26, 4)
					break
			for i in 10:
				await get_tree().process_frame
			print("RECOLTES=", m.recoltes.size(), " INDICE=", m.hud.indice.text)
			m._recolter(m._recolte_proche)
			await get_tree().create_timer(1.2).timeout
			print("SAC=", m.quetes.filter(func(k): return k.begins_with("sac_")) if false else m.quetes, " XP=", m.quetes.get(metier + "_xp"))
		if "--interieur" in args:
			# Entre dans la maison n (rang dans la liste des portes) et avance de deux pas.
			for i in 10:
				await get_tree().process_frame
			m.equipe = [{"id": "braisille", "niveau": 5}]
			m._former_equipe()
			m._entrer(m._portes[int(args[args.find("--interieur") + 1])])
			for i in 20:
				m.joueur.position.y -= 2
				await get_tree().process_frame
			for i in 20:
				await get_tree().process_frame
			print("PORTES=", m._portes.size(), " DEDANS=", m._porte_active["nom"], " COFFRE=", m.dedans.coffre)
			if "--lire" in args:
				# S'approche du premier objet à lire de la pièce et l'examine.
				var ls: Array = JSON.parse_string(FileAccess.get_file_as_string("res://donnees/lectures.json")).get(m._porte_active["genre"], [])
				if not ls.is_empty():
					m.joueur.position = m.dedans.case_px(Vector2i(int(ls[0][0]), int(ls[0][1]) + 1))
					for i in 5:
						await get_tree().process_frame
					print("LECTURE=", m._lecture, " INDICE=", m.hud.indice.text)
					m._lire(m._lecture)
			if "--sortie" in args:
				m._fouiller()
				m.joueur.position = m.dedans.case_px(Vector2i(m.dedans.porte.x, m.dedans.lh)) + Vector2(0, 4)
				for i in 5:
					await get_tree().process_frame
				print("DEHORS=", m.dedans == null, " PIECES=", m.quetes.get("pieces"), " POS_OK=", m.ile.marchable_px(m.joueur.position))
		if "--donjon" in args:
			# Entre dans les Ruines de Tal-Ashir, salle n ; --vaincre fait tomber ses gardiens.
			for i in 10:
				await get_tree().process_frame
			m.equipe = [{"id": "braisille", "niveau": 9}]
			m._former_equipe()
			var quel := "citernes" if "--citernes" in args else ("racines" if "--racines" in args else ("mine_est" if "--mine" in args else ("voutes" if "--voutes" in args else ("caverne_givre" if "--caverne" in args else ("faille_envers" if "--faille" in args else ("seuil" if "--seuil" in args else "tal_ashir"))))))
			var porte: Dictionary = m._portes.filter(func(p): return p["genre"] == "donjon" and p.get("donjon", "") == quel)[0]
			m._entrer(porte)
			m._entrer_salle(int(args[args.find("--donjon") + 1]))
			for i in 30:
				await get_tree().process_frame
			print("SALLE=", m._salle, " GARDIENS=", m.gardiens.size(), " INDICE=", m.hud.indice.text)
			if "--vaincre" in args:
				for g in m.gardiens.duplicate():
					m._fin_combat("victoire", g)
				await get_tree().create_timer(1.5).timeout
				print("APRES=", m.gardiens.size(), " BOSS=", m.quetes.get(m._donjon + "_boss"), " EQ=", m.aventurier_etat.get("equipements"))
				if m.dedans.coffre.x >= 0:
					m._fouiller()
				if m.dedans.haut.x >= 0:
					m.joueur.position = m.dedans.seuil_haut()
					for i in 5:
						await get_tree().process_frame
					print("SUIVANTE=", m._salle)
			if "--combattre" in args:
				m._repit = 0.0
				m._rencontre(m.gardiens[0])
				await get_tree().create_timer(3.5).timeout
		if "--fadil" in args:     # à côté de la caravane de Fadil, sur la route du sel (après 6 s de marche)
			for i in 10:
				await get_tree().process_frame
			m._repit = 9999.0
			m.joueur.position = Vector2(30, 30) * 32
			await get_tree().create_timer(6.0).timeout
			var f = m.habitants.filter(func(h): return h.donnees["id"] == "fadil")[0]
			print("CARAVANE=", m._caravane.size(), " FADIL=", f.position / 32.0, " I=", m._caravane_i)
			m.joueur.position = f.position + Vector2(90, 30)
			m._camera(true)
			await get_tree().create_timer(0.6).timeout
		if "--fin-dialogue" in args:     # fin d'une conversation avec un ranch déjà établi (--ranch-neuf : établi à l'instant)
			for i in 10:
				await get_tree().process_frame
			m.quetes["ranch"] = 1
			m._avant_dialogue = m.quetes.duplicate()
			if "--ranch-neuf" in args:
				m._avant_dialogue.erase("ranch")
			if "--relais" in args:     # Orvent : les quatre relais vus pendant ce dialogue
				for r in ["camp", "gue", "collines", "sud"]:
					m.quetes["relais_" + r] = 1
			m._fin_dialogue()
			await get_tree().create_timer(0.5).timeout
			if "--relais" in args:
				print("SAC_PLACES=", m.quetes.get("places_sac"), " MESSAGER=", m.quetes.get("sac_messager"), " TRACES=", m.ile.traces.size())
				m.hud.basculer_plan()
				await get_tree().create_timer(0.5).timeout
		if "--traces" in args:     # la route du sel et les sentiers de Korrun appris : le plan de la région
			for i in 10:
				await get_tree().process_frame
			m.quetes.merge({"trace_sel": 1, "trace_chasseurs": 1}, true)
			m._traces_connues()
			m.hud.maj_carte()
			m.hud.basculer_plan()
			await get_tree().create_timer(0.8).timeout
		if "--trace-tilda" in args:     # la quête des bornes rendue, la quatrième relevée : le plan de la région
			for i in 10:
				await get_tree().process_frame
			m.quetes.merge({"bornes": 2, "borne4_relevee": 1}, true)
			m._traces_connues()
			m.hud.maj_carte()
			m.joueur.position = Vector2(m.ile.lieux["borne2"]) * m.ile.T + Vector2(40, 20)
			m._camera(true)
			await get_tree().create_timer(0.5).timeout
			if "--ouvrir-plan" in args:
				m.hud.basculer_plan()
			await get_tree().create_timer(0.8).timeout
		if "--plan-monde" in args:
			for i in 10:
				await get_tree().process_frame
			m.hud.basculer_plan()
			m.hud.montrer_monde(true)
			await get_tree().create_timer(1.0).timeout
		if "--arene" in args:
			# Entre dans l'Arène des Mirages ; --epreuve n lance l'épreuve n, --gagner la donne gagnée.
			for i in 10:
				await get_tree().process_frame
			m.equipe = [{"id": "braisille", "niveau": 12}, {"id": "gueulombre", "niveau": 11}, {"id": "lucibee", "niveau": 10}, {"id": "sinuane", "niveau": 10}]
			m._former_equipe()
			m._entrer(m._portes.filter(func(p): return p["genre"] == "arene")[0])
			for i in 30:
				await get_tree().process_frame
			print("DRESSEURS=", m._dresseurs.map(func(h): return h.donnees["nom"]), " PORTES=", m._portes.size())
			if "--epreuve" in args:
				var n := int(args[args.find("--epreuve") + 1])
				m._epreuve(n)
				await get_tree().create_timer(6.0).timeout
				print("EQUIPE_COMBAT=", m.combat.equipe.size(), " ENNEMI=", m.combat.ennemi["nom"])
				if "--gagner" in args:
					var cb = m.combat
					cb._fin = "victoire"
					cb.fini.emit("victoire")
					cb.queue_free()
					await get_tree().create_timer(10.5).timeout
					print("SCEAUX=", m.quetes.get("sceaux"), " ARENES=", m.quetes.get("arenes_gagnees"), " EQ=", m.aventurier_etat.get("equipements"))
		if "--repousse" in args:     # les palmes 0 à 3 ont repoussé, 4 à 6 pas encore : il doit en rester quatre
			for o in m.objets.duplicate():
				if o.compteur == "palmes_ramassees":
					m.objets.erase(o)
					o.queue_free()
			m.quetes["temps_jeu"] = 1000.0
			for n in 7:
				m.quetes["pris_palmes_ramassees_%d" % n] = 500.0 if n < 4 else 1000.0 + m.REPOUSSE_OBJET
			m._repousser_objets()
			print("PALMES=", m.objets.filter(func(o): return o.compteur == "palmes_ramassees").size())
		if "--commis" in args:     # Ewen voyage avec l'aventurier ; --panneau : son panneau, avec du sac et du coffre
			m.quetes.merge({"ranch": 1, "commis": 2, "sac_branche": 14, "potions": 3, "depot_sac_fer": 6, "depot_sac_mousse": 2}, true)
			m._installer_ranch()
			m._poser_commis()
			for i in 40:
				m.joueur.position += Vector2(2, 0)
				await get_tree().process_frame
			if "--trouve" in args:     # Ewen ramasse ce qui pousse là (on insiste jusqu'à la trouvaille)
				for i in 40:
					m._ewen_cherche = 0.0
					m._ewen_trouve(0.016)
					if m.quetes.has("ewen_trouve_" + m.region):
						break
				print("TROUVE zone=", m.ile.Zone.keys()[m.ile.zone_px(m.joueur.position)], " cle=", m.quetes.get("ewen_trouve_" + m.region), " sel=", m.quetes.get("sac_sel"))
			if "--panneau" in args:
				m._ouvrir_commis()
				await get_tree().create_timer(0.6).timeout
				m.combat.aller = {"sac_branche": 14}
				m.combat.retour = {"sac_fer": 6}
				m.combat._maj()
		if "--veillee" in args:     # le ranch d'Ambiosse, la nuit : le feu, les bêtes en rond, Ewen
			m.quetes["ranch"] = 2
			m.quetes["region_orvent"] = 1
			for id in ["braisille", "lucibee", "plumaube", "vitrogarde", "sinuane"]:
				m.ranch.append({"id": id, "niveau": 6})
			m._installer_ranch()
			m._horloge = m.JOUR_SECONDES + 5.0
			m._cycle_nuit = true
			m._souk_nuit_voulu = true
			m._nuit(true, 0.1)
			m._souk_de_nuit(true)
			m.joueur.position = m._feu_ranch.position + Vector2(-70, 40)
			m._camera(true)
			for i in 30:
				await get_tree().process_frame
			m.joueur.position = m._feu_ranch.position + Vector2(-60, 30)
			print("VEILLEE betes=", m._ranch_betes.size(), " dite=", m._veillee_dite)
		if "--bocal" in args:     # le filet de Saule : on reste immobile la nuit sous la Sylve, le bocal se remplit
			m.quetes["filet_lucioles"] = 1
		if "--souk-nuit" in args:     # la nuit tombe d'office : lanternes, Nassim, Yara, lanternelles
			m._horloge = m.JOUR_SECONDES + 5.0
			m._cycle_nuit = true
			m._souk_nuit_voulu = true
			m._nuit(true, 0.1)
			m._souk_de_nuit(true)
			if "--souffle" in args:     # Maïwenn a appris les souffles : le héros devant la flamme de port
				m.quetes["souffles_appris"] = 1
				var src: Vector2 = m._source_souffle()
				m.joueur.position = src + Vector2(-60, 50)
				m._camera(true)
				for i in 300:
					m._lire_souffle(0.016)
				print("SOUFFLE ", m.region, " ", m.quetes.get("souffle_" + m.region, 0), " ", m._page_souffles().length())
			if "--bocal" in args:
				for i in 400:
					m._remplir_bocal(0.016)
				print("BOCAL ", m.quetes.get("bocal_lucioles", 0))
			print("NUIT ", m.region, " objets=", m._souk_nuit.size(), " ", m._souk_nuit.map(func(n): return n.position if n is Node2D else null))
		if "--maree" in args:     # la marée basse : le héros sur la grève, près de la barque
			print("MAREE flaques=", m._flaques.size(), " coffre=", m._coffre_barque != null)
			if m._coffre_barque != null:
				m.joueur.position = m._coffre_barque.position + (Vector2(-10, 4) if "--prendre" in args else Vector2(-120, -40))
				if "--prendre" in args:
					for i in 10:
						await get_tree().process_frame
					print("MAREE coffre_pris=", m.quetes.get("maree_coffre", 0), " pieces=", m.quetes.get("pieces", 0))
		if "--epave" in args:     # la marée basse chez la Houle : l'épave de la Mouette-Grise, le héros à côté
			print("EPAVE flaques=", m._flaques.size(), " epave=", m._epave != null, " coffre=", m._coffre_barque != null)
			if m._epave != null:
				m.joueur.position = m._epave.position + Vector2(-80 if "--lire" not in args else -40, -26)
				m._camera(true)
		if "--yara" in args:     # l'étal de Yara, la nuit : sa curiosité et le rachat des objets rares
			m.quetes.merge({"sac_ambre_dune": 2, "sac_dent_scorbrase": 3, "sac_sel": 4, "pieces": 200}, true)
			m._ouvrir_sac(true, false, false, "", true)
			for i in 20:
				await get_tree().process_frame
			print("YARA offre=", m._yara_offre)
		if "--ciel" in args:     # avec la lunette, une nuit dehors : la constellation de la région se reconnaît
			m.quetes["lunette"] = 1
			for i in 8:
				m._lire_le_ciel(1.0)
			print("CIEL ", m.region, "=", m.quetes.get("constellation_" + m.region, 0), " total=", m.quetes.get("constellations", 0))
		if "--guetter" in args:     # la quête des étoiles suivie, de jour : le suivi dit d'attendre la nuit
			m.quetes.merge({"etoiles": 1, "suivie": "etoiles"}, true)
			for i in 20:
				await get_tree().process_frame
			print("CONSEIL=", m.suivi.distance.text)
		if "--etoile" in args:     # une étoile tombe tout de suite, le héros hors des rues
			m.quetes["etoiles"] = 1
			if "--lieu" not in args:
				m.joueur.position = m.ile.lieu("relais", 6, 4)
			m._faire_tomber_etoile()
			await get_tree().create_timer(1.3).timeout    # la traînée met 0,9 s à toucher le sol
			if "--prendre" in args and m._eclat != null:
				m.joueur.position = m._eclat.position
				for i in 10:
					await get_tree().process_frame
				print("ETOILE eclats=", m.quetes.get("eclats_etoile", 0), " sac=", m.quetes.get("sac_eclat_etoile", 0))
		if "--khamsin" in args:     # le vent de Khamsin se lève tout de suite, le héros hors des rues
			if "--lieu" not in args:
				m.joueur.position = m.ile.lieu("relais", 6, 4)
			m._lever_khamsin(60.0)
			for i in 90:
				m._vent_de_khamsin(0.016)
			print("KHAMSIN ecailles=", m._ecailles_vent.size())
		if "--borne-cogue" in args:     # la borne des bergers d'Orvent, le héros tout près
			m.joueur.position = m._borne_cogue.position + Vector2(-60 if "--souk-nuit" not in args else -170, 20)
			print("BORNE ", m._borne_cogue.position, " ", m._borne_cogue.get_parent().name, " ", m._borne_cogue.visible, " ", m.joueur.position)
		if "--pousse" in args:     # la graine des Exilés plantée au pied de l'Aïeul (--grand : le jeune arbre)
			m.quetes["graines_plantees"] = 1
			m.quetes["pousse_t"] = int(float(m.quetes.get("temps_jeu", 0.0))) - (m.POUSSE_GRANDIT if "--grand" in args else 0)
			m._poser_pousse()
			m.joueur.position = m._pousse.position + Vector2(-50, 16)
			print("POUSSE ", m._pousse.position)
		if "--malle" in args:     # la malle de la caravane perdue, le héros à quelques pas
			m.quetes["malle_perdue"] = 1
			m._poser_malle()
			m.joueur.position = m._malle.position + (Vector2(0, 6) if "--prendre" in args else Vector2(-90, 20))
		if "--fondelune" in args:     # le matin d'une passe de nuit : la raie sur la grève du quai
			m.quetes["passe_nuit"] = 1
			m._poser_fondelune()
			m.joueur.position = m._fondelune.position + Vector2(-70, -10)
			m._camera(true)
		if "--selle" in args:     # en selle sur le chameau, tourné vers --dir (0 haut, 1 gauche, 2 bas, 3 droite)
			m.joueur.monter(true)
			if "--dir" in args:
				m.joueur.perso.direction = int(args[args.find("--dir") + 1])
				m.joueur._poser_dune()
		if "--lieu" in args:
			# Place l'aventurier à un lieu nommé de la région (souk, palmeraie, dents_rouges…).
			for i in 10:
				await get_tree().process_frame
			m.joueur.position = m.ile.lieu(args[args.find("--lieu") + 1], 0, 3 if not "--haut" in args else -1)
			m._camera(true)
			if "--pnj-dir" in args:
				for h in m.habitants:
					h.occupe = true
					h.perso.direction = int(args[args.find("--pnj-dir") + 1])
			if "--monture" in args:
				m.quetes["monture"] = 1
				m._basculer_monture()
				for i in 40:
					m.joueur.position.x += 1.0
					await get_tree().process_frame
				if "--dir" in args:
					m.joueur.perso.direction = int(args[args.find("--dir") + 1])
					m.joueur._poser_dune()
				print("MONTE=", m.joueur.monture != null, " VITESSE=", m.joueur.bonus_vitesse)
			if "--khamsin" in args:
				m._ombre_khamsin()
				await get_tree().create_timer(2.0).timeout
			if "--tempete" in args:
				m._tempete = -40.0
				for i in 90:
					await get_tree().process_frame
			for i in 30:
				await get_tree().process_frame
			print("LIEU=", m.ile.lieux.get(args[args.find("--lieu") + 1]), " POS=", m.joueur.position / 32.0, " H=", m.ile.H)
		if "--rampe" in args:
			# Place l'aventurier au pied de la rampe du volcan.
			for i in m.ile.W * m.ile.H:
				if m.ile.rampe[i] == 1 and m.ile.niveau[i] == 0:
					m.joueur.position = Vector2(i % m.ile.W - 3, i / m.ile.W) * m.ile.T + Vector2(16, 28)
					break
		if "--voyage" in args or "--caravane" in args or "--passage" in args or "--sentier" in args or "--montee" in args or "--crete" in args or "--nord" in args or "--houle" in args or "--cercle" in args or "--breche" in args:
			# Bastien ramène l'aventurier (ou Hamid l'emmène) : le monde renaît sur l'autre région.
			m.quetes["traversee"] = 2
			m.quetes["breche" if "--breche" in args else "cercle" if "--cercle" in args else "houle" if "--houle" in args else "nord" if "--nord" in args else "crete" if "--crete" in args else "montee" if "--montee" in args else "sentier" if "--sentier" in args else ("passage" if "--passage" in args else ("caravane" if "--caravane" in args else "voyage"))] = 1
			m._fin_dialogue()
			for i in 10:
				await get_tree().process_frame
			for e in get_children():
				if e.get("region") != null and is_instance_valid(e) and not e.is_queued_for_deletion():
					print("REGION=", e.region, " POS=", e.joueur.position, " PNJ=", e.habitants.size())
		if "--conseil" in args:
			# Le conseil du Conclave après la Faille : la cinématique, puis l'état de la quête.
			m.quetes["conseil"] = 2
			m.quetes["conseil_scene"] = 1
			m._fin_dialogue()
			await get_tree().create_timer(9.0).timeout
			print("CONSEIL SCENE=", m.quetes.get("conseil_scene"), " CINE=", m.combat != null)
		if "--vol" in args:
			# La marque de la Brèche : le vol la pose, le repentir l'efface.
			m.quetes["vol"] = 1
			m._fin_dialogue()
			print("MARQUE=", m.marque(), " CLE=", m.quetes.get("marque"), " TITRE=", m.hud.qui.text)
			if "--flair" in args:
				# Place le marqué au milieu des terres grises et regarde les bêtes défaites venir.
				var bd: Array = m.sauvages.filter(func(c): return c.fiche.get("defaite", false))
				if not bd.is_empty():
					m.joueur.position = bd[0].position + Vector2(160, 0)
				var avant: float = bd[0].position.distance_to(m.joueur.position) if not bd.is_empty() else -1.0
				await get_tree().create_timer(3.0).timeout
				var apres: float = bd[0].position.distance_to(m.joueur.position) if not bd.is_empty() else -1.0
				print("FLAIR AVANT=", int(avant), " APRES=", int(apres), " TRAQUE=", bd.filter(func(c): return c.traque != Vector2.INF).size())
			if not "--garder" in args:
				m.quetes["repenti"] = 1
				m._fin_dialogue()
				print("APRES=", m.marque(), " CLE=", m.quetes.get("marque"))
		if "--relais" in args:
			# Un relayeur emmène l'aventurier au relais n (1 camp, 2 gué, 3 collines, 4 sud).
			m.quetes["relais_aller"] = int(args[args.find("--relais") + 1])
			m._fin_dialogue()
			await get_tree().create_timer(0.5).timeout
			print("RELAIS POS=", m.joueur.position / 32.0)
		if "--course" in args:
			# Lance l'épreuve n de la Course des Vents, en plein air ; --gagner la donne gagnée.
			m.equipe = [{"id": "venturne", "niveau": 18}, {"id": "brumeval", "niveau": 18}, {"id": "herbeline", "niveau": 17}, {"id": "sinuherbe", "niveau": 17}]
			m.quetes["sceaux"] = 1 if int(args[args.find("--course") + 1]) <= 6 else (2 if int(args[args.find("--course") + 1]) <= 9 else (3 if int(args[args.find("--course") + 1]) <= 12 else (4 if int(args[args.find("--course") + 1]) <= 15 else (5 if int(args[args.find("--course") + 1]) <= 18 else 6))))
			m._former_equipe()
			if "--ligue" in args:
				m.quetes["ligue"] = 1
			var n := int(args[args.find("--course") + 1])
			m._epreuve(n)
			await get_tree().create_timer(6.0).timeout
			print("COURSE EQUIPE_COMBAT=", m.combat.equipe.size(), " ENNEMI=", m.combat.ennemi["nom"])
			if "--gagner" in args:
				var cb = m.combat
				cb._fin = "victoire"
				cb.fini.emit("victoire")
				cb.queue_free()
				await get_tree().create_timer(10.5).timeout
				if "--ligue" in args:
					# Entre deux Gardiens : une pause (potions), puis la reprise par Hesper.
					print("PAUSE COMBAT=", m.combat != null and is_instance_valid(m.combat) and m.combat.is_inside_tree(), " SUIVANT=", m.quetes.get("ligue_suivant"))
					m.quetes["ligue_reprendre"] = 1
					m._fin_dialogue()
					await get_tree().create_timer(6.0).timeout
				if m.combat != null and is_instance_valid(m.combat) and m.combat.get("epreuve") != null:
					print("ENCHAINE ENNEMI=", m.combat.ennemi["nom"], " DRESSEUR=", m.combat.epreuve.get("dresseur"))
				print("SCEAUX=", m.quetes.get("sceaux"), " COURSES=", m.quetes.get("courses_gagnees"), " VENTS=", m.quetes.get("sceau_vents"),
					" ENCLUMES=", m.quetes.get("enclumes_gagnees"), " ENCLUME=", m.quetes.get("sceau_enclume"),
					" FILS=", m.quetes.get("fils_gagnes"), " FIL=", m.quetes.get("sceau_fil"),
					" NORDS=", m.quetes.get("nords_gagnes"), " NORD=", m.quetes.get("sceau_nord"), " HOULES=", m.quetes.get("houles_gagnees"), " HOULE=", m.quetes.get("sceau_houle"), " GARDIENS=", m.quetes.get("gardiens_gagnes"), " ACTE1=", m.quetes.get("acte1"))
		if "--blessee" in args:     # aux Terres grises, à deux pas de la bête défaite blessée
			for i in 10:
				await get_tree().process_frame
			m._repit = 9999.0
			m.joueur.position = m._blessee.position + Vector2(54, 6)
			m._camera(true)
			await get_tree().create_timer(1.0).timeout
		if "--vers" in args:     # à deux pas d'une bête sauvage précise (par son id)
			for i in 10:
				await get_tree().process_frame
			m._repit = 9999.0
			var cible: String = args[args.find("--vers") + 1]
			for c in m.sauvages:
				if c.fiche["id"] == cible:
					m.joueur.position = c.position + Vector2(70, 10)
					print("VERS=", cible, " ZONE=", Ile.Zone.keys()[m.ile.zone_px(c.position)])
					break
			m._camera(true)
			await get_tree().create_timer(1.0).timeout
		if "--pari" in args:     # le pari de Lucan en cours ; --arrivee : à la borne, le pari gagné
			for i in 10:
				await get_tree().process_frame
			m._repit = 9999.0
			m.quetes.merge({"bornes": 2, "course": 1}, true)
			var dx := 10 if "--arrivee" in args else 400
			m.joueur.position = Vector2(m.ile.lieux["borne3"]) * m.ile.T + Vector2(-dx, 20)
			m._camera(true)
			await get_tree().create_timer(2.0).timeout
			print("COURSE=", m.quetes.get("course"), " ENTREE=", m.ile.lieux.get("entree"), " B3=", m.ile.lieux.get("borne3"))
		if "--bornes" in args:     # à deux pas de la troisième borne
			for i in 10:
				await get_tree().process_frame
			m._repit = 9999.0
			m.quetes.merge({"bornes": 1, "bornes_relevees": 2, "borne1_relevee": 1, "borne2_relevee": 1})
			if "--quatre" in args:     # la quête rendue : la quatrième borne, dans les fissures
				m.quetes.merge({"bornes": 2, "bornes_relevees": 3, "seuil": 2}, true)
			if "--lampe" in args:     # la Lampe de porteur au cou, la quatrième borne déjà relevée
				m.quetes.merge({"bornes": 2, "bornes_relevees": 3, "borne4_relevee": 1, "hf_sous_le_seuil": 1}, true)
				m.aventurier_etat["porte"] = {"bijou": "lampe_porteur"}
			var b: String = "borne4" if "--quatre" in args else "borne3"
			m.joueur.position = Vector2(m.ile.lieux[b]) * m.ile.T + Vector2(40, 20)
			m._camera(true)
			await get_tree().create_timer(1.5).timeout
			print("BORNES=", m.quetes.get("bornes_relevees"), " B4=", m.quetes.get("borne4_relevee"), " EQ=", m.aventurier_etat.get("equipements"))
		if "--puits" in args:     # le vieux puits de Sablerive : deux éboulis roulés, le troisième à un pas
			for i in 10:
				await get_tree().process_frame
			m.quetes.merge({"puits_sec": 1}, true)
			if m.equipe.is_empty():
				m.equipe.append({"id": "scorbrase", "niveau": 12, "xp": 0})
				m._former_equipe()
			var w: Vector2 = Vector2(m.ile.lieux["puits_sec"]) * m.ile.T
			if "--fond" in args:     # les trois roulés : on se penche au-dessus du trou
				m.quetes.merge({"pierres_degagees": 3, "puits_pierre1": 1, "puits_pierre2": 1, "puits_pierre3": 1}, true)
			if "--eau" in args:     # la quête rendue : l'abreuvoir du relais
				m.quetes.merge({"puits_sec": 2, "puits_bete": 1}, true)
				m.equipe[0]["pv"] = 3
			m._poser_puits()
			m._repit = 0.0
			m.joueur.position = (Vector2(m.ile.lieux["abreuvoir"]) * m.ile.T + Vector2(30, 60)) if "--eau" in args \
				else (w + Vector2(32, 30) if "--fond" in args else w + Vector2(-56, 90))
			m._camera(true)
			await get_tree().create_timer(1.5).timeout
			if "--gagner" in args and m.combat != null:     # la bête du fond vaincue
				var bete = m._bete_puits
				m.combat.queue_free()
				m._fin_combat("victoire", bete)
				await get_tree().create_timer(0.5).timeout
				print("BETE=", m.quetes.get("puits_bete"), " LIBRE=", m._bete_puits == null, " SAUVAGES_PUITS=", m.sauvages.filter(func(c): return c.fiche["id"] == "scorbrase_defaite").size())
			print("PUITS=", m.quetes.get("pierres_degagees"), " COMBAT=", m.combat != null, " PV=", m.equipe[0].get("pv"))
		if "--etat" in args:     # fixer des clés de quête avant le reste : --etat cle=3,autre=1
			for i in 10:
				await get_tree().process_frame
			for kv in args[args.find("--etat") + 1].split(","):
				var p: PackedStringArray = kv.split("=")
				m.quetes[p[0]] = int(p[1])
		if "--empreintes" in args:     # avec --etat empreintes=1,empreintes_suivies=N : près de la suivante (ou sur l'écaille)
			m._poser_empreintes()
			var n := int(m.quetes.get("empreintes_suivies", 0))
			var cible: Vector2 = m._empreintes[n].position if n < 3 else m._ecaille_tombee.position
			m.joueur.position = cible + (Vector2.ZERO if "--ramasser" in args else Vector2(-150, 60))
			m._camera(true)
			await get_tree().create_timer(1.5).timeout
			print("SUIVIES=", m.quetes.get("empreintes_suivies"), " QUETE=", m.quetes.get("empreintes"), " ECAILLES=", m.quetes.get("sac_ecaille"))
		if "--tapis" in args:     # avec --region hurlante --etat ranch=1,tapis_ranch=1 : sur le tapis du pré
			m._installer_ranch()
			m.joueur.position = m._tapis.position + Vector2(0, 2)
			m._camera(true)
			await get_tree().create_timer(1.5).timeout
			print("TAPIS=", m._tapis != null, " LU=", m.quetes.get("lu_tapis_zineb"))
		if "--tonte" in args:     # avec --etat tapis=1,tonte_ok=1 : près de la première chamelle de Fadil
			m.joueur.position = m._chameaux[0].position + Vector2(10, 10)
			m._camera(true)
			await get_tree().create_timer(1.5).timeout
			print("LAINE=", m.quetes.get("sac_laine"), " TONDUE0=", m.quetes.get("tondue_0"))
		if "--fleurs" in args:     # avec --etat fleurs_lune=1 : la nuit tombe, près de la première fleur ; --cueillir : dessus ; --onguent : halo
			m._horloge = m.JOUR_SECONDES - 0.2
			await get_tree().create_timer(3.5).timeout
			m.joueur.position = m._fleurs[0][0].position + (Vector2(0, 4) if "--cueillir" in args else Vector2(-60, 30))
			m._camera(true)
			if "--onguent" in args:
				m._appliquer_onguent()
			await get_tree().create_timer(1.0).timeout
			print("NUIT=", m.est_nuit(), " POLLEN=", m.quetes.get("sac_pollen"), " CUEILLI=", m.quetes.get("pollen_cueilli"))
		if "--lanterne" in args:     # avec --etat eau=2,lanterne=2,lanterne_allumee=1 : la scène du soir, au bout du quai
			m._fin_dialogue()
			await get_tree().create_timer(float(args[args.find("--lanterne") + 1]) if args.size() > args.find("--lanterne") + 1 and args[args.find("--lanterne") + 1].is_valid_float() else 4.0).timeout
			print("LANTERNE=", m.quetes.get("lanterne"), " ALLUMEE=", m.quetes.get("lanterne_allumee"), " NUIT=", m._voile_nuit != null)
		if "--chant" in args:     # avec --etat chant_dunes=1[,crete1=1,cretes_ecoutees=1] : grand vent, sur la crête suivante ; --ecouter : on y reste
			m._poser_cretes()
			m._vent_dunes = -50.0
			var libre: Array = m._cretes.filter(func(c): return not m.quetes.has(c[1]))
			var crete: Vector2 = libre[0][0].position if not libre.is_empty() else m._cretes[0][0].position
			m.joueur.position = crete + (Vector2(4, 6) if "--ecouter" in args else Vector2(-120, 40))
			m._camera(true)
			await get_tree().create_timer(4.5).timeout
			if "--voir" in args and m._chantesable != null:    # la caméra sur le Chantesable sorti
				m.joueur.position = m._chantesable.position + Vector2(-70, 10)
				m._camera(true)
				await get_tree().create_timer(1.0).timeout
			print("ZONE=", m.ile.zone_px(m.joueur.position), " DUNES=", m.Ile.Zone.DUNES, " CRETES=", m.quetes.get("cretes_ecoutees"), " QUETE=", m.quetes.get("chant_dunes"), " CHANTESABLE=", m._chantesable != null, " VENT=", m.grand_vent())
		if "--jarres" in args:     # avec --etat jarres=1 : près de la première jarre restante ; --ramasser : dessus
			m._poser_jarres()
			m.joueur.position = m._jarres[0][0].position + (Vector2.ZERO if "--ramasser" in args else Vector2(-110, 50))
			m._camera(true)
			await get_tree().create_timer(1.5).timeout
			print("JARRES=", m.quetes.get("jarres_trouvees"), " RESTE=", m._jarres.size())
		if "--greve" in args:     # avec --etat message_yselle=2 : la harde sur la grève ; --courir : la course, droit au fanion
			m._poser_greve(false)
			m.joueur.position = m._yselle_greve.position + Vector2(40, 30)
			m._camera(true)
			if "--courir" in args:
				m.quetes["course_greve"] = 1
				m._depart_course_greve()
				var but: Vector2 = m._fanion_greve.position
				var t := 0.0
				var chemin: Array = m._chemin_praticable(m.joueur.position, but)
				while m._course_greve >= 0.0 and t < 30.0:
					await get_tree().process_frame
					var dt := get_process_delta_time()
					t += dt
					while chemin.size() > 1 and m.joueur.position.distance_to(chemin[0]) < 4.0:
						chemin.pop_front()
					var cible: Vector2 = chemin[0] if not chemin.is_empty() else but
					m.joueur.position += (cible - m.joueur.position).limit_length(110.0 * dt)
					if "--mi" in args and t > 2.5:
						break
				print("COURSE=", m.quetes.get("course_greve"), " T=", snappedf(t, 0.1), " DIST=", int(m._yselle_greve.position.distance_to(but)))
			await get_tree().create_timer(1.0).timeout
			print("NUITS=", m.quetes.get("greve_nuits"), " HARDE=", m._greve.size())
		if "--pas" in args:     # la route du sel apprise : l'aventurier va du souk au puits, case par case
			for i in 10:
				await get_tree().process_frame
			m.quetes.merge({"trace_sel": 1}, true)
			m._traces_connues()
			var a: Vector2 = Vector2(m.ile.lieux["souk"]) * m.ile.T
			var b: Vector2 = Vector2(m.ile.lieux["dents_rouges"]) * m.ile.T
			for k in 41:
				m.joueur.position = a.lerp(b, k / 40.0)
				await get_tree().process_frame
			m.joueur.position = Vector2(m.ile.lieux["souk"]) * m.ile.T + Vector2(0, 600)    # loin du tracé
			await get_tree().process_frame
			print("PAS=", m.quetes.get("pas_trace_sel"), " TOTAL=", m.quetes.get("pas_sentiers"), " CASES=", int(a.distance_to(b) / 32))
		if "--halte" in args:     # Fadil arrive au relais et y fait halte ; l'aventurier l'attend près du feu
			for i in 20:
				await get_tree().process_frame
			m._caravane_i = m._caravane.size() - 1.5
			m._caravane_sens = 1.0
			m.joueur.position = m._caravane[-1] + Vector2(-20, 110)
			m._camera(true)
			await get_tree().create_timer(2.0).timeout
			var f = m.habitants.filter(func(h): return h.donnees["id"] == "fadil")[0]
			m.joueur.position = f.position + Vector2(10, 36)
			m._camera(true)
			if "--conte" in args:
				m.quetes["fadil_conte"] = 2
			if "--graver" in args:     # « Voici deux éclats. » vient d'être choisi, une dague en main
				m.aventurier_etat["porte"] = {"arme": "dague"}
				m.quetes.merge({"rune_demande": 1, "sac_arcanium": 3}, true)
				m._fin_dialogue()
				print("RUNE=", m.aventurier_etat.get("rune_bodrik"), " ARC=", m.quetes.get("sac_arcanium"), " NOM=", m.Equipement.nom(m.aventurier_etat, "dague"))
			if "--raconte" in args:     # « Raconte. » vient d'être choisi : le conte s'ouvre comme une lecture
				m.quetes["fadil_conte"] = 1
				m._fin_dialogue()
				await get_tree().create_timer(0.5).timeout
				print("CONTE=", m.quetes.get("lu_conte_fadil"), " FC=", m.quetes.get("fadil_conte"))
			print("HALTE=", m._halte > 0.0, " Q=", m.quetes.get("fadil_halte"))
		if "--plan" in args:     # le plan de la région ouvert (M) ; avec --zoom N, N crans de molette au centre
			for i in 10:
				await get_tree().process_frame
			m.hud.basculer_plan()
			m.hud.mettre_testeur(true)
			for k in int(args[args.find("--zoom") + 1]) if "--zoom" in args else 0:
				var e := InputEventMouseButton.new()
				e.button_index = MOUSE_BUTTON_WHEEL_UP
				e.pressed = true
				e.position = m.hud.plan_vue.size / 2.0
				m.hud.plan_vue._gui_input(e)
		if "--etabli" in args:     # l'établi portatif déplié depuis le menu (avec --avant forge_rang=2,…)
			for i in 10:
				await get_tree().process_frame
			m._etabli_portatif()
		if "--ressac" in args:     # le vol de Ressac : « N » secondes de pilote automatique, « fin » (tout le palier) ou « choc » (sans toucher à rien)
			for i in 10:
				await get_tree().process_frame
			var quoi: String = args[args.find("--ressac") + 1]
			var palier := int(args[args.find("--palier") + 1]) - 1 if "--palier" in args else 0
			if quoi == "parler":    # avec --region septmers : on marche jusqu'à lui, on lui parle, on monte, on quitte
				m.quetes["testeur"] = 1
				for h in m.habitants:
					if h.donnees["id"] == "ressac":
						m.joueur.position = h.position + Vector2(0, 40)
				for i in 30:
					await get_tree().process_frame
				print("VOL proche=", m.proche.donnees["nom"] if m.proche else "personne")
				if m.proche == null:
					return
				m.parler(m.proche)
				while m.dialogue.visible:
					if m.dialogue.etape["type"] == "choix":
						m.dialogue._montrer_choix(0)
					else:
						m.dialogue._montrer(m.dialogue.lecteur.suivant())
				await get_tree().create_timer(3.0).timeout
				print("VOL parti=", m.combat != null and m.combat.progres() > 0.0, " monde=", m.visible)
				get_viewport().get_texture().get_image().save_png(args[args.find("--capture-monde") + 1])
				m.combat.fini.emit("quitte")
				await get_tree().create_timer(0.5).timeout
				print("VOL retour : libre=", not m.joueur.bloque, " monde=", m.visible, " reste=", m.quetes.has("vol_ressac"))
				get_tree().quit()
				return
			if quoi == "menu":      # comme un joueur : le menu du testeur, puis Échap (pause), Reprendre, Échap, Quitter
				m.hud.basculer_menu()
				m.hud.mettre_testeur(true)
				await get_tree().process_frame
				print("VOL bouton visible=", m.hud.boutons_vol[palier].is_visible_in_tree())
				m.hud.boutons_vol[palier].pressed.emit()
				for tour in 2:
					await get_tree().create_timer(0.6).timeout
					var ev := InputEventKey.new()
					ev.physical_keycode = KEY_ESCAPE
					ev.keycode = KEY_ESCAPE
					ev.pressed = true
					Input.parse_input_event(ev)
					await get_tree().create_timer(0.3).timeout
					var pan = m.combat._panneau
					print("VOL pause=", m.combat.etat, " hud=", m.hud.visible)
					(pan.get_child(0).get_child(0).get_child(2 + tour) as Button).pressed.emit()
				await get_tree().create_timer(0.3).timeout
				print("VOL quitté=", m.combat == null, " hud=", m.hud.visible)
				return
			m._voler(palier, quoi != "choc")
			var v = m.combat
			if quoi == "fin":
				Engine.time_scale = 4.0
			var ips := 999.0
			var t0 := Time.get_ticks_msec()
			while is_instance_valid(m.combat) and m.combat.etat != "panneau" and (quoi in ["fin", "choc"] or v.temps < float(quoi)) and Time.get_ticks_msec() - t0 < 60000:
				await get_tree().process_frame
				if m.combat != null:    # le palier suivant s'enchaîne
					v = m.combat
				if v.temps > 2.0:
					ips = minf(ips, Engine.get_frames_per_second())
			Engine.time_scale = 1.0
			print("VOL ", v.etat, " T=", snappedf(v.temps, 0.1), " PALIER=", v.palier + 1, " PROGRES=", snappedf(v.progres(), 0.01), " COEURS=", v.coeurs, " CHOCS=", v.chocs, " ECHECS=", v.echecs, " IPS_MIN=", ips)
		if "--froid" in args:     # l'essai du froid : « marche » (d'un feu à l'autre, seul), « image » (blizzard, loin d'un feu), « chute »
			for i in 10:
				await get_tree().process_frame
			var mode: String = args[args.find("--froid") + 1]
			m._repit = 9999.0
			m.quetes.merge({"tuto_fait": 1, "feux_veille": 1, "parole_feux": 1, "suivie": "feux_veille"}, true)
			await get_tree().process_frame
			await get_tree().process_frame
			if mode == "marche":
				Engine.time_scale = 4.0
				m.joueur.position = m.ile.lieu("feu", 0, 3)    # de chez Halvard, comme un joueur
				var t0 := float(m.quetes["temps_jeu"])
				var bas := 100.0
				var chutes := 0
				while int(m.quetes.get("feux_allumes", 0)) < 3 and float(m.quetes["temps_jeu"]) - t0 < 400.0:
					if not m.auto_marche:
						m._partir_auto()
					if m.froid.proche() >= 0:
						m._arreter_auto()
						print("FEU ", m.froid.proche(), " T=", int(float(m.quetes["temps_jeu"]) - t0), " CHALEUR=", int(m.froid.chaleur))
						m.froid.allumer(m.froid.proche())
						while m.froid.chaleur < 95.0 and m.froid.en_cours():
							await get_tree().process_frame
					bas = minf(bas, m.froid.chaleur)
					if m.froid.chaleur == 60.0:
						chutes += 1
					await get_tree().process_frame
				print("FROID FEUX=", m.quetes.get("feux_allumes"), " PAROLE=", m.quetes.get("parole_feux"), " T=", int(float(m.quetes["temps_jeu"]) - t0), " PLUS_BAS=", int(bas), " CHUTES=", chutes)
				Engine.time_scale = 1.0
			else:
				m.joueur.position = m.froid.cible()
				m._camera(true)
				m.froid.chaleur = 22.0 if mode == "image" else 0.5
				m.froid.souffle = -20.0
				await get_tree().create_timer(2.2).timeout
				print("FROID ", mode, " CHALEUR=", int(m.froid.chaleur), " RESTE=", m.quetes.get("parole_feux_reste"), " POS=", m.joueur.position)
		if "--parler" in args:     # parler à un habitant, avec --tete <créature> en tête de l'équipe
			for i in 10:
				await get_tree().process_frame
			if "--tete" in args:
				m.equipe = [{"id": args[args.find("--tete") + 1], "niveau": 5}]
			var voulu: String = args[args.find("--parler") + 1]
			if m.habitants.filter(func(x): return x.donnees["id"] == voulu).is_empty():
				# Un habitant qui n'arrive qu'avec l'histoire (« si ») : l'état fixé après coup, on le pose ici.
				for f in JSON.parse_string(FileAccess.get_file_as_string(m.REGIONS[m.region][1])):
					if f["id"] == voulu:
						var h = m.Pnj.new()
						h.donnees = f
						h.ile = m.ile
						h.position = m.ile.lieu(f["lieu"][0], int(f["lieu"][1]), int(f["lieu"][2]))
						h.maison = h.position
						m.entites.add_child(h)
						m.habitants.append(h)
			for h in m.habitants:
				if h.donnees["id"] == args[args.find("--parler") + 1]:
					m.joueur.position = h.position + Vector2(0, 40)    # face à lui, pour le voir dans la capture
					m._camera(true)
					m.parler(h)
			await get_tree().create_timer(1.5).timeout
		if "--lieu" in args:    # l'aventurier posé à un lieu de la région (le grand monde)
			m.joueur.position = m.ile.lieu(args[args.find("--lieu") + 1], -4 if "--haut" in args else 0, 2 if "--haut" in args else 6)
			await get_tree().create_timer(1.0).timeout
		if "--gps" in args:    # testeur : le plan ouvert, le GPS des créatures sur le filtre donné (--regenerer : ressemées d'abord)
			m.quetes["testeur"] = 1
			m.hud.mettre_testeur(true)
			if "--regenerer" in args:
				m.regenerer_creatures()
			m.hud.basculer_plan()
			m.hud.plan_vue._filtre.select(int(args[args.find("--gps") + 1]))
			m.hud.plan_vue.maj_gps()
			var degres := [0, 0, 0, 0]
			for g in m.gps_creatures():
				degres[int(g[1])] += 1
			print("GPS DEGRES=", degres)
			await get_tree().create_timer(0.6).timeout
		if "--decale" in args:    # l'aventurier déplacé de « dx,dy » pixels (derrière une maison, un arbre…)
			var dd: PackedStringArray = args[args.find("--decale") + 1].split(",")
			m.joueur.position += Vector2(float(dd[0]), float(dd[1]))
			m._camera(true)
			await get_tree().create_timer(0.5).timeout
		if "--memoire" in args:    # la mémoire des textures et le temps de construction (le grand monde, M1)
			print("TEXTURES_MO=", Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
				" STATIQUE_MO=", Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0, " CASES=", m.ile.W, "x", m.ile.H)
		if "--chasse" in args:    # la chasse du jour annoncée, l'aventurier près de la bête traquée
			await get_tree().create_timer(3.0).timeout
			for c in m.sauvages:
				if c.has_meta("traquee"):
					m.joueur.position = c.position + Vector2(-60, 10)
					c.montrer_nom(true)
					print("TRAQUEE=", c.fiche["nom"], " RARETE=", c.rarete)
			await get_tree().create_timer(0.5).timeout
		await _capturer(args[args.find("--capture-monde") + 1])
		return
	if "--capture-dialogue" in args:
		var d: Dictionary = Apparence.defaut()
		var m = _lancer_monde(d)
		for i in 10:
			await get_tree().process_frame
		var h = m.habitants[0]
		m.joueur.position = h.position + Vector2(0, 30)
		m.parler(h)
		for i in 3:
			m.dialogue._montrer(m.dialogue.lecteur.suivant())
		for i in 5:
			await get_tree().process_frame
		await _capturer(args[args.find("--capture-dialogue") + 1])
		return
	if "--capture-hf" in args:
		# Deux hauts faits d'un coup (la bannière), un titre porté, puis l'onglet « Hauts faits » du journal.
		var m = _lancer_monde(Apparence.defaut())
		for i in 10:
			await get_tree().process_frame
		m.quetes.merge({"sceaux": 1, "lectures": 1, "region_sablerive": 1, "hf_rite": 1, "hf_repenti": 1, "titre": "le Repenti"})
		if "--acte2" in args:     # le Seuil fini, sous les trois mana : les hauts faits de l'acte II
			m.quetes.merge({"bastion": 2, "seuil": 2, "seuil_manas": 3, "hf_premier_sceau": 1})
		m._appliquer_lien()
		await get_tree().create_timer(2.6).timeout
		m.hud.basculer_journal("", m._pages_journal())
		if "--lectures" in args:
			m.quetes.merge({"lu_carte_exil": 1, "lu_registre_aveux": 1, "lu_livre_caravane": 1, "lectures": 3})
			m.hud.pages_journal = m._pages_journal()
		if "--questions" in args:
			m.quetes.merge({"bastion": 2, "bete_blessee": 1})
			m.hud.pages_journal = m._pages_journal()
		if "--suivre" in args:     # trois quêtes en cours ; on clique « Suivre » sur la troisième
			m.quetes.merge({"accueil": 2, "eau": 1, "jarres": 1, "jarres_trouvees": 1, "chant_dunes": 1}, true)
			m.hud.pages_journal = m._pages_journal()
			m._meta_journal("suivre:chant_dunes")
			m.hud.basculer_journal("")    # fermé, puis rouvert par un clic sur le bandeau
			m.suivi.journal_demande.emit()
			print("SUIVIE=", m.quetes.get("suivie"), " BANDEAU=", m._quete_suivie().get("titre"), " JOURNAL=", m.hud.journal.visible)
		if "--routes" in args:     # deux sentiers appris, deux à découvrir
			m.quetes.merge({"trace_sel": 1, "bornes": 2, "pas_trace_sel": 1412, "pas_bornes": 1, "pas_sentiers": 1413}, true)
			m.hud.pages_journal = m._pages_journal()
		m.hud._page_journal("Routes" if "--routes" in args else ("Quêtes" if "--questions" in args or "--suivre" in args else ("Zones" if "--zones" in args else ("Lectures" if "--lectures" in args else "Hauts faits"))))
		if "--relire" in args:
			m._meta_journal("lire:carte_exil")
		await get_tree().create_timer(0.6).timeout
		print("HF=", m.quetes.keys().filter(func(k): return str(k).begins_with("hf_")), " TITRE=", m.hud.qui.text)
		await _capturer(args[args.find("--capture-hf") + 1])
		return
	if "--capture-journal" in args:
		var m = _lancer_monde(Apparence.defaut())
		for i in 10:
			await get_tree().process_frame
		m.quetes.merge({"bois": 1, "bois_ramasse": 2, "mousses": 1, "mousses_ramassees": 5, "carte": 2})
		var o = m.objets[0]
		var cle: String = o.compteur
		m.joueur.position = o.position + Vector2(40, 0)
		for i in 5:
			await get_tree().process_frame
		print("OBJETS=", m.objets.size(), " AVANT=", m.quetes["bois_ramasse"])
		m.joueur.position = o.position
		for i in 3:
			await get_tree().process_frame
		print("APRES=", m.quetes.get(cle), " RESTE=", m.objets.size())
		if "--sceaux" in args:    # la quête du Conclave en cours, deux sceaux sur six
			m.quetes.merge({"conclave": 1, "sceaux": 2, "sceau_marcheurs": 1, "sceau_vents": 1}, true)
		if "--acte1" in args:     # le premier acte fini : la route des marches
			m.quetes.merge({"acte1": 1, "vers_marches": 1, "conclave": 2, "ligue": 0}, true)
		m.hud.basculer_journal(m.Quetes.journal(m.quetes, "conclave" if "--sceaux" in args else ("vers_marches" if "--acte1" in args else "")))
		await _capturer(args[args.find("--capture-journal") + 1])
		return
	if "--capture-carnet" in args:     # l'onglet « Carnet » du journal, après quelques jours de route
		var m = _lancer_monde(Apparence.defaut())
		for i in 10:
			await get_tree().process_frame
		m.quetes["rite"] = 3
		for e in [[0.0, "J'ai posé le pied à Sablerive."], [0.0, "J'ai mené à bien « Les jarres d'épices », pour Mansour."],
				[400.0, "Scorbrase me suit désormais. La première de son espèce."], [700.0, "Une étoile est tombée près de moi, cette nuit. J'en garde l'éclat, encore tiède."],
				[700.0, "Un haut fait : « Guetteur d'étoiles »."], [1300.0, "J'ai posé le pied à Orvent."]]:
			m.quetes["temps_jeu"] = e[0]
			m.carnet(e[1])
		m.hud.basculer_journal("", m._pages_journal())
		m.hud._page_journal("Carnet")
		for i in 5:
			await get_tree().process_frame
		await _capturer(args[args.find("--capture-carnet") + 1])
		return
	if "--capture-ciel" in args:     # l'onglet « Ciel » du journal, avec quelques constellations reconnues
		var m = _lancer_monde(Apparence.defaut())
		for i in 10:
			await get_tree().process_frame
		m.quetes.merge({"lunette": 1, "eclats_etoile": 4, "matriarche_vue": 1, "constellation_hurlante": 1,
			"constellation_sablerive": 1, "constellation_nefra": 1, "constellation_orvent": 1}, true)
		m.hud.basculer_journal("", m._pages_journal())
		m.hud._page_journal("Ciel")
		for i in 5:
			await get_tree().process_frame
		await _capturer(args[args.find("--capture-ciel") + 1])
		return
	if "--capture-choix" in args:     # une capture, équipe pleine : la garder (--qui : choisir qui part) ou l'envoyer au ranch
		var m = _lancer_monde(Apparence.defaut())
		for i in 10:
			await get_tree().process_frame
		m._repit = 9999.0
		m.quetes["ranch"] = 1
		m.equipe = []
		for id in ["braisille", "lucibee", "plumaube", "vitrogarde", "sinuane", "brumaile"]:
			m.equipe.append({"id": id, "niveau": 8, "xp": 0})
		m._former_equipe()
		m._place_capture({"id": "oaselia", "niveau": 7, "xp": 0}, m.fiches_creatures["oaselia"])
		await get_tree().create_timer(0.5).timeout
		var p = m.combat
		if "--qui" in args:
			p._choisir_qui(m.equipe, m.fiches_creatures)
			await get_tree().create_timer(0.5).timeout
		if "--valider" in args:
			p._fini(2 if "--qui" in args else -1)
			await get_tree().create_timer(0.3).timeout
			print("EQUIPE=", m.equipe.map(func(e): return e["id"]), " RANCH=", m.ranch.map(func(e): return e["id"]))
		await _capturer(args[args.find("--capture-choix") + 1])
		return
	if "--capture-combat" in args:
		var d: Dictionary = Apparence.defaut()
		d["classe"] = args[args.find("--duel") + 1] if "--duel" in args else "barbare"
		var m = _lancer_monde(d)
		for i in 10:
			await get_tree().process_frame
		m.equipe = [{"id": "braisille", "niveau": 5}, {"id": "gueulombre", "niveau": 4}]
		if "--pleine" in args:
			for id in ["lucibee", "sinuane", "plumaube", "brumaile"]:
				m.equipe.append({"id": id, "niveau": 3})
		if "--defaite" in args:
			m.equipe = []
			m.aventurier_etat["pv"] = 1
		if "--duel" in args:
			m.equipe = []
			m.aventurier_etat = {"niveau": 5, "xp": 0}
		m._former_equipe()
		m.quetes["potions"] = 2
		var cible = null
		for c in m.sauvages:
			if c.fiche["id"] == "lucibee":
				cible = c
				break
		if "--effet" in args:
			m.equipe.assign([{"id": "braisille", "niveau": 8}])
			m._former_equipe()
			cible.niveau = 9
		if "--allie" in args:    # Ysolde, alliée des Exilés, vient à l'appel
			m.quetes["rep_exiles"] = 80
		if "--rare" in args:    # une bête d'exception : 1 normale, 2 rare, 3 épique
			cible.rarete = int(args[args.find("--rare") + 1])
		if "--gardien" in args:
			cible.fiche = m.fiches_creatures["gardien_ensable"]
			cible.niveau = 11
		if "--fiche" in args:
			# N'importe quelle bête du bestiaire, à son niveau le plus bas.
			cible.fiche = m.fiches_creatures[args[args.find("--fiche") + 1]]
			cible.niveau = int(cible.fiche["niveaux"][0])
		m.joueur.position = cible.position
		if "--rival" in args:     # un duel d'aventuriers ; --face : sa dernière créature tombe, le rival s'avance ; --gagner
			m.aventurier_etat["niveau"] = 8
			m._duel(int(args[args.find("--rival") + 1]))
			await get_tree().create_timer(5.0).timeout
			if "--face" in args or "--gagner" in args:
				m.combat.epreuve["suite"] = []
				m.combat.ennemi["pv"] = 1
				m.combat._tour({"type": "attaque", "attaque": m.combat.actif["attaques"][0]})
				await get_tree().create_timer(9.0).timeout
				print("FACE ennemi=", m.combat.ennemi["nom"], " pv=", m.combat.ennemi["pv"], "/", m.combat.ennemi["pv_max"],
					" actif=", m.combat.actif["nom"], " bouclier=", m.combat.ennemi.get("bouclier", 0), " garde=", m.combat.ennemi.get("garde", 0))
			if "--gagner" in args:
				var p0: int = int(m.quetes.get("pieces", 0))
				m.combat.ennemi["pv"] = 0
				m.combat._fin = "victoire"
				m.combat._terminer()
				await get_tree().create_timer(6.0).timeout
				print("GAGNE pieces ", p0, "->", m.quetes.get("pieces"), " potions=", m.quetes.get("potions"), " niv_duel=", m.quetes.get("duel_niv_" + ["varek", "lunelle", "garin"][int(args[args.find("--rival") + 1]) - 1]), " hf=", m.quetes.get("hf_duelliste"))
		else:
			m._rencontre(cible)
		await get_tree().create_timer(3.5).timeout
		if "--frappe" in args:     # une attaque, et la capture au milieu du geste : --frappe <secondes>
			m.combat._tour({"type": "attaque", "attaque": m.combat.actif["attaques"][1]})
			await get_tree().create_timer(float(args[args.find("--frappe") + 1])).timeout
		if "--competence" in args:
			m.combat._tour({"type": "competence"})
			await get_tree().create_timer(2.6).timeout
		if "--xp" in args:     # une victoire sur une bête niveau 20 avec un aventurier niveau 5 : le rattrapage doit jouer
			var cb = m.combat
			cb.heros["niveau"] = 5
			m.aventurier_etat["niveau"] = 5
			m.aventurier_etat["xp"] = 0
			cb.ennemi["niveau"] = 20
			cb.ennemi["pv"] = 1
			cb._tour({"type": "attaque", "attaque": cb.actif["attaques"][0]})
			await get_tree().create_timer(9.0).timeout
			print("XP HEROS niveau=", m.aventurier_etat["niveau"], " xp=", m.aventurier_etat["xp"], " points=", m.aventurier_etat.get("points"))
		if "--etats" in args:     # le cadre chargé : rareté et quatre états, pour voir qu'il reste à l'écran
			var cb = m.combat
			cb.actif.merge({"rarete": 3, "brulure": 2, "poison": 2, "epuise": 2, "ralenti": 2, "bouclier": 1}, true)
			cb.ennemi.merge({"rarete": 2, "sommeil": 2, "affaibli": 2}, true)
			cb._maj_vie(cb.info_actif, cb.actif, false)
			cb._maj_vie(cb.info_ennemi, cb.ennemi, false)
			await get_tree().create_timer(0.5).timeout
		if "--renfort" in args:    # un Élixir d'ambre bu, puis trois attaques : le renfort doit tenir les trois
			m.quetes["sac_p_ambre"] = 1
			m.combat.ennemi["pv"] = 9999
			m.combat.ennemi["pv_max"] = 9999
			m.combat._tour({"type": "potion", "cle": "sac_p_ambre"})
			await get_tree().create_timer(6.0).timeout
			for k in 3:
				print("RENFORT avant attaque ", k + 1, " : ", m.combat._actives.map(func(x): return x["tours"]))
				m.combat._tour({"type": "attaque", "attaque": m.combat.actif["attaques"][0]})
				await get_tree().create_timer(7.0).timeout
			print("RENFORT après : ", m.combat._actives.size())
		if "--apprendre" in args:    # la créature au combat connaît les attaques d'un élément, au niveau 12
			m.combat.actif["attaques"] = preload("res://scripts/regles_combat.gd").attaques_apprises(args[args.find("--apprendre") + 1], 12)
		if "--effet" in args:
			m.combat._tour({"type": "attaque", "attaque": m.combat.actif["attaques"][3]})
			await get_tree().create_timer(7.0).timeout
			print("EFFET ennemi=", m.combat.ennemi.get("affaibli", 0), " pv=", m.combat.ennemi["pv"], " attaques=", m.combat.actif["attaques"].map(func(x): return x[0]),
				" epuise=", m.combat.actif.get("epuise", 0), " pv_actif=", m.combat.actif["pv"])
		if "--geste" in args:     # une attaque saisie en plein geste : --geste <rang de l'attaque> --delai <secondes>
			m.combat._tour({"type": "attaque", "attaque": m.combat.actif["attaques"][int(args[args.find("--geste") + 1])]})
			await get_tree().create_timer(float(args[args.find("--delai") + 1]) if "--delai" in args else 1.0).timeout
		if "--tour" in args:
			m.combat._tour({"type": "attaque", "attaque": m.combat.actif["attaques"][1]})
			await get_tree().create_timer(2.2).timeout
		if "--changer" in args:
			# Le menu « Changer » : six créatures en deux colonnes ; --fiche-eq montre la fiche de la deuxième.
			m.combat._choisir_creature(false)
			await get_tree().create_timer(0.4).timeout
			if "--fiche-eq" in args:
				m.combat._fiche_creature(m.combat.equipe[1])
				await get_tree().create_timer(0.3).timeout
		if "--potions" in args:     # le menu des potions (une de chaque), puis --boire : un élixir d'ambre bu et la fiche survolée
			for k in ["sac_p_ambre", "sac_p_lune", "sac_p_remede", "sac_p_lichen", "sac_p_veilleuse"]:
				m.quetes[k] = 2
			await get_tree().create_timer(1.6).timeout
			m.combat._choisir_potion()
			await get_tree().create_timer(0.4).timeout
			if "--boire" in args:
				m.combat._tour({"type": "potion", "cle": "sac_p_ambre"})
				await get_tree().create_timer(4.0).timeout
				m.combat.info_actif["panneau"].mouse_entered.emit()
				await get_tree().create_timer(0.3).timeout
		if "--victoire" in args:     # victoire d'office : l'expérience de chacun, combattante ou non
			await get_tree().create_timer(1.0).timeout
			m.combat._fin = "victoire"
			m.combat._terminer()
			await get_tree().create_timer(1.2).timeout
			print("XP ", m.equipe.map(func(e): return [e["id"], e.get("xp", 0)]), " heros=", m.aventurier_etat.get("xp", 0))
		if "--fin" in args:
			await get_tree().create_timer(9.0).timeout
			print("FIN combat=", m.combat, " equipe=", m.equipe, " heros=", m.aventurier_etat, " sauvages=", m.sauvages.size())
		await _capturer(args[args.find("--capture-combat") + 1])
		return
	if "--capture-rite" in args:
		var m = _lancer_monde(Apparence.defaut())
		for i in 10:
			await get_tree().process_frame
		var etapes: Array = m.ScenesOvox.rite(m.donnees) if not "--releve" in args else m.ScenesOvox.releve(m.donnees, 1)
		if "--traversee" in args:
			etapes = m.ScenesOvox.traversee(m.donnees, ImageTexture.create_from_image(m.ile._bateau()))
		if "--passe-nuit" in args:
			etapes = m._etapes_passe_nuit()
		if "--lunette" in args:
			etapes = m._etapes_lunette()
		m._cinematique(etapes)
		var n := int(args[args.find("--capture-rite") + 2]) if args.size() > args.find("--capture-rite") + 2 and args[args.find("--capture-rite") + 2].is_valid_int() else 8
		for i in n:
			await get_tree().create_timer(1.6).timeout
			if m.combat:
				m.combat.avancer()
		await get_tree().create_timer(1.8).timeout
		await _capturer(args[args.find("--capture-rite") + 1])
		return
	if "--capture-lien" in args:
		var m = _lancer_monde(Apparence.defaut())
		for i in 10:
			await get_tree().process_frame
		m.quetes["lien"] = "Ailés"
		m._choisir_lien()
		await get_tree().create_timer(1.0).timeout
		await _capturer(args[args.find("--capture-lien") + 1])
		return
	if "--capture-sac" in args:
		var m = _lancer_monde(Apparence.defaut())
		for i in 10:
			await get_tree().process_frame
		m.quetes.merge({"potions": 3, "sac_branche": 7, "sac_mousse": 2, "pieces": 52})
		if "--grand-sac" in args:     # 30 places ouvertes : la grille et le prix de la suivante
			m.quetes.merge({"places_sac": 11, "places_herbes": 7, "pieces": 9999}, true)
		if "--vendre" in args:     # une dague et des bottes au paquetage, une branche vendue d'un clic
			m.aventurier_etat["equipements"] = ["dague", "bottes"]
			m.quetes["sac_epices"] = 1
		if "--souk" in args:
			m.region = "sablerive"
			m.quetes["pieces"] = 140
		if "--merrick" in args:     # l'atelier de Merrick, au Bastion : fer, bois, potions
			m.region = "marches"
			m.quetes["pieces"] = 80
		if "--vol" in args:     # un aventurier marqué : les prix montent
			m.quetes["marque_jusqu"] = Time.get_unix_time_from_system() + 600
		if "--ranger" in args:     # un peu de tout : chaque objet dans son compartiment
			m.quetes.merge({"sac_trefle": 7, "sac_armoise": 3, "sac_fer": 4, "sac_ecaille": 1, "sac_lingot_fer": 2, "sac_the": 2}, true)
		if "--rares" in args:     # les cinq degrés au compartiment des arcanes
			m.quetes.merge({"places_arcanes": 6, "sac_eclat_fil": 2, "sac_perle_cendre": 1, "sac_ambre_dune": 3, "sac_coeur_braise": 1,
				"sac_verre_foudre": 1, "sac_eclat_etoile": 1}, true)
		if "--places" in args:     # la boutique d'un maître de métier : les places de son compartiment
			m.quetes["pieces"] = 200
			m._ouvrir_sac(true, false, false, args[args.find("--places") + 1])
		else:
			m._ouvrir_sac("--boutique" in args, "--colporteur" in args)
		await get_tree().create_timer(1.0).timeout
		if "--onglet" in args:
			m.combat.onglet = args[args.find("--onglet") + 1]
			m.combat._maj()
			await get_tree().create_timer(0.3).timeout
		if "--plus" in args:     # deux clics sur la case « + » du compartiment affiché : « Acheter ? », puis la place
			m.combat._a_confirmer = m.combat.onglet
			m.combat._maj()
			await get_tree().create_timer(0.2).timeout
			if "--payer" in args:
				var avant: int = Sac.places(m.quetes, m.combat.onglet)
				var pieces: int = m.quetes["pieces"]
				m.combat._a_confirmer = m.combat.onglet
				var ev := InputEventMouseButton.new()
				ev.pressed = true
				ev.button_index = MOUSE_BUTTON_LEFT
				m.combat._grille.get_child(avant).gui_input.emit(ev)
				await get_tree().create_timer(0.3).timeout
				print("PLACES=", avant, "->", Sac.places(m.quetes, m.combat.onglet), " PIECES=", pieces, "->", m.quetes["pieces"])
		if "--vendre" in args:
			m.combat._vendre("sac_branche", 2, 5)
			m.combat._vendre("potions", 5, 1)
			print("VENTE branches=", m.quetes["sac_branche"], " pieces=", m.quetes["pieces"])
		if "--the" in args:     # deux thés de Fadil : la question « Boire ou jeter » ; --boire : on en boit un
			m.quetes["sac_the"] = 2
			m.combat._maj()
			m.combat._confirmer_jet("sac_the", "Thé du désert", 2)
			await get_tree().create_timer(0.4).timeout
			if "--boire" in args:
				m.combat._boire("sac_the")
				await get_tree().create_timer(0.4).timeout
				print("THE=", m.quetes.get("sac_the"), " RESTE=", m._the_reste, " VIT=", m.joueur.bonus_vitesse)
		if "--jeter" in args:     # la question avant de jeter des branches ; --confirmer : on en jette 7
			m.combat._confirmer_jet("sac_branche", "Branche de lande", 7)
			await get_tree().create_timer(0.4).timeout
			if "--confirmer" in args:
				m.combat._jeter("sac_branche", 7)
				await get_tree().create_timer(0.4).timeout
				print("JETE branches=", m.quetes.get("sac_branche"))
		await _capturer(args[args.find("--capture-sac") + 1])
		return
	if "--capture-fiche" in args:
		var m = _lancer_monde(Apparence.defaut())
		for i in 10:
			await get_tree().process_frame
		m.aventurier_etat.merge({"niveau": 4, "xp": 61, "points": 3, "attributs": {"force": 2, "endurance": 1}, "pv": 40}, true)
		if "--onglet-equipement" in args:
			m.aventurier_etat["porte"] = {"arme": "epee_fer", "torse": "tunique", "bijou": "amulette"}
			m.aventurier_etat["equipements"] = ["casque_cuivre#4#1", "sandales", "dague", "plastron#4#3", "epee_fer#4#2"]
			m._ouvrir_fiche(2)
		elif "--onglet-cortege" in args:    # six créatures, la forme donnée ; l'onglet ouvert, ou (--sur-carte) la carte
			m.equipe.assign([{"id": "braisille", "niveau": 5, "xp": 0}, {"id": "lucibee", "niveau": 4, "xp": 0},
				{"id": "vitrogarde", "niveau": 6, "xp": 0}, {"id": "plumaube", "niveau": 3, "xp": 0},
				{"id": "sablovore", "niveau": 7, "xp": 0}, {"id": "brumaile", "niveau": 2, "xp": 0}])
			m.quetes.merge({"cortege_nombre": 6, "cortege_forme": args[args.find("--onglet-cortege") + 1],
				"cortege_taille": 1}, true)
			if "--sur-carte" in args:    # quelques pas vers l'est sur la rue pavée : le cortège se tient à l'ouest
				m.joueur.position += Vector2(-200, 40)
				m._former_equipe()
				for i in 100:
					m.joueur.position.x += 3.0
					await get_tree().process_frame
				for i in 40:
					await get_tree().process_frame
			else:
				m._ouvrir_fiche(4)
		elif "--onglet-peuples" in args:
			m.quetes.merge({"rep_exiles": 75, "rep_marcheurs": 42, "rep_nains": 16, "rep_centaures": 100}, true)
			m._ouvrir_fiche(3)
		elif "--onglet-equipe" in args:
			m.equipe.assign([{"id": "braisille", "niveau": 5, "xp": 40, "pv": 12}, {"id": "lucibee", "niveau": 4, "xp": 10},
				{"id": "vitrogarde", "niveau": 6, "xp": 90, "pv": 5}, {"id": "plumaube", "niveau": 3, "xp": 0}])
			m.ranch.assign([{"id": "sablovore", "niveau": 7, "xp": 20}, {"id": "brumaile", "niveau": 2, "xp": 5}])
			m.quetes["ranch"] = 1
			m._installer_ranch()
			m.quetes["potions"] = 0 if "--sans-base" in args else 2
			if "--sans-base" in args:    # pas de potion de base : les soins de l'alchimie servent quand même
				m.quetes.merge({"sac_p_lotus": 1, "sac_p_remede": 2}, true)
			m._ouvrir_fiche(1)
			if "--soigner" in args:     # une potion sur la première créature, puis le compte
				await get_tree().process_frame
				m.combat._pages[1]._soigner("sac_p_remede" if "--sans-base" in args else "potions")
				print("SOIN pv=", m.equipe[0].get("pv"), " pv3=", m.equipe[2].get("pv"), " potions=", m.quetes["potions"], " remede=", m.quetes.get("sac_p_remede", 0))
		else:
			m._ouvrir_fiche()
		await get_tree().create_timer(1.0).timeout
		await _capturer(args[args.find("--capture-fiche") + 1])
		return
	if "--capture-bestiaire" in args:
		var m = _lancer_monde(Apparence.defaut())
		for i in 10:
			await get_tree().process_frame
		for id in ["braisille", "lucibee", "plumaube", "vitrogarde", "sinuane", "brumaile", "sabluisant", "dunerale", "scorbrase", "oaselia", "mirajelle", "lanternelle", "lapelune", "fondelune"]:
			m.quetes["vu_" + id] = 1
		m.quetes["pris_creature_lucibee"] = 1
		m.quetes["pris_creature_lanternelle"] = 1
		if "--almanach" in args:     # l'almanach de Soraya : un indice sous chaque bête de nuit pas encore vue
			m.quetes["almanach"] = 1
		m.quetes["pris_creature_braisille"] = 1
		if "--defaite" in args:
			for id in ["sablovore_defait", "harfroid_defait", "lucibee_defaite", "azurine_defaite", "echo_envers"]:
				m.quetes["vu_" + id] = 1
		m._ouvrir_bestiaire(2 if "--defaite" in args else (1 if "--elements" in args else 0))
		await get_tree().create_timer(1.0).timeout
		if "--nuit" in args:     # le bestiaire déroulé jusqu'à la lanternelle, bête de nuit apprivoisée
			for b in m.combat._grille.get_children():
				if b.tooltip_text.begins_with("Bête de nuit inconnue" if "--almanach" in args else "Lanternelle"):
					b.grab_focus()
					break
			await get_tree().create_timer(0.5).timeout
		await _capturer(args[args.find("--capture-bestiaire") + 1])
		return
	if "--capture-ranch" in args:
		var m = _lancer_monde(Apparence.defaut())
		for i in 10:
			await get_tree().process_frame
		m._repit = 9999.0
		m.quetes["ranch"] = 1
		m.equipe = [{"id": "braisille", "niveau": 5}, {"id": "lucibee", "niveau": 4}]
		m.ranch = [{"id": "vitrogarde", "niveau": 7}, {"id": "plumaube", "niveau": 4}, {"id": "sinuane", "niveau": 3}, {"id": "brumaile", "niveau": 4}]
		m._former_equipe()
		m._installer_ranch()
		m.joueur.position = m.ranch_lieu.porte_px() + Vector2(0, 10)
		if "--repos" in args:     # une créature blessée qui dort, l'aventurier tout près
			m.ranch[1]["pv"] = 5
			m._installer_ranch()
			m.joueur.position = m._ranch_betes[1].position + Vector2(36, 8)
		for i in 60:
			await get_tree().process_frame
		if "--panneau" in args:
			m.quetes.merge({"potions": 3, "sac_branche": 4, "depot_sac_mousse": 12}, true)
			m._ouvrir_ranch()
			await get_tree().create_timer(0.8).timeout
		await _capturer(args[args.find("--capture-ranch") + 1])
		return
	if "--capture-suivi" in args:
		var m = _lancer_monde(Apparence.defaut())
		for i in 10:
			await get_tree().process_frame
		m._repit = 9999.0
		m.quetes.merge({"tuto_fait": 1, "bois": 1, "mousses": 1, "carte": 1}, true)
		if "--forge" in args:     # la forge de Kadir suivie : vers Dagna sans pioche, puis vers le fer
			m.quetes.merge({"forge": 1, "suivie": "forge"}, true)
			m.quetes.merge({"sac_fer": 2, "sac_branche": 5}, true)
			print("SANS_PIOCHE=", m._cible(m._quete_suivie()) / 32.0, " DAGNA=", m.ile.lieux.get("dents_rouges"))
			m.quetes["minage_rang"] = 1
			print("AVEC_PIOCHE=", m._cible(m._quete_suivie()) / 32.0)
			m.quetes.erase("minage_rang")
		if "--ailleurs" in args:     # la quête suivie est dans une autre région : le suivi reste, sans flèche
			m.quetes.merge({"source": 1, "suivie": "source"}, true)
		if "--auto" in args:
			m._basculer_auto()
			await get_tree().create_timer(6.0).timeout
			print("AUTO actif=", m.auto_marche, " chemin=", m.joueur.chemin.size(), " pos=", m.joueur.position)
		await get_tree().create_timer(0.5).timeout
		await _capturer(args[args.find("--capture-suivi") + 1])
		return
	if "--capture-coupe" in args:
		var m = _lancer_monde(Apparence.defaut())
		for i in 10:
			await get_tree().process_frame
		m._repit = 9999.0
		m.quetes.merge({"tuto_fait": 1, "bois": 1}, true)
		# Au pied du premier sapin des landes accessible.
		for a in m.ile.arbres:
			if a[0] == m.ile.Deco.SAPIN and m.ile.zone[m.ile.idx(a[1], a[2])] == m.ile.Zone.OUEST:
				var p := Vector2(int(a[1]) * m.ile.T + 16, int(a[2]) * m.ile.T + 28 + 26)
				if m.joueur._libre(p):
					m.joueur.position = p
					break
		await get_tree().create_timer(0.5).timeout
		if "--couper" in args:
			m._couper()
			await get_tree().create_timer(1.4).timeout
			print("COUPE bois=", m.quetes.get("bois_ramasse", 0), " sac=", m.quetes.get("sac_branche", 0))
		await _capturer(args[args.find("--capture-coupe") + 1])
		return
	if "--capture-titre" in args:
		_accueil()
		await _capturer(args[args.find("--capture-titre") + 1])
		return
	_accueil()


func _accueil() -> void:
	Style.musique("rite")
	# Au lancement : copies de secours, ancienne partie rangée, partie illisible mise de côté (jamais pendant un essai).
	var messages: Array = [] if Sauvegarde.muette else Sauvegarde.preparer()
	var toutes: Array = Sauvegarde.parties()
	if toutes.is_empty() and messages.is_empty():
		_ouvrir_creation()
		return
	var feu = FeuDeCamp.new()
	feu.parties = toutes
	feu.messages = messages
	feu.partir.connect(func(partie: Dictionary):
		feu.queue_free()
		var m = Monde.new()
		add_child(m)
		m.preparer(partie["apparence"], partie))
	feu.nouvelle.connect(func(siege: int):
		feu.queue_free()
		_ouvrir_creation(siege, true))
	add_child(feu)

func _ouvrir_creation(siege := 0, depuis_le_feu := false) -> void:
	var c = Creation.new()
	c.retour_possible = depuis_le_feu
	c.termine.connect(func(d: Dictionary):
		c.queue_free()
		d["place"] = Sauvegarde.nouvelle_place()    # un fichier neuf : aucune partie n'est jamais écrasée
		d["siege"] = siege
		_lancer_monde(d))
	c.retour.connect(func():
		c.queue_free()
		_accueil())
	add_child(c)


func _lancer_monde(d: Dictionary):
	var m = Monde.new()
	add_child(m)
	var args := OS.get_cmdline_user_args()
	var partie := {"region": args[args.find("--region") + 1]} if "--region" in args else {}
	if "--bastion" in args:     # le chantier de Merrick fini : le camp des marches fortifié
		partie["quetes"] = {"bastion": 2, "seuil": 2 if "--aubert" in args else 0, "hf_batisseur": 1}
	if "--avant" in args:     # des clés de quête dès le chargement (les habitants qui n'arrivent qu'avec l'histoire) : --avant cle=1,autre=2
		var q: Dictionary = partie.get("quetes", {})
		for kv in args[args.find("--avant") + 1].split(","):
			q[kv.split("=")[0]] = int(kv.split("=")[1])
		partie["quetes"] = q
	m.preparer(d, partie)
	return m


func _capturer(chemin: String) -> void:
	for i in 30:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(chemin)
	get_tree().quit()
