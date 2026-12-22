shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;
// Die Frist des Konters als Ring am Boden: Der goldene Bogen läuft ab, beim
// Gelingen der Parade springt ein heller Reif nach außen.

uniform float anteil = 0.0;
uniform float blitz = 0.0;
uniform float deckung = 0.0;

const float TAU_HALB = 3.14159265;

float reif(float r, float ort, float halb, float w) {
	return 1.0 - smoothstep(halb - w, halb + w, abs(r - ort));
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float w = max(fwidth(r), 0.002);
	// Beginnt oben im Bild und läuft von beiden Seiten gleich nach unten ab.
	float winkel = abs(atan(p.x, -p.y)) / TAU_HALB;
	float bogen = 1.0 - smoothstep(anteil - 0.012, anteil + 0.012, winkel);
	float dunkel = reif(r, 0.62, 0.062, w);
	float gold = reif(r, 0.62, 0.036, w) * bogen;
	float schein = exp(-abs(r - 0.62) / 0.07) * bogen * 0.35;
	float welle = reif(r, mix(0.95, 0.62, blitz), 0.03 * blitz + 0.004, w * 2.0) * blitz;
	vec3 ton = vec3(0.02, 0.012, 0.01);
	float voll = dunkel * 0.72;
	ton = mix(ton, vec3(1.35, 0.78, 0.2), max(gold, schein));
	voll = max(voll, max(gold, schein));
	ton = mix(ton, vec3(1.8, 1.45, 0.8), welle);
	voll = max(voll, welle);
	ALBEDO = ton + vec3(0.9, 0.7, 0.3) * blitz * gold;
	ALPHA = voll * deckung;
}
