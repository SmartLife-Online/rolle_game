shader_type spatial;
render_mode cull_disabled;
#include "res://kampf_probe/feuer.gdshaderinc"

uniform sampler2D haut : source_color, hint_default_white;
uniform sampler2D relief : hint_normal;
uniform sampler2D risse : source_color, hint_default_black;
uniform sampler2D stoff : hint_default_white;
uniform vec3 grund : source_color;
uniform bool farben;
uniform float staerke;
instance uniform float zerfall = 0.0;
varying vec3 ort;

void vertex() {
	ort = VERTEX;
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
