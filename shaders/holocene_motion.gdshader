shader_type spatial;
render_mode cull_disabled;
uniform sampler2D class_pair : filter_nearest, repeat_disable;
uniform sampler2D timing_pair : filter_nearest, repeat_disable;
uniform sampler2D distance_a : filter_nearest, repeat_disable;
uniform sampler2D distance_b : filter_nearest, repeat_disable;
uniform sampler2D palette : source_color, filter_nearest, repeat_disable;
uniform float fraction = 0.0;
uniform int view_mode = 0;
uniform bool vegetation_proxy = false;

float height_map(vec2 point) {
	float d = mix(textureLod(distance_a, point, 0.0).r, textureLod(distance_b, point, 0.0).r, fraction);
	float t = clamp((d - 300.0) / 2000.0, 0.0, 1.0);
	return 200.0 * t * t * (3.0 - 2.0 * t);
}

void vertex() {
	float h = height_map(UV);
	vec2 lo = max(vec2(0.0), UV - vec2(1.0/400.0));
	vec2 hi = min(vec2(1.0), UV + vec2(1.0/400.0));
	float dx = (height_map(vec2(hi.x,UV.y)) - height_map(vec2(lo.x,UV.y))) / ((hi.x-lo.x)*120000.0);
	float dz = (height_map(vec2(UV.x,hi.y)) - height_map(vec2(UV.x,lo.y))) / ((hi.y-lo.y)*120000.0);
	VERTEX.y = h;
	NORMAL = normalize(vec3(-dx,1.0,-dz));
}

vec3 lookup_color(int code, int row) {
	return texture(palette, vec2((float(code)+0.5)/16.0,(float(row)+0.5)/4.0)).rgb;
}

void fragment() {
	ivec4 data = ivec4(round(texture(class_pair, UV) * 255.0));
	vec4 times = round(texture(timing_pair, UV) * 255.0);
	float geo_t = (times.r * 256.0 + times.g) / 65535.0;
	float land_t = (times.b * 256.0 + times.a) / 65535.0;
	int geo = fraction >= geo_t ? data.g : data.r;
	int landform = 0;
	if (geo == 1) {
		if (data.r == 1 && data.g == 1) { landform = fraction >= land_t ? data.a : data.b; }
		else { landform = data.r == 1 ? data.b : data.a; }
	}
	vec3 color = lookup_color(geo, 0);
	if (geo == 1) {
		if (view_mode == 0) { color = lookup_color(landform,2); }
		else if (view_mode == 2) { color = lookup_color(vegetation_proxy ? 1 : 0,3); }
		else if (view_mode == 3) { color = lookup_color(landform,1); }
	}
	ALBEDO = color;
	ROUGHNESS = 1.0;
}
