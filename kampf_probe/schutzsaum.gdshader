shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;

uniform float schutz;

void vertex() {
	VERTEX += NORMAL*0.007*schutz;
}

void fragment() {
	float rand = pow(1.0-abs(dot(normalize(NORMAL),normalize(VIEW))),2.1);
	ALBEDO = vec3(0.38,0.81,1.0)*(rand*2.25+0.045);
	ALPHA = schutz;
}
