shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "feuer.gdshaderinc"

uniform float vergehen = 0.0;
varying float entlang;

void vertex() {
	// Nur die Breite zur Kamera drehen. Die Endpunkte auf der lokalen
	// Y-Achse bleiben an der Hand und am Einschlag.
	entlang = VERTEX.y;
	vec2 achse = MODELVIEW_MATRIX[1].xy;
	if (length(achse) > 0.001) {
		MODELVIEW_MATRIX[0] = vec4(normalize(vec2(achse.y, -achse.x)), 0.0, 0.0);
	}
}

void fragment() {
	float quer = 2.0 * UV.x - 1.0;
	vec2 p = vec2(entlang * 2.4 - vergehen * 5.0, quer * 3.2);
	float flamme = 0.6 * rauschen(p) + 0.27 * rauschen(2.3 * p) + 0.13 * rauschen(5.1 * p);
	float breite = 0.17 + 0.83 * smoothstep(0.0, 0.10, 1.0 - UV.y);
	float d = abs(quer / breite + 0.08 * sin(entlang * 6.0 - vergehen * 18.0));
	float hitze = 0.44 + flamme * 0.82 - d - 0.38 * vergehen;
	vec3 rot = vec3(1.15, 0.024, 0.001);
	vec3 gold = vec3(2.5, 0.43, 0.008);
	ALBEDO = mix(mix(rot, gold, smoothstep(0.28, 0.68, hitze)),
			vec3(3.0, 1.8, 0.53), smoothstep(0.70, 0.97, hitze));
	ALPHA = smoothstep(0.22, 0.56, hitze) * (1.0 - vergehen);
}
