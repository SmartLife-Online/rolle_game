shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled, shadows_disabled, fog_disabled;

instance uniform vec3 zustand = vec3(1.0, 1.0, 0.0);

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float y = abs(p.y);
	float x = abs(p.x);
	float elite = zustand.z;
	float rand = (x - 0.81) * 10.0 + y * 0.87;
	float glatt = max(fwidth(p.y) * 0.6, 0.02);
	float linse = max(y, rand - 0.39);
	float schatten = 1.0 - smoothstep(0.69 - glatt, 0.69 + glatt, linse);
	float fuellung = 1.0 - smoothstep(0.34 - glatt, 0.34 + glatt, max(y, rand));
	float kerbe = abs(x - 0.89) * 11.0 + y;
	float fassung = 1.0 - smoothstep(0.5 - glatt, 0.5 + glatt, linse);
	float zacke = 1.0 - smoothstep(0.76 - glatt, 0.76 + glatt, kerbe);
	float wert = clamp(p.x / 1.64 + 0.5, 0.0, 1.0);
	vec3 gold = mix(vec3(0.31, 0.155, 0.082), vec3(1.25, 0.64, 0.14), elite);
	vec3 innen = vec3(0.062, 0.014, 0.019);
	if (wert < zustand.y) {
		innen = vec3(1.38, 0.47, 0.105);
	}
	if (wert < zustand.x) {
		innen = vec3(0.81, 0.032, 0.028) * (1.0 - 0.88 * p.y);
	}
	vec3 rahmen = mix(vec3(0.012, 0.005, 0.008), gold * (0.72 - 0.51 * p.y), fassung);
	ALBEDO = mix(mix(rahmen, innen, fuellung), gold * (1.54 - kerbe), elite * zacke);
	ALPHA = max(schatten, zacke * elite);
}
