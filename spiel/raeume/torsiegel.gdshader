shader_type spatial;
// Runenscheibe am Torgitter. `sperre` 1 glüht rot, 0 ist erloschen.
render_mode cull_back;
#include "res://spiel/raeume/raumrauschen.gdshaderinc"
uniform vec3 rot : source_color = vec3(1.0, 0.05, 0.02);
instance uniform float sperre = 1.0;
varying vec2 lage;
void vertex() {
	lage = vec2(VERTEX.x, -VERTEX.z);
}
float linie(float d, float b) {
	return 1.0 - smoothstep(b * 0.5, b, abs(d));
}
void fragment() {
	float r = length(lage) / 0.36;
	float w = atan(lage.y, lage.x);
	float z = linie(r - 0.86, 0.07) + linie(r - 0.62, 0.05);
	float s = 6.2831853 / 9.0;
	float a = mod(w, s) - s * 0.5;
	z += linie(a * r + 0.16 * (r - 0.74), 0.05) * step(0.62, r) * step(r, 0.86);
	vec2 p = lage / 0.36;
	// Hörnerzeichen
	z += linie(length(p - vec2(0.0, 0.22)) - 0.33, 0.08) * step(p.y, 0.24);
	z += linie(p.x, 0.07) * step(-0.46, p.y) * step(p.y, -0.08);
	z = clamp(z, 0.0, 1.0);
	float puls = 0.8 + 0.2 * sin(TIME * 2.6);
	float korn = rauschen(lage * 24.0);
	ALBEDO = vec3(0.05, 0.046, 0.05) * (0.6 + 0.7 * korn) * (1.0 - 0.6 * z);
	METALLIC = 0.3;
	ROUGHNESS = 0.6;
	EMISSION = rot * (z * 1.7 + 0.05 * (1.0 - r)) * sperre * puls + vec3(0.03, 0.012, 0.01) * z;
}
