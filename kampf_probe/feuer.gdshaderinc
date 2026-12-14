float gitter(vec2 p) {
	vec3 a = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	a += dot(a, a.yzx + 33.33);
	return fract((a.x + a.y) * a.z);
}

float rauschen(vec2 p) {
	vec2 i = floor(p);
	vec2 t = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(gitter(i), gitter(i + vec2(1.0, 0.0)), t.x),
			mix(gitter(i + vec2(0.0, 1.0)), gitter(i + vec2(1.0)), t.x), t.y);
}
