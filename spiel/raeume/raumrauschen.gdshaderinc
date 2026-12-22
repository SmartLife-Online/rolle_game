// Gemeinsames Rauschen der Höllenräume.
float gitter(vec2 p) {
	vec3 a = fract(p.xyx * vec3(0.1031, 0.1030, 0.0973));
	a += dot(a, a.yzx + 33.33);
	return fract((a.x + a.y) * a.z);
}

vec2 gitter2(vec2 p) {
	return vec2(gitter(p), gitter(p + 57.31));
}

float rauschen(vec2 p) {
	vec2 i = floor(p);
	vec2 t = fract(p);
	t = t * t * (3.0 - 2.0 * t);
	return mix(mix(gitter(i), gitter(i + vec2(1.0, 0.0)), t.x),
			mix(gitter(i + vec2(0.0, 1.0)), gitter(i + vec2(1.0)), t.x), t.y);
}

float wolken(vec2 p) {
	return 0.54 * rauschen(p) + 0.28 * rauschen(p * 2.07 + 11.3) + 0.18 * rauschen(p * 4.13 + 5.9);
}

float gitter3(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.zyx + 31.32);
	return fract((p.x + p.y) * p.z);
}

float rauschen3(vec3 p) {
	vec3 i = floor(p);
	vec3 t = fract(p);
	t = t * t * (3.0 - 2.0 * t);
	vec4 a = vec4(gitter3(i), gitter3(i + vec3(1, 0, 0)), gitter3(i + vec3(0, 1, 0)), gitter3(i + vec3(1, 1, 0)));
	vec4 b = vec4(gitter3(i + vec3(0, 0, 1)), gitter3(i + vec3(1, 0, 1)), gitter3(i + vec3(0, 1, 1)), gitter3(i + vec3(1, 1, 1)));
	vec4 c = mix(a, b, t.z);
	vec2 d = mix(c.xz, c.yw, t.x);
	return mix(d.x, d.y, t.y);
}
