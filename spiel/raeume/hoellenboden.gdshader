shader_type spatial;
// Der Boden eines Höllenraums: verschieden große, abgetretene Steinplatten.
// Jede Kachel teilt sich nach dem Seed des Raums mehrfach. Farbe und Kontrast
// bleiben ruhig und kühl, damit rote Warnflächen, Geschosse und Funde
// deutlich davor stehen.
#include "res://spiel/raeume/raumrauschen.gdshaderinc"

uniform sampler2D farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform sampler2D asche_farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform vec3 ton : source_color = vec3(0.30, 0.31, 0.335);
uniform vec3 asche : source_color = vec3(0.37, 0.37, 0.385);
// Halbe Innenmaße, Säulen (x, z), halbe Säulenbreite, Ausgänge je Seite.
uniform vec2 halb = vec2(12.0, 8.0);
uniform vec2 saeulen[8];
uniform int saeulen_zahl = 0;
uniform float saeule_halb = 0.7;
uniform float schale = 0.8; // Abstand der Feuerschalen von den Wänden
uniform vec4 ausgang = vec4(0.0); // hinten, vorn, links, rechts
uniform float saat = 0.0;
// 0 geteilte Kacheln, 1 Bahnen, 2 Ringe, 3 ungleiche Reihen mit Rosten
uniform int verband = 0;
uniform float kachel = 5.4;
uniform float drehung = 0.0;
uniform float bruch = 0.25;
uniform int zeichen = 0;
uniform float verascht = 0.0; // 1: Asche liegt in Verwehungen auf den Platten

varying vec3 ort;

void vertex() {
	ort = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float kasten(vec2 p, vec2 h) {
	vec2 d = abs(p) - h;
	return length(max(d, 0.0)) + min(max(d.x, d.y), 0.0);
}

float ritz(float d, float breite) {
	return 1.0 - smoothstep(breite * 0.45, breite, abs(d));
}

// Eingemeißeltes Zeichen um die Raummitte, je Raumart eines.
float gravur(vec2 p) {
	float r = length(p);
	if (r > 5.2) {
		return 0.0;
	}
	float w = atan(p.y, p.x);
	float g = ritz(r - 4.72, 0.05) + ritz(r - 4.5, 0.03);
	if (zeichen == 0) {
		// Kettenring
		float s = 6.2831853 / 22.0;
		float a = mod(w, s) - s * 0.5;
		vec2 q = vec2(a * r, r - 4.05);
		g += ritz(kasten(q, vec2(0.38, 0.07)) - 0.1, 0.045);
		g += ritz(r - 1.35, 0.045) + ritz(r - 1.1, 0.03);
	} else if (zeichen == 1) {
		// Zahnkranz der Schmiede
		float zahn = smoothstep(0.35, 0.5, abs(fract(w * 16.0 / 6.2831853) - 0.5) * 2.0);
		g += ritz(r - 3.75 - 0.42 * zahn, 0.05) + ritz(r - 2.1, 0.045);
		float s = 6.2831853 / 8.0;
		float a = mod(w + s * 0.5, s) - s * 0.5;
		g += ritz(a * r, 0.045) * step(2.1, r) * step(r, 3.75);
	} else if (zeichen == 2) {
		// Rippenstern der Gruft
		float s = 6.2831853 / 12.0;
		float a = abs(mod(w + s * 0.5, s) - s * 0.5);
		g += ritz(a * r - (4.4 - r) * 0.13, 0.045) * step(1.2, r) * step(r, 4.4);
		g += ritz(r - 1.2, 0.05);
	} else if (zeichen == 3) {
		// Gitterrost des Zwingers
		vec2 q = abs(fract(p / 1.12) - 0.5) * 1.12;
		g += (ritz(0.56 - q.x, 0.05) + ritz(0.56 - q.y, 0.05)) * step(r, 4.4);
	} else if (zeichen == 4) {
		// Gesprungenes Siegel
		float risse = abs(rauschen(vec2(w * 1.9 + 4.0, r * 0.75) + saat) - 0.5);
		g = (g + ritz(r - 2.9, 0.05)) * step(0.34, rauschen(p * 0.8 + saat));
		g += (1.0 - smoothstep(0.0, 0.02, risse)) * step(r, 4.4) * 0.8;
	} else {
		// Runenkreise
		float s = 6.2831853 / 18.0;
		float feld = floor(w / s);
		vec2 q = vec2((mod(w, s) - s * 0.5) * r, r - 3.9);
		float h = gitter(vec2(feld, saat));
		g += ritz(r - 3.45, 0.04);
		g += (ritz(q.x - (h - 0.5) * 0.2, 0.05) + ritz(q.y - q.x * (h * 3.0 - 1.5), 0.05)) * step(abs(q.y), 0.26) * step(abs(q.x), 0.3);
		g += ritz(max(abs(p.x) * 0.866 + p.y * 0.5, -p.y) - 1.55, 0.045);
	}
	return clamp(g, 0.0, 1.0);
}

void fragment() {
	vec2 p0 = ort.xz;
	float c = cos(drehung);
	float s = sin(drehung);
	// Handbehauene Kanten statt gerader Linien.
	vec2 zitter = 0.045 * (vec2(rauschen(p0 * 1.9 + saat), rauschen(p0 * 1.9 + 31.7 + saat)) - 0.5) * 2.0;
	if (verband == 3) { zitter *= 0.35; }
	vec2 p = mat2(vec2(c, s), vec2(-s, c)) * p0 + zitter;
	vec2 dx = dFdx(p0);
	vec2 dy = dFdy(p0);
	// Je Platte: Abstände zu ihren vier Kanten, Maße, Name und Achsen in der Welt.
	vec2 zu;
	vec2 ab;
	vec2 name;
	vec2 achse_u = vec2(c, -s);
	vec2 achse_v = vec2(s, c);
	float rost = 0.0;
	vec2 q = p + saat * 3.7;
	if (verband == 1) {
		// Lange Bahnen, jede Reihe versetzt.
		float reihe = floor(q.y / kachel);
		q.x += 40.0 * gitter(vec2(reihe, saat));
		float lang = kachel * 2.3;
		float k = floor(q.x / lang);
		float links = lang * (k + 0.55 * gitter(vec2(k, reihe) + saat));
		if (q.x < links) { k -= 1.0; links = lang * (k + 0.55 * gitter(vec2(k, reihe) + saat)); }
		float rechts = lang * (k + 1.0 + 0.55 * gitter(vec2(k + 1.0, reihe) + saat));
		name = vec2(k, reihe) + saat;
		zu = vec2(q.x - links, q.y - reihe * kachel);
		ab = vec2(rechts - q.x, (reihe + 1.0) * kachel - q.y);
	} else if (verband == 2) {
		// Ringe um die Raummitte.
		vec2 g = p0 + zitter;
		float r = length(g);
		float k = floor(r / kachel);
		name = vec2(k, 0.5) + saat;
		if (k < 1.0) {
			zu = vec2(kachel);
			ab = vec2(kachel, kachel - r);
			achse_v = g / max(r, 0.01);
			achse_u = vec2(-achse_v.y, achse_v.x);
		} else {
			float n = floor(6.2831853 * (k + 0.5) * kachel / 2.1 + 0.5);
			float w = fract(atan(g.y, g.x) / 6.2831853 + gitter(vec2(k, saat))) * n;
			float lang = 6.2831853 * r / n;
			name.y += floor(w) * 1.31;
			zu = vec2(fract(w) * lang, r - k * kachel);
			ab = vec2(lang, kachel) - zu;
			achse_v = g / r;
			achse_u = vec2(-achse_v.y, achse_v.x);
		}
	} else if (verband == 3) {
		// Reihen in zwei Höhen mit versetzten, ungleich langen Platten. Einige
		// davon sind eiserne Roste.
		float paar = floor(q.y / (2.0 * kachel));
		float unten = paar * 2.0 * kachel;
		float teilung = unten + 2.0 * kachel * mix(0.38, 0.62, gitter(vec2(paar, saat + 3.0)));
		float reihe = 2.0 * paar + step(teilung, q.y);
		// Jede zweite Reihe rückt um eine halbe Platte, damit keine Fuge durchläuft.
		float lang = kachel * 1.2;
		float versatz = lang * (0.5 * mod(reihe, 2.0) + 0.12 * gitter(vec2(reihe, saat)));
		q.x += versatz;
		float k = floor(q.x / lang);
		float links = lang * (k + 0.26 * gitter(vec2(k, reihe) + saat));
		if (q.x < links) { k -= 1.0; links = lang * (k + 0.26 * gitter(vec2(k, reihe) + saat)); }
		vec2 lo = vec2(links, q.y < teilung ? unten : teilung);
		vec2 hi = vec2(lang * (k + 1.0 + 0.26 * gitter(vec2(k + 1.0, reihe) + saat)), q.y < teilung ? teilung : unten + 2.0 * kachel);
		name = vec2(k, reihe) + saat;
		zu = q - lo;
		ab = hi - q;
		// Ein Rost füllt immer eine ganze Platte, frei von Mitte, Säulen und Wänden.
		vec2 weit = hi - lo;
		float ecke = 0.5 * length(weit);
		vec2 mitte = transpose(mat2(vec2(c, s), vec2(-s, c))) * ((lo + hi) * 0.5 - vec2(versatz, 0.0) - saat * 3.7);
		float frei = min(length(mitte) - 4.6 - ecke, min(halb.x - abs(mitte.x), halb.y - abs(mitte.y)) - ecke);
		for (int i = 0; i < saeulen_zahl; i++) {
			frei = min(frei, length(mitte - saeulen[i]) - saeule_halb * 1.42 - ecke);
		}
		rost = step(gitter(name + 17.3), 0.28) * step(0.0, frei) * step(1.1, min(weit.x, weit.y)) * step(max(weit.x, weit.y), 2.6);
	} else {
		// Kacheln, die sich mehrfach ungleich teilen.
		float reihe = floor(q.y / kachel);
		q.x += kachel * gitter(vec2(reihe, saat));
		vec2 zelle = vec2(floor(q.x / kachel), reihe);
		vec2 lo = zelle * kachel;
		vec2 hi = lo + kachel;
		name = zelle + saat;
		for (int i = 0; i < 6; i++) {
			vec2 g = hi - lo;
			float a = gitter(name + float(i) * 1.7);
			float grenze = max(g.x, g.y);
			if (grenze < 1.45 + 1.5 * gitter(name + 3.3) && i > 1) {
				break;
			}
			float anteil = mix(0.36, 0.64, gitter(name + 8.1));
			if (g.x * (0.8 + 0.4 * a) > g.y) {
				float m = lo.x + g.x * anteil;
				if (q.x < m) { hi.x = m; name += vec2(0.37, 1.93); } else { lo.x = m; name += vec2(2.71, 0.59); }
			} else {
				float m = lo.y + g.y * anteil;
				if (q.y < m) { hi.y = m; name += vec2(1.13, 3.31); } else { lo.y = m; name += vec2(0.83, 2.17); }
			}
		}
		zu = q - lo;
		ab = hi - q;
		// Die Teilung allein gibt manchen Nachbarn denselben Namen.
		name += vec2(lo.x * 0.73 + hi.y * 1.61, lo.y * 1.27 + hi.x * 0.47);
	}
	vec2 masse = zu + ab;
	vec2 d2 = min(zu, ab);
	float rand = min(d2.x, d2.y);
	vec2 kante = d2.x < d2.y ? vec2(zu.x < ab.x ? -1.0 : 1.0, 0.0) : vec2(0.0, zu.y < ab.y ? -1.0 : 1.0);
	float h1 = gitter(name + 0.7);
	float h2 = gitter(name + 5.9);
	float h3 = gitter(name + 9.4);

	// Je Platte ein anderer Ausschnitt und eine Vierteldrehung.
	vec2 dreh = h1 < 0.25 ? vec2(1.0, 0.0) : (h1 < 0.5 ? vec2(0.0, 1.0) : (h1 < 0.75 ? vec2(-1.0, 0.0) : vec2(0.0, -1.0)));
	mat2 m = mat2(dreh, vec2(-dreh.y, dreh.x)) * 0.36;
	vec2 uv = m * p0 + vec2(h2, h3) * 7.0;
	vec2 ux = m * dx;
	vec2 uy = m * dy;
	vec3 bild = textureGrad(farbe, uv, ux, uy).rgb;
	vec3 mass = textureGrad(arm, uv, ux, uy).rgb;
	vec2 beule = (textureGrad(relief, uv, ux, uy).xy * 2.0 - 1.0) * mat2(dreh, vec2(-dreh.y, dreh.x));

	float fern = rauschen(p0 * 0.31 + saat);
	float fein = rauschen(p0 * 2.3 + saat);
	// Enge Fuge, davor eine Fase, die Schritte breit getreten haben. An alten
	// Platten sind Kanten ausgebrochen und Ecken abgeschlagen.
	float schlag = smoothstep(0.50, 0.70, rauschen(p0 * 2.3 + saat * 2.0 + h1 * 4.0) * 0.7 + 0.3 * rauschen(p0 * 7.0));
	float zahn = rauschen(p0 * 11.0 + h2 * 9.0);
	float fuge = 0.012 + 0.010 * h2 + 0.085 * schlag * step(0.72 - bruch, h3) * (0.5 + zahn);
	float flanke = 0.045 + 0.045 * h1;
	float bruchecke = 0.0;
	if (h1 > 0.72 - 0.6 * bruch) {
		vec2 e = h2 < 0.5 ? (h3 < 0.5 ? zu : ab) : (h3 < 0.5 ? vec2(zu.x, ab.y) : vec2(ab.x, zu.y));
		float tief = 0.16 + 0.34 * gitter(name + 12.6);
		bruchecke = tief - (e.x + e.y * (0.6 + 0.8 * h1)) + 0.10 * (zahn - 0.5) + 0.05 * (rauschen(p0 * 3.7) - 0.5);
	}
	float platte = smoothstep(fuge, fuge + 0.018, rand);
	float fase = platte * (1.0 - smoothstep(fuge + flanke * 0.75, fuge + flanke, rand));
	float weg_ecke = smoothstep(-0.012, 0.012, bruchecke);
	float grat = smoothstep(-0.075, -0.012, bruchecke) * (1.0 - weg_ecke);
	// Brüche laufen gerade und knicken, verzweigen sich und laufen aus.
	float riss = 0.0;
	if (h3 > 1.0 - bruch) {
		vec2 l = h1 < 0.5 ? zu : vec2(zu.y, zu.x);
		vec2 m0 = h1 < 0.5 ? masse : vec2(masse.y, masse.x);
		if (h2 < 0.5) { l.x = m0.x - l.x; }
		float knick = 0.42;
		float k = l.x / knick;
		float i0 = floor(k);
		float hoch0 = m0.y * (0.28 + 0.44 * h2) + 0.34 * (gitter(name + vec2(i0, 4.0)) - 0.5);
		float hoch1 = m0.y * (0.28 + 0.44 * h2) + 0.34 * (gitter(name + vec2(i0 + 1.0, 4.0)) - 0.5);
		float linie = mix(hoch0, hoch1, fract(k));
		float steigung = (hoch1 - hoch0) / knick;
		float ende = m0.x * (0.55 + 0.6 * gitter(name + 6.1));
		float dick = (0.004 + 0.020 * gitter(name + vec2(i0, 7.0))) * clamp((ende - l.x) * 2.2, 0.0, 1.0);
		float ab_riss = abs(l.y - linie) / sqrt(1.0 + steigung * steigung) + 0.012 * (zahn - 0.5);
		// Haarrisse bleiben mindestens einen Bildpunkt breit und werden dafür blasser.
		float punkt = 0.6 * max(length(dx), length(dy));
		float breit = max(dick, punkt);
		riss = (1.0 - smoothstep(breit * 0.6, breit + 0.007, ab_riss)) * clamp(dick / breit, 0.0, 1.0);
		// Ein Ast zweigt an einem Knick ab.
		float start = knick * (1.0 + floor(2.0 * gitter(name + 2.9)));
		float ast_y = m0.y * (0.28 + 0.44 * h2) + 0.34 * (gitter(name + vec2(start / knick, 4.0)) - 0.5);
		float schraeg = (gitter(name + 3.8) < 0.5 ? -1.0 : 1.0) * (0.7 + 0.9 * h1);
		float ax = l.x - start;
		float ast = abs(l.y - ast_y - schraeg * ax - 0.10 * (abs(fract(ax * 2.4) - 0.5) - 0.25)) / sqrt(1.0 + schraeg * schraeg);
		float ast_dick = 0.010 * clamp((0.75 - ax) * 2.0, 0.0, 1.0);
		breit = max(ast_dick, punkt);
		riss = max(riss, step(0.0, ax) * (1.0 - smoothstep(breit * 0.5, breit + 0.006, ast)) * clamp(ast_dick / breit, 0.0, 1.0));
		riss *= platte * (1.0 - weg_ecke);
	}

	float wand = min(halb.x - abs(p0.x), halb.y - abs(p0.y));
	// Vor einem Ausgang läuft der Boden offen weiter.
	float weg = 1.0;
	weg = min(weg, mix(1.0, smoothstep(1.1, 1.9, abs(p0.x)), p0.y < 0.0 ? ausgang.x : ausgang.y) + smoothstep(2.0, 4.0, halb.y - abs(p0.y)));
	weg = min(weg, mix(1.0, smoothstep(1.1, 1.9, abs(p0.y)), p0.x < 0.0 ? ausgang.z : ausgang.w) + smoothstep(2.0, 4.0, halb.x - abs(p0.x)));
	weg = clamp(weg, 0.0, 1.0);
	float schatten = mix(1.0, mix(0.34, 1.0, smoothstep(-0.05, 1.15, wand)), weg);
	float nah = 10.0;
	for (int i = 0; i < saeulen_zahl; i++) {
		nah = min(nah, kasten(p0 - saeulen[i], vec2(saeule_halb)));
	}
	schatten *= mix(0.48, 1.0, smoothstep(-0.05, 0.75, nah));
	// Unter den Feuerschalen in den Ecken.
	schatten *= mix(0.22, 1.0, smoothstep(0.30, 0.86, length(abs(p0) - halb + schale)));

	// Asche sammelt sich an Wänden, hinter Säulen und in den Fugen.
	float grund = wolken(p0 * 0.62 + saat * 1.7);
	float ruhe = (1.0 - smoothstep(0.1, 2.3, wand)) * weg + 0.6 * (1.0 - smoothstep(0.0, 1.0, nah));
	float decke = smoothstep(0.62, 0.86, grund + 0.42 * ruhe);
	// Verwehungen mit deutlichem Rand. Sie füllen Fugen, lehnen sich an Wände und
	// Säulen und lassen die Raummitte freier.
	vec2 wehe = vec2(0.0);
	if (verascht > 0.0) {
		float hoch = grund + 0.40 * ruhe - 0.14 * (1.0 - smoothstep(2.5, 6.5, length(p0))) + 0.08 * (fein - 0.5) + 0.04 * (zahn - 0.5);
		float liegt = smoothstep(0.545, 0.60, hoch) * verascht;
		vec2 hang = vec2(wolken((p0 + vec2(0.15, 0.0)) * 0.62 + saat * 1.7), wolken((p0 + vec2(0.0, 0.15)) * 0.62 + saat * 1.7)) - grund;
		wehe = -hang * 5.0 * liegt * (1.0 - 0.7 * smoothstep(0.62, 0.80, hoch));
		schatten *= 1.0 - 0.30 * smoothstep(0.50, 0.545, hoch) * (verascht - liegt);
		decke = max(decke * 0.5, liegt);
		platte = mix(platte, 1.0, liegt);
		fase *= 1.0 - liegt;
		grat *= 1.0 - liegt;
		weg_ecke *= 1.0 - liegt;
		riss *= 1.0 - liegt;
	}
	vec3 aschebild = texture(asche_farbe, p0 * 0.31).rgb;

	float hell = dot(bild, vec3(0.3, 0.5, 0.2));
	vec3 stein = ton * (0.20 + 0.42 * pow(hell / 0.0126, 1.25)) * (0.74 + 0.44 * h1 + 0.18 * fern);
	stein = mix(stein, stein * vec3(1.05, 0.99, 0.94), h2 * 0.6);
	stein *= mix(0.62, 1.0, mass.r);
	// Blanke Kanten, wo Schritte die Platten gerundet haben.
	stein += ton * (fase * 0.13 + grat * 0.24) * (0.35 + 0.65 * fein);
	stein *= mix(1.0, 0.46 + 0.4 * zahn, weg_ecke);
	stein *= mix(0.30, 1.0, platte);
	stein *= 1.0 - 0.66 * riss;
	float zeichnung = gravur(p0) * platte * (1.0 - weg_ecke) * (1.0 - 0.8 * decke * verascht);
	stein *= 1.0 - 0.46 * zeichnung;
	vec3 belag = asche * (0.32 + 1.5 * dot(aschebild, vec3(0.33)));
	stein = mix(stein, belag, decke * (0.62 + 0.30 * verascht) + (1.0 - platte) * 0.12);
	// Rost über einem Schacht: ganze Stäbe zwischen den Rahmen. In den Schlitzen
	// sind die Flanke jedes Stabs und tiefer liegende Querstäbe zu sehen.
	float innen = max(masse.x - 0.30, 0.2);
	float teilung_rost = innen / max(1.0, floor(innen / 0.21));
	float lage = fract((zu.x - 0.15) / teilung_rost);
	float weich = clamp(length(vec2(dx.x, dy.x)) / teilung_rost, 0.02, 0.2);
	float schlitz = smoothstep(0.26 - weich, 0.26 + weich, lage) * (1.0 - smoothstep(0.74 - weich, 0.74 + weich, lage));
	float rahmen = 1.0 - smoothstep(0.13, 0.15, rand);
	float eisen_rost = max(rahmen, 1.0 - schlitz);
	float flanke_rost = 1.0 - smoothstep(0.36, 0.44, lage);
	float quer = smoothstep(0.34, 0.40, abs(fract(zu.y / 0.62) - 0.5));
	rost *= platte;
	float metall = mix(0.025 + 0.10 * flanke_rost + 0.06 * quer, 0.30 + 0.22 * fein + 0.16 * smoothstep(0.80, 0.90, lage) * (1.0 - rahmen), eisen_rost);
	stein = mix(stein, ton * metall, rost);
	ALBEDO = stein * schatten;

	vec2 kippen = (gitter2(name + 2.2) - 0.5) * 0.075;
	vec2 in_platte = kante * fase * 0.58;
	in_platte = achse_u * in_platte.x + achse_v * in_platte.y;
	vec2 neigung = wehe + (in_platte + kippen) * (1.0 - 0.6 * decke) + beule * mix(0.95, 0.55, decke);
	vec3 n = normalize(vec3(neigung.x, 1.0, neigung.y));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	ROUGHNESS = clamp(mix(0.60 + 0.34 * mass.g + 0.08 * h2, 0.96, decke) + 0.2 * (1.0 - platte), 0.0, 1.0);
	SPECULAR = 0.40 * platte * (1.0 - rost * (1.0 - eisen_rost));
	AO = schatten * mix(0.4, 1.0, platte);
	AO_LIGHT_AFFECT = 0.45;
}
