shader_type spatial;
// DATED-1 reference fields only. Binary boundary, not an opacity fade.
uniform sampler2D cell_a : filter_nearest, repeat_disable;
uniform sampler2D cell_b : filter_nearest, repeat_disable;
uniform sampler2D vertex_a : filter_nearest, repeat_disable;
uniform sampler2D vertex_b : filter_nearest, repeat_disable;
uniform sampler2D background_map : source_color, filter_nearest, repeat_disable;
uniform vec4 ice_colour : source_color = vec4(0.9137255,0.9647059,0.9843137,1.0);
uniform float fraction : hint_range(0.0,1.0) = 0.0;

float shown_height(vec2 uv) {
	// Vertices are sampled at texel centres of the 401 x 401 lattice.
	vec2 tex_uv = (clamp(uv,vec2(0.0),vec2(1.0))*400.0+0.5)/401.0;
	vec2 v = mix(textureLod(vertex_a,tex_uv,0.0).rg,textureLod(vertex_b,tex_uv,0.0).rg,fraction);
	// The second field is a conservative bound on the nearest non-ice cell.
	// It keeps relief away from any exposed cell; the ramp is display-only.
	return 16000.0*smoothstep(0.0,120000.0,v.x)*smoothstep(0.0,2000.0,v.y);
}

void vertex() {
	VERTEX.y = shown_height(UV);
	vec2 lo = max(UV-vec2(1.0/400.0),vec2(0.0));
	vec2 hi = min(UV+vec2(1.0/400.0),vec2(1.0));
	float dx = (shown_height(vec2(hi.x,UV.y))-shown_height(vec2(lo.x,UV.y)))/max((hi.x-lo.x)*1600000.0,1.0);
	float dz = (shown_height(vec2(UV.x,hi.y))-shown_height(vec2(UV.x,lo.y)))/max((hi.y-lo.y)*1600000.0,1.0);
	NORMAL = normalize(vec3(-dx,1.0,-dz));
}

void fragment() {
	float d = mix(texture(cell_a,UV).r,texture(cell_b,UV).r,fraction);
	// Every source cell remains categorically ice-covered or exposed.
	ALBEDO = d >= 0.0 ? ice_colour.rgb : texture(background_map,UV).rgb;
	ROUGHNESS = 1.0;
}
