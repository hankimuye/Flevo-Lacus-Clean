extends RefCounted
## A small hand-worked barley plot. Broken edges and uneven clumps avoid
## suggesting ploughed rows or a measured agricultural parcel.
const Form=preload("res://scripts/fauna_vorm_06F.gd")

static func build(second:bool)->ArrayMesh:
	var field:=Field.new()
	field.sow(second)
	return field.mesh()

class Field:
	extends Form.Sculpt
	var rng:=RandomNumberGenerator.new()
	const SOIL:=Color("83592c")
	const STRAW:=Color("c39332")
	const EAR:=Color("ffdf73")

	func edge(theta:float)->Vector3:
		var r:=1.+.08*sin(3.*theta+.7)+.035*sin(8.*theta)
		var x:=cos(theta)
		var z:=sin(theta)
		return r*Vector3(2.15*signf(x)*pow(abs(x),.65),0.,1.16*signf(z)*pow(abs(z),.65))

	func sow(second:bool)->void:
		rng.seed=4170 if second else 4240
		var m:=Vector3.UP*.022
		for i in 28:
			var a:=edge(TAU*i/28.)
			var b:=edge(TAU*(i+1)/28.)
			var ground:=SOIL.lerp(Color("845337"),rng.randf())
			face(m,m+a,m+b,Vector3.UP,ground)
			join_edge(a,b,m,ground)
		# Loose tufts with straw leaves, articulated heads and long awns.
		for i in 225:
			var p:=edge(rng.randf()*TAU)*(.98*sqrt(rng.randf()))
			var h:=rng.randf_range(.31,.60)
			var tip:=p+Vector3(rng.randf_range(-.09,.12),h,rng.randf_range(-.10,.08))
			var stem:=STRAW.lerp(Color("899139"),rng.randf()*.75)
			var grain:=EAR.lerp(Color("d28b32"),rng.randf()*.68)
			var lean:=(tip-p).normalized()
			for side in [Vector3.BACK,Vector3.RIGHT]:
				face(p-side*.03,p+side*.03,tip,Vector3.UP,stem)
				var leaf:Vector3=p+side*rng.randf_range(.05,.17)+Vector3.UP*h*.52
				face(p,tip*.62+p*.38,leaf,Vector3.UP,stem.lightened(.10))
			var head:=tip-lean*.12
			var mid:=tip-lean*.048
			var x:=Vector3.RIGHT*.042
			var z:=Vector3.BACK*.042
			face(mid-x,mid-z,mid+x,Vector3.UP,grain)
			face(mid-x,mid+x,mid+z,Vector3.UP,grain)
			for axis in [Vector3.RIGHT,Vector3.BACK]:
				var w:Vector3=axis*.048
				face(head,mid+w,mid-w,Vector3.UP,grain.darkened(.06))
				face(mid-w,mid+w,tip+lean*.06,Vector3.UP,grain)
				face(mid,tip+axis*.05+lean*.12,tip,Vector3.UP,EAR)

	func join_edge(a:Vector3,b:Vector3,m:Vector3,tint:Color)->void:
		face(a,b,a+m,a,tint)
		face(b,b+m,a+m,b,tint)
