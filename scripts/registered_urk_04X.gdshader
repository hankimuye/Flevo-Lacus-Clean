shader_type spatial;
render_mode unshaded,cull_disabled;
#include "res://scripts/papier_05Z.gdshaderinc"
uniform sampler2D koel : filter_linear,repeat_disable;
uniform sampler2D atlas : filter_linear,repeat_disable;
uniform vec3 sea : source_color;
uniform vec3 grass : source_color;
uniform vec3 mud : source_color;
uniform vec3 marsh : source_color;
uniform vec3 edge : source_color;
uniform vec3 loam : source_color;
uniform vec3 ink : source_color;
uniform vec3 gold : source_color;
uniform float phase;
uniform float key_alpha;
uniform int reference;
uniform bool soft_tidal_edge = false;
varying vec3 coast;
varying vec2 world_point;
varying vec2 relief;
varying vec2 classes;

// Soften the steps at the 70 m resolution of the later source for
// display only. Both reference lines use the unsmoothed classifications.
vec2 softened(vec2 p){
	// 5 x 5 binomial kernel, SD 45 m, below one native 70 m cell.
	vec2 step_uv=vec2(45./3300.,45./2400.);
	vec2 sum=vec2(0.);
	for(int j=-2;j<=2;j++){
		for(int i=-2;i<=2;i++){
			float wy=j==0?6.:(abs(j)==1?4.:1.);
			float wx=i==0?6.:(abs(i)==1?4.:1.);
			vec2 delta=vec2(float(i),float(j))*step_uv;
			sum.x+=wx*wy*textureLod(atlas,p+delta,0.).r;
			// Tidal colour only, never the land contour or the source line.
			if(map_style>0. && phase<.32)sum.y+=wx*wy*textureLod(koel,p+delta*.86,0.).b;
		}
	}
	return sum/256.;
}

void vertex(){
	vec2 p=VERTEX.xz;
	world_point=p;
	vec2 uv=(p+vec2(1650.,1200.))/vec2(3300.,2400.);
	vec3 a=textureLod(koel,uv,0.).rgb;
	float b=textureLod(atlas,uv,0.).r;
	vec2 soft=softened(uv);
	float d=mix(a.x,soft.x,phase);
	coast=vec3(d,a.x,b);
	classes=a.yz;
	if(map_style>0.)classes.y=soft.y;
	// A broad asymmetric high area on the southwest shoulder, with
	// a low eastern flank. This is a visual aid, never a surveyed DEM.
	vec2 q=(p-vec2(-590.,495.))/vec2(p.x< -590.?328.:495.,p.y<495.?268.:340.);
	float hill=exp(-dot(q,q));
	float exposed=clamp(.42+(.00085*(p.y-420.))-(.00115*(p.x+475.)),0.,1.);
	float bend=sin(.022*p.x-.035*p.y)+.65*cos(.042*p.x+.016*p.y);
	float bank=smoothstep(-4.,mix(166.,63.,exposed)+7.*bend,d);
	VERTEX.y=(17.+129.*hill+1.5*bend)*bank;
	relief=vec2(hill,VERTEX.y);
}

void fragment(){
	vec2 p=world_point;
	float d=coast.x;
	float h=relief.x;
	vec3 normal=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
	vec3 face=mat3(INV_VIEW_MATRIX)*normal;
	face*=sign(face.y);
	float sun=clamp(dot(face,normalize(vec3(-.6,.89,-.53))),-.23,1.);
	float tidal=1.-smoothstep(.0,.32,phase);
	float m=smoothstep(.04,.90,classes.y)*tidal;
	float softness=1.-smoothstep(70.,345.,max(-d,0.));
	float waves=sin(.085*p.y+.74*sin(.015*p.x+.01*p.y))*sin(.009*p.x-.029*p.y);
	// Let the mapped tidal tint recede into open water instead of
	// revealing the rectangular crop when the camera pulls back.
	if(soft_tidal_edge)m*=1.-smoothstep(80.,490.,-d);
	vec3 water=mix(sea,mud,.88*m);
	water+=softness*(vec3(.023,.055,.054)+.01*waves);
	float wash=smoothstep(0.,18.,min(1645.-abs(p.x),1195.-abs(p.y)));
	water=mix(sea,water,wash);
	vec3 turf=mix(grass,vec3(.27,.40,.23),.46*h);
	turf=mix(turf,marsh,smoothstep(.10,.85,classes.x)*tidal);
	float broad=.032*sin(.017*p.x+.013*p.y)+.018*cos(.033*p.y-.02*p.x);
	turf*=1.+broad;
	vec3 land=mix(edge,turf,smoothstep(0.,31.,d));
	float slope=h*smoothstep(.19,.62,1.-face.y);
	float strata=.043*cos(relief.y*.49)+.03*sin(p.x*.095+p.y*.088);
	land=mix(land,loam*(1.+strata),slope);
	land*=.79+.31*sun;
	if(map_style>0.){
		float grain=pigment(p/330.);
		float fade=smoothstep(0.,186.,min(1645.-abs(p.x),1195.-abs(p.y)));
		float fringe=clamp(.65*softness+.65*m,0.,1.)*fade;
		vec3 lit=water_wash(water,grain,fringe,.64+.36*(map_style-1.));
		water=mix(lit,mud,.36*m*fade);
		land+=vec3(.112,.104,.083)*grain;
	}
	float aa=max(1.,fwidth(d));
	vec3 col=mix(water,land,smoothstep(-aa*.54,aa*.54,d));
	float r=reference==1652?coast.y:coast.z;
	float px=abs(r)/max(.001,length(vec2(dFdx(r),dFdy(r))));
	float on=reference==0?0.:key_alpha;
	col=mix(col,ink,.88*on*(1.-smoothstep(1.55,2.7,px)));
	col=mix(col,gold,on*(1.-smoothstep(.70,1.55,px)));
	ALBEDO=col;
}
