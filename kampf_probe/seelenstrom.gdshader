shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "res://kampf_probe/feuer.gdshaderinc"

// Ein Band je Gelenk. Der Anfang bleibt kurz am Körper, dann löst sich
// der Schweif. Die Ströme drehen sich um dieselbe Achse über der Brust.
instance uniform float alter = 0.0;
uniform float dauer;
varying float fluss;
varying float saat;
varying float leben;

vec3 bahn(vec3 ursprung, vec3 zur_mitte, float phase, float t) {
	float bogen = phase + 4.9 * t + 0.49 * sin(7.0 * t + phase);
	vec3 versatz = vec3(cos(bogen), 0.0, sin(bogen)) * sin(PI * t) * (0.32 + 0.29 * t);
	versatz.y = (2.12 + 0.31 * sin(phase)) * (0.45 * t + 0.55 * t * t);
	return ursprung + zur_mitte * smoothstep(0.0, 0.73, t) + versatz;
}

void vertex() {
	saat = INSTANCE_CUSTOM.w;
	float zeit = clamp((alter / dauer - 0.052 * saat) / (0.79 + 0.13 * saat), 0.0, 1.0);
	float kopf = min(1.0, 1.25 * zeit);
	float ende = smoothstep(0.19, 1.0, zeit);
	fluss = mix(ende, kopf, UV.y);
	leben = smoothstep(0.0, 0.12, zeit) * (1.0 - smoothstep(0.54, 0.99, zeit));
	float phase = TAU * saat;
	vec3 start = MODEL_MATRIX[3].xyz;
	vec3 richtung = INSTANCE_CUSTOM.xyz;
	vec3 ort = bahn(start, richtung, phase, fluss);
	vec3 v = bahn(start, richtung, phase, fluss + 0.006) - ort;
	vec2 tangente = normalize((VIEW_MATRIX * vec4(v, 0.0)).xy + vec2(0.0, 0.00001));
	vec4 blick = VIEW_MATRIX * vec4(ort, 1.0);
	blick.xy += vec2(-tangente.y, tangente.x) * VERTEX.x * (0.21 + 0.18 * saat);
	POSITION = PROJECTION_MATRIX * blick;
}

void fragment() {
	float puls = rauschen(vec2(fluss * 7.0 - 1.3 * alter, saat * 17.0));
	float x = abs(UV.x * 2.0 - 1.0 + 0.23 * (puls - 0.5));
	float mitte = smoothstep(0.0, 0.36, UV.y) * (1.0 - smoothstep(0.71, 1.0, UV.y));
	float faden = 1.0 - smoothstep(0.0, 0.053 + 0.21 * puls * mitte, x);
	float nebel = (1.0 - smoothstep(0.0, 0.88, x)) * puls;
	ALBEDO = mix(vec3(0.014, 0.73, 0.83), vec3(0.49, 2.25, 1.97), faden);
	ALPHA = (0.67 * faden + 0.69 * nebel) * leben * sqrt(mitte);
}
