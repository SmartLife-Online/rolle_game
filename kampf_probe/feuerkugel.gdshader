shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "feuer.gdshaderinc"

// Der Hexer steuert auch das Flackern mit seiner Wirkzeit. Bei einem
// Trefferstopp bleibt das Feuer mit der Hand stehen.
instance uniform float wirkzeit = 0.0;

void vertex() {
	// Kameraparallele Fläche, deren Maßstab das Wachstum der Kugel vorgibt.
	float s = length(MODEL_MATRIX[0].xyz);
	MODELVIEW_MATRIX = mat4(vec4(s, 0.0, 0.0, 0.0), vec4(0.0, s, 0.0, 0.0),
			vec4(0.0, 0.0, s, 0.0), MODELVIEW_MATRIX[3]);
}

void fragment() {
	// Eine Einheit im Bild entspricht dem Radius des hellen Kerns.
	vec2 p = vec2(UV.x - 0.5, 0.5 - UV.y) * 6.0;
	float t = wirkzeit * 2.8;
	float r = length(p);
	float winkel = 1.5 * r - t;
	vec2 wirbel = mat2(vec2(cos(winkel), sin(winkel)), vec2(-sin(winkel), cos(winkel))) * p;
	float adern = 0.70 * rauschen(wirbel * 2.6 + t * 0.35) + 0.30 * rauschen(wirbel * 7.3);
	float kern = 1.0 - smoothstep(0.44, 1.03, r + 0.32 * (adern - 0.5));

	// Aufsteigende Zungen um den wirbelnden Kern. Der heiße Saum reißt
	// zuerst auf der Oberseite auf.
	vec2 q = p * vec2(2.4, 1.35) - vec2(0.0, t * 1.9);
	q.x += 1.6 * (rauschen(q * 0.72) - 0.5);
	float feuer = 0.55 * rauschen(q) + 0.30 * rauschen(q * 2.13) + 0.15 * rauschen(q * 4.7);
	float aussen = length(vec2(p.x, min(p.y, p.y * 0.54)));
	float zunge = smoothstep(0.09, 0.54, feuer * 1.21 + 0.45 - aussen * 0.72);
	float rand = (1.0 - smoothstep(2.35, 2.94, r)) * zunge;
	float hitze = clamp(kern * (0.18 + 0.76 * adern) + rand * 0.40, 0.0, 1.0);
	vec3 farbe = mix(vec3(0.94, 0.007, 0.001), vec3(1.9, 0.15, 0.004), smoothstep(0.1, 0.62, hitze));
	farbe = mix(farbe, vec3(3.2, 1.55, 0.33), smoothstep(0.68, 1.0, hitze));
	ALBEDO = farbe;
	ALPHA = clamp(kern + rand + 0.28 * exp(-1.65 * r * r), 0.0, 1.0);
}
