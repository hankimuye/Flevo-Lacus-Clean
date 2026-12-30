shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float elapsed;
uniform float strength;
// Low ripples in map metres. The texture stays on the water as the
// camera tracks the ship. Fade out at the edge of the local sea detail.
float h(vec2 p) {
    vec3 q=fract(vec3(p.xyx)*vec3(.1031,.1030,.0973));
    q+=dot(q,q.yzx+33.33);
    return fract((q.x+q.y)*q.z);
}
float value_at(vec2 p) {
    vec2 i=floor(p);
    vec2 f=fract(p);
    f=f*f*(3.-2.*f);
    return mix(mix(h(i),h(i+vec2(1.,0.)),f.x),mix(h(i+vec2(0.,1.)),h(i+vec2(1.)),f.x),f.y);
}
void fragment() {
    vec2 p=(UV-.5)*1640.;
    float t=elapsed;
    vec2 q=mat2(vec2(.96,-.28),vec2(.28,.96))*p;
    float swell=value_at(q*vec2(.058,.136)+vec2(.04,-.09)*t);
    vec2 r=q*vec2(.39,1.53)+vec2(.15,-.29)*t;
    float detail=value_at(r+2.*swell);
    float glint=value_at(r*vec2(1.28,1.92)+vec2(0.,.21*t)+detail);
    float fleck=smoothstep(.73,.90,glint*.64+detail*.36);
    vec3 water=mix(vec3(.085,.329,.461),vec3(.15,.468,.553),swell);
    ALBEDO=water+.048*(detail-.5)+vec3(.135,.22,.24)*fleck;
    ALPHA=strength*(1.-smoothstep(420.,785.,length(p)));
}
