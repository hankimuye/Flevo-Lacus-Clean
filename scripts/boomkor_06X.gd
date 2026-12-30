extends Node3D
## Anonymous 1970s Urk twin beam trawler. Bow +X, starboard +Z.
## The two submerged trawls are a blue-green cutaway on the chart.
## The water plane is Y=0, underwater depth is deliberately compressed.
## Sources and interpretation in design/Boomkor_06X.md.
const Harbour=preload("res://scripts/afslag_06V.gd")
const OUT:=15.65
const TOW:=Vector3(3.4,3.54,OUT)
const RING:=Vector3(-29.,.64,14.4)
const BAR_X:=-38.
const HALF_BEAM:=4.75
var cutter:MeshInstance3D
var warps:Array[MeshInstance3D]=[]
var trawls:Array[MeshInstance3D]=[]
var foam:Array[MeshInstance3D]=[]
var radar:MeshInstance3D

func _put(form:Mesh,title:String)->MeshInstance3D:
	var page:=MeshInstance3D.new()
	page.mesh=form
	page.name=title
	page.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(page)
	return page

func install()->void:
	if is_instance_valid(cutter):return
	var boat:=Working.new()
	boat.steel()
	# Retain the hull lines and bridge of the cutters at Urk. The
	# deployed spars, tackle and towing points are separate geometry.
	for i in boat.points.size():
		boat.points[i]*=Vector3(28.6/18.6,1.44,7.02/5.58)
	boat.wheelhouse()
	boat.add_working_deck()
	boat.fishing_rig()
	cutter=_put(boat.mesh(),"Boomkorkotter")
	var scanner:=Working.new()
	scanner.timber(Vector3.ZERO,Vector3(.32,.23,2.1),scanner.PAINT)
	radar=_put(scanner.mesh(),"Radarscanner")
	radar.reparent(cutter,false)
	radar.position=Vector3(-5.7,10.26,0.)
	var wire:=Working.new()
	wire.rod(Vector3.ZERO,Vector3.RIGHT,.095,Color("d9d4a7"),6)
	var wire_form:=wire.mesh()
	var net:=Working.new()
	net.beam_trawl()
	var net_form:=net.mesh()
	for i in 2:
		var s:=2.*i-1.
		trawls.append(_put(net_form,"Kor%d"%i))
		trawls[i].position=Vector3(BAR_X,0.,s*RING.z)
		warps.append(_put(wire_form,"Vislijn%d"%i))
	var wake:=Working.new()
	wake.bow_wave()
	_put(wake.mesh(),"Boeggolven")
	var spray:=Working.new()
	spray.swirl()
	var white_form:=spray.mesh()
	for i in 28:foam.append(_put(white_form,"Schroefwater%d"%i))
	move(0.)

func move(seconds:float)->void:
	var t:=seconds
	# Small rigid-body motion. Keep the beam shoes on the seabed and
	# attach the moving end of each warp to its own derrick block.
	cutter.position.y=.095*sin(t*1.48)+.062*sin(t*2.15+.68)
	cutter.rotation=Vector3(.031*sin(t*1.16)+.012*cos(t*1.87),0.,.018*sin(t*1.47+.92))
	radar.rotation.y=fposmod(2.15*t,TAU)
	for i in 2:
		var sign_z:=2.*i-1.
		var mirror:=Vector3(1.,1.,sign_z)
		var a:=cutter.transform*(TOW*mirror)
		var b:=RING*mirror
		var forward:=(b-a).normalized()
		var lateral:=forward.cross(Vector3.UP).normalized()
		warps[i].transform=Transform3D(Basis(b-a,lateral.cross(forward),lateral),a)
	# Absolute time also makes pausing and replay deterministic.
	for i in foam.size():
		var f:=fposmod((i+.4)/foam.size()+t*.108,1.)
		var side:=1. if i%2==0 else -1.
		var width:=(.7+.3*sin(7.*i)+f*1.82)
		var size:=(.76+.18*sin(12.*i))*smoothstep(0.,.08,f)*(1.-smoothstep(.59,1.,f))
		var curl:=foam[i]
		curl.visible=size>.009
		if not curl.visible:continue
		curl.position=Vector3(-12.4-f*33.,.24+.049*sin(i*1.4+t*2.2),side*width+.32*sin(t*1.35+i))
		curl.rotation.y=side*(.18+.28*sin(9.*f+i*.41))
		curl.scale=Vector3(1.04+f*.79,1.,.88+f*.93)*size

class Working:
	extends Harbour.Trawler
	const SEA_GREEN:=Color("1a7568")
	const LIGHT:=Color("efbf55")
	const SAFETY:=Color("ed5e30")
	const FOAM:=Color("d4f1ef")
	const WASH:=Color("65b9c9")
	const BRINE:=Color("4290a1")
	const TWINE:=Color("8acebd")
	const GROUND:=Color("214d61")
	const STAY:=Color("3c3a36")

	func add_working_deck()->void:
		# A raised foredeck, capstan and deck hatch ahead of the mast.
		timber(Vector3(8.7,2.29,0.),Vector3(3.6,.89,3.1),HULL)
		timber(Vector3(8.7,2.77,0.),Vector3(3.75,.12,3.18),PAINT)
		timber(Vector3(8.65,2.89,0.),Vector3(2.6,.15,2.26),SEA_GREEN)
		rod(Vector3(11.45,2.,0.),Vector3(11.45,3.43,0.),.37,IRON,9)
		rod(Vector3(11.45,3.35,0.),Vector3(11.45,3.55,0.),.49,SLATE,9)
		for s:float in [-1.,1.]:
			# Handrails above the after deck. A white-and-red life ring.
			for i in 5:
				var p:=Vector3(-10.22+1.14*i,3.62,s*2.29)
				rod(p,p+U*.89,.046,PAINT,5)
				if i<4:rod(p+U*.89,p+U*.89+E*1.14,.056,PAINT,5)
			var buoy:=Vector3(-8.14,2.42,s*2.44)
			for i in 16:
				var a:=TAU*i/16.
				var b:=TAU*(i+1)/16.
				rod(buoy+.51*(E*cos(a)+U*sin(a)),buoy+.51*(E*cos(b)+U*sin(b)),.124,PAINT if i%4==0 else SAFETY,6)
			# Paired winches, each with a line running to the block.
			var drum:=Vector3(.06,1.98,s*1.32)
			timber(drum-U*.53,Vector3(1.93,.44,1.9),SEA_GREEN)
			rod(drum-S*.74,drum+S*.74,.63,LINE,9)
			for j in 8:
				var p:=drum+S*(j-3.5)*.177
				rod(p-S*.057,p+S*.057,.666,SLATE,9)
			for end:float in [-1.,1.]:rod(drum+S*.71*end,drum+S*.83*end,.81,LIGHT,10)
			# Quarter bollards, engine-room skylight and a liferaft.
			rod(Vector3(-11.5,1.9,s*1.15),Vector3(-11.5,2.66,s*1.15),.19,IRON)
			timber(Vector3(-11.5,2.7,s*1.15),Vector3(.63,.12,.52),IRON)
			timber(Vector3(-9.57,3.97,s*.88),Vector3(1.06,.53,1.36),SLATE)
			for j in 3:timber(Vector3(-9.92+.35*j,4.27,s*.88),Vector3(.16,.11,1.11),GLASS)
			for k in 3:box(Vector3(1.93,1.24+.29*k,s*2.41),false)
		# A deckhand at the aft end of the working area.
		worker(Vector3(-3.17,1.23,2.76),.56,GOLD,SAFETY)
		timber(Vector3(-6.07,6.11,-1.16),Vector3(1.47,.34,.93),SLATE)
		rod(Vector3(-6.83,6.48,-1.16),Vector3(-5.31,6.48,-1.16),.37,PAINT,9)
		for x:float in [-6.46,-5.62]:rod(Vector3(x,6.48,-1.16),Vector3(x+.08,6.48,-1.16),.386,RUST,9)
		# Dutch tricolour on a short stern staff.
		var truck:=Vector3(-13.6,5.04,0.)
		rod(Vector3(-12.83,1.8,0.),truck,.059,PAINT)
		for i in 3:
			var a:=truck-U*(.08+i*.31)
			var b:=a-Vector3(.82,.09,.13)
			var c:=b-Vector3(.72,.04,-.24)
			var tint:Color=[RED,PAINT,Color("285497")][i]
			panel(a,b,b-U*.31,a-U*.31,S,tint)
			panel(b,c,c-U*.31,b-U*.31,S,tint)

	func fishing_rig()->void:
		var head:=Vector3(4.01,14.23,0.)
		var mast:=Vector3(4.45,1.28,0.)
		rod(mast,head,.316,GOLD,9)
		rod(head,head+U*1.38,.096,IRON)
		timber(head,Vector3(.64,.47,3.81),LIGHT)
		timber(head-U*2.2,Vector3(.51,.32,2.52),GOLD)
		for s:float in [-1.,1.]:
			var n:=s*S
			var pivot:=Vector3(4.35,3.83,s*.69)
			var tip:=TOW*Vector3(1.,1.,s)
			var top:=tip+U*.50
			var mount:=head+n*1.56
			var bend:=pivot.lerp(top,.56)
			rod(pivot-n*.62,pivot+n*.58,.54,IRON,8)
			tube([Vector4(pivot.x,pivot.y,pivot.z,.26),Vector4(bend.x,bend.y,bend.z,.37),Vector4(top.x,top.y,top.z,.235)],GOLD,9)
			rod(top-n*.66,top+n*.12,.301,SAFETY,8)
			rod(top,tip,.23,IRON)
			rod(tip-E*.14,tip+E*.14,.282,SLATE,8)
			rod(mount-U*.27,top,.079,STAY)
			rod(mount+U*.17,top+n*.11,.045,TRIM)
			rod(head,n*2.08+E*10.15+U*3.13,.052,IRON)
			rod(top,Vector3(10.47,3.35,s*1.83),.065,STAY)
			rod(top,Vector3(-2.22,2.37,s*3.19),.064,STAY)
			rod(Vector3(.18,2.59,s*1.3),tip,.078,METAL_WIRE)

	const METAL_WIRE:=Color("bbbdad")

	func beam_trawl()->void:
		# A transverse steel beam carried by two shoes. Two taut legs
		# of the bridle and the slightly longer centre leg meet the warp.
		var eye:=Vector3(RING.x-BAR_X,RING.y,0.)
		var middle:=U*1.07
		rod(middle-S*HALF_BEAM,middle+S*HALF_BEAM,.177,Color("afbdab"),8)
		rod(middle-S*1.47,middle+S*1.47,.221,Color("d1c9a0"),8)
		rod(eye-U*.14,eye+U*.14,.226,TWINE,7)
		var slack:=eye.lerp(middle,.56)-U*.39
		rod(eye,slack,.05,BRINE)
		rod(slack,middle,.05,BRINE)
		for s:float in [-1.,1.]:
			var n:=s*S
			var bottom:=n*HALF_BEAM+U*.34
			timber(bottom,Vector3(1.82,.31,.48),GROUND)
			rod(bottom-E*.66,bottom+U*.78,.153,BRINE)
			rod(bottom+E*.75,bottom+U*.78,.153,BRINE)
			rod(eye,bottom+E*.74,.092,TWINE)
		for i in 4:
			var last:=Vector3.ZERO
			for j in 17:
				var k:=j/8.-1.
				var q:=Vector3(.23-i*.23-(.77+i*.85)*(1.-k*k),.265+.025*i,k*HALF_BEAM)
				if j>0:rod(last,q,.068 if i==3 else .047,Color("98aa95") if i<3 else GROUND,4)
				last=q
		# A reticulated open mesh with reinforced outer selvedges and
		# a narrower cod end. Fewer, thicker strands at map scale.
		for i in 15:
			for j in 9:
				var a:=(j+.5*(i%2))/8.5
				var c:=_twine(i,a)
				for k in 2:
					var f:=a+(k-.5)/8.5
					if f>=-.001 and f<=1.001:rod(c,_twine(i+1,f),.051,TWINE,4)
			for side:float in [0.,1.]:
				var p:=_twine(i,side)
				var q:=_twine(i+1,side)
				rod(p,q,.103,Color("60a997"),5)
				rod(p-U*.37,q-U*.37,.082,GROUND,4)
			if i in [0,7,10,13]:rod(_twine(i,0.),_twine(i,1.),.089,BRINE,5)
		rod(_twine(15,0.),_twine(15,1.),.16,Color("aeac86"),6)
		# A muted solid cod end just below the diamond mesh.
		tube([Vector4(-18.9,.65,0.,.49),Vector4(-21.8,.72,0.,.66),Vector4(-23.73,.65,0.,.55),Vector4(-24.6,.54,0.,.22)],Color("2a6a72"),9)
		# Compress the underside of the diagram clear of the wave layer.
		for i in points.size():
			if points[i].y<.5:points[i].y=.17+.66*points[i].y

	func _twine(row:int,f:float)->Vector3:
		var u:=row/15.
		var width:=HALF_BEAM*pow(1.-u,1.59)+.67*smoothstep(.35,.76,u)
		var x:=-24.64*u-(1.-u)*(1.-pow(2.*f-1.,2.))*1.56
		return Vector3(x,1.03+.56*sin(u*PI)*sin(f*PI)-.45*u+smoothstep(.71,.81,u)*.61*sin(f*PI),width*(2.*f-1.))

	func bow_wave()->void:
		# Broken diverging crests and a pale V at the bow.
		for side:float in [-1.,1.]:
			for branch in 3:
				var n:=Vector3.ZERO
				var m:=Vector3.ZERO
				for i in 36:
					var f:=i/35.
					var x:=13.77-f*34.-branch*4.5
					var z:=side*(.38+10.4*pow(f,.77)+.32*sin(f*12.)+.56*branch)
					var p:=Vector3(x,.21+.04*branch,z)
					var w:=(.41+.34*sin(f*16.+branch))*(1.-f)
					if branch>0:w*=.34
					var q:=p+S*w*side
					if i>0 and (branch==0 or i%11<8):
						panel(n,m,q,p,U,FOAM if branch==0 and f<.38 else WASH)
					n=p
					m=q

	func swirl()->void:
		# Local streaks are tapered to keep the churn light at a distance.
		for j in 5:
			var c:=Vector3(.25*sin(j*2.1),j*.022,.54*cos(j*2.9))
			var d:=E*(1.55-.21*j)
			var w:=S*(.15-.018*j)
			panel(c+d,c+w,c-d,c-w,U,FOAM if j==0 else WASH if j<3 else BRINE)
