shader_type spatial;
render_mode cull_disabled;
#include "res://spiel/funde/loesen.gdshaderinc"

// Dieselbe Oberfläche wie das Standardmaterial der Figur. Beim Lösen wird ein
// Mensch als Ganzes zu Licht, danach übernimmt lichtleib.gdshader dasselbe Bild.
// Die Rüstung eines Geistes verweht mit ihm, überall zugleich.
uniform sampler2D bild : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec4 ton : source_color = vec4(1.0);
uniform vec3 leuchten : source_color = vec3(0.0);
uniform float leuchtkraft = 0.0;
uniform float metall = 0.0;
uniform float rau = 0.8;
uniform float tiefe = 1.0;
uniform bool eckfarbe = false;
uniform float loesen = 0.0;
uniform float hell = 0.0;
uniform bool verwehen = false;
// Nur bei den Schellen der Gefangenen über 0
uniform float abgesprungen = 0.0;
uniform vec3 lichtfarbe : source_color = vec3(1.0, 0.72, 0.36);
varying vec3 ort;

void vertex() {
	ort = VERTEX;
}

void fragment() {
	float saum = 0.0;
	float licht = verwehen ? 0.0 : loesen;
	if (verwehen && loesen > 0.0) {
		float hoehe = loes_rest(ort, loesen);
		if (hoehe < 0.0) discard;
		saum = 0.4 * smoothstep(0.0, 0.1, loesen) * (1.0 - smoothstep(0.0, 0.1, hoehe));
	}
	if (abgesprungen >= 1.0 || abgesprungen > loes_wolke(ort * 45.0) * 0.98 + 0.01) discard;
	vec3 farbe = ton.rgb * texture(bild, UV).rgb * (eckfarbe ? COLOR.rgb : vec3(1.0));
	float kante = pow(1.0 - clamp(abs(dot(normalize(NORMAL), VIEW)), 0.0, 1.0), 2.0);
	NORMAL_MAP = texture(relief, UV).rgb;
	NORMAL_MAP_DEPTH = tiefe;
	ALBEDO = farbe * (1.0 - licht);
	METALLIC = metall * (1.0 - licht);
	SPECULAR = 0.5 * (1.0 - licht);
	ROUGHNESS = rau;
	vec3 lichtbild = farbe * lichtfarbe * 1.15 + lichtfarbe * (0.1 + 1.1 * kante);
	EMISSION = mix(leuchten * leuchtkraft + lichtfarbe * hell * (0.06 + 0.8 * kante), lichtbild, licht) + lichtfarbe * saum * 3.0;
}
