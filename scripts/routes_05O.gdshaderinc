// Local map metres. The former tidal-clock unit is not needed in the
// polder era. Reuse it for a spatial line index and the stand register.
uniform float route_year=0.;
uniform float route_span=0.;
uniform bool forest_enabled=true;
vec4 road_texel(int i){
    return texelFetch(front_clock,ivec2(i%512,i/512),0);
}
vec3 wood_ground(vec2 p, vec3 base, float dry_bank, float pixel_size){
    vec2 q=(p+vec2(256.,2688.))/6.-.5;
    if(!forest_enabled || route_year<1954. || min(q.x,q.y)<0. || max(q.x,q.y)>510.)return base;
    ivec2 start_wood=ivec2(floor(q))+ivec2(0,96);
    vec2 f=fract(q);
    vec4 a=texelFetch(front_clock,start_wood,0);
    vec4 b=texelFetch(front_clock,start_wood+ivec2(1,0),0);
    vec4 c=texelFetch(front_clock,start_wood+ivec2(0,1),0);
    vec4 d=texelFetch(front_clock,start_wood+ivec2(1,1),0);
    vec4 weights=vec4((1.-f.x)*(1.-f.y),f.x*(1.-f.y),(1.-f.x)*f.y,f.x*f.y);
    weights*=vec4(a.w,b.w,c.w,d.w);
    float cover=dot(weights,vec4(1.));
    if(cover<.001)return base;
    float age=route_year-dot(weights,vec4(a.x,b.x,c.x,d.x))/cover;
    float species=dot(weights,vec4(a.y,b.y,c.y,d.y))/cover;
    float shade=dot(weights,vec4(a.z,b.z,c.z,d.z))/cover;
    vec3 evergreen=vec3(.118,.295,.253);
    vec3 broad=vec3(.206,.378,.206);
    vec3 mature=mix(broad,evergreen,smoothstep(1.,3.,species));
    vec3 leaf=mix(vec3(.443,.575,.277),mature,smoothstep(0.,17.,age));
    leaf*=mix(shade,1.,smoothstep(4.,10.,pixel_size));
    return mix(base,leaf,cover*dry_bank*smoothstep(0.,1.35,age));
}
vec3 roads_and_forest(vec2 p,vec3 original,float h){
    if(route_span>=28500.)return original;
    ivec2 cell=ivec2(floor((p+vec2(4096.,12288.))/256.));
    if(any(lessThan(cell,ivec2(0))) || any(greaterThanEqual(cell,ivec2(128))))return original;
    float pix=clamp(route_span/670.,.75,22.);
    vec3 shaded=wood_ground(p,original,smoothstep(-.05,.04,h),pix);
    vec2 index_data=road_texel(128*cell.y+cell.x).rg;
    int count=int(index_data.y);
    if(count==0)return shaded;
    float canal=1024.;
    float trunk=-100.,trunk_dual=0.,trunk_ready=0.,small=-100.,small_ready=0.;
    // Capsules meet at the shared node. The union is taken before
    // shading to avoid visible end caps or internal lines at junctions.
    for(int i=0;i<64;i++){
        if(i>=count)break;
        int node=int(index_data.x)+3*i;
        vec4 clock_road=road_texel(node+1);
        if(route_year<=clock_road.x)continue;
        float built_frac=clamp((route_year-clock_road.x)/(clock_road.y-clock_road.x),0.,1.);
        if(built_frac<=clock_road.z)continue;
        vec4 seg=road_texel(node);
        vec2 ab=seg.zw-seg.xy;
        vec2 rel=p-seg.xy;
        float along=clamp(dot(rel,ab)/max(dot(ab,ab),.00001),0.,1.);
        float edge=min(1.,(built_frac-clock_road.z)/max(clock_road.w-clock_road.z,.00001));
        float dist=length(rel-ab*min(edge,along));
        vec4 road=road_texel(node+2);
        if(road.x>3.5){
            canal=min(canal,dist);
            continue;
        }
        if(dist>99.)continue;
        float service=smoothstep(.73,1.,built_frac);
        if(road.x>1.5){
            // The Ketelbrug itself already has a deck and two 310 m
            // approaches. Only wide views need a line through the gap.
            if(road.x>2.5 && (route_span<5200. || built_frac<1.))continue;
            float dual=smoothstep(road.y-.33,road.y,route_year);
            float wide=mix(7.,15.5,dual)+2.03*pix;
            if(wide-dist>trunk){
                trunk=wide-dist;
                trunk_dual=dual;
                trunk_ready=service;
            }
        }else{
            float w=mix(2.85,4.7,road.x)+1.42*pix;
            if(w-dist>small){
                small=w-dist;
                small_ready=service;
            }
        }
    }
    // Replace the broad regional cells near the Urkervaart with a
    // continuous channel. Taper into the local survey at either end.
    if(canal<156.){
        float start=smoothstep(1050.,1380.,p.x)*(1.-smoothstep(8900.,9450.,p.x));
        float fix=start*smoothstep(1946.,1946.85,route_year)*(1.-smoothstep(110.,156.,canal))*(1.-now_weight(p));
        float halfwidth=21.5+.34*pix;
        vec3 bank_line=mix(vec3(.293,.491,.601),emerged,smoothstep(halfwidth-.74*pix,halfwidth+.74*pix,canal));
        shaded=mix(shaded,bank_line,fix);
    }
    vec3 line=shaded;
    vec3 sand=vec3(.82,.633,.354);
    float aa=.68*pix;
    if(small> -aa){
        float edge=smoothstep(-aa,aa,small);
        float inner=smoothstep(-aa,aa,small-1.18-.56*pix);
        vec3 road_colour=mix(sand,vec3(.395,.366,.318),small_ready);
        line=mix(line,vec3(.975,.882,.675),edge);
        line=mix(line,road_colour,inner);
    }
    if(trunk> -aa){
        float edge=smoothstep(-aa,aa,trunk);
        float inner=smoothstep(-aa,aa,trunk-1.45-.51*pix);
        float median=smoothstep(-aa,aa,trunk-14.-1.72*pix)*trunk_dual;
        vec3 paved=mix(vec3(.180,.259,.295),vec3(.929,.852,.662),median);
        line=mix(line,vec3(.977,.876,.68),edge);
        line=mix(line,mix(sand,paved,trunk_ready),inner);
    }
    return mix(original,line,1.-smoothstep(12200.,28500.,route_span));
}
