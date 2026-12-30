// The second source is a bounded local observation. Zero uniforms preserve
// earlier scenes. Tidal classes have already been left behind at this point.
uniform float modern_coast=0.;
uniform float modern_buildings=0.;
uniform bool future_survey=false;
float now_weight(vec2 p){
	if(future_survey)return modern_coast*(1.-smoothstep(3900.,4080.,max(abs(p.x),abs(p.y))));
	return modern_coast*(1.-smoothstep(3200.,4000.,max(abs(p.x),abs(p.y))));
}
vec2 ground_now(vec2 p){
	return textureLod(types_a,(p/8.+vec2(512.5))/1025.,0.).rg;
}
vec2 widen_focus(vec2 p){
	// Keep the same 16 m sampling throughout the central 7.168 km square.
	vec2 a=abs(p);
	return sign(p)*(a/16.+max(a-vec2(57344.),vec2(0.))*(75000./22656.));
}
float relief_now(vec2 p, float h){
	float w=now_weight(p);
	if(w<=0.)return h;
	vec2 src=ground_now(p);
	return mix(h,6.*src.g*smoothstep(0.,4.,src.r),w);
}
float fine_bank(vec2 p,float d){
	// The fine mask carries only the sign and distance near the edge.
	// This refinement never repositions a terrain vertex or a building.
	float edge=max(abs(p.x),abs(p.y));
	if(edge>=2020. || abs(d)>=29.)return d;
	float encoded=textureLod(types_b,(p/2.+vec2(1024.5))/2049.,0.).a;
	float precise=(encoded*255.-128.)*.25;
	return mix(d,precise,(1.-smoothstep(1800.,2020.,edge))*(1.-smoothstep(20.,29.,abs(d))));
}
vec3 town_now(vec2 p,vec3 field,vec2 src,float w){
	// No extrapolation of the building inventory past its local boundary.
	vec2 axis=vec2(.998142488,.060922688);
	vec2 native_p=vec2(dot(p,vec2(axis.x,-axis.y)),dot(p,axis.yx));
	float extent=max(abs(native_p.x),abs(native_p.y));
	float visible=1.-smoothstep(1792.,2040.,extent);
	vec3 city=hide_habitation ? vec3(0.) : textureLod(types_b,(p/2.+vec2(1024.5))/2049.,0.).rgb;
	vec2 dx=vec2(12.,0.);
	vec2 slope=vec2(ground_now(p+dx).g-ground_now(p-dx).g,ground_now(p+dx.yx).g-ground_now(p-dx.yx).g);
	float shade=1.+clamp(dot(slope,vec2(.065,.046)),-.26,.25);
	float high=smoothstep(-.2,8.3,src.y);
	vec3 base=mix(emerged,core,high*.93);
	vec3 surface=mix(base,bank,.48*(1.-smoothstep(.0,8.,src.r)));
	float cover=smoothstep(.025,.34,city.r);
	vec3 district=mix(surface,mix(bank,town,.32),.86*cover);
	district=mix(district,core,high*.40);
	district=mix(district,town,.46*city.b*modern_buildings);
	district*=1.-.35*city.g*modern_buildings;
	return mix(field,district*shade,w*visible);
}
