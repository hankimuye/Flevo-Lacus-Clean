shader_type spatial;
render_mode unshaded,cull_disabled;
uniform sampler2D surveyed : filter_linear, repeat_disable;
uniform float season=0.;
uniform float latest=0.;
uniform float lod=0.;

varying vec3 shade;
varying float crown;
void vertex(){
    // Each grouped crown has a stable planting position, species and age.
    vec3 axis=MODEL_MATRIX[3].xyz;
    float years=season-INSTANCE_CUSTOM.x;
    float growth=smoothstep(0.,2.1,years)*(.32+.68*smoothstep(0.,18.,years));
    float weight=growth*lod;
    float feet=6.;
    if(latest>0.){
        vec2 topo=textureLod(surveyed,(axis.xz/8.+vec2(512.5))/1025.,0.).rg;
        feet=mix(feet,6.*topo.g*smoothstep(0.,4.,topo.r),latest);
    }
    VERTEX.xz*=sqrt(weight);
    VERTEX.y=VERTEX.y*weight+feet/INSTANCE_CUSTOM.w;
    vec3 young=vec3(.521,.638,.32);
    vec3 old=mix(vec3(.345,.535,.253),vec3(.166,.425,.28),INSTANCE_CUSTOM.y);
    shade=mix(young,old,smoothstep(2.,17.,years))*INSTANCE_CUSTOM.z*UV.x;
    if(UV.y<.4)shade=vec3(.277,.232,.159);
    crown=weight;
}
void fragment(){
    if(crown<.01)discard;
    ALBEDO=shade;
}
