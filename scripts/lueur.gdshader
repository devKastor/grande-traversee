shader_type canvas_item;
render_mode blend_add;
// Lueur d'une créature : sa silhouette, d'une seule couleur, ajoutée à la lumière de la scène.
uniform vec4 couleur : source_color = vec4(1.0);

void fragment() {
	COLOR = vec4(couleur.rgb, COLOR.a * couleur.a);
}
