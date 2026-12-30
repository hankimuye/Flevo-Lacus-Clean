extends RefCounted
## An illustrative two-aisled house on the Schokland sand ridge. The
## footprint follows the P14 range. Roof, doorway and finish are inferred.
const Hut=preload("res://scripts/hut_06G.gd")

static func build()->ArrayMesh:
	var s:=Builder.new()
	s.frame()
	s.thatch()
	return s.mesh()

class Builder:
	extends Hut.Builder
	# Half spans, with one standing figure representing 1.7 m.
	const X:=6.25/1.7
	const Z:=3./1.7
	const RIDGE:=2.05
	const CLAY:=Color("d79e63")
	const STRAW:=Color("ac8040")
	const CORD:=Color("e2bc78")

	func wall(a:Vector3,b:Vector3,out:Vector3,count:int)->void:
		var h:=Vector3.UP*1.29
		for i in count:
			var start:=a.lerp(b,float(i)/count)
			var end:=a.lerp(b,float(i+1)/count)
			quad(start,end,end+h,start+h,out,CLAY.darkened(.038*(i%3)))
			quad(start+out*.005,end+out*.005,end+out*.005+h*.14,
				start+out*.005+h*.14,out,Color("946139"))
		for i in range(1,count):
			var post:=a.lerp(b,float(i)/count)+out*.016
			pole(post,post+h+Vector3.RIGHT*.02*sin(i),.047,BARK)
			if i%2==1:
				var p:=post+(b-a).normalized()*.125
				pole(p,p+h,.037,WOOD)

	func frame()->void:
		var door:=.53
		for side:float in [-1.,1.]:
			var x:=X*side
			var z:=Z*side
			wall(Vector3(x,0.,-Z),Vector3(x,0.,Z),Vector3.RIGHT*side,5)
			wall(Vector3(x,0.,Z),Vector3(door*side,0.,Z),Vector3.BACK,4)
			for edge:float in [-Z,Z]:
				pole(Vector3(x,0.,edge),Vector3(x,1.31,edge),.072,BARK)
			for dx:float in [door,door+.14]:
				pole(Vector3(dx*side,0.,Z),Vector3(dx*side,1.31,Z),.067,WOOD)
			quad(Vector3(door*side,0.,Z),Vector3(door*side,0.,Z-.42),
				Vector3(door*side,1.25,Z-.42),Vector3(door*side,1.25,Z),
				Vector3.LEFT*side,BARK)
			pole(Vector3(-X,1.14,z),Vector3(X,1.14,z),.066,BARK)
		wall(Vector3(-X,0.,-Z),Vector3(X,0.,-Z),Vector3.FORWARD,9)
		# A dark recess behind the open entrance and a low timber sill.
		quad(Vector3(-door,0.,Z-.41),Vector3(door,0.,Z-.41),
			Vector3(door,1.29,Z-.41),Vector3(-door,1.29,Z-.41),
			Vector3.BACK,Color("251c19"))
		quad(Vector3(-X,.014,-Z),Vector3(X,.014,-Z),Vector3(X,.014,Z),
			Vector3(-X,.014,Z),Vector3.UP,Color("513326"))
		pole(Vector3(-.69,.048,Z),Vector3(.69,.048,Z),.045,WOOD)
		for i in range(-2,3):
			var x:=i*RIDGE*.5
			pole(Vector3(x,0.,0.),Vector3(x,2.69,0.),.085,BARK)
		pole(Vector3(-RIDGE,2.66,0.),Vector3(RIDGE,2.66,0.),.087,WOOD)

		for i in points.size():
			if points[i].y<.001:points[i].y=0.

	# One parameterisation for the four faces keeps the hip seams closed.
	func slope(end:bool,side:float,t:float,u:float)->Vector3:
		var x:=lerpf(RIDGE,X+.32,t)
		var z:=(Z+.33)*t
		var h:=lerpf(2.81,1.065,t)
		return Vector3(side*x,h,u*z) if end else Vector3(u*x,h,side*z)

	func thatch()->void:
		for side:float in [-1.,1.]:
			for end in [true,false]:
				var normal:=Vector3.UP+side*(Vector3.RIGHT if end else Vector3.BACK)
				var strips:=17 if end else 33
				for j in 4:
					var t:=j*.25
					var ledge:=Vector3.UP*(3-j)*.033
					for i in strips:
						var u:=2.*i/strips-1.
						var v:=2.*(i+1)/strips-1.
						var a:=slope(end,side,t,u)+ledge
						var b:=slope(end,side,t,v)+ledge
						var c:=slope(end,side,t+.25,v)+ledge
						var d:=slope(end,side,t+.25,u)+ledge
						var hue:=STRAW.darkened(.046*j+.05*sin(i*2.7+j*.3))
						if end and j==0:face(a,c,d,normal,hue)
						else:quad(a,b,c,d,normal,hue)
						var lip:=Vector3.DOWN*(.036 if j<3 else .145)
						quad(c,d,d+lip,c+lip,normal-Vector3.UP,hue.darkened(.26))
						if i%3==1:
							pole(a+Vector3.UP*.008,d+Vector3.UP*.008,.013,hue.lightened(.20))
				for t:float in [.39,.84]:
					var up:=Vector3.UP*(.108 if t<.5 else .052)
					pole(slope(end,side,t,-1.)+up,slope(end,side,t,1.)+up,.026,CORD)
			for corner:float in [-1.,1.]:
				pole(slope(true,side,0.,corner)+Vector3.UP*.105,
					slope(true,side,1.,corner)+Vector3.UP*.015,.056,STRAW.lightened(.16))
		pole(Vector3(-2.17,2.912,0.),Vector3(2.17,2.912,0.),.117,STRAW)
		for i in range(-3,4):
			var x:=i*.63
			pole(Vector3(x-.033,2.915,0.),Vector3(x+.033,2.915,0.),.139,CORD)
