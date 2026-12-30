extends Node3D
## 15 April 1945. Unidentified hulls drawn across the western lock approach.
## https://urkinoorlogstijd.nl/home/oorlogsgeschiedenis/bevrijding/
const Yard=preload("res://scripts/werkvloot_06U.gd")
const CENTRES:=[Vector2(610.,491.),Vector2(624.,494.)]
var hulls:Array[MeshInstance3D]=[]

static func _hull(i:int)->ArrayMesh:
	var s:=Yard.Works.new()
	var paint:=s.TEAL if i==0 else s.RUST
	# Local +X is the bow. Each station gives length, half-beam and sheer.
	var stations:=[Vector3(-10.,0.,1.61),Vector3(-8.1,2.1,1.39),
		Vector3(-5.,2.34,1.3),Vector3(5.,2.34,1.3),
		Vector3(8.7,1.77,1.67),Vector3(10.,0.,1.92)]
	var tint:=[s.HULL,s.PRIMER,s.HULL,s.PAINT,s.DECK]
	for side:float in [-1.,1.]:
		var prev:=PackedVector3Array()
		for q:Vector3 in stations:
			var p:=s.X*q.x
			var w:=s.Z*side*q.y
			var h:=s.Y*q.z
			var row:=PackedVector3Array([p*.95-s.Y,p*.96+w*.81-s.Y*.82,
				p+w+s.Y*.19,p+w+h-s.Y*.13,p+w+h,p+h])
			if not prev.is_empty():
				for j in 5:
					var normal:=s.Y if j==4 else s.Z*side
					s.panel(prev[j],prev[j+1],row[j+1],row[j],normal,tint[j])
			prev=row
		s.bollard(Vector3(-7.54,1.38,1.27*side))
		s.bollard(Vector3(7.89,1.59,1.22*side))
	var top:=Vector3(3.83,9.2-i,0.)
	s.rod(Vector3(4.,1.3,0.),top,.134,s.OAK)
	s.rod(top-s.Y*.68,top,.143,s.PAINT)
	for side:float in [-1.,1.]:
		s.rod(top-s.Y*.74,Vector3(2.,1.3,side*2.1),.027,s.CABLE)
	s.rod(top,Vector3(9.8,1.89,0.),.03,s.CABLE)
	s.cabin_box(Vector3(-5.71,1.3,0.),3.43,3.04,paint)
	s.timber(Vector3(-.25,1.55,0.),Vector3(6.6,.5,3.35),paint)
	for j in 11:
		s.timber(Vector3(-3.25+j*.6,1.84,0.),Vector3(.58,.12,3.43),s.HEM)
	return s.mesh()

func install(_b)->void:
	name="Urkersluis"
	for i in 2:
		var n:=MeshInstance3D.new()
		n.name="Schip%d"%(i+1)
		n.layers=1<<18
		n.mesh=_hull(i)
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
		hulls.append(n)
	clear()

func clear()->void:
	hide()
	for n in hulls:n.hide()

func refresh(b)->void:
	var day:float=(b.year-1945.)*365.-104.
	if not b.in_works or b.mode not in ["urk","follow"] or day<-.000001 or day>=10.:
		clear()
		return
	# Fade the episode without animating or dating the later salvage.
	var amount:float=b._near_town()*(1.-smoothstep(5.,10.,day))
	if amount<.001:
		clear()
		return
	show()
	for i in 2:
		var sink:=smoothstep(.10+.22*i,.61+.22*i,day)
		var p:Vector2=CENTRES[i]
		var n:=hulls[i]
		n.show()
		n.position=Vector3(p.x,.36-2.28*sink,p.y)
		n.rotation=Vector3((.16 if i==0 else -.28)*sink,-1.23 if i==0 else -1.69,-.21*sink)
		var mat:StandardMaterial3D=n.mesh.surface_get_material(0)
		mat.transparency=BaseMaterial3D.TRANSPARENCY_DISABLED if amount>.999 else BaseMaterial3D.TRANSPARENCY_ALPHA_DEPTH_PRE_PASS
		mat.albedo_color=Color(1.,1.,1.,amount)
