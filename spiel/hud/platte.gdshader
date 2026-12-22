shader_type canvas_item;
render_mode unshaded;
// Tafel aus geschwärztem Eisen mit Bronzefaden und Eckbeschlägen.
#include "res://spiel/hud/schmiede.gdshaderinc"

uniform vec2 groesse = vec2(300.0, 80.0);
uniform float fase = 11.0;
uniform float rahmen = 3.0;
uniform float deckung = 0.84;
uniform float beschlag = 1.0;
uniform vec3 akzent = vec3(1.0, 0.36, 0.08);
uniform float glut = 0.25;

void fragment() {
	vec2 p = (UV - 0.5) * groesse;
	float w = max(fwidth(p.x), 0.001) * 0.75;
	vec2 halb = groesse * 0.5 - 5.0;
	float d = kasten(p, halb, fase);
	vec2 n = normalize(vec2(dFdx(d), dFdy(d)) + 1e-5);
	vec4 bild = vec4(0.0, 0.0, 0.0, 0.5 * (1.0 - smoothstep(-1.0, 5.0, d)));

	float korn = wolke(p * 0.055 + 11.0);
	float faser = rausch(vec2(p.x * 0.02, p.y * 0.9));
	vec3 grund = mix(vec3(0.028, 0.022, 0.026), vec3(0.082, 0.066, 0.066), korn * 0.75 + faser * 0.25);
	grund *= 1.12 - 0.4 * UV.y;
	grund += akzent * glut * 0.34 * exp(-(halb.y - p.y) / 11.0) * (0.35 + 0.65 * wolke(vec2(p.x * 0.03, 2.0)));
	bild = ueber(bild, grund, voll(d, w) * deckung);

	bild = ueber(bild, eisen(p, n, clamp(-d / rahmen, 0.0, 1.0)), voll(d, w) * (1.0 - voll(d + rahmen, w)));
	bild = ueber(bild, vec3(0.012, 0.008, 0.008), voll(abs(d) - 0.55, w) * 0.9);

	// Der Bronzefaden wird zur Mitte der Tafel hin schwächer, die Ecken tragen Beschläge.
	vec2 ecke = halb - abs(p);
	float nah = exp(-min(ecke.x, 240.0) / 46.0) * exp(-ecke.y / 46.0);
	float faden = voll(abs(d + rahmen + 2.6) - 0.5, w);
	bild = ueber(bild, BRONZE * (0.62 + 0.55 * max(dot(n, vec2(-0.42, -0.9)), 0.0)), faden * (0.3 + 0.7 * nah));
	float niete = raute(ecke - vec2(fase * 0.5 + 5.0), vec2(4.2));
	vec3 metall = mix(BRONZE * 0.45, GOLD, clamp(0.55 - (ecke.y - fase * 0.5 - 5.0) * 0.0 + dot(sign(p) * 0.0 + normalize(p + 1e-3), vec2(-0.3, -0.6)) * 0.5, 0.0, 1.0));
	bild = ueber(bild, vec3(0.01), voll(niete - 1.3, w) * beschlag);
	bild = ueber(bild, metall, voll(niete, w) * beschlag);
	COLOR *= bild;
}
