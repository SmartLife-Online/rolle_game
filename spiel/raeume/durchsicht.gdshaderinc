// Was den Helden vor der Kamera verdeckt, wird gerastert durchscheinend.
// Der Schatten bleibt vollständig.
uniform vec3 held = vec3(0.0, -100.0, 0.0);
uniform float durchsicht = 0.0;

bool verdeckt(vec3 ort, vec3 kamera, vec2 pixel) {
	vec3 blick = held + vec3(0.0, 0.85, 0.0) - kamera;
	float weit = length(blick);
	blick /= weit;
	float vor = dot(ort - kamera, blick);
	float ab = length(ort - kamera - blick * vor);
	float fenster = (1.0 - smoothstep(0.62, 1.15, ab)) * smoothstep(0.3, 0.7, weit - vor) * durchsicht;
	float muster = fract(52.9829189 * fract(dot(floor(pixel), vec2(0.06711056, 0.00583715))));
	return muster < fenster * 0.85;
}
