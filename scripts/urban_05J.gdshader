shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_always, cull_back;

uniform float opacity : hint_range(0.,1.) = 0.;
uniform vec3 wall : source_color = vec3(.827,.704,.541);
uniform vec3 tile : source_color = vec3(.682,.358,.244);
uniform vec3 slate : source_color = vec3(.388,.450,.472);
uniform vec3 stone : source_color = vec3(.755,.742,.662);
varying vec3 paint;
void vertex(){
	// Class and baked directional shading, constant within each triangle.
	vec3 material=(UV.x<.5)?wall:((UV.x<1.5)?tile:(UV.x<2.5?slate:stone));
	paint=material*UV.y;
}
void fragment(){
	ALBEDO=paint;
	ALPHA=opacity;
}
