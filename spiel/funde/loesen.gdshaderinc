// Das Verwehen der Geister, für Körper und Rüstung gleich.
float loes_wuerfel(vec3 q) {
	q = fract(q * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float loes_wolke(vec3 q) {
	vec3 i = floor(q);
	vec3 f = smoothstep(0.0, 1.0, fract(q));
	return mix(mix(mix(loes_wuerfel(i), loes_wuerfel(i + vec3(1, 0, 0)), f.x), mix(loes_wuerfel(i + vec3(0, 1, 0)), loes_wuerfel(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(loes_wuerfel(i + vec3(0, 0, 1)), loes_wuerfel(i + vec3(1, 0, 1)), f.x), mix(loes_wuerfel(i + vec3(0, 1, 1)), loes_wuerfel(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

// Rest des Geistes an dieser Stelle, unter 0 ist er verweht. Große Flocken
// ziehen am Körper hoch. Füße und Waden gehen zuerst und ganz.
float loes_rest(vec3 q, float weg) {
	vec3 zug = q - vec3(0.0, weg * 0.4, 0.0);
	float n = 0.7 * loes_wolke(zug * 8.0 + 40.0) + 0.3 * loes_wolke(zug * 17.0 + 90.0);
	return smoothstep(0.18, 0.82, n) * 0.72 + 0.28 * clamp(q.y / 1.9, 0.0, 1.0) - weg * (1.04 + 1.5 * smoothstep(0.75, 0.0, q.y)) + 0.02;
}
