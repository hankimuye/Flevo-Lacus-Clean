extends RefCounted
## A regional analogy for the tenth century, not a measured site plan.
## Slightly bowed long walls (NOaA 1.0, ch. 12, p. 74). The dimensions,
## half-hips, finish and doorway are illustrative. One unit = 1.7 m.
const Hut=preload("res://scripts/hut_06G.gd")

static func build()->ArrayMesh:
	var s:=Builder.new()
	s.frame()
	s.thatch()
	return s.mesh()

class Builder:
	extends Hut.Builder
	const X:=5.30
	const Z:=1.94
	const END:=1.47
	const DOOR:=.49
	const DAUB:=Color("d8ad77")
	const STRAW:=Color("b38a50")
	const SHADE:=Color("37231c")

	func width(u:float)->float:
		return Z-(Z-END)*u*u

	func bay(a:Vector3,b:Vector3,n:Vector3,i:int)->void:
		var h:=Vector3.UP*1.39
		var tint:=DAUB.darkened(.035*(i%3))
		quad(a,b,b+h,a+h,n,tint)
		var foot:=a+n*.012
		var end:=b+n*.012
		var sill:=Vector3.UP*.15
		quad(foot,end,end+sill,foot+sill,n,Color("966039"))
		pole(foot,foot+h,.066,BARK)
		pole(foot+sill,end+sill,.028,WOOD)
		pole(foot+h*.77,end+h*.77,.048,BARK)

	func frame()->void:
		for side:float in [-1.,1.]:
			var n:=Vector3.BACK*side
			var x:=side*X
			for i in 9:
				var u:=float(i*2-9)/9.
				var v:=float(i*2-7)/9.
				var a:=Vector3(X*u,0.,side*width(u))
				var b:=Vector3(X*v,0.,side*width(v))
				if i==4 and side>0.:
					entrance(a,b)
				else:
					bay(a,b,n,i)
				if i==8:pole(b,b+Vector3.UP*1.39,.068,BARK)
			# The short walls close beneath a clipped gable.
			for i in 4:
				var a:=Vector3(x,0.,END*(i*.5-1.))
				var b:=Vector3(x,0.,END*(i*.5-.5))
				bay(a,b,Vector3.RIGHT*side,i)
			for i in 16:
				var z0:=END*(i*.125-1.)
				var z1:=END*(i*.125-.875)
				var a:=Vector3(x,1.39,z0)
				var b:=Vector3(x,1.39,z1)
				var c:=Vector3(x,minf(2.56,3.21-absf(z1)*1.21),z1)
				var d:=Vector3(x,minf(2.56,3.21-absf(z0)*1.21),z0)
				quad(a,b,c,d,Vector3.RIGHT*side,WOOD.lightened(.055*(i%3)))
			pole(Vector3(x,1.36,-END),Vector3(x,1.36,END),.072,BARK)
			pole(Vector3(x,1.36,0.),Vector3(x,2.52,0.),.085,BARK)

	func entrance(a:Vector3,b:Vector3)->void:
		var up:=Vector3.UP*1.26
		var inset:=Vector3.FORWARD*.32
		var left:=Vector3(-DOOR,0.,a.z)
		var right:=Vector3(DOOR,0.,b.z)
		quad(left+inset,right+inset,right+inset+up,left+inset+up,Vector3.BACK,SHADE)
		quad(left,right,right+inset,left+inset,Vector3.UP,WOOD)
		for foot:Vector3 in [left,right]:
			var dir:=Vector3.RIGHT*signf(foot.x)
			quad(foot,foot+inset,foot+inset+up,foot+up,-dir,BARK)
			pole(foot,foot+up,.093,WOOD)
			pole(foot+dir*.095,foot+dir*.095+up,.078,BARK)
		pole(a+up,b+up,.09,WOOD)
		pole(a+Vector3.UP*.054,b+Vector3.UP*.054,.05,WOOD)

	# Shared corners keep the short roof slopes joined to the curved eaves.
	# Lift the thatch a little above the opening in the front wall.
	func roof(u:float,t:float,side:float)->Vector3:
		var x:=u*(4.67+.94*minf(t/.4,1.))
		var y:=lerpf(3.21,1.04,t)
		if side>0.:y+=.27*t*t*(1.-smoothstep(.48,1.45,absf(x)))
		return Vector3(x,y,side*t*(width(u)+.30))

	func thatch()->void:
		for side:float in [-1.,1.]:
			var n:=Vector3.BACK*side
			for j in 5:
				var t:=j*.2
				var ledge:=Vector3.UP*(4-j)*.025
				var lip:=Vector3.DOWN*(.025 if j<4 else .16)
				for i in 40:
					var u:=i*.05-1.
					var a:=roof(u,t,side)+ledge
					var b:=roof(u+.05,t,side)+ledge
					var c:=roof(u+.05,t+.2,side)+ledge
					var d:=roof(u,t+.2,side)+ledge
					var tint:=STRAW.darkened(.037*j+.052*sin(2.39*i+.51*j))
					quad(a,b,c,d,n+Vector3.UP,tint)
					quad(d,c,c+lip,d+lip,n,tint.darkened(.33))
					if i%4==1:
						var straw:=Vector3.UP*.009
						pole(a+straw,d+straw,.012,tint.lightened(.20))
					if j>=2:
						var edge_drop:=Vector3.DOWN*.16
						if i==39:quad(b,c,c+edge_drop,b+edge_drop,Vector3.RIGHT,tint.darkened(.28))
						if i==0:quad(a,d,d+edge_drop,a+edge_drop,Vector3.LEFT,tint.darkened(.28))
				if j<2:
					hip(side,t,ledge,Vector3.DOWN*(.025 if j==0 else .14))
			for edge:float in [-1.,1.]:
				var shoulder:=roof(side,.4,edge)+Vector3.UP*.074
				pole(roof(side,0.,edge)+Vector3.UP*.098,shoulder,.068,REED)
				pole(shoulder,roof(side,1.,edge),.054,STRAW.lightened(.18))
		pole(Vector3(-4.74,3.30,0.),Vector3(4.74,3.30,0.),.136,STRAW)
		for i in range(-5,6):
			var x:=i*.89
			pole(Vector3(x-.04,3.30,0.),Vector3(x+.04,3.30,0.),.146,LASH)

	func hip(side:float,t:float,ledge:Vector3,lip:Vector3)->void:
		var n:=Vector3.RIGHT*side
		for i in 8:
			var u:=i*.25-1.
			var a:=roof(side,t,u)+ledge
			var b:=roof(side,t,u+.25)+ledge
			var c:=roof(side,t+.2,u+.25)+ledge
			var d:=roof(side,t+.2,u)+ledge
			var tint:=STRAW.darkened(.04*(i%3))
			if t==0.:face(a,c,d,n+Vector3.UP,tint)
			else:quad(a,b,c,d,n+Vector3.UP,tint)
			quad(d,c,c+lip,d+lip,n,tint.darkened(.33))
