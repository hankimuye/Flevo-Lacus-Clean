// Qualitative water colours only. No change to the wet mask, chart
// heights or shoreline. These soft banks are not surveyed contours.
uniform bool depth_ink=true;
uniform float vaarwater=0.;
uniform vec4 voc_wake=vec4(0.); // east, south, heading on chart, hull length
uniform vec4 fishing_wake=vec4(0.);
vec3 wake_ink(vec2 p,vec3 result_q,vec4 track,float wave_q){
	if(!hide_habitation && track.w>1.){
		vec2 delta_q=(p-track.xy)/track.w;
		vec2 axis_q=vec2(cos(track.z),sin(track.z));
		float aft_q=.47-dot(delta_q,axis_q);
		float beam_q=abs(dot(delta_q,vec2(axis_q.y,-axis_q.x)));
		float edge_q=.032+.19*aft_q+.036*sin(min(3.14,aft_q*3.14))+.026*wave_q;
		float wake_q=(1.-smoothstep(.005,.04+.02*aft_q*step(.0,aft_q),abs(beam_q-edge_q)))*smoothstep(.01,.21,aft_q);
		float froth_q=(1.-smoothstep(.07,.19,beam_q))*smoothstep(.78,1.,aft_q);
		float white_q=(wake_q*.73+froth_q*.39)*(1.-smoothstep(.72,2.83,aft_q))*(.64+.61*wave_q);
		result_q=mix(result_q,vec3(.76,.94,.93),clamp(white_q,0.,1.));
	}
	return result_q;
}
vec3 zuiderzee_ink(vec2 p,vec3 water_ink){
	float base_q=pigment(p/460.);
	float wave_q=pigment(vec2(p.x+.37*p.y,p.y-.18*p.x)/vec2(54.,9.)+.6*base_q);
	float bars_q=base_q*.14+.055*pigment(p/177.);
	vec2 tip_q=p-vec2(-10200.,-640.);
	float sand_q=length(vec2(tip_q.x,tip_q.y-.21*tip_q.x)/vec2(5150.,1980.))+bars_q;
	float reef_q=village_lane(p,vec2(-180.,-120.),vec2(-1060.,-440.))/524.+bars_q;
	reef_q=min(reef_q,length((p+vec2(475.,68.))/vec2(579.,435.))+bars_q);
	float ridge_q=min(sand_q,reef_q);
	float channel_q=abs(p.x+3500.+3800.*pow(abs((400.-p.y)/4500.),2.))/1820.;
	float deep_q=1.-smoothstep(.07,1.15,channel_q+.24*base_q);
	vec3 sea_q=mix(vec3(.036,.283,.390),vec3(.011,.114,.217),deep_q);
	sea_q=mix(sea_q,vec3(.076,.459,.496),1.-smoothstep(.81,1.38,ridge_q));
	sea_q=mix(sea_q,vec3(.39,.653,.574),1.-smoothstep(.46,1.02,ridge_q));
	float grains_q=.064*base_q+.069*wave_q+.025*pigment(p/vec2(17.,3.6));
	float surf_q=(1.-smoothstep(.014,.149,abs(ridge_q-.81)))*smoothstep(.04,.4,wave_q+.25*base_q);
	if(!depth_ink){
		sea_q=vec3(.027,.212,.329);
		surf_q=0.;
	}
	sea_q+=vec3(grains_q)+vec3(.35,.36,.32)*surf_q;
	float retain_q=smoothstep(165.,468.,length(p));
	vec3 result_q=mix(water_ink,sea_q,retain_q*(1.-smoothstep(9700.,15400.,length(p))));
	return wake_ink(p,result_q,voc_wake,wave_q);
}
