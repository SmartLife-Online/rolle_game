shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "res://kampf_probe/feuer.gdshaderinc"

// 0 Sprung, 1 Basalt, 2 Glut, 3/4 Druckwellen, 5/6 Eintritt, 7 Brand an Deckung.
uniform int form;
instance uniform float fortschritt = 0.0;
instance uniform float kontrast = 0.0;

float linie(float abstand, float breite) {
	return 1.0 - smoothstep(breite * 0.32, breite, abs(abstand));
}

// Schmale, verzweigte Brüche. Beide Stufen verwenden dasselbe Bruchbild.
float spalten(vec2 p, float zahl, float korn) {
	vec2 g = p * zahl + 0.23 * vec2(korn, rauschen(p * 8.0));
	vec2 z = floor(g);
	vec2 d = vec2(5.0);
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 nachbar = z + vec2(float(x), float(y));
			vec2 punkt = nachbar + vec2(gitter(nachbar), gitter(nachbar + 91.2)) * 0.76 + 0.12;
			float a = length(g - punkt);
			d = vec2(min(d.x, a), min(d.y, max(d.x, a)));
		}
	}
	return d.y - d.x;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float t = clamp(fortschritt, 0.0, 1.0);
	float r = length(p);
	float n = 0.7 * rauschen(p * 9.0) + 0.3 * rauschen(p * 41.0);
	vec3 schwarz = vec3(0.037, 0.006, 0.009);
	vec3 feuer = vec3(1.0, 0.105, 0.008);
	vec3 kern = vec3(2.35, 0.84, 0.19);
	float a = 0.0;
	vec3 licht = schwarz;
	if (form == 0) {
		// In -Z: zwei Schrammen begrenzen die ganze Bahn ab dem ersten Bild.
		float weg = 1.0 - UV.y;
		float x = abs(p.x);
		float bahn = x - 0.848 + 0.063 * (n - 0.5);
		float rand = linie(bahn, 0.092);
		float strom = rauschen(vec2(p.x * 17.0, weg * 5.0 - 5.7 * t));
		float spur = smoothstep(0.37, 0.88, strom) * (0.25 + 0.75 * x);
		float pfeil = weg + x * 0.085;
		float spitze = linie(pfeil - 0.986, 0.019) + linie(pfeil - 0.929, 0.011);
		float abstand = pfeil - mix(0.085, 0.987, t);
		float front = linie(abstand, 0.042);
		float voll = 1.0 - smoothstep(t - 0.09, t + 0.01, weg);
		float zug = linie(fract(3.0 * pfeil - t * 1.4) - 0.55, 0.14);
		// Ein schmaler Kohlesaum trennt die Glut vom hellen Rundumschlag.
		// Nur über einer Bodenwelle verdichtet sich auch die offene Mitte.
		float saum = max(1.0 - smoothstep(0.118, 0.19, abs(bahn)),
				1.0 - smoothstep(0.053, 0.074, abs(abstand)));
		float faser = spur * (0.19 + voll) + zug * 0.24;
		vec3 rot = vec3(1.65, 0.019, 0.014);
		licht = (schwarz + rot * faser) * (1.0 - 0.92 * saum);
		licht += rot * (rand * (0.68 + 0.64 * voll) + spitze * 0.78 + front);
		licht += kern * (spitze * t + rand * pow(t, 3.0) * 0.21);
		// Der helle Grat läuft in der roten Spitze, der Rand bleibt dunkel.
		licht += vec3(2.2, 1.05, 0.49) * linie(abstand, 0.022);
		a = max(0.37 + 0.78 * (faser + spitze), max(saum, kontrast * (0.79 + 0.12 * n)));
		a *= smoothstep(0.0, 0.03, weg) * (1.0 - smoothstep(0.96, 1.0, x));
	} else if (form == 5 || form == 6) {
		// Eine schmale Verwerfung öffnet sich. Die violette Naht folgt dem Ritualkreis.
		bool ritual = form == 6;
		vec2 q = p;
		q.x += q.y * (ritual ? 0.39 : -0.44);
		float y = abs(q.y);
		float oeffnung = smoothstep(0.0, 0.86, t);
		float spalt = abs(q.x + (n - 0.5) * 0.27) - (0.032 + 0.27 * oeffnung) * (1.0 - y * y);
		float ende = 1.0 - smoothstep(0.14 + 0.8 * oeffnung, 0.22 + 0.8 * oeffnung, y);
		float saum = linie(spalt, 0.082) * ende;
		float schlund = (1.0 - smoothstep(-0.02, 0.02, spalt)) * ende;
		float blitze = linie(spalten(q, 3.1, n), 0.087) * smoothstep(0.05, 0.44, spalt) * (1.0 - r) * t;
		vec3 farbe = ritual ? vec3(0.59, 0.24, 1.55) : vec3(1.72, 0.078, 0.011);
		float sog = linie(spalt - (1.0 - t) * 0.51, 0.057) * ende;
		licht = schwarz * 0.35 + farbe * (saum + blitze + 0.37 * sog + 0.72 * schlund * t * n)
				+ kern * pow(t, 6.0) * (saum + schlund);
		a = (schlund + saum + 0.46 * sog + blitze + 0.4 * linie(spalt, 0.33) * ende)
				* (1.0 - smoothstep(0.79, 1.0, r));
	} else {
		bool stoss = form >= 3;
		bool glut = form == 2 || form == 4;
		bool brand = form == 7;
		float fort = stoss ? 1.0 : t;
		float unruhe = r + (n - 0.5) * 0.089;
		float druck = min(1.0, 1.0 - pow(1.0 - min(1.0, t * 2.18), 2.2));
		float radius = stoss ? druck : t;
		float rand = linie(r - 0.976, 0.021);
		float linien = spalten(p, glut ? 3.9 : 2.85, n);
		float bruch = linie(linien, (glut ? 0.098 : 0.072) + fort * 0.043);
		float innere = linie(linien, 0.041);
		float front = linie(unruhe - radius, stoss ? 0.14 : 0.047);
		float voll = 1.0 - smoothstep(fort - 0.04, fort + 0.085, unruhe);
		float hitze = rauschen(p * 6.0 + vec2(0.5, 2.7) * t);
		float spannung = pow(fort, 3.0);
		float auf = stoss ? 1.0 - smoothstep(0.29, 0.48, t) : 1.0;
		float aus = stoss ? 1.0 - smoothstep(0.18, 1.0, t) : 1.0;
		float heiss = voll * (0.54 + 0.54 * spannung) * (0.51 + 0.68 * n);
		vec3 glanz = glut ? vec3(1.75, 0.091, 0.009) : vec3(1.14, 0.39, 0.046);
		float glimmen = (bruch * heiss + rand * auf * (0.65 + spannung * 0.57));
		float welle = front * auf;
		float adern = (0.27 + 0.73 * heiss) * linie(linien, 0.18);
		licht = schwarz + glanz * glimmen + kern * (innere * heiss * 0.63 + welle * 0.89);
		licht += glanz * heiss * pow(hitze, 3.0) * (glut ? 0.95 : 0.25);
		licht += glanz * 0.13 * voll * spannung;
		a = (0.22 + 0.15 * voll + adern + rand * auf + welle * 0.77) * aus;
		if (brand) {
			float malsaum = linie(unruhe - 0.74 * druck, 0.081);
			licht = schwarz + (glanz * bruch + kern * (malsaum + hitze * 0.45)) * aus;
			a = (bruch + malsaum + 0.67) * (1.0 - smoothstep(0.31, 0.92, unruhe)) * aus;
		}
		a *= 1.0 - smoothstep(0.986, 1.0, r);
	}
	ALBEDO = licht;
	ALPHA = clamp(a, 0.0, 0.97);
}
