shader_type canvas_item;
render_mode blend_add;
// Lueur d'une créature : sa silhouette floue, d'une seule couleur, ajoutée à la lumière de la scène.
// Le flou lit les pixels voisins : chaque case de la planche garde une marge transparente.
uniform vec4 couleur : source_color = vec4(1.0);
uniform float rayon = 3.0;

void fragment() {
	float somme = 0.0;
	float poids = 0.0;
	for (int i = -3; i <= 3; i++) {
		for (int j = -3; j <= 3; j++) {
			vec2 d = vec2(float(i), float(j));
			float w = max(0.0, 1.0 - length(d) / 4.2);
			somme += texture(TEXTURE, UV + d * rayon / 3.0 * TEXTURE_PIXEL_SIZE).a * w;
			poids += w;
		}
	}
	COLOR = vec4(couleur.rgb, somme / poids * couleur.a * 0.85);
}
