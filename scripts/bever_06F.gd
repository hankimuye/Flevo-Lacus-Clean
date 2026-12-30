extends RefCounted
## Eurasian beaver, alert or nosing along the bank. Both face +X.
const Form=preload("res://scripts/fauna_vorm_06F.gd")

static func build(variant:int=0)->ArrayMesh:
	var beaver:=Beaver.new()
	var v:=posmod(variant,2)
	beaver.coat=Color(["a45c30","844729"][v])
	beaver.body(v)
	beaver.head(v)
	return beaver.finish()

class Beaver:
	extends Form.Sculpt
	const DARK:=Color("2a1c1c")
	const PADDLE:=Color("46312c")

	# A wider middle ring softens the small rounded forms.
	func oval(p:Vector3,r:Vector3,tint:Color)->void:
		var prev:=PackedVector3Array()
		for k in 3:
			var ring:=PackedVector3Array()
			var radius:=1. if k==1 else .741
			for i in 6:
				var a:=i*TAU/6.
				ring.append(p+r*Vector3(.658*(k-1),radius*cos(a),radius*sin(a)))
			if k>0:join(prev,ring,p,tint)
			if k!=1:
				var end:=p+Vector3.RIGHT*r.x*(k-1)
				for i in 6:face(end,ring[i],ring[(i+1)%6],end-p,tint)
			prev=ring

	func body(v:int)->void:
		# A broad, nearly flat tail with a narrow base and rounded tip.
		torso([Vector4(-1.91,.039,.079,.047),Vector4(-1.83,.021,.111,.202),
			Vector4(-1.65,.016,.133,.281),Vector4(-1.40,.017,.142,.294),
			Vector4(-1.18,.036,.158,.245),Vector4(-.971,.115,.246,.149),
			Vector4(-.758,.231,.453,.183)],PADDLE)
		for i in points.size():
			var d:=maxf(0.,-.8-points[i].x)
			points[i].z+=d*d*(.118 if v==0 else -.193)
		torso([Vector4(-.9,.252,.479,.178),Vector4(-.79,.179,.743,.325),
			Vector4(-.55,.14,.941,.454),Vector4(-.228,.156,1.,.51),
			Vector4(.114,.162,.953,.467),Vector4(.48,.17,.854,.391),
			Vector4(.759,.21,.797,.336),Vector4(.947,.325,.69,.195)],coat)
		for s:float in [-1.,1.]:
			var step:=s*(.077 if v==0 else -.087)
			var heel:=-.575+step
			var wrist:=.681-step
			# Short limbs and much larger webbed hind feet.
			oval(Vector3(-.406,.374,.337*s),Vector3(.293,.292,.203),coat.darkened(.075))
			oval(Vector3(heel+.106,.070,.395*s),Vector3(.287,.07,.159),PADDLE)
			tube([Vector4(.611,.491,.225*s,.145),Vector4(.537,.27,.273*s,.107),
				Vector4(wrist,.075,.298*s,.071)],coat.darkened(.17))
			oval(Vector3(wrist+.049,.055,.302*s),Vector3(.152,.055,.103),PADDLE)

	func head(v:int)->void:
		var start:=points.size()
		torso([Vector4(.587,.39,.721,.258),Vector4(.878,.304,.861,.325),
			Vector4(1.087,.31,.825,.312),Vector4(1.286,.347,.707,.265),
			Vector4(1.421,.38,.648,.216),Vector4(1.498,.398,.575,.151)],coat.lightened(.038))
		for s:float in [-1.,1.]:
			oval(Vector3(.951,.778,.244*s),Vector3(.099,.109,.072),coat.darkened(.34))
			oval(Vector3(1.203,.633,.257*s),Vector3(.051,.05,.042),DARK)
			oval(Vector3(1.398,.473,.123*s),Vector3(.173,.118,.142),coat.lightened(.216))
		oval(Vector3(1.514,.579,0.),Vector3(.086,.069,.119),DARK)
		var pivot:=Vector3(.711,.554,0.)
		for i in range(start,points.size()):
			var offset:=(points[i]-pivot).rotated(Vector3.BACK,.096 if v==0 else -.353)
			points[i]=pivot+offset.rotated(Vector3.UP,.085 if v==0 else -.18)
