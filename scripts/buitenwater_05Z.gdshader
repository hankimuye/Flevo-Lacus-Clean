shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://scripts/papier_05Z.gdshaderinc"
#include "res://scripts/golven_07C.gdshaderinc"
// The village is dimensionless (wavelength .85). The later chart is in
// RD metres (330) and keeps its broad wash without the village ripples.
uniform float wavelength=1.;
uniform vec3 village_blue : source_color=vec3(0.27843137,0.49411765,0.6);
varying vec2 chart;
void vertex(){chart=VERTEX.xz;}
void fragment(){
	bool village=wavelength<1.;
	vec3 base=village?village_blue:vec3(.27843,.49412,.60);
	vec3 blue=water_wash(base,pigment(chart/wavelength),0.,.64+.36*(map_style-1.));
	if(village && map_style>0.)blue=village_waves(blue,0.,wave_pattern(chart));
	ALBEDO=blue;
}
