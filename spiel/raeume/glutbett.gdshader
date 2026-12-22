shader_type spatial;
// Kohlen und Schmelze: dunkle Kruste, darunter atmende Glut.
#include "res://spiel/raeume/raumrauschen.gdshaderinc"
#include "res://spiel/raeume/durchsicht.gdshaderinc"
#include "res://spiel/raeume/tiefendunst.gdshaderinc"
uniform vec3 glut : source_color = vec3(1.0, 0.26, 0.04);
// 1 legt eine dunkle Kruste auf alles, was nach oben zeigt.
uniform float kruste = 0.0;
varying vec3 ort;
varying vec3 lot;
void vertex() {
	ort = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	lot = normalize(mat3(MODEL_MATRIX) * NORMAL);
}
void fragment() {
	if (durchsicht > 0.0 && verdeckt(ort, CAMERA_POSITION_WORLD, FRAGCOORD.xy)) {
		discard;
	}
	if (ort.y < -1.0 && versunken(ort, FRAGCOORD.xy)) {
		discard;
	}
	float n = rauschen3(ort * 9.0);
	float atem = rauschen3(ort * 4.0 + vec3(0.0, -TIME * 0.45, 0.0));
	float heiss = smoothstep(0.30, 0.78, n * 0.55 + atem * 0.6);
	float decke = kruste * smoothstep(0.05, 0.55, lot.y + 0.5 * (n - 0.5));
	heiss *= 1.0 - 0.94 * decke;
	ALBEDO = mix(vec3(0.045, 0.036, 0.034), vec3(0.02), heiss) * (1.0 - 0.6 * decke);
	ROUGHNESS = 0.95;
	EMISSION = mix(glut * vec3(0.30, 0.05, 0.02), glut * vec3(1.5, 1.45, 1.2), heiss) * (0.35 + 2.7 * heiss) * (1.0 - 0.9 * decke);
	EMISSION = mix(EMISSION, tiefendunst, im_dunst(ort));
}
