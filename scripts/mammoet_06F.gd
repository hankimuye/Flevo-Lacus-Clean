extends RefCounted
## Woolly mammoth map symbols. Each mesh stands one unit tall, facing +X.
## The two long-tusked poses, smaller tusks and calf are artistic variants.
static func build(variant:int=0)->ArrayMesh:
	var m:=Sculpt.new()
	var v:=posmod(variant,4)
	m.coat=Color(["87442b","a45a39","793e2a","b56b43"][v])
	m.body(v)
	m.head(v)
	if v==3:
		for i in m.points.size():
			if m.points[i].x<.18:m.points[i].x=.18+.80*(m.points[i].x-.18)
	return m.finish()

class Sculpt:
	extends "res://scripts/fauna_vorm_06F.gd".Sculpt

	func body(v:int)->void:
		torso([Vector4(-.814,.48,.65,.075),Vector4(-.70,.374,.746,.192),
			Vector4(-.482,.327,.822,.254),Vector4(-.245,.314,.901,.272),
			Vector4(-.032,.335,.964,.263),Vector4(.104,.359,.953,.236),
			Vector4(.247,.397,.846,.191),Vector4(.355,.503,.803,.116)],coat)
		tube([Vector4(-.784,.63,0.,.025),Vector4(-.856,.447,.016,.018),
			Vector4(-.854,.326,.04,.031),Vector4(-.841,.27,.055,.008)],coat.darkened(.22),4)
		for s:float in [-1.,1.]:
			var stride:float=s*[.058,-.064,-.037,.048][v]
			for x:float in [-.58,.11]:
				var foot:=x+stride+(-.042 if x<0. else .03)
				var knee:=x+.4*stride+(-.048 if x<0. else .013)
				var fur:=coat.darkened(.16 if x<0. else .09)
				tube([Vector4(x,.569,.127*s,.131),Vector4(knee,.255,.145*s,.097),
					Vector4(foot,.088,.152*s,.078),Vector4(foot,.013,.152*s,.087),
					Vector4(foot,0.,.152*s,.081)],fur,7)
			for k in 7:
				var x:=-.628+k*.115
				var z:=.213-.27*pow(x+.2,2)
				var hem:=.315+.026*sin(2.7*k+s)
				face(Vector3(x-.078,.5,s*z),Vector3(x+.076,.48,s*z),
					Vector3(x-.03,hem,s*(z-.035)),Vector3.BACK*s,coat.darkened(.17))

	func head(v:int)->void:
		torso([Vector4(.151,.58,.777,.104),Vector4(.278,.49,.93,.168),
			Vector4(.399,.455,1.,.181),Vector4(.513,.47,.973,.168),
			Vector4(.603,.523,.864,.124),Vector4(.64,.591,.747,.079)],coat.lightened(.018))
		var snout:Array[Vector4]=[Vector4(.522,.702,0.,.118),Vector4(.611,.542,0.,.091),Vector4(.630,.383,.003,.073)]
		match v:
			1:snout.append_array([Vector4(.659,.237,.012,.059),Vector4(.725,.101,.034,.046),Vector4(.806,.058,.039,.037)])
			2:snout.append_array([Vector4(.594,.221,.0,.059),Vector4(.645,.135,-.011,.052),Vector4(.742,.149,-.024,.043),Vector4(.789,.234,-.025,.035)])
			_:snout.append_array([Vector4(.665,.219,.006,.058),Vector4(.645,.111,.011,.047),Vector4(.571,.081,.013,.036)])
		tube(snout,coat.darkened(.085),7)
		for s:float in [-1.,1.]:
			ear(s)
			var eye:=Vector3(.533,.733,.158*s)
			face(eye+Vector3(-.020,.012,.006*s),eye+Vector3(.018,.012,-.003*s),
				eye+Vector3(.005,-.018,.0),Vector3.BACK*s,Color("#241519"))
			if v!=3:tusk(s,v)

	func ear(s:float)->void:
		var middle:=Vector3(.312,.691,.235*s)
		var rim:=[Vector3(.425,.790,.158*s),Vector3(.298,.838,.165*s),
			Vector3(.192,.781,.209*s),Vector3(.196,.656,.213*s),
			Vector3(.29,.57,.181*s),Vector3(.389,.641,.165*s)]
		for i in rim.size():
			face(middle,rim[i],rim[(i+1)%rim.size()],Vector3.BACK*s,coat.darkened(.24))

	func tusk(s:float,v:int)->void:
		var base:=Vector3(.51,.589,.1*s)
		var arc:Array[Vector4]=[Vector4(.51,.589,.1*s,.053),Vector4(.578,.483,.149*s,.047),
			Vector4(.699,.401,.224*s,.042),Vector4(.816,.392,.278*s,.037),
			Vector4(.928,.46,.307*s,.032),Vector4(.992,.575,.295*s,.028),
			Vector4(.995,.691,.236*s,.021),Vector4(.949,.776,.145*s,.014),
			Vector4(.867,.832,.067*s,.004)]
		if v==1:
			arc.resize(7)
			for i in arc.size():
				var p:=base.lerp(Vector3(arc[i].x,arc[i].y,arc[i].z),.78)
				arc[i]=Vector4(p.x,p.y,p.z,.046-.041*pow(i/6.,1.6))
		if v==2:arc.resize(8)
		tube(arc,Color("#ffe6b7"),6)
