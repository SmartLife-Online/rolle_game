shader_type canvas_item;
render_mode unshaded;

void fragment() {
	vec2 p = abs(UV*2.0-1.0);
	float ecke = pow(p.x,5.0)+pow(p.y,5.0);
	float rand = smoothstep(0.12,1.4,ecke);
	COLOR = vec4(vec3(0.85,0.038,0.012),COLOR.a*rand);
}
