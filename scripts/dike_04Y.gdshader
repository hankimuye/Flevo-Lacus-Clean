shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float span : hint_range(0.,1.);
uniform float width;
uniform bool western_work=false;
uniform bool ring_edge=false;
uniform vec4 face=vec4(0.);
varying float work_detail;
// Only the final approach to Urk supplies this ground texture. At close
// range shorten the cartographic embankment profile and seat it on land.
uniform sampler2D local_dem : filter_linear, repeat_disable;
uniform float near_urk=0.;
uniform float old_urk=0.;
uniform float lock_open=0.;
varying float detail;
uniform float modern_coast=0.;
varying vec2 ground_xz;
uniform vec3 crest : source_color;
uniform vec3 berm : source_color;
uniform vec3 flank : source_color;
uniform vec3 tip : source_color;
// Only enabled on the eastern Wieringermeer dike in the 04Z scene.
uniform vec2 station;
uniform vec2 old_start;
uniform vec2 old_end;
uniform vec2 bypass;
uniform bool straight = false;
uniform bool breached = false;
// UV.x is cumulative chainage local to a single construction front.
// The static shape only changes apparent width to stay readable.
void vertex() {
	if (straight) {
		float m=mix(station.x,station.y,UV.x);
		if(m>=bypass.x && m<=bypass.y) {
			VERTEX.xz=mix(old_start,old_end,(m-bypass.x)/(bypass.y-bypass.x));
		}
	}
	detail=near_urk*(1.-smoothstep(1360.,1984.,length(VERTEX.xz)));
	// Keep the regional profile at distance. At the closing crane
	// a lower, earthen profile meets the same water as the pontoon.
	work_detail=western_work ? 1.-smoothstep(11.,17.,width) : 0.;
	float span_m=mix(width*mix(1.,.52,detail),13.,work_detail);
	float elevation=mix(34.,9.,old_urk*(1.-smoothstep(1750.,3200.,length(VERTEX.xz))));
	if(detail>0.){
		vec2 uv=(VERTEX.xz/16.+vec2(128.5))/257.;
		elevation=mix(elevation,max(0.,6.*textureLod(local_dem,uv,0.).r)+13.,detail);
	}
	ground_xz=VERTEX.xz;
	if(UV.x<0.){
		vec2 advance=face.zw;
		vec2 across=vec2(advance.y,-advance.x)/max(length(advance),.00001);
		ground_xz=face.xy+advance*(-UV.x-1.);
		VERTEX.xz=ground_xz+across*(UV.y-.5)*span_m;
	} else {
		VERTEX.xz += UV2 * span_m;
	}
	// At an oblique angle the far toe used to float above the lake.
	if(ring_edge){
		elevation=mix(min(elevation,max(8.,span_m*.67)),elevation,detail);
		float toe=step(.49,abs(UV.y-.5))*(1.-detail);
		elevation=mix(elevation,0.,toe);
	}
	VERTEX.y = mix(elevation,.14,work_detail) + VERTEX.y * span_m;
}
void fragment() {
	if (UV.x > span) { discard; }
	if (UV.x<0. && (work_detail<=0. || length(face.zw)<.00001)) { discard; }
	if (breached) {
		float m=mix(station.x,station.y,UV.x);
		if ((m>13400. && m<13600.) || (m>13630. && m<13790.)) { discard; }
	}
	float q=abs(UV.y-.5)*2.;
	// The regional ring crosses the detailed mouth of the Urkersluis.
	// Let the two quays replace that short section once in use.
	if(lock_open>0. && ground_xz.x>560. && ground_xz.x<670. && abs(ground_xz.y-494.)<24.*lock_open)discard;
	// Schematic construction symbols taper out where measured banks take over.
	if(modern_coast>0.){
		float k=modern_coast*(1.-smoothstep(2550.,3430.,length(ground_xz)));
		if(q>=1.-k)discard;
	}
	vec3 c = mix(crest,flank,smoothstep(.33,.41,q));
	c=mix(c,berm,smoothstep(.79,.88,q));
	float band=max(fwidth(UV.x),.00001);
	if(span<1.)c=mix(c,tip,(1.-smoothstep(.0,band*6.,span-UV.x))*.85);
	vec3 earth=mix(vec3(.58,.45,.29),vec3(.38,.30,.21),smoothstep(.3,.44,q));
	earth=mix(earth,vec3(.23,.25,.22),smoothstep(.72,.94,q));
	earth+=.024*sin(ground_xz.y*1.91+UV.y*19.)+.019*sin(UV.y*63.-ground_xz.y*3.);
	if(UV.x<0.)earth*=mix(.64,.93,UV.x+2.);
	ALBEDO=mix(mix(c,crest,.56*detail),earth,work_detail);
}
