extends RefCounted
## Post-war fish trade. Drawing metres, +X along a hall or towards the
## bow/cab, +Z towards the loading apron. Footprints, colours and machinery
## illustrate successive scales of work, not surveyed buildings or a named
## vessel. Chronology and distinction between lake and sea auctions:
## https://www.urkeruitgaven.nl/canon/vangen-verwerken-en-verkopen/
## https://www.flevolanderfgoed.nl/home/kunst/noordoostpolder/urk/mozaieken-ijsselmeerafslag.html
const Base=preload("res://scripts/bakens_06O.gd")
const Early=preload("res://scripts/kotter_06U.gd")

static func truck()->ArrayMesh:
	var s:=Industry.new()
	s.lorry()
	return s.mesh()

static func fish_crates()->ArrayMesh:
	var s:=Industry.new()
	s.boxes()
	return s.mesh()

static func cutter()->ArrayMesh:
	var boat:=Trawler.new()
	boat.steel()
	# Keep the familiar sheer of the earlier hull. Use a larger bridge
	# and raised derricks, with the gear stowed for passage or mooring.
	for i in boat.points.size():
		boat.points[i]*=Vector3(26./18.6,1.34,7./5.58)
	boat.wheelhouse()
	boat.derricks()
	return boat.mesh()

class Industry:
	extends Base.Mason
	const WHITE:=Color("ebeadc")
	const GLASS:=Color("32556a")
	const BLUE:=Color("236397")
	const METAL:=Color("a2b3b6")
	const ROOF:=Color("718490")
	const ICE:=Color("c1e0e6")
	const COLD:=Color("216478")

	func quayside()->void:
		var c:=Vector3.ZERO
		block(c,19.7,5.7,0.,4.2,BRICK)
		block(c,19.76,5.76,0.,.44,FOOT)
		var top:=U*6.65
		var dx:=E*20.
		for side:float in [-1.,1.]:
			var n:=S*side
			var edge:=n*6.+U*4.15
			quad(top-dx,top+dx,edge+dx,edge-dx,U,SLATE)
			block(n*5.84,20.,.16,3.96,4.17,WHITE)
			var peak:=top+side*E*19.7
			face(peak,peak-U*2.45-S*5.7,peak-U*2.45+S*5.7,E*side,BRICK)
			panel(E*side*19.72+U*4.42,E*side,1.55,.75,GLASS)
			for i in 8:
				var p:=E*(i*4.86-17.01)+n*5.78
				var gate:=i==1 or i==4 or i==6
				panel(p+U*(.07 if gate else 1.13),n,1.81,2.91 if gate else 1.85,COLD if gate else GLASS)
				panel(p+n*.04+U*3.13,n,1.85,.43,ICE)
				panel(p+n*.04+U*(.07 if gate else 1.13),n,.06,2.91 if gate else 1.85,WHITE)
		block(U*6.29,16.,.92,0.,.51,GLASS)
		block(U*6.8,16.2,1.,0.,.2,METAL)

	func westwal()->void:
		var x:=70.
		var z:=34.
		var h:=9.
		var trim:=BLUE
		var c:=-S*1.75
		var front:=z-3.75
		block(c,x-.35,z-2.,0.,h,Color("cbd3d0"))
		block(c,x-.29,z-1.94,0.,1.,SLATE)
		block(c,x,z-1.75,h,h+.43,ROOF)
		block(S*front,x-.05,.24,h-.98,h+.03,trim)
		# Repeated roof lights and refrigeration plant remain legible overhead.
		var rows:=4
		var cols:=7
		for j in rows:
			for i in cols:
				var p:=c+E*(x*(2.*i+1.-cols)/cols)+S*((z-3.)*(2.*j+1.-rows)/rows)
				block(p,x*.65/cols,1.22,h+.4,h+.73,METAL)
				block(p,x*.61/cols,.96,h+.73,h+.83,ICE)
		for i in 5:
			var vent:=Vector3(-x+5.+6.*i,h+.43,-z+2.1)
			block(vent,2.35,1.4,0.,1.42,WHITE)
			for side:float in [-1.,1.]:
				var a:=vent+E*side*1.14+U*1.42
				tube([Vector4(a.x,a.y,a.z,.93),Vector4(a.x,a.y+.2,a.z,.93)],SLATE,8)
		# Continuous canopy, recessed doors and an office with corner glazing.
		block(S*(front+1.71),x-.45,1.95,4.34,4.63,WHITE)
		block(S*(front+3.61),x-.4,.14,4.18,4.65,trim)
		var count:=15
		for i in count:
			var p:=S*(front+.12)+E*x*(-.92+1.37*i/(count-1.))
			panel(p+U*.1,S,2.08,4.2,SHADE)
			panel(p+U*.55+S*.04,S,1.78,3.59,METAL)
			panel(p+U*2.8+S*.07,S,1.68,.56,GLASS)
			for side:float in [-1.,1.]:
				block(p+E*side*1.95,.12,.23,0.,4.26,trim)
		var office:=E*(x*.76)+S*(front-.36)
		block(office,.2*x,3.95,0.,h+1.44,WHITE)
		for i in 3:
			var p:=office+S*4.+U*(1.14+3.15*i)
			panel(p,S,x*.182,1.86,GLASS)
			for k in 7:
				panel(p+S*.04+E*x*(k-3)*.05,S,.095,1.87,WHITE)
		block(office,x*.21,4.11,h+1.44,h+1.82,trim)

	func lorry()->void:
		block(Vector3.ZERO,4.88,.91,.53,.97,SHADE)
		block(-E*1.27,3.67,1.26,1.,3.84,WHITE)
		block(-E*1.27,3.71,1.28,.96,1.15,METAL)
		block(E*3.88,1.04,1.2,.94,3.06,BLUE)
		block(E*3.88,1.1,1.23,3.05,3.18,WHITE)
		block(E*4.77,.23,1.23,.53,.88,METAL)
		panel(E*4.93+U*1.99,E,1.09,.96,GLASS)
		panel(E*4.94+U*1.02,E,.76,.62,SHADE)
		block(E*2.68,.29,.87,2.85,3.7,METAL)
		for j in 3:panel(E*2.99+U*(3.23+j*.16),E,.69,.07,SHADE)
		for side:float in [-1.,1.]:
			var n:=S*side
			panel(E*3.97+n*1.21+U*1.99,n,.78,.96,GLASS)
			panel(E*4.95+n*.94+U*1.01,E,.17,.25,LIMESTONE)
			panel(n*1.27-E*1.27+U*1.34,n,3.6,.34,BLUE)
			panel(-E*4.96+n*.61+U*1.22,-E,.56,2.51,METAL)
			panel(-E*4.98+n*.31+U*1.26,-E,.046,2.43,SLATE)
			for x:float in [-3.35,-2.15,3.67]:
				tube([Vector4(x,.52,side*.74,.52),Vector4(x,.52,side*1.24,.52)],SHADE,12)
				tube([Vector4(x,.52,side*1.24,.28),Vector4(x,.52,side*1.3,.28)],METAL,8)

	func boxes()->void:
		for i in 6:
			var c:=Vector3(i%3-1.,0.,-.48 if i<3 else .48)
			var h:=2+(i*5)%3
			for j in h:
				var p:=c+U*(j*.29)
				var colour:=Color("e8a93c") if i%2==0 else COLD
				block(p,.45,.43,0.,.25,colour)
				block(p,.48,.46,.25,.29,colour.lightened(.23))
			block(c,.39,.37,h*.29,h*.29+.022,ICE)
			for k in 3:
				var a:=c+U*(h*.29+.046)+S*(k-1)*.21
				tube([Vector4(a.x-.31,a.y,a.z,.025),Vector4(a.x+.14,a.y,a.z,.091),
					Vector4(a.x+.32,a.y,a.z,.048)],SLATE,5)

class Trawler:
	extends Early.Cutter

	func wheelhouse()->void:
		timber(Vector3(-6.22,2.34,0.),Vector3(8.35,2.46,4.52),PAINT)
		timber(Vector3(-6.22,3.55,0.),Vector3(8.51,.25,4.78),HULL)
		timber(Vector3(-5.,4.68,0.),Vector3(4.15,2.15,4.19),PAINT)
		timber(Vector3(-5.,5.87,0.),Vector3(4.57,.26,4.76),HULL)
		for side:float in [-1.,1.]:
			for j in 4:
				var d:=(j-1.5)*.98
				timber(Vector3(-5.+d,5.08,side*2.095),Vector3(.82,1.05,.08),GLASS)
				timber(Vector3(-5.+side*2.076,5.08,d),Vector3(.08,1.05,.82),GLASS)
				timber(Vector3(-8.88+1.75*j,2.68,side*2.26),Vector3(.78,.66,.08),GLASS)
			var lamp:=Vector3(-3.42,6.13,side*2.08)
			timber(lamp,Vector3(.48,.29,.37),RED if side<0. else Color("4dbc86"))
			var stack:=Vector3(-8.28,3.68,1.48*side)
			rod(stack,stack+U*2.32,.38,IRON,8)
			rod(stack+U*1.15,stack+U*1.9,.41,GOLD,8)
		var mast:=Vector3(-5.7,6.,0.)
		rod(mast,mast+U*4.14,.106,PAINT)
		timber(mast+U*1.39,Vector3(.42,.26,2.32),PAINT)
		timber(mast+U*2.47,Vector3(.24,.16,1.75),IRON)

	func derricks()->void:
		var head:=Vector3(3.65,13.68,0.)
		rod(Vector3(4.14,1.21,0.),head,.27,GOLD,8)
		timber(head,Vector3(.46,.34,2.96),GOLD)
		timber(Vector3(7.64,1.68,0.),Vector3(3.83,.74,3.28),SLATE)
		timber(Vector3(7.64,2.07,0.),Vector3(3.92,.2,3.4),PAINT)
		for side:float in [-1.,1.]:
			var pivot:=Vector3(4.03,2.98,side*.52)
			var tip:=Vector3(2.62,12.21,side*4.18)
			rod(pivot,pivot-S*side*.57,.39,IRON,6)
			rod(pivot,tip,.226,GOLD,7)
			rod(tip,tip-U*.78,.26,IRON)
			rod(head+S*1.31*side,tip,.061,IRON)
			rod(head,Vector3(11.,3.,side*1.09),.049,IRON)
			rod(tip,Vector3(-1.35,2.07,side*2.82),.05,IRON)
			rod(tip,Vector3(8.75,2.62,side*2.51),.05,IRON)
			var drum:=Vector3(.47,1.89,side*1.37)
			rod(drum-S*.72,drum+S*.72,.7,SLATE,9)
			for cap:float in [-1.,1.]:
				rod(drum+S*.69*cap,drum+S*.82*cap,.81,IRON,9)
