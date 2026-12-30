// The same signed form field drives the mesh and lighting. Its blue channel
// stores a smoothed class contrast with neutral value 112, not altitude.
uniform bool valley_shading = false;

float valley_height(vec2 p,vec4 shape,float legacy,float above) {
    float relief=shape.b-112./255.;
    // A low valley floor remains above the water plane on dry cells.
    // Compress the wide plateaux so the smaller till outcrops remain visible.
    float rise=max(relief,0.);
    float profile=420.*min(1.,1.8*rise/(rise+.45))+145.*min(relief,0.);
    float open=1.;
    if(abs(profile)>.01 && above>0.) {
        vec2 wetland=smoothstep(vec2(-1.25),vec2(1.25),habitat(p).gb);
        open=(1.-wetland.r)*(1.-wetland.g);
    }
    float regional=(72.+profile*open)*above;
    // Replace the later, stylised Urk hill here to avoid stacking two tops.
    return mix(legacy,regional,valley_amount*shape.a);
}

float valley_sample(vec2 p) {
    vec2 uv=((p-shore_grid.xy)/128.+.5)/(shore_grid.zw+1.);
    return mix(textureLod(forms_a,uv,0.).b,textureLod(forms_b,uv,0.).b,phase);
}

vec3 valley_light(vec3 base,vec2 p,vec4 shape,float exposed) {
    if(exposed<=0. || shape.a<=0.)return base;
    // The light direction is fixed to the regional east/south axes. Two
    // grid steps on each side suppress one-cell edges when the camera turns.
    vec2 step_x=vec2(256.,0.);
    vec2 slope=vec2(valley_sample(p+step_x)-valley_sample(p-step_x),
                    valley_sample(p+step_x.yx)-valley_sample(p-step_x.yx));
    float h=shape.b-112./255.;
    float light=dot(slope,vec2(-.62,.50));
    float crest=smoothstep(.0,.17,h);
    float sun=clamp(light*mix(.56,1.16,crest),-.105,.117);
    vec3 tint=vec3(.036,.025,.010)*crest;
    return base+(vec3(sun)+tint)*exposed*shape.a;
}
