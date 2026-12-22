shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "res://kampf_probe/feuer.gdshaderinc"

// Eine offene Wand über der wandernden Bruchfront. In jedem Sektor
// rollt der Staub anders aus oder das Feuer schießt verschieden hoch.
uniform bool feuer;
uniform float radius;
instance uniform float fortschritt = 0.0;
varying vec2 richtung;
varying float hoehe;
varying float boee;

void vertex() {
	float t = fortschritt;
	// Der Mantel belegt nur einen Teil der Zylinder-UVs. Die Unterkante
	// muss am Boden liegen, auch bei abgeschalteten Deckflächen.
	hoehe = clamp(VERTEX.y + 0.5, 0.0, 1.0);
	richtung = VERTEX.xz;
	boee = rauschen(richtung * 7.6 + 12.4);
	float rund = 1.0 - pow(max(0.0, 1.0 - 2.18 * t), 2.2);
	float auf = smoothstep(0.0, 0.13, t) * (1.0 - smoothstep(0.26, 0.59, t));
	float wall = feuer ? 0.60 + 1.17 * boee : 0.30 + 0.93 * boee;
	float rolle = feuer ? hoehe * 0.19 : sin(PI * hoehe) * 0.31;
	VERTEX.xz *= max(0.03, radius * rund - (0.03 + rolle + boee * 0.13) * auf);
	VERTEX.y = 0.045 + auf * wall * hoehe;
}

void fragment() {
	float t = fortschritt;
	float h = hoehe;
	// Das Muster läuft über den Umfang ohne Naht und folgt der heißen Luft.
	vec2 p = richtung * (feuer ? 12.0 : 7.5) + vec2(0.4, 1.0) * (h * 2.8 - t * 9.0);
	float wirbel = rauschen(p + rauschen(p * 1.9) * 0.52);
	float faden = rauschen(p * 2.8 - t * 6.0);
	float dicht = wirbel * 0.71 + faden * 0.29;
	float grat = dicht + 0.14 * boee - h * 0.67;
	float deckung = smoothstep(0.02, 0.48, grat) * (1.0 - smoothstep(0.63, 1.0, h));
	if (feuer) {
		vec3 glut = mix(vec3(0.28, 0.009, 0.003), vec3(2.2, 0.16, 0.008), smoothstep(0.08, 0.41, grat));
		ALBEDO = mix(glut, vec3(3.2, 1.23, 0.17), smoothstep(0.47, 0.81, grat));
		deckung *= 0.59 + 0.39 * boee;
	} else {
		ALBEDO = mix(vec3(0.024, 0.013, 0.016), vec3(0.56, 0.38, 0.26), dicht * dicht);
		ALBEDO += vec3(0.43, 0.18, 0.05) * pow(max(0.0, 1.0 - h), 5.0) * boee;
		deckung *= 0.54 + 0.46 * boee;
	}
	ALPHA = deckung * smoothstep(0.0, 0.071, t) * (1.0 - smoothstep(0.22, 0.56, t));
}
