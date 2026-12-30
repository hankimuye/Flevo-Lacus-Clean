shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://scripts/papier_05Z.gdshaderinc"
// Keep the same pigment frequency on either side of the local mesh.
// The village is dimensionless, the later chart is in RD metres.
uniform float wavelength=1.;
varying vec2 chart;
void vertex(){chart=VERTEX.xz/wavelength;}
void fragment(){
	ALBEDO=water_wash(vec3(.27843,.49412,.60),pigment(chart),0.,.64+.36*(map_style-1.));
}
