shader_type canvas_item;
render_mode unshaded;
// Vorrat in einer geschmiedeten Klinge. Das innere Ende sitzt an der
// Fähigkeitenleiste, die Spitze zeigt nach außen. Der Füllstand gilt sofort,
// Verlust und Gewinn laufen als Akzent nach.
#include "res://spiel/hud/schmiede.gdshaderinc"

uniform vec2 groesse = vec2(290.0, 46.0);
// 0 Leben: glatte Flüssigkeit. 1 Glut: Kohlen in Kammern. 2 Ritual: ruhiges Runenlicht.
uniform int art = 0;
// 1: Spitze links, -1: Spitze rechts, 0: ohne Spitze, Füllung von links.
uniform int spitze = 1;
uniform float anteil = 1.0;
uniform float spur = 1.0;
uniform float gewinn_ab = 1.0;
uniform float gewinn = 0.0;
uniform float blitz = 0.0;
uniform float gefahr = 0.0;
uniform float kammern = 10.0;
uniform float marke = 0.0;
uniform float fehlt = 0.0;
uniform float ruht = 0.0;
uniform float uhr = 0.0;

// Halbe Höhe der Klinge an der Stelle x, gemessen vom inneren Ende.
float form(vec2 p, float breite, float hoch) {
	float t = 30.0;
	float schulter = clamp((p.x - (breite - t)) / t, 0.0, 1.0);
	float h = hoch * (1.0 - schulter * schulter * 0.55 - schulter * 0.45);
	float neigung = (0.45 + 1.1 * schulter) * hoch / t * smoothstep(0.0, 0.3, schulter);
	float dy = (abs(p.y) - h) / sqrt(1.0 + neigung * neigung);
	return max(dy, max(-p.x, p.x - breite));
}

vec3 blut(vec2 p, float hoch, float x) {
	float y = p.y / hoch;
	float strom = wolke(vec2(p.x * 0.035 - uhr * 0.12, p.y * 0.07 + uhr * 0.05));
	vec3 farbe = mix(vec3(0.78, 0.045, 0.04), vec3(0.3, 0.008, 0.018), smoothstep(-0.5, 0.95, y));
	farbe = mix(farbe, vec3(0.97, 0.15, 0.09), smoothstep(0.52, 0.85, strom) * 0.42);
	farbe += vec3(0.95, 0.42, 0.34) * 0.42 * exp(-pow((y + 0.6) / 0.17, 2.0));
	return farbe;
}

vec3 kohle(vec2 p, float hoch, float zelle) {
	float y = p.y / hoch;
	float strom = wolke(vec2(p.x * 0.045 + zelle * 1.7, p.y * 0.07 - uhr * 0.1));
	vec3 farbe = mix(vec3(0.5, 0.09, 0.008), vec3(0.96, 0.36, 0.03), smoothstep(-0.95, 0.75, y) * 0.75 + 0.25 * strom);
	farbe = mix(farbe, vec3(1.0, 0.66, 0.16), smoothstep(0.54, 0.8, strom) * 0.55);
	farbe += vec3(1.0, 0.6, 0.24) * 0.3 * exp(-pow((y + 0.6) / 0.17, 2.0));
	return farbe;
}

vec3 rune(vec2 p, float hoch) {
	float y = p.y / hoch;
	float strom = wolke(vec2(p.x * 0.04 - uhr * 0.35, p.y * 0.08));
	vec3 farbe = mix(vec3(0.46, 0.24, 0.88), vec3(0.2, 0.07, 0.46), smoothstep(-0.6, 0.95, y));
	farbe = mix(farbe, vec3(0.72, 0.5, 1.0), smoothstep(0.48, 0.85, strom) * 0.5);
	farbe += vec3(0.75, 0.6, 1.0) * 0.35 * exp(-pow((y + 0.6) / 0.18, 2.0));
	return mix(farbe, vec3(dot(farbe, vec3(0.4))) * vec3(0.86, 0.8, 1.0), ruht * 0.7);
}

void fragment() {
	float rahmen = art == 2 ? 4.0 : 5.0;
	vec2 p = vec2(UV.x * groesse.x, (UV.y - 0.5) * groesse.y);
	if (spitze == 1) {
		p.x = groesse.x - p.x;
	}
	p.x -= 4.0;
	float breite = groesse.x - 8.0;
	float hoch = groesse.y * 0.5 - 6.0;
	float w = max(fwidth(p.x), 0.001) * 0.75;
	float d = spitze == 0 ? kasten(vec2(p.x - breite * 0.5, p.y), vec2(breite * 0.5, hoch), 6.0) : form(p, breite, hoch);
	vec2 n = normalize(vec2(dFdx(d), dFdy(d)) + 1e-5);
	vec4 bild = vec4(0.0, 0.0, 0.0, 0.55 * (1.0 - smoothstep(-1.0, 5.0, d)));

	// Glutschein und Gefahr leuchten aus der Fassung heraus.
	float schein = exp(-max(d, 0.0) / 3.2);
	bild = ueber(bild, vec3(0.95, 0.07, 0.03), schein * gefahr * 0.75 * step(0.0, d));

	float innen = d + rahmen;
	float x = clamp((p.x - rahmen) / (breite - rahmen * (spitze == 0 ? 2.0 : 2.9)), -0.01, 1.01);
	// Verbrauchtes glimmt schraffiert nach, dunkler als der Vorrat. Bei der Glut
	// laufen die Striche gegen die der fehlenden Kosten.
	float asche_strich = smoothstep(0.35, 0.55, abs(fract((p.x + (art == 1 ? -p.y : p.y)) / 9.0) - 0.5) * 2.0);
	vec3 leer = mix(vec3(0.03, 0.018, 0.02), vec3(0.085, 0.062, 0.06), wolke(p * 0.12));
	leer *= 1.0 - 0.45 * smoothstep(0.2, -1.0, p.y / hoch);
	vec3 inhalt = leer;
	float weich = max(fwidth(x), 1e-5) * 0.75;
	float zelle = floor(x * kammern);

	if (art == 0) {
		vec3 asche = mix(vec3(0.42, 0.21, 0.18), vec3(0.3, 0.14, 0.125), wolke(p * 0.1));
		asche *= 1.0 - 0.6 * asche_strich;
		asche = mix(asche, vec3(1.0, 0.94, 0.86), blitz);
		inhalt = mix(inhalt, asche, 1.0 - smoothstep(spur - weich, spur + weich, x));
		vec3 rot = blut(p, hoch, x);
		rot = mix(rot, rot * 1.25 + vec3(0.18, 0.0, 0.0), gefahr);
		inhalt = mix(inhalt, rot, 1.0 - smoothstep(anteil - weich, anteil + weich, x));
		inhalt = mix(inhalt, vec3(1.0, 0.83, 0.58), step(gewinn_ab, x) * step(x, anteil) * gewinn * 0.8);
	} else if (art == 1) {
		float risse = 1.0 - smoothstep(0.0, 0.1, abs(wolke(p * 0.15 + zelle) - 0.5));
		inhalt += vec3(0.07, 0.035, 0.025) * risse;
		vec3 kalt = mix(vec3(0.46, 0.27, 0.17), vec3(0.34, 0.2, 0.14), wolke(p * 0.14));
		kalt *= 1.0 - 0.6 * asche_strich;
		inhalt = mix(inhalt, kalt, 1.0 - smoothstep(spur - weich, spur + weich, x));
		vec3 heiss = kohle(p, hoch, zelle);
		inhalt = mix(inhalt, heiss, 1.0 - smoothstep(anteil - weich, anteil + weich, x));
		inhalt = mix(inhalt, vec3(1.0, 0.93, 0.68), step(gewinn_ab, x) * step(x, anteil) * gewinn * 0.75);
		// Der Teil, der bis zu den Kosten fehlt, ist rot schraffiert.
		float luecke = step(anteil, x) * step(x, marke) * fehlt;
		float schraffur = smoothstep(0.35, 0.5, abs(fract((p.x + p.y) / 9.0) - 0.5) * 2.0);
		inhalt = mix(inhalt, mix(vec3(0.3, 0.015, 0.015), vec3(1.0, 0.24, 0.15), schraffur), luecke * 0.92);
		float steg = abs(fract(x * kammern + 0.5) - 0.5) / kammern * (breite - rahmen * 2.9);
		float am_rand = step(0.02, x) * step(x, 0.985);
		inhalt = mix(inhalt, vec3(0.045, 0.036, 0.036), (1.0 - smoothstep(0.9, 1.9, steg)) * am_rand);
	} else {
		inhalt += vec3(0.05, 0.035, 0.09);
		inhalt = mix(inhalt, rune(p, hoch), 1.0 - smoothstep(anteil - weich, anteil + weich, x));
		float schraffur = smoothstep(0.5, 0.6, abs(fract((p.x - p.y) / 14.0) - 0.5) * 2.0);
		inhalt *= 1.0 - 0.45 * schraffur * ruht;
	}
	// Helle Kante genau am Füllstand.
	float kante = exp(-abs(x - anteil) * breite / 1.5) * step(0.004, anteil) * step(anteil, 0.997);
	inhalt += (art == 0 ? vec3(1.0, 0.5, 0.36) : (art == 1 ? vec3(1.0, 0.8, 0.42) : vec3(0.85, 0.76, 1.0))) * kante * 0.95;
	inhalt *= 0.55 + 0.45 * smoothstep(0.0, 5.0, -innen);
	bild = ueber(bild, inhalt, voll(innen, w) * 0.97);

	vec3 fassung = eisen(p, n, clamp(-d / rahmen, 0.0, 1.0));
	bild = ueber(bild, fassung, voll(d, w) * (1.0 - voll(innen, w)));
	bild = ueber(bild, vec3(0.01, 0.006, 0.006), voll(abs(d) - 0.5, w) * 0.95);
	bild = ueber(bild, BRONZE * (0.8 + 0.5 * max(dot(n, vec2(-0.42, -0.9)), 0.0)), voll(abs(innen + 0.2) - 0.55, w) * 0.85);

	// Viertelmarken als Nieten auf der Fassung.
	if (spitze != 0) {
		for (int i = 1; i < 4; i++) {
			vec2 ort = vec2(rahmen + (breite - rahmen * 2.9) * float(i) * 0.25, -hoch + 2.0);
			float niete = raute(p - ort, vec2(4.4, 3.4));
			bild = ueber(bild, vec3(0.01), voll(niete - 1.0, w));
			bild = ueber(bild, mix(BRONZE * 0.6, GOLD, smoothstep(2.0, -3.0, p.y - ort.y)), voll(niete, w));
		}
	}
	// Am unteren Rand: Kosten des Stoßes oder die Schwelle der Lebensgefahr.
	if (marke > 0.0) {
		vec2 q = p - vec2(rahmen + (breite - rahmen * 2.9) * marke, hoch - 6.0);
		float dreieck = max(abs(q.x) * 0.83 - q.y * 0.55 - 0.4, q.y - 7.0);
		bild = ueber(bild, vec3(0.01), voll(dreieck - 1.3, w));
		bild = ueber(bild, mix(GOLD, vec3(1.0, 0.25, 0.16), art == 0 ? 1.0 : fehlt), voll(dreieck, w));
	}
	COLOR *= bild;
}
