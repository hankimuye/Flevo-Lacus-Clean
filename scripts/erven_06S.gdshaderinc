// Ground pigment on the existing surface. Contact shade and worn paths
// are illustrative. No change to the coastline or the cadastral data.
uniform vec4 village_works=vec4(0.); // meeting, keeper, shaft, light height
uniform vec3 hall_parts=vec3(0.); // first hall, rear, later hall
float soft_rect(vec2 p,vec2 radius,float f){
    vec2 d=abs(p)-radius;
    return 1.-smoothstep(-f,f,max(d.x,d.y));
}
vec3 island_yard_06s(vec3 soil,vec2 p){
    vec2 lane=p-vec2(268.75,4.);
    vec2 lamp=p-vec2(-101.2,121.7);
    vec2 v=p-vec2(118.76,99.78);
    vec2 q=vec2(dot(v,vec2(.96,.28)),dot(v,vec2(-.28,.96)));
    float light_lane=village_works.y*(1.-smoothstep(17.,32.,length(lamp)));
    float service=village_works.x*(1.-smoothstep(13.,21.,length(lane)));
    float bethel=church_site*(1.-smoothstep(25.,40.,length(q)));
    float activity=max(max(service,light_lane),bethel);
    if(activity<.001)return soil;
    float grass=pigment(p/5.1)+.45*pigment(p/1.9)+.37*pigment(p/.72);
    vec3 loam=mix(soil,vec3(.42,.53,.25),.28)+grass*.092;
    float worn=0.;
    float shade=0.;
    if(service>.0){
        worn=1.-smoothstep(1.,3.9,abs(lane.y-.41*lane.x)+.63*grass);
        shade=soft_rect(lane-vec2(-1.,1.),vec2(4.,3.8),.78);
    }
    if(light_lane>.0){
        float height=village_works.w;
        worn=1.-smoothstep(1.,2.87,abs(lamp.y+.22*lamp.x)+grass);
        worn=max(worn,soft_rect(lamp+vec2(1.8,7.5),vec2(7.8,5.6)+grass,1.95));
        worn=max(worn,village_works.z*(1.-smoothstep(3.2,5.35,length(lamp)+grass)));
        vec2 offset=vec2(.55,.45)*max(height,.01);
        vec2 rel=lamp-offset*clamp(dot(lamp,offset)/dot(offset,offset),0.,1.);
        shade=max(soft_rect(lamp+vec2(.54,6.9),vec2(6.65,4.),.93),
            village_works.z*(1.-smoothstep(1.75,3.12,length(rel))));
    }
    if(bethel>.0){
        vec3 built=hall_parts;
        vec2 edge=vec2(7.6,9.6)+built.z*vec2(4.8,11.6);
        float back=9.5+12.*built.y;
        float wall=max(abs(q.x)-edge.x,max(-q.y-edge.y,q.y-back));
        float path=abs(q.x+sin(q.y*.3))+.37*grass;
        worn=max(1.-smoothstep(-.5,2.7,wall+grass),1.-smoothstep(1.25,2.6,path));
        shade=max(built.x*soft_rect(q-vec2(3.8,2.4),vec2(7.,8.2),.9),
            built.y*soft_rect(q-vec2(4.,16.),vec2(7.8,6.6),1.));
        shade=max(shade,built.z*soft_rect(q-vec2(6.7,-3.),vec2(11.6,14.4),1.15));
    }
    vec3 painted=mix(loam,vec3(.69,.59,.423)+.105*grass,.84*worn);
    return mix(soil,painted*(1.-.33*shade),activity);
}
