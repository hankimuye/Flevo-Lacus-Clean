shader_type spatial;
render_mode unshaded, cull_disabled;
uniform sampler2D earlier : filter_linear, repeat_disable;
uniform sampler2D later : filter_linear, repeat_disable;
uniform float phase;
uniform vec4 sea : source_color;
uniform vec4 drowned : source_color;
uniform vec4 peat : source_color;
uniform vec4 bank : source_color;
uniform vec4 till : source_color;
uniform vec4 ground : source_color;
varying vec3 landscape;

varying float hill;
varying float shade;
vec3 survey(vec2 coord){
	return mix(textureLod(earlier,coord,0.).rgb,textureLod(later,coord,0.).rgb,phase);
}
void vertex(){
	landscape=survey(UV);
	vec2 pixel=1./vec2(textureSize(earlier,0));
	vec3 west=survey(UV-vec2(pixel.x,0.));
	vec3 east=survey(UV+vec2(pixel.x,0.));
	vec3 nn=survey(UV-vec2(0.,pixel.y));
	vec3 ss=survey(UV+vec2(0.,pixel.y));
	// Tone down the stair-step edges of the source classes. Keep the
	// centre distance and its land/water classification unchanged.
	landscape.gb=landscape.gb*.5+(west.gb+east.gb+nn.gb+ss.gb)*.125;
	shade=.125*(smoothstep(0.,370.,east.r)-smoothstep(0.,370.,west.r)
			  +smoothstep(0.,370.,ss.r)-smoothstep(0.,370.,nn.r));
	vec2 world_xz=VERTEX.xz;
	vec2 q=(world_xz-vec2(-300.,120.))/vec2(world_xz.x < -300.? 450.:1100., world_xz.y<120.?900.:550.);
	hill=exp(-dot(q,q));
	float d=landscape.r;
	// The horizontal water surface, dry terrain and shoreline share one mesh.
	VERTEX.y=(72.+260.*hill)*smoothstep(0.,355.,d);
}
void fragment(){
	float d=landscape.r;
	vec3 wet=mix(sea.rgb,drowned.rgb,smoothstep(.04,.95,landscape.b));
	vec3 dry=mix(ground.rgb,peat.rgb,smoothstep(.05,.95,landscape.g));
	dry=mix(dry,till.rgb,smoothstep(.04,.84,hill));
	float fringe=1.-smoothstep(0.,184.,abs(d));
	vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
	vec3 face=mat3(INV_VIEW_MATRIX)*n;
	float slope=shade+hill*clamp(sign(face.y)*dot(face.xz,vec2(-.32,-.29)),-.21,.21);
	vec3 land=mix(bank.rgb,dry,smoothstep(0.,230.,d))*(1.+slope);
	land*=mix(.96,1.035,smoothstep(240.,1300.,d));
	vec3 water=mix(wet,bank.rgb,fringe*.22);
	water*=mix(1.11,.96,smoothstep(45.,1600.,-d));
	ALBEDO=mix(water,land,smoothstep(-43.,43.,d));
}
