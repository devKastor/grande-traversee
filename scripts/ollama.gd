extends Node
## Client de l'IA locale (Ollama, sur cet ordinateur) : la réponse arrive morceau par morceau.
## Rien ne sort de la machine : l'adresse est 127.0.0.1.

signal morceau(texte: String)
signal fini(texte: String, ok: bool)

const HOTE := "127.0.0.1"
const PORT := 11434
const DELAI_MAX := 90.0

var modele := "qwen2.5:3b-instruct-q4_K_M"
var client: HTTPClient
var corps := ""
var tampon := PackedByteArray()
var etat := 0  # 0 libre, 1 connexion, 2 requête envoyée, 3 lecture
var texte := ""
var ecoule := 0.0


func prechauffer() -> void:
	## Charge le modèle en mémoire dès le lancement, pour que la première réponse ne tarde pas.
	var r := HTTPRequest.new()
	add_child(r)
	r.request_completed.connect(func(_a, _b, _c, _d): r.queue_free())
	r.request("http://%s:%d/api/generate" % [HOTE, PORT], ["Content-Type: application/json"],
		HTTPClient.METHOD_POST, JSON.stringify({"model": modele, "keep_alive": "30m"}))


func demander(messages: Array) -> void:
	client = HTTPClient.new()
	if client.connect_to_host(HOTE, PORT) != OK:
		_echec()
		return
	corps = JSON.stringify({"model": modele, "messages": messages, "stream": true, "keep_alive": "30m",
		"options": {"num_predict": 140, "temperature": 0.8}})
	texte = ""
	tampon.clear()
	ecoule = 0.0
	etat = 1


func _process(delta: float) -> void:
	if etat == 0:
		return
	ecoule += delta
	if ecoule > DELAI_MAX:
		_echec()
		return
	client.poll()
	var s := client.get_status()
	if s in [HTTPClient.STATUS_CANT_CONNECT, HTTPClient.STATUS_CANT_RESOLVE,
			HTTPClient.STATUS_CONNECTION_ERROR, HTTPClient.STATUS_TLS_HANDSHAKE_ERROR]:
		_echec()
		return
	match etat:
		1:
			if s == HTTPClient.STATUS_CONNECTED:
				client.request(HTTPClient.METHOD_POST, "/api/chat", ["Content-Type: application/json"], corps)
				etat = 2
		2:
			if s == HTTPClient.STATUS_BODY:
				if client.get_response_code() != 200:
					_echec()
					return
				etat = 3
			elif s == HTTPClient.STATUS_CONNECTED and client.has_response():
				_echec()
		3:
			if s == HTTPClient.STATUS_BODY:
				var bout := client.read_response_body_chunk()
				if bout.size() > 0:
					tampon.append_array(bout)
					_lignes()
			else:
				_lignes()
				_terminer(true)


func _lignes() -> void:
	while true:
		var n := tampon.find(10)
		if n < 0:
			return
		var ligne := tampon.slice(0, n).get_string_from_utf8()
		tampon = tampon.slice(n + 1)
		if ligne.strip_edges() == "":
			continue
		var d = JSON.parse_string(ligne)
		if typeof(d) != TYPE_DICTIONARY:
			continue
		if d.has("message"):
			texte += str(d["message"].get("content", ""))
			morceau.emit(texte)
		if d.get("done", false):
			_terminer(true)
			return


func _terminer(ok: bool) -> void:
	if etat == 0:
		return
	etat = 0
	if client:
		client.close()
	fini.emit(texte, ok and texte.strip_edges() != "")


func _echec() -> void:
	texte = ""
	_terminer(false)
