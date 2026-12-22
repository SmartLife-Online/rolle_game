shader_type spatial;
// Der Abgrund unter der Festung: erkaltete Schollen, glühende Risse tief im
// Dunst. Liegt weit unter dem Boden und ist nur außerhalb der Mauern zu sehen.
render_mode unshaded, fog_disabled, shadows_disabled;
#include "res://spiel/raeume/raumrauschen.gdshaderinc"
uniform vec3 dunst : source_color = vec3(0.045, 0.085, 0.095);
uniform vec3 tief : source_color = vec3(0.008, 0.012, 0.014);
uniform vec3 glut : source_color = vec3(1.0, 0.16, 0.02);
uniform float glutmenge = 0.5;
uniform float saat = 0.0;
varying vec3 ort;
void vertex() {
	ort = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 p = ort.xz + saat * 23.0;
	float a = wolken(p * 0.075 + vec2(TIME * 0.012, 0.0));
	float b = wolken(p * 0.19 - vec2(TIME * 0.02, TIME * 0.013) + a * 1.6);
	float schleier = smoothstep(0.28, 0.78, a * 0.6 + b * 0.5);
	vec2 zelle = p * 0.23 + 0.9 * vec2(rauschen(p * 0.35), rauschen(p * 0.35 + 7.0));
	vec2 i = floor(zelle);
	vec2 f = fract(zelle);
	float d1 = 9.0;
	float d2 = 9.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 o = gitter2(i + g);
			float d = length(g + o - f);
			if (d < d1) { d2 = d1; d1 = d; } else { d2 = min(d2, d); }
		}
	}
	float riss = 1.0 - smoothstep(0.0, 0.07, d2 - d1);
	float hof = 1.0 - smoothstep(0.0, 0.55, d2 - d1);
	float ort_glut = smoothstep(0.62 - 0.35 * glutmenge, 0.92 - 0.25 * glutmenge, rauschen(p * 0.06 + 40.0) * 0.7 + 0.3 * a);
	float puls = 0.75 + 0.25 * sin(TIME * 0.7 + p.x * 0.4 + p.y * 0.3);
	vec3 bild = mix(tief, dunst, schleier);
	bild += glut * (riss * 0.42 + hof * hof * 0.10) * ort_glut * puls * (1.0 - 0.75 * schleier);
	ALBEDO = bild;
}
