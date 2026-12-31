#include "res://scripts/golven_07C.gdshaderinc"
uniform bool local_village=false;
uniform bool expanded_sea=false;
uniform bool hide_habitation=false;
uniform float stone_time=0.;
uniform vec4 crossing;
uniform float wake=0.;
vec3 local_water(vec3 base,vec2 p,float edge){
	// The outer sea now shares this texture, including in the wider iOS
	// view. Only the shoreline tint stops at the edge of the small grid.
	vec2 pattern=wave_pattern(p);
	float sweep=pattern.x;
	float breeze=pattern.y;
	vec3 sea_ink=village_waves(base,edge,pattern);
	if(!hide_habitation && stone_time>0.){
		vec2 s=p-church;
		float stone_area=1.-smoothstep(.069,.315,length(s*vec2(.97,1.39))+.10*sweep);
		vec2 pieces=s/.029;
		float pick=brush_seed(floor(pieces));
		float radius=length((fract(pieces)-.5)*vec2(1.,1.4));
		float broken=step(.5,pick)*(1.-smoothstep(.14,.41,radius));
		sea_ink=mix(sea_ink,vec3(.276,.49,.46)+.1*breeze+.08*sweep,stone_area*stone_time*.8);
		sea_ink=mix(sea_ink,vec3(.14,.258,.251)+.18*pick,stone_area*broken*stone_time);
	}
	if(!hide_habitation && wake>0.){
		vec2 rel=p-crossing.xy;
		float aft=-dot(rel,crossing.zw);
		float span=abs(dot(rel,vec2(-crossing.w,crossing.z)));
		float wash=abs(span-(.029+.27*aft))+.008*breeze;
		float foam=(1.-smoothstep(.002,.011,wash))*smoothstep(-.04,.036,aft)*(1.-smoothstep(.1,.314,aft));
		sea_ink+=vec3(.298,.407,.374)*foam*wake;
	}
	return sea_ink;
}
