shader_type spatial;

#include "res://kampf_probe/feuer.gdshaderinc"

uniform sampler2D basalt : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D feuer : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic;
uniform vec4 farbe : source_color = vec4(1.0);
uniform float kraft = 1.0;
uniform int art = 0;
uniform bool plattenbruch = false;
uniform float zerfall = 0.0;
varying vec3 ort;

void vertex() {
	ort = VERTEX;
}

void fragment() {
	// Die äußeren Platten brechen zuerst. Die Glut läuft über die Bruchkanten.
	vec2 p = UV;
	if (art >= 2) {
		p = vec2(0.036, 0.512) + abs(1.0 - mod(UV * vec2(1.19, 2.38), vec2(2.0))) * vec2(0.924, 0.472);
	}
	vec3 stein = texture(basalt, p).rgb;
	vec3 riss = texture(feuer, p).rgb;
	float hitze = clamp(riss.r + 0.28 * riss.g, 0.0, 1.0);
	vec3 dunkel = farbe.rgb * stein;
	vec3 licht = riss * kraft;
	if (art == 1) {
		dunkel *= COLOR.rgb;
	} else if (art >= 2) {
		dunkel = vec3(0.25, 0.247, 0.272) * COLOR.r * (0.19 + stein * stein);
		float k = art == 3 ? 0.22 : 2.76 * COLOR.g + 0.77 * COLOR.b;
		licht = vec3(2.85, 0.38, 0.008) * k * hitze * hitze;
		if (art == 4) {
			hitze = clamp(COLOR.r * (0.28 + stein.r * 1.36), 0.0, 1.0);
			licht = vec3(4.4, 1.04, 0.24) * hitze * hitze;
			dunkel = vec3(0.21, 0.012, 0.005);
		}
	}
	float korn = 0.68 * rauschen(UV * 33.0) + 0.32 * rauschen(UV * 104.0);
	float hoehe = clamp(ort.y * 1.44 + 0.30 * length(ort.xz), 0.0, 1.0);
	float spalt = 0.0;
	float rest;
	if (plattenbruch) {
		// Glut läuft zuerst durch die vorhandenen Risse. Die Kanten
		// dazwischen lösen sich als zusammenhängende Platten.
		vec2 feld = 4.7 * (ort.xy + vec2(0.6, -0.75) * ort.z) + 0.19 * korn;
		vec2 zelle = floor(feld);
		vec2 d = vec2(5.0);
		float platte = 0.0;
		for (int x = -1; x <= 1; x++) {
			for (int y = -1; y <= 1; y++) {
				vec2 z = zelle + vec2(float(x), float(y));
				float abstand = length(feld - z - 0.1 - 0.8 * vec2(gitter(z), gitter(z + 9.5)));
				if (abstand < d.x) {
					platte = gitter(z + 17.0);
				}
				d = vec2(min(d.x, abstand), min(d.y, max(d.x, abstand)));
			}
		}
		spalt = 1.0 - smoothstep(0.012, 0.065, d.y - d.x);
		float bruch = 1.01 - (0.28 * platte + 0.09 * korn + 0.19 * hoehe + 0.24 * hitze + 0.17 * spalt);
		rest = bruch - 1.07 * smoothstep(0.26, 0.92, zerfall);
	} else {
		float bruch = 1.025 - (0.39 * korn + 0.44 * hoehe + 0.16 * hitze);
		rest = bruch - 1.08 * smoothstep(0.365, 0.918, zerfall);
	}
	if (rest < 0.0) {
		discard;
	}
	float puls = plattenbruch ? smoothstep(0.0, 0.47, zerfall) : smoothstep(0.09, 0.56, zerfall);
	ALBEDO = dunkel * (0.87 - 0.42 * puls);
	ROUGHNESS = 0.70;
	METALLIC = 0.055;
	if (art != 4) {
		NORMAL_MAP = texture(relief, p).rgb;
		NORMAL_MAP_DEPTH = art >= 2 ? 0.41 : 1.14;
	}
	if (plattenbruch) {
		float saum = 1.0 - smoothstep(0.0, 0.034, rest);
		float ader = spalt * smoothstep(0.13, 0.42, zerfall) + hitze * (1.0 - smoothstep(0.14, 0.61, zerfall));
		EMISSION = licht * (1.0 + puls * 1.55) + vec3(3.9, 0.72, 0.045) * (saum + ader * 0.75) * (0.38 + korn);
	} else {
		float saum = 1.0 - smoothstep(0.0, 0.057, rest);
		EMISSION = licht * (1.0 + puls * 1.45) + vec3(5.2, 0.98, 0.066) * saum * (0.46 + korn);
	}
}
