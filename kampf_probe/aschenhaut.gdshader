shader_type spatial;
render_mode cull_disabled;
#include "res://kampf_probe/feuer.gdshaderinc"

uniform sampler2D haut : source_color, hint_default_white;
uniform sampler2D relief : hint_normal;
uniform sampler2D risse : source_color, hint_default_black;
uniform sampler2D stoff : hint_default_white;
uniform vec3 grund : source_color;
uniform bool farben;
uniform bool gewand;
uniform float staerke;
instance uniform float zerfall = 0.0;
varying vec3 ort;

// Die Richtung der Stofffasern und die Beleuchtung folgen dem Saum.
vec3 umlegen(vec3 v, vec2 richtung, float c, float s) {
	float vor = dot(v.xz, richtung);
	v.xz += richtung * ((c - 1.0) * vor - s * v.y);
	v.y = c * v.y + s * vor;
	return v;
}

void vertex() {
	ort = VERTEX;
	// In Modellkoordinaten liegt der Boden bei y = 0. Der Saum läuft
	// über einen Bogen in die flache, leicht aufgebogene Spitze aus.
	const float radius = 0.038;
	const float ansatz = radius + 0.0022;
	if (gewand && VERTEX.y < ansatz) {
		float weg = ansatz - VERTEX.y;
		float winkel = min(weg / radius, 1.70);
		float spitze = weg - winkel * radius;
		float c = cos(winkel);
		float s = sin(winkel);
		vec2 richtung = normalize(vec2(0.39 * clamp(VERTEX.x * 8.0, -1.0, 1.0), 1.0));
		VERTEX.y = ansatz - radius * s - spitze * c;
		VERTEX.xz += richtung * 0.70 * (radius * (1.0 - c) + spitze * s);
		NORMAL = umlegen(NORMAL, richtung, c, s);
		TANGENT = umlegen(TANGENT, richtung, c, s);
		BINORMAL = umlegen(BINORMAL, richtung, c, s);
	}
}

void fragment() {
	vec3 feuer = texture(risse, UV).rgb;
	vec3 schicht = texture(stoff, UV).rgb;
	float korn = 0.68 * rauschen(UV * 38.0) + 0.32 * rauschen(UV * 165.0);
	float maske = 0.53 * korn + 0.32 * (1.0 - clamp(ort.y * 1.13, 0.0, 1.0));
	float rand = 1.0 - maske - zerfall;
	if (rand < 0.0) {
		discard;
	}
	float kante = 1.0 - smoothstep(0.0, 0.067, rand);
	vec3 farbe = vec3(0.16, 1.75, 2.1);
	vec3 basis = grund * texture(haut, UV).rgb * (farben ? COLOR.rgb : vec3(1.0));
	ALBEDO = basis * mix(0.21, 1.0, smoothstep(0.04, 0.27, rand));
	NORMAL_MAP = texture(relief, UV).rgb;
	ROUGHNESS = schicht.g;
	METALLIC = schicht.b * 0.46;
	EMISSION = feuer * staerke * (1.0 - min(1.0, zerfall * 1.6)) + farbe * kante * (0.39 + korn);
}
