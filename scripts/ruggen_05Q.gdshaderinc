// R is the unchanged continental orientation line. G has independent RD
// coordinates relative to Urk. No third sampler on GL Compatibility.
// x = strength, y = share of the regional representation around Urk.
uniform vec2 ridge_mix = vec2(0.);
float ridge_share(vec2 p) {
    // Replace the local inset only where its component lies. The adjacent
    // till patches already emerge in the close-up. Never stack both Urks.
    return mix(ridge_mix.y,1.,smoothstep(3800.,5350.,length(p-vec2(970.,-760.))));
}
float landform(vec2 p) {
    return textureLod(present_line, .5+p/262144., 0.).g;
}
float bare_ridge(vec2 q) {
    // Ice and the sea occlude the land, regardless of modern outlines.
    return ridge_mix.x*smoothstep(0.,720.,q.y)*(1.-smoothstep(-390.,0.,q.x));
}
float inherited_height(vec2 p,vec2 q) {
    if(ridge_mix.x<=0.) return 0.;
    float gain=mix(920.,2060.,smoothstep(26000.,146000.,map_metres*549.));
    return gain*landform(p)*bare_ridge(q)*ridge_share(p);
}
vec3 exposed_ridge(vec3 base,vec2 p,vec2 q) {
    float a=bare_ridge(q)*ridge_share(p);
    if(a<=0.) return base;
    float h=landform(p);
    // Low-contrast paper grain stays registered to the map. Only
    // albedo varies. There is no procedural terrain or added geography.
    float grain=sin(dot(p,vec2(.00039,.00018))+.57*sin(p.y*.00079))
               *sin(dot(p,vec2(.00015,-.00034)))+
               .45*cos(dot(p,vec2(.00081,.00097)));
    grain*=1.-smoothstep(26000.,128000.,map_metres*549.);
    base*=1.+grain*.018*a;
    if(h<=0.) return base;
    // Keep virtual light in the geographic frame when turning the map.
    vec2 d=vec2(clamp(map_metres*1.25,145.,620.),0.);
    vec2 slope=vec2(landform(p+d)-landform(p-d),landform(p+d.yx)-landform(p-d.yx));
    float light=clamp(dot(slope,vec2(-.62,.50)),-.162,.155);
    vec3 shoulder=mix(base,ice_ground,.78);
    vec3 warmer=mix(shoulder,vec3(.929,.805,.64),smoothstep(.035,.955,h));
    warmer*=1.+.022*grain;
    float contrast=1.-.56*smoothstep(220000.,660000.,map_metres*549.);
    return mix(base,warmer+vec3(light),a*contrast*smoothstep(.004,.25,h));
}
