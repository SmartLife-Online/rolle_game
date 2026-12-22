shader_type spatial;
// Geschwärztes, geschmiedetes Eisen mit Rost in den Vertiefungen und blankem
// Abrieb an den Kanten. INSTANCE_CUSTOM wie beim Stein, z ist die Hitze.
#include "res://spiel/raeume/raumrauschen.gdshaderinc"

uniform sampler2D farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform vec3 ton : source_color = vec3(0.16, 0.16, 0.18);
uniform vec3 glut : source_color = vec3(1.0, 0.2, 0.03);
uniform float rost = 0.35;
uniform float abrieb = 1.0; // blanke Kanten
uniform float glanz = 0.6;
// Für Netze ohne MultiMesh, etwa das Torgitter.
uniform float hitze = 0.0;
uniform float hitze_ab = 0.0;

#include "res://spiel/raeume/durchsicht.gdshaderinc"
#include "res://spiel/raeume/tiefendunst.gdshaderinc"

varying vec3 ort;
varying vec3 lot;
varying vec3 platz;
varying flat vec4 eigen;

void vertex() {
	ort = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	platz = VERTEX;
	lot = normalize(mat3(MODEL_MATRIX) * NORMAL);
	eigen = INSTANCE_CUSTOM;
}

void fragment() {
	if (durchsicht > 0.0 && !IN_SHADOW_PASS && verdeckt(ort, CAMERA_POSITION_WORLD, FRAGCOORD.xy)) {
		discard;
	}
	if (ort.y < -1.0 && !IN_SHADOW_PASS && versunken(ort, FRAGCOORD.xy)) {
		discard;
	}
	vec3 n = normalize(lot);
	vec3 b = abs(n);
	vec2 uv = b.y >= b.x && b.y >= b.z ? ort.xz : (b.x > b.z ? ort.zy : ort.xy);
	vec3 u = b.x > b.z && b.x > b.y ? vec3(0.0, 0.0, 1.0) : vec3(1.0, 0.0, 0.0);
	vec3 v = b.y >= b.x && b.y >= b.z ? vec3(0.0, 0.0, 1.0) : vec3(0.0, 1.0, 0.0);
	uv = uv * 0.8 + eigen.x * vec2(5.3, 2.9);
	vec3 bild = texture(farbe, uv).rgb;
	vec3 mass = texture(arm, uv).rgb;
	vec2 beule = texture(relief, uv).xy * 2.0 - 1.0;
	vec3 richtung = normalize(n + (u * beule.x + v * beule.y) * 0.8);
	float fleck = rauschen(uv * 5.0 + 3.0);
	float kante = COLOR.g;
	vec3 metall = ton * (0.6 + 0.8 * fleck) * (0.85 + 0.3 * COLOR.b);
	metall = mix(metall, bild * 0.62, rost * smoothstep(0.45, 0.8, fleck));
	metall += vec3(0.16, 0.165, 0.18) * kante * (0.35 + 0.65 * fleck) * abrieb;
	// Eine negative Helligkeit dunkelt das Bauteil ab, etwa in einer Nische.
	float matt = 1.0 + min(eigen.y, 0.0);
	ALBEDO = metall * matt;
	METALLIC = 0.35;
	ROUGHNESS = clamp(0.5 + 0.3 * mass.g - 0.2 * kante, 0.25, 1.0);
	SPECULAR = glanz * matt;
	NORMAL = normalize((VIEW_MATRIX * vec4(richtung, 0.0)).xyz);
	float heiss = eigen.z + hitze * smoothstep(hitze_ab - 0.35, hitze_ab + 0.25, platz.y);
	EMISSION = glut * heiss * (0.5 + 0.9 * fleck) * 2.2;
	float fern = im_dunst(ort);
	ALBEDO *= 1.0 - fern;
	SPECULAR *= 1.0 - fern;
	EMISSION = mix(EMISSION, tiefendunst, fern);
}
