// Unter der Festung verschwindet alles mit der Höhe weich im Dunst. Kein
// Bauteil zeigt dort ein Ende.
uniform vec3 tiefendunst : source_color = vec3(0.03, 0.058, 0.064);
uniform float luft = 0.0; // Dunst zwischen Kamera und fernen Teilen

float im_dunst(vec3 ort) {
	float n = rauschen(ort.xz * 0.35 + vec2(TIME * 0.10, -TIME * 0.06));
	return max(luft, smoothstep(-0.6, -3.5, ort.y + 1.5 * (n - 0.5)));
}

// Weiter unten löst sich das Bauteil Bildpunkt für Bildpunkt auf. So laufen auch
// die Glutadern und Schwaden dahinter ohne Umriss weiter.
bool versunken(vec3 ort, vec2 bildpunkt) {
	float n = rauschen(ort.xz * 0.35 + vec2(TIME * 0.10, -TIME * 0.06));
	float raster = fract(52.9829189 * fract(dot(floor(bildpunkt), vec2(0.06711056, 0.00583715))));
	return smoothstep(-2.7, -5.4, ort.y + 1.5 * (n - 0.5)) > 0.01 + 0.98 * raster;
}
