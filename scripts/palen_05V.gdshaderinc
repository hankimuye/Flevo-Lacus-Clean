// The broad TMK silhouette encloses the later port. Remove that bulge
// before placing any dams. Interpolate to the shore behind the first
// port (05N), then let its detailed land/water mask take over.
float open_roadstead(vec2 p,float d,float year_v) {
    if(p.x<54. || p.x>495. || p.y<95. || year_v>=1832.)return d;
    float x=p.x;
    float coast_z=mix(172.,181.,clamp((x-116.)/65.,0.,1.))
        -25.*clamp((x-181.)/121.,0.,1.)
        -8.*clamp((x-302.)/87.,0.,1.)
        +26.*clamp((x-389.)/46.,0.,1.);
    float trim=smoothstep(54.,126.,x)*(1.-smoothstep(432.,495.,x));
    trim*=smoothstep(95.,142.,p.y)*smoothstep(1668.,1818.,year_v);
    trim*=1.-smoothstep(1820.,1832.,year_v);
    return mix(d,min(d,coast_z-p.y),trim);
}
// Follow the actual interpolated shore, including on a backward seek.
// An open screen on the exposed shoulders, never a closed ring dike.
vec3 timber_screen(vec2 p, vec3 ground, float distance_m, float year_v) {
    if (distance_m < -34. || distance_m > 13. || p.x > 1360.) return ground;
    vec2 cliff = p - vec2(-102.,139.);
    float span = length(cliff);
    float reach = 56. + 57.*smoothstep(1675.,1678.,year_v)
        + 185.*smoothstep(1710.,1720.,year_v)
        + 1080.*smoothstep(1751.,1789.,year_v);
    float front = (1.-smoothstep(reach-8.,reach+9.,span))*smoothstep(1662.,1668.,year_v);
    float outer = smoothstep(54.,140.,length(p-vec2(160.,-49.)));
    // The southeast roadstead and both harbour mouths remain open.
    float east = 1.-smoothstep(920.,1230.,p.x);
    float port = smoothstep(1819.,1819.25,year_v)*smoothstep(102.,135.,p.y)
        *smoothstep(60.,99.,p.x)*(1.-smoothstep(392.,440.,p.x));
    float use = front*outer*east*(1.-port);
    float aa = clamp(fwidth(distance_m),.7,3.4);
    vec2 direction = normalize(p-vec2(126.,-34.));
    float arc = mix(p.x,p.y,smoothstep(.57,.88,abs(direction.x))*(1.-smoothstep(0.,105.,p.x)));
    float posts = smoothstep(.39,.50,abs(fract(arc/5.)-.5))*(1.-smoothstep(1.5,4.,fwidth(arc)));
    float row = 1.-smoothstep(2.6-aa*.5,2.6+aa*.5,abs(distance_m+1.));
    float wall = 1.-smoothstep(4.,5.5,abs(distance_m+1.));
    vec3 timber = mix(vec3(.47,.295,.15),vec3(.14,.075,.042),posts);
    vec3 col = mix(ground,vec3(.145,.098,.065),wall);
    col = mix(col,timber,row);
    float stones = (1.-smoothstep(75.,102.,span))*smoothstep(1775.,1781.,year_v);
    float base = (1.-smoothstep(7.,11.,abs(distance_m-1.)))*stones;
    col = mix(col,vec3(.39,.365,.32)+.048*cos(arc*1.4),base);
    return mix(ground,col,use);
}
