shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "res://kampf_probe/feuer.gdshaderinc"

// Eine Instanz je Flocke. Die Flugbahn bleibt im Raum des Auslösers.
uniform int stoff;
uniform vec4 farbe : source_color;
uniform float breite;
uniform float dauer;
uniform float fall;
uniform bool bodenfeuer = false;
instance uniform float alter = 0.0;
varying float t;
varying float saat;
varying float deckung;
varying float abstand_boden;

void vertex() {
	saat = INSTANCE_CUSTOM.w;
	vec3 v = INSTANCE_CUSTOM.xyz;
	float zeit = max(0.0, alter - dauer * 0.082 * saat);
	t = min(1.0, zeit / (dauer * (0.65 + 0.25 * fract(saat * 27.1))));
	vec3 weg = v * zeit;
	weg.y -= 0.5 * fall * zeit * zeit;
	v.y -= fall * zeit;
	float b = breite * (0.54 + 0.63 * fract(saat * 51.8));
	float l = b;
	float winkel = 6.28 * saat;
	vec2 achse = vec2(cos(winkel), sin(winkel));
	deckung = 1.0 - smoothstep(0.42, 1.0, t);
	if (stoff == 0 || stoff == 4) {
		// Nach innen gezogene Funken kehren nach dem Kollaps nicht um.
		if (stoff == 4) {
			weg = -v * (1.0 - smoothstep(0.0, 0.63, t));
			deckung *= 1.0 - smoothstep(0.49, 0.73, t);
		}
		vec2 flug = (VIEW_MATRIX * vec4(v, 0.0)).xy;
		achse = normalize(flug + vec2(0.0001));
		l = b + min(length(flug) * 0.041, b * 6.5);
		b *= 1.0 - 0.5 * t;
	} else if (stoff == 1 || stoff == 6) {
		b *= 0.44 + 0.88 * sqrt(t);
		l = b * (stoff == 6 ? 1.9 : 1.07);
		achse = vec2(sin(0.59 * saat - 0.28 + t * 0.27), 1.0);
		deckung *= smoothstep(0.0, 0.14, t);
	} else if (stoff == 2) {
		// Geisterströmungen um die aus dem Körper aufsteigende Seelenachse.
		float phi = winkel + t * 4.1;
		weg.xz += vec2(sin(phi), cos(phi)) * 0.31 * sin(t * PI);
		achse = normalize(vec2(0.63 * cos(phi), 1.0));
		l = b * (2.1 + sin(PI * t));
		deckung *= smoothstep(0.0, 0.12, t);
	} else if (stoff == 3) {
		// Kern und Kranz des Kontakts.
		b *= 0.25 + 0.85 * sqrt(t);
		l = b;
		deckung = 1.0 - smoothstep(0.0, 0.95, t);
	} else {
		weg.xz += 0.075 * vec2(sin(winkel + t * 6.0), cos(winkel + t * 5.0)) * t;
		b *= 0.33 + 0.67 * abs(sin(6.6 * t + winkel));
	}
	vec3 ort = MODEL_MATRIX[3].xyz + weg;
	deckung *= smoothstep(-0.02, 0.065, ort.y);
	vec4 blick = VIEW_MATRIX * vec4(ort, 1.0);
	blick.xy += achse * VERTEX.x * l + vec2(-achse.y, achse.x) * VERTEX.y * b;
	abstand_boden = (INV_VIEW_MATRIX * blick).y;
	POSITION = PROJECTION_MATRIX * blick;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float a = 1.0 - smoothstep(0.13, 1.0, r);
	vec3 rgb = farbe.rgb;
	if (stoff == 1 || stoff == 6 || stoff == 2) {
		vec2 q = p * 1.7 + vec2(t * 1.3, saat * 19.0);
		float flocke = 0.62 * rauschen(q) + 0.25 * rauschen(q * 2.73) + 0.13 * rauschen(q * 6.71);
		a = smoothstep(0.13, 0.64, flocke - r * 0.29) * (1.0 - smoothstep(0.61, 1.0, r));
		if (stoff == 2) {
			float w = p.y + sin(p.x * 3.6 + saat * 4.7 - 2.6 * t) * 0.29;
			a = (0.24 * a + 0.79 * exp(-abs(w) * 5.6)) * (1.0 - smoothstep(0.32, 1.0, r));
			rgb *= 1.5 + 2.0 * a;
		} else if (stoff == 6) {
			if (bodenfeuer) {
				a *= smoothstep(-0.02, 0.17, abstand_boden);
			}
			rgb = mix(vec3(0.64, 0.017, 0.004), rgb * 4.3, smoothstep(0.14, 0.76, a));
		}
	} else if (stoff == 3) {
		float n = rauschen(p * 4.0 + t);
		float ring = abs(r - 0.72 + (n - 0.5) * 0.29);
		a = (pow(a, 2.0) + (1.0 - smoothstep(0.0, 0.13, ring)) * n) * (1.0 - smoothstep(0.82, 1.0, r));
		rgb = mix(rgb * 1.7, vec3(6.1, 3.4, 0.72), a);
	} else if (stoff == 5) {
		a = 1.0 - smoothstep(0.51, 0.96, abs(p.y + 0.3 * p.x) + 0.77 * abs(p.x));
	} else {
		rgb = mix(rgb * 2.4, vec3(4.5, 2.0, 0.34), a * a * 0.77);
	}
	ALBEDO = rgb;
	ALPHA = clamp(farbe.a * a * deckung, 0.0, 1.0);
}
