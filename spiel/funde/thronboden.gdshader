shader_type spatial;
render_mode fog_disabled;
#include "res://kampf_probe/feuer.gdshaderinc"

// Boden der Thronhalle: dunkle Platten, eingelegtes Gold und das Siegel, auf
// dem der Held ankommt. Zum Rand hin versinkt die Halle im Dunkel.
uniform float siegel = 0.0; // Licht im Ankunftssiegel
uniform vec3 farbe : source_color = vec3(0.56, 0.26, 1.0);
uniform vec3 gold : source_color = vec3(0.86, 0.56, 0.2);
uniform sampler2D bild : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float textur = 0.0;
uniform float glanz = 1.0; // Glanz des eingelegten Goldes
varying vec3 ort;

float strecke(vec2 p, vec2 a, vec2 b) {
	vec2 q = b - a;
	return length(p - a - q * clamp(dot(p - a, q) / dot(q, q), 0.0, 1.0));
}

void vertex() {
	ort = VERTEX;
}

void fragment() {
	vec2 p = ort.xz;
	float r = length(p);
	vec2 platte = p / 1.5;
	platte.x += 0.5 * mod(floor(platte.y), 2.0);
	vec2 rest = abs(fract(platte) - 0.5);
	float fuge = smoothstep(0.482, 0.494, max(rest.x, rest.y));
	vec2 nr = floor(platte);
	float ton = fract(sin(dot(nr, vec2(12.9, 78.2))) * 43758.5);
	float ader = smoothstep(0.42, 0.5, abs(rauschen(p * 1.7 + ton * 9.0) - 0.5) * 2.0 + 0.36) ;
	float n = rauschen(p * 6.0);
	vec3 stein = mix(vec3(0.03, 0.028, 0.042), vec3(0.062, 0.056, 0.076), ton) * (0.8 + 0.4 * n);
	stein *= 1.0 + 0.16 * (1.0 - ader);
	vec2 uv = p * 0.36 + ton * 7.0;
	stein *= mix(1.0, 0.45 + 0.7 * pow(dot(texture(bild, uv).rgb, vec3(0.3, 0.5, 0.2)) / 0.0126, 1.2), textur);
	vec2 beule = (texture(relief, uv).xy * 2.0 - 1.0) * textur * (1.0 - fuge);
	stein = mix(stein, vec3(0.006), fuge);
	float px = fwidth(r) * 0.8;
	float linien = smoothstep(0.035 + px, 0.035 - px, abs(r - 2.15)) + smoothstep(0.018 + px, 0.018 - px, abs(r - 1.72)) + smoothstep(0.02 + px, 0.02 - px, abs(r - 0.62));
	float w = atan(p.x, -p.y);
	float strahl = abs(fract(w / TAU * 14.0) - 0.5) / 14.0 * TAU * r;
	linien += smoothstep(0.02 + px, 0.02 - px, strahl) * step(0.62, r) * step(r, 1.72);
	vec2 k = vec2(abs(p.x), p.y) / 2.1;
	float krone = min(strecke(k, vec2(0.0, 0.1), vec2(0.13, 0.1)), min(strecke(k, vec2(0.13, 0.1), vec2(0.17, -0.09)), min(strecke(k, vec2(0.17, -0.09), vec2(0.07, 0.01)), strecke(k, vec2(0.07, 0.01), vec2(0.0, -0.14)))));
	linien += smoothstep(0.015 + px, 0.015 - px, krone);
	// Der Weg vom Siegel zu den Stufen
	linien += smoothstep(0.03 + px, 0.03 - px, abs(abs(p.x) - 1.25)) * step(p.y, -1.75) * step(-3.0, p.y);
	linien = clamp(linien, 0.0, 1.0);
	float innen = step(r, 2.2);
	// Brennt das Siegel, verdrängt sein Violett das Gold der Linien. Dazwischen
	// werden sie dunkel, sonst mischt sich Rosa.
	float brand = innen * smoothstep(0.0, 0.22, siegel);
	float violett = siegel * innen * smoothstep(0.2, 0.42, siegel);
	ALBEDO = mix(stein, gold * 0.75 * mix(0.35, 1.0, glanz) * (1.0 - 0.92 * brand), linien);
	METALLIC = linien * 0.6;
	ROUGHNESS = mix(0.34 + 0.2 * n, 0.3, linien);
	SPECULAR = 0.35;
	NORMAL = normalize((VIEW_MATRIX * vec4(normalize(vec3(beule.x * 0.8, 1.0, beule.y * 0.8)), 0.0)).xyz);
	float rand = smoothstep(11.0, 5.5, length(p * vec2(0.82, 1.0) + vec2(0.0, 1.8)));
	EMISSION = (gold * linien * 0.16 * glanz * (1.0 - brand) + farbe * vec3(0.72, 0.6, 1.0) * (linien * 1.9 + 0.08 * exp(-r)) * violett) * rand;
	ALBEDO *= rand;
	SPECULAR *= rand;
}
