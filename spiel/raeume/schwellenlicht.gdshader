shader_type spatial;
// Fahles Licht, das durch einen offenen Ausgang über die Schwelle fällt.
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
#include "res://spiel/raeume/raumrauschen.gdshaderinc"
uniform vec3 licht : source_color = vec3(0.45, 0.80, 0.82);
instance uniform float offen = 0.0;
varying vec2 p;
void vertex() {
	p = VERTEX.xz;
}
void fragment() {
	// x quer zum Durchgang, z von außen (+) nach innen (−).
	float tief = pow(smoothstep(-2.6, 0.5, p.y), 1.6) * (1.0 - smoothstep(1.4, 2.4, p.y));
	float breit = 1.0 - smoothstep(0.35, 1.65 - 0.10 * p.y, abs(p.x));
	float schwade = 0.72 + 0.45 * (rauschen(p * 1.6 + vec2(TIME * 0.2, -TIME * 0.5)) - 0.5);
	ALBEDO = licht * tief * breit * schwade * 0.085 * offen;
}
