shader_type spatial;
// Weicher Staubballen, immer zur Kamera gedreht. COLOR.a kommt vom Partikel.
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled, cull_disabled;
#include "res://spiel/raeume/raumrauschen.gdshaderinc"
uniform vec3 dunst : source_color = vec3(0.26, 0.25, 0.26);
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0]), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1]), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	float n = wolken(UV * 3.1 + COLOR.r * 17.0);
	float r = length(UV - 0.5) * 2.0;
	ALBEDO = dunst;
	ALPHA = COLOR.a * smoothstep(1.0, 0.25, r + (n - 0.5) * 0.9);
}
