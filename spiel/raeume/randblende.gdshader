shader_type spatial;
// Unsichtbar und nur in der Tiefe vorhanden: Neben der Festung liegt kein Boden.
// Warnflächen, die über die Mauer hinausreichen, schwebten dort sonst über dem
// Abgrund. Liegt nach Nebel und Runen, vor allen Kampfeffekten.
render_mode unshaded, blend_mix, depth_draw_always, shadows_disabled, fog_disabled;

uniform vec2 halb = vec2(12.0, 8.0);
uniform vec4 ausgang = vec4(0.0); // hinten, vorn, links, rechts

varying vec3 ort;

void vertex() {
	ort = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 aus = abs(ort.xz) - halb;
	float tor_z = (ort.z < 0.0 ? ausgang.x : ausgang.y) * step(abs(ort.x), 2.4);
	float tor_x = (ort.x < 0.0 ? ausgang.z : ausgang.w) * step(abs(ort.z), 2.4);
	if (max(aus.x - 0.5 * tor_x, aus.y - 0.5 * tor_z) < 1.0) {
		discard;
	}
	ALBEDO = vec3(0.0);
	ALPHA = 0.0;
}
