shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

// Der schmale helle Kern hebt die anwachsende Linie auch von den
// roten Sprungflächen der Imps ab. Die Länge bestimmt der Gegner.
void fragment() {
	float rand = abs(UV.x * 2.0 - 1.0);
	float kern = 1.0 - smoothstep(0.16, 0.52, rand);
	ALBEDO = mix(vec3(1.4, 0.045, 0.004), vec3(2.2, 1.46, 0.43), kern);
	ALPHA = 1.0 - smoothstep(0.68, 1.0, rand);
}
