shader_type spatial;
// Ziehende Schwaden unterhalb der Mauerkrone. Der Boden des Raums verdeckt sie,
// die Kampffläche bleibt klar.
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://spiel/raeume/raumrauschen.gdshaderinc"
uniform vec3 dunst : source_color = vec3(0.10, 0.17, 0.185);
uniform float dichte = 0.5;
uniform vec2 zug = vec2(0.10, 0.04);
uniform float saat = 0.0;
uniform vec2 halb = vec2(12.0, 8.0);
uniform sampler2D tiefenbild : hint_depth_texture, filter_nearest, repeat_disable;
varying vec3 ort;
void vertex() {
	ort = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 p = ort.xz * 0.16 + saat * 9.0;
	float a = wolken(p + TIME * zug);
	float b = wolken(p * 1.7 - TIME * zug.yx * 1.6 + a * 1.4);
	float n = smoothstep(0.30, 0.82, a * 0.55 + b * 0.55);
	// Außen läuft die Bank weich aus.
	vec2 w = abs(ort.xz) - halb;
	float fern = 1.0 - smoothstep(16.0, 30.0, max(w.x, w.y));
	// Vor Mauern, Pfeilern und Fels läuft sie aus, statt sie zu schneiden.
	vec4 punkt = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, texture(tiefenbild, SCREEN_UV).r, 1.0);
	float dahinter = VERTEX.z - punkt.z / punkt.w;
	float weich = smoothstep(0.0, 2.6, dahinter);
	// Dichte Schwaden sind heller, dazwischen bleibt der Blick in die Tiefe frei.
	ALBEDO = dunst * mix(0.75, 1.9, smoothstep(0.34, 0.74, b));
	ALPHA = n * dichte * fern * weich;
}
