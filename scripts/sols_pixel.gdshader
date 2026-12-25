shader_type canvas_item;
// Les sols de la carte en pixel art (Pixel.ACTIF) : comme sols.gdshader, mais au pixel du monde près.
// Les sols peints de la carte. TEXTURE est la carte des sols : un texel par case,
// R = rang de la couche (0 = eau, puis l'ordre de COUCHES dans ile.gd), G = eau profonde.
// Chaque couche recouvre les plus basses, avec un bord irrégulier tiré d'un bruit ;
// l'eau ondule et une frange d'écume respire le long du rivage.

uniform sampler2DArray sols : source_color, filter_nearest, repeat_enable;
uniform int couches = 13;
uniform vec2 cases = vec2(180.0, 130.0);
uniform float T = 32.0;
uniform float repetition = 256.0;   // pixels du monde couverts par une texture
uniform float echelles[14];         // par couche : < 1 resserre le motif (pavés, galets), 0 = 1

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float bruit(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
		mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

vec3 peint(vec2 px, int k) {
	// Deux lectures à des échelles et des sens différents : la répétition de la texture ne se voit plus.
	float e = echelles[k] > 0.0 ? echelles[k] : 1.0;
	vec2 uv = px / (repetition * e);
	vec3 a = texture(sols, vec3(uv, float(k))).rgb;
	return a;    // une seule lecture : la grille des pixels reste nette
}

void fragment() {
	// Pixel art : chaque calcul se fait au pixel du monde près (bords en marches, eau qui glisse pixel par pixel).
	vec2 px = floor(UV * cases * T) + 0.5;
	vec2 c = px / T;
	vec2 g = c - 0.5;
	ivec2 a = ivec2(floor(g));
	vec2 f = fract(g);
	ivec2 m = ivec2(cases) - 1;
	vec4 t00 = texelFetch(TEXTURE, clamp(a, ivec2(0), m), 0);
	vec4 t10 = texelFetch(TEXTURE, clamp(a + ivec2(1, 0), ivec2(0), m), 0);
	vec4 t01 = texelFetch(TEXTURE, clamp(a + ivec2(0, 1), ivec2(0), m), 0);
	vec4 t11 = texelFetch(TEXTURE, clamp(a + ivec2(1, 1), ivec2(0), m), 0);
	ivec4 r = ivec4(int(t00.r * 255.0 + 0.5), int(t10.r * 255.0 + 0.5), int(t01.r * 255.0 + 0.5), int(t11.r * 255.0 + 0.5));
	vec4 w = vec4((1.0 - f.x) * (1.0 - f.y), f.x * (1.0 - f.y), (1.0 - f.x) * f.y, f.x * f.y);
	float n = bruit(px / 22.0) * 0.6 + bruit(px / 7.0) * 0.4 - 0.5;

	// L'eau : deux nappes qui glissent l'une sur l'autre, plus sombre et plus bleue au large.
	vec2 uv = px / repetition;
	vec2 houle = vec2(sin(TIME * 0.7 + px.y / 40.0), cos(TIME * 0.6 + px.x / 45.0)) * 0.006;
	vec3 e1 = texture(sols, vec3(uv + floor(vec2(TIME * 3.0, TIME * 1.8) + houle * repetition) / repetition, 0.0)).rgb;
	vec3 e2 = texture(sols, vec3(uv + 0.5 - floor(vec2(TIME * 2.3, -TIME * 1.0) - houle * repetition) / repetition, 0.0)).rgb;
	vec3 col = mix(e1, e2, 0.5) * vec3(0.78, 0.9, 0.95);
	float profond = dot(w, vec4(t00.g, t10.g, t01.g, t11.g));
	col = mix(col, col * vec3(0.32, 0.5, 0.78), smoothstep(0.0, 1.0, profond) * 0.85);

	for (int k = 1; k <= couches; k++) {
		float cov = dot(w, vec4(greaterThanEqual(r, ivec4(k))));
		if (cov <= 0.0) {
			continue;
		}
		float v = cov + n * 0.5;
		if (k == 1) {
			// L'écume : une frange claire juste avant la terre, qui respire avec la houle.
			float frange = step(0.30, v) * (1.0 - step(0.44, v));
			col = mix(col, vec3(0.93, 0.97, 1.0), frange * (0.5 + 0.2 * step(0.0, sin(TIME * 1.6 + px.x / 30.0 + px.y / 50.0))));
		}
		col = mix(col, peint(px, k), step(0.49, v));
	}
	COLOR = vec4(col, 1.0);
}
