shader_type canvas_item;
render_mode unshaded;
// Nach dem Einsatz tritt die Welt zurück: dunkel, zum Rand hin mehr, mit
// einem Hauch der Farbe des Ergebnisses.

uniform vec3 akzent = vec3(1.0, 0.6, 0.2);

void fragment() {
	vec2 q = (UV - vec2(0.5, 0.42)) * vec2(1.7, 1.5);
	float rand = smoothstep(0.15, 1.05, length(q));
	vec3 ton = akzent * mix(0.012, 0.055, rand);
	COLOR = vec4(ton, mix(0.42, 0.86, rand) * COLOR.a);
}
