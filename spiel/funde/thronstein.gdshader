shader_type spatial;
render_mode fog_disabled;

// Behauener Stein der Thronhalle. Die Texturen sind dieselben wie in den
// Räumen der Hölle, ohne sie bleibt der Stein glatt. Ton je Fläche in COLOR.
uniform sampler2D farbe : source_color, filter_linear_mipmap_anisotropic, repeat_enable, hint_default_white;
uniform sampler2D relief : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm : filter_linear_mipmap, repeat_enable, hint_default_white;
uniform float textur = 0.0;
varying vec3 ort;
varying vec3 lot;

void vertex() {
	ort = VERTEX;
	lot = NORMAL;
}

void fragment() {
	vec3 n = normalize(lot);
	vec3 b = abs(n);
	vec2 uv;
	vec3 u = vec3(1.0, 0.0, 0.0);
	vec3 v = vec3(0.0, 1.0, 0.0);
	if (b.y >= b.x && b.y >= b.z) {
		uv = ort.xz; v = vec3(0.0, 0.0, 1.0);
	} else if (b.x > b.z) {
		uv = ort.zy; u = vec3(0.0, 0.0, 1.0);
	} else {
		uv = ort.xy;
	}
	uv = uv * 0.42 + n.xz * 0.31;
	vec3 mass = mix(vec3(1.0, 0.5, 0.0), texture(arm, uv).rgb, textur);
	vec2 beule = (texture(relief, uv).xy * 2.0 - 1.0) * textur;
	vec3 richtung = normalize(n + (u * beule.x + v * beule.y) * 1.2);
	float hell = mix(1.0, 0.3 + 0.75 * pow(dot(texture(farbe, uv).rgb, vec3(0.3, 0.5, 0.2)) / 0.0126, 1.2), textur);
	// Fugen zwischen den Blöcken
	vec2 block = b.y > 0.7 ? ort.xz / vec2(1.6, 1.2) : vec2(ort.x + ort.z, ort.y) / vec2(1.5, 0.75);
	block.x += 0.5 * mod(floor(block.y), 2.0);
	vec2 fuge = abs(fract(block) - 0.5);
	float spalt = smoothstep(0.478, 0.494, max(fuge.x * 0.99, fuge.y * 0.985));
	ALBEDO = COLOR.rgb * clamp(hell, 0.25, 2.2) * mix(0.5, 1.0, mass.r) * (1.0 - 0.72 * spalt) * 1.5;
	ROUGHNESS = clamp(0.5 + 0.4 * mass.g, 0.0, 1.0);
	SPECULAR = 0.4;
	AO = mix(0.5, 1.0, mass.r);
	NORMAL = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(richtung, 0.0)).xyz);
}
