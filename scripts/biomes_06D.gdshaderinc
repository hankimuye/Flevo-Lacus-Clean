// Shares the 05Q reference texture. Clamp *within* each subimage.
uniform vec4 cover_tiles = vec4(0.);
uniform float empty_ice = 0.;
uniform vec4 cover_ink = vec4(0.);
vec4 coarse_weights(vec2 uv,float tile) {
	vec2 xy=clamp(uv*50.,vec2(.5),vec2(49.5))+vec2(tile*50.,0.);
	return vec4(textureLod(present_line,xy/2048.,0.).ba,
		textureLod(present_line,(xy+vec2(0.,50.))/2048.,0.).ba);
}
vec4 northern_habitat(vec2 uv) {
	return mix(coarse_weights(uv,cover_tiles.x),coarse_weights(uv,cover_tiles.y),cover_tiles.z);
}
float tree_mark(vec4 weights,vec2 q) {
	return dot(weights.xy,vec2(1.,.59))*cover_ink.x*mix(smoothstep(13000.,78000.,-q.x),1.,empty_ice);
}
