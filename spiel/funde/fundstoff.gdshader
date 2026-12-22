shader_type spatial;
render_mode cull_disabled;

// Metall, Leder, Stein und Kristall der Fundstücke. COLOR.a ist Leuchten,
// UV enthält Metall und Rauheit. Eine erfundene Spiegelung hält Metall auch
// in den dunklen Räumen lesbar.
instance uniform float da = 1.0;
instance uniform float glanz = 0.0;
instance uniform float glut = 0.0;
uniform vec3 schein : source_color = vec3(1.0);
uniform float hoechstens = 6.0; // Leuchtgrenze, unter 1 bleibt der Hof aus
varying vec3 ort;

float gitter(vec3 p) {
	p = fract(p * 0.3183 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float korn(vec3 p) {
	vec3 i = floor(p);
	vec3 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(mix(gitter(i), gitter(i + vec3(1, 0, 0)), f.x), mix(gitter(i + vec3(0, 1, 0)), gitter(i + vec3(1, 1, 0)), f.x), f.y),
			mix(mix(gitter(i + vec3(0, 0, 1)), gitter(i + vec3(1, 0, 1)), f.x), mix(gitter(i + vec3(0, 1, 1)), gitter(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	ort = VERTEX;
}

void fragment() {
	float n = korn(ort * 9.0) * 0.6 + korn(ort * 27.0) * 0.4;
	float grenze = da * 1.25 - 0.12;
	float saum = 1.0;
	if (da < 0.999) {
		float hoehe = n * 0.7 + 0.3 * clamp(ort.y + 0.5, 0.0, 1.0);
		if (hoehe > grenze) discard;
		saum = smoothstep(0.0, 0.13, grenze - hoehe);
	}
	float metall = UV.x;
	float rau = clamp(UV.y + (n - 0.5) * 0.25, 0.08, 1.0);
	vec3 farbe = COLOR.rgb * (0.82 + 0.36 * n);
	// An Kanten kann die gemittelte Senkrechte verschwinden.
	vec3 senk = dot(NORMAL, NORMAL) > 0.25 ? normalize(NORMAL) : VIEW;
	NORMAL = senk;
	vec3 r = reflect(-VIEW, senk);
	float himmel = smoothstep(-0.35, 0.95, r.y);
	vec3 spiegel = mix(vec3(0.05, 0.04, 0.06), vec3(0.62, 0.6, 0.7), himmel);
	spiegel += vec3(1.5, 1.35, 1.2) * pow(max(0.0, dot(r, normalize(vec3(-0.45, 0.62, 0.64)))), mix(60.0, 5.0, rau)) * (1.15 - rau);
	spiegel += vec3(0.5, 0.42, 0.55) * smoothstep(0.1, 0.0, abs(r.y + 0.08)) * (1.0 - rau);
	float lauf = ort.x * 0.7 + ort.y - 2.4 * glanz + 1.2;
	float band = exp(-90.0 * lauf * lauf) * step(0.001, glanz) * step(glanz, 0.999);
	float kante = pow(1.0 - clamp(abs(dot(senk, VIEW)), 0.0, 1.0), 3.0);
	ALBEDO = farbe * mix(0.95, 0.5, metall);
	METALLIC = metall * 0.75;
	// Glatter würde der Reflex der Fundlampe für ein einzelnes Bild überstrahlen.
	ROUGHNESS = max(rau, 0.42);
	// Metall: tiefe, satte Schatten, helle Kanten
	// Seitenlicht trennt die Flanken einer Klinge am Grat.
	float flanke = smoothstep(-0.15, 0.85, dot(senk, normalize(vec3(-0.78, 0.42, 0.36))));
	spiegel = spiegel * mix(0.6, 1.3, flanke) + vec3(0.4, 0.4, 0.44) * pow(flanke, 3.0) * (1.0 - rau);
	// Gestaucht, damit helle Platten Zeichnung behalten und Klingen nicht absaufen
	spiegel = 1.2 * pow(1.2 * spiegel / (spiegel + 0.62) + vec3(0.05), vec3(1.7));
	float licht = clamp(dot(spiegel, vec3(0.4)), 0.0, 1.0);
	vec3 metallton = mix(farbe * farbe * 0.55, mix(farbe, vec3(1.0), 0.25 * licht), smoothstep(0.12, 0.7, licht));
	EMISSION = mix(farbe * spiegel * 0.14, metallton * spiegel * 1.15, metall);
	// Edelstein: Die Schliffflächen fangen das Licht verschieden.
	float schliff = pow(0.5 + 0.5 * sin(dot(senk, vec3(11.0, 17.0, 5.0)) + TIME * 1.3), 3.0);
	float tafel = pow(max(0.0, dot(senk, normalize(vec3(-0.5, 0.7, 0.5)))), 6.0);
	EMISSION += COLOR.rgb * COLOR.a * (0.16 + 1.25 * schliff) + mix(COLOR.rgb, vec3(1.0), 0.5) * COLOR.a * tafel * 0.9;
	EMISSION += schein * (kante * 0.32 + band * 1.6 * (0.3 + metall));
	EMISSION += mix(schein * 3.2, vec3(0.0), saum) + schein * glut * 2.2;
	EMISSION = clamp(EMISSION, vec3(0.0), vec3(hoechstens));
}
