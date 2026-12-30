shader_type spatial;
// An illustrative sweep restricted to the archived MIS 6 extent.
// The threshold is a relative display parameter, not time or ice velocity.
uniform sampler2D cell_field : filter_nearest, repeat_disable;
uniform sampler2D vertex_field : filter_nearest, repeat_disable;
uniform sampler2D background_map : source_color, filter_nearest, repeat_disable;
uniform vec4 ice_colour : source_color = vec4(0.9137255,0.9647059,0.9843137,1.0);
uniform float front_threshold = -4000.0;
uniform float front_relief_ramp = 60000.0;

float shown_height(vec2 uv) {
	vec2 sample_uv = (clamp(uv,vec2(0.0),vec2(1.0))*400.0+0.5)/401.0;
	vec2 field = textureLod(vertex_field,sample_uv,0.0).rg;
	// All four incident cells must already be ice-covered. The relief is
	// only a display ramp, with the exact archived height at maximum extent.
	return field.x*smoothstep(0.0,front_relief_ramp,front_threshold-field.y);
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
	vec2 field = texture(cell_field,UV).rg;
	// Categorical ice/no-ice; absolutely no coverage outside the envelope.
	ALBEDO = (field.x>0.5 && front_threshold>=field.y) ? ice_colour.rgb : texture(background_map,UV).rgb;
	ROUGHNESS = 1.0;
}
