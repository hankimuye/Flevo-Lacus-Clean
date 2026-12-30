extends RefCounted
## Anonymous figures facing +X. Contrasting silhouettes keep the group
## legible at map scale. The walking stick and document are visual cues.
const People=preload("res://scripts/mensen_06G.gd")

static func person(kind:int)->ArrayMesh:
	var p:=Visitor.new()
	p.dress(posmod(kind,3))
	for i in p.points.size():p.points[i]*=.93
	return p.mesh()

class Visitor:
	extends People.Figure
	const FELT:=Color("20202a")
	const INK:=Color("323243")
	const LINEN:=Color("fff4d8")
	const GOLD:=Color("c99952")
	const PAPER:=Color("efd39a")
	const SEA:=Color("334c59")

	func dress(kind:int)->void:
		var local:=kind==2
		coat=[Color("332f38"),Color("283849"),Color("b45831")][kind]
		hair=[Color("66402a"),Color("bfa487"),Color("673629")][kind]
		skin=[Color("e8a571"),Color("dc9c70"),Color("c57b4c")][kind]
		for s:float in [-1.,1.]:
			var x:=s*(.079 if local else .042)
			var z:=s*(.092 if local else .077)
			form([Vector4(x+.032,0.,.089,.046),Vector4(x+.033,.032,.09,.045),
				Vector4(x,.068,.047,.043)],LEATHER if local else FELT,z)
			tube([Vector4(x,.047,z,.036),Vector4(x*.56,.176,z,.047),
				Vector4(x*.59+.024,.275,z,.043)],Color("5d382a") if local else Color("ccbaa4"))
			tube([Vector4(x*.59+.024,.248,z,.051),Vector4(.014,.318,z,.067),
				Vector4(-.009,.459,z,.079)],SEA if local else INK)
		# The second visitor wears a longer, flared coat.
		form([Vector4(-.023,.288 if kind==1 else .367,.141,.194),Vector4(-.006,.485,.127,.155),
			Vector4(.003,.583,.107,.13),Vector4(.013,.739,.12,.159),Vector4(.008,.798,.071,.099)],coat)
		if local:form([Vector4(0.,.536,.124,.148),Vector4(0.,.588,.119,.144)],LEATHER)
		else:
			for i in 4:
				var y:=.476+i*.06
				form([Vector4(.115,y,.012,.012),Vector4(.115,y+.02,.012,.012)],GOLD,.028,5)
		form([Vector4(.022,.777,.074,.078),Vector4(.022,.853,.059,.064)],skin)
		form([Vector4(.021,.749,.135,.164),Vector4(.024,.789,.126,.149),
			Vector4(.028,.825,.083,.096)],SEA if local else LINEN)
		if not local:
			# Two bands falling over the front of the coat.
			for s:float in [-1.,1.]:
				var tab:=Vector3(.152,.773,.034*s)
				var hem:=Vector3(.147,.68 if kind==0 else .645,.046*s)
				var edge:=Vector3.BACK*.033
				face(tab-edge,tab+edge,hem+edge,Vector3.RIGHT,LINEN)
				face(tab-edge,hem+edge,hem-edge,Vector3.RIGHT,LINEN)
		head(.038,.822,1 if local else 2)
		if local:
			form([Vector4(.037,.932,.106,.101),Vector4(.033,.982,.112,.103),
				Vector4(.016,1.036,.083,.09),Vector4(-.029,1.055,.039,.047)],SEA)
			form([Vector4(.034,.948,.113,.109),Vector4(.032,.979,.113,.107)],Color("52747e"))
		else:hat(kind)
		for side:float in [-1.,1.]:gesture(kind,side)

	func hat(kind:int)->void:
		if kind==1:
			# Two rows of curled locks behind the ears.
			for side:float in [-1.,1.]:
				for i in 2:
					var z:=(.078-.026*i)*side
					tube([Vector4(-.013,.927,z,.044),Vector4(-.046,.845,z,.053),
						Vector4(-.059,.769,z*1.26,.041)],hair.darkened(i*.115))
		var crown:=Vector3(.034,.947,0.)
		for j in 18:
			var a:=j*TAU/18.
			var b:=(j+1)*TAU/18.
			var p:=crown+Vector3(.21*cos(a),.009,.197*sin(a))
			var q:=crown+Vector3(.21*cos(b),.009,.197*sin(b))
			if kind==1:
				p.y+=.04*(1.-cos(3.*a))
				q.y+=.04*(1.-cos(3.*b))
			face(crown,p,q,Vector3.UP,FELT)
			var lip:=Vector3.DOWN*.015
			face(p,q,p+lip,p-crown,INK)
			face(q,q+lip,p+lip,q-crown,INK)
			face(crown+lip,p+lip,q+lip,Vector3.DOWN,FELT)
		form([Vector4(.034,.942,.115,.115),Vector4(.032,1.028,.105,.106),
			Vector4(.026,1.076,.099,.099)],FELT,0.,12)
		form([Vector4(.033,.965,.118,.119),Vector4(.032,.991,.116,.117)],Color("71503b"),0.,12)

	func gesture(kind:int,s:float)->void:
		var elbow:=Vector4(.002,.573,s*.182,.054)
		var hand:=Vector4(.078,.445,s*.178,.038)
		if kind==0 and s>0.:
			hand=Vector4(.221,.586,.195,.037)
			tube([Vector4(.245,.003,.206,.014),Vector4(.221,.621,.195,.016)],Color("71462b"))
			form([Vector4(.221,.608,.027,.027),Vector4(.221,.647,.023,.023)],GOLD,.195)
		elif kind==1:
			hand=Vector4(.228,.616,s*.122,.038)
			if s>0.:
				tube([Vector4(.258,.634,-.227,.031),Vector4(.258,.634,.227,.031)],PAPER,8)
				tube([Vector4(.258,.634,-.019,.033),Vector4(.258,.634,.019,.033)],Color("a3372a"))
		elif kind==2 and s<0.:
			elbow=Vector4(.141,.69,-.159,.05)
			hand=Vector4(.314,.725,-.149,.04)
		var wrist:=elbow.lerp(hand,.76)
		tube([Vector4(.007,.737,.134*s,.065),elbow,wrist],coat)
		tube([wrist,elbow.lerp(hand,.91)],LEATHER if kind==2 else LINEN)
		tube([elbow.lerp(hand,.9),hand,Vector4(hand.x+.033,hand.y,hand.z,.027)],skin)
