// Inland water, open water and watercourses all retain a negative shore
// carrier. At the 2000 endpoint, the carrier is the signed RCE grid itself.
uniform bool hide_habitation=false;
uniform float recent_phase=0.;
uniform float local_focus=0.;
uniform sampler2D local_dem : filter_linear, repeat_disable;
uniform vec3 town : source_color = vec3(.79216,.57255,.42353);

vec2 refine_urk(vec2 p,float focus){
	// Redistribute existing vertices without moving either boundary.
	// Central spacing goes from 256 to 16 m. The map coordinates queried
	// below are always the actual positions AFTER redistribution.
	vec2 t=abs(p);
	vec2 local=t/16.+max(t-vec2(32768.),vec2(0.))*(75000./47232.);
	return mix(p,sign(p)*local,1.-pow(1.-focus,3.));
}
float local_weight(vec2 p){
	return local_focus*(1.-smoothstep(1360.,1984.,length(p)));
}
float metres_at(vec2 p){
	return textureLod(local_dem,(p/16.+vec2(128.5))/257.,0.).r;
}
float signed_at(vec2 p){
	vec2 q=clamp((p+vec2(80000.))/64.,vec2(0.),vec2(2500.));
	ivec2 a=ivec2(min(floor(q),vec2(2499.)));
	vec2 w=q-vec2(a);
	float b=texelFetch(forms_b,a+ivec2(1,0),0).r;
	float c=texelFetch(forms_b,a+ivec2(0,1),0).r;
	if(w.x+w.y<=1.)return texelFetch(forms_b,a,0).r*(1.-w.x-w.y)+b*w.x+c*w.y;
	return texelFetch(forms_b,a+ivec2(1),0).r*(w.x+w.y-1.)+b*(1.-w.y)+c*(1.-w.x);
}
float late_relief(vec2 p, float original, float crest){
	float h=signed_at(p);
	float broad=smoothstep(0.,3.8,h)*(14.+132.*crest);
	float w=local_weight(p);
	if(w>0.)broad=mix(broad,smoothstep(0.,.46,h)*metres_at(p)*6.,w);
	return mix(original,broad,recent_phase);
}
vec4 toward_reference(ivec2 a,vec4 original){
	float k=round(255.*texelFetch(forms_a,a,0).r);
	float h=texelFetch(forms_b,a,0).r;
	// Track urban cover separately from dry land. The historical peat
	// channel carries a negative value in urban cells only.
	float use_class=k==12.?-1.:(k==4.?1.:0.);
	return mix(original,vec4(h,k==11.?1.:0.,use_class,k==0.?1.:0.),recent_phase);
}
vec3 urk_light(vec2 p,vec3 field,float built){
	float w=local_weight(p);
	vec3 painted=hide_habitation ? field : mix(field,town,smoothstep(.02,.82,built)*.85);
	if(w<=0.)return painted;
	vec2 dx=vec2(24.,0.);
	vec2 dz=dx.yx;
	float h=metres_at(p);
	vec2 slope=vec2(metres_at(p+dx)-metres_at(p-dx),metres_at(p+dz)-metres_at(p-dz));
	float sun=clamp(dot(slope,vec2(.039,.031)),-.26,.23);
	// The high core remains visible under the tint for the built-up area.
	vec3 c=mix(painted,core,.70*smoothstep(.4,8.4,h));
	return mix(painted,c*(1.+sun),w);
}
