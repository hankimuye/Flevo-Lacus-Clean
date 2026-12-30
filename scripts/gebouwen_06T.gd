extends RefCounted
## Two sites. North fronts face local -Z. Units in metres. The town hall
## and wings use the broad roof masses in vertices_base.f32 (yaw -.119).
## School references supplied by the project owner: 048 (older school),
## 023 (roofs and courtyard) and 043 (entrance of the rebuilt school).
## Proportions, window spacing, rear elevations and colours are illustrative.
## https://monumentenregister.cultureelerfgoed.nl/monumenten/515903
## https://www.urkeruitgaven.nl/canon/onderwijs-op-urk/
## https://www.flevolandsgeheugen.nl/page/2871/de-wilhelminaschool-en-de-rehobothschool-op-urk
const Base=preload("res://scripts/bakens_06O.gd")

# School near the lighthouse. The rebuild gains a storey on the same site.
static func school(later:=false)->ArrayMesh:
	var s:=Builder.new()
	s.lighthouse_school(later)
	return s.mesh()

# At the other site the wings remain when the classrooms give way
# to the council building. All three parts share a single origin.
static func wings()->ArrayMesh:
	var s:=Builder.new()
	s.houses()
	return s.mesh()

static func former()->ArrayMesh:
	var s:=Builder.new()
	s.classrooms()
	return s.mesh()

static func raad(include_wings:=true)->ArrayMesh:
	var s:=Builder.new()
	if include_wings:s.houses()
	s.council()
	return s.mesh()

class Builder:
	extends Base.Mason
	const MASONRY:=Color("a55437")
	const TRIM:=Color("f6deb3")
	const GLASS:=Color("354858")
	const GREEN:=Color("234940")
	const GOLD:=Color("f7b443")

	func walls(c:Vector3,w:float,d:float,h:float,brick:Color)->void:
		block(c,w+.05,d+.05,-4.,.67,FOOT)
		block(c,w,d,.67,h,brick)
		block(c,w+.15,d+.15,h,h+.17,TRIM)

	func hip(c:Vector3,w:float,d:float,h:float,y:float,roof:Color)->void:
		var dx:=E*(w+.32)
		var dz:=S*(d+.32)
		var ridge:=E*maxf(w-d*.72,.4)
		var base:=c+U*(h+.17)
		var apex:=c+U*y
		for side:float in [-1.,1.]:
			var e:=base+dz*side
			quad(e-dx,e+dx,apex+ridge,apex-ridge,U,roof)
			var v:=base+dx*side
			face(v-dz,v+dz,apex+ridge*side,U,roof.lightened(.07))
		pole(apex-ridge,apex+ridge,.115,roof.lightened(.16))

	func light(p:Vector3,n:Vector3,w:=.66,h:=2.32,trim:=TRIM)->void:
		panel(p+n*.04-U*.12,n,w+.12,h+.24,trim)
		panel(p+n*.07,n,w,h,GLASS)
		panel(p+n*.10+U*h*.65,n,w,.095,trim)
		panel(p+n*.10,n,.05,h,trim)

	func entrance(p:Vector3,n:Vector3,w:float)->void:
		var d:=n.cross(U)
		for i in 9:
			var a:=PI*i/9.
			var b:=PI*(i+1)/9.
			var l:=d*cos(a)+U*sin(a)
			var r:=d*cos(b)+U*sin(b)
			var c:=p+n*.10+U*2.38
			face(c,c+l*w,c+r*w,n,SHADE)
			quad(c+l*w,c+r*w,c+r*(w+.2),c+l*(w+.2),n,TRIM)
		panel(p+n*.09,n,w+.2,2.38,TRIM)
		panel(p+n*.11,n,w,2.38,SHADE)
		for side:float in [-1.,1.]:
			panel(p+n*.13+d*w*.46*side,n,.43*w,2.28,OAK)

	# The two schools retain the same anchor, approach and outer bounds.
	# The low side classrooms frame an open court in front of the hall.
	const PLASTER:=Color("fff9e9")
	const BASE_BRICK:=Color("63483c")
	const GREY_TILE:=Color("45505b")
	const GLASS_BLUE:=Color("567185")

	func lighthouse_school(later:bool)->void:
		if later:rebuilt_school()
		else:old_school()

	# A projecting end wing with its ridge running towards the viewer.
	# Hipped on the rebuilt school, a pair of plain gables on the old one.
	func wing_roof(c:Vector3,w:float,d:float,h:float,top:float,roof:Color,wall:Color,hipped:bool)->void:
		var ridge:=d-w*.88 if hipped else d+.29
		var r:=c+U*top
		var e:=c+U*h
		var dx:=E*(w+.29)
		var dz:=S*(d+.29)
		for side:float in [-1.,1.]:
			var g:=e+dx*side
			quad(g-dz,g+dz,r+S*ridge,r-S*ridge,U,roof)
			if hipped:
				face(e+dz*side-dx,e+dz*side+dx,r+S*ridge*side,U,roof.lightened(.05))
			else:
				var end:=e+S*(d*side)
				face(end-E*w,end+E*w,end+U*(top-h),S*side,wall)
				for sign_x:float in [-1.,1.]:
					pole(e+dz*side+dx*sign_x,r+dz*side,.11,TRIM)
		pole(r-S*ridge,r+S*ridge,.115,roof.lightened(.13))

	func old_school()->void:
		var roof:=Color("674f47")
		var wall:=Color("bd7954")
		var c:=S*2.25
		walls(c,18.,6.44,4.63,wall)
		# Long central roof and the repeating chimney stacks in photo 048.
		for side:float in [-1.,1.]:
			var base:=c+S*6.73*side+U*4.8
			var r:=c+U*8.42
			quad(base-E*21.28,base+E*21.28,r+E*21.28,r-E*21.28,U,roof)
			for j in 13:
				var p:=c+S*6.44*side+E*(j-6)*2.07
				if j==6 and side<0.:entrance(p,-S,1.05)
				else:light(p+U*1.08,S*side,.78,2.83)
			for i in 4:
				var stack:=c+E*side*(2.13+i*4.26)
				block(stack,.34,.43,7.8,9.72,MASONRY)
				block(stack,.45,.54,9.72,10.,BASE_BRICK)
			var wing:=E*side*22.01-S*.44
			walls(wing,4.99,9.29,5.9,wall)
			wing_roof(wing,4.99,9.29,6.07,9.32,roof,wall,false)
			for n:Vector3 in [S,-S]:
				var end:=wing+n*9.29
				var centre:=end+n*.05+U*6.76
				for j in 12:
					var a:=E*cos(TAU*j/12.)+U*sin(TAU*j/12.)
					var b:=E*cos(TAU*(j+1)/12.)+U*sin(TAU*(j+1)/12.)
					face(centre,centre+a*.59,centre+b*.59,n,SHADE)
					quad(centre+a*.59,centre+b*.59,centre+b*.74,centre+a*.74,n,TRIM)
				panel(end+n*.03+U*4.32,n,2.14,.34,FOOT)
				for x:float in [-1.,1.]:
					var pilaster:=end+E*4.62*x
					block(pilaster,.23,.18,.67,6.45,MASONRY)
					block(pilaster,.29,.24,6.45,6.71,TRIM)
			for i in 7:
				light(wing+E*side*4.99+S*(i-3)*2.37+U*1.25,E*side,.86,3.15)
			var bay:=E*side*15.22-S*5.3
			walls(bay,1.83,3.54,4.12,MASONRY)
			wing_roof(bay,1.83,3.54,4.29,5.94,roof,MASONRY,false)
			entrance(bay-S*3.54,-S,.79)

	func plastered(c:Vector3,w:float,d:float,h:float)->void:
		block(c,w+.04,d+.04,-4.,.72,BASE_BRICK)
		block(c,w,d,.72,h,PLASTER)
		block(c,w+.19,d+.19,h,h+.17,BEAM)

	func rebuilt_school()->void:
		# Two-storey classrooms behind the entrance. Photo 023 shows
		# grey tiled hips, single-storey returns and a small roof lantern.
		var c:=S*3.18
		plastered(c,18.74,5.72,8.93)
		hip(c,18.74,5.72,8.93,13.05,GREY_TILE)
		for i in 16:
			var x:=(i-7.5)*2.17
			for dir:float in [-1.,1.]:
				var p:=c+S*dir*5.72+E*(x+(.49*signf(x) if dir<0. else 0.))
				if dir<0. and absf(x)<5.:continue
				light(p+U*(1.09 if dir<0. else 1.25),S*dir,.68,1.43 if dir<0. else 2.59,PLASTER)
				light(p+U*6.12,S*dir,.75,1.91,PLASTER)
		for side:float in [-1.,1.]:
			var wing:=E*22.54*side-S*.68
			plastered(wing,4.46,9.05,4.34)
			wing_roof(wing,4.46,9.05,4.51,7.74,GREY_TILE,PLASTER,true)
			for n:Vector3 in [S,-S]:
				for j in 4:
					light(wing+n*9.05+E*(j-1.5)*1.98+U*1.18,n,.78,2.5,PLASTER)
			for i in 7:
				light(wing+E*side*4.46+S*(i-3)*2.4+U*1.18,E*side,.9,2.5,PLASTER)
			for i in 3:
				light(wing-E*side*4.46-S*(2.85+i*2.33)+U*1.18,-E*side,.8,2.5,PLASTER)
				light(c+E*side*18.74+S*(i-1)*2.7+U*6.68,E*side,.92,1.62,PLASTER)
		var front:=-S*10.55
		var stair:=front+S*6.44
		plastered(stair,4.83,6.44,9.77)
		wing_roof(stair,4.83,6.44,9.94,12.94,GREY_TILE,PLASTER,true)
		var lantern:=stair+S*1.18
		block(lantern,.64,.64,12.36,13.64,BEAM)
		block(lantern,.58,.58,13.64,14.47,PLASTER)
		for n:Vector3 in [E,-E,S,-S]:
			var d:=n.cross(U)
			var edge:=lantern+n*.94+U*14.47
			face(edge-d*.94,edge+d*.94,lantern+U*15.36,U,GREY_TILE)
			panel(lantern+n*.61+U*13.75,n,.35,.55,SHADE)
		pole(lantern+U*15.28,lantern+U*15.97,.094,BEAM)
		school_portal(front)

	# Photo 043: double doors under a brick arch, five vertical lights
	# and a V-shaped support under each sill.
	func school_portal(front:Vector3)->void:
		for i in 3:
			block(front-S*(.59-.17*i),1.78,.59-.17*i,-.2,.13*(i+1),FOOT.lightened(.34))
		for side:float in [-1.,1.]:
			var cheek:=front+E*1.91*side-S*.62
			block(cheek,.21,.64,-.2,1.02,BASE_BRICK)
			block(cheek,.26,.69,1.02,1.12,LIMESTONE)
			panel(front+E*side*1.45-S*.08,-S,.22,2.67,BASE_BRICK)
			panel(front+E*side*.62-S*.12+U*.39,-S,.62,2.32,OAK)
			panel(front+E*side*.07-S*.15+U*.39,-S,.055,2.32,FOOT)
		var centre:=front-S*.13+U*2.67
		for j in 14:
			var a:=E*cos(PI*j/14.)+U*sin(PI*j/14.)
			var b:=E*cos(PI*(j+1)/14.)+U*sin(PI*(j+1)/14.)
			face(centre,centre+a*1.23,centre+b*1.23,-S,SHADE)
			quad(centre+a*1.23,centre+b*1.23,centre+b*1.67,centre+a*1.67,-S,BASE_BRICK)
		panel(centre-S*.05,-S,.067,1.24,FOOT)
		for i in 5:
			var p:=front+E*(i-2)*1.67+U*5.43
			panel(p-S*.05,-S,.48,3.22,BASE_BRICK)
			panel(p-S*.08+U*.09,-S,.37,3.03,GLASS_BLUE)
			panel(p-S*.12+U*.12,-S,.033,2.98,TRIM)
			for j in 3:panel(p-S*.12+U*(.78+j*.78),-S,.37,.055,TRIM)
			block(p-S*.16,.58,.19,-.11,.07,FOOT)
			for dir:float in [-1.,1.]:
				pole(p-S*.2+E*dir*.44,p-S*.2-U*.64,.078,BASE_BRICK)

	func houses()->void:
		for x:float in [-18.16,16.39]:
			var c:=E*x-S*1.18
			walls(c,3.72,8.73,5.54,MASONRY)
			for side:float in [-1.,1.]:
				var n:=S*side
				var end:=c+n*8.73
				var apex:=end+U*9.55
				face(end-E*3.72+U*5.71,end+E*3.72+U*5.71,apex,n,MASONRY)
				for j in 3:light(end+E*(j-1)*2.24+U*1.28,n,.76 if j==1 else .54)
				light(end+U*5.92,n,.85,1.36)
				var edge:=c+E*side*4.+U*5.42
				var top:=c+U*9.55
				quad(edge-S*8.96,edge+S*8.96,top+S*8.96,top-S*8.96,U,TILE)
				for dir:float in [-1.,1.]:
					var v:=S*dir*8.96
					pole(edge+v,top+v,.17,TRIM)
				for j in 5:
					var p:=c+S*(j-2)*3.36+E*side*3.72
					if j==1 and x*side<0.:entrance(p,E*side,.76)
					else:light(p+U*1.27,E*side)
			pole(c-S*8.96+U*9.55,c+S*8.96+U*9.55,.15,BRICK)

	func classrooms()->void:
		var c:=-E*.92+S*2.9
		walls(c,13.58,4.36,4.35,BRICK)
		hip(c,13.58,4.36,4.35,7.52,TILE)
		for n:Vector3 in [S,-S]:
			for i in range(-5,6):
				var p:=c+n*4.36+E*i*2.39
				if i==0:entrance(p,n,.94)
				else:light(p+U*1.18,n,.77,2.54)

	func clock_tower(c:Vector3)->void:
		walls(c,1.51,1.58,10.21,MASONRY)
		block(c,1.67,1.67,10.38,13.25,SLATE)
		entrance(c-S*1.58,-S,.97)
		for i:float in [-.52,.52]:light(c-S*1.58+E*i+U*3.71,-S,.32,1.35)
		var stone:=c-S*1.63+U*6.45
		quad(stone-E*.88,stone+U*.86,stone+E*.88,stone-U*.86,-S,LIMESTONE)
		for n:Vector3 in [S,-S,E,-E]:
			var d:=n.cross(U)
			var count:=2 if n.x==0. else 1
			for i in count:
				var v:=c+n*1.61+d*(i-.5*(count-1))*.99+U*7.84
				panel(v,n,.33,1.62,SHADE)
				face(v-d*.33+U*1.62,v+d*.33+U*1.62,v+U*2.,n,SHADE)
			var p:=c+n*1.72+U*11.79
			for i in 16:
				var a:=TAU*i/16.
				var b:=TAU*(i+1)/16.
				face(p,p+d*cos(a)+U*sin(a),p+d*cos(b)+U*sin(b),n,TRIM)
			pole(p+n*.07,p+n*.07+U*.74,.088,SHADE)
			pole(p+n*.07,p+n*.07+d*.51-U*.21,.096,SHADE)
			var b:=c+n*1.97+U*13.25
			var t:=c+n*1.12+U*14.33
			quad(b-d*1.97,b+d*1.97,t+d*1.12,t-d*1.12,U,SLATE.lightened(.13))
			face(t-d*1.12,t+d*1.12,c+U*18.13,U,SLATE)
		pole(c+U*17.96,c+U*19.,.085,GOLD)
		pole(c+U*18.13,c+U*18.51,.25,GOLD)
		face(c+U*18.95,c+U*18.62,c+E*.86+U*18.78,-S,GOLD)

	func council()->void:
		var c:=E*1.4+S*5.18
		walls(c,7.75,6.28,5.12,MASONRY)
		hip(c,7.75,6.28,5.12,9.41,SLATE)
		var front:=-E*.8-S*2.88
		walls(front+S*2.25,2.8,2.25,5.14,MASONRY)
		for j in 6:
			var w:=2.8-j*.48
			var y:=5.31+j*.82
			block(front+S*.31,w,.31,y,y+.67,MASONRY)
			block(front+S*.31,w+.09,.39,y+.67,y+.82,TRIM)
		for side:float in [-1.,1.]:
			var dx:=E*side
			var a:=front+dx*2.72+U*5.34+S*.55
			var b:=front+U*9.38+S*.55
			quad(a,a+S*7.42,b+S*7.42,b,U,SLATE)
			for p:Vector3 in [front+dx*.95,front+dx*4.19+S*1.78]:
				light(p+U*1.27,-S,.64,2.82)
				panel(p+dx*.99+U*1.26-S*.04,-S,.22,2.06,GREEN)
			for i in 3:light(S*11.46+E*(-4.46+i*3.58+side*.75)+U*1.21,S,.54,2.62)
		light(front-S*.09+U*5.62,-S,.69,1.86)
		var west:=-E*10.41+S*3.12
		walls(west,4.07,4.06,3.94,MASONRY)
		hip(west,4.07,4.06,3.94,6.27,SLATE)
		for i in 3:light(west-S*4.06+E*(i-1)*2.31+U*1.23,-S,.52,1.91)
		var east:=E*10.88+S*4.82
		walls(east,1.74,2.11,3.52,MASONRY)
		hip(east,1.74,2.11,3.52,5.32,TILE)
		entrance(east-S*2.11,-S,.73)
		# Three faces of a six-sided bay project from the rear.
		var bay:=E*6.47+S*11.1
		for i in 6:
			var n:=S.rotated(U,i*TAU/6.)
			var d:=n.cross(U)
			var v:=bay+n*1.39
			panel(v-U*4.,n,.805,9.27,BRICK)
			light(v+U*1.32,n,.48,2.67)
			face(v-d*.93+n*.22+U*5.27,v+d*.93+n*.22+U*5.27,bay+U*9.27,U,SLATE)
		clock_tower(E*6.18-S*1.3)
