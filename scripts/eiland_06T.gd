extends Node3D
## Shared local scenery. Only the camera and reading pace are specific to
## the optional chapter. Years between observations are animation cues.
const Civil=preload("res://scripts/gebouwen_06T.gd")
const Camp=preload("res://scripts/kamp_06T.gd")
const Yard=preload("res://scripts/werf_06T.gd")
const Fleet=preload("res://scripts/visserij_06R.gd")
const People=preload("res://scripts/buurt_06S.gd")
const SchoolSite:=Vector2(-17.,79.)
const HallSite:=Vector2(174.,105.)
const CampSite:=Vector2(-66.,64.)
const SCHOOL_YAW:=PI-.43 # door and forecourt face the harbour
const HALL_YAW:=-.119
const CAMP_YAW:=1.10
const HIGH:=23.5
const TIMES:=[[0.,1896.],[4.,1896.65],[7.,1897.46],[10.,1901.38],[12.,1902.],
	[17.,1902.99],[18.,1903.1],[20.,1904.],[23.,1904.68],[26.,1905.62],
	[28.,1906.],[31.,1910.],[34.,1910.97],[36.,1914.0],[38.,1914.32],
	[41.,1914.65],[44.,1914.994],[46.,1914.999],[49.,1915.08],[52.,1915.29],
	[56.,1915.999],[58.,1916.01],[62.,1916.030],[65.,1916.0355],[67.,1916.0365],
	[70.,1916.055],[72.,1916.35],[75.,1916.80],[77.,1917.01],[80.,1917.40],
	[81.,1917.66],[82.,1918.50],[83.,1919.01],[84.,1919.35],[85.3,1919.94],[86.,1924.],[88.,1924.96],
	[89.,1927.5],[90.,1931.],[93.,1932.06],[94.,1932.10],[98.,1932.20],
	[101.,1932.29],[104.,1932.345],[107.,1932.405],[110.,1932.49]]
# Seconds, east, vertical span, south, aim height.
const SHOTS:=[
	[0.,133.,414.,82.,19.],[2.,17.,202.,85.,21.],[5.,-17.,75.,79.,27.],
	[8.,-17.,75.,79.,27.],[10.,72.,231.,137.,14.],[12.,216.,312.,243.,5.],
	[17.,230.,304.,258.,5.],[19.,204.,201.,163.,10.],
	[22.,174.,61.,105.,18.],[26.5,174.,61.,105.,18.],
	[28.5,262.,209.,120.,12.],[31.,367.,39.,141.,8.],[34.,367.,39.,141.,8.],
	[36.,343.,162.,208.,8.],[38.,327.,43.,286.,6.],[41.,260.,40.,286.,6.],
	[43.,165.,225.,221.,9.],[45.,45.,57.,165.,7.],
	[46.,44.,57.,165.,7.],[47.5,-4.,165.,115.,18.],[49.,-66.,120.,64.,27.],[52.,-66.,81.,64.,27.],
	[55.,-74.,64.,78.,27.],[57.,-74.,64.,78.,27.],
	[59.5,26.,326.,52.,20.],[61.,360.,866.,-102.,14.],
	[62.5,660.,1190.,-212.,11.],[69.,660.,1190.,-212.,11.],
	[71.,195.,493.,83.,14.],[73.,9.,99.,152.,8.],
	[74.5,2.,39.,155.,8.],[76.5,2.,39.,155.,8.],[78.5,-38.,136.,111.,19.],
	[80.,-66.,84.,64.,28.],[86.,-66.,84.,64.,28.],
	[88.,-42.,119.,67.,26.],[90.,-17.,82.,79.,27.],[93.,-17.,82.,79.,27.],
	[95.,94.,313.,74.,17.],[97.,354.,2020.,-174.,10.],
	[99.,-2720.,10900.,-2590.,0.],[101.,-16300.,46500.,-21800.,0.],
	[103.,-28340.,28900.,-36700.,0.],[105.,-32906.,7750.,-33948.,0.],
	[107.,-32906.,6350.,-33948.,0.],[110.,-28400.,29400.,-37200.,0.]]
var lesson:=false
var low_school:MeshInstance3D
var upper_school:MeshInstance3D
var wings:MeshInstance3D
var former:MeshInstance3D
var hall:MeshInstance3D
var roos:MeshInstance3D
var east:MeshInstance3D
var west:MeshInstance3D
var wall:MeshInstance3D
var hut:MeshInstance3D
var fence:MeshInstance3D
var motor:MeshInstance3D
var pupils:Array[MeshInstance3D]=[]
var officers:Array[MeshInstance3D]=[]
var arrivals:Array[MeshInstance3D]=[]
var medical:Array[MeshInstance3D]=[]
var guards:Array[MeshInstance3D]=[]
var harbour:Array[MeshInstance3D]=[]
var flood:=0.

static func clock(t:float)->float:
	for i in range(1,TIMES.size()):
		var a:Array=TIMES[i-1]
		var b:Array=TIMES[i]
		if t<=b[1]:return lerpf(a[0],b[0],clampf(inverse_lerp(a[1],b[1],t),0.,1.))
	return TIMES[-1][0]

func framing(t:float)->Vector4:
	var s:=clock(t)
	return Vector4(Fleet.interpolate(SHOTS,s,1),Fleet.interpolate(SHOTS,s,2,true),
		Fleet.interpolate(SHOTS,s,3),Fleet.interpolate(SHOTS,s,4))

func _add(form:ArrayMesh)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=form
	n.hide()
	add_child(n)
	return n

func install()->void:
	name="UrkRondDeEersteWereldoorlog"
	hide()
	low_school=_add(Civil.school(false))
	upper_school=_add(Civil.school(true))
	wings=_add(Civil.wings())
	former=_add(Civil.former())
	hall=_add(Civil.raad(false))
	roos=_add(Yard.roos())
	east=_add(Yard.build())
	west=_add(Yard.build(true))
	wall=_add(Yard.wall())
	motor=_add(Yard.motor())
	hut=_add(Camp.build(Camp.BARRACK))
	fence=_add(Camp.build(Camp.ENCLOSURE))
	var nurse:=Camp.attendant()
	medical=[_add(Camp.litter()),_add(nurse),_add(nurse)]
	var children:=[People.build(0),People.build(1),People.build(2),People.build(3)]
	var allied:=Camp.officer(true)
	var local:=Camp.officer(false)
	for i in 13:pupils.append(_add(children[(i*7+i/3)%4]))
	for i in 11:officers.append(_add(allied))
	for i in 4:
		guards.append(_add(local))
		arrivals.append(_add(allied))
	var sail:=preload("res://scripts/botters_06R.gd").build(false,true)
	for i in 20:harbour.append(_add(motor.mesh if i%3==0 else sail))

func _grow(node:MeshInstance3D,p:Vector2,y:float,yaw:float,u:float,amount:float)->void:
	node.visible=u>.003
	if not node.visible:return
	node.position=Vector3(p.x,y,p.y)
	node.rotation.y=yaw
	node.scale=Vector3(1.,u,1.)*amount

func _village(b,t:float,k:float)->void:
	var opened:=smoothstep(1896.05,1897.33,t)
	var rebuild:=smoothstep(1931.,1931.35,t)
	var renewed:=smoothstep(1931.36,1932.,t)*(1.-smoothstep(1987.,1987.8,t))
	_grow(low_school,SchoolSite,HIGH,SCHOOL_YAW,opened*(1.-rebuild),k)
	_grow(upper_school,SchoolSite,HIGH,SCHOOL_YAW,renewed,k)
	var school:=smoothstep(1864.,1864.88,t)
	_grow(wings,HallSite,12.,HALL_YAW,school,k)
	_grow(former,HallSite,12.,HALL_YAW,school*(1.-smoothstep(1904.24,1904.62,t)),k)
	_grow(hall,HallSite,12.,HALL_YAW,smoothstep(1904.68,1905.52,t),k)
	# A group entering the school. Individual paths are fixed in local
	# coordinates so reversal and a direct jump give the same silhouettes.
	var u:=clock(t)
	var before:=smoothstep(6.,7.,u)*(1.-smoothstep(8.5,10.25,u))
	var after:=smoothstep(92.6,93.,u)*(1.-smoothstep(94.5,96.,u))
	for i in pupils.size():
		var n:=pupils[i]
		var a:=maxf(before,after)
		if a<.01:
			n.hide()
			continue
		var q:=smoothstep(5.7,9.8,(u if before>0. else u-86.)-.085*i)
		var x:=(i-6.)*2.31*(1.-.35*q)+.75*sin(i*5.)
		var p:=Vector2(x,-16.9+2.*q-1.7*sin(i*2.1)-.55*(i%3))
		b.amstel._move(n,SchoolSite+p.rotated(-SCHOOL_YAW),HIGH+.04,k*a*(1.52+.15*sin(i)),SCHOOL_YAW-PI*.5-.09*x)

func _dock(b,t:float,k:float)->void:
	_grow(roos,Yard.ROOS,Yard.LEVEL,0.,smoothstep(1840.,1840.9,t)*(1.-smoothstep(1969.,1972.,t)),k)
	_grow(east,Yard.EAST,Yard.LEVEL,Yard.EAST_ANGLE,smoothstep(1862.,1862.9,t),k)
	_grow(west,Yard.WEST,Yard.LEVEL,0.,smoothstep(1878.,1879.9,t),k)
	_grow(wall,Yard.WEST,Yard.LEVEL,0.,smoothstep(1915.,1917.,t),k)
	# Keep the new basin's west entrance clear. The short motor run has
	# its own stretch of open water between the two rows of berths.
	var active:=smoothstep(1903.,1905.,t)*(1.-smoothstep(1946.,1950.,t))
	for i in harbour.size():
		var j:=i%10
		var p:=Vector2([224.,235.,247.,274.,287.,296.,321.,333.,345.,358.][j],249.-.036*j) if i<10 else Vector2(234.+14.3*j,315.-.64*j)
		var installed:=smoothstep(1917.+.63*i,1918.+.63*i,t) if i%3==0 else 1.
		if i in [4,5]:installed*=1.-smoothstep(1935.15,1935.37,t)
		if i%3!=1:installed*=1.-smoothstep(1941.18+.057*i,1941.62+.057*i,t)
		b.amstel._move(harbour[i],p,.38,k*active*installed*(1. if i%3==0 else 12.9),PI*.5 if i<10 else -PI*.5)
	var run:=smoothstep(1914.25,1914.77,t)
	var at:=Vector2(332.-77.*run,286.)
	var move:=smoothstep(1914.,1914.28,t)*(1.-smoothstep(1914.75,1915.,t))
	b.amstel._move(motor,at,.34,k*move,PI)
	if motor.visible:b.surface.set_shader_parameter("fishing_wake",Vector4(at.x,at.y,PI,13.*k*move))

func _camp(b,t:float,k:float)->void:
	# Arrival is a symbolic group near the Westhaven. The evidence for
	# the address is stronger than for a footprint on this grid.
	var arrival:=smoothstep(0.,1.,inverse_lerp(1914.993,1914.996,t))*(1.-smoothstep(1915.055,1915.12,t))
	for i in 4:
		var x:=42.5+2.3*i-8.*smoothstep(0.,1.,inverse_lerp(1914.994,1915.08,t))
		# Follow the crest from (18,167) to (68,172). This wall sits
		# 4.4 units above the flattened port surface at 0.7.
		var q:=Vector2(x,167.+.1*(x-18.)+.19*sin(i*2.1))
		b.amstel._move(arrivals[i],q,5.11,k*arrival*2.55,PI-.09967)
	var built:=smoothstep(1915.09,1915.25,t)
	_grow(hut,CampSite,HIGH,CAMP_YAW,built*(1.-smoothstep(1924.,1924.85,t)),k)
	_grow(fence,CampSite,HIGH,CAMP_YAW,built*(1.-smoothstep(1918.87,1919.,t)),k)
	var group:=smoothstep(1915.26,1915.4,t)*(1.-smoothstep(1917.17,1917.39,t))
	var duty:=maxf(group,smoothstep(1918.28,1918.53,t)*(1.-smoothstep(1918.85,1918.98,t)))
	var s:=clock(t)
	var care:=smoothstep(1919.,1919.13,t)*(1.-smoothstep(1919.82,1919.99,t))
	for i in medical.size():
		var x:=-41.+6.45*smoothstep(1919.,1919.98,t)
		var offset:=Vector2(x+2.44*(0. if i==0 else (1. if i==1 else -1.)),0.)
		b.amstel._move(medical[i],CampSite+offset.rotated(-CAMP_YAW),HIGH+.04,2.1*care*k,CAMP_YAW)
	for i in officers.size():
		var n:=officers[i]
		n.hide()
		if group<.002:continue
		var walk:=smoothstep(51.5+.32*i,56.2+.28*i,s)
		var point:=Vector2(-29.+3.6*i+1.9*sin(i)+7.5*walk,9.95+1.42*cos(i*2.7))
		if i>=8:point=Vector2(-33.+.33*(i-8),-2.8+1.7*(i-8))
		b.amstel._move(n,CampSite+point.rotated(-CAMP_YAW),HIGH+.04,2.12*group*k,CAMP_YAW+.66*cos(i))
	for i in guards.size():
		var side:=1. if i%2==0 else -1.
		var point:=Vector2(-9.+23.*sin(.32*s+1.9*i),16.6*side)
		if i>=2:point=Vector2(-37.2,side*2.9)
		var yaw:=0. if i>=2 or cos(.32*s+1.9*i)>0. else PI
		b.amstel._move(guards[i],CampSite+point.rotated(-CAMP_YAW),HIGH+.04,k*2.24*duty,CAMP_YAW+yaw)

static func surge(t:float)->float:
	# Work in days so neighbouring fractional years stay distinguishable.
	var day:=(t-1916.)*366.
	return smoothstep(11.,13.,day)*(1.-smoothstep(13.4,19.,day))

func _ink(b,pads:Vector3,storm:float)->void:
	b.surface.set_shader_parameter("civic_sites",pads)
	b.precinct.town.material_override.set_shader_parameter("civic_sites",pads)
	b.surface.set_shader_parameter("january_flood",storm)

func clear(b)->void:
	lesson=false
	flood=0.
	_ink(b,Vector3.ZERO,0.)
	hide()

func refresh(b)->void:
	var t:float=b.year
	var k:float=b.precinct.town_size
	visible=b.in_works and b.mode in ["urk","follow"] and t>=1840. and b.precinct.active and k>.001
	flood=surge(t) if visible else 0.
	if not visible:
		_ink(b,Vector3.ZERO,0.)
		return
	var pads:=Vector3(smoothstep(1863.7,1864.,t),smoothstep(1895.72,1896.,t)*(1.-smoothstep(1987.8,1988.,t)),
		smoothstep(1914.99,1915.03,t)*(1.-smoothstep(1924.85,1925.,t)))
	_ink(b,pads*k,flood*k)
	_village(b,t,k)
	_dock(b,t,k)
	_camp(b,t,k)

func captions(b)->void:
	b.tag_rects.clear()
	var t:float=b.year
	if b.current.y>4000.:
		b._tag("Urk",Vector3.ZERO,Vector2(-18.,-17.),true,false,17)
		b._tag("Afsluitdijk",Vector3(-32906,0,-33948),Vector2(0.,-32.),false,false,17)
		b._tag("IJsselmeer" if t>=b.dates[4] else "Zuiderzee",Vector3(-23400,0,-20600),Vector2.ZERO,false,false,17)
		return
	if t>=1916.01 and t<1916.3 and b.current.y>800.:
		b._tag("Urk",Vector3(190.,45.,0.),Vector2(0.,-22.),true,false,17)
		return
	if t>=1902. and t<1904.:
		b._tag("Westhaven",Vector3(83.,2.,198.),Vector2.ZERO,false,false,15)
		b._tag("Oosthaven",Vector3(271.,2.,191.),Vector2.ZERO,false,false,15)
		if t>=1902.91:b._tag("Nieuwe Haven",Vector3(285.,2.,284.),Vector2.ZERO,false,false,16)

func story(t:float)->Array:
	if t<1901.:return ["URK","Twaalf klaslokalen","De school in het dorp is te klein. Op 11 mei 1897 gaan de kinderen naar de nieuwe openbare school bij de vuurtoren. Het oude gebouw krijgt een andere bestemming."]
	if t<1902.:return ["URK","Waar zijn de kinderen?","In mei 1901 missen ongeveer honderd kinderen wekenlang les. Ze helpen hun ouders vissen en ansjovis verwerken."]
	if t<1904.:return ["URK","De Nieuwe Haven","In 1902 leggen de bouwers vóór de Oosthaven een nieuwe kom aan. Die is een halve meter dieper dan de oude kommen. De langere dam houdt meer golven buiten."]
	if t<1908.:return ["URK","Van school naar raadhuis","De nieuwe school staat bij de vuurtoren. Hier, op de plek van de oude klaslokalen, verrijst in 1904 en 1905 het raadhuis. In de zijvleugels komen woningen voor de dokter en de burgemeester."]
	if t<1914.:return ["OOSTHAVEN","De werf van Metz","Een helling is een schuine baan om een schip uit het water te trekken. Hier kunnen de timmerlieden ook onder de waterlijn werken. In 1910 neemt Wypke Metz de werf over."]
	if t<1914.9:return ["URK","Zeilen met een hulpmotor","In 1914 krijgt de UK 64 een motor. Daarvoor maken de bouwers één vak van de bun droog. In de andere vakken blijft water staan om de vis levend te bewaren. Bij genoeg wind kan de motor uit."]
	if t<1915.04:return ["URK","Een huis in Wijk 1","Op 30 december 1914 komen vier Belgische officieren aan. Ze krijgen onderdak in een gehuurd huis in Wijk 1. Nederland is neutraal en moet voorkomen dat ze weer meevechten."]
	if t<1915.80:return ["URK","Tussen de kerk en de vuurtoren","Nederland houdt de officieren vast om ze buiten de strijd te houden. Dat heet internering. Wie niet belooft te blijven, krijgt strenge bewaking. Urker soldaten bewaken de houten barak met twee hekken van prikkeldraad."]
	if t<1916.01:return ["URK","Wie verblijven hier?","Op 31 december 1915 zijn er 39 geallieerde officieren op Urk. Er zijn 30 Belgen, 7 Britten en 2 Fransen. Ze mogen op vaste uren over het eiland wandelen. De bewakers lopen mee."]
	if t<1916.2:return ["ZUIDERZEE","De stormvloed van januari","In de nacht van 13 op 14 januari 1916 stijgt het water bij Urk tot 2,63 meter boven NAP. Het weiland stroomt helemaal onder. Kijk hoe de hoge Bult boven water uitsteekt."]
	if t<1917.25:return ["WESTHAVEN","Een muur bij Hakvoort","Klaas Hakvoort en zijn zonen groeven deze scheepswerf in 1878 en 1879 uit de Bult. Volgens de werf metselden Belgische militairen die op Urk waren geïnterneerd hier tijdens de oorlog een muur."]
	if t<1918.2:return ["URK","De barak blijft staan","In mei 1917 vertrekken de laatste officieren naar Zeist. De barak staat een tijd leeg. Wat kan het eiland met zo’n groot gebouw doen?"]
	if t<1918.95:return ["URK","Opnieuw bewaking","In 1918 komt er een andere groep militairen. Het terrein dient nu korte tijd als strafkamp. Aan het einde van de oorlog houdt de internering op."]
	if t<1924.:return ["URK","Een noodhospitaal","In 1919 breekt op Urk vlektyfus uit. De houten barak doet nu dienst als ziekenhuis. De hekken en bewakers zijn weg."]
	if t<1927.:return ["URK","De barak verdwijnt","In 1924 wordt de barak afgebroken. De school bij de vuurtoren blijft staan. Daar komen steeds meer kinderen bij."]
	if t<1932.13:return ["URK","Twee scholen onder één dak","Vanaf 1927 heet de school de Wilhelminaschool. Ook de Rehobothschool krijgt er lokalen. In 1931 en 1932 wordt er op dezelfde plek een groter gebouw met een bovenverdieping neergezet."]
	if t<1932.40437158:return ["ZUIDERZEE","Waar blijft de laatste opening?","De stormvloed van 1916 en de voedselschaarste tijdens de oorlog geven de plannen voor drooglegging meer steun. In 1918 komt de Zuiderzeewet. In het noorden werken de dijkbouwers naar elkaar toe."]
	return ["IJSSELMEER","28 mei 1932","Het laatste gat in de Afsluitdijk is dicht. De Zuiderzee ten zuiden van de dijk heet nu IJsselmeer. Urk is nog een eiland. De vissers moeten voortaan door een sluis om op zee te komen."]
