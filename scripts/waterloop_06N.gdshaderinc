// The narrow outlet crosses several dry raster cells. This symbol follows
// low areas between surviving pools. Never modify the signed terrain field.
uniform float kust_detail=0.;
float bank_segment(vec2 p,vec2 a,vec2 b){
	vec2 v=b-a;
	return length(p-a-v*clamp(dot(p-a,v)/dot(v,v),0.,1.));
}
vec3 coastal_ink(vec3 field,vec3 blue,vec2 p,float h,bool planted){
	vec2 q=p-vec2(17400.,-14000.);
	if(abs(q.x)<2850. && abs(q.y)<4100.){
		float fine=pigment(p/61.);
		float coarse=pigment(p/207.);
		q+=vec2(coarse,fine)*vec2(63.,17.);
		float d=bank_segment(q,vec2(-1580.,-3210.),vec2(-743.,-2170.));
		d=min(d,bank_segment(q,vec2(-743.,-2170.),vec2(-1010.,-1390.)));
		d=min(d,bank_segment(q,vec2(-1010.,-1390.),vec2(-394.,-1185.)));
		d=min(d,bank_segment(q,vec2(-394.,-1185.),vec2(-39.,-526.)));
		d=min(d,bank_segment(q,vec2(-39.,-526.),vec2(-19.,98.)));
		d=min(d,bank_segment(q,vec2(-19.,98.),vec2(638.,584.)));
		d=min(d,bank_segment(q,vec2(638.,584.),vec2(1670.,1225.)));
		d=min(d,bank_segment(q,vec2(1670.,1225.),vec2(2040.,2030.)));
		float ink_amount=kust_detail*smoothstep(-3110.,-1800.,q.y)*(1.-smoothstep(1380.,2000.,q.y));
		float brook_width=68.+48.*smoothstep(-1040.,790.,q.y)+22.*fine;
		float edge=d-brook_width;
		vec3 earth_tint=mix(vec3(.52,.482,.249),vec3(.32,.463,.213),smoothstep(9.,61.,edge));
		vec3 channel_tint=mix(blue*vec3(.57,.76,.89),blue, smoothstep(-100.,-6.,edge));
		vec3 ink=mix(channel_tint+.045*fine,earth_tint+.108*coarse,smoothstep(-9.,12.,edge));
		field=mix(field,ink,ink_amount*(1.-smoothstep(45.,128.,edge)));
		if(planted){
			float yard=length((q-vec2(-625.,-30.))/vec2(255.,850.))+.24*coarse;
			float ribbon=1.-smoothstep(.52,1.21,yard);
			field=mix(field,vec3(.628,.511,.266)+.16*fine+.1*coarse,ribbon*.72*ink_amount);
		}
	}
	vec2 s=p-vec2(11900.,1930.);
	if(abs(s.x)<2750. && abs(s.y)<4180. && h>0.){
		float fen_light=pigment(p/231.)+.32*pigment(p/53.);
		float ink_amount=kust_detail*(1.-smoothstep(2130.,2690.,abs(s.x)))*(1.-smoothstep(3170.,4110.,abs(s.y)));
		float wet=1.-smoothstep(.5,5.4,h+fen_light*2.);
		vec3 sod=mix(vec3(.298,.508,.205),vec3(.632,.552,.247),wet)+fen_light*.17;
		field=mix(field,sod,.72*ink_amount*smoothstep(0.,2.,h));
	}
	return field;
}
