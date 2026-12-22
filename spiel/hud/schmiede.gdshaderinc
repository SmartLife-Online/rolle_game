// Gemeinsame Formen und Oberflächen der Anzeige in der Hölle: Rauschen,
// Abstandsfunktionen und geschwärztes Eisen mit Licht von links oben.

float streu(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.53);
	return fract(p.x * p.y);
}

float rausch(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(streu(i), streu(i + vec2(1.0, 0.0)), f.x),
			mix(streu(i + vec2(0.0, 1.0)), streu(i + vec2(1.0, 1.0)), f.x), f.y);
}

float wolke(vec2 p) {
	return rausch(p) * 0.55 + rausch(p * 2.13 + 7.1) * 0.29 + rausch(p * 4.31 + 3.7) * 0.16;
}

mat2 dreh(float w) {
	float s = sin(w);
	float c = cos(w);
	return mat2(vec2(c, s), vec2(-s, c));
}

// Abstand zu einem Rechteck mit schrägen Ecken, halbe Maße b, Fase f.
float kasten(vec2 p, vec2 b, float f) {
	p = abs(p) - b;
	p = (p.y > p.x) ? p.yx : p.xy;
	p.y += f;
	float k = 1.0 - sqrt(2.0);
	if (p.y < 0.0 && p.y + p.x * k < 0.0) {
		return p.x;
	}
	if (p.x < p.y) {
		return (p.x + p.y) * sqrt(0.5);
	}
	return length(p);
}

float strich(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	return length(pa - ba * clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0));
}

float raute(vec2 p, vec2 b) {
	p = abs(p);
	return (p.x * b.y + p.y * b.x - b.x * b.y) / length(b);
}

// Deckung einer Fläche: 1 innen, weicher Rand von einem Bildpunkt.
float voll(float d, float w) {
	return 1.0 - smoothstep(-w, w, d);
}

// Übereinanderlegen: vorne über hinten, beide mit Deckung, nicht vormultipliziert.
vec4 ueber(vec4 hinten, vec3 vorn, float vorn_a) {
	float a = vorn_a + hinten.a * (1.0 - vorn_a);
	vec3 c = (vorn * vorn_a + hinten.rgb * hinten.a * (1.0 - vorn_a)) / max(a, 1e-4);
	return vec4(c, a);
}

// Geschmiedetes Eisen. `n` zeigt am Rand nach außen, `tiefe` läuft von 0 am
// Außenrand bis 1 am Innenrand der Kante.
// Namen hier dürfen keinem Uniform der einbindenden Shader gleichen: Godot
// setzt sonst dessen Wert ein.
vec3 eisen(vec2 p, vec2 n, float tiefe) {
	float rauheit = wolke(p * 0.34) * 0.6 + rausch(p * vec2(0.09, 1.1)) * 0.4;
	float schein = dot(n, normalize(vec2(-0.42, -0.9)));
	float schliff = mix(schein, -schein, smoothstep(0.45, 0.62, tiefe));
	vec3 ton = mix(vec3(0.075, 0.068, 0.072), vec3(0.19, 0.168, 0.16), rauheit);
	ton += vec3(0.42, 0.35, 0.28) * pow(max(schliff, 0.0), 2.0) * (0.45 + 0.55 * rauheit);
	ton *= 1.0 - 0.55 * max(-schliff, 0.0);
	return ton;
}

const vec3 BRONZE = vec3(0.64, 0.43, 0.2);
const vec3 GOLD = vec3(1.0, 0.77, 0.38);
