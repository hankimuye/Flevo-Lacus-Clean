extends RefCounted
## Long axis local +X, entrance at -X. Overall proportions follow the
## Canon van Urk and the view from the lighthouse (Museum Het Oude Raadhuis).
## https://www.urkeruitgaven.nl/canon/urk-in-de-eerste-wereldoorlog/
## https://www.flevolandsgeheugen.nl/page/1436/interneringskamp-urk-wo-i
## The supplied lighthouse view also shows the raised centre roof, the
## circular trim and the four small lights on one side of the entrance.
## Timber joints, colours, officer uniforms and fence spacing are illustrative.
const Base=preload("res://scripts/bakens_06O.gd")
const People=preload("res://scripts/mensen_06G.gd")
const BARRACK:=1
const ENCLOSURE:=2
const GATE:=Vector2(-36.,0.)
const DOOR:=Vector2(-30.5,0.)

# Separate the accommodation (later an emergency hospital) from the guards.
static func build(part:=0)->ArrayMesh:
	var s:=Camp.new()
	if part==0 or part==BARRACK:s.barrack()
	if part==0 or part==ENCLOSURE:s.enclosure()
	return null if s.points.is_empty() else s.mesh()

# Officers and local Landweer guards use the same standing unit. Gaze +X.
static func officer(allied:bool)->ArrayMesh:
	var p:=Soldier.new()
	p.dress(allied)
	for i in p.points.size():p.points[i]*=.96
	return p.mesh()

# A folded blanket on a canvas litter. Anonymous attendants mark
# the emergency hospital. Clothing and movement are illustrative.
static func litter()->ArrayMesh:
	var bed:=Camp.new()
	for side:float in [-1.,1.]:
		bed.block(Vector3(0.,0.,side*.33),1.48,.031,.43,.49,bed.OAK)
	bed.block(Vector3.ZERO,1.01,.338,.46,.512,bed.PAINT)
	bed.block(Vector3(.46,0.,0.),.38,.309,.514,.62,Color("698693"))
	return bed.mesh()

static func attendant()->ArrayMesh:
	var nurse:=preload("res://scripts/buurt_06S.gd").Neighbour.new()
	nurse.dress(3)
	nurse.form([Vector4(0.,.13,.187,.221),Vector4(.01,.577,.128,.157),
		Vector4(.007,.76,.13,.169)],Color("fff7dd"))
	return nurse.mesh()

class Camp:
	extends Base.Mason
	const PAINT:=Color("f8edd7")
	const TRIM:=Color("403936")
	const GLASS:=Color("39484e")
	const FELT:=Color("78746d")
	const IRON:=Color("4f4a45")

	func barrack()->void:
		block(Vector3.ZERO,30.56,6.96,-3.,.28,TRIM)
		block(Vector3.ZERO,30.5,6.90,.21,3.23,PAINT)
		block(Vector3.ZERO,30.5,1.72,3.23,5.22,PAINT)
		# Two shallow roof slopes and a raised strip of clerestory lights.
		for s:float in [-1.,1.]:
			var n:=S*s
			var dx:=E*30.73
			var edge:=n*7.14+U*3.24
			var shoulder:=n*1.72+U*4.23
			var eave:=n*1.95+U*5.24
			var ridge:=U*5.74
			# Long plain sheets with narrow transverse seams. The eaves
			# project slightly beyond the end walls and shade the windows.
			for i in 20:
				var a:=dx*(i*.1-1.)
				var b:=dx*((i+1)*.1-1.)
				var cover:=FELT.lightened(.033*(i%2))
				quad(edge+a,edge+b,shoulder+b,shoulder+a,U,cover)
				quad(eave+a,eave+b,ridge+b,ridge+a,U,cover.lightened(.043))
				if i>0:
					for ends in [[edge,shoulder],[eave,ridge]]:
						var p:Vector3=ends[0]+a+U*.024
						var q:Vector3=ends[1]+a+U*.024
						quad(p,q,q+E*.067,p+E*.067,U,FELT.lightened(.30))
			quad(shoulder-dx,shoulder+dx,shoulder+dx+n*.25-U*.046,shoulder-dx+n*.25-U*.046,U,IRON)
			quad(eave-dx,eave+dx,eave+dx-U*.13,eave-dx-U*.13,n,TRIM)
			pole(edge-dx,edge+dx,.081,TRIM)
			pole(eave-dx,eave+dx,.092,TRIM)
			panel(n*6.952+U*3.01,n,30.5,.21,TRIM)
			for i in 20:
				var x:=(i-9.5)*3.05
				var centre:=E*x+n*6.932
				panel(centre+U*1.08,n,.69,1.49,TRIM)
				panel(centre+U*1.17+n*.025,n,.60,1.31,GLASS)
				panel(centre+U*1.16+n*.05,n,.04,1.34,PAINT)
				panel(centre+U*2.+n*.06,n,.62,.065,PAINT)
				var upper:=E*x+n*1.743+U*4.38
				panel(upper,n,.90,.67,TRIM)
				panel(upper+U*.07+n*.018,n,.81,.52,GLASS)
				panel(upper+U*.05+n*.034,n,.044,.57,PAINT)
			for i in 21:
				panel(n*6.938+E*(i-10)*3.05+U*.18,n,.072,3.06,TRIM)
			end_wall(E*s)
		pole(-E*30.77+U*5.74,E*30.77+U*5.74,.076,FELT.lightened(.18))
		for x:float in [-20.,.6,22.]:
			var stove:=E*x+S*(-3.68 if x<0. else 3.68)
			pole(stove+U*3.7,stove+U*6.,.113,IRON)
			pole(stove+U*5.91,stove+U*6.20,.18,IRON)

	func end_wall(n:Vector3)->void:
		var end:=n*30.5
		face(end+U*5.22-S*1.72,end+U*5.22+S*1.72,end+U*5.74,n,PAINT)
		for s:float in [-1.,1.]:
			var side:=S*s
			var a:=end+U*3.23+side*1.72
			face(a,end+U*3.23+side*6.9,a+U*1.0,n,PAINT)
			var edge:=end+n*.24
			pole(edge+side*7.12+U*3.23,edge+side*1.72+U*4.22,.095,TRIM)
			pole(edge+side*1.95+U*5.23,edge+U*5.74,.095,TRIM)
			for x:float in [1.68,4.24,6.81]:
				var height:=5.12 if x<2. else (2.43 if x<5. else 3.11)
				panel(end+side*x+n*.03+U*.16,n,.093,height,TRIM)
			for x:float in [1.68,4.24]:
				for k in 6:
					var u:=float(k)/6.
					var v:=float(k+1)/6.
					var p:=end+n*.05+side*(x+u*2.57)+U*(2.42+.26*sin(PI*u))
					var q:=end+n*.05+side*(x+v*2.57)+U*(2.42+.26*sin(PI*v))
					quad(p,q,q+U*.16,p+U*.16,n,TRIM)
			if s<0.:
				for x:float in [2.49,3.37,5.15,6.03]:
					panel(end+side*x+n*.04+U*1.63,n,.17,.41,GLASS)
		if n.x>0.:return
		entrance(end,n)

	func entrance(end:Vector3,n:Vector3)->void:
		# The outward-opening leaves flank a deep dark doorway. Keep
		# the lane to the gate free for the figures and later stretcher.
		panel(end+n*.075+U*.17,n,1.21,3.11,TRIM)
		panel(end+n*.098+U*.16,n,1.06,2.26,SHADE)
		for sign_z:float in [-1.,1.]:
			var hinge:=end+n*.14+S*(sign_z*1.08)+U*.16
			var leaf:=n*.91+S*(sign_z*.52)
			var out:=n*.52-S*(sign_z*.91)
			var top:=hinge+U*2.32
			quad(hinge,hinge+leaf,top+leaf,top,out,TRIM)
			var inset:=hinge+leaf*.095+out*.026
			for y:float in [.13,1.22]:
				var p:=inset+U*y
				quad(p,p+leaf*.81,p+leaf*.81+U*.98,p+U*.98,out,PAINT.darkened(.13))
			pole(hinge+leaf,top+leaf,.048,TRIM)
		# Segmental transom with a shallow curve and three uprights.
		var base:=end+n*.112+U*2.58
		for k in 10:
			var a:=k/5.-1.
			var b:=(k+1)/5.-1.
			var p:=base+S*(1.21*a)
			var q:=base+S*(1.21*b)
			var h:=p+U*(.68+.34*(1.-a*a))
			var j:=q+U*(.68+.34*(1.-b*b))
			quad(p,q,j,h,n,GLASS)
			quad(h,j,j+U*.12,h+U*.12,n,TRIM)
		for z:float in [-.55,0.,.55]:panel(base+S*z+n*.027,n,.038,1.-.2*z*z,PAINT)
		for i in 16:
			var a:=i*TAU/16.
			var b:=(i+1)*TAU/16.
			var p:=end+n*.045+U*4.57
			var u:=U*sin(a)+S*cos(a)
			var v:=U*sin(b)+S*cos(b)
			quad(p+u*.48,p+v*.48,p+v*.57,p+u*.57,n,TRIM)

	func run_wire(a:Vector3,b:Vector3,count:int)->void:
		# Light posts and dark strands distinguish the two rows at map scale.
		for i in count:
			var p:=a.lerp(b,float(i)/count)
			block(p,.078,.078,-3.,2.33,PAINT)
		for h:float in [.46,1.08,1.66,2.16]:
			var c:=a+U*h
			var d:=b+U*h
			quad(c,d,d+U*.055,c+U*.055,(b-a).cross(U),IRON)
			var w:=(b-a).normalized().cross(U)*.045
			quad(c-w,d-w,d+w,c+w,U,IRON)

	func enclosure()->void:
		for inset:float in [0.,1.85]:
			var x:=E*(36.-inset)
			var z:=S*(14.-inset)
			run_wire(-x+S*1.45,-x+z,4)
			run_wire(-x+z,x+z,23)
			run_wire(x+z,x-z,9)
			run_wire(x-z,-x-z,23)
			run_wire(-x-z,-x-S*1.45,4)
			block(-x-S*1.45,.078,.078,-3.,2.33,PAINT)
		for s:float in [-1.,1.]:
			var p:=-E*36.+S*1.45*s
			pole(p+U*2.22,p-E*.22+S*2.33*s,.089,TRIM)
		# Four braced legs support a small enclosed lookout at the
		# entrance corner. Keep its shadowed upper slit below the cap.
		var watch:=-E*29.-S*8.6
		for s:float in [-1.,1.]:
			for axis:Vector3 in [S,E]:
				var p:=watch+axis*.64*s
				var v:=axis.cross(U)*.64
				pole(p-v+U*.23,p+v+U*4.65,.068,BEAM)
				pole(p+v+U*.23,p-v+U*4.65,.068,BEAM)
			for t:float in [-1.,1.]:
				block(watch+S*.64*s+E*.64*t,.105,.105,-3.,4.82,BEAM)
		block(watch,.94,.94,4.68,4.86,BEAM)
		block(watch,.85,.85,4.86,6.12,Color("847467"))
		block(watch,.84,.84,6.12,6.47,SHADE)
		for a:float in [-1.,1.]:
			for b:float in [-1.,1.]:
				block(watch+E*(a*.82)+S*(b*.82),.06,.06,4.86,6.49,TRIM)
		block(watch,1.,1.,6.47,6.60,IRON)
		for axis:Vector3 in [E,S,-E,-S]:
			var eave:=watch+U*6.6+axis
			var span:=axis.cross(U)
			face(eave+span,eave-span,watch+U*6.90,U,FELT)

class Soldier:
	extends People.Figure

	func dress(allied:bool)->void:
		coat=Color("918053") if allied else Color("485971")
		skin=Color("d79a71")
		hair=Color("503328")
		var boot:=Color("3d3026")
		var brass:=Color("deaf59")
		for s:float in [-1.,1.]:
			var x:=s*(.103 if allied else .026)
			var z:=s*.074
			form([Vector4(x+.037,0.,.084,.046),Vector4(x,.052,.056,.045)],boot,z)
			tube([Vector4(x,.039,z,.047),Vector4(x*.6,.23,z,.052)],boot)
			tube([Vector4(x*.6,.22,z,.056),Vector4(x*.38,.327,z,.074),
				Vector4(0.,.47,z,.083)],coat.darkened(.18))
			var hand:=Vector4(-.109,.45,.045*s,.038)
			if allied:hand=Vector4(.128,.42+.08*s,.16*s,.038)
			var elbow:=Vector4(.013 if allied else -.078,.597,.169*s,.045)
			tube([Vector4(.005,.753,.123*s,.061),elbow,elbow.lerp(hand,.82)],coat)
			tube([elbow.lerp(hand,.80),hand],skin)
		form([Vector4(-.006,.365,.136,.187),Vector4(0.,.546,.11,.131),
			Vector4(.01,.747,.123,.159),Vector4(.011,.80,.075,.098)],coat)
		form([Vector4(.011,.51,.126,.159),Vector4(.01,.555,.12,.154)],LEATHER)
		form([Vector4(.018,.77,.091,.114),Vector4(.03,.836,.065,.069)],coat.darkened(.28))
		head(.03,.81,2)
		form([Vector4(.02,.924,.112,.107),Vector4(.017,.968,.122,.114),
			Vector4(-.009,1.039,.129,.124)],coat)
		form([Vector4(.104,.926,.086,.098),Vector4(.1,.945,.082,.094)],boot)
		form([Vector4(.02,.943,.115,.114),Vector4(.02,.968,.126,.119)],brass)
