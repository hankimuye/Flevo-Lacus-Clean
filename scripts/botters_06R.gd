extends RefCounted
## Nineteenth-century Urker botter and heavier Noordzeebotter.
## One surface per variant, hull length 1, bow +X, water Y=0.
## The caller sets absolute scale. Neither hull is a measured lines plan.
## https://www.urkeruitgaven.nl/canon/hout-wordt-staal-zeil-een-diesel/
## https://boekenplank.ssrp.nl/beschrijving-van-de-oude-scheepstypes/kenmerk-beschrijvingen-botters/scheepstype-botter
## https://www.zuiderzeecollectie.nl/object/collect/Zuiderzee_museum-9964

const Fleet=preload("res://scripts/vissers_06P.gd")

static func build(seagoing:bool,moored:bool)->ArrayMesh:
	var boat:=Botter.new()
	boat.offshore=seagoing
	boat.berthed=moored
	boat.shell()
	boat.fit_out()
	boat.sails()
	for i in boat.points.size():boat.points[i]*=.1
	return boat.mesh()

class Botter:
	extends Fleet.Vessel
	var offshore:bool
	var berthed:bool

	# The local boat has a low working stern and an open cockpit.
	# The Noordzeebotter carries its beam aft and has a continuous deck.
	func shell()->void:
		var sections:Array[Vector4]=[
			Vector4(-5.,.07,1.64 if offshore else 1.10,-4.39),
			Vector4(-4.37,.98 if offshore else .64,1.49 if offshore else .94,-3.99),
			Vector4(-3.1,1.43 if offshore else 1.15,1.32 if offshore else .87,-2.97),
			Vector4(-1.75,1.62 if offshore else 1.46,1.24 if offshore else .91,-1.71),
			Vector4(.12,1.69 if offshore else 1.61,1.28 if offshore else 1.07,.12),
			Vector4(1.04,1.70 if offshore else 1.63,1.32 if offshore else 1.18,1.04),
			Vector4(1.17,1.70 if offshore else 1.63,1.34 if offshore else 1.20,1.17),
			Vector4(2.6,1.52,1.55,2.52),Vector4(3.86,1.13,1.79,3.55),
			Vector4(4.62,.59,1.98,4.05),Vector4(5.,.064,2.11,4.31)]
		var shades:Array[Color]=[PITCH,Color("693a27"),OAK,PLANK,Color("2c2423"),
			WOOD_TONE,TRIM,OAK,Color("b67743")]
		for side:float in [-1.,1.]:
			var prev:=PackedVector3Array()
			for q in sections:
				var x:=q.x
				var w:=q.y*side
				var h:=q.z
				var deck:=h-.24 if offshore or x>1.1 or x< -4. else .29
				var row:=PackedVector3Array([Vector3(q.w,-.52,0.),Vector3(q.w,-.47,w*.59),
					Vector3(lerpf(q.w,x,.37),0.,w*.85),Vector3(lerpf(q.w,x,.78),h*.43,w*.99),
					Vector3(x,h*.68,w),Vector3(x,h*.83,w),Vector3(x,h,w*.97),
					Vector3(x,h,w*.90),Vector3(x,deck,w*.85),Vector3(x,deck,0.)])
				if not prev.is_empty():
					for j in shades.size():
						var n:=Vector3.BACK*side
						if j==7:n=-n
						if j==6 or j==8:n=Vector3.UP
						panel(prev[j],prev[j+1],row[j+1],row[j],n,shades[j])
				if absf(x)==5.:
					var mid:=Vector3(1.,1.,0.)
					var out:=Vector3.RIGHT*signf(x)
					face(row[0],row[1],row[1]*mid,out,PITCH)
					for j in range(1,6):
						panel(row[j],row[j+1],row[j+1]*mid,row[j]*mid,out,shades[j])
				prev=row

	func fit_out()->void:
		# Rudder and tiller. The leeboard to leeward is lowered under sail.
		var height:=1.79 if offshore else 1.27
		rod(Vector3(-4.46,-.42,0.),Vector3(-5.11,height,0.),.097,PITCH)
		panel(Vector3(-4.47,-.42,0.),Vector3(-5.15,-.42,0.),
			Vector3(-5.64,height-.24,0.),Vector3(-4.98,height-.24,0.),Vector3.BACK,PLANK)
		rod(Vector3(-5.11,height,0.),Vector3(-2.65,height+.10,.18),.073,RAIL)
		for side:float in [-1.,1.]:
			var pivot:=Vector3(.26,1.01 if offshore else .88,side*1.746)
			var angle:=.83 if not berthed and side>0. else -.13
			var outline:=PackedVector3Array()
			for pt in [Vector2(.08,.10),Vector2(-1.34,.11),Vector2(-1.87,-.10),
					Vector2(-2.,-.57),Vector2(-1.64,-.91),Vector2(-1.06,-.86),Vector2(.09,-.15)]:
				outline.append(pivot+Vector3(pt.x,pt.y,0.).rotated(Vector3.BACK,angle))
			var centre:=pivot+Vector3(-1.25,-.36,.065*side).rotated(Vector3.BACK,angle)
			for i in outline.size():
				var a:=outline[i]
				var b:=outline[(i+1)%outline.size()]
				face(centre,a,b,Vector3.BACK*side,WOOD_TONE)
				rod(a,b,.036,PITCH,4)
			rod(pivot-Vector3.BACK*.22*side,pivot+Vector3.BACK*.10*side,.095,TRIM)
		# Wet well (bun) with two covers. Windlass and twin stemheads.
		var y:=1.02 if offshore else .29
		timber(Vector3(-.97,y+.15,0.),Vector3(2.22,.40,1.31),OAK)
		for x:float in [-1.51,-.43]:
			timber(Vector3(x,y+.39,0.),Vector3(1.03,.10,1.34),RAIL)
			timber(Vector3(x,y+.46,0.),Vector3(.36,.05,.12),PITCH)
		for side:float in [-1.,1.]:
			timber(Vector3(3.23,1.66,side*.55),Vector3(.16,.64,.15),OAK)
			rod(Vector3(4.67,1.61,side*.13),Vector3(5.,2.40,side*.13),.077,PITCH,4)
		rod(Vector3(3.23,1.85,-.71),Vector3(3.23,1.85,.71),.14,RAIL,6)
		rod(Vector3(4.98,2.32,-.14),Vector3(4.98,2.32,.14),.08,RAIL)
		if not berthed:
			sailor(Vector3(-2.89,y,-.47),-.45,BLUE,RED)
			sailor(Vector3(.52,y,-.96),.54,Color("984429"),BLUE)

	func sails()->void:
		var top:=Vector3(.92,10.53,0.)
		var foot:=Vector3(1.19,.91,0.)
		var throat:=foot.lerp(top,.76)
		var stay:=foot.lerp(top,.86)
		var bow:=Vector3(4.89,2.23,0.)
		var tack:=foot.lerp(top,.137)
		var tan:=Color("bd542f") if offshore else Color("e09b4d")
		tube([Vector4(foot.x,foot.y,0.,.132),Vector4(throat.x,throat.y,0.,.091),
			Vector4(top.x,top.y,0.,.054)],PLANK,6)
		rod(stay,bow,.022,LINE,4)
		for side:float in [-1.,1.]:
			rod(throat,Vector3(.08,1.18 if offshore else 1.,side*1.55),.019,LINE,4)
		var clew:=Vector3(-4.77,2.57,0. if berthed else 1.35)
		rod(tack,clew,.069,OAK)
		if berthed:
			# Lower the gaff onto the boom, lash the bundled sail.
			var roll:=Vector3.UP*.165
			rod(tack+roll,clew+roll,.15,tan,7)
			rod(tack+roll*2.,tack.lerp(clew,.54)+roll*2.,.056,RAIL)
			for fraction:float in [.15,.44,.69,.90]:
				var p:=tack.lerp(clew,fraction)+roll
				rod(p-Vector3.RIGHT*.043,p+Vector3.RIGHT*.043,.18,CLOTH,7)
			rod(throat,clew,.016,LINE,4)
			return
		# Short gaff, broad overlapping foresail, extra jib on the sea boat.
		var peak:=Vector3(-1.86,9.83,.63)
		sail(tack,clew,peak,throat,tan)
		var middle:=throat.lerp(peak,.5)+Vector3.UP*.069
		rod(throat,middle,.072,RAIL)
		rod(middle,peak,.072,RAIL)
		rod(top,peak,.019,LINE,4)
		rod(clew,Vector3(-4.32,1.42 if offshore else .89,.39),.021,LINE,4)
		var sheet:=Vector3(.12,2.73,1.19)
		sail(sheet,bow,stay,stay,Color("eeba77") if offshore else Color("f6daad"))
		rod(sheet,Vector3(-.84,1.15 if offshore else .92,1.51),.022,LINE,4)
		if offshore:
			var jib:=Vector3(6.73,2.67,-.19)
			rod(Vector3(3.57,1.71,-.19),jib,.076,PLANK)
			rod(top,jib,.018,LINE,4)
			sail(Vector3(3.64,2.89,.76),jib,top,top,PARCHMENT)
		var pennant:=top-Vector3.UP*.09
		face(pennant,pennant-Vector3.UP*.32,pennant+Vector3(-1.59,-.24,.35),Vector3.BACK,BLUE)
