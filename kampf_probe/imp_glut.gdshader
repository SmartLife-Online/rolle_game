shader_type spatial;

uniform sampler2D haut : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D oberflaeche : filter_linear_mipmap_anisotropic;
uniform sampler2D risse : source_color, filter_linear_mipmap_anisotropic;
uniform bool horn_und_augen;

// Beide Materialien desselben Imps verwenden dieselbe Zeit, Spannung und Restglut.
instance uniform vec3 imp_glut : instance_index(0) = vec3(0.0, 0.0, 1.0);
instance uniform float trefferglut : instance_index(1) = 0.0;
instance uniform float zerfall : instance_index(2) = 0.0;
varying float flackern;

#include "res://kampf_probe/feuer.gdshaderinc"

void vertex() {
	// Breite, gegeneinander versetzte Lichtwellen in den vorhandenen Rissen.
	float t = imp_glut.x;
	flackern = 0.22 * sin(9.0 * t + dot(VERTEX, vec3(8.0, 11.0, -4.0)))
			+ 0.13 * sin(15.0 * t + dot(VERTEX, vec3(-12.0, 5.0, 8.0)));
}

void fragment() {
	ALBEDO = texture(haut, UV).rgb;
	NORMAL_MAP = texture(relief, UV).rgb;
	if (horn_und_augen) {
		ALBEDO *= COLOR.rgb;
		NORMAL_MAP_DEPTH = 0.67;
		METALLIC = 0.077;
		ROUGHNESS = 0.57;
	} else {
		vec2 werte = texture(oberflaeche, UV).gb;
		ROUGHNESS = werte.x;
		METALLIC = werte.y;
	}

	vec3 feuer = texture(risse, horn_und_augen ? UV2 : UV).rgb;
	float energie = horn_und_augen ? 5.4 : 2.28;
	float staerke = 1.0 + flackern * (horn_und_augen ? 0.38 : 1.0);
	// Beim Ausholen geht das unruhige Glimmen in ein gemeinsames Aufleuchten über.
	EMISSION = feuer * energie * mix(staerke, 2.15, imp_glut.y) * imp_glut.z;
	EMISSION += feuer * vec3(14.0, 22.0, 9.0) * trefferglut;
	if (zerfall > 0.0) {
		float korn = 0.56 * rauschen(UV * 63.0) + 0.32 * rauschen(UV * 158.0);
		float rand = 1.0 - korn - zerfall;
		if (rand < 0.0) {
			discard;
		}
		ALBEDO *= smoothstep(0.0, 0.23, rand);
		EMISSION += vec3(3.92, 0.74, 0.037) * (1.0 - smoothstep(0.0, 0.084, rand));
	}
}
