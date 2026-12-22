shader_type canvas_item;
render_mode unshaded;
// Weicher dunkler Grund hinter Meldungen mit zwei auslaufenden Glutfäden.
#include "res://spiel/hud/schmiede.gdshaderinc"

uniform vec2 groesse = vec2(800.0, 60.0);
uniform vec3 akzent = vec3(1.0, 0.5, 0.16);
uniform float frisch = 0.0;
// Ab diesem Anteil der halben Breite läuft der Grund aus.
uniform float auslauf = 0.62;

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	vec2 p = q * groesse * 0.5;
	float w = max(fwidth(p.y), 0.001) * 0.75;
	float quer = 1.0 - smoothstep(auslauf, 1.0, abs(q.x));
	float hoch = 1.0 - smoothstep(0.45, 1.0, abs(q.y));
	vec4 bild = vec4(0.018, 0.01, 0.012, 0.74 * quer * hoch);
	float zeile = abs(abs(p.y) - groesse.y * 0.5 + 7.0) - 0.6;
	float lauf = pow(max(1.0 - abs(q.x) / 0.94, 0.0), 0.8);
	vec3 faden = mix(BRONZE, akzent, 0.45) * (0.85 + 0.9 * frisch);
	bild = ueber(bild, faden, voll(zeile, w) * lauf * 0.95);
	float mitte = raute(vec2(p.x, abs(p.y) - groesse.y * 0.5 + 7.0), vec2(7.0, 3.6));
	bild = ueber(bild, GOLD * (0.8 + 0.5 * frisch), voll(mitte, w));
	COLOR *= bild;
}
