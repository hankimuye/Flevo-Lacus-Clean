shader_type spatial;
render_mode unshaded,cull_disabled;
uniform vec3 ice_ground;
uniform float crown_scale=0.;
uniform bool low_cover=false;
#include "res://scripts/ice_fields_06D.gdshaderinc"
#include "res://scripts/biomes_06D.gdshaderinc"
varying vec3 colour;
void vertex() {
	vec2 p=MODEL_MATRIX[3].xz;
	vec2 uv=north_uv(p);
	vec2 q=ice_shore(uv);
	vec4 weights=northern_habitat(uv);
	float density=tree_mark(weights,q);
	float clear=smoothstep(14500.,39000.,q.y)*smoothstep(13500.,23500.,-q.x);
	float grown=smoothstep(.105,.30,cover_ink.x)*smoothstep(INSTANCE_CUSTOM.r-.05,INSTANCE_CUSTOM.r+.09,density*.94);
	float height=crown_scale*clear*grown*smoothstep(0.,.13,density)*mix(10200.,18500.,INSTANCE_CUSTOM.g);
	float fir=smoothstep(INSTANCE_CUSTOM.w-.18,INSTANCE_CUSTOM.w+.18,cover_ink.w);
	if(low_cover){
		float sparse=1.-.81*cover_ink.z;
		float ground=dot(weights,vec4(.55,.78,1.,1.));
		float chance=.69*ground*sparse*(1.-smoothstep(.15,.61,cover_ink.x));
		float tuft=smoothstep(INSTANCE_CUSTOM.r,INSTANCE_CUSTOM.r+.045,chance);
		height=crown_scale*clear*tuft*mix(7100.,11900.,INSTANCE_CUSTOM.g);
	}else if(UV.x<.5) {
		VERTEX.xz*=mix(1.,mix(1.28,.51,smoothstep(.28,.60,VERTEX.y)),fir);
		VERTEX.y+=.17*fir*smoothstep(.63,1.,VERTEX.y);
	}
	VERTEX.xz*=.86;
	VERTEX*=height;
	VERTEX.y+=ice_surface_height(q,p);
	vec3 canopy=mix(vec3(.048,.173,.136),vec3(.271,.552,.299),UV.y);
	canopy+=vec3(-.05,-.031,.047)*fir+vec3(.12,.095,.033)*(INSTANCE_CUSTOM.b-.5);
	colour=mix(canopy,vec3(.178,.135,.081),step(.5,UV.x));
	colour=mix(colour,vec3(.196,.348,.185),step(1.5,UV.x));
	if(low_cover){
		vec3 grass=mix(vec3(.158,.248,.085),vec3(.432,.486,.153),UV.y);
		colour=mix(grass,vec3(.564,.425,.186),.44*cover_ink.z+.29*INSTANCE_CUSTOM.b);
	}
}
void fragment(){
	ALBEDO=colour;
}
