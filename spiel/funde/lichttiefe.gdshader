shader_type spatial;
render_mode unshaded, depth_draw_always, shadows_disabled, cull_disabled;

// Schreibt nur die Tiefe des Lichtkörpers.
void fragment() {
	ALBEDO = vec3(0.0);
	ALPHA = 0.0;
}
