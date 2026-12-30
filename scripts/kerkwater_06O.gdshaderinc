uniform bool local_village=false;
uniform bool expanded_sea=false;
uniform bool hide_habitation=false;
uniform float stone_time=0.;
uniform vec4 crossing;
uniform float wake=0.;
vec3 local_water(vec3 base,vec2 p,float edge){
	vec2 atten=-CORNER-abs(p);
	float inside=smoothstep(.0,.205,min(atten.x,atten.y));
	float sweep=pigment(p/.34);
	// In the taller mobile view the full water mesh is visible. Dissolve
	// the local ripple tint into the surrounding wash before its edge.
	if(expanded_sea){
		float distance_from_village=length(p/CORNER)+.13*sweep;
		inside*=1.-smoothstep(.42,.96,distance_from_village);
	}
	float breeze=pigment(vec2(p.x+.13*p.y,p.y-.096*p.x)/vec2(.197,.034)+sweep*.66);
	vec3 ripple=vec3(.073,.121,.13)*(breeze+.61*sweep);
	vec3 sea_ink=mix(base,vec3(.029,.222,.339),.42)+ripple;
	sea_ink+=vec3(.112,.147,.164)*smoothstep(.28,.52,breeze+.24*sweep);
	sea_ink=mix(sea_ink,vec3(.209,.557,.567)+.12*sweep,edge*.79);
	sea_ink+=vec3(.25,.239,.17)*smoothstep(.61,.89,edge+.17*breeze);
	if(!hide_habitation && stone_time>0.){
		vec2 s=p-church;
		float patch=1.-smoothstep(.069,.315,length(s*vec2(.97,1.39))+.10*sweep);
		vec2 pieces=s/.029;
		float pick=brush_seed(floor(pieces));
		float radius=length((fract(pieces)-.5)*vec2(1.,1.4));
		float broken=step(.5,pick)*(1.-smoothstep(.14,.41,radius));
		sea_ink=mix(sea_ink,vec3(.276,.49,.46)+.1*breeze+.08*sweep,patch*stone_time*.8);
		sea_ink=mix(sea_ink,vec3(.14,.258,.251)+.18*pick,patch*broken*stone_time);
	}
	if(!hide_habitation && wake>0.){
		vec2 rel=p-crossing.xy;
		float aft=-dot(rel,crossing.zw);
		float span=abs(dot(rel,vec2(-crossing.w,crossing.z)));
		float wash=abs(span-(.029+.27*aft))+.008*breeze;
		float foam=(1.-smoothstep(.002,.011,wash))*smoothstep(-.04,.036,aft)*(1.-smoothstep(.1,.314,aft));
		sea_ink+=vec3(.298,.407,.374)*foam*wake;
	}
	return mix(base,sea_ink,inside);
}
