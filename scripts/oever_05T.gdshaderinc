// x: edge treatment. y: preserve the colour of small, still dry remnants.
// The signed field alone controls the position of land and water.
uniform vec2 peat_margin = vec2(0.);

vec3 peat_bank(vec3 base, vec2 p, float h, float organic) {
    // Project the signed-distance gradient onto fixed map axes so light
    // stays with the island while the pupil turns or tilts the camera.
    vec2 dx=dFdx(p), dy=dFdy(p);
    vec2 normal=dFdx(h)*vec2(dy.y,-dy.x)+dFdy(h)*vec2(-dx.y,dx.x);
    float det=dx.x*dy.y-dx.y*dy.x;
    vec2 slope=normal*sign(det)/max(abs(det)*.01,.001);
    float sun=dot(slope,vec2(-.69,.52))/max(1.,length(slope));
    float edge=1.-smoothstep(1.,5.8,h);
    float lip=smoothstep(-.1,.48,h)*(1.-smoothstep(.48,2.6,h));
    vec3 cut=mix(vec3(.47,.355,.205),base,smoothstep(.04,1.28,h));
    vec3 bank_colour=cut*(1.+.21*sun*edge+.062*lip);
    return mix(mix(bank,base,smoothstep(0.,3.65,h)),bank_colour,organic*peat_margin.x);
}
