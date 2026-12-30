extends "res://scripts/hut_06G.gd".Builder
## Open netting over tapered hoops. The top of each enlarged symbol
## clears the local water plane so pupils can follow it from overhead.
const FLAX:=Color("d9b477")
const TWINE:=Color("855537")
const STAKE:=Color("583427")
const X:=[-.024,.013,.056,.099,.147]
const R:=[.043,.038,.029,.022,.004]

func _arc(i:int,j:float)->Vector3:
	var t:=j*PI/10.
	return Vector3(X[i],-.006+R[i]*sin(t),R[i]*cos(t))

func _post(p:Vector3,height:float)->void:
	var head:=p+Vector3.UP*height
	pole(p-Vector3.UP*.15,head,.0068,STAKE)
	pole(head,head+Vector3.UP*.007,.0065,REED)

func build()->ArrayMesh:
	# Two short leaders guide fish between the stakes at the mouth.
	for sign_z:float in [-1.,1.]:
		var inner:=Vector3(X[0],0.,sign_z*R[0])
		var outer:=Vector3(-.133,0.,sign_z*.079)
		_post(inner,.077)
		_post(outer,.052)
		for j in 9:
			var a:=outer.lerp(inner,j/9.)
			var b:=outer.lerp(inner,(j+1.)/9.)
			var top:=Vector3.UP*(.023+.005*cos(j*TAU/9.))
			pole(a+top,b-Vector3.UP*.004,.0019,TWINE)
			pole(b+top,a-Vector3.UP*.004,.0019,TWINE)
			pole(a+top,b+Vector3.UP*(.023+.005*cos((j+1.)*TAU/9.)),.0021,FLAX)
		for j in 3:
			var p:=outer.lerp(inner,.17+j*.33)
			pole(p+Vector3.UP*.022,p+Vector3.UP*.032,.006,REED)
	for i in X.size()-1:
		var hoop:Array[Vector4]=[]
		for j in 11:
			var p:=_arc(i,j)
			hoop.append(Vector4(p.x,p.y,p.z,.0039))
			if j==10:continue
			pole(p,_arc(i+1,j+1),.002,TWINE)
			pole(_arc(i,j+1),_arc(i+1,j),.0017,FLAX)
		tube(hoop,WOOD,5)
	_post(Vector3(X.back(),0.,0.),.036)
	return mesh()
