// Only active inside the optional scenario. Follow the same surface
// and map metres as the existing roads. Age is years after 2030.
uniform float spui_age=0.;
uniform vec2 spui_crossing;
uniform vec4 spui_storage;
float spui_length(vec2 p,vec2 a,vec2 b,float part) {
    vec2 d=b-a;
    return length(p-a-d*clamp(dot(p-a,d)/dot(d,d),0.,clamp(part,0.,1.)));
}
vec3 spui_route(vec2 p,vec3 col) {
    float pix=road_pixel(p);
    if(p.x<3110. || p.x>5530. || p.y< -1780. || p.y>1810.)return col;
    float t=spui_age;
    // A possible basin in the search area by the Urkerdwarspad.
    // Its banks stay clear of the current farms and the new road.
    if(t>5. && p.x>3610. && p.x<3980. && p.y< -400. && p.y> -1060.){
        vec2 spui_extent=spui_storage.zw-spui_storage.xy;
        vec2 axis=normalize(spui_extent);
        vec2 q=p-spui_storage.xy;
        float u=dot(axis,q);
        float v=dot(vec2(axis.y,-axis.x),q);
        float tip=min(length(spui_extent),(t-5.)*180.);
        float endcap=u-clamp(u,0.,tip);
        float edge=length(vec2(v,endcap));
        float depth=67.+4.*sin(u*.024)+6.*cos(u*.014);
        float growth=smoothstep(5.,5.55,t)*(1.-smoothstep(depth-10.,depth+4.,edge));
        float spui_bend=5.*sin(.018*u)-3.*sin(.006*u);
        float pond=13.+17.*smoothstep(0.,1.,sin(.013*u-1.));
        float d=length(vec2(v-spui_bend,endcap))-pond;
        vec3 spui_bank=mix(vec3(.66,.70,.365),vec3(.31,.534,.28),smoothstep(1.,18.,d));
        vec3 spui_water=mix(vec3(.204,.452,.54),vec3(.34,.608,.605),smoothstep(-16.,0.,d));
        col=mix(col,mix(spui_water,spui_bank,smoothstep(-pix,pix,d)),growth);
    }
    // Provincial preferred alignment, simplified between junctions.
    // The two approach stubs overlap the ramps but leave the span open.
    vec2 south=spui_crossing+vec2(24.,34.);
    vec2 north=spui_crossing-vec2(30.,43.);
    float r=10000.;
    if(p.y> -175.){
        vec2 a=vec2(5475.,1741.), b=vec2(5194.,1430.), c=vec2(4707.,774.);
        vec2 d=vec2(4332.,253.), e=vec2(4210.,152.), f=vec2(3993.,49.);
        vec2 g=vec2(3865.,-81.);
        r=spui_length(p,a,b,t/.35);
        if(t>.35)r=min(r,spui_length(p,b,c,(t-.35)/.65));
        if(t>1.){
            r=min(r,spui_length(p,c,d,(t-1.)/.54));
            r=min(r,spui_length(p,c,vec2(3830.,1403.),(t-1.)/.88));
        }
        if(t>1.54)r=min(r,spui_length(p,d,e,(t-1.54)/.13));
        if(t>1.67)r=min(r,spui_length(p,e,f,(t-1.67)/.19));
        if(t>1.86)r=min(r,spui_length(p,f,g,(t-1.86)/.15));
        if(t>2.01)r=min(r,spui_length(p,g,south,(t-2.01)/.04));
    }
    if(t>3.05 && p.y< -140.){
        vec2 h=vec2(3653.,-377.), i=vec2(3609.,-517.), j=vec2(3608.,-914.);
        vec2 k=vec2(3548.,-1112.), l=vec2(3347.,-1390.), m=vec2(3260.,-1580.);
        r=min(r,spui_length(p,north,h,(t-3.05)/.19));
        if(t>3.24)r=min(r,spui_length(p,h,i,(t-3.24)/.12));
        if(t>3.36)r=min(r,spui_length(p,i,j,(t-3.36)/.33));
        if(t>3.69)r=min(r,spui_length(p,j,k,(t-3.69)/.17));
        if(t>3.86)r=min(r,spui_length(p,k,l,(t-3.86)/.29));
        if(t>4.15)r=min(r,spui_length(p,l,m,(t-4.15)/.18));
        if(t>4.33)r=min(r,spui_length(p,m,vec2(3183.,-1715.),(t-4.33)/.15));
    }
    float paved=smoothstep(0.,.46,t-(1741.-p.y)*.00110-.87*smoothstep(118.,195.,-p.y));
    // Keep the marker phase fixed to the map along the northwest route.
    float station=dot(p,vec2(.55,.835));
    vec3 road=local_road(col,r,1.,paved,station,pix);
    if(t>3.5 && route_span>1900.){
        float link=min(r,spui_length(p,south,north,1.));
        road=mix(road,local_road(col,link,1.,paved,station,pix),smoothstep(1900.,2500.,route_span));
    }
    return mix(col,road,smoothstep(.0,.06,t));
}

// The polder lies below the canal in the exaggerated relief. Lift
// approaches gradually, keeping the canal surface and water mask intact.
float spui_embankment(vec2 p,float y){
    vec2 delta=p-spui_crossing;
    vec2 q=abs(vec2(dot(delta,vec2(.573576,.819152)),dot(delta,vec2(.819152,-.573576))));
    float crown=1.-smoothstep(73.,231.,q.x);
    float side=1.-smoothstep(19.,83.,q.y);
    float level=1.8*smoothstep(22.,45.,q.x);
    float amount=crown*side*smoothstep(1.87,2.45,spui_age);
    return mix(y,max(y,level),amount);
}
