#include "res://scripts/ice_fields_06D.gdshaderinc"
#include "res://scripts/biomes_06D.gdshaderinc"
vec3 northern_colour(vec2 p) {
	vec2 uv=north_uv(p);
	vec2 q=ice_shore(uv);
	float coast=smoothstep(-2300.,2300.,q.y);
	float rim=smoothstep(0.,13500.,q.y);
	float width_ice=mix(1250.,110.,saale.z);
	float ice=smoothstep(-width_ice,width_ice,q.x);
	float depth=smoothstep(0.,mix(30000.,4800.,saale.z),q.x);
	float h=ice_surface_height(q,p);
	float dx=dFdx(h)/map_metres;
	float dz=dFdy(h)/map_metres;
	float light=clamp(-.33*dx-.23*dz,-.115,.083);
	vec3 snow=mix(vec3(.62,.82,.87),vec3(.912,.958,.965),depth)+vec3(light);
	vec3 sea=mix(vec3(.226,.421,.543),vec3(.332,.559,.649),1.-smoothstep(0.,97000.,-q.y));
	// Baseline for archived scenes and unresolved ground.
	float distance_ice=q.x;
	vec3 open_ground=mix(vec3(.744,.713,.525),land,1.-smoothstep(0.,295000.,-distance_ice));
	open_ground=mix(open_ground,vec3(.787,.781,.658),.78*(1.-smoothstep(0.,74000.,-distance_ice)));
	open_ground=mix(land,open_ground,smoothstep(90000.,390000.,map_metres*549.));
	// An empty ice mask has no physical distance. Keep exposed ground
	// neutral across all early maps instead of tinting it by a sentinel.
	if(climate_pair.x>=0.) open_ground=mix(land,open_ground,climate_pair.w*climate_pair.z);
	if(cover_tiles.w>0.){
		vec4 w=northern_habitat(uv);
		float known=clamp(dot(w,vec4(1.)),0.,1.);
		float fleck=paint_dab(p/53400.)+.52*paint_dab(p/14600.);
		float cold=(1.-empty_ice)*(1.-smoothstep(8500.,134000.,-q.x));
		float open_mix=clamp(cover_ink.y+.28*w.z-.51*w.w+.38*fleck-.28*cold,0.,1.);
		vec3 heath=mix(vec3(.457,.533,.496),vec3(.745,.659,.389),open_mix);
		vec3 gravel=mix(vec3(.740,.673,.514),vec3(.776,.799,.725),.82*cold+.13*w.w);
		// Patchy low growth, retaining extensive bare ground in the coldest
		// stages. The habitat mask below keeps unknown areas neutral.
		float pocket=smoothstep(-.16,.45,fleck)*smoothstep(.15,.65,cover_ink.z);
		vec3 low=mix(heath,vec3(.414,.530,.283),.68*pocket);
		vec3 plain=mix(low,gravel,clamp(cover_ink.z+.20*fleck+.41*cold-.50*pocket,0.,1.));
		vec3 trees=mix(vec3(.349,.554,.293),vec3(.222,.447,.359),cover_ink.w);
		float shade=tree_mark(w,q)*clamp(.98+.56*fleck,.54,1.15);
		// Leave a neutral, pale substrate wherever classes 0/5 have weight.
		vec3 substrate=mix(vec3(.747,.694,.551),gravel,cold);
		vec3 cover=mix(substrate,plain,known);
		cover=mix(cover,trees,clamp(shade,0.,.97))+.066*fleck;
		open_ground=mix(open_ground,cover,cover_tiles.w*(1.-.85*saale.z));
	}
	vec3 dry=mix(vec3(.837,.772,.575),open_ground,rim);
	// The last tile is a generalized view of the 9000 BCE RCE map.
	// It refines the dry part of the map during the camera approach only.
	if(valley_context>0.){
		vec2 q2=clamp((uv-.5)*4.+.5,vec2(.00125),vec2(.99875));
		vec2 forms=textureLod(ages,vec2(.75)+q2*.25,0.).rg;
		dry=mix(dry,river_plain,forms.x*valley_context);
		dry=mix(dry,ice_ground,forms.y*valley_context);
	}
	if(saale.z>0.) {
		float loc=urk_form(p);
		// Symmetric samples soften the four-kilometre overview's transition
		// to the local relief. No fine geographic texture is inferred.
		vec2 step_rd=vec2(105.,0.);
		vec2 relief_slope=vec2(urk_form(p+step_rd)-urk_form(p-step_rd),urk_form(p+step_rd.yx)-urk_form(p-step_rd.yx));
		float accent=clamp(dot(relief_slope,vec2(-.88,.64)),-.19,.18);
		vec3 boulder=mix(ice_ground,vec3(.85,.73,.58),.73*loc)+vec3(accent);
		dry=mix(dry,boulder,smoothstep(.0,.58,loc)*(1.-ridge_mix.y));
	}
	if(ridge_mix.x>0.) dry=exposed_ridge(dry,p,q);
	if(map_style>0.){
		float brush=pigment(p/46700.)+.53*pigment(p/5300.);
		sea=water_wash(sea,brush,1.-smoothstep(0.,94000.,-q.y),.85);
		vec3 meadow=vec3(.535,.633,.424);
		dry+=(1.-cover_tiles.w)*rim*(meadow-land)*.70*(1.-.52*valley_context);
		dry+=vec3(.139,.134,.112)*brush;
	}
	if(upland_weight>0.) {
		vec2 mountain=uplands(uv);
		float slope=mountain.y-128./255.;
		float strength=exposed_uplands(q);
		dry=mix(dry,vec3(.583,.464,.338),strength*.57*smoothstep(.04,.90,mountain.x));
		dry+=strength*slope*vec3(.43,.405,.378);
	}
	vec3 surface=mix(mix(sea,dry,coast),snow,ice);
	if(line_alpha>0.) {
		float dist=textureLod(present_line,uv,0.).r*4080.;
		// Avoid gaps in the orientation line at the Doggerland close scale.
		float width=map_metres;
		if(saale.x<0. && climate_pair.x>=0.)width=max(width,785.);
		if(saale.x>.5 && ridge_mix.y>0.) width=max(width,785.);
		float stroke=1.-smoothstep(width*.15,width*.88,dist);
		vec3 ink=mix(vec3(.965,.966,.834),vec3(.117,.235,.262),max(ice,coast));
		surface=mix(surface,ink,stroke*line_alpha);
	}
	return surface;
}
