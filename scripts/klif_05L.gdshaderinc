// Same dimensionless fields as medieval_urk_model.gd::_coast. The three
// textures are computed by the original model once, at the existing nodes.
uniform sampler2D forms : filter_nearest, repeat_disable;
uniform sampler2D necks : filter_nearest, repeat_disable;
uniform sampler2D profiles : filter_nearest, repeat_disable;
uniform vec3 extent;
uniform vec2 church;
const vec2 CORNER=vec2(-3.25,-2.05);
const vec2 DELTA=vec2(6.5/160.,4.1/102.);
ivec2 lattice(vec2 p){
	return clamp(ivec2(round((p-CORNER)/DELTA)),ivec2(0),ivec2(160,102));
}
float joined(float a,float b,float k){
	float h=max(k-abs(a-b),0.)/k;
	return max(a,b)+h*h*k*.25;
}
float shore(vec2 p,ivec2 cell){
	vec4 form=texelFetch(forms,cell,0);
	vec2 neck=texelFetch(necks,cell,0).rg;
	float g=extent.x-1.34;
	float late=.055*smoothstep(1.342,1.357,extent.x);
	float main_land=form.x+.15*g+form.y*(.47*g+late);
	float r=extent.y;
	float remnant=(r>0.?r:r*5.)-form.z;
	if(r>0. && form.z<1.55){
		vec2 q=p-church;
		float lobe=r*.57-length((q+r*vec2(.42,-.10))*vec2(1.12,1.48));
		remnant=joined(remnant,lobe,min(.075,r*.24))+min(.022,r*.08)*form.w;
	}
	float link=(extent.z>0.?extent.z*neck.y:extent.z*6.25)-neck.x;
	if(extent.z>0.)return joined(joined(main_land,link,.045),remnant,.045);
	return max(main_land,max(remnant,link));
}
