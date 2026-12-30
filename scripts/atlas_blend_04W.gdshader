shader_type canvas_item;
render_mode unshaded;
uniform sampler2D closeup : filter_linear, repeat_disable;
uniform float local_part : hint_range(0,1);
void fragment(){
	// Both inputs are live orthographic scenes. The map and the working
	// hypothesis never exchange positions, elevations or vertex data.
	vec3 atlas=texture(TEXTURE,UV).rgb;
	vec3 local=texture(closeup,UV).rgb;
	COLOR=vec4(mix(atlas,local,local_part),1.);
}
