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
// The map can be rotated, tilted, or shown in a small viewport. Measure
// the actual ground footprint instead of assuming a fixed window height.
float road_pixel(vec2 p){
    return clamp(max(length(dFdx(p)),length(dFdy(p))),.025,22.);
}
// Centre lines are drawn in metres. Below a pixel their contribution
// falls with coverage; the dashes fade out before they start to crawl.
float road_stripe(float d,float pixel){
    float aa=.62*pixel;
    return (1.-smoothstep(.10-aa,.10+aa,abs(d)))*min(1.,.35/pixel);
}
float road_dashes(float s,float pixel){
    float aa=.62*pixel;
    float phase_road=abs(mod(s+5.,10.)-5.);
    return (1.-smoothstep(1.7-aa,1.7+aa,phase_road))*(1.-smoothstep(.65,1.85,pixel));
}
// Secondary roads and the proposed Spuiweg share a cross section.
// Keep the road bed visible at map scale without enlarging the paint.
vec3 local_road(vec3 col,float d,float major,float ready,float s,float pix){
    float aa=.65*pix;
    float paved=mix(2.48,3.8,major)+.74*pix;
    float verge=paved+mix(.85,1.65,major)+.55*pix;
    float grass=1.-smoothstep(verge-aa,verge+aa,d);
    float shoulder=1.-smoothstep(paved+.54-.65*pix,paved+.54+.65*pix,d);
    float asphalt=1.-smoothstep(paved-aa,paved+aa,d);
    vec3 edge=mix(vec3(.48,.574,.318),vec3(.967,.884,.687),smoothstep(.52,3.3,pix));
    col=mix(col,edge,grass*.95);
    col=mix(col,vec3(.826,.763,.622),shoulder);
    vec3 surface=mix(vec3(.403,.380,.337),vec3(.325,.344,.353),major);
    if(pix<1.85 && major>.5){
        float guide=road_stripe(d-3.39,pix);
        float centre=road_stripe(d,pix)*road_dashes(s,pix);
        surface=mix(surface,vec3(.98,.956,.832),max(centre,guide)*(1.-smoothstep(.72,1.85,pix)));
    }
    return mix(col,mix(vec3(.82,.633,.354),surface,ready),asphalt);
}
vec3 main_road(vec3 col,float d,float dual,float ready,float s,float pix){
    float aa=.65*pix;
    float paved=mix(5.1,12.85,dual)+1.55*pix;
    float verge=paved+2.55+.58*pix;
    vec3 edge=mix(vec3(.475,.55,.282),vec3(.971,.871,.666),smoothstep(.65,3.82,pix));
    col=mix(col,edge,1.-smoothstep(verge-aa,verge+aa,d));
    col=mix(col,vec3(.86,.814,.658),1.-smoothstep(paved+.62-aa,paved+.62+aa,d));
    vec3 surface=vec3(.211,.271,.307);
    if(pix<1.85){
        // Two lanes, a hard shoulder and an inside edge per carriageway.
        float guide=max(road_stripe(d-2.85,pix),road_stripe(d-10.05,pix));
        float lane=road_stripe(d-6.45*dual,pix)*road_dashes(s,pix);
        surface=mix(surface,vec3(.957,.948,.878),max(lane,guide*dual)*(1.-smoothstep(.72,1.85,pix)));
        surface+=vec3(.065,.055,.05)*dual*smoothstep(10.03-aa,10.03+aa,d);
    }
    float median=2.24+.27*pix;
    vec3 divider=mix(vec3(.495,.592,.347),vec3(.959,.873,.677),smoothstep(.5,3.9,pix));
    surface=mix(surface,divider,dual*(1.-smoothstep(median-aa,median+aa,d)));
    return mix(col,mix(vec3(.82,.633,.354),surface,ready),1.-smoothstep(paved-aa,paved+aa,d));
}
vec3 roads_and_forest(vec2 p,vec3 original,float h){
    if(route_span>=28500.)return original;
    float pix=road_pixel(p);
    ivec2 cell=ivec2(floor((p+vec2(4096.,12288.))/256.));
    if(any(lessThan(cell,ivec2(0))) || any(greaterThanEqual(cell,ivec2(128))))return original;
    vec3 shaded=wood_ground(p,original,smoothstep(-.05,.04,h),pix);
    vec2 index_data=road_texel(128*cell.y+cell.x).rg;
    int count=int(index_data.y);
    if(count==0)return shaded;
    float canal=1024.;
    float trunk=-100.,trunk_dual=0.,trunk_ready=0.,small=-100.,small_ready=0.;
    float main_dist=0.,main_s=0.,main_alpha=1.,small_dist=0.,small_s=0.,major=0.;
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
            if(road.x>2.5 && (route_span<4300. || built_frac<1.))continue;
            float dual=smoothstep(road.y-.33,road.y,route_year);
            float wide=mix(5.1,12.85,dual);
            if(wide-dist>trunk){
                trunk=wide-dist;
                trunk_dual=dual;
                trunk_ready=service;
                main_dist=dist;
                main_alpha=road.x>2.5?smoothstep(4300.,5700.,route_span):1.;
                if(pix<1.85)main_s=length(ab)*(along+clock_road.z/max(clock_road.w-clock_road.z,.00001));
            }
        }else{
            float w=mix(2.48,3.8,road.x);
            if(w-dist>small){
                small=w-dist;
                small_ready=service;
                small_dist=dist;
                major=road.x;
                // The construction clock stores cumulative length fractions.
                // Recover a continuous dash phase along each complete route.
                if(pix<1.85)small_s=length(ab)*(along+clock_road.z/max(clock_road.w-clock_road.z,.00001));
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
    if(small> -1.65-1.94*pix){
        line=local_road(line,small_dist,major,small_ready,small_s,pix);
        // Heden has a finer OSM survey. Fade the older line under its
        // streets instead of drawing two sets of stripes a few metres
        // apart. Keep the lock crossing and the map-scale connections.
        if(modern_buildings>0. && !hide_habitation){
            float osm=modern_buildings*(1.-smoothstep(3820.,4020.,p.x))
                *smoothstep(-1820.,-1710.,p.y)*(1.-smoothstep(.87,3.8,pix));
            line=mix(line,shaded,osm*smoothstep(-.05,.04,h));
        }
    }
    if(trunk> -2.55-2.78*pix)line=mix(line,main_road(line,main_dist,trunk_dual,trunk_ready,main_s,pix),main_alpha);
    return mix(original,line,1.-smoothstep(12200.,28500.,route_span));
}
