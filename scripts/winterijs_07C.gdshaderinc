// Seasonal ice lies on the same water as the dated chart. No change to
// coast, elevation or the source surveys. Positions are in local chart metres.
uniform float ijswinter=0.;
uniform vec2 ijsspoor=vec2(-30.,0.); // travel from centre of lead, elapsed seconds
uniform vec4 ijswak=vec4(0.,0.,1.,0.); // centre xz, forward unit vector xz
uniform vec2 ijsmaat=vec2(7.,32.); // half-spans along / across the crossing

// The two closest floe centres determine the fracture. The gap between
// their distances gives narrow seams, with a little snow on one lip.
vec2 ice_seams(vec2 q){
	vec2 cell=floor(q);
	vec2 uv=fract(q)-.5;
	float first=8.;
	float next=8.;
	float shade=0.;
	for(int j=-1;j<=1;j++){
		for(int i=-1;i<=1;i++){
			vec2 step_cell=vec2(float(i),float(j));
			float seed=brush_seed(cell+step_cell);
			vec2 offset=vec2(seed,fract(seed*97.21))-.5;
			vec2 d=uv-step_cell-.76*offset;
			float r=dot(d,d);
			next=min(next,max(r,first));
			if(r<first){
				first=r;
				shade=seed;
			}
		}
	}
	return vec2(sqrt(next)-sqrt(first),shade);
}

// The men cross at y = 0. Keep that strip free and allow broken floes
// to drift along both banks outside the boat and oars.
vec3 ice_lead(vec2 p,float pixel,vec3 sheet){
	vec2 delta=p-ijswak.xy;
	vec2 q=vec2(dot(delta,ijswak.zw),dot(delta,vec2(-ijswak.w,ijswak.z)));
	vec2 size=max(ijsmaat,vec2(.01));
	// Taper to a point as the fracture peters out into the solid sheet.
	float bend=paint_dab(vec2(.91,q.y*.124))*smoothstep(0.,8.,abs(q.y));
	float shore=abs(q.x+size.x*bend)-size.x;
	float ends=abs(q.y)/size.y;
	float noise=paint_dab(q*vec2(.48,.33))+.31*paint_dab(q*1.86);
	float gap=max(shore+size.x*ends*ends,(ends-1.)*size.y);
	float scatter=smoothstep(.86,3.8,abs(q.y));
	gap+=noise*mix(.56,2.38,scatter)*smoothstep(0.,.9,abs(q.y));
	float aa=max(.017,pixel*.67);
	float rim=1.-smoothstep(.0,.72,abs(gap));
	float ripple=paint_dab(vec2(q.x+.12*q.y,q.y)*vec2(.58,4.9)+noise*.66);
	vec3 dark=mix(vec3(.055,.218,.314),vec3(.118,.385,.463),.45+ripple);
	dark+=vec3(.21,.24,.25)*smoothstep(.23,.44,ripple+.31*noise);
	dark+=vec3(.12,.23,.22)*rim;
	vec3 snowy=mix(sheet,vec3(.94,.99,.99),rim*.82);
	vec3 waterline=mix(dark,vec3(.255,.472,.554),smoothstep(-.16-aa,-.16+aa,gap));
	vec3 result=mix(waterline,snowy,smoothstep(-aa,aa,gap));
	if(scatter>0. && gap<.14){
		// Irregular, bevelled pieces of floating ice. Wide dark lines
		// between them give way to clear water out in the middle.
		vec2 pack=ice_seams(q*vec2(1.13,.91)+.064*noise);
		float cut=.072+smoothstep(.38,3.57,-gap)*.64+.26*pack.y+(1.-scatter);
		float edge=pack.x-cut;
		result=mix(result,vec3(.36,.61,.695),smoothstep(-.11-aa,-.11+aa,edge));
		result=mix(result,mix(vec3(.695,.818,.858),vec3(.95,.986,.99),pack.y),smoothstep(-aa,aa,edge));
	}
	// Two narrow runner marks stop at the edge. Restart only after
	// the stern is on ice. The same clock drives the six moving oars.
	if(!hide_habitation && pixel<.26){
		float aft=ijsspoor.x-q.x;
		float dist=abs(abs(q.y)-.32);
		float trail=(1.-smoothstep(.012,.036+aa,dist))*smoothstep(-2.6,-2.,aft)
			*smoothstep(-26.,-25.,q.x)*smoothstep(.0,.36,gap);
		result=mix(result,vec3(.39,.593,.69),.63*trail*(1.-smoothstep(.05,.26,pixel)));
		float afloat=1.-smoothstep(size.x-3.1,size.x+.4,abs(ijsspoor.x));
		if(afloat>.0 && gap<-.1){
			float flank=abs(q.y);
			float oar_phase=6.283185*ijsspoor.y*.62;
			float sweep=flank-3.15;
			float blade=mod(aft-.18+1.07*cos(oar_phase)+.575,1.15)-.575;
			float ring=length(vec2(blade,sweep));
			float eddy=(1.-smoothstep(.026,.06+aa,abs(ring-.25-.08*cos(oar_phase))))
				*smoothstep(.03,.81,sin(oar_phase))*(1.-smoothstep(1.27,1.8,abs(aft+1.07*cos(oar_phase))));
			float bow=abs(flank-(.64+.16*(aft+2.6)+.115*noise));
			float foam=(1.-smoothstep(.03,.14+aa,bow))*smoothstep(-3.9,-1.7,aft)*(1.-smoothstep(1.,6.,aft));
			result=mix(result,vec3(.81,.928,1.),afloat*.62*max(eddy,foam));
		}
	}
	return result;
}

vec3 winter_water(vec2 p,vec3 sea,float pixel,float wash){
	vec2 wind=vec2(p.x+.37*p.y,p.y-.16*p.x);
	float mist=paint_dab(wind*vec2(.003,.008)+.62*wash)*(1.-smoothstep(6.,48.,pixel));
	float light=.42+.41*mist+.47*wash;
	vec3 sheet=mix(vec3(.527,.72,.794),vec3(.857,.94,.952),light);
	if(pixel<3.){
		float local=1.-smoothstep(.32,3.,pixel);
		float snow=paint_dab(p*.031)+.53*wash;
		float streak=paint_dab(wind*vec2(.088,.46)+snow);
		sheet+=local*vec3(.105,.078,.058)*(streak+snow);
		float drift=smoothstep(.18,.63,snow+.57*streak);
		sheet=mix(sheet,vec3(.947,.969,.974),local*drift*.7);
		if(pixel<.42){
			float detail=1.-smoothstep(.093,.42,pixel);
			float grain=paint_dab((wind+streak*.32)*vec2(1.34,3.14));
			float dust=paint_dab(p*12.61)*(1.-smoothstep(.025,.079,pixel));
			vec2 joints=ice_seams(p*vec2(.078,.097)+.036*streak+.009*grain);
			float width=.002+.095*pixel;
			float seam=1.-smoothstep(.0,width,joints.x);
			float rim=1.-smoothstep(.0,width+.009,joints.x);
			sheet+=detail*(.054*grain+.066*dust+.058*(joints.y-.5)+.136*rim);
			sheet-=vec3(.39,.297,.229)*detail*seam*.004/width;
		}
		if(distance(p,ijswak.xy)<length(ijsmaat)+4. && ijsmaat.x>0.){
			sheet=mix(sheet,ice_lead(p,pixel,sheet),1.-smoothstep(.19,1.43,pixel));
		}
	}
	// The first thin fields of ice join up as winter sets in.
	float cover=smoothstep(.0,.52,ijswinter-.24-.28*wash-.11*mist);
	return mix(sea,sheet,mix(ijswinter,cover,.72));
}
