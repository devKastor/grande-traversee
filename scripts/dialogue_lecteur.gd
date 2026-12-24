extends RefCounted
## Lecteur de dialogues écrits à la main (dialogues/<id>.dialogue).
## La syntaxe reprend celle de Dialogue Manager (nathanhoad), en plus petit, pour pouvoir y passer
## quand le projet sera sur Godot 4.6 :
##   ~ titre                     début d'un nœud (le premier lu est « debut »)
##   Nom: texte                  une réplique ; {nom} et {classe} sont remplacés
##   - texte du choix => cible   un choix ; les choix qui se suivent sont proposés ensemble
##   set cle = 3   /  set cle += 1
##   => cible                    saut ; « => FIN » termine la conversation
##   [si cle] / [si !cle] / [si cle >= 2]   en tête de ligne : condition sur l'état des quêtes
##   # commentaire
## shortcut: lecteur maison, sans éditeur ni vérification à l'import ; passer à Dialogue Manager avec Godot 4.6.

var noeuds: Dictionary = {}
var erreurs: Array = []
var etat: Dictionary = {}
var vars: Dictionary = {}
var _noeud := ""
var _i := 0
var _choix: Array = []


func _init(texte: String) -> void:
	var courant := ""
	var n := 0
	for brute in texte.split("\n"):
		n += 1
		var l := brute.strip_edges()
		if l == "" or l.begins_with("#"):
			continue
		if l.begins_with("~"):
			courant = l.substr(1).strip_edges()
			noeuds[courant] = []
			continue
		if courant == "":
			erreurs.append("ligne %d : hors d'un nœud" % n)
			continue
		var ins := {"cond": ""}
		if l.begins_with("[si ") and "]" in l:
			var f := l.find("]")
			ins["cond"] = l.substr(4, f - 4).strip_edges()
			l = l.substr(f + 1).strip_edges()
		if l.begins_with("- "):
			var p := l.substr(2).split("=>")
			if p.size() != 2:
				erreurs.append("ligne %d : choix sans « => cible »" % n)
				continue
			ins.merge({"k": "choix", "texte": p[0].strip_edges(), "cible": p[1].strip_edges()})
		elif l.begins_with("=>"):
			ins.merge({"k": "saut", "cible": l.substr(2).strip_edges()})
		elif l.begins_with("set "):
			var m := RegEx.create_from_string("^set\\s+(\\w+)\\s*(\\+=|=)\\s*(-?\\d+)$").search(l)
			if m == null:
				erreurs.append("ligne %d : « set » mal formé" % n)
				continue
			ins.merge({"k": "set", "cle": m.get_string(1), "op": m.get_string(2), "val": int(m.get_string(3))})
		elif ":" in l:
			var d := l.find(":")
			ins.merge({"k": "ligne", "qui": l.substr(0, d).strip_edges(), "texte": l.substr(d + 1).strip_edges()})
		else:
			erreurs.append("ligne %d : incomprise" % n)
			continue
		noeuds[courant].append(ins)
	for nom in noeuds:
		for ins in noeuds[nom]:
			if ins.has("cible") and ins["cible"] != "FIN" and not noeuds.has(ins["cible"]):
				erreurs.append("nœud « %s » : cible inconnue « %s »" % [nom, ins["cible"]])


## Commence au nœud donné ; renvoie la première étape.
func commencer(titre: String, etat_quetes: Dictionary, variables: Dictionary) -> Dictionary:
	etat = etat_quetes
	vars = variables
	_noeud = titre
	_i = 0
	return _avancer()


## Après une réplique : l'étape suivante.
func suivant() -> Dictionary:
	return _avancer()


## Après des choix : suit le choix numéro i.
func choisir(i: int) -> Dictionary:
	var cible: String = _choix[i]["cible"]
	return _aller(cible)


func _aller(cible: String) -> Dictionary:
	if cible == "FIN":
		return {"type": "fin"}
	_noeud = cible
	_i = 0
	return _avancer()


func _avancer() -> Dictionary:
	var liste: Array = noeuds.get(_noeud, [])
	while _i < liste.size():
		var ins: Dictionary = liste[_i]
		_i += 1
		if not _vrai(ins["cond"]):
			continue
		match ins["k"]:
			"ligne":
				return {"type": "ligne", "qui": _remplir(ins["qui"]), "texte": _remplir(ins["texte"])}
			"set":
				etat[ins["cle"]] = (int(etat.get(ins["cle"], 0)) if ins["op"] == "+=" else 0) + ins["val"]
			"saut":
				return _aller(ins["cible"])
			"choix":
				_choix = [ins]
				while _i < liste.size() and liste[_i]["k"] == "choix":
					if _vrai(liste[_i]["cond"]):
						_choix.append(liste[_i])
					_i += 1
				var textes: Array = []
				for c in _choix:
					textes.append(_remplir(c["texte"]))
				return {"type": "choix", "options": textes}
	return {"type": "fin"}


func _vrai(cond: String) -> bool:
	if cond == "":
		return true
	if cond.begins_with("!"):
		return int(etat.get(cond.substr(1).strip_edges(), 0)) == 0
	# À droite, un nombre ou une autre variable : « duel_gagne_varek > duel_perdu_varek ».
	var m := RegEx.create_from_string("^(\\w+)\\s*(>=|<=|==|!=|>|<)\\s*(-?\\d+|\\w+)$").search(cond)
	if m == null:
		return int(etat.get(cond, 0)) != 0
	var a := int(etat.get(m.get_string(1), 0))
	var droite := m.get_string(3)
	var b := int(droite) if droite.is_valid_int() else int(etat.get(droite, 0))
	match m.get_string(2):
		">=": return a >= b
		"<=": return a <= b
		"==": return a == b
		"!=": return a != b
		">": return a > b
		_: return a < b


func _remplir(t: String) -> String:
	for k in vars:
		t = t.replace("{%s}" % k, str(vars[k]))
	return t
