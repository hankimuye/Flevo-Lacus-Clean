extends Node3D
## Illustrative locations. The elapsed time within each vignette is a
## function of the selected date, so reversing or pausing is deterministic.
const Stone=preload("res://scripts/bakens_06O.gd").Mason
const People=preload("res://scripts/buurt_06S.gd")
const OPEN:=1950.+68./365.
var well_site:=Vector2(-66.,64.)+Vector2(17.,10.5).rotated(-1.10)
var square_site:=Vector2(174.,105.)+Vector2(0.,13.5).rotated(.119)
const PIPE:=Color("234953")
const BRASS:=Color("efb94e")
const SPRAY:=Color("97e6fb")
const WHITE:=Color("ffefcd")
const INK:=Color("243440")
const RED:=Color("ba4226")
const U:=Vector3.UP
const Z:=Vector3.ZERO
var pump:MeshInstance3D
var tanker:MeshInstance3D
var quay:MeshInstance3D
var hydrant:MeshInstance3D
var jet:MeshInstance3D
var people:Array[MeshInstance3D]=[]

static func _bucket(s:Stone,p:Vector3)->void:
	var t:=Color("8fabb9")
	s.tube([Vector4(p.x,p.y,p.z,.23),Vector4(p.x,p.y+.49,p.z,.32)],t,10)
	s.tube([Vector4(p.x,p.y+.49,p.z,.29),Vector4(p.x,p.y+.50,p.z,.29)],Color("408cac"),10)
	s.tube([Vector4(p.x-.3,p.y+.39,p.z,.027),Vector4(p.x-.25,p.y+.73,p.z,.027),
		Vector4(p.x+.25,p.y+.73,p.z,.027),Vector4(p.x+.3,p.y+.39,p.z,.027)],INK)

static func _fitting(tap:bool)->ArrayMesh:
	var s:=Stone.new()
	s.block(Z,1.42,.85,-.13,.14,Color("c5afa1"))
	var finish:=RED if tap else PIPE
	s.tube([Vector4(0.,.14,0.,.39),Vector4(0.,.34,0.,.39),Vector4(0.,.44,0.,.23),
		Vector4(0.,1.62,0.,.23),Vector4(0.,1.7,0.,.31),Vector4(0.,1.91,0.,.31),
		Vector4(0.,2.05,0.,.15)],finish,10)
	for h:float in [.39,1.41,1.64]:s.pole(U*h,U*(h+.077),.29,BRASS)
	if tap:
		s.pole(U*2.,U*2.35,.15,BRASS)
		s.pole(Vector3(-.41,2.25,0.),Vector3(.41,2.25,0.),.08,INK)
		s.pole(Vector3(-.52,1.15,0.),Vector3(.57,1.15,0.),.18,finish)
		s.tube([Vector4(.44,1.15,0.,.16),Vector4(.76,1.15,0.,.16),Vector4(.91,1.48,0.,.15)],BRASS,10)
	else:
		s.tube([Vector4(0.,1.89,0.,.087),Vector4(-.43,1.96,0.,.087),Vector4(-1.,1.2,0.,.076),
			Vector4(-1.23,1.17,0.,.087)],PIPE)
		s.tube([Vector4(0.,1.29,0.,.12),Vector4(.62,1.29,0.,.12),Vector4(.76,1.17,0.,.12)],PIPE)
		s.pole(Vector3(.76,1.17,0.),Vector3(.78,.65,0.),.046,SPRAY)
		_bucket(s,Vector3(.78,.14,0.))
	return s.mesh()

static func _stream()->ArrayMesh:
	var s:=Stone.new()
	for i in 7:
		var path:Array[Vector4]=[]
		var r:=float(i)*TAU/7.
		var high:=4.85+.68*cos(2.*r)
		for j in 17:
			var u:=float(j)/16.
			var p:=Vector4(3.55*u+u*u*1.35*cos(r),4.*u*(1.-u)*high-1.3*u*u,
				u*u*2.1*sin(r),lerpf(.066,.029,u))
			path.append(p)
			if j>=11 and (i+j)%3==0:
				var a:=Vector3(p.x+.19*sin(i),p.y+.26,p.z+.22)
				s.pole(a,a-U*.17,.059,WHITE)
		s.tube(path,SPRAY if i%2 else Color("def8ff"))
	return s.mesh()

static func _vessel()->ArrayMesh:
	var s:=Stone.new()
	var hull:Array[Vector4]=[Vector4(-10.,-.13,1.5,1.06),Vector4(-8.,-1.95,1.56,2.87),
		Vector4(6.7,-1.98,1.56,2.82),Vector4(9.2,-1.,1.55,1.45),Vector4(11.,1.07,1.84,.12)]
	s.torso(hull,INK)
	s.block(Z,8.,2.08,.82,1.32,Color("93674a"))
	var cabin:=Vector3(-6.3,0.,0.)
	s.block(cabin,1.57,1.69,1.31,3.98,WHITE)
	s.block(cabin,1.78,1.85,3.98,4.21,PIPE)
	for side:float in [-1.,1.]:
		s.pole(Vector3(-7.68,.37,2.76*side),Vector3(6.77,.37,2.71*side),.085,RED)
		for j in 3:
			s.panel(cabin+Vector3(j-1,2.53,1.71*side),Vector3.BACK*side,.36,1.09,PIPE)
			s.panel(cabin+Vector3(1.58*side,2.53,j-1),Vector3.RIGHT*side,.41,1.09,PIPE)
		for x:float in [-8.,-4.1,-.8,2.5,5.8,7.9]:
			s.pole(Vector3(x,1.31,side*2.01),Vector3(x,2.09,side*2.01),.048,WHITE)
		s.pole(Vector3(-8.,2.09,side*2.01),Vector3(7.9,2.09,side*2.01),.045,WHITE)
	s.tube([Vector4(-3.9,2.32,0.,.86),Vector4(-3.58,2.32,0.,1.37),
		Vector4(6.93,2.32,0.,1.37),Vector4(7.25,2.32,0.,.86)],Color("97c3c6"),14)
	for x:float in [-3.24,.15,3.2,6.65]:
		s.tube([Vector4(x,2.32,0.,1.39),Vector4(x+.19,2.32,0.,1.39)],PIPE,14)
	s.pole(Vector3(1.67,3.43,0.),Vector3(1.67,3.98,0.),.62,WHITE)
	s.pole(Vector3(1.67,3.98,0.),Vector3(1.67,4.15,0.),.71,RED)
	s.pole(Vector3(-6.,4.18,0.),Vector3(-6.,6.46,0.),.056,INK)
	s.pole(Vector3(-6.,6.46,0.),Vector3(-6.,6.8,0.),.12,WHITE)
	return s.mesh()

static func _unload()->ArrayMesh:
	var s:=Stone.new()
	for x:float in [-1.4,.15,1.7]:
		s.pole(Vector3(x,0.,0.),Vector3(x,1.36,0.),.61,Color("ae754b"))
		for y:float in [.16,1.17]:s.pole(Vector3(x,y,0.),Vector3(x,y+.105,0.),.63,INK)
		s.pole(Vector3(x,1.36,0.),Vector3(x,1.38,0.),.54,Color("447488"))
	s.tube([Vector4(1.67,-.73,6.3,.115),Vector4(1.67,.62,5.42,.115),Vector4(.52,1.94,1.33,.115),
		Vector4(.19,1.86,.13,.115),Vector4(.19,1.37,.13,.115)],PIPE)
	for x:float in [-3.65,3.34,5.15]:_bucket(s,Vector3(x,0.,0.))
	return s.mesh()

func _add(label:String,form:Mesh)->MeshInstance3D:
	var m:=MeshInstance3D.new()
	m.name=label
	m.mesh=form
	m.layers=1<<18
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	m.hide()
	return m

func install()->void:
	name="Drinkwater"
	pump=_add("Nortonpomp",_fitting(false))
	tanker=_add("Waterschip",_vessel())
	quay=_add("Waterhalen",_unload())
	hydrant=_add("Brandkraan",_fitting(true))
	jet=_add("Straal",_stream())
	for i in 10:people.append(_add("Buur%d"%i,People.build(i)))
	hide()

func clear()->void:
	for child in get_children():child.hide()
	hide()

func refresh(b)->void:
	var t:float=b.year
	var k:float=b.precinct.town_size
	if not b.in_works or b.mode not in ["urk","follow"] or not b.precinct.active or k<.001 or t<1915. or t>1950.35:
		if visible:clear()
		return
	var camp:=smoothstep(1915.36,1915.6,t)*(1.-smoothstep(1918.89,1919.,t))
	var supply:=smoothstep(1939.15,1939.52,t)*(1.-smoothstep(1941.5,1942.,t))
	var feast:=smoothstep(1950.14,OPEN,t)*(1.-smoothstep(1950.24,1950.32,t))
	var run:=smoothstep(OPEN,OPEN+.41/365.,t)*(1.-smoothstep(OPEN+.91/365.,OPEN+1./365.,t))
	visible=maxf(camp,maxf(supply,feast))>.001
	var a=b.amstel
	a._move(pump,well_site,23.5,k*camp)
	a._move(tanker,Vector2(514.,243.+9.*(1.-supply)),.38,k*supply)
	a._move(quay,Vector2(514.,236.7),5.25,k*smoothstep(.97,1.,supply))
	a._move(hydrant,square_site,12.,k*feast)
	a._move(jet,square_site+Vector2(.91,0.),13.48,k*run)
	for i in people.size():
		var p:=people[i]
		var angle:=.43+i*.54
		if feast>.001:
			var offset:=Vector2(6.*cos(angle),3.7*sin(angle))
			a._move(p,square_site+offset+Vector2(2.,0.),12.01,k*feast*(2.15 if i%4 else 1.53),PI-offset.angle())
		elif supply>.001 and i<6:
			var x:=float(i+2)*(1.12 if i%2 else -1.14)
			a._move(p,Vector2(514.+x,236.23+.46*sin(i)),5.26,k*2.13*smoothstep(.96,1.,supply),PI if x>0. else 0.)
		elif camp>.001 and i<2:
			a._move(p,well_site+Vector2(-1.51+3.1*i,-.41),23.52,k*camp*2.07,PI*i)
		else:p.hide()
