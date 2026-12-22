shader_type spatial;
// Funken über einer Schale (art 0) und Ascheflocken über dem Abgrund (art 1).
// Jede Instanz folgt allein aus TIME und ihrem Zufall einer eigenen Bahn.
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://spiel/raeume/raumrauschen.gdshaderinc"
uniform int art = 0;
uniform vec3 hell : source_color = vec3(1.0, 0.5, 0.14);
uniform vec3 dunkel : source_color = vec3(0.35, 0.33, 0.34);
uniform float hoehe = 2.4;
uniform float versatz = 0.0; // eigener Takt je Schale
varying float leben;
varying float eigen;
void vertex() {
	vec4 z = INSTANCE_CUSTOM;
	float dauer = art == 0 ? 1.1 + 1.5 * z.y : 9.0 + 7.0 * z.y;
	float uhr = TIME + versatz;
	float t = fract(uhr / dauer + z.x);
	float runde = floor(uhr / dauer + z.x);
	leben = t;
	eigen = z.z;
	vec3 ort = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	vec2 streu = gitter2(vec2(z.x * 91.0, runde + versatz)) - 0.5;
	float groesse;
	if (art == 0) {
		float w = 6.0 * t + 6.283 * z.w;
		ort += vec3(streu.x * 0.5 + sin(w) * 0.16 * t, hoehe * (1.0 - (1.0 - t) * (1.0 - t)) * (0.5 + 0.6 * z.w), streu.y * 0.5 + cos(w * 0.8) * 0.16 * t);
		groesse = 0.030 * (1.0 - t * 0.7) * step(0.35, gitter(vec2(runde, z.y * 57.0)));
	} else {
		ort += vec3(streu.x * 3.0 + sin(TIME * 0.35 + z.w * 9.0) * 0.8 + t * 2.2, -hoehe * t, streu.y * 3.0 + cos(TIME * 0.3 + z.w * 7.0) * 0.6);
		groesse = 0.028 + 0.03 * z.w;
	}
	vec3 rechts = INV_VIEW_MATRIX[0].xyz;
	vec3 auf = INV_VIEW_MATRIX[1].xyz;
	float strecke = art == 0 ? 1.9 : 0.8 + 0.4 * sin(TIME * 2.0 + z.w * 20.0);
	vec3 welt = ort + (rechts * VERTEX.x + auf * VERTEX.y * strecke) * groesse;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(welt, 1.0)).xyz;
}
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	float a = 1.0 - smoothstep(0.45, 1.0, r);
	if (art == 0) {
		ALBEDO = mix(hell * 3.2, hell * vec3(1.2, 0.45, 0.2), leben);
		ALPHA = a * (1.0 - leben * leben);
	} else {
		ALBEDO = eigen > 0.8 ? hell * 1.6 : dunkel;
		ALPHA = a * smoothstep(0.0, 0.1, leben) * (1.0 - smoothstep(0.8, 1.0, leben)) * 0.75;
	}
}
