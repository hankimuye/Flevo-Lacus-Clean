shader_type spatial;
render_mode unshaded, cull_disabled;
#include "res://scripts/haven_05N.gdshaderinc"
uniform sampler2D hydro : filter_linear, repeat_disable;
uniform sampler2D live : filter_linear, repeat_disable;
uniform bool landmarks=false;
uniform bool lit_marks=false;
uniform float date;
uniform float coast;
uniform bool hide_habitation=false;
uniform float sheds;
uniform float growth;
uniform float phase_start;
uniform float drainage;
uniform float mix_survey;
uniform float strength;
uniform float draw_type;
uniform float ijswinter=0.;
varying float roof_height;
varying vec2 map_point;
varying vec3 colour;
varying float shown;

// Same lattice and land profile as the plane. Keep the bases of the
// walls inside the ground on slopes. The polder fills before houses rise.
float profile(vec2 p) {
    vec4 s=textureLod(hydro,(p/8.+vec2(168.5,288.5))/513.,0.);
    vec2 r=(p-vec2(82.,-19.))/vec2(352.,224.);
    float old=smoothstep(0.,48.,mix(s.r,s.g,coast))*(11.+69.*exp(-dot(r,r)));
    float fresh=6.*smoothstep(0.,44.,min(s.b,600.*(drainage-s.a)));
    float h=village_level(p,max(old,fresh));
    if(mix_survey>0.){
        vec2 m=textureLod(live,(p/8.+vec2(512.5))/1025.,0.).rg;
        h=mix(h,6.*m.g*smoothstep(0.,4.,m.r),mix_survey);
    }
    return h;
}
float height_at(vec2 p){
    vec2 a=floor(p/16.)*16.;
    vec2 f=fract(p/16.);
    vec2 e=vec2(16.,0.);
    float b=profile(a+e), c=profile(a+e.yx);
    return (f.x+f.y<1.) ? (1.-f.x-f.y)*profile(a)+b*f.x+c*f.y :
        (f.x+f.y-1.)*profile(a+vec2(16.))+b*(1.-f.y)+c*(1.-f.x);
}
void vertex(){
    map_point=VERTEX.xz;
    float size=strength;
    if(draw_type<.5){
        size*=smoothstep(UV.x-abs(UV.y),UV.x,date);
        // Keep the original survey anchors. Only substitute the old
        // place of worship and the square fire beacon while in use.
        if(lit_marks && (UV.y<0. || distance(UV2,vec2(1.7,-.9))<.25 || distance(UV2,vec2(-7.3,1.1))<.25)){
            size*=smoothstep(1832.,1844.,date);
        }
        // Reserve the church footprint in the generated infill only.
        if(landmarks && UV.y>0. && UV.x>1832.){
            vec2 v=UV2-vec2(118.76,99.78);
            vec2 plan=abs(vec2(dot(v,vec2(.96,.28)),dot(v,vec2(-.28,.96))));
            if(plan.x<16. && plan.y<26.)size=0.;
            vec2 council=abs(council_plan(UV2));
            vec2 school=abs(school_plan(UV2));
            vec2 camp=abs(camp_plan(UV2));
            if(council.x<28. && council.y<20.)size*=1.-civic_sites.x;
            if(school.x<34. && school.y<(school_plan(UV2).y<0.?36.:20.))size*=1.-civic_sites.y;
            if(camp.x<43. && camp.y<22.)size*=1.-civic_sites.z;
            if((date>=1862. && distance(UV2,vec2(366.,135.))<17.) ||
               (date>=1878. && distance(UV2,vec2(2.,151.))<17.))size=0.;
        }
        if(landmarks && UV.y<0.)size=0.;
        // The beacon and its successor have distinct anchors.
        if(UV.y<0.){
            float newer=smoothstep(1843.6,1844.,date);
            size*=(UV.y> -1.5)?1.-newer:newer;
        }
    }
    if(draw_type>.5 && UV2.y>.5)size*=hide_habitation ? 0. : sheds;
    shown=size;
    // UV2 holds the common building anchor. Keep eaves level while
    // embedding the whole footprint in the inclined terrain.
    vec2 foot=draw_type<.5 ? UV2 : map_point;
    float above=VERTEX.y;
    if(draw_type<.5 && above<0.)above=-15.;
    VERTEX.y=height_at(foot)+mix(-4.8,above,size);
    roof_height=VERTEX.y;
    colour=COLOR.rgb;
}
void fragment(){
    if(shown<.015)discard;
    if(draw_type>.5){
        float building=new_section(map_point,growth,phase_start);
        if((draw_type<1.5 && building>=.5) || (draw_type>1.5 && building<.5))discard;
    }
    vec3 ink=colour;
    if(ijswinter>0. && draw_type<.5){
        // The batched houses carry face colours, not normals. Recover the
        // actual roof slope to keep the gables and vertical walls bare.
        vec3 local=vec3(map_point,roof_height);
        vec3 face=cross(dFdx(local),dFdy(local));
        face/=max(length(face),.0000001);
        float pitch=smoothstep(.21,.69,abs(face.z));
        vec3 snow=vec3(.82,.872,.899)-.134*face.y*sign(face.z);
        ink=mix(ink,snow,ijswinter*pitch*.73);
    }
    ALBEDO=ink;
}
