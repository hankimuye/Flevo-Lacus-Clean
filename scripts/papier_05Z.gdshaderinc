// Colours of the printed atlas (1) and the large map (2). The neutral
// value (0) preserves the archived scenes. All texture is ground-locked.
// Only pigment varies here. Never use a paint sample for shore or relief.
uniform float map_style=0.;

float brush_seed(vec2 i){
	vec3 q=fract(vec3(i.xyx)*vec3(.1031,.1030,.0973));
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float paint_dab(vec2 p){
	vec2 i=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	float a=mix(brush_seed(i),brush_seed(i+vec2(1.,0.)),f.x);
	float b=mix(brush_seed(i+vec2(0.,1.)),brush_seed(i+vec2(1.)),f.x);
	return mix(a,b,f.y)-.5;
}
float pigment(vec2 p){
	// Rotate between scales. Attenuate detail below the pixel footprint.
	vec2 q=mat2(vec2(.8,.6),vec2(-.6,.8))*p;
	float pixel=max(length(dFdx(p)),length(dFdy(p)));
	return .58*paint_dab(q)+.34*paint_dab(p*2.35)*(1.-smoothstep(.15,.43,pixel))
		+.22*paint_dab(q*5.64)*(1.-smoothstep(.065,.19,pixel))
		+.13*paint_dab(p*14.77)*(1.-smoothstep(.025,.075,pixel));
}
vec3 water_wash(vec3 original,float grain,float fringe,float strength){
	vec3 deep=vec3(.136,.360,.458);
	vec3 shoal=vec3(.278,.555,.643);
	vec3 paint=mix(deep,shoal,fringe)+vec3(.076,.097,.097)*grain;
	return mix(original,paint,strength);
}
