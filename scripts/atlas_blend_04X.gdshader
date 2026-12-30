shader_type canvas_item;
render_mode unshaded;
uniform sampler2D closeup : filter_linear,repeat_disable;
uniform sampler2D registered_terrain : filter_linear,repeat_disable;
uniform float local_part : hint_range(0,1);
uniform float map_part : hint_range(0,1);
void fragment(){
	vec3 col=texture(TEXTURE,UV).rgb;
	if(local_part>0.){
		vec3 near_color=texture(closeup,UV).rgb;
		if(map_part>0.)near_color=mix(near_color,texture(registered_terrain,UV).rgb,map_part);
		col=mix(col,near_color,local_part);
	}
	COLOR=vec4(col,1.);
}
