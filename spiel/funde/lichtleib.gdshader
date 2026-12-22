shader_type spatial;
render_mode blend_premul_alpha, unshaded, depth_draw_never, shadows_disabled, cull_disabled;

// Der Körper als Licht: dasselbe Bild wie loesung.gdshader am Ende des Lösens,
// auch auf den Rückseiten der Stoffe. Er deckt zuerst voll und wird mit
// `rest` durchscheinend, während sein Licht gleichmäßig verklingt.
uniform sampler2D bild : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform vec4 ton : source_color = vec4(1.0);
uniform bool eckfarbe = false;
uniform vec3 lichtfarbe : source_color = vec3(1.0, 0.9, 0.74);
uniform float rest = 1.0;

void fragment() {
	vec3 farbe = ton.rgb * texture(bild, UV).rgb * (eckfarbe ? COLOR.rgb : vec3(1.0));
	float kante = pow(1.0 - clamp(abs(dot(normalize(NORMAL), VIEW)), 0.0, 1.0), 2.0);
	ALBEDO = (farbe * lichtfarbe * 1.15 + lichtfarbe * (0.1 + 1.1 * kante)) * rest;
	ALPHA = rest * rest;
}
