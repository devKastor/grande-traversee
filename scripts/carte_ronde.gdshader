shader_type canvas_item;
// Carte ronde : montre la région autour du joueur, avec un liseré doré.

uniform vec2 centre = vec2(0.5);
uniform vec2 etendue = vec2(0.25);

void fragment() {
	vec2 d = UV - vec2(0.5);
	float r = length(d);
	if (r > 0.5) {
		discard;
	}
	vec2 uv = centre + d * etendue;
	vec4 c = texture(TEXTURE, uv);
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) {
		c = vec4(0.11, 0.3, 0.54, 1.0);
	}
	if (r > 0.465) {
		c = vec4(0.72, 0.57, 0.29, 1.0);
	} else if (r > 0.45) {
		c = vec4(0.16, 0.11, 0.08, 1.0);
	}
	COLOR = c;
}
