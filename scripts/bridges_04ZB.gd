extends Node3D
## Dated map geometry. No independent clock. Rewinding recomputes all states.
const Parts=preload("res://scripts/bridge_parts_04ZB.gd")
const WORKS:=1965.+97./365.
const PIERS:=1967.+7./12.
# Illustrative pause during documented winter conditions. These positions
# on the clock are not calendar observations or an ice extent record.
const FROST:=1969.97
const THAW:=1970.13
const K_OPEN:=1970.+195./365.
const R_OPEN:=1949.+130./365.
const RAM1:=1949.+66./365.
const RAM2:=1949.+67./365.
const RAM3:=1949.+68./365.
const K_SOUTH:=Vector3(3138.,0.,5935.)
const K_NORTH:=Vector3(4001.,0.,5086.)
const K_CENTRE:=(K_SOUTH+K_NORTH)*.5
const CEMENT:=Color("#e7e1ce")
const BASE:=Color("#939e9c")
const SURFACE:=Color("#3b5159")
const EDGE:=Color("#ffefd0")
const IRON:=Color("#478c91")
const LEAF:=Color("#d97847")
const FILL:=Color("#dcc48b")
const ROAD:=Color("#565f62")
const GLASS:=Color("#235764")
var parts:=Parts.new()
var ketel:=Node3D.new()
var ram:=Node3D.new()
var stages:Array[Dictionary]=[]
var columns:Array[Node3D]=[]
var arms:Array[Node3D]=[]
var valves:Array[Node3D]=[]
var traffic:Array[Node3D]=[]
var rams:Array[Node3D]=[]
var abutment:float
var last_year:=-1.
var open_for_traffic:=false
var ram_open:=false
var ram_first:=false
var ram_moving:=false
var ram_last:=false

func _axis(node:Node3D,a:Vector3,b:Vector3)->void:
	var x:=(b-a).normalized()
	node.transform=Transform3D(Basis(x,Vector3.UP,x.cross(Vector3.UP)),a)

func build()->void:
	ketel.name="Ketelbrug"
	ram.name="Ramspolbrug"
	add_child(ketel)
	add_child(ram)
	_axis(ketel,K_SOUTH,K_NORTH)
	# Scale the two out-of-dike ramps to the gap on the model coastline.
	# The northern ramp is longer on the 1965 drawing.
	var between:=K_SOUTH.distance_to(K_NORTH)
	abutment=(between-770.)*.445
	_ramp(false,abutment)
	_ramp(true,between-abutment-770.)
	_ketel()
	_ramspol()
	update_year(800.)

func _schedule(node:Node3D,begin:float,end:float,axis:String="x")->void:
	stages.append({"node":node,"start":begin,"end":end,"axis":axis})

func _ramp(north:bool,outside:float)->void:
	var origin:=K_SOUTH.distance_to(K_NORTH) if north else 0.
	var forward:=-1. if north else 1.
	var surveyed:=70. if north else 120.
	var place:="Noord" if north else "Zuid"
	var checkpoint:=1965.+180./365.
	# The two published intermediate lengths are used, not a simultaneous
	# linear extension from bank to deck. The landward slope is clipped.
	for i in 2:
		var start:=0. if i==0 else surveyed
		var stop:=surveyed if i==0 else outside
		var length:=forward*(stop-start)
		var y0:=45.+start/outside*32.
		var y1:=45.+stop/outside*32.
		parts.beam(0.,length,0.,45.,-4.,y0,-4.,y1,FILL,108.)
		parts.beam(0.,length,0.,103.,-2.,5.,-2.,5.,BASE,115.)
		var body:=parts.commit(ketel,place+"Dam"+str(i),Vector3(origin+forward*start,0,0))
		_schedule(body,WORKS if i==0 else checkpoint,checkpoint if i==0 else 1967.+151./365.)
	parts.beam(-forward*310.,0.,0.,44.,-3.,15.,-3.,45.,FILL,86.)
	_schedule(parts.commit(ketel,place+"Oprit",Vector3(origin,0,0)),WORKS,1966.87,"y")
	for pair in [[-310.,0.,15.,45.],[0.,outside,45.,77.]]:
		var x:float=forward*pair[0]
		var y:float=forward*pair[1]
		var u:float=pair[2]
		var v:float=pair[3]
		parts.beam(x,y,0.,32.5,u,u+2.,v,v+2.,ROAD)
		parts.beam(x,y,0.,1.5,u+2.,u+2.6,v+2.,v+2.6,EDGE)
	_schedule(parts.commit(ketel,place+"Rijbaan",Vector3(origin,0,0)),1970.23,1970.46,"show")

func _deck(a:float,b:float,deep:bool=true)->void:
	var h:=13. if deep else 9.
	for s in [-1.,1.]:
		parts.beam(a,b,s*8.15,13.8,-h,-3.,-8.,-3.,CEMENT,9.3)
	parts.box(minf(a,b),-4.,0.,absf(b-a),4.,32.5,CEMENT)
	parts.box(minf(a,b),0.,0.,absf(b-a),.9,30.5,SURFACE)
	for z in [-15.6,0.,15.6]:
		parts.box(minf(a,b),.8,z,absf(b-a),1.2,1.15,EDGE)
	parts.box(minf(a,b),.9,9.3,absf(b-a),.45,.84,EDGE)

func _ketel()->void:
	# Facing from Kamperhoek to Zwolse Hoek: 40 m, bascule station,
	# 65 m + 7 x 80 m + 65 m. The 18 m navigation channel stays open below.
	for i in 10:
		var x:=40. if i==0 else (80. if i==1 else 145.+80.*(i-2))
		var from_north:=float(9-i)/9.
		var start:=PIERS+.70*from_north
		var width:=13.
		parts.box(0. if i==0 else -width*.5,0.,0.,20. if i==0 else width,11.,36.,BASE)
		if i==0:
			parts.box(0.,3.,0.,20.,75.,34.,CEMENT)
		else:
			for z in [-8.,8.]:
				parts.box(-3.6,8.,z,7.2,55.,7.,CEMENT)
				parts.box(-6.,61.,z,12.,6.,13.,BASE)
		var pier:=parts.commit(ketel,"Pijler"+str(i+1),Vector3(abutment+x,0.,0.))
		columns.append(pier)
		_schedule(pier,start,start+.56,"y")
		if i<2:continue
		# Each pair of deck arms grows away from its own hammerhead.
		var tick:=1968.93+from_north*.94
		_deck(0.,5.)
		_deck(0.,-5.)
		_schedule(parts.commit(ketel,"Hamer"+str(i),Vector3(abutment+x,78.,0.)),tick-.11,tick)
		for sign_x in [-1.,1.]:
			_deck(0.,sign_x*35.)
			var arm:=parts.commit(ketel,"Arm",Vector3(abutment+x+sign_x*5.,78.,0.))
			arms.append(arm)
			_schedule(arm,tick,tick+.225)
	for end in [[80.,25.,1969.90],[770.,-25.,1969.13],[0.,40.,1969.63]]:
		_deck(0.,end[1],false)
		_schedule(parts.commit(ketel,"Eindvak",Vector3(abutment+end[0],78.,0.)),end[2],end[2]+.16)
	# Adjacent steel leaves pivot around a transverse axis over the cellar.
	for z in [-8.15,8.15]:
		parts.box(0.,-4.,0.,23.6,4.,16.12,LEAF)
		parts.box(0.,0.,0.,23.6,1.,14.7,SURFACE)
		for edge in [-7.65,7.65]:
			parts.box(0.,1.,edge,23.6,1.25,1.,LEAF)
		var leaf:=parts.commit(ketel,"Brugval",Vector3(abutment+56.4,78.,z))
		valves.append(leaf)
	# From Kamperhoek towards the Noordoostpolder local +Z faces the
	# Ketelmeer. The console joins the tower to the bascule cellar here.
	# Heights are exaggerated at map scale.
	parts.box(-4.,0.,0.,8.,38.,8.,CEMENT)
	parts.box(-4.,0.,-4.,8.,7.,12.,BASE)
	parts.box(-7.,37.,0.,14.,3.,16.,EDGE)
	parts.box(-6.,40.,0.,12.,10.,14.,GLASS)
	parts.box(-7.,50.,0.,14.,2.,17.,CEMENT)
	_schedule(parts.commit(ketel,"Brugwachter",Vector3(abutment+50.,70.,22.)),1970.22,1970.38,"y")
	for x in range(90,770,40):
		parts.box(x,0.,-15.,1.1,14.,1.1,EDGE)
		parts.box(x,13.,-15.,1.2,1.,4.,EDGE)
	_schedule(parts.commit(ketel,"Lichtmasten",Vector3(abutment,79.,0.)),1970.30,1970.49,"y")
	for i in 3:
		var tint:Color=[Color("#ffb35d"),Color("#e5f7f0"),Color("#c85240")][i]
		parts.box(-6.,0.,0.,12.,4.,5.3,tint)
		parts.box(-3.,4.,0.,6.,1.6,4.2,GLASS)
		traffic.append(parts.commit(ketel,"Verkeer"))

func _fraction(a:float,b:float,t:float)->float:
	return smoothstep(0.,1.,inverse_lerp(a,b,t))

func update_year(t:float)->void:
	last_year=t
	ketel.visible=t>=WORKS
	var build_time:=t
	if t>=FROST and t<1970.22:
		build_time=FROST if t<THAW else lerpf(FROST,1970.22,inverse_lerp(THAW,1970.22,t))
	for stage in stages:
		var f:=_fraction(stage.start,stage.end,build_time)
		var item:Node3D=stage.node
		item.visible=f>.0001
		match stage.axis:
			"x":item.scale.x=maxf(f,.0001)
			"y":item.scale.y=maxf(f,.0001)
			"show":item.visible=f>=.9999
	for leaf in valves:leaf.visible=t>=1970.22
	apply_opening(5. if t>=K_OPEN else 0.)
	_update_ram(t)

func apply_opening(seconds:float)->void:
	# A held date gives the traffic scene its own few seconds on 15 July.
	# Direct date picks resolve to the completed crossing and a clear deck.
	var angle:float=deg_to_rad(63.)*(1.-_fraction(0.,1.75,seconds))
	for leaf in valves:leaf.rotation.z=angle
	open_for_traffic=seconds>=1.75
	for i in traffic.size():
		var u:=_fraction(1.75+.18*i,3.83+.18*i,seconds)
		traffic[i].visible=open_for_traffic and seconds>=1.75+.18*i and u<1.
		traffic[i].position=Vector3(abutment+6.+u*747.,79.1,5.2)

const R_NORTH:=Vector3(16892.,0.,5310.)
const R_SOUTH:=Vector3(17016.,0.,5661.)
const R_CENTRE:=(R_NORTH+R_SOUTH)*.5
var temporary:Node3D
var ferry:Node3D

func _ramspol()->void:
	_axis(ram,R_NORTH,R_SOUTH)
	# Map interval along the two historical crossings on the 1955 sheet.
	# High land at the north and south, with a guide dam between the channels.
	var length:=R_NORTH.distance_to(R_SOUTH)
	parts.beam(-135.,0.,0.,21.,-2.,15.,-2.,43.,FILL,47.)
	parts.beam(79.,191.,0.,25.,-2.,34.,-2.,34.,FILL,53.)
	parts.beam(length,length+130.,0.,21.,-2.,34.,-2.,20.,FILL,48.)
	parts.box(79.,34.,0.,112.,2.,11.,ROAD)
	parts.beam(length,length+130.,0.,11.,34.,36.,20.,22.,ROAD)
	parts.beam(-135.,0.,0.,11.,15.,17.,43.,45.,ROAD)
	_schedule(parts.commit(ram,"Leidam"),1940.9,1942.4,"y")
	# Show a temporary crossing up to the arrival of the permanent superstructure.
	parts.box(186.,19.,15.,190.,3.,7.,CEMENT)
	for i in 7:parts.box(207.+23.5*i,0.,15.,3.,19.,9.,BASE)
	temporary=parts.commit(ram,"TijdelijkeBrug")
	parts.box(-7.,.5,0.,14.,3.,8.,IRON)
	parts.box(-4.,3.5,0.,6.,2.,5.,EDGE)
	ferry=parts.commit(ram,"Pont")
	for i in 4:
		var x:=191.+(i+1)*(length-191.)/5.
		parts.box(x-2.5,0.,0.,5.,30.,13.,CEMENT)
		parts.box(x-4.,29.,0.,8.,2.,16.,BASE)
	for x in [29.,48.]:
		parts.box(x-2.,0.,0.,4.,33.,14.,CEMENT)
		parts.box(x-3.,32.,0.,6.,3.,16.,BASE)
	_schedule(parts.commit(ram,"Pijlers"),1947.,1948.74,"y")
	for pair in [[191.,271.,1948.+335./366.,1948.+350./366.],[length,271.,1948.+350./366.,1949.]]:
		parts.box(minf(0.,pair[1]-pair[0]),30.,0.,absf(pair[1]-pair[0]),5.,11.,IRON)
		parts.box(minf(0.,pair[1]-pair[0]),35.,0.,absf(pair[1]-pair[0]),1.,9.,ROAD)
		for edge in [-5.,5.]:parts.box(minf(0.,pair[1]-pair[0]),35.,edge,absf(pair[1]-pair[0]),2.,.75,EDGE)
		_schedule(parts.commit(ram,"VastDek",Vector3(pair[0],0.,0.)),pair[2],pair[3])
	for pair in [[0.,29.,44.,39.],[29.,48.,39.,39.],[48.,79.,39.,35.]]:
		var a:float=pair[0]
		var b:float=pair[1]
		var h:float=pair[2]
		var j:float=pair[3]
		parts.beam(a,b,0.,11.,h-5.,h,j-5.,j,LEAF if a==29. else IRON)
		parts.beam(a,b,0.,9.,h,h+1.,j,j+1.,ROAD)
		for edge in [-5.,5.]:parts.beam(a,b,edge,.75,h,h+2.,j,j+2.,EDGE)
		rams.append(parts.commit(ram,"Ramsdiep"))
	parts.box(23.,31.,-9.,7.,13.,7.,CEMENT)
	parts.box(21.,44.,-9.,11.,7.,9.,GLASS)
	parts.box(20.,51.,-9.,13.,1.,11.,EDGE)
	_schedule(parts.commit(ram,"Brugwachter"),RAM3,R_OPEN,"y")

func _update_ram(t:float)->void:
	ram.visible=t>=1940.9
	temporary.visible=t>=1946.34 and t<R_OPEN
	ferry.visible=t>=1946.34 and t<R_OPEN
	ferry.position=Vector3(37.,1.,17.)
	ram_first=t>=RAM1
	ram_moving=t>=RAM2
	ram_last=t>=RAM3
	ram_open=t>=R_OPEN
	rams[0].visible=ram_first
	rams[1].visible=ram_moving
	rams[2].visible=ram_last
