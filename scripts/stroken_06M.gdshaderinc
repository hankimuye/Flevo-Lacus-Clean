// Local axes are set from the settlement anchors in the regional manifest.
// Surface colour only. The shoreline, signed field and relief stay unchanged.
uniform vec4 strip_nag=vec4(0.);
uniform vec4 strip_mar=vec4(0.);
uniform vec3 strip_phase=vec3(0.);

vec3 reclaimed_peat(vec3 base,vec2 p,float height,vec4 frame,float dry,float open_land){
	vec2 rel=p-frame.xy;
	vec2 q=vec2(dot(rel,frame.zw),dot(rel,vec2(-frame.w,frame.z)));
	if(abs(q.x)>950. || abs(q.y)>1050. || dry<=0. || height<=.20)return base;
	float coarse=pigment(p/181.);
	float grass=pigment(p/28.);
	// Two banks with different alignments. Ditches grow outwards from a
	// collecting ditch, truncating the individual strips at different ends.
	float y=q.y-120.-.031*q.x;
	float x=q.x+.008*abs(y)+.000050*y*y+coarse*14.;
	float strip=floor(x/260.+.5);
	float v=x-260.*strip;
	float limit_y=mix(97.,860.,open_land)+85.*sin(strip*12.98+sign(y)*2.3+frame.x);
	float limit_x=mix(190.,730.,open_land);
	float edge=max(abs(q.x)-limit_x,abs(y)-limit_y)+coarse*81.;
	float use=(1.-smoothstep(-80.,47.,edge))*smoothstep(.2,1.67,height)*dry*smoothstep(0.,.29,open_land);
	// Unequal strips of hay and grass. Weathered margins along each bank.
	float tone=.5+.48*sin(strip*3.77+sign(y)*1.37+frame.x);
	vec3 grassland=mix(vec3(.172,.368,.118),vec3(.506,.59,.211),tone);
	vec3 sod=mix(grassland,vec3(.66,.467,.183),.83*smoothstep(.68,.95,tone));
	sod+=.15*coarse+.082*grass;
	float path=abs(y+51.+6.*sin(.013*q.x)+grass*5.);
	float court=length(vec2(v*.69,q.y+18.))+coarse*18.;
	float trodden=max(1.-smoothstep(8.,20.,path),1.-smoothstep(63.,100.,court));
	sod=mix(sod,vec3(.624,.495,.261)+grass*.16,trodden*(1.-smoothstep(350.,503.,abs(q.x))));
	// Small traces of cultivation, softened when the field is far away.
	float furrows=.5+.5*sin(.43*x+coarse*3.);
	float worked=(1.-smoothstep(2.,7.,fwidth(x)))*(1.-trodden)*smoothstep(.48,.84,tone);
	sod+=.055*worked*(furrows-.5);
	float cross_ditch=abs(y+3.8*coarse);
	float boundary=130.-abs(v);
	float drain=min(boundary,cross_ditch*.68);
	float pixel_width=clamp(.45*fwidth(p.x)+.45*fwidth(p.y),1.,13.);
	float edge_width=6.5+1.5*grass;
	sod=mix(sod,vec3(.254,.359,.162)+.19*grass,(1.-smoothstep(9.,22.,drain))*.76);
	vec3 waterline=vec3(.041,.17,.181)+.061*grass+.031*coarse;
	float sunlit=step(v,0.)*step(boundary,cross_ditch*.68)+step(0.,y)*step(cross_ditch*.68,boundary);
	sod=mix(sod,vec3(.73,.665,.375),.57*sunlit*(1.-smoothstep(6.,12.+pixel_width,drain)));
	sod=mix(sod,waterline,1.-smoothstep(edge_width-pixel_width,edge_width+pixel_width,drain));
	return mix(base,sod,.95*use);
}
