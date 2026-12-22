shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://kampf_probe/feuer.gdshaderinc"

// Alle Lichter eines Fundes in einer Oberfläche. UV2.x ist die Art, UV2.y ein
// Wert je Art. Licht addiert sich, COLOR.a gibt die Stärke.
uniform float rest = 1.0;

float teil(vec2 p, vec2 a, vec2 b) {
	vec2 q = b - a;
	return length(p - a - q * clamp(dot(p - a, q) / dot(q, q), 0.0, 1.0));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float art = floor(UV2.x + 0.5);
	float w = UV2.y;
	float r = length(p);
	vec3 licht = vec3(0.0);
	float deckung = 0.0;
	if (art < 0.5) {
		float f = max(0.0, 1.0 - r);
		// w = 1 ist ein weicher Schein ohne heißen Kern
		licht = COLOR.rgb * (f * f * f * 0.9 + exp(-34.0 * r * r) * 1.7 * (1.0 - w)) * (1.0 - 0.35 * w);
	} else if (art < 1.5) {
		// Vierstrahliger Stern
		float s = exp(-24.0 * abs(p.x)) * max(0.0, 1.0 - abs(p.y)) + exp(-24.0 * abs(p.y)) * max(0.0, 1.0 - abs(p.x));
		licht = COLOR.rgb * (s * 1.5 + exp(-40.0 * r * r) * 1.6) + vec3(0.7) * exp(-90.0 * r * r);
	} else if (art < 2.5) {
		// Kraftband: heller Faden, dunkler Leib, aufgerissene Ränder
		float x = UV.x;
		float n = rauschen(vec2(x * 7.0 - w * 3.1, UV.y * 2.0 + w));
		float m = rauschen(vec2(x * 19.0 - w * 6.0, UV.y * 5.0 - w * 1.3));
		float y = abs(p.y + (n - 0.5) * 0.7 * (1.0 - x * 0.6));
		// Dunkle Lücken wandern durch den Faden, er ist gewachsen, kein Strahl.
		float luecke = smoothstep(0.3, 0.62, rauschen(vec2(x * 9.0 - w * 4.2, w * 0.6 + 7.0)) * 0.75 + n * 0.3);
		float faden = exp(-10.0 * y) * luecke + 0.55 * exp(-24.0 * abs(y - 0.26 - 0.3 * m)) * (0.4 + 0.6 * luecke);
		float leib = smoothstep(1.0, 0.25, y + 0.35 * m);
		float ende = smoothstep(0.0, 0.3, x) * smoothstep(1.0, 0.9, x);
		licht = (COLOR.rgb * (faden * 2.0 + leib * 0.35) + mix(COLOR.rgb, vec3(1.0), 0.35) * 0.6 * exp(-30.0 * y) * luecke) * ende;
		deckung = leib * ende * 0.5;
	} else if (art < 3.5) {
		// Rangstein: geschliffene Raute mit dunkler Fassung
		float d = abs(p.x) + abs(p.y);
		float kern = smoothstep(0.62, 0.56, d);
		float fassung = smoothstep(1.0, 0.94, d);
		float schliff = 0.55 + 0.45 * step(p.x * p.y, 0.0) + 0.5 * smoothstep(0.24, 0.2, d);
		licht = mix(vec3(0.02, 0.015, 0.02), COLOR.rgb * schliff * 1.5, kern) * fassung;
		licht += COLOR.rgb * 0.35 * smoothstep(0.1, 0.0, abs(d - 0.8));
		deckung = fassung;
	} else if (art < 4.5) {
		// Glimmender Riss im Kreis, w ist die Breite
		float a = atan(p.y, p.x);
		vec2 lauf = vec2(cos(a), sin(a));
		float n = rauschen(lauf * 3.1 + w * 40.0) * 0.65 + rauschen(lauf * 9.0 + r * 5.0) * 0.35;
		float d = abs(r - 0.86 + w + (n - 0.5) * 0.12);
		float offen = smoothstep(0.24, 0.62, n);
		licht = COLOR.rgb * offen * (smoothstep(w, 0.0, d) * 1.5 + 0.4 * exp(-7.0 * d / max(w * 6.0, 0.02))) * smoothstep(1.0, 0.93, r);
	} else if (art < 5.5) {
		// Staub deckt, statt zu leuchten
		float n = rauschen(p * 2.3 + w * 7.0) * 0.6 + rauschen(p * 5.1 - w * 3.0) * 0.4;
		deckung = smoothstep(1.0, 0.2, r + (n - 0.5) * 0.9);
		licht = COLOR.rgb * deckung * (0.7 + 0.6 * n);
	} else if (art < 6.5) {
		// Strahlenkranz, w dreht
		float a = atan(p.y, p.x) + w;
		float s = pow(0.5 + 0.5 * cos(a * 8.0), 5.0) + 0.5 * pow(0.5 + 0.5 * cos(a * 13.0 - w * 3.0), 9.0);
		licht = COLOR.rgb * s * smoothstep(1.0, 0.15, r) * smoothstep(0.05, 0.3, r);
	} else if (art > 10.5) {
		// Kantiger Splitter mit zwei Bruchflächen, w taumelt
		vec2 q = mat2(vec2(cos(w), sin(w)), vec2(-sin(w), cos(w))) * p;
		q.y *= 1.0 + 0.8 * abs(sin(w * 0.7));
		float d = max(max(q.x * 1.5 + q.y * 0.75, -q.x * 1.8 + q.y * 0.45), -q.y - q.x * 0.35);
		deckung = smoothstep(0.66, 0.54, d);
		float flaeche = q.x * 0.9 - q.y * 0.4 > 0.02 ? 1.35 : 0.5;
		licht = COLOR.rgb * deckung * (flaeche + 2.2 * pow(abs(sin(w * 1.3 + 0.6)), 14.0));
	} else if (art > 9.5) {
		// Stehender Mensch aus Licht, doppelt so hoch wie breit. Ganze Zahl von w:
		// Haltung, Nachkommastelle: wie weit der Arm gehoben ist.
		float z = floor(w);
		vec2 q = vec2(p.x, p.y * 2.0);
		q.x += (fract(z * 0.37) - 0.5) * 0.2 * (q.y + 1.8) * 0.4;
		float seite = mod(z, 2.0) * 2.0 - 1.0;
		vec2 k = q - vec2(seite * 0.07, 1.36);
		float d = length(k * vec2(1.12, 0.94)) - 0.25;
		// Schultern, Hüfte und zerrissener Saum
		float breit = mix(0.27, 0.37, smoothstep(0.35, 0.92, q.y)) + 0.15 * smoothstep(0.2, -1.2, q.y) + 0.03 * sin(q.y * 5.0 + z);
		breit *= smoothstep(1.12, 0.86, q.y) * 0.62 + 0.38;
		float saum = -1.05 - 0.3 * rauschen(vec2(q.x * 5.0 + z * 3.0, z));
		float rumpf = max(abs(q.x) - breit, max(q.y - 1.06, saum - q.y));
		float misch = clamp(0.5 + 0.5 * (rumpf - d) / 0.2, 0.0, 1.0);
		d = mix(rumpf, d, misch) - 0.2 * misch * (1.0 - misch);
		d = min(d, teil(q, vec2(0.17, -1.0), vec2(0.21, -1.74)) - 0.1);
		d = min(d, teil(q, vec2(-0.17, -1.0), vec2(-0.15, -1.64)) - 0.1);
		vec2 ell = vec2(seite * 0.56, 0.22);
		d = min(d, min(teil(q, vec2(seite * 0.32, 0.84), ell) - 0.11, teil(q, ell, mix(vec2(seite * 0.3, -0.25), vec2(seite * 0.74, 1.05), fract(w) * 1.1)) - 0.09));
		d = min(d, teil(q, vec2(-seite * 0.33, 0.84), vec2(-seite * 0.5, -0.2)) - 0.11);
		// Kein Umriss: Das Licht sitzt innen und franst wie Rauch aus.
		float n = rauschen(vec2(q.x * 2.4 + z * 5.0, q.y * 1.7 - TIME * 1.6));
		float m = rauschen(vec2(q.x * 6.0 - z, q.y * 4.5 - TIME * 2.6 + z * 3.0));
		d += (m - 0.5) * 0.16 * smoothstep(1.3, -1.2, q.y);
		float leib = smoothstep(0.07, -0.13, d);
		float tief = smoothstep(-1.8, 0.5, q.y);
		float seitlich = 0.5 + 0.5 * clamp(q.x * 2.2 * seite, -1.0, 1.0);
		deckung = max(leib * 0.62, smoothstep(0.24, 0.0, d) * 0.5) * mix(0.35, 1.0, tief);
		licht = COLOR.rgb * leib * mix(0.12, 1.0, tief) * (0.34 + 0.5 * seitlich + 0.45 * (n - 0.4) + 0.35 * smoothstep(0.75, 1.5, q.y)) + COLOR.rgb * 0.13 * exp(-7.0 * max(d, 0.0)) * (1.0 - leib) * tief;
	} else if (art > 8.5) {
		// Geschlossene Welle: scharfe Front, weicher Nachzug nach innen, w ist die Breite
		float a = atan(p.y, p.x);
		vec2 lauf = vec2(cos(a), sin(a));
		float n = rauschen(lauf * 2.6 + 3.0) * 0.6 + rauschen(lauf * 9.0) * 0.4;
		float innen = 0.95 - r;
		float zug = smoothstep(-0.22 * w, 0.0, innen) * exp(-3.2 * max(innen, 0.0) / w);
		licht = COLOR.rgb * zug * (0.75 + 0.7 * n) + mix(COLOR.rgb, vec3(1.0), 0.45) * exp(-9.0 * abs(innen) / w) * 0.8;
		licht *= smoothstep(1.0, 0.96, r);
	} else if (art > 7.5) {
		// Risse im Boden, Nachkommastelle von w ist ihre Reichweite
		float weite = fract(w);
		float a = atan(p.y, p.x) / 6.2831853 + 0.5;
		float d = 9.0;
		float lauf = 0.0;
		float fein = 0.0;
		for (int i = 0; i < 9; i++) {
			float z = fract(sin(float(i) * 12.99 + floor(w) * 4.1) * 437.58);
			float mitte = (float(i) + 0.8 * (z - 0.5)) / 9.0;
			float knick = (rauschen(vec2(r * 6.0, float(i) * 3.7 + floor(w))) - 0.5) * 0.16 + (rauschen(vec2(r * 19.0, float(i) * 5.1)) - 0.5) * 0.045 / max(r, 0.2);
			float ab = abs(fract(a - mitte - knick + 0.5) - 0.5) * 6.2831853 * r;
			float lang = weite * (0.5 + 0.5 * z);
			float breit = 0.034 * smoothstep(lang, lang * 0.15, r);
			float rand = ab / max(breit, 0.0005) + step(lang, r) * 20.0;
			if (rand < d) { d = rand; lauf = z; fein = breit; }
		}
		float glut = 0.55 + 0.75 * rauschen(vec2(r * 9.0 + TIME * 3.0, lauf * 20.0));
		licht = COLOR.rgb * (smoothstep(1.0, 0.0, d) * 2.2 * glut + 0.22 * exp(-0.5 * d)) + COLOR.rgb * 0.5 * exp(-9.0 * r) * weite;
		deckung = smoothstep(2.2, 0.8, d) * 0.7;
		fein = clamp(fein / max(fwidth(r) * 1.2, 0.0001), 0.0, 1.0);
		licht *= fein;
		deckung *= fein;
	} else {
		// Wirbel um eine dunkle Mitte: gebundene Kraft. Ein starker und ein
		// schwacher Arm winden sich hinein, nichts daran ist regelmäßig.
		p += vec2(0.09, -0.06) * sin(w * 1.1);
		r = length(p);
		float zug = 2.3 * log(max(r, 0.04)) + w * 2.6;
		vec2 q = mat2(vec2(cos(zug), sin(zug)), vec2(-sin(zug), cos(zug))) * p / max(r, 0.04);
		float n = rauschen(q * 1.7 + vec2(5.0, r * 3.0 - w * 0.8));
		float n2 = rauschen(q * 4.3 + vec2(r * 6.0 + w, 2.0));
		float arm = pow(0.5 + 0.5 * q.x, 4.0) + 0.4 * pow(max(0.0, dot(q, vec2(-0.8, 0.6))), 8.0);
		float mitte = 0.27 + 0.1 * (n - 0.5);
		float aussen = smoothstep(1.0, 0.3, r + 0.4 * n2 * (1.0 - arm));
		float schlund = smoothstep(mitte + 0.07, mitte - 0.05, r);
		float faden = (1.0 - schlund) * aussen * (0.12 + 1.25 * arm) * (0.45 + 0.8 * n);
		deckung = schlund * 0.88 + 0.35 * aussen * (0.4 + 0.6 * arm);
		licht = COLOR.rgb * faden * 1.7 + mix(COLOR.rgb, vec3(1.0), 0.35) * exp(-16.0 * abs(r - mitte - 0.05)) * (0.04 + 1.1 * arm) * 0.8;
	}
	ALBEDO = licht * COLOR.a * rest;
	ALPHA = clamp(deckung * COLOR.a, 0.0, 1.0) * rest;
}
