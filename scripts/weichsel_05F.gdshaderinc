// The earlier atlas reuses the glacial sampler. xy = tiles, z = progress,
// w = source handover. Unused in the original scenes and after 25 ka.
uniform vec4 climate_pair=vec4(-1.,0.,0.,0.);
uniform vec2 climate_outer=vec2(0.);
vec2 climate_field(vec2 uv,float k) {
	if(saale.x>=0.)return age_field(uv,k)*1000.;
	vec2 tile=vec2(mod(k,10.),floor(k*.1));
	vec2 within=clamp(uv,vec2(.00125),vec2(.99875));
	return textureLod(ages,(tile+within)*.1,0.).rg*1000.;
}
// Minmod-limited slopes for monotone cubic Hermite interpolation.
// A stationary or reversing edge has zero slope at the common map.
vec2 climate_slope(vec2 l,vec2 r) {
	return .5*(sign(l)+sign(r))*min(abs(l),abs(r));
}
vec2 ice_shore(vec2 uv) {
	if(saale.x>.5)return saalian_shore(uv,climate_pair.x);
	if(climate_pair.x>=0.) {
		vec2 a=climate_field(uv,climate_pair.x);
		vec2 b=climate_field(uv,climate_pair.y);
		float u=climate_pair.z;
		// At the last dated Saalian tile use the identical source lookup
		// as the relative episode. Do not round-trip it through a cubic.
		if(saale.x==0. && u>=1.)return b;
		// During the handover the CPU already eased u. Interpolate the
		// distances before deriving colour and height, so a point with
		// matching signs stays on the same side of the margin throughout.
		if(climate_pair.w>.5) return clamp(mix(a,b,u),min(a,b),max(a,b));
		vec2 left=climate_field(uv,climate_outer.x);
		vec2 right=climate_field(uv,climate_outer.y);
		vec2 d=b-a;
		vec2 m0=climate_slope(a-left,d);
		vec2 m1=climate_slope(d,right-b);
		vec2 field=mix(a,b,u)+u*(1.-u)*((1.-u)*(m0-d)-u*(m1-d));
		return clamp(field,min(a,b),max(a,b));
	}
	float k=min(13.,floor(ice_stop));
	// Decode only the DATED-1 distances (glacial_region_05E.DATED_UNIT_M).
	// The older climate grids above store kilometres and share this sampler.
	return mix(age_field(uv,k),age_field(uv,k+1.),ice_stop-k)*64.;
}
// Generalized continental uplands. Height is illustrative. The existing
// palaeocoast and the ice margin completely determine exposure.
uniform float upland_weight=0.;
float exposed_uplands(vec2 q) {
	return upland_weight*smoothstep(6000.,22000.,q.y)*smoothstep(3000.,16000.,-q.x);
}
vec2 uplands(vec2 uv) {
	vec2 cell=clamp(uv*400.,vec2(.5),vec2(399.5))+vec2(0.,100.);
	return textureLod(present_line,cell/2048.,0.).ba;
}
float ice_surface_height(vec2 q,vec2 p) {
	float broad=72.+16000.*smoothstep(0.,120000.,q.x);
	float added=inherited_height(p,q);
	if(upland_weight>0.) added+=10500.*exposed_uplands(q)*uplands(north_uv(p)).x;
	if(saale.z<=0.)return broad+added;
	float close_h=72.+2250.*smoothstep(0.,16200.,q.x);
	return mix(broad,close_h,saale.z)+540.*urk_form(p)*(1.-ridge_mix.y)+added;
}
