// Reuse the otherwise idle DEM slot during the regional journey.
// The 2000 RCE field holds signed shoreline distance on the 64 m grid.
// Suppress zero (unknown) cells and the shallow traces of narrow ditches.
uniform float reference_stroke=0.;
float atlas_outline(vec2 p){
	vec2 uv=(p/64.+1250.5)/2501.;
	vec2 r=vec2(3.5)/2501.;
	vec2 s=vec2(r.x,-r.y);
	float d=textureLod(local_dem,uv,0.).r;
	vec4 corners=vec4(textureLod(local_dem,uv+r,0.).r,textureLod(local_dem,uv-r,0.).r,
		textureLod(local_dem,uv+s,0.).r,textureLod(local_dem,uv-s,0.).r);
	float low=min(min(corners.x,corners.y),min(corners.z,corners.w));
	float high=max(max(corners.x,corners.y),max(corners.z,corners.w));
	float coast=smoothstep(2.15,3.05,-low)*smoothstep(.45,1.05,high);
	// Filter only the reference ink. Use the same symmetric footprint
	// at all bearings to reduce shimmer along the narrow polder dikes.
	vec2 k=vec2(1.1)/2501.;
	vec2 l=vec2(k.x,-k.y);
	d=.48*d+.13*(textureLod(local_dem,uv+k,0.).r+textureLod(local_dem,uv-k,0.).r+
		textureLod(local_dem,uv+l,0.).r+textureLod(local_dem,uv-l,0.).r);
	float slope=length(vec2(dFdx(d),dFdy(d)));
	float width=abs(d)/max(.10,slope);
	return coast*(1.-smoothstep(.0,1.18,width))*smoothstep(.05,.24,slope);
}
