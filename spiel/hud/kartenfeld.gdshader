shader_type canvas_item;
render_mode unshaded;
// Ein Raum auf der Karte: 0 unbekannt im Aschenebel, 1 erreichbar hinter
// glühendem Fallgitter, 2 umkämpft, 3 geräumt als ruhige Steinplatte.
#include "res://spiel/hud/schmiede.gdshaderinc"

uniform vec2 groesse = vec2(78.0, 42.0);
uniform int zustand = 0;
uniform vec2 platz = vec2(0.0);
uniform float frisch = 0.0;
uniform float uhr = 0.0;

void fragment() {
	vec2 p = (UV - 0.5) * groesse;
	float w = max(fwidth(p.x), 0.001) * 0.75;
	float d = kasten(p, groesse * 0.5 - 2.0, 7.0);
	vec2 n = normalize(vec2(dFdx(d), dFdy(d)) + 1e-5);
	float korn = wolke(p * 0.09 + platz * 7.3);
	vec4 bild = vec4(0.0);
	if (zustand == 0) {
		vec3 nebel = mix(vec3(0.05, 0.045, 0.052), vec3(0.12, 0.108, 0.118), wolke(p * 0.05 + platz * 5.0));
		bild = ueber(bild, nebel, voll(d, w) * 0.62);
		float punkte = step(0.5, fract((atan(p.y / groesse.y, p.x / groesse.x)) * 5.1));
		bild = ueber(bild, vec3(0.3, 0.27, 0.26), voll(abs(d + 1.0) - 0.5, w) * punkte * 0.7);
	} else if (zustand == 1) {
		vec3 schein = mix(vec3(0.24, 0.035, 0.012), vec3(0.78, 0.2, 0.035), smoothstep(-0.2, 0.62, UV.y - 0.3 + korn * 0.4));
		bild = ueber(bild, schein, voll(d, w) * 0.95);
		vec2 g = abs(fract((p + vec2(6.5, 5.5)) / vec2(13.0, 13.0)) - 0.5) * 13.0;
		float gitter = min(g.x, g.y + 1.2) - 1.7;
		bild = ueber(bild, vec3(0.055, 0.042, 0.042) + vec3(0.12, 0.05, 0.02) * (1.0 - UV.y), voll(gitter, w) * voll(d, w) * 0.94);
		// Unter der mehrzeiligen Vorschau bleibt das Gitter im Schatten.
		float mitte = 1.0 - smoothstep(-10.0, -1.0, d);
		bild = ueber(bild, vec3(0.1, 0.022, 0.012), mitte * 0.86);
		bild = ueber(bild, vec3(0.98, 0.42, 0.12), voll(abs(d + 1.2) - 0.75, w));
	} else if (zustand == 2) {
		float puls = 0.5 + 0.5 * sin(uhr * 2.6);
		vec3 feuer = mix(vec3(0.22, 0.012, 0.012), vec3(0.62, 0.05, 0.03), korn * 0.9 + 0.1 * puls);
		bild = ueber(bild, feuer, voll(d, w) * 0.97);
		float risse = 1.0 - smoothstep(0.0, 0.07, abs(korn - 0.5));
		bild = ueber(bild, vec3(1.0, 0.45, 0.12), risse * 0.6 * voll(d + 3.0, w));
		bild = ueber(bild, vec3(0.13, 0.012, 0.012), exp(-pow(p.y / 9.0, 2.0)) * 0.6 * voll(d + 2.0, w));
	} else {
		vec2 fuge = abs(fract((p + vec2(0.0, 7.0)) / vec2(26.0, 14.0)) - 0.5) * vec2(26.0, 14.0);
		vec3 stein = mix(vec3(0.17, 0.165, 0.175), vec3(0.3, 0.285, 0.28), korn);
		stein *= 1.18 - 0.42 * UV.y;
		stein *= 1.0 - 0.45 * max(1.0 - smoothstep(0.4, 1.4, fuge.x), 1.0 - smoothstep(0.4, 1.4, fuge.y));
		bild = ueber(bild, stein, voll(d, w) * 0.95);
		bild = ueber(bild, vec3(0.62, 0.58, 0.52), voll(abs(d + 1.0) - 0.6, w) * (0.45 + 0.4 * max(dot(n, vec2(-0.4, -0.9)), 0.0)));
	}
	bild.rgb = mix(bild.rgb, vec3(1.0, 0.86, 0.6), frisch * 0.45);
	COLOR *= bild;
}
