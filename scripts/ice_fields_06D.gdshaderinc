// RG stores separate signed distances, ice positive and dry land positive.
// Four by four tiles, each 400 x 400 with samples at cell centres.
uniform sampler2D ages : filter_linear, repeat_disable;
uniform sampler2D present_line : filter_linear, repeat_disable;
uniform float north_weight=0.;
uniform float north_scale=1.;
uniform float ice_stop=0.;
uniform float line_alpha=0.;
uniform float valley_context=0.;
uniform float map_metres=1400.;
vec2 north_uv(vec2 p) {
	vec2 d=vec2(.9981424878642082,.060922688058304024);
	return .5+vec2(dot(p,vec2(d.x,-d.y)),dot(p,d.yx))/1600000.;
}
vec2 age_field(vec2 uv, float k) {
	vec2 tile=vec2(mod(k,4.),floor(k*.25));
	vec2 within=clamp(uv,vec2(.00125),vec2(.99875));
	return textureLod(ages,(tile+within)*.25,0.).rg;
}
#include "res://scripts/saalien_05G.gdshaderinc"
#include "res://scripts/ruggen_05Q.gdshaderinc"
#include "res://scripts/weichsel_05F.gdshaderinc"
