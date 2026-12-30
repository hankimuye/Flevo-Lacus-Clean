shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_opaque;
uniform sampler2D class_grid : filter_nearest, repeat_disable;
uniform sampler2D height_grid : filter_nearest, repeat_disable;
uniform vec4 land_color : source_color = vec4(0.443, 0.584, 0.380, 1.0);
uniform vec4 coast_color : source_color = vec4(0.725, 0.686, 0.490, 1.0);
uniform vec4 upland_color : source_color = vec4(0.298, 0.455, 0.318, 1.0);
uniform vec4 water_color : source_color = vec4(0.278, 0.494, 0.600, 1.0);
uniform vec4 unknown_color : source_color = vec4(0.608, 0.608, 0.580, 1.0);
varying vec2 local_xz;

void vertex() {
	local_xz = VERTEX.xz;
}

vec3 vertex_color_for(float h) {
	// Same source palette and saturated 320 m coast tint as landscape.gd.
	// h is a schematic signed carrier, not terrain elevation.
	return mix(mix(coast_color.rgb, land_color.rgb, clamp(h / 6.4, 0.0, 1.0)),
		upland_color.rgb, clamp(h / 240.0, 0.0, 1.0));
}

void fragment() {
	vec2 grid = clamp((local_xz + vec2(80000.0)) / 64.0, vec2(0.0), vec2(2500.0));
	ivec2 cell = ivec2(clamp(floor(grid), vec2(0.0), vec2(2499.0)));
	vec2 u = grid - vec2(cell);
	// Inherited local mesh triangles [a,b,c] and [b,d,c].
	ivec2 a = cell;
	ivec2 b = cell + ivec2(1,0);
	ivec2 c = cell + ivec2(0,1);
	ivec2 d = cell + ivec2(1,1);
	ivec2 p0 = a;
	ivec2 p1 = b;
	ivec2 p2 = c;
	vec3 weights = vec3(1.0-u.x-u.y,u.x,u.y);
	if (u.x+u.y > 1.0) {
		p0 = d;
		p1 = c;
		p2 = b;
		weights = vec3(u.x+u.y-1.0,1.0-u.x,1.0-u.y);
	}
	float k0 = texelFetch(class_grid,p0,0).r;
	float k1 = texelFetch(class_grid,p1,0).r;
	float k2 = texelFetch(class_grid,p2,0).r;
	// Never infer a coastline across an unclassified sample.
	if ((k0 < 0.5/255.0 && weights.x > 0.0) ||
	    (k1 < 0.5/255.0 && weights.y > 0.0) ||
	    (k2 < 0.5/255.0 && weights.z > 0.0)) {
		ALBEDO = unknown_color.rgb;
	} else {
		float h0 = texelFetch(height_grid,p0,0).r;
		float h1 = texelFetch(height_grid,p1,0).r;
		float h2 = texelFetch(height_grid,p2,0).r;
		float h = dot(vec3(h0,h1,h2),weights);
		vec3 tint = vertex_color_for(h0)*weights.x + vertex_color_for(h1)*weights.y + vertex_color_for(h2)*weights.z;
		ALBEDO = h > 0.0 ? tint : water_color.rgb;
	}
}
