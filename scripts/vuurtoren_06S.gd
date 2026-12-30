extends RefCounted
## The 1900 and 1910 photographs in P. Kouwenhoven (2017), pp. 1–2,
## guide the two silhouettes. Scale in drawing metres. East +X, south +Z.
## https://vuurtorensinnederland.nl/wp-content/uploads/2017/08/De-vuurtoren-van-Urk.pdf
## https://vuurtorenurk.nl/geschiedenis/
## https://monumentenregister.cultureelerfgoed.nl/monumenten/35880
## RCE lists a 13.90 m shaft. The rise was just over five metres.
## Project photographs 024, 026 and 028 guide the window surrounds,
## shuttered keeper's house and open iron frame. No photo textures.
## https://www.flevolanderfgoed.nl/home/erfgoed/noordoostpolder-2/urk-3/nautofoon.html
## Earlier dimensions, finish, layout and the optical effects are illustrative.
const Base=preload("res://scripts/bakens_06O.gd")
const LOW:=8.65
const HIGH:=13.9

# 0 masonry, 1 transferred lantern (1845), 2 new optic (1876),
# 3 raised shaft and cylindrical lantern on an iron drum (1901).
static func lens_height(stage:int)->float:
	if stage<=0:return 0.
	return (HIGH if stage>=3 else LOW)+2.35

static func build(stage:int,part:=0)->ArrayMesh:
	var s:=Builder.new()
	if part!=2:s.masonry(stage>=3)
	if part!=1 and stage>0:s.lantern(stage)
	return s.mesh()

# Earlier keeper's house with the small covered passage to the round tower.
# Both parts use the tower axis as origin. The passage can be added later.
static func keeper(passage:=true)->ArrayMesh:
	var s:=Builder.new()
	s.dwelling(passage)
	return s.mesh()

# Both pieces share the lighthouse origin so that the gallery, access
# bridge and horn stay attached when the viewer changes scale.
static func fog_bell()->ArrayMesh:
	var s:=Builder.new()
	s.belfry()
	return s.mesh()

static func fog_horn()->ArrayMesh:
	var s:=Builder.new()
	s.horn()
	return s.mesh()

class Builder:
	extends Base.Mason
	const WHITE:=Color("fff7e7")
	const IRON:=Color("273746")
	const FRAME:=Color("6a7372")
	const PAINT:=Color("b43e2b")
	const DOME:=Color("465956")
	const GLASS:=Color("304d5d")
	const SHUTTER:=Color("28463f")
	const ROOF:=Color("595653")

	func radial(a:float)->Vector3:
		return E*cos(a)+S*sin(a)

	# Each band has flaring or receding sides. The masonry and the lantern
	# are deliberately faceted, so that their shapes read from above.
	func band(lo:float,hi:float,r:float,q:float,ink:Color,n:=20,cap:=false)->void:
		for i in n:
			var a:=radial(i*TAU/n)
			var b:=radial((i+1)*TAU/n)
			var p:=a*q+U*hi
			var w:=b*q+U*hi
			quad(a*r+U*lo,b*r+U*lo,w,p,a+b,ink)
			if cap:face(U*hi,p,w,U,ink)

	func radius(h:float)->float:
		return 2.57-.049*h

	func arched(n:Vector3,y:float,door:=false)->void:
		var span:=n.cross(U)
		var up:=U-n*.049
		var p:=n*(radius(y)+.02)+U*y
		var w:=.57 if door else .41
		var height:=1.74 if door else .95
		for layer in 2:
			var out:=p+n*layer*.035
			var width:=w+(.105 if layer==0 else 0.)
			var ink:=FRAME if layer==0 else (Color("274037") if door else GLASS)
			var q:=out+height*up
			quad(out-span*width,out+span*width,q+span*width,q-span*width,n,ink)
			for j in 8:
				var a:=PI*j/8.
				var b:=PI*(j+1)/8.
				face(q,q+(span*cos(a)+up*sin(a))*width,q+(span*cos(b)+up*sin(b))*width,n,ink)
		var line:=p+n*.067
		var trim:=IRON if not door else Color("687165")
		pole(line,line+up*(height+w),.042,trim)
		pole(line-span*w+up*height,line+span*w+up*height,.042,trim)
		if not door:
			var mid:=line+up*height*.5
			pole(mid-span*w,mid+span*w,.03,trim)
			for side:float in [-1.,1.]:
				pole(line+up*height,line+up*(height+w*.72)+span*(side*w*.69),.025,trim)
			pole(p-span*.57,p+span*.57,.094,LIMESTONE)
		else:
			pole(line-span*.52+up*.27,line+span*.52+up*.27,.056,BEAM)

	func masonry(raised:bool)->void:
		var height:=HIGH if raised else LOW
		band(-6.,.37,2.73,2.73,Color("96654e"))
		band(.37,.57,2.73,radius(.57),LIMESTONE)
		band(.57,height-.46,radius(.57),radius(height-.46),WHITE if not raised else Color("e6e2d7"))
		arched(E,.48,true)
		arched(-E,2.83)
		arched(S,6.18)
		arched(-S,5.15)
		arched(E,4.19)
		if raised:
			arched(-E,9.22)
			arched(S,11.64)
			arched(-S,10.98)
			arched(E,8.35)
		var plaque:=S*(radius(2.14)+.055)+U*2.14
		panel(plaque,S,.59,.68,FRAME)
		panel(plaque+S*.025+U*.07,S,.51,.54,LIMESTONE)
		for j in 3:panel(plaque+S*.053+U*(.17+.15*j),S,.30-.05*j,.051,BEAM)
		# Vertical iron wall anchors in staggered pairs.
		for level in (4 if raised else 2):
			var y:=2.46+level*2.81
			for j in 8:
				var d:=radial((j+.5)*TAU/8.)
				var m:=d*(radius(y)+.03)+U*y
				pole(m-U*.39,m+U*.39,.043,IRON)
				pole(m-d.cross(U)*.102,m+d.cross(U)*.102,.045,IRON)
		# A single dark downpipe follows the taper of the masonry.
		var pipe:=radial(PI*.7)
		pole(pipe*(radius(.38)+.035)+U*.38,pipe*(radius(height)+.05)+U*(height-.19),.057,IRON)
		var edge:=radius(height)
		band(height-.46,height-.34,radius(height-.46),edge+.18,FRAME)
		band(height-.34,height-.15,edge+.18,edge+.35,WHITE)
		band(height-.15,height,edge+.35,edge+.35,IRON if raised else WHITE,20,true)

	func lantern(stage:int)->void:
		var raised:=stage>=3
		var y:=HIGH if raised else LOW
		var count:=16 if raised else 8
		var r:=1.05 if raised else .98
		var rail:=radius(y)+.22
		for i in 16:
			var a:=radial(i*TAU/16.)*rail+U*y
			var b:=radial((i+1)*TAU/16.)*rail+U*y
			pole(a,a+U*1.11,.046,IRON)
			for h:float in [.55,1.07]:pole(a+U*h,b+U*h,.044,IRON)
		var base:=PAINT if raised else Color("ece7d6")
		band(y,y+.19,r+.39,r+.39,IRON,count)
		band(y+.19,y+1.51,r+.31,r+.31,base,count,true)
		band(y+1.51,y+1.64,r+.35,r+.35,IRON,count,true)
		for i in count:
			var outer:=radial(i*TAU/count)
			pole(outer*(r+.312)+U*(y+.19),outer*(r+.312)+U*(y+1.49),.044,base.darkened(.42))
		# Glints on the lens stand for the lit lamp. The stepped bands distinguish
		# the 1876 optic without asserting a new exterior lantern in that year.
		for i in count:
			var a:=radial(i*TAU/count)*r
			var b:=radial((i+1)*TAU/count)*r
			var p:=a+U*(y+1.64)
			var q:=b+U*(y+1.64)
			var centre:=Color("fff2ad") if i%3 else Color("b9d0d0")
			for k in 3:
				var ink:Color=[Color("809b9b"),centre,Color("b3c3c2")][k]
				var low:float=[0.,.29,1.09][k]
				var high:float=[.29,1.09,1.38][k]
				quad(p+U*low,q+U*low,q+U*high,p+U*high,a+b,ink)
			if stage>=2:
				for h:float in [.28,1.09]:
					pole(p+U*h,q+U*h,.028,Color("ffdf7a"))
			pole(p,p+U*1.42,.048,IRON)
		band(y+3.02,y+3.19,r+.18,r+.18,IRON,count,true)
		if raised:
			band(y+3.19,y+3.51,r+.15,r-.03,DOME,count)
			band(y+3.51,y+3.87,r-.03,.57,DOME,count)
			band(y+3.87,y+4.02,.57,.17,DOME,count,true)
		else:
			band(y+3.19,y+3.54,r+.18,.77,FRAME,count)
			band(y+3.54,y+3.91,.77,.13,FRAME,count,true)
		band(y+3.9,y+4.12,.115,.105,IRON,8)
		band(y+4.12,y+4.31,.21,.047,IRON,8,true)
		pole(U*(y+4.3),U*(y+4.6),.032,IRON)

	func dwelling(passage:bool)->void:
		var c:=Vector3(-2.4,0.,-8.5)
		block(c,5.9,3.6,-8.,.31,FOOT)
		block(c,5.9,3.6,.31,3.35,WHITE)
		# Steep tiled roof, clipped at both ends as in the 1900 view.
		for signum:float in [-1.,1.]:
			var edge:=c+U*3.24+S*3.84*signum
			var ridge:=c+U*6.40
			var hip:=c+U*4.68+S*2.09*signum
			for row in 6:
				var a:=float(row)/6.
				var b:=float(row+1)/6.
				var left:=edge-E*6.12
				var right:=edge+E*6.12
				var colour:=ROOF.lightened(.05*(row%2))
				quad(left.lerp(hip-E*6.12,a),right.lerp(hip+E*6.12,a),
					right.lerp(hip+E*6.12,b),left.lerp(hip-E*6.12,b),U,colour)
				quad((hip-E*6.12).lerp(ridge-E*4.15,a),(hip+E*6.12).lerp(ridge+E*4.15,a),
					(hip+E*6.12).lerp(ridge+E*4.15,b),(hip-E*6.12).lerp(ridge-E*4.15,b),U,colour)
			var g:=c+E*5.9*signum+U*3.35
			quad(g+S*3.6,g-S*3.6,g-S*2.05+U*1.33,g+S*2.05+U*1.33,E*signum,WHITE)
			var verge:=c+E*6.12*signum+U*4.68
			face(verge+S*2.09,verge-S*2.09,ridge+E*4.15*signum,U,ROOF)
			pole(verge+S*2.09,verge-S*2.09,.092,BEAM)
			pole(edge-E*6.12,edge+E*6.12,.107,BEAM)
			var chimney:=c+E*signum*3.81
			block(chimney,.29,.34,5.86,7.17,BRICK)
			block(chimney,.37,.42,7.17,7.34,BEAM)
			var n:=S*signum
			for j in 3:
				var opening:=c+E*(j-1)*3.52+n*3.63
				if passage and signum>0. and j==2:continue
				shutters(opening,n,false)
			shutters(c+E*5.94*signum,E*signum,true)
			for j in 2:panel(g+U*.09+E*signum*.025+S*(j-.5)*1.89,E*signum,.31,.87,GLASS)
		if passage:
			block(-S*3.48,1.14,1.56,-8.,2.77,WHITE)
			block(-S*3.48,1.26,1.64,2.77,2.96,FRAME)
			for n:Vector3 in [E,-E]:
				var door:=-S*3.71+n*1.15
				panel(door,n,.61,2.47,SHUTTER)
				panel(door+U*1.94+n*.018,n,.51,.43,GLASS)
				panel(door+U*1.93+n*.03,n,.54,.06,WHITE)

	func shutters(foot:Vector3,n:Vector3,round_head:bool)->void:
		var span:=n.cross(U)
		var p:=foot+n*.027+U*.69
		var w:=.79 if round_head else .56
		var h:=1.36 if round_head else 1.92
		var head:=p+U*h
		panel(p,n,w,h,GLASS)
		for side:float in [-1.,1.]:
			var jamb:=p+span*w*side
			panel(jamb+span*w*side*.49,n,w*.47,h,SHUTTER)
			pole(jamb,jamb+U*h,.054,FRAME)
		if round_head:
			for j in 10:
				var a:=PI*j/10.
				var b:=PI*(j+1)/10.
				var r:=head+w*(span*cos(a)+U*sin(a))
				var t:=head+w*(span*cos(b)+U*sin(b))
				face(head,r,t,n,GLASS)
				pole(r,t,.049,IRON)
			pole(head-span*w,head+span*w,.068,WHITE)
		pole(p+n*.027,head+n*.027+U*(w if round_head else 0.),.041,WHITE)
		panel(p+n*.027+U*h*.55,n,w,.069,WHITE)
		panel(p-U*.08,n,w+.15,.105,FRAME)

	# A 23 m bell in an open iron tower with a clockwork chamber and
	# access bridge. Footing, bearing and detailed dimensions illustrative.
	func belfry()->void:
		var centre:=E*6.91
		var corners:=[E+S,S-E,-E-S,E-S]
		var levels:=[.15,5.21,10.22,HIGH,17.58,21.54,23.64]
		var radii:=[2.05,1.88,1.68,1.49,1.35,1.19,1.07]
		for i in 4:
			var a:Vector3=corners[i]
			var b:Vector3=corners[(i+1)%4]
			block(centre+a*2.05,.29,.29,-4.5,.34,FOOT)
			for j in levels.size()-1:
				var low:=centre+U*float(levels[j])
				var high:=centre+U*float(levels[j+1])
				var r:float=radii[j]
				var q:float=radii[j+1]
				pole(low+a*r,high+a*q,.105,IRON)
				pole(high+a*q,high+b*q,.068,IRON)
				if j in [3,5]:continue
				pole(low+a*r,high+b*q,.051,FRAME)
				pole(low+b*r,high+a*q,.051,FRAME)
		block(centre,1.62,1.62,HIGH-.18,HIGH,IRON)
		block(centre,1.23,1.23,HIGH,17.23,Color("756e60"))
		block(centre,1.52,1.52,17.23,17.57,FRAME)
		for n:Vector3 in [E,S,-S]:
			panel(centre+n*1.24+U*15.5,n,.53,1.18,GLASS)
			panel(centre+n*1.26+U*15.5,n,.045,1.18,WHITE)
		panel(centre-E*1.25+U*HIGH,-E,.46,2.24,IRON)
		block(E*3.8,1.63,.51,HIGH-.13,HIGH,FRAME)
		for side:float in [-1.,1.]:
			var left:=E*2.2+S*side*.49+U*HIGH
			for j in 4:pole(left+E*j*1.05,left+E*j*1.05+U*1.08,.05,IRON)
			for y:float in [.5,1.04]:pole(left+U*y,left+U*y+E*3.22,.052,IRON)
		var cap:=centre+U*23.64
		for i in 4:face(cap+corners[i]*1.59,cap+corners[(i+1)%4]*1.59,cap+U*.55,U,IRON)
		pole(cap,cap+U*1.44,.061,IRON)
		var start:=points.size()
		var bronze:=Color("8d7147")
		band(22.03,22.16,.72,.72,bronze,12)
		band(22.16,22.39,.72,.49,bronze,12)
		band(22.39,22.98,.49,.35,bronze,12)
		band(22.98,23.12,.35,.17,bronze,12,true)
		pole(U*23.,U*23.7,.11,IRON)
		for j in range(start,points.size()):points[j]+=centre

	# The horn was mounted on the existing gallery. Bearing and size
	# are chosen for readability, not as a directional sound model.
	func horn()->void:
		var az:=-E*.866+S*.5
		var mouth:=az*3.12+U*(HIGH+1.35)
		pole(az*1.94+U*HIGH,az*1.94+U*(HIGH+1.35),.105,IRON)
		var path:Array[Vector4]=[]
		for r in [Vector2(1.72,.14),Vector2(2.27,.16),Vector2(2.89,.36),Vector2(3.12,.59)]:
			var p:=az*float(r.x)+U*(HIGH+1.35)
			path.append(Vector4(p.x,p.y,p.z,r.y))
		tube(path,FRAME,12)
		pole(mouth+az*.01,mouth+az*.06,.54,SHADE)
