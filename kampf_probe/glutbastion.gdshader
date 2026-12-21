shader_type spatial;
render_mode unshaded, blend_mix, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform float zeit;
uniform float rest;
uniform float aufprall;
uniform vec3 richtung;
varying vec3 punkt;

void vertex() {
	punkt = VERTEX;
}

void fragment() {
	// Sechs gewölbte, an Glutwacht angelehnte Schilde. Offen an Kopf und Füßen.
	float az = atan(punkt.z,punkt.x);
	float x = abs(fract(az*0.95493 + zeit*0.084)-0.5)*2.0;
	float y = punkt.y;
	float hoch = smoothstep(-0.15,0.2,zeit);
	float nieder = smoothstep(0.0,0.62,rest);
	float last = 1.0-smoothstep(0.0,1.0,rest);
	float kamm = 0.60+0.20*pow(1.0-x,2.0)-0.53*(1.0-nieder)-0.6*(1.0-hoch);
	float fuss = -0.91+0.37*pow(x,0.83);
	float d = min(0.92-x,min(kamm-y,y-fuss));
	float licht = 0.74+0.26*cos(az*3.0-zeit*3.7);
	float stoss = aufprall*pow(max(0.0,dot(normalize(punkt),richtung)),4.0);
	float linie = exp(-65.0*abs(d));
	float innen = smoothstep(0.0,0.05,d);
	float rille = exp(-85.0*abs(d-0.085))*innen;
	float fluss = pow(max(0.0,cos(y*6.0-zeit*5.0-az*3.0)),6.0);
	float saum = 1.0-abs(dot(normalize(NORMAL),normalize(VIEW)));
	float b = (0.25+saum*saum)+stoss*2.5;
	vec3 kalt = vec3(0.26,0.76,1.0);
	vec3 gold = vec3(1.,0.38,0.066);
	vec3 rand = mix(kalt,gold,last*0.85);
	float bruch = smoothstep(0.0,0.14,rest)*(1.0-last*0.35);
	vec3 feld = rand*(linie*(1.5+fluss)+0.4*exp(-14.0*abs(d))+(0.075+fluss*0.13)*innen);
	vec3 ader = gold*(rille*(0.6+fluss)+exp(-24.0*x)*innen*(0.1+fluss));
	// Eine schmale dunkle Fassung hält die Rippen auch vor hellem Feuer
	// lesbar. Die Fläche dazwischen bleibt nahezu durchsichtig.
	float rippe = 1.0-smoothstep(0.038,0.10,abs(d));
	float fassung = 0.045*innen + 0.70*rippe*(0.62+0.38*saum);
	vec3 schein = (feld+ader)*b*licht + vec3(0.65,0.85,1.0)*stoss*innen*0.5;
	float deckung = max(fassung, min(0.32,length(schein)*0.43));
	ALBEDO = vec3(0.012,0.035,0.052) + schein/max(0.045,deckung);
	ALPHA = deckung*bruch*mix(0.45,1.0,float(FRONT_FACING));
}
