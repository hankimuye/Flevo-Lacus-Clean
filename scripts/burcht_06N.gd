extends RefCounted
## Kuinre after the first brick ring wall, and its later replacement.
## Only the inner ditch is drawn at map scale. The gate, halls, parapet
## and bridge are illustrative. The later enclosed ground is 45 m across.
const Hut=preload("res://scripts/hut_06G.gd")

static func build(second:bool)->ArrayMesh:
	var s:=Castle.new()
	s.site(second)
	return s.mesh()

class Castle:
	extends Hut.Builder
	const BRICK:=Color("b9613e")
	const CAP:=Color("d39163")
	const DITCH:=Color("28647a")
	const TURF:=Color("83954c")
	const YARD:=Color("ba975f")
	const TILE:=Color("673833")
	const SLATE:=Color("465365")

	func site(second:bool)->void:
		var radius:=22.5 if second else 18.5
		var r:=radius-3.
		var y:=1.65 if second else 1.2
		var h:=y+5.1 if second else y+4.4
		var count:=72 if second else 60
		var step:=TAU/count
		var up:=Vector3.UP
		for i in count:
			var a:=Vector3(sin(i*step),0.,cos(i*step))
			var b:=Vector3(sin((i+1)*step),0.,cos((i+1)*step))
			face(up*y,a*(r+.6)+up*y,b*(r+.6)+up*y,up,YARD)
			quad(a*(r+.6)+up*y,b*(r+.6)+up*y,b*radius+up*.22,a*radius+up*.22,up,TURF)
			quad(a*radius+up*.22,b*radius+up*.22,b*(radius+4.2)+up*.22,a*(radius+4.2)+up*.22,up,DITCH)
			quad(a*(radius+4.2)+up*.22,b*(radius+4.2)+up*.22,b*(radius+5.),a*(radius+5.),up,TURF)
			if i==0 or i==count-1:continue
			var brick:=BRICK.darkened(.04*(i%3))
			var p:=a*r+up*h
			var q:=b*r+up*h
			var depth:=1.45
			var base:=up*(h-y)
			quad(p-base,q-base,q,p,a+b,brick)
			quad(p-base-a*depth,q-base-b*depth,q-b*depth,p-a*depth,-a-b,brick.darkened(.16))
			quad(p,q,q-b*depth,p-a*depth,up,CAP)
			if i==1:quad(p-base,p,p-a*depth,p-base-a*depth,-Vector3.RIGHT,brick)
			if i==count-2:quad(q-base,q,q-b*depth,q-base-b*depth,Vector3.RIGHT,brick)
			if i%2==0:
				var lift:=up*.76
				var u:=p-a*.69
				var v:=q-b*.69
				quad(p,q,q+lift,p+lift,a+b,brick)
				quad(u,v,v+lift,u+lift,-a-b,brick)
				quad(p,u,u+lift,p+lift,a-b,brick)
				quad(q,v,v+lift,q+lift,b-a,brick)
				quad(p+lift,q+lift,v+lift,u+lift,up,CAP)
		crossing(r,y,h,r*sin(step))
		hall(Vector3(-1.,y,-r*.47),7. if second else 5.6,3.2,5.9 if second else 4.9,SLATE)
		if second:hall(Vector3(8.,y,4.),4.6,2.45,3.6,TILE)

	func crossing(r:float,y:float,h:float,w:float)->void:
		var up:=Vector3.UP
		var gate:=Vector3.BACK*(r-.48)+up*y
		var deck:=gate+up*.06
		var run:=Vector3(0.,.19-y,8.27)
		var rim:=Vector3.RIGHT*1.34
		for i in 15:
			var p:=deck+run*(i/15.)
			var q:=deck+run*((i+1)/15.)
			quad(p-rim,p+rim,q+rim,q-rim,up,Color("b6814e").darkened(.11*(i%2)))
		for side:float in [-1.,1.]:
			var edge:=gate+Vector3.RIGHT*side*w
			var lift:=up*(h-y)
			quad(gate,edge,edge+lift,gate+lift,Vector3.BACK,BARK)
			pole(edge,edge+lift,.17,WOOD)
			var rail:=deck+side*rim
			pole(rail+up*.88,rail+run+up*.88,.093,WOOD)
			for j in 4:
				var post:=rail+run*(j/3.)
				pole(Vector3(post.x,0.,post.z),post+up*1.02,.12,BARK)
		pole(gate,gate+up*(h-y),.09,WOOD)
		pole(gate+up*(h-y)-Vector3.RIGHT*(w+.35),gate+up*(h-y)+Vector3.RIGHT*(w+.35),.23,WOOD)

	func hall(c:Vector3,x:float,z:float,h:float,roof:Color)->void:
		var up:=Vector3.UP
		var dx:=Vector3.RIGHT*x
		var dz:=Vector3.BACK*z
		var peak:=c+up*(h+z)
		for side:float in [-1.,1.]:
			var wall:=c+dz*side
			var gable:=c+dx*side
			var lift:=up*h
			quad(wall-dx,wall+dx,wall+dx+lift,wall-dx+lift,dz*side,Color("c47a50"))
			quad(gable-dz,gable+dz,gable+dz+lift,gable-dz+lift,dx*side,BRICK)
			face(gable-dz+lift,gable+dz+lift,peak+dx*side,dx*side,BRICK)
			var eave:=wall+lift+Vector3(0.,-.27,side*.27)
			var span:=dx+Vector3.RIGHT*.25
			quad(eave-span,eave+span,peak+span,peak-span,up,roof)
			for i in 5:
				var sill:=wall+Vector3((i-2)*x*.34,h-2.,side*.02)
				var half:=Vector3.RIGHT*.31
				quad(sill-half,sill+half,sill+half+up*1.05,sill-half+up*1.05,dz*side,Color("392520"))
		pole(peak-dx,peak+dx,.13,roof.lightened(.15))
