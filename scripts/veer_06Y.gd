extends Node3D
## Passenger traffic in the chart's drawing metres. Bow +X, deck above Y=0.
## The curves illustrate separate calls, not a reconstruction of a logbook.
## Sources and interpretation in design/Veer_06Y.md.
const Tools=preload("res://scripts/vissers_06P.gd")
const FIRST:=1890.+90./365.
const LAST:=1948.+146./366.
# Arrival, closest pass along the dam, departure. Keep the two early
# demonstrations clear of the 1902 change in the western breakwater.
const CALLS:=[
	[1875.46,1875.55,1875.81,0],[FIRST,1890.78,1892.,1],
	[1892.,1896.,1901.,1],[1901.,1907.,1917.,1],
	[1924.,1924.76,1927.,2],[1927.,1931.,1934.,2],
	[1934.,1937.,1940.3,2],[1946.,1948.68,1952.,2],
	[1952.,1955.,1960.,2]]
const NAMES:=["De Vrijheid","Minister Havelaar","Insula"]
var boat:=MeshInstance3D.new()
var service:=""
var kampen:=false
var forms:Array[ArrayMesh]=[]

class Packet:
	extends Tools.Vessel
	const WHITE:=Color("fff1d2")
	const NAVY:=Color("1d3043")
	const DARK:=Color("1e2329")
	const BRASS:=Color("dcab53")
	const DECK:=Color("bd8350")
	const GLASS:=Color("305970")
	const U:=Vector3.UP
	const X:=Vector3.RIGHT
	const Z:=Vector3.BACK

	func steam_hull()->void:
		# Deck line, rubbing strake, dark lower hull and upswept stem.
		var stations:=[Vector3(-16.,.2,2.),Vector3(-15.3,1.52,1.89),
			Vector3(-13.,2.34,1.74),Vector3(-9.,2.55,1.71),
			Vector3(6.,2.55,1.71),Vector3(10.,2.36,1.84),
			Vector3(13.,1.62,2.1),Vector3(16.,.055,2.43)]
		var paint:=[DARK,NAVY,WHITE,NAVY,BRASS,DECK]
		for side:float in [-1.,1.]:
			var last:=PackedVector3Array()
			for q:Vector3 in stations:
				var p:=X*q.x
				var w:=Z*q.y*side
				var y:=U*q.z
				var row:=PackedVector3Array([p*.95-U*.59,p*.96+w*.82-U*.41,
					p+w+U*.74,p+w+U*.87,p+w+y-U*.1,p+w+y,p+y])
				if not last.is_empty():
					for i in paint.size():
						panel(last[i],last[i+1],row[i+1],row[i],U if i==5 else side*Z,paint[i])
				if absf(q.x)==16.:
					for i in range(1,5):
						panel(row[i],row[i+1],row[i+1]*Vector3(1.,1.,0.),row[i]*Vector3(1.,1.,0.),X*signf(q.x),paint[i])
				last=row
			for i in 12:
				var p:=Vector3(i*1.35-8.9,1.25,2.56*side)
				rod(p,p+Z*.05*side,.106,BRASS,8)
			for i in 13:
				var p:=Vector3(-10.+1.6*i,1.74,2.29*side)
				rod(p,p+U*.73,.04,WHITE)
			for i in 2:
				var p:=Vector3(0.,2.13+i*.34,2.29*side)
				rod(p-X*10.,p+X*9.2,.045,WHITE)
		var mast:=Vector3(-14.3,1.85,0.)
		rod(mast,mast-X*.62+U*4.44,.062,OAK)
		for j in 3:
			var p:=mast-X*.62+U*(4.4-j*.33)
			var q:=p-X*1.59-U*.17+Z*.31
			panel(p,q,q-U*.33,p-U*.33,Z,[RED,WHITE,BLUE][j])

	func house(p:Vector3,w:float,d:float,h:float,boards:Color,roof:Color)->void:
		timber(p+U*h*.5,Vector3(w,h,d),boards)
		timber(p+U*h,Vector3(w+.24,.15,d+.21),roof)
		for side:float in [-1.,1.]:
			var count:=maxi(2,roundi(w/.86))
			for j in count:
				var q:=p+Vector3((j+.5-count*.5)*w/count,h*.6,side*(d+.05)*.5)
				timber(q,Vector3(w/count*.78,h*.61,.08),NAVY)
				timber(q+Z*.035*side,Vector3(w/count*.63,h*.5,.05),GLASS)
			for j in 3:
				var q:=p+Vector3(side*w*.5,h*.6,d*(j-1)/3.)
				timber(q,Vector3(.09,h*.55,d*.244),GLASS)

	func fit_out(modern:bool,longer:bool)->void:
		var wheel:=.24 if longer else -6.38
		var stack:= -2.91 if longer else -3.64
		var mast:=1.52 if modern else 6.42
		house(Vector3(-10.,1.74,0.),6.,3.84,1.83,WHITE,Color("d4b68a"))
		house(Vector3((wheel-7.)*.5,1.72,0.),7.+wheel+1.6,3.8,1.85,OAK if not modern else WHITE,WHITE)
		house(Vector3(wheel,3.63,0.),2.24,2.83,1.68,Color("91512e"),WHITE)
		for side:float in [-1.,1.]:
			for x:float in [-12.85,-10.,-7.15]:
				var p:=Vector3(x,3.57,side*1.71)
				rod(p,p+U*1.57,.06,WHITE)
			rod(Vector3(-13.,4.23,1.72*side),Vector3(-7.,4.23,1.72*side),.042,WHITE)
			# Passengers and trunk on the promenade deck.
			for i in 3:
				var start:=points.size()
				sailor(Vector3.ZERO,side*.85-.4*i,[BLUE,RED,GREEN][i],WHITE)
				for k in range(start,points.size()):
					points[k]=points[k]*1.3+Vector3(-11.72+i*1.55,3.67,1.05*side)
		timber(Vector3(-10.,5.16,0.),Vector3(6.32,.11,3.87),WHITE)
		timber(Vector3(4.,2.02,.0),Vector3(2.62,.66,2.26),OAK)
		for i in 5:timber(Vector3(3.+i*.5,2.39,0.),Vector3(.45,.095,2.32),DECK)
		for i in 3:
			var p:=Vector3(8.+.8*i,1.79,-.56+i%2*1.2)
			timber(p+U*.37,Vector3(.72,.74,.91),OAK)
			timber(p+U*.4,Vector3(.09,.8,.94),BRASS)
		var base:=Vector3(mast,1.82,0.)
		var top:=base+U*(8.4 if modern else 10.36)
		rod(base,top,.095,PLANK,8)
		rod(top,Vector3(15.7,2.42,0.),.03,DARK)
		if modern:
			var second:=Vector3(-10.,9.85,0.)
			rod(second,second-U*4.7,.087,PLANK)
			rod(second,top,.025,NAVY)
		else:
			var a:=Vector3(stack,1.72,0.)
			var b:=a+Vector3(-.25,6.17,0.)
			rod(a,b,.544,DARK,12)
			rod(b-U*1.38,b-U*.9,.571,Color("bd553b"),12)
			rod(b,b+U*.19,.616,DARK,12)
			rod(b+U*.19,b+U*.2,.45,Color("0b1216"),12)
			var boom:=base+U*1.37
			var tip:=boom-X*2.7+U*6.92
			rod(boom,tip,.11,PLANK)
			rod(tip,top-U*.53,.037,DARK)
			rod(tip,Vector3(3.42,2.68,.0),.035,DARK)
			rod(Vector3(3.42,2.65,.0),Vector3(3.42,2.88,.0),.125,OAK)
			for side:float in [-1.,1.]:
				rod(b-U*1.9,Vector3(stack+2.,1.78,side*2.22),.031,DARK)

	func build(kind:int)->ArrayMesh:
		steam_hull()
		fit_out(kind==4,kind>=3)
		var size:=Vector3(1.077,1.,1.13) if kind>=2 else Vector3.ONE*(.88 if kind==0 else 1.)
		for i in points.size():points[i]*=size
		return mesh()

func install(_b)->void:
	name="DeUrkerBoot"
	boat.name="Veerboot"
	boat.layers=1<<18
	boat.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(boat)
	clear()

func clear()->void:
	hide()
	boat.hide()
	kampen=false
	service=""

static func _call(t:float)->Array:
	for trip in CALLS:
		if t>=trip[0] and t<trip[2]:return trip
	return []

static func _track(phase:float,old:bool)->Vector2:
	# Two cubic arcs outside the west breakwater. A tangential arrival
	# keeps the bow pointed along shore even when the clock is paused.
	var p:=Vector2(98.,258.) if old else Vector2(39.,310.)
	var ahead:=Vector2.RIGHT*(20. if old else 48.)
	if phase<0.:
		return Vector2(-161.,401.).bezier_interpolate(Vector2(-85.,285.),p-ahead,p,1.+phase)
	return p.bezier_interpolate(p+ahead,Vector2(57.,419.),Vector2(-186.,435.),phase)

static func _phase(t:float,trip:Array)->float:
	if t<trip[1]:return smoothstep(trip[0],trip[1],t)-1.
	return smoothstep(trip[1],trip[2],t)

static func position_at(t:float)->Vector2:
	var trip:=_call(t)
	return Vector2.ZERO if trip.is_empty() else _track(_phase(t,trip),trip[1]<1902.)

func refresh(b)->void:
	var t:float=b.year
	var trip:=_call(t)
	if not b.in_works or b.mode not in ["urk","follow"] or trip.is_empty():
		clear()
		return
	var phase:=_phase(t,trip)
	var amount:float=b._near_town()*(1.-smoothstep(.88,1.,absf(phase)))
	if amount<.01:
		clear()
		return
	if forms.is_empty():
		for i in 5:forms.append(Packet.new().build(i))
	var id:int=trip[3]
	var form:=id
	if id==2 and t>=1930.:form=4 if t>=1953. else 3
	kampen=t<LAST
	service="Burgemeester Keijzer" if t>=1953. and t<1958. else NAMES[id]
	if boat.mesh!=forms[form]:boat.mesh=forms[form]
	var early:bool=trip[1]<1902.
	var angle:=(_track(phase+.0005,early)-_track(phase-.0005,early)).angle()
	b.amstel._move(boat,_track(phase,early),.36,amount,-angle)
	show()

func story(t:float)->Array:
	if t<1890.:return ["WESTHAVEN","Een boot op vaste tijden","In de zomer van 1875 vaart De Vrijheid tussen Enkhuizen, Urk en Kampen. De haven is te ondiep. Al na enkele maanden stopt de dienst."]
	if t<1903.:return ["WESTHAVEN","De Minister Havelaar","Vanaf 1 april 1890 vaart de stoomboot van Kampen via Urk naar Enkhuizen en terug. Bij laag water is de haven soms te ondiep. Dan stappen de reizigers uit op de dam."]
	if t<1924.:return ["URK","Post over water","Sinds 1892 brengt de stoomboot ook de post. Als de boot door vorst niet kan varen, trekken mannen een ijsvlet over het ijs. Dat is een schuit die ook als slee dient."]
	if t<LAST:return ["URK","Met de Insula naar de wal","In 1924 komt de Insula in de vaart. De boot brengt reizigers naar Kampen en Enkhuizen. Aan boord is zelfs plaats voor een zieke die liggend mee moet."]
	return ["URK","Van de boot in de bus","Op 26 mei 1948 vaart de boot voor het laatst naar Kampen. Over de weg kun je nu met de bus via Emmeloord naar Kampen. De boot naar Enkhuizen blijft varen."]
