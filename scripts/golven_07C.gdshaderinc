// Village coordinates, not UVs of either mesh. Both water surfaces use
// exactly the same wavelengths, pigment and sky reflection at their join.
vec3 village_waves(vec3 base,float edge,vec2 pattern){
	float sweep=pattern.x;
	float breeze=pattern.y;
	vec3 ripple=vec3(.073,.121,.13)*(breeze+.61*sweep);
	vec3 ink=mix(base,vec3(.029,.222,.339),.42)+ripple;
	ink+=vec3(.112,.147,.164)*smoothstep(.28,.52,breeze+.24*sweep);
	ink=mix(ink,vec3(.209,.557,.567)+.12*sweep,edge*.79);
	return ink+vec3(.25,.239,.17)*smoothstep(.61,.89,edge+.17*breeze);
}
vec2 wave_pattern(vec2 p){
	float sweep=pigment(p/.34);
	float breeze=pigment(vec2(p.x+.13*p.y,p.y-.096*p.x)/vec2(.197,.034)+sweep*.66);
	return vec2(sweep,breeze);
}
