// Short storm on the 1916 island. This is a temporary colour layer on the
// low meadow, never a new coastline or an interpolated bathymetric survey.
uniform float january_flood=0.;
vec3 storm_water(vec3 field,vec3 blue,vec2 p,vec4 site){
    float meadow=smoothstep(265.,550.,p.x-.27*p.y)*(1.-smoothstep(.08,.32,site.w));
    float surge=january_flood*meadow;
    float depth=(site.x+4.*pigment(p/84.))/490.;
    float wetness=smoothstep(0.,.12,surge-depth)*smoothstep(0.,.11,surge);
    float ripples=pigment(p/vec2(37.,5.))+.42*pigment(p/vec2(18.,3.));
    vec3 shallows=mix(blue,vec3(.22,.52,.60),.47)+.096*ripples;
    return mix(field,shallows,wetness);
}
vec3 civic_ink(vec3 field,vec2 p){
    vec2 school=school_plan(p);
    vec2 camp=camp_plan(p);
    vec2 hall=council_plan(p);
    float a=civic_sites.x*soft_rect(hall,vec2(25.5,16.),3.);
    float b=civic_sites.y*soft_rect(school+vec2(0.,3.),vec2(31.,17.),3.);
    float c=civic_sites.z*soft_rect(camp,vec2(38.,16.),1.7);
    float cover=max(a,max(b,c));
    if(cover<.001)return field;
    float grain=pigment(p/3.1)+.53*pigment(p/.66);
    vec3 earth=mix(field,vec3(.70,.574,.396)+.084*grain,.78);
    if(c>.0){
        float walk=soft_rect(camp,vec2(34.,11.6),.92);
        earth=mix(field+.049*grain,earth,.66*walk);
    }
    float shade=max(a*soft_rect(hall-vec2(3.7,3.),vec2(22.,11.),1.3),
        b*soft_rect(school-vec2(3.,1.7),vec2(27.,10.),1.));
    shade=max(shade,c*soft_rect(camp-vec2(-.89,2.65),vec2(30.9,7.1),.63));
    return mix(field,earth*(1.-.36*shade),cover);
}
