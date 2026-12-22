shader_type canvas_item;
// Das letzte Bild des verlassenen Raums zieht in Laufrichtung vorbei und
// verglimmt vom Helden aus. Es liegt unter der Anzeige.
#include "res://spiel/raeume/raumrauschen.gdshaderinc"
uniform float lauf = 0.0;
uniform vec2 zug = vec2(0.0);
uniform float seitenverhaeltnis = 1.7778;
uniform vec3 glut : source_color = vec3(1.0, 0.42, 0.12);
void fragment() {
	vec2 uv = SCREEN_UV - zug * lauf;
	vec4 bild = texture(TEXTURE, uv);
	vec2 q = (SCREEN_UV - vec2(0.5, 0.49)) * vec2(seitenverhaeltnis, 1.0);
	float n = wolken(q * 5.0 + 3.0) * 0.6 + wolken(q * 15.0) * 0.4;
	float feld = length(q) * 0.72 + (n - 0.5) * 0.55;
	float front = mix(-0.25, 1.35, lauf);
	float alt = smoothstep(front - 0.02, front + 0.20, feld);
	float rand = smoothstep(front - 0.06, front + 0.02, feld) * (1.0 - smoothstep(front + 0.02, front + 0.13, feld));
	float drin = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
	float deckt = alt * (1.0 - smoothstep(0.55, 1.0, lauf));
	// Feuer verglimmt rot. Bloßes Ausblenden mischte es mit dem kühlen Stein zu Grün.
	float warm = smoothstep(0.08, 0.45, bild.r - bild.b);
	bild.rgb *= mix(vec3(1.0), vec3(0.85, 0.30, 0.10), warm * (1.0 - deckt));
	COLOR = vec4(bild.rgb + glut * rand * 0.10, deckt * drin);
}
