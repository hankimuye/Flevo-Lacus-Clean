// Keep the path in the same triangles as the moving ground, including
// the narrow neck. Inputs use the unitless 04U geometry.
uniform bool local_village=false;
uniform bool hide_habitation=false;
uniform vec2 lane_0;
uniform vec2 lane_1;
uniform vec2 lane_2;
uniform vec2 lane_3;
uniform vec2 bend;
uniform vec3 yard_time;
varying float land_edge;

float lane_distance(vec2 q,vec2 a,vec2 b){
	vec2 ab=b-a;
	return length(q-a-ab*clamp(dot(ab,q-a)/max(dot(ab,ab),.00001),0.,1.));
}
vec3 turf_colour(vec3 base,vec2 q){
	float fine=pigment(q/.038);
	float middle=pigment(q/.174);
	float large=pigment(q/.52);
	float dry=smoothstep(.022,.139,land_edge);
	vec3 meadow=mix(vec3(.20,.423,.144),vec3(.411,.548,.221),smoothstep(-.42,.4,large+.48*middle));
	vec3 sod=mix(base,meadow,.56*dry);
	sod+=.125*middle+.08*fine+.063*large;
	// Wind-scoured clay face and sandy transition along the high side.
	sod+=vec3(.13,.088,.044)*middle*(1.-dry);
	if(q.x>-.86 && q.x<2.95 && !hide_habitation){
		float pastures=1.-smoothstep(.61,1.,length((q-vec2(1.29,-.17))*vec2(.75,1.38))+.27*large);
		vec2 u=vec2(q.x+.34*q.y,-.41*q.x+q.y)+.026*middle;
		vec2 seams=abs(fract(u/vec2(.398,.487))-.5);
		float verge=1.-smoothstep(.012,.053,min(seams.x,seams.y));
		float shade=brush_seed(floor(u/vec2(.398,.487)+.5));
		vec3 crop=mix(vec3(.161,.352,.089),vec3(.54,.58,.228),shade)+.15*middle+.1*fine;
		sod=mix(sod,crop,pastures*dry*(.57-.39*verge));
	}
	if(q.x>.82 || q.y< -1. || q.y>.99)return sod;
	float lane=min(min(lane_distance(q,lane_0,lane_1),lane_distance(q,lane_1,lane_2)),lane_distance(q,lane_2,lane_3));
	float path=min(lane_distance(q,lane_3,bend),lane_distance(q,bend,church));
	float noise=.007*fine+.012*middle;
	float track=1.-smoothstep(.014,.032,lane+noise);
	track=max(track,(1.-smoothstep(.012,.029,path+noise))*yard_time.y);
	if(!hide_habitation){
		float yard=length((q-vec2(-.118,.386))*vec2(1.,1.81))+.16*middle;
		float foot=1.-smoothstep(.21,.87,yard+.14*(1.-yard_time.x));
		float old=length((q-church)*vec2(.89,1.52))+.046*middle;
		float chapel=(1.-smoothstep(.15,.297,old))*(1.-yard_time.z);
		sod=mix(sod,vec3(.505,.397,.191)+.141*middle+.13*fine,dry*max(foot*.62,chapel*.72));
		float alley=min(lane_distance(q,lane_1,vec2(-.416,.52)),lane_distance(q,vec2(-.41,.52),vec2(.405,.59)));
		alley=min(alley,lane_distance(q,lane_0,vec2(.48,.335)));
		float side_road=(1.-smoothstep(.007,.023,alley+noise))*yard_time.x;
		track=max(track,side_road*.84);
	}
	return mix(sod,vec3(.716,.545,.304)+.132*fine+.073*middle,track*smoothstep(.015,.068,land_edge));
}
