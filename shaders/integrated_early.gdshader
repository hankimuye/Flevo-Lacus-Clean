shader_type spatial;
uniform sampler2D field_a : filter_nearest, repeat_disable;
uniform sampler2D field_b : filter_nearest, repeat_disable;
uniform sampler2D colour_a : source_color, filter_nearest, repeat_disable;
uniform sampler2D colour_b : source_color, filter_nearest, repeat_disable;
uniform float fraction = 0.0;
varying vec3 terrain_colour;
void vertex() {
	vec4 a = textureLod(field_a, UV, 0.0);
	vec4 b = textureLod(field_b, UV, 0.0);
	vec4 v = mix(a,b,fraction);
	// The interpolated distance controls emergence, never a faded coastline.
	float h = clamp(v.r * 0.02, -8.0, 8.0);
	// Preserve exact stored source-anchor heights.
	if (fraction == 0.0) { h = a.g; }
	if (fraction == 1.0) { h = b.g; }
	VERTEX.y = h;
	NORMAL = normalize(vec3(-v.b,1.0,-v.a));
	terrain_colour = mix(textureLod(colour_a, UV, 0.0).rgb,textureLod(colour_b, UV, 0.0).rgb,fraction);
}
void fragment() {
	ALBEDO = terrain_colour;
	ROUGHNESS = 1.0;
}
