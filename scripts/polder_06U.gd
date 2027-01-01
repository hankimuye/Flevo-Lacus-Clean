extends Node3D
## One registered view from the fishing berths to the two closures and back.
## Seconds pace the camera. The date alone determines work and occupancy.
const Motion=preload("res://scripts/visserij_06R.gd")
const Works=preload("res://scripts/werkvloot_06U.gd")
const Pump=preload("res://scripts/gemaal_06U.gd")
const Fishing=preload("res://scripts/kotter_06U.gd")
const Boats=preload("res://scripts/botters_06R.gd")
const Neighbours=preload("res://scripts/buurt_06S.gd")
const Town=preload("res://scripts/eiland_06T.gd")
const Masons=preload("res://scripts/bakens_06O.gd")
const NORTH:=1939.+275./365.
const RING:=1940.+347./366.
const START:=1941.+6./365.
const DRY:=1942.+251./365.
const STEAM:=1942.+305./365.
const SAIL:=1940.+132./366.
const RAID:=1944.+322./366.
const APRIL:=1945.+109./365.
# The narrow intervals are in double precision. Use inverse_lerp on
# dates, smoothstep on 0..1. Do not smoothstep directly on nearby years.
const TIMES:=[[0.,1932.49],[3.,1934.8],[5.,1935.47],[8.,1935.99],
	[9.,1936.25],[13.5,1936.98],[15.,1937.04],[18.,1937.46],
	[21.,1937.68],[24.,1938.17],[27.,1938.72],[30.,1939.33],
	[32.,1939.68],[34.,1939.73],[36.,1939.749],[38.,1939.752],
	[40.,NORTH],[42.,1939.755],[45.,1939.96],[48.,1940.35],
	[50.,SAIL],[53.,SAIL+.0025],[54.,1940.369],[56.,1940.54],
	[58.,1940.83],[60.,1940.934],[61.5,RING],[63.,1940.98],
	[64.,START],[66.,1941.31],[68.,1941.+180./365.],[69.5,1941.+272./365.],
	[71.,1942.+89./365.],[72.,1942.36],[74.,1942.41],[76.,DRY],
	[77.,1942.73],[80.,1942.8],[82.,STEAM],[84.,1942.93],
	[84.65,1942.95895],[86.3,1942.9607],[87.45,1942.9616],[88.,1944.51],[90.,1944.77],[92.,1944.87],
	[94.,RAID],[96.,1944.885],[98.,1944.993],[100.,1945.25],
	[102.,1945.+105./365.],[104.,APRIL],[106.,1945.315],[110.,1945.34]]
# Seconds, X, orthographic span, Z, aim height. At the northern gap the
# centre comes from the same surveyed-basemap polyline as both fronts.
# The same orthographic footprint brackets this visit. Growth on the
# north side should remain legible even after the southern works.
const VILLAGE:=[190.,520.,106.,15.]
const SHOTS:=[
	[0.,VILLAGE[0],VILLAGE[1],VILLAGE[2],VILLAGE[3]],[1.6,181.,176.,155.,9.],
	[3.,176.,67.,174.,9.],[3.6,176.,67.,174.,9.],[5.,243.,97.,214.,7.],
	[6.25,291.,36.,241.,6.],[8.,291.,36.,241.,6.],
	[10.5,357.,233.,258.,8.],[13.5,479.,219.,293.,7.],
	[16.,479.,61.,275.,6.],[18.,479.,57.,275.,6.],
	[20.,480.,135.,353.,6.],[22.,379.,184.,424.,5.],
	[24.,330.,719.,342.,12.],[26.,331.,5330.,-1447.,0.],
	[28.5,3620.,23500.,-9800.,0.],[30.,3550.,23500.,-9800.,0.],
	[32.,480.,5500.,-9640.,5.],[34.,119.,817.,-9490.,5.],
	[36.,100.,119.,-9490.,5.],[38.,99.,55.,-9490.,6.],
	[39.,102.,36.,-9490.,6.],[40.25,106.,10.,-9490.,6.],
	[41.25,106.17,5.8,-9489.94,5.81],[41.75,106.17,5.8,-9489.94,5.81],
	[42.25,106.17,7.8,-9489.94,5.81],[43.,107.,17.,-9490.,5.8],
	[44.,110.,55.,-9485.,6.],[45.,119.,178.,-9455.,6.],
	[46.,153.,580.,-9290.,5.],[47.,195.,1860.,-8540.,6.],
	[48.,199.,4960.,-5720.,7.],[48.5,199.,5440.,-3510.,7.],
	[49.,199.,4460.,-1390.,8.],[50.,199.,1610.,-42.,8.],
	[51.75,203.,335.,326.,7.],
	[53.,237.,313.,436.,6.],[54.,306.,472.,568.,6.],
	[56.,700.,2630.,996.,2.],[58.5,8500.,15550.,3460.,2.],
	[60.,8705.,4800.,5484.,0.],[61.5,8705.,2530.,5484.,0.],
	[62.,8705.,2530.,5484.,0.],[64.5,10400.,15100.,-980.,0.],
	[66.,10560.,26850.,-7350.,0.],[70.,10560.,26850.,-7350.,0.],
	[73.,3020.,11800.,-1300.,1.],[75.,1220.,6390.,-715.,4.],
	[77.,1130.,5290.,-464.,4.],[79.,745.,1260.,350.,5.],
	[81.,669.,174.,548.,9.],[82.5,669.,74.,548.,9.],[83.25,669.,79.,548.,9.],[84.25,625.,205.,500.,16.],
	[85.,515.,409.,366.,33.],[86.,282.,404.,85.,73.],[86.7,223.,394.,87.,72.],
	[87.8,263.,541.,480.,15.],[89.,203.,198.,691.,5.],
	[89.5,159.,184.,695.,5.],[91.5,100.,538.,281.,10.],
	[93.,8.,207.,89.,19.],[94.5,-17.,78.,79.,28.],[97.,-17.,78.,79.,28.],
	[99.,133.,422.,129.,15.],[101.,392.,642.,268.,10.],
	[103.,329.,164.,230.,7.],[104.5,292.,63.,233.,7.],[106.,292.,63.,233.,7.],
	[108.,227.,317.,161.,10.],[110.,VILLAGE[0],VILLAGE[1],VILLAGE[2],VILLAGE[3]]]
var lesson:=false
var greeting:=preload("res://scripts/handdruk_06V.gd").new()
var cutter:MeshInstance3D
var quay:MeshInstance3D
var dredger:MeshInstance3D
var baggerdek:=preload("res://scripts/baggerdek_07C.gd").new()
var baggerseconden:=-1.
var hopper:MeshInstance3D
var lighter:MeshInstance3D
var tug:MeshInstance3D
var crane:MeshInstance3D
var cable:MeshInstance3D
var shut:MeshInstance3D
var scoop:MeshInstance3D
var pit:MeshInstance3D
var floor_slab:MeshInstance3D
var hall:MeshInstance3D
var outbound:Array[MeshInstance3D]=[]
var sailors:Array[MeshInstance3D]=[]
var men:Array[MeshInstance3D]=[]
var flags:Array[MeshInstance3D]=[]
var home:MeshInstance3D
var towline:MeshInstance3D
var vapour:Array[MeshInstance3D]=[]
var gap:=Vector2.ZERO
var station_on:=false
var pompseconden:=-1.
var planes:Array[MeshInstance3D]=[]
var dusk:=0.

static func _ramp(a:float,b:float,t:float)->float:
	return smoothstep(0.,1.,inverse_lerp(a,b,t))

static func clock(t:float)->float:
	for i in range(1,TIMES.size()):
		var a:Array=TIMES[i-1]
		var b:Array=TIMES[i]
		if t<=b[1]:return lerpf(a[0],b[0],clampf(inverse_lerp(a[1],b[1],t),0.,1.))
	return 110.

func framing(t:float)->Vector4:
	var s:=clock(t)
	return Vector4(Motion.interpolate(SHOTS,s,1),Motion.interpolate(SHOTS,s,2,true),
		Motion.interpolate(SHOTS,s,3),Motion.interpolate(SHOTS,s,4))

func _add(form:ArrayMesh)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=form
	n.hide()
	add_child(n)
	return n

func install(b)->void:
	name="UrkEnDeNoordoostpolder"
	hide()
	var point:Vector3=b.embankments.point_at("urk_lemmer",.387)
	gap=Vector2(point.x,point.z)
	add_child(greeting)
	greeting.install(gap)
	var bomber:=preload("res://scripts/lucht_06V.gd").build()
	for i in 3:planes.append(_add(bomber))
	cutter=_add(Fishing.build())
	quay=_add(Fishing.quay())
	dredger=_add(Works.dredger())
	baggerdek.install(dredger)
	hopper=_add(Works.barge())
	lighter=_add(hopper.mesh)
	tug=_add(Works.tug())
	crane=_add(Works.crane())
	cable=_add(Works.hoist())
	shut=_add(Works.grab())
	scoop=_add(Works.grab(true))
	pit=_add(Pump.pit())
	floor_slab=_add(Pump.foundation())
	hall=_add(Pump.hall())
	home=_add(b.eiland.motor.mesh)
	var rope:=Masons.Mason.new()
	rope.pole(Vector3(-5.11,2.1,0.),Vector3(-11.,1.23,0.),.068,Color("645238"))
	rope.pole(Vector3(-11.,1.23,0.),Vector3(-16.50,.98,0.),.068,Color("645238"))
	towline=_add(rope.mesh())
	var sail:=Boats.build(false,false)
	for i in 7:outbound.append(_add(b.eiland.motor.mesh))
	for i in 4:sailors.append(_add(sail))
	var coats:=[Neighbours.build(0),Neighbours.build(1)]
	for i in 17:men.append(_add(coats[i%2]))
	var pole:=Masons.Mason.new()
	pole.block(Vector3.ZERO,.069,.069,0.,9.,Color("765132"))
	for i in 3:
		for j in 10:
			var z0:=.25*sin(j*.47)
			var z1:=.25*sin((j+1)*.47)
			var a:=Vector3(.38*j,8.75-.6*i-j*.05,z0)
			var c:=Vector3(.38*(j+1),8.75-.6*i-(j+1)*.05,z1)
			pole.quad(a,c,c-Vector3.UP*.6,a-Vector3.UP*.6,Vector3.BACK,[Color("c64e3d"),Color("fff4d9"),Color("344f83")][i])
	var flag:=pole.mesh()
	for i in 5:flags.append(_add(flag))
	# Outlet turbulence on the IJsselmeer side, only after commissioning.
	var jet:=Masons.Mason.new()
	for i in 15:
		jet.block(Vector3(1.2*sin(i*5.),0.,.65*i),.35+.16*cos(i),.14,0.,.04,Color("b9dbcf"))
	var foam:=jet.mesh()
	for i in 3:vapour.append(_add(foam))

# Workboats leave the Werkhaven by turning west BEFORE the arm
# beginning at (364,524). Waypoints describe traffic, not a ship log.
const TOW_PATH:=[
	[16.,514.,247.],[17.5,514.,331.],[19.,504.,375.],[20.,465.,403.],
	[21.,412.,421.],[22.,357.,438.],[23.,319.,478.],[24.,318.,529.],
	[25.,338.,607.],[26.5,383.,766.]]
const SAIL_PATH:=[
	[0.,180.,209.],[.7,183.,283.],[1.29,199.,345.],[2.,237.,420.],
	[2.92,286.,517.],[3.5,326.,582.],[4.15,352.,664.],[5.45,374.,813.],
	[6.7,463.,962.]]
static func _point(path:Array,t:float)->Vector2:
	return Vector2(Motion.interpolate(path,t,1),Motion.interpolate(path,t,2))

static func _heading(path:Array,t:float)->float:
	return (_point(path,t+.005)-_point(path,t-.005)).angle()

func _tow(b,k:float,s:float)->void:
	var a=b.amstel
	if k<=.01:
		tug.hide()
		lighter.hide()
		towline.hide()
		return
	var clock_s:=clampf(s,17.5,26.5)
	var p:=_point(TOW_PATH,clock_s)
	# Locate the barge on the tug's previous track at a fixed separation.
	var lo:=clock_s-1.5
	var hi:=clock_s
	for i in 12:
		var mid:=(lo+hi)*.5
		if _point(TOW_PATH,mid).distance_squared_to(p)>29.*29.:lo=mid
		else:hi=mid
	var q:=_point(TOW_PATH,hi)
	var heading:=_heading(TOW_PATH,clock_s)
	var stern:=p-Vector2.from_angle(heading)*5.11*k
	var aft:=(stern-q).normalized()
	a._move(tug,p,.37,k,-heading)
	a._move(lighter,q,.35,k,-aft.angle())
	a._move(towline,stern,.37,k,-aft.angle())
	if tug.visible:
		var line:=(stern-q).length()-12.5*k
		var ratio:=line/(16.50-5.11)
		towline.scale.x=ratio
		towline.position=Vector3(stern.x,.37,stern.y)+Vector3(aft.x,0.,aft.y)*5.11*ratio
		b.surface.set_shader_parameter("fishing_wake",Vector4(p.x,p.y,heading,16.*k*_ramp(17.5,18.8,s)))

func _port(b,t:float,k:float,s:float)->void:
	var a=b.amstel
	var first:=_ramp(1935.35,1935.47,t)*(1.-_ramp(1939.,1939.4,t))
	a._move(cutter,Vector2(291.,241.),.4,k*first,-PI+.048)
	var landing:=maxf(first,_ramp(1942.9,1943.5,t)*(1.-_ramp(1944.65,1944.85,t)))
	landing=maxf(landing,_ramp(1945.30,1945.32,t)*(1.-_ramp(1945.5,1945.9,t)))
	a._move(home,Vector2(291.,240.),.38,k*_ramp(1943.,1943.8,t)*(1.-_ramp(1947.,1949.,t)),.048)
	a._move(quay,Vector2(291.,232.13),5.15,k*landing,.048)
	var fleet:=_ramp(1936.97,1937.2,t)*(1.-_ramp(1938.19,1938.9,t))*k
	a._move(dredger,Vector2(478.,271.),.37,fleet,0.)
	a._move(hopper,Vector2(479.,280.5),.36,fleet,0.)
	if dredger.visible:
		baggerdek.turn(baggerseconden if baggerseconden>=0. else s-15.,fleet>.96)
	_tow(b,fleet*(1.-_ramp(25.,26.5,s)),s)
	# A short part of the voyage from the harbour to open water. Stay
	# between the arms. These silhouettes are not a census of the fleet.
	for i in outbound.size():
		var u:=s-50.-.43*i
		var p:=_point(SAIL_PATH,u)
		var d:=_heading(SAIL_PATH,u)
		var unit:=_ramp(0.,.18,u)*(1.-_ramp(5.2,6.7,u))*k
		a._move(outbound[i],p,.37,unit,-d)
		if i==1 and unit>.01:b.surface.set_shader_parameter("fishing_wake",Vector4(p.x,p.y,d,13.*unit))
	for i in sailors.size():
		var x:=252.+53.*i-31.*(s-88.)
		var z:=678.+(i%2)*42.+11.*sin(i+1.2*s)
		var u:=_ramp(1944.43,1944.54,t)*(1.-_ramp(1944.81,1944.875,t))
		a._move(sailors[i],Vector2(x,z),.4,14.*k*u,PI+.12*cos(i+1.2*s))
	# The same school seen in 1897 and 1932 becomes the assembly site.
	var call:=_ramp(RAID-.001,RAID,t)*(1.-_ramp(RAID+.004,RAID+.012,t))
	for i in men.size():
		var u:=_ramp(RAID-.001,RAID+.002,t)
		var p:=Vector2((i%6-2.5)*2.47+.49*sin(i),-16.6-2.6*floori(i/6.)+1.7*u+.49*cos(i))
		a._move(men[i],Town.SchoolSite+p.rotated(-Town.SCHOOL_YAW),Town.HIGH+.04,2.13*call*k,Town.SCHOOL_YAW+PI*.5+.35*sin(i))
	var feast:=_ramp(APRIL,1945.31,t)*(1.-_ramp(1945.34,1945.45,t))
	for i in flags.size():
		var x:=232.+31.*i
		a._move(flags[i],Vector2(x,236.-(x-210.)/21.),5.14,k*feast,.24)

func _closure(b,t:float,s:float)->void:
	var a=b.amstel
	var u:float=_ramp(1939.72,1939.747,t)*(1.-_ramp(1939.86,1939.96,t))*(1.-smoothstep(400.,1800.,b.current.y))
	# View from the IJsselmeer. Of several working cranes one is shown,
	# west of the seam, reaching east. The berth and the withdrawal
	# along the dike are illustrative. The bucket follows the jib.
	var clear:=_ramp(40.26,41.56,s)
	var p:=gap-Vector2(Works.HOOK.x,10.4*clear)
	var hook:=p+Vector2(Works.HOOK.x*u,0.)
	var lower:=_ramp(37.,39.7,s)*(1.-_ramp(40.,40.89,s))
	var drop:=1.46+4.97*lower
	var released:=t>=NORTH
	var high:=Works.HOOK.y*u+.32
	a._move(crane,p,.32,u)
	a._move(cable,hook,high,u)
	if cable.visible:cable.scale.y=drop*u
	a._move(shut,hook,high-drop*u,0. if released else u)
	a._move(scoop,hook,high-drop*u,u if released else 0.)
	greeting.show_at(s,u)

# The 1942 scene recalls the night air route over the IJsselmeer.
# Sequential silhouettes, no claim to a flight log, altitude or formation.
func _air(b,s:float,k:float)->void:
	dusk=_ramp(84.2,85.5,s)*(1.-_ramp(87.,87.95,s))*k
	for i in planes.size():
		var u:=s-86.3-(i-1)*.48
		var x:=243.+327.*u
		var z:float=75.+[103.,0.,-141.][i]-38.*u
		var light:=_ramp(-1.4,-1.05,u)*(1.-_ramp(.98,1.34,u))*dusk
		b.amstel._move(planes[i],Vector2(x,z),122.+14.*i,light*3.36,.092)

func _station(b,t:float,k:float,s:float)->void:
	var a=b.amstel
	var site:=_ramp(1936.4,1937.27,t)*(1.-_ramp(1940.5,1940.78,t))
	a._move(pit,Pump.SITE,Pump.LEVEL,k*site,Pump.YAW)
	var progress:=_ramp(1940.54,1941.4,t)
	a._move(floor_slab,Pump.SITE,Pump.LEVEL,k*progress,Pump.YAW)
	if floor_slab.visible:floor_slab.scale=Vector3(1.,progress,1.)*k
	var rise:=_ramp(1941.45,1942.72,t)
	a._move(hall,Pump.SITE,Pump.LEVEL+Pump.FLOOR*(1.-rise)*k,rise*k,Pump.YAW)
	if hall.visible:hall.scale=Vector3(1.,rise,1.)*k
	var elapsed:=pompseconden if pompseconden>=0. else s-82.
	var strength:=_ramp(STEAM,STEAM+.014,t)*(1.-_ramp(1943.05,1943.9,t))
	if t>=STEAM and pompseconden>=0.:strength=1.
	for i in vapour.size():
		var phase:=fposmod(elapsed*.76+i*.33,1.)
		var dx:=1.5+7.*(i-1.)
		var p:=Pump.SITE+Vector2(dx,18.5+6.5*phase).rotated(-Pump.YAW)
		a._move(vapour[i],p,.99,k*strength*sin(PI*phase),Pump.YAW)

func clear()->void:
	dusk=0.
	lesson=false
	station_on=false
	baggerseconden=-1.
	pompseconden=-1.
	hide()

func refresh(b)->void:
	var t:float=b.year
	visible=b.in_works and b.mode in ["urk","follow"] and t>=1932.4 and b.current.y<4200. and t<2000.
	dusk=0.
	station_on=visible and t>=STEAM
	if not visible:return
	var s:=clock(t)
	var k:float=b.precinct.town_size if b.precinct.active else 0.
	_closure(b,t,s)
	_port(b,t,k,s)
	_station(b,t,k,s)
	_air(b,s,k)

func captions(b)->void:
	b.tag_rects.clear()
	var t:float=b.year
	var span:float=b.current.y
	if station_on and t<1942.95895 and span<220. and b.camera.get_cull_mask_value(19):
		b.tag_rects.append(Pump.doorsnede(b.names,pompseconden if pompseconden>=0. else (clock(t)-82.)*3.))
		return
	if span>2300.:
		b._tag("Urk",Vector3(108.,38.,0.),Vector2(-19.,-21.),true,false,17)
		if span>9800.:
			b._tag("Lemmer",Vector3(8192,20,-20480),Vector2(47.,-3.))
			b._tag("Schokland",Vector3(12416,24,2176),Vector2(55.,-6.))
			b._tag("Vollenhove",Vector3(25050,0,-3320),Vector2(52.,3.),true,false,15)
		if t>RING and span>4800.:b._tag("Noordoostpolder",Vector3(9700.,0.,-6510.),Vector2.ZERO,false,false,18)
		if span>6500.:b._tag("IJsselmeer",Vector3(-4890.,0.,-3090.),Vector2.ZERO,false,false,17)
	elif span>150. and t>=1936.6 and t<1938.1:
		b._tag("Werkhaven",Vector3(489.,0.,316.),Vector2.ZERO,false,false,16)
	elif span>820. and t>=DRY:
		b._tag("Urk",Vector3(158.,58.,-43.),Vector2(-34.,-24.),true,false,17)
		b._tag("Noordoostpolder",Vector3(1390.,0.,-940.),Vector2.ZERO,false,false,16)

func story(t:float)->Array:
	if t<1934.30:return ["URK","De haring verdwijnt","De Afsluitdijk houdt het zoute zeewater tegen. Het IJsselmeer wordt langzaam zoet. De haring en ansjovis verdwijnen. Een deel van de Urker vissers vist al langer op de Noordzee."]
	if t<1935.25:return ["URK","De helling van Roos","Tegenover de havenmond ligt de werf van de familie Roos. Al in 1840 legde Jelle Roos hier drie hellingbanen aan. De timmerlieden trekken botters op het droge om de naden tussen de planken te dichten."]
	if t<1936.2:return ["URK","Een kotter aan de kade","Tussen de botters ligt een kotter. Zo’n vissersschip heeft een stuurhuis en vaart op de motor. Veel Urkers gebruiken nog een botter met een motor én zeilen."]
	if t<1937.:return ["URK","De Werkhaven","Ten oosten van de vissershaven begint in 1936 de aanleg van de Werkhaven. Hier kunnen de schepen van de dijkbouwers schuilen en materiaal ophalen."]
	if t<1938.16:return ["WERKHAVEN","De baggermolen","Emmers aan een ketting scheppen keileem van de bodem. Bovenaan kantelen ze. Via een goot glijdt de keileem in een bak. Een sleepboot trekt die naar de dijk."]
	if t<1939.71:return ["IJSSELMEER","Van twee kanten","Vanaf Lemmer en Urk leggen arbeiders de dijk aan. Ook Urker vissers werken mee. De opening tussen de twee uiteinden wordt steeds smaller."]
	if t<NORTH:return ["WESTERMEERDIJK","De laatste meters","Een drijvende kraan laat met een grijper keileem in het gat vallen. De taaie grond helpt het water tegen te houden. Tussen Urk en Schokland ligt nog open water."]
	if t<1939.756:return ["WESTERMEERDIJK","3 oktober 1939","De dijk is dicht. Op een plank boven de laatste kuil geven de burgemeesters van Urk en Lemsterland elkaar een hand. Nu kun je van Urk naar Friesland lopen."]
	if t<1940.35:return ["URK","3 oktober 1939","De dijk naar Lemmer is dicht. Voor het eerst kunnen de Urkers over de dijk naar de vaste wal. Urk is een schiereiland. Aan de oostkant liggen nog kilometers open water."]
	if t<1940.365:return ["URK","De vloot moet weg","Na de Duitse inval stuurt de overheid op 12 mei 1940 de botters naar Amsterdam. Zo kan het Duitse leger ze niet gebruiken om het IJsselmeer over te steken."]
	if t<1940.8:return ["URK","Over de nieuwe dijk","Op 13 mei fietsen de eerste drie Duitse militairen over de pas aangelegde dijk naar Urk. Twee dagen later blijft er een groep militairen op Urk. De bezetting begint."]
	if t<RING:return ["ZUIDERMEERDIJK","Het tweede gat","Ten zuiden van Schokland werken de dijkbouwers aan het laatste stuk tussen Urk en Ramspol. Ten noorden van de dijk komt de polder. Aan de zuidkant blijft water."]
	if t<START:return ["NOORDOOSTPOLDER","13 december 1940","Nu is de ring om de Noordoostpolder dicht. Binnen én buiten de ring staat nog water. Kijk naar Schokland en naar de oostkant van Urk."]
	if t<1942.34:return ["NOORDOOSTPOLDER","Het peil zakt","Op 7 januari 1941 begint het gemaal bij Lemmer te pompen. Op 22 april helpt een tweede gemaal in het oosten mee. De hoge delen van de bodem komen het eerst boven water. Bij Urk is het gemaal nog in aanbouw."]
	if t<1942.51:return ["URK","Het gezin Kropveld","In mei 1942 dwingt de Duitse bezetter het Joodse gezin Kropveld van Urk naar Amsterdam te verhuizen. Op 9 april 1943 vermoorden de nazi’s Israël Samuël, Hendrika en hun dochter Lea in Sobibor."]
	if t<DRY:return ["NOORDOOSTPOLDER","Het laatste water","Kijk waar het land van de polder de oude kust van Urk raakt. De bodem is nog nat en modderig. Arbeiders moeten straks greppels graven om het water af te voeren."]
	if t<STEAM:return ["NOORDOOSTPOLDER","9 september 1942","De Noordoostpolder geldt nu als droog. De zeebodem aan de oostkant van Urk is land geworden. Het gemaal bij Urk heeft nog geen water uit de polder gepompt."]
	if t>=1942.958 and t<1943.4:return ["LUCHTOORLOG","Boven het verduisterde Urk","Op 17 december 1942 schiet een Duitse nachtjager bij Urk de Lancaster ED333 neer. Alle zeven bemanningsleden komen om in de polder."]
	if t<1943.78:return ["URK","De eerste stoommachine","Op 2 november 1942 gaat ook het gemaal bij Urk aan. De dieselmotoren zijn nog niet klaar. Eerst levert stoom de kracht. Ook na de drooglegging moeten de gemalen regenwater blijven afvoeren."]
	if t<1944.84:return ["IJSSELMEER","Weer onder zeil","De bezetter neemt tientallen Urker schepen in beslag. Brandstof is schaars. Vanaf juni 1944 mogen de vissers de Noordzee niet meer op. Op het IJsselmeer vissen sommigen weer onder zeil."]
	if t<RAID-.001:return ["NOORDOOSTPOLDER","Werk in de polder","Wie in de polder werkt, hoeft lange tijd niet in Duitsland te werken. Ook onderduikers vinden hier een plek. Op 17 november 1944 doorzoeken Duitse militairen de hele polder op zoek naar mannen."]
	if t<1945.2:return ["WILHELMINASCHOOL","18 november 1944","Mannen van 18 tot 45 jaar moeten zich bij de school melden. De Duitse bezetter voert ongeveer tachtig Urkers via Vollenhove weg voor dwangarbeid."]
	if t<APRIL:return ["URK","De laatste bezettingsdagen","De laatste Duitse militairen vertrekken op 16 april 1945. Op 19 april vallen op het plein voor het raadhuis twee doden door een schot van een politieagent."]
	return ["URK","De eerste Canadezen","Op 20 april 1945 verwelkomen de Urkers de eerste Canadese militairen. De vroegere oostkust ligt nu op het droge. De Bult steekt boven de polder uit."]
