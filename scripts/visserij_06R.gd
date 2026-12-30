extends Node3D
## One clock for the town, harbour and crossing. Fractional years spread
## out the spring of 1890 for comparison, not a dated sailing log.
const Botter=preload("res://scripts/botters_06R.gd")
const Crate=preload("res://scripts/vangst_06R.gd")
const Schuit=preload("res://scripts/vissers_06P.gd")
const Stores=preload("res://scripts/tonnen_06Q.gd")
const People=preload("res://scripts/bestuur_06P.gd")
const TIMES:=[[0.,1800.],[3.,1807.],[7.,1819.],[10.,1819.97],[14.,1832.],
	[18.,1854.],[19.,1856.40],[22.,1856.82],[25.,1857.5],[30.,1882.],
	[33.,1886.96],[36.,1889.],[39.,1890.16],[44.,1890.21],[48.,1890.26],
	[70.,1890.35],[76.,1890.39],[91.,1890.46],[95.,1890.49],
	[99.,1890.63],[102.,1890.70],[106.,1896.],[110.,1900.]]
# seconds, east, vertical span, south, aim height
const SHOTS:=[
	[0.,1530.,285.,-268.,14.],[2.,1490.,318.,-255.,14.],
	[4.5,848.,1110.,-67.,15.],[7.,224.,382.,166.,14.],
	[12.,216.,286.,208.,6.],[17.,270.,128.,199.,6.],
	[19.,171.,212.,199.,6.],[22.,113.,141.,208.,6.],
	[25.,104.,123.,203.,6.],[29.,180.,266.,178.,13.],
	[34.,204.,214.,207.,10.],[35.,237.,151.,207.,7.],
	[38.,280.,23.,221.,6.],[40.25,280.,5.2,221.28,5.56],
	[43.,280.,5.2,221.28,5.56],[46.,279.,39.,220.,6.],
	[49.,176.,296.,318.,5.],[52.,-265.,1750.,603.,15.],
	[55.,-4320.,10500.,-1690.,0.],[59.5,-22700.,34300.,-15100.,0.],
	[63.,-41100.,29400.,-25800.,0.],[67.,-53900.,15400.,-36400.,0.],
	[70.,-62400.,9640.,-36600.,0.],[73.,-65700.,3150.,-36400.,360.],
	[75.,-66000.,3480.,-36400.,360.],[78.,-57200.,15600.,-35400.,0.],
	[82.,-30900.,36600.,-19000.,0.],[85.,-5300.,10600.,-3000.,0.],
	[87.,-230.,1510.,552.,14.],[89.,197.,230.,249.,7.],
	[91.,288.,24.,220.5,6.],[93.,288.,5.2,220.69,5.56],
	[95.,288.,5.2,220.69,5.56],[97.,291.,11.,220.,5.6],
	[99.,299.,8.2,219.8,5.56],[102.,299.,8.2,219.8,5.56],
	[104.,284.,36.,215.,6.],[107.,216.,225.,193.,11.],
	[110.,177.,365.,130.,19.]]
# Timed waypoints in the same 1850 regional water field. Adjacent
# points ease the turn past Wieringen and through the Marsdiep.
const ROUTE:=[
	[48.,174.,305.],[49.,167.,494.],[50.,-60.,665.],[51.,-460.,785.],
	[52.,-1010.,980.],[53.,-1920.,1010.],[54.,-3570.,420.],
	[55.,-5010.,-1760.],[56.,-7480.,-4210.],[58.,-14800.,-9300.],
	[60.,-23500.,-15000.],[62.,-30400.,-22500.],[64.,-35900.,-31600.],
	[65.,-41000.,-34600.],[66.,-46800.,-35400.],[67.,-52400.,-36000.],
	[68.,-56100.,-36600.],[70.,-61400.,-36800.],[72.,-64900.,-36600.],
	[74.,-66800.,-36400.],[77.,-68900.,-36100.],[81.,-72000.,-35400.]]
const NAMES:=["Haring","Ansjovis","Bot","Schol"]
var lesson:=false
var berths:Array[MeshInstance3D]=[]
var slots:Array[Vector4]=[]
var underway:Array[MeshInstance3D]=[]
var lots:Array[MeshInstance3D]=[]
var quay:Array[MeshInstance3D]=[]
var flotilla:Array[MeshInstance3D]=[]

static func clock(t:float)->float:
	for i in range(1,TIMES.size()):
		var a:Array=TIMES[i-1]
		var b:Array=TIMES[i]
		if t<=b[1]:return lerpf(a[0],b[0],clampf(inverse_lerp(a[1],b[1],t),0.,1.))
	return 110.

# Hermite interpolation with derivatives in units per second. A zero
# derivative at a hold or reversal prevents overshoot at tight zooms.
static func _slope(a:float,b:float)->float:
	return 0. if a*b<=0. else 2.*a*b/(a+b)

static func interpolate(rows:Array,s:float,col:int,logarithmic:=false)->float:
	if s<=rows[0][0]:return rows[0][col]
	for i in range(1,rows.size()):
		if s>rows[i][0]:continue
		var a:Array=rows[maxi(0,i-2)]
		var b:Array=rows[i-1]
		var c:Array=rows[i]
		var d:Array=rows[mini(i+1,rows.size()-1)]
		var p:float=log(a[col]) if logarithmic else a[col]
		var q:float=log(b[col]) if logarithmic else b[col]
		var r:float=log(c[col]) if logarithmic else c[col]
		var v:float=log(d[col]) if logarithmic else d[col]
		var span:float=c[0]-b[0]
		var u:float=(s-b[0])/span
		var rate:float=(r-q)/span
		var m:=0. if i==1 else _slope((q-p)/(b[0]-a[0]),rate)*span
		var n:=0. if i==rows.size()-1 else _slope(rate,(v-r)/(d[0]-c[0]))*span
		var value:=lerpf(q,r,u*u*(3.-2.*u))+u*(1.-u)*((1.-u)*m-u*n)
		return exp(value) if logarithmic else value
	return rows[-1][col]

func framing(t:float)->Vector4:
	var s:=clock(t)
	return Vector4(interpolate(SHOTS,s,1),interpolate(SHOTS,s,2,true),interpolate(SHOTS,s,3),interpolate(SHOTS,s,4))

static func course(s:float)->Vector2:
	return Vector2(interpolate(ROUTE,s,1),interpolate(ROUTE,s,2))

func _add(form:ArrayMesh)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=form
	n.hide()
	add_child(n)
	return n

func _berth(mesh:ArrayMesh,x:float,z:float,born:float,length_m:float)->void:
	slots.append(Vector4(x,z,born,length_m))
	berths.append(_add(mesh))

func install()->void:
	name="UrkerVloot"
	hide()
	var old:=Schuit.fishing(1)
	var local:=Botter.build(false,true)
	var heavy:=Botter.build(true,true)
	# Leave the mouth, the two arms and the timber piers free. Old
	# schuiten are drawn at .32 of their mesh scale. Later hulls at 1.
	for i in 8:
		_berth(old,264.+i*11.,186.-i*1.7,[1844.,1847.,1851.,1849.,1842.,1840.,1838.,1835.][i],45.+4.*sin(i))
	for i in 4:_berth(old,209.+10.*i,194.-1.35*i,1844.+1.84*i,42.)
	for i in 9:
		_berth(heavy if i%4==2 else local,228.+i*16.,206.9-1.2*i,1857.+i*2.8,13.1+.68*sin(i))
	for i in 10:
		var x:float=[34.,43.,62.,73.,84.,91.,108.,118.,128.,138.][i]
		_berth(heavy if i%3==0 else local,x,185.+.088*(x-33.),1856.+[1.,3.4,4.3,2.8,5.1,.6,3.1,0.,1.35,.9][i],14.2+.6*cos(i))
	for i in 9:_berth(local,64.+i*9.2,210.,1866.+i*2.45,12.9+cos(i))
	for i in 4:_berth(heavy,4.+i*7.,177.8+1.3*i,1878.+i*3.12,13.)
	var sea:=Botter.build(true,false)
	var lake:=Botter.build(false,false)
	for i in 9:underway.append(_add(sea if i%3==0 else lake))
	for i in 3:flotilla.append(_add(sea))
	for i in 4:lots.append(_add(Crate.build(i)))
	var oak:=Stores.Stores.new()
	for p:Vector3 in [Vector3(-1.3,0.,-1.1),Vector3(1.4,0.,-.9),Vector3(0.,0.,1.2)]:
		oak.vat(p,1.13,2.65,false)
	for i in 2:quay.append(_add(oak.mesh()))
	for i in 2:quay.append(_add(People.person(2)))
	var timber:=Stores.Stores.new()
	for i in 43:
		var x:float=i-21.
		timber.block(Vector3(x,0.,0.),.497,4.11,-.13,.12,Color("b08555").lightened(.085+.075*sin(3.8*i)))
		for side:float in [-1.,1.]:
			timber.block(Vector3(x,0.,3.89*side),.04,.04,.12,.142,Color("645446"))
	quay.append(_add(timber.mesh()))

func _harbour(a,t:float,local:float)->void:
	var s:=clock(t)
	for i in slots.size():
		var q:=slots[i]
		var amount:=smoothstep(q.z,q.z+1.7,t)
		if i>=21 and i<31:amount*=smoothstep(1856.82,1856.98,t)
		var at_sea:=smoothstep(44.+i%4,52.+i%4,s)*(1.-smoothstep(86.+i%5,93.+i%5,s))
		if i>=12 and i<=20:amount*=1.-smoothstep(1901.,1902.,t)
		if i%3==1:amount*=1.-at_sea
		# A part of the fleet leaves in May 1940. Later requisitions
		# are represented by fewer occupied berths, not a head count.
		if i%3!=0:amount*=1.-smoothstep(1941.18+.038*i,1941.42+.038*i,t)
		if i%2==1:amount*=1.-smoothstep(0.,1.,inverse_lerp(1940.36,1940.363,t))*(1.-smoothstep(1940.39,1940.62,t))
		a._move(berths[i],Vector2(q.x,q.y),.35,local*q.w*amount,(PI*.5 if i<12 or (i>=21 and i<31) or i>=40 else -PI*.5)+.049*sin(i))
	for i in 9:
		# A separate reach for each sail. Time scrubbing is reversible.
		var u:float=(t-1856.)*.24+i*2.55+s*.13
		# Open-water tacks flank the old and extended breakwater.
		# Neither the western nor eastern lane traverses the harbour mouth.
		var lane:float=[-194.,-116.,-38.,40.,101.,377.,453.,529.,605.][i]
		var p:=Vector2(lane+42.*sin(u),513.+61.*(i%3)+16.*cos(u))
		var d:=atan2(-16.*sin(u),42.*cos(u))
		a._move(underway[i],p,.4,(18.+2.*sin(i))*smoothstep(1856.+2.8*i,1860.+2.8*i,t)*local*(1.-smoothstep(1935.7,1936.3,t)),-d)
	var trading:=smoothstep(1878.,1883.,t)*local*(1.-smoothstep(1901.,1902.,t))
	a._move(quay[4],Vector2(291.,220.14),5.15,trading,.078)
	for i in lots.size():
		var x:float=[280.,288.,296.,302.][i]
		var p:=Vector2(x,221.-.078*(x-280.))
		a._move(lots[i],p,5.27,trading*4.72,.078)
	for i in 2:
		a._move(quay[i],Vector2(272.+38.*i,221.62-2.96*i),5.27,trading,.1)
		a._move(quay[i+2],Vector2(273.+36.*i,218.8-2.8*i),5.27,trading*3.6,-1.35-.65*i)

func _crossing(b,s:float,local:float)->void:
	var wake:=Vector4.ZERO
	var a=b.amstel
	for i in flotilla.size():
		# One skipper continues west. Two circle back for anchovy.
		var back:=i!=0 and s>74.
		var travel:=s-.97*i if not back else 74.-.97*i-26.*pow((s-74.)/15.,1.22)
		var p:=course(travel)
		var d:=(course(travel+.02)-course(travel-.02)).angle()
		if i!=0:d+=PI*smoothstep(73.2,74.8,s)
		var size:=interpolate(SHOTS,travel,2,true)*.062
		size=clampf(size,17.,1220.)
		size=minf(size,lerpf(1220.,518.,smoothstep(63.,67.,travel)))
		size=lerpf(size,642.,smoothstep(69.,73.,travel))
		var fade:=smoothstep(48.,48.65,travel)*(1.-smoothstep(77.,80.,travel))
		var unit:=size*fade*local
		a._move(flotilla[i],p,.34,unit,-d)
		if unit>.01:
			if i==0:wake=Vector4(p.x,p.y,d,unit)
			if i==1 and s>75.:wake=Vector4(p.x,p.y,d,unit)
	b.surface.set_shader_parameter("fishing_wake",wake)

func refresh(b)->void:
	var t:float=b.year
	var nearby:float=b._near_town()
	visible=b.in_works and b.mode in ["urk","follow"] and t>=1800. and t<1950. and nearby>.001
	if visible:
		var amount:=nearby*(1.-smoothstep(1946.,1950.,t))
		_harbour(b.amstel,t,amount)
		_crossing(b,clock(t),amount)
	else:b.surface.set_shader_parameter("fishing_wake",Vector4.ZERO)

func captions(b)->void:
	b.tag_rects.clear()
	var hidden:bool=b.surface.get_shader_parameter("hide_habitation")
	var span:float=b.current.y
	var s:=clock(b.year)
	if span<34.:
		if not hidden:
			for i in lots.size():
				if lots[i].visible and absf(lots[i].position.x-b.current.x)<.73*span:b._tag(NAMES[i],lots[i].position+Vector3.UP,Vector2(0.,maxf(34.,b.size.y*1.95/span)),false,false,19)
		return
	if s<5.:
		b._tag("Reede",Vector3(1520.,0.,-190.),Vector2(0.,14.),false,false,17)
	if s>=52. and s<87.:
		if span>5500.:
			b._tag("Urk",Vector3.ZERO,Vector2(0.,-22.),true,false,17)
			b._tag("Texel",Vector3(-53100.,0.,-45400.),Vector2.ZERO,false,false,17)
			b._tag("Wieringen",Vector3(-41400.,0.,-27700.),Vector2.ZERO,false,false,16)
			b._tag("Marsdiep",Vector3(-55800.,0.,-37300.),Vector2(0.,-9.),false,false,17)
			b._tag("Zuiderzee",Vector3(-18400.,0.,-18600.),Vector2.ZERO,false,false,18)
		if s>66. and s<80.:
			b._tag("Noordzee",Vector3(-67000.,0.,-35000.),Vector2(0.,34.),false,false,19)
		return
	if span>186.:b._tag("Urk",Vector3(112.,62.,-26.),Vector2(0.,-29.),false,false,18)
	if b.year>=1819.9 and not hidden:
		b._tag("Oosthaven" if b.year>=1856. else "Haven",Vector3(303.,0.,179.),Vector2(0.,-47.),false,false,15)
		if b.year>=1856.:b._tag("Westhaven",Vector3(78.,0.,185.),Vector2(0.,-50.),false,false,15)

static func story(t:float)->Array:
	if t<1819.:return ["URK","Zeventig visschuiten","In 1800 beschrijft Goldberg de vloot van Urk met zestig grote en tien kleine schuiten. Urkers vissen dan al op de Noordzee. Aan de oostkant van het eiland liggen hun schepen voor anker."]
	if t<1832.:return ["URK","Een haven aan de zuidkant","Vanaf 1819 kunnen schuiten hier beschut liggen. Zoek de ingang tussen de dammen. Wat gebeurt er met die ingang als de haven wordt vergroot?"]
	if t<1856.:return ["URK","Steeds meer masten","In 1840 krijgt Urk een eigen scheepswerf. In 1854 telt de vloot 132 vaartuigen. Ook vissers van elders gebruiken de haven. Waar zou jij plaats maken voor nog meer schepen?"]
	if t<1882.:return ["URK","De Westhaven komt erbij","In 1856 krijgt Urk een tweede havenkom. Een jaar later beschrijft Allan 125 tot 130 visschuiten met samen meer dan 380 mensen aan boord."]
	if t<1889.:return ["URK","UK en een nummer","In 1882 krijgen 179 grote vissersschepen een UK-nummer. Eind 1886 staan er ruim 260 vaartuigen op de lijst. Ook kleine boten tellen nu mee."]
	if t<1890.:return ["NOORDZEE","De hele tijd op zee?","In 1889 vissen 146 Urker vaartuigen alleen op de Noordzee. Andere schippers wisselen van visgebied. Volg in 1890 een paar schippers die met de seizoenen meevaren."]
	if t<1890.26:return ["VOORJAAR","Haring in de Zuiderzee","De haring zwemt de Zuiderzee in om eitjes te leggen. Bijna de hele Urker vloot vist dan op haring. Op het eiland roken de mensen een deel van de vangst."]
	if t<1890.349:return ["ZUIDERZEE","Met de grote schuiten naar buiten","Na de haringvangst zetten veel schippers koers naar de Noordzee. Volg de zeilen langs Wieringen. Tussen Texel en de vaste wal ligt het Marsdiep."]
	if t<1890.413:return ["NOORDZEE","Blijven of terugvaren?","Op de Noordzee kun je bijvoorbeeld schol vangen. Maar in mei komt de ansjovis de Zuiderzee binnen. Zou jij daarvoor terugzeilen? Kijk welke schepen omkeren."]
	if t<1890.53:return ["MEI EN JUNI","Een goed jaar voor ansjovis","Sommige schippers komen terug. Ze slepen een net door het water voor dit kleine visje. In 1890 levert de ansjovisvangst bijzonder veel op."]
	if t<1892.:return ["ZOMER","Twee platvissen","Op de Zuiderzee vangen vissers in de zomer veel bot. Vergelijk de bot met de schol uit de Noordzee. Aan welke vis zie je de oranje vlekken?"]
	return ["URK","Eén vloot op twee zeeën","In 1896 opent de vissershaven van IJmuiden. Schippers kunnen hun Noordzeevis ook daar aan land brengen. Welke schepen zou je missen als je alleen de masten in de haven van Urk telde?"]
