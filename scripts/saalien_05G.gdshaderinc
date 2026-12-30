// x = -1 inactive, 0 early climate series, 1 relative MIS 6 episode.
// y is a relative sweep coordinate. z = camera approach, w = ridge growth.
uniform vec4 saale=vec4(-1.,0.,0.,0.);
vec2 saalian_shore(vec2 uv,float k) {
	vec2 anchor=age_field(uv,k);
	vec2 limit=age_field(uv,14.);
	float reach=saale.y-age_field(uv,15.).r;
	float edge=max(anchor.r,min(limit.r,reach));
	// Freeze both branches at the identical undated maximum.
	edge=mix(edge,limit.r,smoothstep(310.,340.,saale.y));
	float ground=mix(anchor.g,limit.g,smoothstep(-1030.,-430.,saale.y));
	return vec2(edge,ground)*1000.;
}
float urk_form(vec2 p) {
	if(saale.w<=0. || saale.z<=0.) return 0.;
	// This channel is indexed in local RD metres around Urk, not in the
	// north-up 1600 km coordinates of the red channel in the same tile.
	return age_field(.5+p/25600.,15.).g*saale.w*smoothstep(.05,.88,saale.z);
}
