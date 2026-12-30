shader_type spatial;
render_mode cull_disabled;
#include "res://scripts/papier_05Z.gdshaderinc"
#include "res://scripts/klif_05L.gdshaderinc"
#include "res://scripts/erfgrond_06O.gdshaderinc"
uniform vec3 grass : source_color;
uniform vec3 turf : source_color;
uniform vec3 coast : source_color;
uniform vec3 till : source_color;
uniform vec3 clay : source_color;
uniform vec3 rock : source_color;
varying vec3 soil;
varying vec2 chart;
float relief(float dist,float e,vec4 profile,float x){
	if(dist<=0.)return max(-.14,dist*.60);
	float bank_width=mix(.136,.34,smoothstep(church.x+.26,church.x+.76,x));
	float scarp=.12*smoothstep(0.,.035,dist)+.88*smoothstep(.025,profile.y,dist);
	return profile.x*mix(smoothstep(0.,bank_width,dist),scarp,e);
}
float neighbour(ivec2 cell){
	ivec2 id=clamp(cell,ivec2(0),ivec2(160,102));
	vec2 p=CORNER+vec2(id)*DELTA;
	return relief(shore(p,id),texelFetch(forms,id,0).y,texelFetch(profiles,id,0),p.x);
}
void vertex(){
	chart=VERTEX.xz;
	ivec2 id=lattice(VERTEX.xz);
	float d=shore(VERTEX.xz,id);
	land_edge=d;
	float e=texelFetch(forms,id,0).y;
	vec4 profile=texelFetch(profiles,id,0);
	VERTEX.y=relief(d,e,profile,VERTEX.x);
	ivec2 dx=ivec2(1,0),dz=ivec2(0,1);
	NORMAL=normalize(vec3((neighbour(id-dx)-neighbour(id+dx))/(2.*DELTA.x),1.,
		(neighbour(id-dz)-neighbour(id+dz))/(2.*DELTA.y)));
	vec3 green=mix(grass,turf,clamp(profile.x*1.24+profile.z*.17,0.,1.));
	vec3 face=mix(rock,mix(till,clay,profile.w),smoothstep(.018,.06,d));
	face=mix(face,green,smoothstep(profile.y*.72,profile.y*1.12,d));
	soil=mix(mix(coast,green,smoothstep(0.,.15,d)),face,e);
}
void fragment(){
	ALBEDO=soil;
	if(map_style>0.)ALBEDO+=vec3(.118,.110,.086)*pigment(chart/.34);
	if(local_village && map_style>0.)ALBEDO=turf_colour(ALBEDO,chart);
	ROUGHNESS=1.;
}
