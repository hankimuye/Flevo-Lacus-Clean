shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://scripts/papier_05Z.gdshaderinc"
#include "res://scripts/klif_05L.gdshaderinc"
#include "res://scripts/kerkwater_06O.gdshaderinc"
uniform vec3 water : source_color;
uniform vec3 shallow : source_color;
uniform bool show_shoal = false;
varying float fringe;
varying vec2 chart;
void vertex(){
	chart=VERTEX.xz;
	ivec2 cell=lattice(VERTEX.xz);
	float d=shore(VERTEX.xz,cell);
	vec2 edge=-CORNER-abs(VERTEX.xz);
	fringe=smoothstep(0.,.17,min(edge.x,edge.y))*(.52*smoothstep(-.24,0.,d)+.37*smoothstep(-.05,0.,d));
	if(show_shoal) {
		// Follow the local island shape in the model. The tint below
		// the water is independent of the dry surface and its height.
		float former=texelFetch(forms,cell,0).z;
		float bank=1.-smoothstep(.025,.43,former);
		float drowned=1.-smoothstep(.05,.34,extent.y);
		fringe=max(fringe,.52*bank*drowned);
	}
}
void fragment(){
	vec3 blue=mix(water,shallow,fringe);
	if(map_style>0.){
		float grain=pigment(chart/.85);
		blue=water_wash(blue,grain,fringe, .64+.36*(map_style-1.));
	}
	if(local_village && map_style>0.)blue=local_water(blue,chart,fringe);
	ALBEDO=blue;
}
