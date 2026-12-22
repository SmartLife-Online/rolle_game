shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled;

// Dunkler Umriss, bei höherer Seltenheit mit einem Lichtsaum.
instance uniform float da = 1.0;
uniform vec3 farbe : source_color = vec3(0.01);
uniform float breite = 0.018;

void vertex() {
	VERTEX += CUSTOM0.xyz * breite * smoothstep(0.88, 1.0, da);
}

void fragment() {
	if (da < 0.88) discard;
	ALBEDO = farbe;
}
