// Steinplatten mit leicht wechselnder Farbe. Ohne Muster am Boden lässt sich
// Bewegung schlecht ablesen, deshalb hat selbst der Platzhalter Fugen.
shader_type spatial;

uniform vec3 farbe_hell : source_color = vec3(0.15, 0.13, 0.12);
uniform vec3 farbe_dunkel : source_color = vec3(0.08, 0.07, 0.07);
uniform vec3 farbe_fuge : source_color = vec3(0.02, 0.018, 0.018);
uniform float plattengroesse = 2.0;
uniform float fugenbreite = 0.035;

varying vec3 welt_position;

float zufall(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	welt_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = welt_position.xz / plattengroesse;
	// Jede zweite Reihe versetzt, wie gemauert.
	p.x += step(1.0, mod(floor(p.y), 2.0)) * 0.5;
	vec2 zelle = floor(p);
	vec2 innen = fract(p);
	vec3 platte = mix(farbe_dunkel, farbe_hell, zufall(zelle));
	float fuge = step(fugenbreite, innen.x) * step(fugenbreite, innen.y);
	ALBEDO = mix(farbe_fuge, platte, fuge);
	ROUGHNESS = 0.92;
}
