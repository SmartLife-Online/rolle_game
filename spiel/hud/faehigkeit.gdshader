shader_type canvas_item;
render_mode unshaded;
// Ein Feld der Fähigkeitenleiste: Symbol in einer Eisenfassung. Die
// Abklingzeit läuft als dunkler Zeiger ab, fehlende Glut löscht das Symbol und
// legt Riegel darüber. Bereitschaft zeigt der leuchtende Stein oben.
#include "res://spiel/hud/schmiede.gdshaderinc"

uniform float kante = 72.0;
// 0 Stoß, 1 Rundumschlag, 2 Glutbastion, 3 Feuerlanze.
uniform int zeichen = 0;
// Verbleibender Anteil der Abklingzeit, 0 heißt abgelaufen.
uniform float wartet = 0.0;
uniform float mangel = 0.0;
// Nach einem vergeblichen Druck leuchten die Riegel, sonst bleiben sie matt.
uniform float riegel = 0.0;
uniform float ausgeloest = 0.0;
uniform float bereit = 0.0;
uniform float wirkt = 0.0;
uniform float uhr = 0.0;
// Halbe Breite der Restzeit in Pixeln, 0 ohne Zahl.
uniform float zahl = 0.0;

const vec3 STAHL = vec3(0.8, 0.84, 0.88);

// Farbe und Deckung der Klinge mit Mittelgrat, Parier und Knauf. Spitze bei -y.
vec4 klinge(vec4 bild, vec2 p, float w, float laenge) {
	float breite = 0.115 * smoothstep(-laenge, -laenge + 0.3, p.y);
	float blatt = max(abs(p.x) - breite, max(p.y - 0.3, -laenge - p.y));
	vec3 stahl = mix(vec3(0.95, 0.97, 1.0), vec3(0.46, 0.5, 0.57), step(0.0, p.x));
	stahl = mix(stahl, vec3(1.0, 0.72, 0.4), smoothstep(-0.3, -laenge, p.y) * 0.45);
	bild = ueber(bild, vec3(0.02), voll(blatt - 0.045, w) * 0.9);
	bild = ueber(bild, stahl, voll(blatt, w));
	float parier = max(abs(p.y - 0.34 + 0.22 * p.x * p.x) - 0.055, abs(p.x) - 0.3);
	float griff = max(abs(p.x) - 0.05, abs(p.y - 0.53) - 0.17);
	float knauf = length(p - vec2(0.0, 0.74)) - 0.085;
	float heft = min(parier, min(griff, knauf));
	bild = ueber(bild, vec3(0.02), voll(heft - 0.04, w) * 0.9);
	return ueber(bild, mix(GOLD, BRONZE * 0.7, smoothstep(-0.25, 0.3, p.x)), voll(heft, w));
}

vec4 stoss(vec2 p, float w) {
	vec4 bild = vec4(0.0);
	float r = length(p);
	float a = atan(p.y, p.x);
	float zack = 0.05 * sin(a * 7.0 + 0.6) + 0.035 * sin(a * 13.0 + 2.0);
	bild = ueber(bild, vec3(0.5, 0.16, 0.95), exp(-pow((r - 0.5) / 0.4, 2.0)) * 0.42);
	float aussen = abs(r - 0.76 - zack * 0.8) - 0.058 * (0.45 + 0.55 * pow(abs(sin(a * 1.5 + 0.9)), 0.7));
	bild = ueber(bild, mix(vec3(0.62, 0.2, 1.0), vec3(0.97, 0.76, 1.0), smoothstep(0.02, -0.05, aussen)), voll(aussen, w));
	float innen = abs(r - 0.46) - 0.034;
	bild = ueber(bild, vec3(0.78, 0.42, 1.0), voll(innen, w) * 0.95);
	// Keile, die von der Mitte nach außen jagen.
	float feld = 6.2831853 / 8.0;
	float b = mod(a + feld * 0.5, feld) - feld * 0.5;
	vec2 q = r * vec2(cos(b), sin(b));
	float keil = max(abs(q.y) * 0.96 - (0.68 - q.x) * 0.24, 0.27 - q.x);
	bild = ueber(bild, vec3(0.05, 0.0, 0.1), voll(keil - 0.03, w) * 0.8);
	bild = ueber(bild, mix(vec3(0.66, 0.28, 1.0), vec3(1.0, 0.92, 1.0), smoothstep(0.28, 0.68, q.x)), voll(keil, w));
	float kern = raute(p, vec2(0.17, 0.22));
	return ueber(bild, vec3(1.0, 0.94, 1.0), voll(kern, w));
}

vec4 rundum(vec2 p, float w) {
	vec4 bild = vec4(0.0);
	float r = length(p);
	// Der Schweif beginnt hinter der Klinge und läuft fast einmal herum.
	float a = mod(atan(p.x, -p.y) - 0.98, 6.2831853) / 6.2831853;
	float lauf = clamp((a - 0.03) / 0.86, 0.0, 1.0);
	float dick = 0.2 * pow(1.0 - lauf, 0.75) + 0.012;
	float ort = 0.72 - 0.1 * (1.0 - lauf);
	float bogen = max(abs(r - ort) - dick, max(0.03 - a, a - 0.89) * r * 3.0);
	float glanz = smoothstep(-0.5, 1.0, (r - ort) / max(dick, 0.02));
	vec3 feuer = mix(vec3(1.0, 0.3, 0.03), vec3(1.0, 0.88, 0.5), glanz * (1.0 - lauf * 0.55));
	bild = ueber(bild, vec3(0.95, 0.28, 0.03), exp(-pow((r - 0.66) / 0.24, 2.0)) * 0.42 * (1.0 - lauf * 0.75));
	bild = ueber(bild, vec3(0.05, 0.01, 0.0), voll(bogen - 0.035, w) * 0.7);
	bild = ueber(bild, feuer, voll(bogen, w));
	float rille = abs(r - ort + 0.02) - 0.016;
	bild = ueber(bild, vec3(0.62, 0.1, 0.0), voll(rille, w) * (1.0 - smoothstep(0.25, 0.62, lauf)) * voll(bogen, w) * 0.8);
	return klinge(bild, dreh(-0.8) * p + vec2(0.0, 0.0), w, 0.88);
}

vec4 bastion(vec2 p, float w) {
	vec4 bild = vec4(0.0);
	vec2 q = p - vec2(0.0, 0.34);
	float r = length(q);
	float boden = q.y - 0.16 * sqrt(max(1.0 - q.x * q.x * 1.1, 0.0));
	float kuppel = max(r - 0.94, boden);
	vec3 glas = mix(vec3(0.03, 0.2, 0.26), vec3(0.2, 0.62, 0.72), smoothstep(0.35, 0.98, r));
	bild = ueber(bild, vec3(0.1, 0.5, 0.62), exp(-max(kuppel, 0.0) / 0.09) * 0.5);
	bild = ueber(bild, glas, voll(kuppel, w) * 0.93);
	// Rippen der Kuppel: Längsbögen und ein Reif.
	float x1 = abs(abs(q.x) - 0.5 * sqrt(max(1.0 - pow(q.y / 0.94, 2.0), 0.0))) - 0.028;
	float reif = abs(q.y + 0.42 - 0.13 * sqrt(max(1.0 - pow(q.x / 0.82, 2.0), 0.0))) - 0.024;
	float rippen = min(x1, reif);
	bild = ueber(bild, vec3(0.62, 0.95, 1.0), voll(rippen, w) * voll(kuppel, w) * 0.9);
	float rand = abs(kuppel + 0.035) - 0.038;
	bild = ueber(bild, vec3(0.86, 1.0, 1.0), voll(rand, w));
	float glanz = strich(q, vec2(-0.6, -0.42), vec2(-0.4, -0.64)) - 0.035;
	bild = ueber(bild, vec3(1.0), voll(glanz, w) * 0.9);
	// Der Schild des Helden steht darunter.
	vec2 s = p - vec2(0.0, 0.17);
	float unten = max(s.y, 0.0);
	float schild = max(abs(s.x) - 0.3 * sqrt(max(1.0 - pow(unten / 0.44, 2.0), 0.0)), max(-0.27 - s.y + 0.1 * abs(s.x), s.y - 0.44));
	bild = ueber(bild, vec3(0.01, 0.05, 0.07), voll(schild - 0.06, w));
	bild = ueber(bild, mix(vec3(1.0, 0.85, 0.5), vec3(0.7, 0.4, 0.16), smoothstep(-0.25, 0.35, s.x + s.y * 0.4)), voll(schild, w));
	float kreuz = min(max(abs(s.x) - 0.035, abs(s.y - 0.04) - 0.24), max(abs(s.y + 0.02) - 0.035, abs(s.x) - 0.2));
	return ueber(bild, vec3(0.34, 0.1, 0.03), voll(kreuz, w));
}

vec4 lanze(vec2 p, float w) {
	vec4 bild = vec4(0.0);
	// Längs der Flugbahn: +x zeigt nach rechts oben.
	vec2 q = dreh(0.7854) * p;
	float zug = clamp((0.45 - q.x) / 1.5, 0.0, 1.0);
	float flackern = (wolke(vec2(q.x * 3.2 + 2.0, q.y * 5.0)) - 0.5) * 0.42 * zug;
	float breite = 0.34 * (1.0 - pow(zug, 1.25)) + 0.02;
	float flamme = max(abs(q.y + flackern) - breite, max(q.x - 0.46, -1.02 - q.x));
	float heiss = 1.0 - clamp(abs(q.y + flackern) / max(breite, 0.03), 0.0, 1.0);
	bild = ueber(bild, vec3(0.95, 0.2, 0.02), exp(-max(flamme, 0.0) / 0.13) * 0.55);
	vec3 feuer = mix(vec3(0.85, 0.1, 0.01), vec3(1.0, 0.68, 0.12), smoothstep(0.05, 0.62, heiss));
	feuer = mix(feuer, vec3(1.0, 0.95, 0.72), smoothstep(0.58, 1.0, heiss) * (1.0 - zug));
	bild = ueber(bild, feuer, voll(flamme, w));
	// Abgerissene Zungen neben dem Schweif.
	float zunge = min(strich(q, vec2(-0.72, 0.36), vec2(-0.3, 0.3)) - 0.05 * smoothstep(-0.8, -0.3, q.x),
			strich(q, vec2(-0.5, -0.4), vec2(-0.12, -0.36)) - 0.05 * smoothstep(-0.55, -0.12, q.x));
	bild = ueber(bild, vec3(1.0, 0.5, 0.08), voll(zunge, w));
	// Die Lanzenspitze.
	vec2 s = q - vec2(0.42, 0.0);
	float spitze = max(abs(s.y) * 0.92 - (0.58 - s.x) * 0.38, -(s.x + 0.2) + abs(s.y) * 0.9);
	bild = ueber(bild, vec3(0.16, 0.03, 0.0), voll(spitze - 0.05, w));
	vec3 metall = mix(vec3(1.0, 0.97, 0.84), vec3(0.86, 0.5, 0.2), step(0.0, s.y));
	bild = ueber(bild, metall, voll(spitze, w));
	return bild;
}

void fragment() {
	vec2 p = (UV - 0.5) * kante;
	float w = max(fwidth(p.x), 0.001) * 0.75;
	float halb = kante * 0.5 - 6.0;
	float d = kasten(p, vec2(halb), 13.0);
	vec2 n = normalize(vec2(dFdx(d), dFdy(d)) + 1e-5);
	vec4 bild = vec4(0.0, 0.0, 0.0, 0.55 * (1.0 - smoothstep(-1.0, 6.0, d)));
	float an = 1.0 - max(step(0.0001, wartet), mangel);
	bild = ueber(bild, vec3(1.0, 0.55, 0.16), exp(-max(d, 0.0) / 3.0) * step(0.0, d) * (0.9 * ausgeloest + 0.7 * bereit));

	// Solange die Fähigkeit wirkt, glimmt die Fassung in der Farbe ihres Effekts.
	bild = ueber(bild, zeichen == 2 ? vec3(0.3, 0.9, 1.0) : vec3(1.0, 0.55, 0.16), exp(-max(d, 0.0) / 3.0) * step(0.0, d) * 0.6 * wirkt);

	vec3 ton = zeichen == 0 ? vec3(0.42, 0.16, 0.7) : (zeichen == 2 ? vec3(0.05, 0.4, 0.5) : vec3(0.72, 0.2, 0.03));
	vec3 grund = mix(vec3(0.03, 0.022, 0.026), vec3(0.085, 0.066, 0.066), wolke(p * 0.12));
	grund += ton * 0.38 * exp(-dot(p, p) / (halb * halb * 0.5));
	bild = ueber(bild, grund, voll(d, w));

	vec2 q = p / (halb - 7.0);
	float qw = w / (halb - 7.0);
	vec4 symbol = zeichen == 0 ? stoss(q, qw) : (zeichen == 1 ? rundum(q, qw) : (zeichen == 2 ? bastion(q, qw) : lanze(q, qw)));
	float grau = dot(symbol.rgb, vec3(0.3, 0.55, 0.15));
	vec3 matt = mix(symbol.rgb * mix(0.85, 1.0, ausgeloest), vec3(grau) * vec3(0.64, 0.58, 0.56), mangel);
	bild = ueber(bild, mix(symbol.rgb * (1.0 + 0.5 * ausgeloest), matt, 1.0 - an), symbol.a);

	// Abklingzeit: Der dunkle Sektor schrumpft im Uhrzeigersinn, seine Kante glüht.
	float w360 = mod(atan(p.x, -p.y), 6.2831853) / 6.2831853;
	float offen = 1.0 - wartet;
	float dunkel = step(offen, w360) * step(0.0001, wartet) * (1.0 - 0.85 * ausgeloest);
	bild = ueber(bild, vec3(0.018, 0.013, 0.018), dunkel * 0.42 * voll(d + 4.0, w));

	// Fehlende Glut: zwei Riegel über den Ecken.
	float schraeg = abs(abs(p.x + p.y) * 0.7071 - halb * 0.62) - 2.6;
	bild = ueber(bild, vec3(0.03, 0.008, 0.008), voll(schraeg - 1.4, w) * mangel * voll(d + 4.0, w));
	bild = ueber(bild, mix(vec3(0.27, 0.12, 0.1), vec3(0.95, 0.2, 0.11), riegel), voll(schraeg, w) * mangel * voll(d + 4.0, w));

	bild.rgb += (symbol.rgb * symbol.a * 0.7 + ton * 0.6) * ausgeloest * voll(d, w);
	float streif = abs(p.x + p.y - mix(-kante, kante, 1.0 - bereit)) - 7.0;
	bild.rgb += vec3(1.0, 0.82, 0.5) * voll(streif, 5.0) * step(0.001, bereit) * 0.5 * voll(d, w);
	// Ruhiger Grund hinter der Restzeit: Kein Strich des Symbols berührt die Ziffern.
	float tafel = kasten(p, vec2(zahl, 12.0), 6.0);
	bild = ueber(bild, vec3(0.02, 0.014, 0.02), (1.0 - smoothstep(-3.0, 3.0, tafel)) * 0.82 * step(0.5, zahl) * voll(d, w));

	const float RAHMEN = 4.5;
	bild = ueber(bild, eisen(p + float(zeichen) * 31.0, n, clamp(-d / RAHMEN, 0.0, 1.0)), voll(d, w) * (1.0 - voll(d + RAHMEN, w)));
	bild = ueber(bild, vec3(0.01, 0.006, 0.006), voll(abs(d) - 0.5, w));
	vec3 faden = mix(BRONZE * 0.55, mix(BRONZE, GOLD, 0.65) * (0.85 + 0.45 * max(dot(n, vec2(-0.42, -0.9)), 0.0)), an);
	bild = ueber(bild, faden, voll(abs(d + RAHMEN) - 0.75, w));
	// Der Zeiger der Abklingzeit läuft nur auf der Fassung, nie über die Zahl.
	float zeiger = min(abs(w360 - offen), abs(w360 - offen + 1.0)) * 6.2831853 * length(p);
	float laeufer = voll(d + 0.5, w) * (1.0 - voll(d + 6.5, w)) * step(0.0001, wartet);
	bild = ueber(bild, vec3(1.0, 0.5, 0.12), exp(-zeiger / 3.5) * 0.55 * laeufer);
	bild = ueber(bild, vec3(1.0, 0.86, 0.52), voll(zeiger - 1.3, w) * laeufer);
	// Der Stein oben: leuchtend bereit, sonst leer.
	vec2 g = p - vec2(0.0, -halb + 0.5);
	float stein = raute(g, vec2(8.0, 5.6));
	bild = ueber(bild, vec3(0.012), voll(stein - 1.6, w));
	bild = ueber(bild, BRONZE * 0.8, voll(stein, w));
	float innen = raute(g, vec2(5.4, 3.4));
	vec3 licht = mix(vec3(1.0, 0.5, 0.1), vec3(1.0, 0.95, 0.72), smoothstep(1.0, -2.2, g.y));
	bild = ueber(bild, mix(vec3(0.03, 0.02, 0.02), licht * (1.0 + 0.6 * bereit), an), voll(innen, w));
	COLOR *= bild;
}
