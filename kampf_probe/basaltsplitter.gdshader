shader_type spatial;
render_mode cull_disabled;
#include "res://kampf_probe/feuer.gdshaderinc"
instance uniform float alter = 0.0;
uniform float dauer;
uniform float groesse;
varying float glut;
varying float ton;
varying vec2 ader;

void vertex() {
	vec3 v = INSTANCE_CUSTOM.xyz;
	float s = INSTANCE_CUSTOM.w;
	ader = vec2(VERTEX.x + VERTEX.z * 0.41, VERTEX.y - VERTEX.z * 0.61) + s * 2.15;
	float t = max(0.0, alter - 0.047 * s);
	float b = groesse * (0.43 + 0.76 * fract(17.16 * s));
	float boden = max(0.005, MODEL_MATRIX[3].y - b * 0.36);
	// Erste positive Nullstelle der Wurfparabel, danach ein kurzer gedämpfter Sprung.
	float wurzel = sqrt(v.y * v.y + 33.0 * boden);
	float kontakt = (v.y + wurzel) / 16.5;
	float nach = clamp(t - kontakt, 0.0, wurzel * 0.028);
	float flug = min(kontakt, t);
	vec3 weg = v * flug;
	weg.y -= 8.25 * flug * flug;
	weg.xz += v.xz * nach * 0.24;
	weg.y += nach * (0.231 * wurzel - 8.25 * nach);
	float w = 5.1 * s + (flug + nach * 0.52) * (4.6 + s * 6.1);
	vec3 achse = normalize(vec3(1.0, s, 0.42 - s));
	vec3 punkt = VERTEX * vec3(0.64 + s, 1.0, 0.73 + fract(41.8 * s));
	punkt = punkt * cos(w) + cross(achse, punkt) * sin(w) + achse * dot(achse, punkt) * (1.0 - cos(w));
	NORMAL = NORMAL * cos(w) + cross(achse, NORMAL) * sin(w) + achse * dot(achse, NORMAL) * (1.0 - cos(w));
	ton = 0.58 + 0.73 * fract(13.13 * s) + 0.2 * NORMAL.y;
	glut = max(0.0, -VERTEX.y) * (1.0 - smoothstep(0.04, 0.43, t));
	weg.y -= b * 1.8 * smoothstep(0.61 + 0.14 * s, 0.97, alter / dauer);
	VERTEX = punkt * b + weg;
}

void fragment() {
	float korn = 0.67 * rauschen(ader * 6.7) + 0.33 * rauschen(ader * 22.0);
	float fugen = smoothstep(0.036, 0.105, abs(korn - 0.53));
	ALBEDO = mix(vec3(0.043, 0.037, 0.047), vec3(0.164, 0.146, 0.158), korn) * ton * (0.44 + fugen * 0.67);
	ROUGHNESS = 0.87;
	EMISSION = vec3(2.4, 0.23, 0.016) * glut * (glut + (1.0 - fugen) * 0.74);
}
