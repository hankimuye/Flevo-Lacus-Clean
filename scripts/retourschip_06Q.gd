extends RefCounted
## Late 17th-century spiegelretourschip, illustrative rather than a named ship.
## Hull from -.5 to +.5 along X. Bow +X, water Y=0. One static draw call.
const Forms=preload("res://scripts/kogge_06L.gd")

static func build()->ArrayMesh:
	var s:=Indiaman.new()
	s.planking()
	s.transom()
	s.rigging()
	s.watch()
	for i in s.points.size():s.points[i]*=.05
	return s.mesh()

class Indiaman:
	extends Forms.Cog
	const PAINT:=Color("196256")
	const TRIM:=Color("edb54f")
	const PORT:=Color("241c20")
	const GLASS:=Color("284961")
	const STAY:=Color("392e2b")
	const SPAR:=Color("a36d3e")
	const LINEN:=Color("fff3d7")
	const SIDES:=[-1.,1.]

	func planking()->void:
		# Rake at both ends. The lower wales follow the sheer while
		# the raised quarterdeck and forecastle have their own profiles.
		# Stations are x, half-beam, sheer offset and bulwark height.
		var stations:Array[Vector4]=[
			Vector4(-10.,1.81,.85,4.63),Vector4(-8.,2.24,.59,4.30),
			Vector4(-6.,2.53,.34,3.82),Vector4(-4.,2.63,.14,3.51),
			Vector4(-3.55,2.65,.12,2.83),Vector4(-2.,2.68,.05,2.70),
			Vector4(0.,2.72,0.,2.65),Vector4(2.,2.71,.01,2.66),
			Vector4(4.,2.65,.06,2.72),Vector4(5.04,2.56,.10,2.78),
			Vector4(5.46,2.5,.11,3.14),Vector4(6.,2.41,.13,3.18),
			Vector4(8.,1.90,.25,3.31),Vector4(9.33,.99,.38,3.45),
			Vector4(10.,.07,.53,3.66)]
		var paint:=[PITCH,Color("613621"),PLANK,PITCH,Color("ca893f"),
			PITCH,RAIL,PAINT,TRIM,TRIM,OAK,Color("c79258")]
		for side:float in SIDES:
			var prev:=PackedVector3Array()
			var n:=Vector3.BACK*side
			for q in stations:
				var x:=q.x
				var w:=q.y*side
				var h:=q.z
				var k:=x*.79 if x<0. else x*.86
				var row:=PackedVector3Array([Vector3(k,-1.,0.),Vector3(k,-.94,w*.61),
					Vector3(lerpf(k,x,.5),0.,w*.91),Vector3(lerpf(k,x,.8),.54+.46*h,w),
					Vector3(lerpf(k,x,.87),.78+.46*h,w*1.014),Vector3(x,1.58+h,w),
					Vector3(x,1.81+h,w),Vector3(x,1.93+h,w*.99),Vector3(x,q.w-.13,w*.91),
					Vector3(x,q.w,w*.91),Vector3(x,q.w,w*.843),
					Vector3(x,q.w-.43,w*.84),Vector3(x,q.w-.43,0.)])
				if not prev.is_empty():
					for j in paint.size():
						var out:=Vector3.UP if j in [9,11] else (-n if j==10 else n)
						panel(prev[j],prev[j+1],row[j+1],row[j],out,paint[j])
					# Dark port lids between the black wales.
					if x>=-8. and x<9. and x-prev[5].x>1.25:
						var a:=prev[4].lerp(prev[5],.17)
						var b:=row[4].lerp(row[5],.17)
						var c:=prev[4].lerp(prev[5],.84)
						var d:=row[4].lerp(row[5],.84)
						var off:=n*.022
						panel(a.lerp(b,.35)+off,a.lerp(b,.65)+off,c.lerp(d,.65)+off,c.lerp(d,.35)+off,n,PORT)
				if absf(x)==10.:
					var mask:=Vector3(1.,1.,0.)
					var out:=Vector3.RIGHT*signf(x)
					face(row[0],row[1],row[1]*mask,out,PITCH)
					for j in range(1,9):
						panel(row[j],row[j+1],row[j+1]*mask,row[j]*mask,out,paint[j])
				prev=row
			# Head rails curving up towards the beakhead.
			var prow:=Vector3(11.82,3.88,side*.09)
			for y:float in [2.31,3.16]:
				tube([Vector4(8.1,y,1.75*side,.075),Vector4(9.9,y+.04,.68*side,.076),
					Vector4(prow.x,prow.y,prow.z,.08)],TRIM,5)
		timber(Vector3(1.97,2.34,0.),Vector3(2.42,.22,1.84),OAK)
		for i in 6:timber(Vector3(1.+.39*i,2.47,0.),Vector3(.27,.07,1.72),RAIL)
		rod(Vector3(9.54,.86,0.),Vector3(11.78,3.8,0.),.19,OAK)
		rod(Vector3(11.57,3.48,0.),Vector3(11.89,3.99,0.),.205,TRIM,7)

	func transom()->void:
		# Painted mirror and bracketed side galleries.
		timber(Vector3(-10.,3.66,0.),Vector3(.18,1.77,3.46),PAINT)
		for y:float in [2.89,3.91,4.59]:
			timber(Vector3(-10.12,y,0.),Vector3(.24,.134,3.8),TRIM)
		for i in range(-2,3):
			var p:=Vector3(-10.1,3.42,i*.623)
			timber(p,Vector3(.092,.84,.598),TRIM)
			timber(p+Vector3.LEFT*.059,Vector3(.072,.633,.417),GLASS)
		for side:float in SIDES:
			var q:=Vector3(-9.18,3.33,1.917*side)
			timber(q,Vector3(1.96,1.18,.69),PAINT)
			for y:float in [-.57,.47]:
				timber(q+Vector3.UP*y,Vector3(2.09,.14,.82),TRIM)
			for i in range(-1,2):
				var p:=q+Vector3(i*.612,-.03,.348*side)
				timber(p,Vector3(.55,.856,.081),TRIM)
				timber(p+Vector3.BACK*.054*side,Vector3(.38,.667,.049),GLASS)
			rod(q+Vector3(0.,-.58,.33*side),Vector3(-8.85,1.74,1.84*side),.157,OAK)
			rod(Vector3(-10.11,4.61,side*1.72),Vector3(-10.11,5.14,0.),.113,TRIM)
			rod(Vector3(-10.12,4.53,side*1.51),Vector3(-10.12,5.02,side*1.51),.152,TRIM)
		face(Vector3(-10.06,4.57,-1.74),Vector3(-10.06,4.57,1.74),Vector3(-10.06,5.13,0.),Vector3.LEFT,PAINT)
		rod(Vector3(-10.22,4.47,0.),Vector3(-10.05,4.47,0.),.389,TRIM,8)
		rod(Vector3(-10.26,4.47,0.),Vector3(-10.19,4.47,0.),.257,Color("af4230"),8)
		# A small ensign carried out to leeward.
		var head:=Vector3(-11.12,8.56,0.)
		rod(Vector3(-9.46,4.05,0.),head,.061,SPAR)
		for j in 3:
			var down:=Vector3(.205,-.55,0.)
			var p:=head+down*j
			var q:=p+Vector3(-.431,-.19,1.39)
			var r:=p+Vector3(-.25,-.075,2.85)
			var tint:Color=[Color("db402e"),Color("fffaf1"),Color("274680")][j]
			panel(p,q,q+down,p+down,Vector3.LEFT,tint)
			panel(q,r,r+down,q+down,Vector3.LEFT,tint)

	# With only the topsails set on the square-rigged masts, the lower
	# courses are bundled along their yards. Both yards brace together.
	const ACROSS:=Vector3(-.627,0.,.779)
	const WIND:=Vector3(.779,0.,.627)
	func sheet(head:Vector3,size:float,u:float,v:float)->Vector3:
		var breadth:=lerpf(.62,1.,v)-.046*sin(PI*v)
		var belly:=(1.-u*u)*(.53*v+.54*sin(PI*v))+.22*sin(PI*v)
		return head+size*(ACROSS*u*breadth+Vector3.DOWN*v*(.89+.11*u*u)+WIND*belly*.326)

	func square(x:float,deck:float,size:float)->void:
		var foot:=Vector3(x,deck,0.)
		var lower:=foot+Vector3(.292,size*1.77,0.)
		var head:=lower+Vector3.UP*size
		var crown:=foot+Vector3.UP*size*3.95
		var width:=size*.494
		var wide:=size*1.22
		rod(lower-ACROSS*wide*1.08,lower+ACROSS*wide*1.08,.12,SPAR)
		rod(head-ACROSS*size*.704,head+ACROSS*size*.704,.091,SPAR)
		for s:float in SIDES:
			rod(crown,head+ACROSS*size*.59*s,.029,STAY,4)
			rod(lower+ACROSS*wide*1.04*s,lower+Vector3(-.292,size*.23,0.),.027,STAY,4)
			var belay:=Vector3(-4.93,3.58,2.28*s) if x<0. else Vector3(2.73,2.62,2.35*s)
			rod(lower+ACROSS*wide*1.04*s,belay,.026,STAY,4)
		for i in 8:
			var x0:=i*.25-1.
			var x1:=x0+.25
			var a:=lower+ACROSS*x0*wide
			var b:=lower+ACROSS*x1*wide
			tube([Vector4(a.x,a.y-.15,a.z,.104),Vector4((a.x+b.x)*.5,a.y-.222,(a.z+b.z)*.5,.18),
				Vector4(b.x,b.y-.15,b.z,.104)],CLOTH,5)
			for j in 6:
				var t:=j/6.
				var tint:=LINEN.darkened(.034*(i%2)+.054*t)
				panel(sheet(head,size,x0,t),sheet(head,size,x1,t),sheet(head,size,x1,t+1./6.),
					sheet(head,size,x0,t+1./6.),WIND,tint)
		# Short upper yard without a set topgallant.
		var top:=crown-Vector3.UP*.36
		rod(top-ACROSS*width*.77,top+ACROSS*width*.77,.06,SPAR)

	func standing(x:float,deck:float,size:float)->void:
		var main:=Vector3(x,deck+size*2.,0.)
		var top:=Vector3(x,deck+size*3.95,0.)
		tube([Vector4(x,deck,0.,.204),Vector4(x,main.y,0.,.154),
			Vector4(x,top.y,0.,.071)],SPAR,7)
		tube([Vector4(x,main.y-.22,0.,.55),Vector4(x,main.y,0.,.9),
			Vector4(x,main.y+.132,0.,.91)],PITCH,9)
		rod(top-Vector3.UP*.07,top+Vector3.UP*.14,.105,TRIM)
		for s:float in SIDES:
			var chain:=Vector3(x-1.24,deck+.06,(2.06 if x< -5. else 2.49)*s)
			timber(chain,Vector3(3.,.135,.61),OAK)
			for k in 3:
				rod(chain+Vector3((k-1)*1.27,.03,s*.21),main,.037,STAY,4)
			rod(main+Vector3.BACK*s*.75,top-Vector3.UP*.87,.029,STAY,4)

	func rigging()->void:
		var root:=Vector3(6.52,2.73,0.)
		var tip:=Vector3(15.2,6.55,0.)
		rod(root,tip,.142,SPAR,7)
		rod(tip-Vector3(.29,.16,0.)-ACROSS*2.36,tip-Vector3(.29,.16,0.)+ACROSS*2.36,.075,SPAR)
		standing(-1.24,2.25,4.53)
		standing(6.42,2.72,3.86)
		square(-1.24,2.25,4.53)
		square(6.42,2.72,3.86)
		rod(Vector3(-1.24,11.4,0.),root,.045,STAY,4)
		rod(Vector3(-1.24,19.7,0.),Vector3(6.42,10.4,0.),.029,STAY,4)
		rod(Vector3(6.42,10.36,0.),root.lerp(tip,.76),.044,STAY,4)
		rod(Vector3(6.42,17.71,0.),tip,.031,STAY,4)
		# Raking lateen yard on the mizzen.
		standing(-7.21,3.64,2.54)
		var peak:=Vector3(-10.96,12.16,1.79)
		var tack:=Vector3(-4.35,4.72,-.61)
		var clew:=Vector3(-9.23,5.55,1.91)
		rod(tack,peak,.096,SPAR)
		rod(Vector3(-7.21,13.67,0.),peak,.028,STAY,4)
		rod(Vector3(-7.21,13.67,0.),Vector3(-1.24,11.34,0.),.031,STAY,4)
		rod(clew,Vector3(-9.81,4.62,1.54),.033,STAY,4)
		var middle:=(tack+peak+clew)/3.+Vector3(.12,0.,.56)
		face(tack,peak,middle,Vector3.BACK,CLOTH)
		face(peak,clew,middle,Vector3.BACK,LINEN)
		face(clew,tack,middle,Vector3.BACK,CLOTH.darkened(.075))

	func watch()->void:
		# Small figures on the quarterdeck and the waist give scale.
		sailor(Vector3(-5.16,3.25,1.24),-.55,GLASS,Color("d5432e"))
		sailor(Vector3(3.55,2.27,-1.36),.23,Color("994125"),LINEN)
		timber(Vector3(-2.68,2.39,0.),Vector3(1.04,.16,1.6),OAK)
		for i in 3:timber(Vector3(-3.02+.337*i,2.48,0.),Vector3(.24,.055,1.50),RAIL)
