shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D class_grid : filter_nearest, repeat_disable;
uniform sampler2D height_grid : filter_nearest, repeat_disable;
uniform sampler2D owner_grid : filter_nearest, repeat_disable;
uniform sampler2D emergence_grid : filter_nearest, repeat_disable;
uniform vec2 dry_progress;
uniform bool continuous_urk = false;
uniform vec3 land : source_color;
uniform vec3 water : source_color;
uniform vec3 bank : source_color;
uniform vec3 core : source_color;
uniform vec3 peat : source_color;
uniform vec3 emerged : source_color;
uniform vec3 mud : source_color;
uniform vec3 unknown : source_color;
varying vec2 world_point;
varying float hill;
varying float ground_height;
uniform sampler2D earlier : filter_nearest, repeat_disable;
uniform sampler2D later : filter_nearest, repeat_disable;
uniform float phase;
// Sampling coordinates change with the pair of source grids, never the mesh.
uniform vec4 shore_grid = vec4(-12288.,-21120.,320.,240.);
uniform float resolution_blend = 1.;
uniform float relief_blend = 1.;
// Schematic underlying hill remains. At early dates peat can cover it.
uniform float old_peat_cover = 0.;
// Same triangulation as the height field. Zero contribution in previous scenes.
uniform float type_amount = 0.;
uniform vec4 woodland = vec4(0.);
uniform float water_paint=0.;
uniform float bank_detail=0.;
uniform float lake_detail=0.;
uniform vec4 ridge_ink=vec4(0.);
uniform vec3 erf_yard=vec3(0.);
uniform vec4 ridge_yard=vec4(0.);
uniform vec3 levee_ink=vec3(0.);
uniform vec3 dune_ink=vec3(0.);
uniform vec4 camp_ink=vec4(0.);
uniform vec2 fen_ink=vec2(0.);
// Red and green distinguish valley and glacial ground. Blue carries
// schematic relief and alpha masks the unused part of the early source.
uniform float valley_amount = 0.;
uniform sampler2D forms_a : filter_linear, repeat_disable;
uniform sampler2D forms_b : filter_linear, repeat_disable;
uniform vec3 river_plain : source_color = vec3(.620, .447, .329);
uniform vec3 ice_ground : source_color = vec3(.467, .408, .529);
uniform bool long_clock = false;
uniform bool use_timing = false;
uniform sampler2D front_clock : filter_nearest, repeat_disable;
uniform sampler2D types_a : filter_linear, repeat_disable;
uniform sampler2D types_b : filter_linear, repeat_disable;
uniform vec3 intertidal : source_color = vec3(0.47059, 0.70980, 0.71765);
uniform vec3 salt_marsh : source_color = vec3(0.83137, 0.68627, 0.42745);
uniform vec2 later_polders;
uniform vec3 drowned : source_color;

// Only populated by the bridge scene. The extra patch is a subset of
// the same 64 m lattice. Zero values keep the historical coast untouched.
uniform sampler2D ramspol_grid : filter_nearest, repeat_disable;
uniform float accretion=0.;
uniform sampler2D close_shores : filter_linear, repeat_disable;
uniform float edge_detail=0.;
float bank_height(ivec2 cell,float initial) {
	ivec2 q=cell-ivec2(1498,1326);
	if(accretion>0. && q.x>=0 && q.y>=0 && q.x<64 && q.y<64) {
		float reach=texelFetch(ramspol_grid,q,0).r;
		if(reach>0.) {
			float amount=smoothstep(reach-.035,reach+.05,accretion);
			return mix(initial,4.,amount);
		}
	}
	return initial;
}

// Triangular interpolation is deliberately identical to region.sample_at().
// RGB = signed distance (metres), peat, submerged peat. No image dissolve.
// Only when endpoint signs differ, move through zero at a spatially
// smoothed fraction s. Values at either source year are unchanged.
float passage(float a,float b,float s) {
	if(s<=0. || s>=1.)return mix(a,b,phase);
	if(phase<s)return a*((s-phase)/s);
	return b*((phase-s)/(1.-s));
}
vec3 pair_at(ivec2 cell) {
	vec3 a=texelFetch(earlier,cell,0).rgb;
	vec3 b=texelFetch(later,cell,0).rgb;
	vec3 c=mix(a,b,phase);
	if(use_timing){
		vec2 bytes=texelFetch(front_clock,cell,0).rg;
		float crossing=long_clock ? dot(bytes,vec2(256.,1.))/257. : bytes.r;
		c.r=passage(a.r,b.r,crossing);
	}
	return c;
}
vec3 ancient(vec2 p) {
	vec2 pp=clamp((p-shore_grid.xy)/128.,vec2(0.),shore_grid.zw);
	ivec2 a=ivec2(min(floor(pp),shore_grid.zw-vec2(1.)));
	vec2 u=pp-vec2(a);
	ivec2 x=ivec2(1,0),z=ivec2(0,1);
	if(u.x+u.y<=1.){
		return pair_at(a)*(1.-u.x-u.y)+pair_at(a+x)*u.x+pair_at(a+z)*u.y;
	}
	return pair_at(a+x+z)*(u.x+u.y-1.)+pair_at(a+x)*(1.-u.y)+pair_at(a+z)*(1.-u.x);
}
// Feather the 128 m grid in the close river view. Symmetric samples
// affect pigment only, bounded by half a cell. Heights and tests for dry
// ground continue to use the original triangles, at every zoom level.
float river_wash(vec2 p,float d) {
	vec2 x=vec2(74.,0.);
	vec2 y=x.yx;
	vec2 l=vec2(60.,60.);
	vec2 r=vec2(60.,-60.);
	float around=ancient(p+x).x+ancient(p-x).x+ancient(p+y).x+ancient(p-y).x;
	around+=ancient(p+l).x+ancient(p-l).x+ancient(p+r).x+ancient(p-r).x;
	return d+clamp(.108*(around-8.*d),-64.,64.)*bank_detail*(1.-smoothstep(400.,650.,abs(d)));
}
// Near Urk a single wet cell borders cells with large positive values
// during the long handover to 5500 BCE. Blend their wetness, rather than
// averaging raw distances that can swallow the entire narrow channel.
// A compact, normalised kernel fades to zero at 2.5 grid steps.
// Only used for colour at close range. No new channel centreline.
float bank_weight(float d){
	float a=max(0.,1.-.16*d*d);
	return a*a*a;
}
// One compact sample of the signed field under the lake close-ups.
// At most half a cell of colour feathering, no editing of source heights.
// This pass is off at the regional scale where the two basins first join.
float lake_wash(vec2 p,float d){
	vec2 grid=(p-shore_grid.xy)/128.;
	ivec2 mid=ivec2(floor(grid+.5));
	vec2 f=grid-vec2(mid);
	float sum_m=0.;
	float total=0.;
	for(int j=-2;j<=2;j++){
		float row=bank_weight(float(j)-f.y);
		for(int i=-2;i<=2;i++){
			float w=row*bank_weight(float(i)-f.x);
			ivec2 cell=clamp(mid+ivec2(i,j),ivec2(0),ivec2(shore_grid.zw));
			sum_m+=w*pair_at(cell).x;
			total+=w;
		}
	}
	float feather=clamp(sum_m/total-d,-64.,64.);
	return d+lake_detail*feather*(1.-smoothstep(430.,650.,abs(d)));
}
float dune_wash(vec2 p,float d,float strength){
	vec2 grid=(p-shore_grid.xy)/128.;
	ivec2 mid=ivec2(floor(grid+.5));
	vec2 f=grid-vec2(mid);
	float damp=0.;
	float total=0.;
	for(int j=-2;j<=2;j++){
		float row=bank_weight(float(j)-f.y);
		for(int i=-2;i<=2;i++){
			float w=row*bank_weight(float(i)-f.x);
			float sample_m=pair_at(mid+ivec2(i,j)).x;
			damp+=w*(1.-smoothstep(-52.,104.,sample_m));
			total+=w;
		}
	}
	damp/=total;
	float wet_colour=1260.*(.278-damp);
	return mix(d,mix(max(350.,d),wet_colour,smoothstep(.01,.12,damp)),strength);
}
vec3 type_at(ivec2 cell) {
	vec3 a=255.*texelFetch(types_a,cell,0).rgb-128.;
	vec3 b=255.*texelFetch(types_b,cell,0).rgb-128.;
	if(!use_timing)return mix(a,b,phase);
	vec3 s=texelFetch(front_clock,cell,0).gba;
	if(long_clock)s.r=0.; // RG jointly encode the first shoreline, no sign change in tidal class.
	return vec3(passage(a.r,b.r,s.r),passage(a.g,b.g,s.g),passage(a.b,b.b,s.b));
}
vec3 habitat(vec2 p) {
	vec2 pp=clamp((p-shore_grid.xy)/128.,vec2(0.),shore_grid.zw);
	ivec2 a=ivec2(min(floor(pp),shore_grid.zw-vec2(1.)));
	vec2 u=pp-vec2(a);
	ivec2 x=ivec2(1,0),z=ivec2(0,1);
	if(u.x+u.y<=1.){
		return type_at(a)*(1.-u.x-u.y)+type_at(a+x)*u.x+type_at(a+z)*u.y;
	}
	return type_at(a+x+z)*(u.x+u.y-1.)+type_at(a+x)*(1.-u.y)+type_at(a+z)*(1.-u.x);
}
vec4 form_at(ivec2 cell) {
	return mix(texelFetch(forms_a,cell,0),texelFetch(forms_b,cell,0),phase);
}
vec4 form(vec2 p) {
	vec2 pp=clamp((p-shore_grid.xy)/128.,vec2(0.),shore_grid.zw);
	ivec2 a=ivec2(min(floor(pp),shore_grid.zw-vec2(1.)));
	vec2 u=pp-vec2(a);
	ivec2 x=ivec2(1,0),z=ivec2(0,1);
	if(u.x+u.y<=1.)return form_at(a)*(1.-u.x-u.y)+form_at(a+x)*u.x+form_at(a+z)*u.y;
	return form_at(a+x+z)*(u.x+u.y-1.)+form_at(a+x)*(1.-u.y)+form_at(a+z)*(1.-u.x);
}
float amount_at(ivec2 cell) {
	float owner=round(texelFetch(owner_grid,cell,0).r*255.);
	return owner==1.?dry_progress.x:(owner==2.?dry_progress.y:(owner==3.?later_polders.x:(owner==4.?later_polders.y:0.)));
}
#include "res://scripts/dal_05S.gdshaderinc"
#include "res://scripts/oever_05T.gdshaderinc"
#include "res://scripts/papier_05Z.gdshaderinc"
#include "res://scripts/stroken_06M.gdshaderinc"
#include "res://scripts/waterloop_06N.gdshaderinc"
uniform vec2 kust_phase=vec2(0.);
uniform vec4 strip_f1=vec4(0.);
uniform vec4 strip_f2=vec4(0.);
#include "res://scripts/glacial_05E.gdshaderinc"
#include "res://scripts/late_05I.gdshaderinc"
#include "res://scripts/winterijs_07C.gdshaderinc"
#include "res://scripts/kustinkt_05Z.gdshaderinc"
#include "res://scripts/heden_05J.gdshaderinc"
#include "res://scripts/haven_05N.gdshaderinc"
uniform float town_detail=0.;
uniform vec3 dock_pair;
#include "res://scripts/eiland_05K.gdshaderinc"
// A dormant bridge sampler holds the 4x4 phase atlas only near Urk.
#include "res://scripts/palen_05V.gdshaderinc"
#include "res://scripts/reede_06P.gdshaderinc"
#include "res://scripts/val_06Q.gdshaderinc"
vec3 dock_at(vec2 p,float k,float shore){
    if(k<0.)return vec3(0.);
    vec2 tile=vec2(mod(k,4.),floor(k*.25));
    vec2 uv=(p+vec2(80.,-80.))/vec2(800.,640.);
    vec3 mask=textureLod(close_shores,(tile+uv)*.25,0.).rgb;
    float west=(k<3.5)?smoothstep(72.,115.,p.x):smoothstep(-49.,-16.,p.x);
    float east=1.;
    if(k<6.5)east=1.-smoothstep(396.,435.,p.x);
    else if(k<7.5)east=1.-smoothstep(578.,605.,p.x);
    else if(k<8.5)east=1.-smoothstep(645.,675.,p.x);
    // Join the last straight reach to the island by interpolating
    // signed distance, so the edge has one shoreline throughout.
    if(k<6.5 && p.x>408. && p.x<435. && p.y>110. && p.y<375.){
        float slope=k<1.5?26./46.:(k<5.5?23./38.:15./28.);
        float d=174.+(p.x-435.)*slope-p.y;
        float signed_m=mix(shore*50.,d,1.-smoothstep(408.,435.,p.x));
        float land_part=smoothstep(-1.3,1.3,signed_m);
        return vec3(land_part,1.-land_part,mask.b*land_part*east)*smoothstep(110.,136.,p.y);
    }
    return mask*west*east*smoothstep(110.,136.,p.y);
}
vec3 port_layers(vec2 p,vec3 col,vec3 soil,vec3 sea,float shore){
    if(p.x< -78. || p.x>817. || p.y<82. || p.y>718.)return col;
    float t=new_section(p,dock_pair.z,dock_pair.x);
    vec3 edit=vec3(0.);
    if(p.x<700.)edit=mix(dock_at(p,dock_pair.x,shore),dock_at(p,dock_pair.y,shore),t);
    // Meet the 64 m wide, regional representation of the Urkervaart
    // downstream of the narrow lock without an abrupt change in width.
    if(p.x>=700. && p.y>458. && p.y<562.){
        float u=smoothstep(700.,812.,p.x);
        float lo=mix(495.,480.,u);
        float hi=mix(506.,544.,u);
        float wet=smoothstep(lo-1.,lo+1.,p.y)*(1.-smoothstep(hi-1.,hi+1.,p.y));
        float k=mix(step(9.,dock_pair.x),step(9.,dock_pair.y),t);
        edit=vec3(1.-wet,wet,0.)*k*(1.-smoothstep(790.,815.,p.x));
    }
    vec3 apron=mix(bank,vec3(.77,.677,.501),.54);
    vec3 base=mix(mix(land,emerged,.53),soil,smoothstep(-.24,.02,shore));
    vec3 dry=base*max(0.,edit.r-edit.b)+apron*edit.b;
    vec3 result=col*max(0.,1.-edit.r-edit.g)+dry+sea*edit.g;
    return mix(col,result,town_detail*(1.-modern_coast));
}
#include "res://scripts/routes_05O.gdshaderinc"
#include "res://scripts/spuiweg_06X1.gdshaderinc"
#include "res://scripts/erven_06S.gdshaderinc"
#include "res://scripts/weiland_06T.gdshaderinc"
void vertex(){
	VERTEX.xz*=north_scale;
	float focus=max(local_focus,island_focus);
	if(focus>0.){
		vec2 chart=VERTEX.xz;
		VERTEX.xz=refine_urk(chart,focus);
		if(modern_coast>0.)VERTEX.xz=mix(VERTEX.xz,widen_focus(chart),modern_coast);
	}
	vec2 p=VERTEX.xz;
	world_point=p;
	if(north_weight>=1.){
		hill=0.;
		VERTEX.y=ice_surface_height(ice_shore(north_uv(p)),p);
	}else{
	vec2 q=(p-vec2(250.,-125.))/vec2(650.,490.);
	vec2 r=(p-vec2(-300.,120.))/vec2(p.x < -300.?450.:1100.,p.y<120.?900.:550.);
	hill=mix(exp(-dot(r,r)),exp(-dot(q,q)),relief_blend);
	ivec2 cell=ivec2(clamp(round((p+vec2(80000.))/64.),vec2(0.),vec2(2500.)));
	float elevation=bank_height(cell,texelFetch(height_grid,cell,0).r);
	if(resolution_blend<1.) {
		vec3 former=ancient(p);
		elevation=mix(former.r*.01,elevation,resolution_blend);
		if(peat_margin.x>0.) {
			// Ease the exposed peat shoulder upward without displacing
			// any water, the interior or the existing high ground.
			float peat_slope=peat_margin.x*smoothstep(.05,.6,former.g)*(1.-hill);
			elevation+=.83*peat_slope*smoothstep(0.,1.45,elevation)*(1.-smoothstep(1.45,3.55,elevation));
		}
	}
	VERTEX.y=smoothstep(.0,mix(3.55,3.8,relief_blend),elevation)*mix(72.+260.*hill,21.+132.*hill,relief_blend);
	if(valley_amount>0. && resolution_blend<1.){
		vec4 shape=form(p);
		float above=smoothstep(0.,3.55,elevation);
		if(valley_shading)VERTEX.y=valley_height(p,shape,VERTEX.y,above);
		else VERTEX.y+=valley_amount*156.*(shape.b-112./255.)*above;
	}
	// Apparent height relative to the receding water. Keep the 1850 land fixed.
	if(resolution_blend>=1. && elevation<0.) {
		float amount=amount_at(cell);
		if(amount>0.) {
			float h=texelFetch(emergence_grid,cell,0).r+7.5*amount;
			VERTEX.y=14.*smoothstep(0.,3.8,h);
		}
	}
	if(island_mix>0.){
		float part=island_weight(p);
		if(part>0.)VERTEX.y=mix(VERTEX.y,island_relief(island_map(p)),part);
	}
	if(recent_phase>0.)VERTEX.y=late_relief(p,VERTEX.y,hill);
	if(town_detail>0. && island_mix>0.){
        float keep=town_detail*old_neighbourhood(p);
        float ground=village_level(p,island_relief(island_map(p)));
        VERTEX.y=mix(VERTEX.y,ground,keep);
    }
    if(modern_coast>0.)VERTEX.y=relief_now(p,VERTEX.y);
	if(north_weight>0.) {
        // At this join the verified crop is clear of water and ice.
        float tundra=72.+inherited_height(p,vec2(-4000.,4000.));
        VERTEX.y=mix(VERTEX.y,tundra,north_weight);
    }
	}
	if(spui_age>0. && !hide_habitation)VERTEX.y=spui_embankment(p,VERTEX.y);
	ground_height=VERTEX.y;
}
// Carry the 04C order of emergence on the native 64 m lattice.
// Height here is an ordering parameter, not a reconstruction of NAP.
vec4 sample_ground(ivec2 p) {
	float k=round(texelFetch(class_grid,p,0).r*255.);
	float base=bank_height(p,texelFetch(height_grid,p,0).r);
	float amount=amount_at(p);
	float positive=0.;
	float h=base;
	if (amount>0. && base<0.){
		float bed=texelFetch(emergence_grid,p,0).r;
		float threshold=-bed/7.5;
		h=amount<threshold ? base*(1.-amount/max(.000001,threshold)) : bed+7.5*amount;
		positive=1.;
	}
	vec4 g=vec4(h,positive,k==4.?1.:0.,k==0.?1.:0.);
	if(recent_phase>0.)return toward_reference(p,g);
	return g;
}
// The grid is sampled at 64 m centres. A narrow, dry strip can otherwise
// turn into a second strip of open lake behind the dike. Evaluate the
// landward edge in drawing metres on the 04C segments around the bridge.
// The narrow lock and canal by Urk have their own measured mask.
float at_line(float x,vec2 a,vec2 b){
	return mix(a.y,b.y,(x-a.x)/(b.x-a.x));
}
float ring_margin(vec2 p){
	if(p.y< -1300. && p.y> -11250. && abs(p.x)<320.)
		return p.x-at_line(p.y,vec2(-669.,-9.3),vec2(-11250.7,129.2));
	if(p.x>1100. && p.x<10191. && p.y>800. && p.y<5590.){
		float z;
		if(p.x<1602.)z=at_line(p.x,vec2(582.,613.),vec2(1602.,1345.));
		else if(p.x<3899.)z=at_line(p.x,vec2(1602.,1345.),vec2(3899.,4987.));
		else if(p.x<4235.)z=at_line(p.x,vec2(3899.,4987.),vec2(4235.,5312.));
		else if(p.x<4467.)z=at_line(p.x,vec2(4235.,5312.),vec2(4467.,5411.));
		else if(p.x<4656.)z=at_line(p.x,vec2(4467.,5411.),vec2(4656.,5460.));
		else z=at_line(p.x,vec2(4656.,5460.),vec2(10192.,5493.));
		return (z-p.y)*(p.x<3900. ? .54 : .83);
	}
	if(later_polders.x>=1. && p.x>2317. && p.x<3920. && p.y>5700. && p.y<7057.){
		float north=p.x<2626.?at_line(p.x,vec2(2317.,6374.),vec2(2626.,6236.)):
			at_line(p.x,vec2(2626.,6236.),vec2(3140.,5850.));
		float east=p.y<6046.?at_line(p.y,vec2(5850.,3140.),vec2(6046.,3136.)):
			(p.y<6353.?at_line(p.y,vec2(6046.,3136.),vec2(6353.,3362.)):
			at_line(p.y,vec2(6353.,3362.),vec2(7057.,3921.)));
		return min(p.y-north,east-p.x)*.8;
	}
	return -1000.;
}
void fragment(){
	if(north_weight>=1.){
		ALBEDO=northern_colour(world_point);
	}else{
	vec2 pp=clamp((world_point+vec2(80000.))/64.,vec2(0.),vec2(2500.));
	ivec2 a=ivec2(clamp(floor(pp),vec2(0.),vec2(2499.)));
	vec2 u=pp-vec2(a);
	ivec2 ix=ivec2(1,0),iz=ivec2(0,1);
	vec4 g=vec4(0.);
	if(resolution_blend>0.){
	if(u.x+u.y<=1.){
		g=sample_ground(a)*(1.-u.x-u.y)+sample_ground(a+ix)*u.x+sample_ground(a+iz)*u.y;
	}else{
		g=sample_ground(a+ix+iz)*(u.x+u.y-1.)+sample_ground(a+ix)*(1.-u.y)+sample_ground(a+iz)*(1.-u.x);
	}
	}
	float wet=0.;
	float estuary=0.;
	if(resolution_blend<1.){
		vec3 past=ancient(world_point);
		if(lake_detail>0. && abs(past.x)<650.)past.x=lake_wash(world_point,past.x);
		else if(bank_detail>0. && abs(past.x)<650.)past.x=river_wash(world_point,past.x);
		if(dune_ink.z>0.){
			float weight=dune_ink.z*(1.-smoothstep(1480.,2180.,length(world_point-dune_ink.xy)));
			if(weight>0.)past.x=dune_wash(world_point,past.x,weight);
		}
		// In the final interval refine only the spatial sampling of the same
		// RCE endpoint. Signed elevation, never output pixels, determines land.
		g=mix(vec4(clamp(past.x*.01,-8.,8.),0.,past.y,0.),g,resolution_blend);
		wet=past.z*(1.-resolution_blend);
		// Retain the longer falloff for tint only. The shore itself
		// still uses the original triangulation and the original zero.
		estuary=(1.-smoothstep(80.,3150.,-past.x))*(1.-resolution_blend);
	}
	// Only after drainage, before the independent RCE 2000 survey.
	if(dry_progress.y>=1. && recent_phase<1.){
		float d=ring_margin(world_point);
		float w=(1.-smoothstep(80.,128.,abs(d)))*(1.-recent_phase);
		g.xy=mix(g.xy,vec2(clamp(.12*d,-6.,5.),1.),w);
	}
	// The dike geometry already carries the bank line. In a bridge view
	// use it to eliminate the stair-step silhouette of fully drained grids.
	// Blend back to the original field well before the texture boundary.
	if(edge_detail>0. && town_detail<=0.) {
		bool east=world_point.x>10000.;
		vec2 local=world_point-(east?vec2(16954.,5486.):vec2(3570.,5510.));
		float w=edge_detail*(1.-smoothstep(600.,995.,max(abs(local.x),abs(local.y))));
		if (w>0. && dry_progress.y>=1. && (east || later_polders.x>=1.)) {
			vec2 uv=local/2048.+vec2(.5);
			uv.x=(uv.x+(east?1.:0.))*.5;
			vec2 shore=textureLod(close_shores,uv,0.).rg;
			float h_edge=max(shore.r,shore.g);
			g.x=mix(g.x,clamp(h_edge*.22,-6.,5.),w);
			g.y=mix(g.y,(east && shore.g>shore.r)?0.:1.,w);
		}
	}
	float island_part=0.;
	vec4 island_sample=vec4(0.);
	if(island_mix>0.){
		island_part=island_weight(world_point);
		if(island_part>0.){
			island_sample=island_map(world_point);
			if(town_detail>0. && island_year<1832.){
				island_sample.x=open_roadstead(world_point,island_sample.x,island_year);
			}
			float local_h=clamp(.02*max(island_sample.x,island_sample.y),-8.,8.);
			// Interpolate signed fields once, including in the overlap.
			float keep=town_detail*old_neighbourhood(world_point);
			if(recent_phase>0.)local_h=mix(local_h,signed_at(world_point),recent_phase*(1.-keep));
			g.x=mix(g.x,local_h,island_part);
			island_part*=1.-smoothstep(1990.,2000.,island_year)*(1.-keep);
		}
	}
	float built=max(0.,-g.z)*(1.-island_part);
	g.z=max(g.z,0.);
	float w_now=now_weight(world_point);
	float light_distance=g.x;
	vec2 local_ground=vec2(0.);
	if(w_now>0.){
		local_ground=ground_now(world_point);
		local_ground.r=fine_bank(world_point,local_ground.r);
		// Comparable signed distances in metres, scaled like the RCE field.
		// At full weight use the local sign even below NAP.
		// Limit the influence of very distant banks midway through the
		// transition. Narrow basins then emerge gradually instead of all
		// crossing zero in the final few frames. Both endpoints are exact.
		vec2 distance_pair=vec2(g.x,clamp(local_ground.r*.02,-8.,8.));
		// Shoreline compression is for land coverage only. Do not light
		// open water as a shoal while the two surveys overlap.
		light_distance=mix(distance_pair.x,distance_pair.y,w_now);
		float soften=1.6*smoothstep(0.,.42,w_now)*(1.-smoothstep(.7,1.,w_now));
		// In the future overview both sources already describe dry
		// polder here. Compressing two positive distances paints a
		// false strip of shore around the modern survey footprint.
		if(future_survey && min(distance_pair.x,distance_pair.y)>0.)soften=0.;
		distance_pair/=1.+soften*abs(distance_pair);
		g.x=mix(distance_pair.x,distance_pair.y,w_now);
	}
	float h=g.x;
	float dry=smoothstep(.25,.79,g.y);
	float wide_paint=clamp(map_style-1.,0.,1.);
	vec3 cover=vec3(0.);
	if(type_amount>0. && resolution_blend<1.) {
		vec3 codes=habitat(world_point);
		// Channels split wet and dry classes separately. A shoreline
		// moving over a flat therefore reveals land directly.
		vec3 w=map_style>0.?mix(vec3(3.2,3.2,3.2),vec3(26.,33.,30.),wide_paint):vec3(1.25);
		cover=smoothstep(-w,w,codes);
		g.z=mix(g.z,cover.b,type_amount);
	}
	// The stored weight falls with the disappearing footprint. Keep
	// surviving peat green on the land side until the margin reaches it.
	if(peat_margin.y>0. && resolution_blend<1.)g.z=max(g.z,mix(g.z,smoothstep(.055,.48,g.z),peat_margin.y));
	vec3 turf=map_style>0.?mix(vec3(.588,.689,.461),vec3(.500,.642,.435),wide_paint):land;
	vec3 bog=map_style>0.?mix(vec3(.403,.523,.317),vec3(.459,.601,.400),wide_paint):peat;
	vec3 old_land=mix(mix(turf,bog,g.z),core,hill*.84*(1.-old_peat_cover*g.z*(1.-resolution_blend)));
	if(valley_amount>0. && resolution_blend<1.) {
		vec4 details=form(world_point);
		vec2 codes=details.rg*255.-128.;
		vec2 width=vec2(1.4);
		if(valley_shading)width=clamp(.68*fwidth(codes),vec2(1.4),vec2(3.6));
		vec2 kinds=smoothstep(-width,width,codes);
		float bare=valley_amount*(1.-g.z);
		if(map_style>0.){
			// The separate valley and glacial fields remain legible on the
			// lesson map. In the large view use light, low-contrast wash.
			vec2 feather=max(width,vec2(3.2+wide_paint*9.8));
			kinds=smoothstep(-feather,feather,codes);
			vec3 high=mix(vec3(.525,.473,.536),vec3(.605,.654,.465),wide_paint);
			vec3 bed=mix(vec3(.725,.561,.361),vec3(.685,.729,.492),wide_paint);
			old_land=mix(old_land,high,bare*kinds.g);
			old_land=mix(old_land,bed,bare*kinds.r);
		}else{
			old_land=mix(old_land,ice_ground,bare*kinds.g);
			old_land=mix(old_land,river_plain,bare*kinds.r);
		}
		if(valley_shading)old_land=valley_light(old_land,world_point,details,bare*smoothstep(0.,3.55,h));
		g.w=max(g.w,1.-details.a);
	}
	old_land=mix(old_land,mix(salt_marsh,vec3(.581,.673,.449),wide_paint),cover.g*type_amount);
	if(map_style>0.){
		// A light sandy lip follows the existing signed edge. Leave the
		// cut face of peat islands to the dedicated bank renderer below.
		float lip=1.-smoothstep(.05,3.65,h);
		old_land+=vec3(.031,.033,.010)*lip;
		old_land+=vec3(.062,.056,.028)*wide_paint*type_amount*(1.-smoothstep(.0,7.8,h));
	}
	if(peat_margin.x>0. && resolution_blend<1.)old_land=peat_bank(old_land,world_point,h,g.z*(1.-cover.g*type_amount));
	else old_land=mix(bank,old_land,smoothstep(.0,3.65,h));
	vec3 new_land=mix(mud,emerged,smoothstep(.0,1.4,h));
	// Emphasise the old island silhouettes when water recedes around them.
	old_land=mix(old_land,core,.33*dry_progress.y*(1.-smoothstep(10000.,15300.,length(world_point-vec2(7100.,700.)))));
	float shade=.019*sin(world_point.x*.0012+world_point.y*.00067)+.016*cos(world_point.y*.0017);
	// A shortcut from the river valleys must match a visit via 1850.
	shade*=1.-.73*valley_amount*(1.-resolution_blend);
	vec3 field=mix(old_land,new_land,dry)*(1.+shade);
	float grain=0.;
	if(map_style>0.){
		grain=pigment(world_point/5300.);
		float close=town_detail*island_part;
		float detail=grain+.4*close*pigment(world_point/290.);
		field+=vec3(.155,.14,.12)*detail;
		// Derive the light from the actual displaced 3D surface, using
		// the same north-west light in both camera projections.
		vec3 pos=vec3(world_point.x,ground_height,world_point.y);
		vec3 slope=cross(dFdx(pos),dFdy(pos));
		slope*=sign(slope.y)/max(.00001,length(slope));
		float sun=clamp(dot(slope.xz,vec2(-.65,.50)),-.5,.5);
		field*=1.+.12*sun*(1.-g.z);
		if(island_part>0.)field=mix(field,island_field(world_point,island_sample)+vec3(.115,.108,.086)*detail,island_part);
	}else if(island_part>0.)field=mix(field,island_field(world_point,island_sample),island_part);
	// Shade the exposed face of the existing high ground. This follows
	// the moving bank and dies away as the timber protection takes over.
	if(continuous_urk && island_part>0. && town_detail>0. && island_year<1818.){
		float west=1.-smoothstep(-95.,160.,world_point.x);
		float south=smoothstep(-130.,85.,world_point.y);
		float rim=smoothstep(0.,14.,island_sample.x)*(1.-smoothstep(24.,73.,island_sample.x));
		float clay=west*south*rim*smoothstep(.10,.59,island_sample.w);
		float fade=1.-smoothstep(1750.,1818.,island_year);
		vec3 loam=vec3(.66,.468,.316)*(1.+.045*sin(.15*world_point.x+.085*world_point.y));
		field=mix(field,loam,.88*clay*fade*island_part*town_detail);
	}
	if(recent_phase>0.)field=mix(urk_light(world_point,field,built),field,town_detail*island_part);
	if(w_now>0.)field=town_now(world_point,field,local_ground,w_now);
	vec3 blue=mix(water,drowned,smoothstep(.04,.95,wet))*(1.+.117*(1.-smoothstep(.0,5.3,continuous_urk ? -light_distance : -h)));
	if(map_style>0.){
		float shore=1.-smoothstep(.0,6.6,-light_distance);
		float grain_water=grain+.4*town_detail*pigment(world_point/330.);
		float coast=max(shore,estuary*.68*wide_paint);
		blue=water_wash(blue,grain_water,coast,.64+.36*wide_paint);
		blue=mix(blue,vec3(.229,.488,.511)+.08*grain_water,.57*smoothstep(.04,.95,wet));
		vec3 flats=mix(vec3(.384,.642,.655),vec3(.174,.421,.522),wide_paint);
		blue=mix(blue,flats+vec3(.13,.129,.117)*grain_water+(.044+.115*wide_paint)*coast,cover.r*type_amount);
	}else blue=mix(blue,intertidal*(1.+shade),cover.r*type_amount);
	// Only pigments change. Keep the class key legible in the lesson view.
	if(water_paint>0. && map_style>0.){
		float local=1.-smoothstep(11500.,21500.,length(world_point-vec2(clamp(world_point.x,0.,12000.),clamp(world_point.y,0.,1700.))));
		float weight=local*mix(.16,1.,wide_paint);
		float wash=pigment(world_point/1350.);
		float grain_leaf=pigment(world_point/134.);
		float margin=1.-smoothstep(2.2,10.2,h);
		float wetland=max(cover.b,margin);
		float crown=mix(woodland.x,.55*woodland.y,wetland);
		vec3 meadow=mix(vec3(.445,.625,.293),vec3(.212,.46,.233),crown*.52+.23*wash);
		meadow=mix(meadow,vec3(.588,.607,.326),.55*wetland*woodland.z);
		vec3 greener=mix(field,meadow,.86)+.115*wash+.15*grain_leaf;
		if(fen_ink.x>0.){
			// A muted open bog, a broken fringe of reeds and sheltered
			// high ground. This wash does not feed the water or relief.
			float broken=wash+.40*grain_leaf;
			float fringe=(1.-smoothstep(1.7,6.6,h))*smoothstep(-.32,.22,broken);
			float moss=smoothstep(.22,.84,g.z)*(1.-.7*fringe);
			vec3 wet_ink=mix(vec3(.341,.517,.297),vec3(.632,.583,.313),smoothstep(-.46,.39,broken));
			vec3 clearing=mix(greener,wet_ink,.79*moss);
			clearing=mix(clearing,vec3(.693,.602,.273),.74*fringe*woodland.z);
			float near_homes=min(length(world_point),length(world_point-vec2(12032.,2176.)));
			float opening=(1.-smoothstep(210.,1680.,near_homes+620.*broken))*fen_ink.y;
			clearing=mix(clearing,vec3(.626,.685,.378),.68*opening);
			greener=mix(greener,clearing+.072*grain_leaf,fen_ink.x);
		}
		if(ridge_ink.z>0.){
			// Wet fringe at P14. The shoreline still comes from the atlas.
			float broken=wash+.48*grain_leaf;
			float fringe=1.-smoothstep(2.4,8.2,h-3.*broken);
			float extent=1.-smoothstep(1300.,2350.,length(world_point-ridge_ink.xy));
			float waterlogged=max(fringe,.44*ridge_ink.w+.21*cover.b);
			vec3 moss=mix(vec3(.257,.453,.259),vec3(.658,.566,.267),smoothstep(-.37,.64,broken+.34*ridge_ink.w));
			greener=mix(greener,moss+.16*grain_leaf,.78*extent*ridge_ink.z*waterlogged);
		}
		float levee=levee_ink.z*(1.-smoothstep(1020.,2030.,length(world_point-levee_ink.xy)));
		field=mix(field,greener,woodland.w*weight*(1.-cover.g*(1.-levee))*smoothstep(.08,1.83,h));
		blue=mix(blue,vec3(.023,.239,.361)+.064*grain,.85*water_paint*weight*smoothstep(.05,3.35,-h));
	}
	vec4 yard_ink=ridge_yard.w>0.?ridge_yard:camp_ink;
	if(yard_ink.w>0. && !hide_habitation){
		vec2 local=(world_point-yard_ink.xy)/yard_ink.z;
		float grain_ground=pigment(world_point/260.);
		float yard=length(local*vec2(.88,1.19))+.18*grain_ground;
		float trodden=(1.-smoothstep(.54,1.04,yard))*smoothstep(1.,2.8,h)*yard_ink.w;
		field=mix(field,vec3(.692,.545,.332)+.18*grain_ground,.87*trodden);
	}
	// Dated lake close-ups. Surface detail is locked to the world, so
	// pause, turning, scrubbing and rewinding all give the same water.
	if(lake_detail>0. && map_style>0.){
		float broken=pigment(world_point/335.);
		float reed=pigment(world_point/vec2(49.,61.));
		float edge=1.-smoothstep(2.2,7.,h+broken*1.7);
		float flood=smoothstep(.35,2.4,h)*woodland.w*lake_detail;
		vec3 lake_cover_ink=mix(vec3(.29,.486,.245),vec3(.69,.592,.31),smoothstep(-.43,.47,broken+.36*reed));
		field=mix(field,lake_cover_ink+.13*reed,flood*(.15+.46*edge));
		vec2 chart=vec2(world_point.x+.14*world_point.y,world_point.y-.09*world_point.x);
		float ripple=pigment(chart/vec2(208.,43.)+vec2(.7,1.9)*broken);
		float glint=smoothstep(.19,.42,ripple+.19*broken);
		float shallows=1.-smoothstep(.1,6.2,-h);
		vec3 wash=vec3(.043,.106,.133)*(ripple+.27*broken)+vec3(.126,.15,.14)*glint;
		blue+=lake_detail*(wash+vec3(.014,.053,.036)*shallows);
	}
	// Foot-worn ground at the doorway and a narrow opening in the hurdle.
	// Pigment follows the same terrain coordinates through camera turns.
	if(erf_yard.z>0. && !hide_habitation){
		vec2 q=world_point-erf_yard.xy;
		float grain_ground=pigment(q/64.);
		float rough=pigment(q/167.)+.39*grain_ground;
		float grass=length((q-vec2(555.,228.))/vec2(527.,401.))+.26*rough;
		float hay=1.-smoothstep(.59,1.05,grass);
		float yard=length((q-vec2(20.,50.))/vec2(442.,328.))+.19*rough;
		float trampled=1.-smoothstep(.50,1.04,yard);
		float along=clamp((q.x-14.)/480.,0.,1.);
		vec2 path=vec2(14.+480.*along,126.+80.*smoothstep(0.,.61,along)+13.*sin(4.*along));
		float track=(1.-smoothstep(13.,47.,length(q-path)+12.*rough))*(1.-smoothstep(.64,1.,along));
		vec3 ground=mix(field,vec3(.405,.565,.242)+.17*rough,.70*hay);
		ground=mix(ground,vec3(.71,.552,.335)+.14*rough+.07*grain_ground,max(.87*trampled,.70*track));
		field=mix(field,ground,erf_yard.z*smoothstep(1.,2.8,h));
	}
	if(kust_detail>0.)field=coastal_ink(field,blue,world_point,h,!hide_habitation);
	if(!hide_habitation && h>.20 && (kust_phase.x>0. || kust_phase.y>0.)){
		field=reclaimed_peat(field,world_point,h,strip_f1,kust_phase.x,kust_phase.x);
		field=reclaimed_peat(field,world_point,h,strip_f2,kust_phase.y,kust_phase.y);
	}
	if(strip_phase.x>0. && !hide_habitation && h>.20){
		field=reclaimed_peat(field,world_point,h,strip_nag,strip_phase.y,strip_phase.x);
		field=reclaimed_peat(field,world_point,h,strip_mar,strip_phase.z,strip_phase.x);
	}
	if(amsterdam>0. && island_part>0.){
		field=mix(field,pasture_urk(field,world_point,island_sample.x),amsterdam*island_part);
		blue=mix(blue,roadstead_urk(blue,world_point,island_sample.x),amsterdam*island_part);
	}
	if(!hide_habitation && town_detail>0. && island_part>0. && h>0. && island_year>=1835. && island_year<2005.)field=island_yard_06s(field,world_point);
	if(island_part>0. && town_detail>0. && h>0.){
        if(!hide_habitation && island_year>=1863. && world_point.x<225. && abs(world_point.y)<172.)
            field=civic_ink(field,world_point);
        if(january_flood>0.)field=storm_water(field,blue,world_point,island_sample);
    }
    if(vaarwater>0. && h<0.)blue=mix(blue,zuiderzee_ink(world_point,blue),vaarwater*smoothstep(.02,.8,-h));
	if(fishing_wake.w>1. && h<0.)blue=wake_ink(world_point,blue,fishing_wake,pigment(world_point/(fishing_wake.w*.07)));
	if(ijswinter>0.){
		float pixel=max(length(dFdx(world_point)),length(dFdy(world_point)));
		float wash=pigment(world_point/678.);
		blue=winter_water(world_point,blue,pixel,wash);
		// A light dusting on the land keeps the islands and roads legible.
		field=mix(field,vec3(.868,.881,.814),ijswinter*(.415+.24*wash));
	}
	float antialias=clamp(.65*fwidth(h),.015,1.25);
	// Dampen stair steps in the overview without shifting the zero contour.
	if(map_style>0. && type_amount>0.)antialias=max(antialias,(.93+.55*wide_paint)*type_amount*(1.-w_now));
	vec3 col=mix(blue,field,smoothstep(-antialias,antialias,h));
	if(town_detail>0.){
        if(island_year<1856. && island_part>0.){
            float amount=town_detail*island_part*(1.-smoothstep(1850.,1856.,island_year));
            col=mix(col,timber_screen(world_point,col,island_sample.x,island_year),amount);
        }
        col=port_layers(world_point,col,field,blue,h);
    }
	if(route_year>0.)col=roads_and_forest(world_point,col,h);
	if(spui_age>0. && !hide_habitation)col=spui_route(world_point,col);
	// Cross-map refinement occurs only in the verified ice-free, dry crop.
	if(north_weight>0.)col=mix(col,northern_colour(world_point),north_weight);
	if(reference_stroke>0.){
		float outline=reference_stroke*atlas_outline(world_point);
		col=mix(col,vec3(.096,.211,.261),outline);
	}
	ALBEDO=(g.w>.0001)?unknown:col;
	}
}
