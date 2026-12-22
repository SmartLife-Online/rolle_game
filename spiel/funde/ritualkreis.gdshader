shader_type spatial;
render_mode unshaded, blend_premul_alpha, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://kampf_probe/feuer.gdshaderinc"

// Der Kreis des Rückkehr-Rituals auf dem Boden. r = 1 ist genau der Radius,
// der zählt. Der umlaufende Bogen innen am Rand ist der Fortschritt.
uniform float auf = 1.0; // 0 bis 1: brennt sich in den Stein
uniform float anteil = 0.0; // gehaltene Zeit
uniform float kraft = 0.0; // 1: der Held hält den Kreis
uniform float uhr = 0.0; // läuft beim Halten schneller
uniform float welle = 9.0; // Radius der Welle beim Fortsetzen
uniform float bruch = 0.0; // 0 bis 1: zerfällt nach dem Tod
uniform float blitz = 0.0; // Abschluss
uniform float feld = 1.1; // halbe Kante der Fläche in Radien
uniform vec3 licht_farbe : source_color = vec3(0.56, 0.26, 1.0);
uniform vec3 hell_farbe : source_color = vec3(0.9, 0.78, 1.0);
uniform sampler2D boden : hint_screen_texture, filter_linear_mipmap, repeat_disable;

float zufall(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

float strecke(vec2 p, vec2 a, vec2 b) {
	vec2 q = b - a;
	return length(p - a - q * clamp(dot(p - a, q) / dot(q, q), 0.0, 1.0));
}

// Linie der Breite b mit weichem Rand und Schein
float linie(float d, float b, float px) {
	d = abs(d);
	return smoothstep(b + px, b - px, d) + 0.2 * exp(-d / (b * 2.6));
}

// Ein Zeichen aus einem Stamm und drei Strichen, Feld -1 bis 1
float rune(vec2 p, float nr) {
	float d = strecke(p, vec2(0.0, -0.85), vec2(0.0, 0.85));
	for (int i = 0; i < 3; i++) {
		float n = nr * 7.0 + float(i) * 3.0;
		float seite = zufall(n) > 0.5 ? 1.0 : -1.0;
		float hoch = floor(zufall(n + 1.0) * 4.0) * 0.5 - 0.75;
		float ende = hoch + (floor(zufall(n + 2.0) * 3.0) - 1.0) * 0.55;
		d = min(d, strecke(p, vec2(0.0, hoch), vec2(seite * 0.62, clamp(ende, -0.85, 0.85))));
	}
	if (zufall(nr * 3.3) > 0.6) d = min(d, abs(length(p - vec2(0.0, 0.2)) - 0.36));
	return d;
}

void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * feld;
	float n = rauschen(p * 7.0) * 0.6 + rauschen(p * 19.0) * 0.4;
	if (bruch > 0.0) {
		// Schollen rutschen auseinander und verlöschen.
		vec2 scholle = floor(p * 4.0 + n * 0.8);
		p += (vec2(zufall(scholle.x + scholle.y * 9.0), zufall(scholle.y + scholle.x * 5.0)) - 0.5) * bruch * 0.22;
	}
	float r = length(p);
	float px = fwidth(r) * 0.75;
	float w = atan(p.x, -p.y); // 0 oben, im Uhrzeigersinn
	float um = fract(w / TAU);
	float wach = smoothstep(r * 0.72, r * 0.72 + 0.22, auf + (n - 0.5) * 0.14);
	// Die Linien sind in rauen Stein gegraben und brennen ungleichmäßig.
	float stein = 0.34 + 0.95 * smoothstep(0.2, 0.75, n) * (0.8 + 0.2 * rauschen(p * 48.0));
	float halt = mix(0.42, 1.0, kraft);
	vec3 farbe = mix(mix(licht_farbe, vec3(0.5, 0.47, 0.6), 0.72), licht_farbe, kraft);
	vec3 hell = mix(vec3(0.74, 0.7, 0.86), hell_farbe, kraft);
	vec3 licht = vec3(0.0);

	// Rand: steht vom ersten Bild an voll da
	float rand = 1.5 * linie(r - 0.986, 0.0085, px) + 0.55 * linie(r - 0.893, 0.0035, px);
	licht += hell * rand * (1.05 + 0.25 * sin(uhr * 2.0) * kraft + 0.35 * (1.0 - kraft) * (0.5 + 0.5 * sin(TIME * 5.0)));

	// Fortschritt zwischen den beiden Randlinien
	float bahn = smoothstep(0.9 - px, 0.9 + px, r) * smoothstep(0.976 + px, 0.976 - px, r);
	float voll = smoothstep(anteil + 0.0012, anteil - 0.0012, um) * step(0.0005, anteil);
	float strom = rauschen(vec2(um * 60.0 - uhr * 5.0, r * 24.0));
	float luecke = mix(smoothstep(0.42, 0.5, abs(fract(um * 48.0) - 0.5) + 0.12), 0.0, kraft);
	licht += mix(farbe * 1.15, hell, 0.12 + 0.6 * strom * strom) * bahn * voll * (0.95 + 0.6 * strom * kraft) * (1.0 - luecke) * mix(0.72, 1.0, kraft);
	float teil = abs(fract(um * 12.0 + 0.5) - 0.5) / 12.0 * TAU * r;
	licht += hell * bahn * smoothstep(0.006 + px, 0.006 - px, teil) * (1.0 - voll) * 0.55;
	float kopf = abs(fract(um - anteil + 0.5) - 0.5) * TAU * r;
	licht += vec3(1.0) * exp(-kopf * 42.0) * bahn * 1.9 * step(0.002, anteil) * step(anteil, 0.999) * 0.8;

	vec3 fest = licht;
	licht = vec3(0.0);
	vec3 runen = vec3(0.0);

	// Runen: jede erwacht, wenn der Fortschritt sie erreicht
	float feldnr = um * 24.0;
	float nr = floor(feldnr);
	vec2 zelle = vec2((fract(feldnr) - 0.5) * TAU * r / 24.0 / 0.058, (0.808 - r) / 0.058);
	if (abs(zelle.y) < 1.35) {
		float d = rune(-zelle, nr + 3.0) * 0.058;
		float wachrune = smoothstep(0.0, 1.0, anteil * 24.0 - nr);
		float puls = 0.75 + 0.25 * sin(uhr * 3.0 + nr * 1.7);
		runen = mix(farbe * 0.5, hell * 0.95 * puls, wachrune) * linie(d, 0.0062, px) * wach * mix(0.8, 1.0, kraft);
	}
	licht += farbe * linie(r - 0.722, 0.0045, px) * wach * 0.62;

	// Siebenstern aus Energielinien, der Strom läuft zur Mitte
	float stern = 1e3;
	float lauf = 0.0;
	for (int i = 0; i < 7; i++) {
		float a = TAU * float(i) / 7.0;
		float b = TAU * float(i + 3) / 7.0;
		vec2 von = vec2(sin(a), -cos(a)) * 0.72;
		vec2 bis = vec2(sin(b), -cos(b)) * 0.72;
		float d = strecke(p, von, bis);
		if (d < stern) {
			stern = d;
			lauf = dot(p - von, normalize(bis - von));
		}
		vec2 knoten = p - von;
		licht += hell * linie(length(knoten) - 0.034, 0.005, px) * wach * halt * 0.6;
	}
	float puls = pow(0.5 + 0.5 * sin(lauf * 11.0 - uhr * 5.5), 6.0);
	licht += farbe * linie(stern, 0.0046, px) * wach * halt * (0.36 + 1.3 * puls * kraft * (0.4 + 0.6 * anteil));

	// Krone des Throns in der Mitte
	float krone = min(strecke(p, vec2(-0.12, 0.075), vec2(0.12, 0.075)), min(strecke(p, vec2(-0.12, 0.075), vec2(-0.15, -0.07)), strecke(p, vec2(0.12, 0.075), vec2(0.15, -0.07))));
	krone = min(krone, min(strecke(vec2(abs(p.x), p.y), vec2(0.15, -0.07), vec2(0.065, 0.01)), strecke(vec2(abs(p.x), p.y), vec2(0.065, 0.01), vec2(0.0, -0.11))));
	licht += hell * linie(krone, 0.007, px) * wach * halt * (0.5 + 0.6 * anteil);
	licht += farbe * linie(r - 0.215, 0.0055, px) * wach * halt;

	// Verlassen: Volle Spitzen wandern vom Rand zur Krone. Die Angriffe der
	// Dämonen tragen offene Winkel.
	float ecke = abs(fract(um * 8.0) - 0.5) / 8.0 * TAU * r;
	float hinten = fract(r * 7.0 + TIME * 1.3) / 7.0 - 0.015;
	float pfeil = max((ecke - hinten * 0.34) * 0.95, hinten - 0.105);
	fest += vec3(0.95, 0.9, 1.0) * smoothstep(px, -px, pfeil) * smoothstep(0.36, 0.46, r) * smoothstep(0.7, 0.63, r) * (1.0 - kraft) * wach * 0.8;

	fest += hell * exp(-abs(r - welle) * 26.0) * smoothstep(0.96, 0.88, r) * 0.9;
	// Der Stein ist innen eingebrannt, damit Linien auf hellem Boden stehen.
	float kerbe = wach * 0.34 * smoothstep(0.03, 0.012, min(abs(stern), abs(krone)));
	float grund = (0.24 + kerbe + 0.3 * smoothstep(0.7, 0.76, r)) * smoothstep(0.996 + px, 0.99 - px, r) * (0.8 + 0.4 * n);
	licht += farbe * (0.012 + 0.035 * anteil * kraft) * (0.5 + n) * smoothstep(1.0, 0.98, r);
	float da = 1.0 - smoothstep(0.35, 1.0, bruch + 0.3 * (n - 0.5) * step(0.001, bruch));
	// Der Schein des Abschlusses liegt glatt über dem Stein.
	vec3 schein = mix(farbe, hell, 0.3) * blitz * (0.7 * exp(-r * 2.6) + 0.18) * smoothstep(1.02, 0.97, r);
	// Fugen und Brüche des Bodens unterbrechen die eingegrabenen Linien, die
	// Haltegrenze und der Fortschritt laufen durch. Runen bleiben ganz lesbar.
	const vec3 GRAU = vec3(0.3, 0.5, 0.2);
	float hier = dot(texture(boden, SCREEN_UV).rgb, GRAU);
	float umher = dot(textureLod(boden, SCREEN_UV, 4.0).rgb, GRAU);
	float fuge = smoothstep(0.35, 0.95, hier / max(umher, 0.0005));
	licht = licht * mix(0.12, 1.15, fuge) + runen * mix(0.78, 1.1, fuge);
	ALBEDO = (min((fest + licht) * stein, vec3(2.4)) + schein) * da;
	ALPHA = clamp(grund * mix(0.75, 1.0, wach), 0.0, 0.62) * da;
}
