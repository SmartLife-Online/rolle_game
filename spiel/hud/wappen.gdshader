shader_type canvas_item;
render_mode unshaded;
// Das Wappen über dem Ergebnis: 0 Krone des Throns, 1 zerbrochenes Schwert,
// 2 brennender Turm, 3 geborstener Reif, 4 gerissene Kette.
#include "res://spiel/hud/schmiede.gdshaderinc"

uniform int art = 0;
// Nachglühen des Einschlags von 1 bis 0.
uniform float schlag = 0.0;

vec4 metall(vec4 bild, float d, vec2 p, float w, vec3 hell, vec3 tief) {
	bild = ueber(bild, vec3(0.012, 0.008, 0.008), voll(d - 0.045, w));
	vec3 ton_hier = mix(hell, tief, smoothstep(-0.55, 0.6, p.y + p.x * 0.45 + 0.25 * (wolke(p * 5.0) - 0.5)));
	bild = ueber(bild, ton_hier, voll(d, w));
	return ueber(bild, hell * 1.15, voll(abs(d + 0.022) - 0.011, w) * 0.6);
}

float krone(vec2 p) {
	float reif = kasten(p - vec2(0.0, 0.34), vec2(0.5, 0.1), 0.03);
	vec2 q = vec2(abs(p.x), p.y);
	float mitte = max(abs(p.x) * 0.96 - (p.y + 0.56) * 0.34, p.y - 0.26);
	vec2 s = q - vec2(0.42, 0.0);
	float seite = max(max((-s.x - 0.02) * 0.9 - (s.y + 0.42) * 0.42, s.x * 0.95 - (s.y + 0.42) * 0.16 - 0.05), p.y - 0.26);
	float kugeln = min(length(p + vec2(0.0, 0.6)) - 0.075, length(q - vec2(0.45, -0.46)) - 0.065);
	return min(min(reif, kugeln), min(mitte, seite));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float w = max(fwidth(p.x), 1e-4) * 0.75;
	float r = length(p);
	vec3 glut = art == 0 ? vec3(1.0, 0.62, 0.2) : (art == 1 ? vec3(0.85, 0.05, 0.02) : (art == 2 ? vec3(1.0, 0.36, 0.06) : (art == 3 ? vec3(0.5, 0.36, 0.34) : vec3(1.0, 0.45, 0.08))));
	vec4 bild = vec4(glut, 0.5 * exp(-r * r * 3.4) * (1.0 - smoothstep(0.75, 1.0, r)));
	// Eine geschmiedete Scheibe trägt das Zeichen.
	float d = raute(p, vec2(0.93, 0.93));
	d = max(d, r - 0.8);
	vec2 n = normalize(vec2(dFdx(d), dFdy(d)) + 1e-6);
	bild = ueber(bild, vec3(0.01), voll(d - 0.03, w));
	bild = ueber(bild, eisen(p * 60.0, n, clamp(-d / 0.09, 0.0, 1.0)), voll(d, w));
	vec3 mulde = mix(vec3(0.03, 0.02, 0.025), vec3(0.1, 0.075, 0.072), wolke(p * 6.0)) + glut * 0.26 * exp(-r * r * 4.0);
	bild = ueber(bild, mulde, voll(d + 0.09, w));
	bild = ueber(bild, BRONZE * (0.8 + 0.5 * max(dot(n, vec2(-0.42, -0.9)), 0.0)), voll(abs(d + 0.095) - 0.012, w));

	vec2 q = p / 0.72;
	float qw = w / 0.72;
	if (art == 0) {
		bild = metall(bild, krone(q), q, qw, vec3(1.0, 0.86, 0.5), vec3(0.55, 0.3, 0.1));
		bild = ueber(bild, vec3(0.75, 0.42, 1.0), voll(raute(q - vec2(0.0, 0.34), vec2(0.09, 0.075)), qw));
	} else if (art == 1) {
		vec2 k = dreh(0.35) * q;
		float bruch = k.y + 0.02 + 0.22 * k.x + 0.05 * sin(k.x * 40.0);
		float blatt = max(abs(k.x) - 0.12, max(-bruch - 0.26, k.y - 0.3));
		vec2 s = dreh(-0.75) * (q - vec2(0.27, -0.52));
		float stueck = max(abs(s.x) - 0.115 * smoothstep(-0.42, -0.16, s.y), max(s.y - 0.2 - 0.25 * s.x, -0.42 - s.y));
		bild = metall(bild, min(blatt, stueck), q, qw, vec3(0.86, 0.87, 0.9), vec3(0.3, 0.3, 0.34));
		float heft = min(max(abs(k.y - 0.36) - 0.055, abs(k.x) - 0.34), min(max(abs(k.x) - 0.055, abs(k.y - 0.54) - 0.16), length(k - vec2(0.0, 0.75)) - 0.09));
		bild = metall(bild, heft, q, qw, vec3(0.85, 0.6, 0.3), vec3(0.34, 0.17, 0.07));
		float blut = min(length(q - vec2(-0.1, 0.0)) - 0.05, length(q - vec2(0.12, 0.12)) - 0.035);
		bild = ueber(bild, vec3(0.62, 0.02, 0.02), voll(blut, qw));
	} else if (art == 2) {
		float zunge = wolke(vec2(q.x * 3.0, q.y * 2.4 + 3.0));
		float feuer = r / 0.72 - 0.5 - 0.42 * zunge + 0.5 * (q.y + 0.35);
		bild = ueber(bild, mix(vec3(1.0, 0.85, 0.35), vec3(0.95, 0.22, 0.03), smoothstep(-0.4, 0.05, feuer)), voll(feuer, qw * 3.0));
		float turm = max(abs(q.x) - 0.27 - 0.05 * step(0.45, q.y), max(-0.18 - q.y, q.y - 0.66));
		float zinne = max(max(abs(q.x) - 0.36, abs(q.y + 0.24) - 0.17), -max(abs(abs(q.x) - 0.15) - 0.055, q.y + 0.24));
		float torloch = max(abs(q.x) - 0.1, 0.32 - q.y - 0.05 * cos(q.x * 14.0));
		bild = metall(bild, max(min(turm, zinne), -torloch), q, qw, vec3(0.62, 0.58, 0.56), vec3(0.16, 0.13, 0.13));
	} else if (art == 3) {
		float a = atan(q.y, q.x);
		float ring = abs(length(q) - 0.5) - 0.11;
		float spalt = min(abs(a + 0.9 + 0.12 * sin(length(q) * 30.0)) - 0.13, abs(a - 1.9 - 0.12 * sin(length(q) * 26.0)) - 0.1);
		bild = metall(bild, max(ring, -spalt * 0.5), q, qw, vec3(0.75, 0.7, 0.66), vec3(0.2, 0.17, 0.17));
	} else {
		vec2 k = dreh(-0.6) * q;
		float links = abs(kasten(k + vec2(0.42, 0.0), vec2(0.27, 0.17), 0.1)) - 0.065;
		float rechts = abs(kasten(k - vec2(0.42, 0.0), vec2(0.27, 0.17), 0.1)) - 0.065;
		links = max(links, k.x + 0.22 + 0.06 * sin(k.y * 26.0));
		rechts = max(rechts, 0.22 - k.x + 0.06 * sin(k.y * 30.0));
		bild = metall(bild, min(links, rechts), q, qw, vec3(0.84, 0.66, 0.42), vec3(0.26, 0.17, 0.1));
		float funke = min(raute(q, vec2(0.05, 0.26)), raute(q, vec2(0.26, 0.05)));
		bild = ueber(bild, vec3(1.0, 0.85, 0.45), voll(funke, qw));
	}
	bild.rgb += (glut * 0.34 + vec3(0.1)) * schlag * bild.a;
	COLOR *= bild;
}
