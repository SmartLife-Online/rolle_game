shader_type spatial;
// Vulkanstein für Mauern, Säulen und Fels. Jeder Stein nimmt einen anderen
// Ausschnitt der Textur, bestimmt durch INSTANCE_CUSTOM: x Versatz, y Helligkeit,
// z Glut in den Rissen, w Asche.
#include "res://spiel/raeume/raumrauschen.gdshaderinc"

uniform sampler2D farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform vec3 ton : source_color = vec3(0.33, 0.33, 0.36);
uniform vec3 asche : source_color = vec3(0.42, 0.41, 0.42);
uniform vec3 glut : source_color = vec3(1.0, 0.27, 0.05);
uniform float massstab = 0.36;
uniform float relieftiefe = 1.35;
#include "res://spiel/raeume/durchsicht.gdshaderinc"
#include "res://spiel/raeume/tiefendunst.gdshaderinc"

varying vec3 ort;
varying vec3 lot;
varying flat vec4 eigen;

void vertex() {
	ort = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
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
	vec2 uv;
	vec3 u;
	vec3 v;
	if (b.y >= b.x && b.y >= b.z) {
		uv = ort.xz; u = vec3(1.0, 0.0, 0.0); v = vec3(0.0, 0.0, 1.0);
	} else if (b.x > b.z) {
		uv = ort.zy; u = vec3(0.0, 0.0, 1.0); v = vec3(0.0, 1.0, 0.0);
	} else {
		uv = ort.xy; u = vec3(1.0, 0.0, 0.0); v = vec3(0.0, 1.0, 0.0);
	}
	uv = uv * massstab + eigen.x * vec2(7.31, 3.17);
	vec3 bild = texture(farbe, uv).rgb;
	vec3 mass = texture(arm, uv).rgb;
	vec2 beule = texture(relief, uv).xy * 2.0 - 1.0;
	vec3 richtung = normalize(n + (u * beule.x + v * beule.y) * relieftiefe);
	float hell = dot(bild, vec3(0.3, 0.5, 0.2));
	float grob = rauschen(uv * 3.1 + eigen.x * 9.0);
	float kante = COLOR.g;
	// Dunkle Vertiefungen, helle Bruchkanten, Asche auf allem, was oben liegt.
	vec3 stein = ton * (0.10 + 0.36 * pow(hell / 0.0126, 1.5)) * (0.72 + 0.56 * eigen.y) * (0.9 + 0.2 * COLOR.b);
	stein *= mix(0.42, 1.0, mass.r);
	stein += ton * kante * (0.16 + 0.34 * grob);
	float decke = smoothstep(0.55, 0.95, richtung.y) * smoothstep(0.62 - 0.5 * eigen.w, 0.92 - 0.3 * eigen.w, grob * 0.75 + 0.25 * mass.r);
	stein = mix(stein, asche * (0.55 + 0.5 * grob), decke * 0.62);
	ALBEDO = stein * COLOR.r;
	ROUGHNESS = clamp(0.62 + 0.36 * mass.g + 0.1 * decke - 0.12 * kante, 0.0, 1.0);
	SPECULAR = 0.42;
	AO = mix(0.5, 1.0, mass.r) * COLOR.r;
	NORMAL = normalize((VIEW_MATRIX * vec4(richtung, 0.0)).xyz);
	float riss = smoothstep(0.62, 0.2, mass.r + 0.35 * hell) + 0.5 * smoothstep(0.05, 0.02, hell);
	float atem = 0.82 + 0.18 * sin(TIME * 0.9 + eigen.x * 40.0);
	EMISSION = glut * (riss * eigen.z * 3.2 + eigen.z * eigen.z * 0.08) * atem * (1.0 - kante * 0.6);
	float fern = im_dunst(ort);
	ALBEDO *= 1.0 - fern;
	SPECULAR *= 1.0 - fern;
	EMISSION = mix(EMISSION, tiefendunst, fern);
}
