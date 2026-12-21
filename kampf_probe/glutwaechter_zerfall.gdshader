shader_type spatial;

#include "res://kampf_probe/feuer.gdshaderinc"

uniform sampler2D panzer : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic;
uniform sampler2D oberflaeche : filter_linear_mipmap_anisotropic;
uniform sampler2D risse : source_color, filter_linear_mipmap_anisotropic;
uniform float zerfall = 0.0;
varying vec3 ort;

void vertex() {
	ort = VERTEX;
}

void fragment() {
	vec3 feuer = texture(risse, UV).rgb;
	vec2 stoff = texture(oberflaeche, UV).gb;
	float glut = max(feuer.r, max(feuer.g, feuer.b));
	// Erst brechen die heißen Risse und die Spitzen der Schwingen auf.
	float korn = 0.68 * rauschen(UV * 46.0) + 0.32 * rauschen(UV * 127.0);
	float hoehe = clamp(ort.y * 1.65 + length(ort.xz) * 0.37, 0.0, 1.0);
	float rand = 1.08 - (0.43 * korn + 0.43 * hoehe + 0.12 * glut) - zerfall;
	if (rand < 0.0) {
		discard;
	}
	float saum = 1.0 - smoothstep(0.0, 0.065, rand);
	float asche = smoothstep(0.02, 0.22, rand);
	ALBEDO = texture(panzer, UV).rgb * mix(0.26, 1.0, asche);
	NORMAL_MAP = texture(relief, UV).rgb;
	NORMAL_MAP_DEPTH = 1.32;
	ROUGHNESS = stoff.x * 0.93;
	METALLIC = stoff.y * 0.8;
	EMISSION = feuer * vec3(4.5, 4.15, 3.38) * (1.0 + 1.8 * zerfall)
			+ vec3(4.75, 0.76, 0.053) * saum * (0.45 + korn);
}

