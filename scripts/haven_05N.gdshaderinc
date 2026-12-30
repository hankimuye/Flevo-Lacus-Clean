// Shared by the landscape, quays and roofs. Oblique and overhead views
// sample the same metres. At large scales the older relief is untouched.
float port_level(vec2 p) {
    return smoothstep(14.,151.,p.y)*(1.-smoothstep(550.,760.,p.y))
        *smoothstep(-150.,-35.,p.x)*(1.-smoothstep(670.,840.,p.x));
}
// Reduce the vertical exaggeration of the regional map at street
// scale, without lowering fields in the surrounding polder.
uniform float church_site=0.;
// Foot of the light on the same exaggerated hill as the school.
// x = blend, y = local ground from the terrain triangles at the tower.
uniform vec2 keeper_site=vec2(0.);
// Municipal building, school, then barrack. Use one level for the two
// neighbouring western sites on the vertically exaggerated hill.
uniform vec3 civic_sites=vec3(0.);
vec2 civic_local(vec2 p,vec2 axis){
    return vec2(dot(p,axis),dot(p,vec2(-axis.y,axis.x)));
}
vec2 school_plan(vec2 p){return civic_local(p-vec2(-17.,79.),vec2(-.909,-.417));}
vec2 camp_plan(vec2 p){return civic_local(p-vec2(-66.,64.),vec2(.454,-.891));}
vec2 council_plan(vec2 p){return civic_local(p-vec2(174.,105.),vec2(.993,.119));}
float site_pad(vec2 q,vec2 bounds){
    vec2 d=abs(q)-bounds;
    return 1.-smoothstep(0.,14.,max(d.x,d.y));
}
float village_level(vec2 p,float h){
    float on_hill=1.-smoothstep(344.,675.,length(p-vec2(152.,0.)));
    float scaled=h-.49*on_hill*max(h-6.,0.);
    float surface_y=mix(scaled,.7,port_level(p));
    // A level footing on the vertically exaggerated slope. Both the
    // terrain and buildings use the same 16 m triangle vertices.
    vec2 edge=abs(p-vec2(119.,100.))-vec2(30.,38.);
    float parish=church_site*(1.-smoothstep(0.,15.,max(edge.x,edge.y)));
    float offices=civic_sites.x*site_pad(council_plan(p),vec2(37.,29.));
    surface_y=mix(surface_y,12.,max(parish,offices));
    float school=civic_sites.y*site_pad(school_plan(p),vec2(43.,34.));
    float camp=civic_sites.z*site_pad(camp_plan(p),vec2(49.,31.));
    surface_y=mix(surface_y,23.5,max(school,camp));
    float yard=keeper_site.x*site_pad(p-vec2(-100.,115.),vec2(20.,20.));
    // The gate sits on the z=96 row. Preserve the neighbouring
    // camp until the next row at z=112 under the keeper's house.
    float gate=camp*(1.-smoothstep(96.,112.,p.y));
    return mix(surface_y,keeper_site.y,yard*(1.-gate));
}
float old_neighbourhood(vec2 p) {
    // Cover every dated roof on the dry 05K grid, including the eastern
    // edge. Let the coarser regional relief return outside the groups.
    vec2 q=abs(p-vec2(790.,-370.));
    // The 06V streets and processing halls reach the east and south
    // edges. Keep the blend inside the 513 x 513 hydro grid.
    vec2 end=vec2(p.x>790.?1953.:1650.,p.y> -370.?2150.:1850.);
    vec2 start=vec2(p.x>790.?1900.:1280.,p.y> -370.?1970.:1630.);
    vec2 w=1.-smoothstep(start,end,q);
    return w.x*w.y;
}
// A moving construction edge travels outwards from the village. Wall
// fragments and the single closed quay polygon are cut by the same edge.
float new_section(vec2 p,float progress05n,float phase_start05n) {
    // The quay moves south first. In the second campaign, fill on
    // either side of the stem narrows both basins. Share the moving
    // boundary between the terrain texture and the quay geometry.
    if (phase_start05n==9. || phase_start05n==10.) {
        float along=p.y+.05*(p.x-232.)-342.;
        float across=abs(p.x-394.-.043*(p.y-229.))-15.;
        float f=clamp(phase_start05n==9. ? along/49. : across/47.,0.,1.);
        return smoothstep(f-.026,f+.026,progress05n*1.06-.03);
    }
    float s=clamp((p.y+0.14*p.x-86.)/688.,0.,1.);
    return smoothstep(s-.055,s+.055,progress05n*1.12-.06);
}
