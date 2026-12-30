// In the polder years the glacial atlas is dormant. Reuse both of its
// filtered units, keeping GL Compatibility at 16 samplers on the terrain.
uniform float island_mix=0.;
uniform float island_focus=0.;
uniform float island_year=1850.;
uniform float coast_year=0.;
uniform vec4 early_growth=vec4(1.,0.,0.,0.);
uniform vec4 late_growth=vec4(0.);
uniform vec3 village : source_color = vec3(.751,.417,.275);

float island_weight(vec2 p){
	vec2 q=abs(p-vec2(704.,-256.));
	vec2 w=1.-smoothstep(vec2(1500.,1616.),vec2(1984.,1984.),q);
	return island_mix*w.x*w.y;
}
vec2 island_uv(vec2 p){
	return (p/8.+vec2(168.5,288.5))/513.;
}
// x = signed shore in metres, y = ground inside the ring, z = time
// since exposure, w = high ground of the boulder clay core.
vec4 island_map(vec2 p){
	vec4 s=textureLod(ages,island_uv(p),0.);
	float shore=mix(s.r,s.g,coast_year);
	float age=dry_progress.y-s.a;
	vec2 r=(p-vec2(82.,-19.))/vec2(352.,224.);
	return vec4(shore,min(s.b,600.*age),age,exp(-dot(r,r)));
}
float island_relief(vec4 s){
	float old=smoothstep(0.,48.,s.x)*(11.+69.*s.w);
	float fresh=6.*smoothstep(0.,44.,s.y);
	return max(old,fresh);
}
vec3 island_field(vec2 p,vec4 s){
	vec2 uv=island_uv(p)*vec2(1.,.5);
	float town_cover=dot(textureLod(present_line,uv,0.),early_growth)
		+dot(textureLod(present_line,uv+vec2(0.,.5),0.),late_growth);
	// Keep the former shore as a low step and a change of soil colour.
	// Sandy margins soften as the drained land turns green.
	float grass=smoothstep(.0,.26,s.z)*(.50+.50*smoothstep(1942.7,1946.,island_year));
	vec3 polder=mix(mud,emerged,grass);
	float bank_width=mix(30.,8.,grass);
	vec3 island=mix(land,core,.41+.55*s.w);
	island=mix(bank,island,smoothstep(0.,bank_width,s.x));
	float margin=smoothstep(-9.,15.,s.x);
	vec3 soil=mix(polder,island,margin);
	// The former island is the sole building domain until after the war.
	float extent=mix(smoothstep(-1.,6.,s.x),1.,smoothstep(1945.,1950.,island_year));
	vec3 roofs=mix(town,village,smoothstep(.31,.97,town_cover));
	// A fine dot screen reads as cartographic texture at village scale.
	// It is anchored to ground coordinates, with no building footprints.
	float coverage=hide_habitation ? 0. : extent*smoothstep(.09,.69,town_cover);
	vec2 grid=mat2(vec2(.866,.5),vec2(-.5,.866))*p/19.;
	vec2 phase_uv=fract(grid)-.5;
	float width_px=max(length(dFdx(grid)),length(dFdy(grid)));
	float ink=(1.-smoothstep(.18,.52,width_px))*(1.-smoothstep(.12,.38,length(phase_uv)));
	roofs=mix(roofs,bank,.09+.24*ink);
	// Near the ground actual roof silhouettes take over from the
    // diagrammatic stipple. Hold back the coarse 1850 tint at the start.
    float built=town_detail*old_neighbourhood(p);
    vec3 tint=mix(roofs,mix(bank,soil,.24),built);
    float falloff=mix(1.,.57*smoothstep(1832.,1870.,island_year),built);
    soil=mix(soil,tint,coverage*(.88-.18*s.w)*falloff);
	// Low-angle shadow on the inside of the historic shoreline.
	soil*=1.-.11*grass*(1.-smoothstep(0.,27.,abs(s.x)));
	vec2 d=(p-vec2(82.,-19.))/vec2(352.,224.);
	return soil*(1.-.48*s.w*(d.x+.84*d.y));
}
