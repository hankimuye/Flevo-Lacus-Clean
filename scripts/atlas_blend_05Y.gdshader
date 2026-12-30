shader_type canvas_item;
render_mode unshaded;
uniform sampler2D wide_view : filter_linear,repeat_disable;
uniform sampler2D closeup : filter_linear,repeat_disable;
uniform sampler2D registered_terrain : filter_linear,repeat_disable;
uniform float map_aspect = 1.77777778;
uniform bool guided_crossing = false;
uniform float local_part : hint_range(0,1);
uniform float map_part : hint_range(0,1);

// A soft colour cue for timing only. No land mask or geographic position
// is written back. The two sources are live views of their own 3D terrain.
float land_tone(vec3 col){
	return smoothstep(-.05,.08,col.r-col.b);
}

// Estimate how much of a small neighbourhood has a land colour.
// Use the same estimate on both sides of each visible edge. Basing
// the weight on the centre pixel would leave a rim at the old shore.
float cover(sampler2D view_tex,vec2 uv){
	float sum=0.;
	for(int j=0;j<3;j++){
		float radius=j==0?.009:(j==1?.024:.057);
		for(int i=0;i<8;i++){
			float a=float(i)*.78539816+float(j)*.29;
			vec2 delta=vec2(cos(a)/map_aspect,sin(a))*radius;
			sum+=land_tone(textureLod(view_tex,uv+delta,0.).rgb);
		}
	}
	return sum/24.;
}

vec3 shoreline(sampler2D from_tex,sampler2D to_tex,vec2 uv,float t){
	if(t<=0.)return textureLod(from_tex,uv,0.).rgb;
	if(t>=1.)return textureLod(to_tex,uv,0.).rgb;
	vec3 a=textureLod(from_tex,uv,0.).rgb;
	vec3 b=textureLod(to_tex,uv,0.).rgb;
	// Avoid neighbourhood taps in flat water and on nearly equal ground.
	if(dot(abs(a-b),vec3(1.))>.024){
		float x=cover(from_tex,uv);
		float y=cover(to_tex,uv);
		float direction=smoothstep(-.24,.24,x-y)*2.-1.;
		float edge=clamp(.5+.69*direction*(x+y-1.),.14,.86);
		float width=guided_crossing?.30:.23;
		float pass=smoothstep(max(0.,edge-width),min(1.,edge+width),t);
		t=mix(t,pass,.87*smoothstep(.03,.31,abs(x-y)));
	}
	return mix(a,b,t);
}

void fragment(){
	vec3 col;
	if(local_part<=0.){
		col=texture(TEXTURE,UV).rgb;
	}else if(map_part<=0.){
		col=shoreline(wide_view,closeup,UV,local_part);
	}else if(map_part>=1.){
		col=shoreline(wide_view,registered_terrain,UV,local_part);
	}else{
		// Zoom and the year slider can be in flight at the same time.
		// Keep the corner weights continuous in both dimensions.
		col=shoreline(closeup,registered_terrain,UV,map_part);
		if(local_part<1.){
			vec3 older=shoreline(wide_view,closeup,UV,local_part);
			vec3 later=shoreline(wide_view,registered_terrain,UV,local_part);
			float overlap=4.*map_part*(1.-map_part);
			float weight=overlap/(overlap+1.-local_part);
			col=mix(mix(older,later,map_part),mix(texture(TEXTURE,UV).rgb,col,local_part),weight);
		}
	}
	COLOR=vec4(col,1.);
}
