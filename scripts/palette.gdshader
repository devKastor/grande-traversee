shader_type canvas_item;
// Recoloration LPC : chaque couleur de la palette source devient celle de la palette cible.
// Deux matériaux par couche au plus (ex. armure de cuir : cuir + boucles de métal).

uniform vec4 src1[8];
uniform vec4 dst1[8];
uniform int n1 = 0;
uniform vec4 src2[8];
uniform vec4 dst2[8];
uniform int n2 = 0;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	bool fait = false;
	for (int i = 0; i < 8; i++) {
		if (!fait && i < n1 && all(lessThan(abs(c.rgb - src1[i].rgb), vec3(0.006)))) {
			c.rgb = dst1[i].rgb;
			fait = true;
		}
	}
	for (int i = 0; i < 8; i++) {
		if (!fait && i < n2 && all(lessThan(abs(c.rgb - src2[i].rgb), vec3(0.006)))) {
			c.rgb = dst2[i].rgb;
			fait = true;
		}
	}
	COLOR = c;
}
