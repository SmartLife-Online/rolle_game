shader_type spatial;
// Räumliche Flamme in einem Kasten von 1 × 1 × 1 (Ursprung in der Mitte), der
// Strahl der Kamera tastet sie ab. So steht sie aus jedem Blickwinkel fest auf
// der Glut und löst sich nach oben in Zungen auf.
render_mode unshaded, blend_premul_alpha, cull_back, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://spiel/raeume/raumrauschen.gdshaderinc"

uniform vec3 kern : source_color = vec3(1.0, 0.72, 0.30);
uniform vec3 mitte : source_color = vec3(1.0, 0.30, 0.045);
uniform vec3 saum : source_color = vec3(0.50, 0.045, 0.012);
uniform float staerke = 1.0;
instance uniform float saat = 0.0;
instance uniform float hoehe = 1.0; // vom Skript, Licht und Flamme gehen gemeinsam

varying vec3 innen;
varying vec3 auge;

void vertex() {
	innen = VERTEX;
	auge = (inverse(MODEL_MATRIX) * vec4(CAMERA_POSITION_WORLD, 1.0)).xyz;
}

void fragment() {
	vec3 r = normalize(innen - auge);
	vec3 t1 = (0.5 * sign(r) - innen) / r;
	float lang = max(0.0, min(t1.x, min(t1.y, t1.z)));
	const int SCHRITTE = 26;
	float ds = lang / float(SCHRITTE);
	float zeit = TIME + saat * 13.0;
	float puls = clamp(hoehe, 0.3, 1.12);
	vec3 farbe = vec3(0.0);
	float frei = 1.0;
	vec3 p = innen + r * ds * fract(52.9829189 * fract(dot(floor(FRAGCOORD.xy), vec2(0.06711056, 0.00583715))));
	for (int i = 0; i < SCHRITTE; i++) {
		float h = (p.y + 0.5) / puls;
		if (h < 1.0) {
			vec2 q = p.xz * 2.0;
			// Auftrieb: Die Störung wandert nach oben und wächst mit der Höhe.
			float a = rauschen3(vec3(q * 1.25, h * 1.7 - zeit * 1.55) + saat * 5.0) - 0.5;
			float b = rauschen3(vec3(q.yx * 1.25 + 9.0, h * 1.7 - zeit * 1.75) - saat * 3.0) - 0.5;
			q += vec2(a, b) * (0.10 + 0.95 * h);
			float zunge = rauschen3(vec3(q * 3.7, h * 2.0 - zeit * 2.5) + saat);
			float fein = rauschen3(vec3(q * 8.3, h * 5.0 - zeit * 4.9) + saat);
			float weite = 0.54 * pow(max(0.0, 1.0 - h), 0.62) * (0.62 + 0.38 * smoothstep(0.0, 0.12, h) + 0.10);
			float d = weite - length(q) + (zunge - 0.50) * (0.42 + 0.80 * h) + (fein - 0.5) * (0.10 + 0.36 * h);
			float dichte = smoothstep(0.0, 0.20, d) * smoothstep(1.0, 0.66, h);
			// Zu den Seiten des Kastens läuft die Flamme aus.
			dichte *= 1.0 - smoothstep(0.34, 0.47, length(p.xz));
			if (dichte > 0.002) {
				float glut = clamp(d * 1.9 + 0.36 - 0.86 * h, 0.0, 1.0);
				vec3 f = mix(saum * 0.9, mitte * 1.5, smoothstep(0.03, 0.42, glut));
				f = mix(f, kern * 2.0, smoothstep(0.50, 0.98, glut));
				float deck = 1.0 - exp(-dichte * ds * 7.6);
				farbe += frei * f * deck;
				frei *= 1.0 - deck;
			}
		}
		p += r * ds;
	}
	ALBEDO = farbe * staerke;
	ALPHA = clamp((1.0 - frei) * 0.82, 0.0, 1.0);
}
