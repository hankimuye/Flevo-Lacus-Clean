extends RefCounted
## Original symbols. No modern port and starboard colours. The cargo
## stands for goods on shore, not a reconstruction of the wreck site.
const Base=preload("res://scripts/bakens_06O.gd")
class Stores:
	extends Base.Mason
	func vat(p:Vector3,r:float,h:float,buoy:bool)->void:
		var wood:=Color("c57839") if not buoy else Color("926034")
		var profile:Array[Vector4]=[]
		for ring:Vector2 in [Vector2(0.,.8),Vector2(.35,.99),Vector2(.66,1.),Vector2(1.,.79)]:
			profile.append(Vector4(p.x,p.y+h*ring.x,p.z,r*ring.y))
		tube(profile,wood,10)
		for a:float in [.13,.44,.78,.905]:
			var b:=r*(.91+.15*sin(a*PI))
			tube([Vector4(p.x,p.y+h*a,p.z,b),Vector4(p.x,p.y+h*(a+.06),p.z,b)],SHADE,10)
		if buoy:
			pole(p,p+U*h*1.9,r*.134,BEAM)
			tube([Vector4(0.,h*1.68+p.y,0.,r*.34),Vector4(0.,h*1.9+p.y,0.,r*.24)],LIMESTONE,9)

	func oranges(p:Vector3)->void:
		block(p,2.6,1.9,-.5,.29,BEAM)
		for side:float in [-1.,1.]:
			block(p+S*1.8*side,2.6,.12,0.,1.76,WOOD)
			block(p+E*2.5*side,.12,1.9,0.,1.76,REED)
			for x:float in [-2.,2.]:block(p+S*1.97*side+E*x,.18,.13,-.14,1.9,REED)
		for i in 12:
			var x:float=p.x+(i%4-1.5)*1.13
			var z:float=p.z+(floorf(i*.25)-1.)*1.08
			var y:=1.55+.17*sin(i)
			tube([Vector4(x,y-.53,z,.19),Vector4(x,y,z,.6),Vector4(x,y+.5,z,.27)],Color("ff9c18") if i%3 else Color("ed6512"),7)

static func cargo()->ArrayMesh:
	var s:=Stores.new()
	s.vat(Vector3(-4.,-.5,-3.),1.7,4.6,false)
	s.vat(Vector3(0.,-.5,-4.),1.8,4.9,false)
	s.oranges(Vector3(2.3,0.,.4))
	s.oranges(Vector3(-3.4,0.,1.8))
	return s.mesh()

static func ton()->ArrayMesh:
	var s:=Stores.new()
	s.vat(Vector3.DOWN*.31,.39,1.,true)
	return s.mesh()

static func coal()->ArrayMesh:
	var s:=Stores.new()
	# Open store with a low stock of coal and visible upright braces.
	s.block(Vector3.ZERO,7.,4.,-2.,1.,s.FOOT)
	for side:float in [-1.,1.]:
		s.block(s.E*side*6.5,.43,4.,0.,6.,s.WOOD)
		for x:float in [-6.5,0.,6.5]:s.block(s.E*x+s.S*side*3.7,.38,.4,0.,6.2,s.BEAM)
	s.block(-s.S*3.7,6.6,.4,0.,6.,s.WOOD)
	s.gable(Vector3.ZERO,7.,4.1,6.,9.2,s.WOOD,s.SLATE,1.)
	for i in 36:
		var p:=Vector3(2.1*(i%6-2.5),1.,1.35*(floorf(i/6.)-1.6))
		s.block(p,.98,.86,0.,1.04+.65*cos(i*2.7)+.99*(1.-absf(p.x)/6.),Color("343643") if i%3 else Color("252731"))
	return s.mesh()
