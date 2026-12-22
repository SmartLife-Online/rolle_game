shader_type spatial;
// Eingelassene Runen, schwach vom Dunst der Tiefe erhellt.
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, cull_disabled;
#include "res://spiel/raeume/raumrauschen.gdshaderinc"
uniform vec3 licht : source_color = vec3(0.30, 0.72, 0.74);
uniform float staerke = 0.8;
varying flat float saat;
void vertex() {
	saat = INSTANCE_CUSTOM.x;
}
float strich(vec2 p, vec2 a, vec2 b) {
	vec2 ab = b - a;
	return length(p - a - ab * clamp(dot(p - a, ab) / dot(ab, ab), 0.0, 1.0));
}
void fragment() {
	vec2 uv = COLOR.rg;
	float feld = floor(uv.y * 5.0);
	vec2 p = vec2(uv.x * 2.0 - 1.0, fract(uv.y * 5.0) * 2.0 - 1.0) * vec2(0.8, 1.25);
	vec2 z = gitter2(vec2(feld, saat * 71.0));
	float d = strich(p, vec2(0.0, -0.9), vec2(0.0, 0.9));
	d = min(d, strich(p, vec2(0.0, 0.8 * z.x), vec2(0.6 * sign(z.y - 0.5), 0.8 * z.x - 0.55)));
	d = min(d, strich(p, vec2(0.0, -0.7 * z.y), vec2(-0.6, 0.6 - z.x)));
	float linie = 1.0 - smoothstep(0.06, 0.15, d);
	float hof = 1.0 - smoothstep(0.0, 0.75, d);
	float atem = 0.55 + 0.45 * sin(TIME * 0.8 - uv.y * 3.0 + saat * 30.0);
	ALBEDO = licht * (linie * 1.2 + hof * hof * 0.10) * staerke * (0.45 + 0.55 * atem);
}
