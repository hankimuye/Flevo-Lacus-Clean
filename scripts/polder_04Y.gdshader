shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D class_grid : filter_nearest, repeat_disable;
uniform sampler2D height_grid : filter_nearest, repeat_disable;
uniform sampler2D owner_grid : filter_nearest, repeat_disable;
uniform sampler2D emergence_grid : filter_nearest, repeat_disable;
uniform vec2 dry_progress;
uniform vec3 land : source_color;
uniform vec3 water : source_color;
uniform vec3 bank : source_color;
uniform vec3 core : source_color;
uniform vec3 peat : source_color;
uniform vec3 emerged : source_color;
uniform vec3 mud : source_color;
uniform vec3 unknown : source_color;
varying vec2 world_point;
varying float hill;
void vertex(){
	vec2 p=VERTEX.xz;
	world_point=p;
	vec2 q=(p-vec2(250.,-125.))/vec2(650.,490.);
	hill=exp(-dot(q,q));
	ivec2 cell=ivec2(round((p+vec2(80000.))/64.));
	float elevation=texelFetch(height_grid,cell,0).r;
	// Only the visual relief is raised. The coastline is always the
	// original 1850 class mask, with 04C's independent polder masks.
	VERTEX.y=smoothstep(.0,3.8,elevation)*(21.+132.*hill);
}
// Carry the 04C order of emergence on the native 64 m lattice.
// Height here is an ordering parameter, not a reconstruction of NAP.
vec4 sample_ground(ivec2 p) {
	float k=round(texelFetch(class_grid,p,0).r*255.);
	float base=texelFetch(height_grid,p,0).r;
	float owner=round(texelFetch(owner_grid,p,0).r*255.);
	float amount=owner==1.?dry_progress.x:(owner==2.?dry_progress.y:0.);
	float positive=0.;
	float h=base;
	if (amount>0. && base<0.){
		float bed=texelFetch(emergence_grid,p,0).r;
		float threshold=-bed/7.5;
		h=amount<threshold ? base*(1.-amount/max(.000001,threshold)) : bed+7.5*amount;
		positive=1.;
	}
	return vec4(h,positive,k==4.?1.:0.,k==0.?1.:0.);
}
void fragment(){
	vec2 pp=clamp((world_point+vec2(80000.))/64.,vec2(0.),vec2(2500.));
	ivec2 a=ivec2(clamp(floor(pp),vec2(0.),vec2(2499.)));
	vec2 u=pp-vec2(a);
	ivec2 ix=ivec2(1,0),iz=ivec2(0,1);
	vec4 g;
	if(u.x+u.y<=1.){
		g=sample_ground(a)*(1.-u.x-u.y)+sample_ground(a+ix)*u.x+sample_ground(a+iz)*u.y;
	}else{
		g=sample_ground(a+ix+iz)*(u.x+u.y-1.)+sample_ground(a+ix)*(1.-u.y)+sample_ground(a+iz)*(1.-u.x);
	}
	float h=g.x;
	float dry=smoothstep(.25,.79,g.y);
	vec3 old_land=mix(mix(land,peat,g.z),core,hill*.84);
	old_land=mix(bank,old_land,smoothstep(.0,3.65,h));
	vec3 new_land=mix(mud,emerged,smoothstep(.0,1.4,h));
	// Emphasise the old island silhouettes when water recedes around them.
	old_land=mix(old_land,core,.33*dry_progress.y*(1.-smoothstep(10000.,15300.,length(world_point-vec2(7100.,700.)))));
	float shade=.019*sin(world_point.x*.0012+world_point.y*.00067)+.016*cos(world_point.y*.0017);
	vec3 field=mix(old_land,new_land,dry)*(1.+shade);
	vec3 blue=water*(1.+.117*(1.-smoothstep(.0,5.3,-h)));
	float antialias=clamp(.65*fwidth(h),.015,1.25);
	vec3 col=mix(blue,field,smoothstep(-antialias,antialias,h));
	ALBEDO=(g.w>.0001)?unknown:col;
}
