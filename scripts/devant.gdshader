shader_type canvas_item;
// Le haut des objets (cimes, toits) qui passe devant les personnages : autour de l'aventurier, il s'éclaircit,
// pour qu'on se voie derrière sans se perdre. Ailleurs, rien ne change.
uniform vec2 joueur;
uniform float rayon = 30.0;
varying vec2 monde;

void vertex() {
	monde = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float f = smoothstep(rayon * 0.55, rayon, distance(monde, joueur));
	c.a *= mix(0.6, 1.0, f);
	COLOR = c;
}
