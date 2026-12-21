shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

// UV längs und quer zur Spur. UV2 enthält Profil und lokale Spielzeit.
// Auch im Trefferstopp bleiben die Schlieren an der jeweiligen Wellenfront.
float korn(vec2 p) {
	vec2 f = fract(p);
	f = f*f*(3.0-2.0*f);
	vec2 i = floor(p);
	vec4 b = vec4(i.x+57.0*i.y) + vec4(0.,1.,57.,58.);
	vec4 n = fract(sin(b)*4375.3);
	return mix(mix(n.x,n.y,f.x), mix(n.z,n.w,f.x), f.y);
}

void fragment() {
	float x = UV.x;
	float y = 2.0*UV.y-1.0;
	float art = UV2.x;
	float t = UV2.y;
	float glut;
	float kern;
	if (art < 0.5) {
		// Funken mit heißem Kopf und schmaler Fahne
		float r = abs(y) / (0.25+0.75*x);
		glut = smoothstep(0.0,0.65,x)*(1.0-smoothstep(0.74,1.0,x))*(1.0-smoothstep(0.0,1.0,r));
		kern = glut*glut;
		glut *= 2.2;
	} else if (art < 1.5) {
		// Weicher Lichtschein mit anamorpher Spitze
		vec2 p = vec2(2.0*x-1.0,y);
		float r = length(p);
		float falloff = max(0.0,1.0-r);
		kern = exp(-85.0*r*r);
		glut = falloff*falloff*falloff + 0.22*exp(-48.0*abs(y))*falloff;
	} else if (art < 2.5 || art > 4.5) {
		// Grat der Druckwelle und versetzte, aufreißende Glutfäden
		float n = korn(vec2(16.0*x-t*3.0, y*2.7+t*4.0));
		float m = korn(vec2(53.0*x-t*9.0, y*8.0+t*1.7));
		if (art > 4.5) {
			// Am Ringschluss denselben Rauschwert und dieselbe Tangente treffen.
			float f = smoothstep(0.84,1.0,x);
			n = mix(n,korn(vec2(16.0*(x-1.0)-t*3.0,y*2.7+t*4.0)),f);
			m = mix(m,korn(vec2(53.0*(x-1.0)-t*9.0,y*8.0+t*1.7)),f);
		}
		float r = abs(y + (n-0.5)*0.32 + (m-0.5)*0.08);
		float a = 0.2+0.8*smoothstep(0.15,0.64,n+0.3*m);
		kern = exp(-34.0*r)*a;
		float ader = exp(-28.0*abs(r-0.24-0.17*m));
		glut = a*(exp(-5.4*r)+ader*n*0.68+0.32*pow(m,3.0)*(1.0-abs(y)));
	} else if (art < 3.5) {
		// Die äußere Schneide bleibt scharf. Zum Heft zerfasert der Schweif.
		// Subpixel-Dreiecke beim Blick längs der Schneide können an
		// MSAA-Randpixeln Koordinaten außerhalb des Bandes liefern.
		float r = clamp(1.0-UV.y, 0.0, 1.0);
		float n = korn(vec2(5.5*x-t*2.0,24.0*r+1.6*x));
		float f = korn(vec2(x*9.0,63.0*r+3.0*x));
		kern = exp(-64.0*abs(r-0.031));
		glut = (exp(-8.0*r)+0.4*exp(-2.2*r)*(n+f*f))*smoothstep(0.0,0.3,UV.y);
		glut += 0.34*n*exp(-70.0*abs(r-0.16-0.06*f));
	} else {
		// Spitze am physikalischen Flugpunkt x = 1. Die Flamme reißt nach hinten auf.
		float n = korn(vec2(6.0*x+21.0*t,3.0*y));
		float m = korn(vec2(14.0*x+38.0*t,y*11.0+1.8*x));
		float radius = max(0.015, min(1.0,(1.0-x)*4.0)*(0.35+0.65*x));
		float r = abs(y+(n-0.5)*0.48*(1.0-x))/radius;
		float flamme = max(0.0,1.0-r*(1.6-0.65*n)-pow(1.0-x,2.0)*(1.8-m));
		kern = smoothstep(0.42,0.92,flamme)*smoothstep(0.12,0.65,x);
		glut = 1.65*flamme*flamme+0.6*pow(m,2.0)*flamme;
	}
	ALBEDO = COLOR.rgb * (glut*4.0 + kern*3.0) + vec3(1.0,0.82,0.53)*kern*1.5;
	ALPHA = COLOR.a;
}
