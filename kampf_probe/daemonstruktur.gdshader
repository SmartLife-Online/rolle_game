shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "res://kampf_probe/feuer.gdshaderinc"

// 0 Sprung, 1 Basalt, 2 Glut, 3/4 Druckwellen, 5/6 Eintritt, 7 Brand an Deckung, 8 Asche.
uniform int form;
uniform bool schliessen = false;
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

// Der laufende Saum trifft die im Ausholen sichtbaren Bruchkanten.
// Die Platten bleiben in beiden Phasen im selben Koordinatensystem.
vec4 boden(vec2 p, float t, float n, bool glut, bool stoss) {
	float r = length(p);
	float tanz = rauschen(p * 18.0 + 1.5);
	vec2 versatz = vec2(n, tanz) - 0.5;
	vec2 q = p + versatz * 0.088;
	// Tiefe radiale Brüche neben den kurzen Haarrissen zwischen den Schollen.
	float polar = atan(q.y, q.x + 0.00001);
	float winkel = polar * (glut ? 6.0 : 4.0) + (glut ? 2.4 : 0.37) * r;
	float ast = abs(sin(winkel + 0.59 * sin(3.0 * polar + r) + 1.6 * versatz.x));
	float haupt = ast * max(0.21, r) * (glut ? 0.94 : 1.5);
	float korn = spalten(q, glut ? 4.4 : 2.85, n);
	float linien = min(korn * (1.3 + versatz.x), haupt);
	float flanke = linie(linien, 0.21);
	float ader = linie(linien, 0.064 + 0.066 * tanz);
	float kern = linie(linien, 0.022 + 0.033 * n);
	float rand = linie(r - 0.974, 0.019);
	float ausbreitung = stoss ? 1.0 - pow(max(0.0, 1.0 - 2.18 * t), 2.2) : t;
	float distanz = r + versatz.x * (stoss ? 0.23 : 0.065) - ausbreitung;
	float durch = 1.0 - smoothstep(-0.02, 0.045, distanz);
	float druck = stoss ? 1.0 - smoothstep(0.23, 0.50, t) : 1.0;
	float front = linie(distanz, stoss ? 0.092 : 0.038) * druck;
	float randlicht = rand * druck;
	// Nur beim Ausholen ist der Rand ein geschlossener Gefahrenkreis.
	// Beim Aufprall wandern einzelne Glutnester mit der Stoßfront.
	if (stoss) {
		randlicht *= 1.0 - smoothstep(0.0, 0.055, t);
		float kontakt = 1.0 - smoothstep(0.015, 0.145, t);
		float splitter = smoothstep(0.36, 0.75, tanz) * (0.32 + 0.68 * flanke);
		front *= mix(0.038 + (glut ? 0.78 : 0.46) * splitter, 0.92, kontakt);
	}
	float ladezeit = stoss ? 1.0 : t;
	float hitze = rauschen(q * 7.0 - vec2(0.5, 2.7) * t);
	float spannung = pow(ladezeit, 3.0);
	float geladen = stoss ? 1.0 : durch;
	float energie = geladen * (0.54 + 0.48 * spannung) * (0.40 + 0.98 * n);
	float kuehlen = stoss ? 1.0 - smoothstep(0.16, 0.81, t + (1.0 - n) * 0.19) : 1.0;
	float aus = stoss ? 1.0 - smoothstep(0.43, 0.98, t) : 1.0;
	// Die dunkle Bruchkante und ihr schmaler Lichtsaum lassen den Stein aufstehen.
	float lippe = linie(linien - 0.143, 0.055) * (0.26 + 0.74 * tanz);
	vec3 kohle = vec3(0.024, 0.011, 0.016) * (1.0 - 0.82 * flanke);
	vec3 brand = glut ? vec3(1.82, 0.065, 0.003) : vec3(1.16, 0.36, 0.034);
	vec3 heiss = glut ? vec3(3.1, 0.86, 0.068) : vec3(2.16, 1.12, 0.39);
	float dampf = glut ? (0.065 + 0.85 * pow(hitze, 3.0)) : 0.054 * hitze;
	float glutbett = energie * (0.66 * ader + 0.24 * lippe + dampf);
	float welle = front * (0.72 + n * 0.60);
	float bruch = energie * kern * (0.39 + 0.78 * spannung);
	vec3 farbe = kohle + brand * (glutbett * kuehlen + randlicht * (0.71 + 0.53 * spannung));
	farbe += heiss * (bruch * kuehlen * kuehlen + welle * (0.69 + 0.27 * spannung));
	if (stoss) {
		// Die Druckfront hellt kurz die getroffenen Kanten auf, danach kühlt der Boden von innen aus.
		farbe += brand * flanke * welle + heiss * ader * welle;
		farbe += brand * (1.0 - durch) * energie * 0.23;
	}
	float a = 0.19 + geladen * 0.19 + flanke * (0.34 + 0.53 * geladen);
	a += lippe * geladen * 0.52 + randlicht + front + (glut ? dampf * geladen : 0.0);
	float abtrag = stoss ? smoothstep(0.0, 0.37, 1.15 - t + versatz.x * 0.53 - durch * 0.19) : 1.0;
	a *= (1.0 - smoothstep(0.988, 1.0, r)) * aus * abtrag;
	return vec4(farbe, a);
}

// Verwerfung im Boden. Die beiden Ränder bleiben beim Erscheinen einmal
// am selben Ort zurück und fallen anschließend von den Enden her zu.
vec4 spalt(vec2 p, float t, float n, bool ritual) {
	float offen = schliessen ? 1.0 - smoothstep(0.0, 0.89, t) : smoothstep(0.0, 1.0, t);
	vec2 q = p;
	q.x += q.y * (ritual ? 0.39 : -0.44);
	float y = abs(q.y);
	float ader = n - 0.5;
	float mitte = q.x + ader * 0.33 + 0.058 * sin(11.0 * q.y);
	float breite = (0.036 + (ritual ? 0.29 : 0.36) * offen) * (1.0 - y * y);
	float rand = abs(mitte) - breite;
	float ende = 1.0 - smoothstep(0.09 + 0.76 * offen, 0.34 + 0.62 * offen, y);
	float r = length(p);
	float folie = linie(rand, 0.092) * ende;
	float innen = (1.0 - smoothstep(-0.027, 0.021, rand)) * ende;
	float ast = linie(spalten(q, 3.4, n), 0.091) * (1.0 - smoothstep(0.0, 0.45, rand)) * offen;
	float zeit = schliessen ? 1.0 + t * 0.74 : t;
	float strom = rauschen(vec2(mitte * 13.0 - 4.1 * zeit, q.y * 5.5 + 2.4 * zeit));
	float falte = linie(rand + 0.14 - strom * 0.084, 0.048) * innen;
	float sog = linie(rand - 0.39 * (1.0 - offen), 0.036) * ende;
	vec3 farbe = ritual ? vec3(0.68, 0.19, 1.68) : vec3(2.07, 0.088, 0.003);
	vec3 grat = ritual ? vec3(1.67, 1.04, 2.35) : vec3(2.58, 0.93, 0.095);
	float auf = schliessen ? 1.0 - smoothstep(0.0, 0.46, t) : smoothstep(0.79, 1.0, t);
	float tief = smoothstep(0.02, 0.37, -rand);
	vec3 licht = vec3(0.017, 0.002, 0.013) + farbe * (folie + 0.49 * ast + 0.34 * sog);
	licht += farbe * innen * ((1.0 - tief) * (0.18 + 0.56 * strom) + 0.64 * falte);
	licht += grat * (linie(rand, 0.029) * ende * (0.55 + auf) + innen * auf * strom * 0.58);
	float a = innen + folie + sog * 0.39 + ast + 0.48 * linie(rand, 0.41) * ende;
	a *= (1.0 - smoothstep(0.79, 1.0, r)) * (schliessen ? 1.0 - smoothstep(0.21, 0.96, t) : 1.0);
	return vec4(licht, a);
}

vec4 asche(vec2 p, float t, float n) {
	float d = length(p * vec2(0.95, 1.17)) + (n - 0.5) * 0.39;
	float korn = rauschen(p * 33.0);
	float feuerrand = linie(d - 0.68 * smoothstep(0.0, 0.51, t), 0.126);
	float nest = linie(n + 0.41 * korn - 0.78, 0.046);
	float glut = (feuerrand * (0.26 + nest) + 0.68 * nest) * (1.0 - smoothstep(0.12, 0.64, t));
	float a = (1.0 - smoothstep(0.19, 0.91, d)) * smoothstep(0.0, 0.11, t);
	vec3 licht = vec3(0.018, 0.007, 0.009) + vec3(1.72, 0.21, 0.013) * glut;
	return vec4(licht, a * (1.0 - smoothstep(0.39, 0.98, t)));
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
		vec4 naht = spalt(p, t, n, form == 6);
		licht = naht.rgb;
		a = naht.a;
	} else if (form == 7) {
		float unruhe = r + (n - 0.5) * 0.089;
		float druck = min(1.0, 1.0 - pow(1.0 - min(1.0, t * 2.18), 2.2));
		float bruch = linie(spalten(p, 2.85, n), 0.115);
		float hitze = rauschen(p * 6.0 + vec2(0.5, 2.7) * t);
		float aus = 1.0 - smoothstep(0.18, 1.0, t);
		float malsaum = linie(unruhe - 0.74 * druck, 0.081);
		licht = schwarz + (vec3(1.14, 0.39, 0.046) * bruch + kern * (malsaum + hitze * 0.45)) * aus;
		a = (bruch + malsaum + 0.67) * (1.0 - smoothstep(0.31, 0.92, unruhe)) * aus;
	} else if (form == 8) {
		vec4 rest = asche(p, t, n);
		licht = rest.rgb;
		a = rest.a;
	} else {
		vec4 risse = boden(p, t, n, form == 2 || form == 4, form >= 3);
		licht = risse.rgb;
		a = risse.a;
	}
	ALBEDO = licht;
	ALPHA = clamp(a, 0.0, 0.97);
}
