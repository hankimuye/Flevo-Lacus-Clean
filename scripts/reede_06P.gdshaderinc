uniform float amsterdam=0.;
float village_lane(vec2 p,vec2 a,vec2 b){
	vec2 local_side_p=b-a;
	return length(p-a-local_side_p*clamp(dot(p-a,local_side_p)/dot(local_side_p,local_side_p),0.,1.));
}
vec3 pasture_urk(vec3 local_base_p,vec2 p,float distance_urk){
	float local_tuft_p=pigment(p/5.)+.6*pigment(p/23.);
	float local_hill_p=pigment(p/95.);
	vec3 local_leaf_p=mix(vec3(.294,.498,.227),vec3(.561,.616,.278),.45+local_hill_p);
	local_leaf_p+=vec3(.132,.124,.069)*local_tuft_p;
	float local_garden_p=length((p-vec2(138.,-34.))*vec2(.48,1.));
	float local_lane_p=min(village_lane(p,vec2(1.,0.),vec2(-87.,126.)),village_lane(p,vec2(1.,0.),vec2(48.,-51.)));
	local_lane_p=min(local_lane_p,village_lane(p,vec2(48.,-51.),vec2(302.,25.)));
	local_lane_p=min(local_lane_p,village_lane(p,vec2(205.,-4.),vec2(180.,165.))+5.*(1.-smoothstep(1800.,1820.,island_year)));
	if(!hide_habitation){
		local_leaf_p=mix(local_leaf_p,vec3(.647,.522,.311)+.115*local_tuft_p,.47*(1.-smoothstep(55.,92.,local_garden_p+local_hill_p*16.)));
		local_leaf_p=mix(local_leaf_p,vec3(.815,.682,.427)+.15*local_tuft_p,1.-smoothstep(1.6,3.1,local_lane_p+local_tuft_p*.76));
		local_leaf_p=mix(local_leaf_p,vec3(.273,.329,.167)+.091*local_tuft_p,.6*(1.-smoothstep(12.,19.,length((p-vec2(3.,-1.))*vec2(.67,1.)))));
	}
	return mix(local_base_p,local_leaf_p,.85*smoothstep(3.,28.,distance_urk));
}
vec3 roadstead_urk(vec3 local_base_p,vec2 p,float distance_urk){
	float local_wide_p=pigment(p/83.);
	float local_crest_p=pigment(vec2(p.x+.24*p.y,p.y-.09*p.x)/vec2(24.,4.6)+vec2(local_wide_p,local_wide_p));
	vec3 local_sea_p=mix(local_base_p,vec3(.029,.243,.357),.68)+.111*local_crest_p+.099*local_wide_p;
	local_sea_p=mix(local_sea_p,vec3(.231,.529,.569)+.082*local_crest_p,.79*smoothstep(-37.,3.,distance_urk));
	return local_sea_p+vec3(.36,.42,.41)*smoothstep(.55,.82,local_crest_p+.36*local_wide_p);
}
