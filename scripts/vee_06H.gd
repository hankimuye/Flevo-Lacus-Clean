extends RefCounted
## Low-poly domestic animals facing +X. One unit is a standing person's
## height. Coat colours and the relative ages illustrate a possible herd.
const Form=preload("res://scripts/fauna_vorm_06F.gd")

static func build(kind:int)->ArrayMesh:
	var stock:=Stock.new()
	if kind==2:stock.pig()
	else:stock.cattle(kind==1)
	return stock.mesh()

class Stock:
	extends Form.Sculpt
	const DARK:=Color("31201b")
	const HORN:=Color("f8dfaf")
	const SAND:=Color("e1b580")
	const EAR:=Color("ba7155")

	func leg(hind:bool,s:float,x:float,z:float,h:float,step:float,thick:float)->void:
		var knee:=x+.28*step+h*(.12 if hind else -.045)
		var hock:=x+.58*step+h*(-.095 if hind else .008)
		var foot:=x+step
		z*=s
		tube([Vector4(x,h,z*.75,thick),Vector4(knee,h*.65,z,thick*.68),
			Vector4(hock,h*.37,z,thick*.36),Vector4(foot,h*.157,z,thick*.27),
			Vector4(foot,h*.082,z,thick*.31)],coat.darkened(.16),6)
		tube([Vector4(foot,h*.12,z,thick*.29),Vector4(foot+thick*.115,h*.043,z,thick*.41),
			Vector4(foot+thick*.115,0.,z,thick*.41)],DARK,6)

	# Broad grazing muzzle, pronounced withers and a tufted tail.
	func cattle(calf:bool)->void:
		coat=Color("da9254") if calf else Color("a34c29")
		torso([Vector4(-.613,.474,.636,.066),Vector4(-.552,.401,.713,.152),
			Vector4(-.436,.376,.736,.178),Vector4(-.325,.395,.714,.159),
			Vector4(-.121,.335,.695,.178),Vector4(.054,.346,.724,.168),
			Vector4(.2,.379,.754,.145),Vector4(.286,.425,.653,.109)],coat)
		tube([Vector4(-.547,.688,0.,.042),Vector4(-.628,.595,.018,.022),
			Vector4(-.651,.369,.03,.019),Vector4(-.712,.289,.086,.016)],coat,5)
		tube([Vector4(-.699,.307,.077,.016),Vector4(-.72,.23,.106,.039),
			Vector4(-.709,.156,.116,.007)],DARK,5)
		for s:float in [-1.,1.]:
			leg(true,s,-.47,.105,.549,s*.063-.033,.108)
			leg(false,s,.161,.1,.547,-s*.039+.016,.093)
		var neck:=points.size()
		torso([Vector4(.116,.382,.683,.113),Vector4(.239,.358,.738,.117),
			Vector4(.373,.396,.716,.096),Vector4(.498,.517,.739,.088)],coat.darkened(.12))
		torso([Vector4(.409,.581,.734,.059),Vector4(.489,.515,.788,.115),
			Vector4(.568,.509,.747,.109),Vector4(.617,.486,.675,.083),
			Vector4(.687,.472,.597,.069)],coat)
		torso([Vector4(.635,.468,.62,.079),Vector4(.706,.463,.596,.086),
			Vector4(.735,.485,.56,.056)],SAND)
		torso([Vector4(.684,.504,.611,.076),Vector4(.743,.492,.579,.071),
			Vector4(.755,.509,.562,.055)],DARK)
		for s:float in [-1.,1.]:
			tube([Vector4(.474,.697,.065*s,.03),Vector4(.441,.701,.146*s,.049),
				Vector4(.407,.725,.216*s,.008)],coat.darkened(.26),5)
			face(Vector3(.491,.684,.122*s),Vector3(.456,.733,.131*s),
				Vector3(.418,.725,.205*s),Vector3.RIGHT,EAR)
			var eye:=Vector3(.571,.644,.113*s)
			face(eye+Vector3(-.021,.001,0.),eye+Vector3(.02,.012,-.009*s),
				eye+Vector3(.007,-.021,.002*s),Vector3.BACK*s,DARK)
			if not calf:
				tube([Vector4(.496,.747,.055*s,.041),Vector4(.53,.775,.162*s,.036),
					Vector4(.594,.82,.238*s,.025),Vector4(.661,.886,.246*s,.004)],HORN)
		var pivot:=Vector3(.196,.538,0.)
		for i in points.size():
			var p:=points[i]
			if i>=neck:
				p=pivot+(p-pivot).rotated(Vector3.BACK,.209 if calf else -.21)
				p=pivot+(p-pivot).rotated(Vector3.UP,.23 if calf else -.097)
			if calf:
				p*=Vector3(.586,.6,.629)
				p.y+=minf(.079,p.y*.46)
			points[i]=p

	func pig()->void:
		coat=Color("694034")
		torso([Vector4(-.399,.24,.317,.057),Vector4(-.344,.193,.374,.108),
			Vector4(-.219,.173,.405,.123),Vector4(-.055,.158,.428,.14),
			Vector4(.074,.18,.413,.13),Vector4(.174,.186,.388,.118),
			Vector4(.258,.149,.346,.1),Vector4(.343,.134,.261,.069),
			Vector4(.421,.123,.216,.047)],coat)
		# A bristled nape, forward-facing ears, long snout and mobile tail.
		for i in 8:
			var x:=-.174+.042*i
			var h:=.443-.55*pow(x+.036,2)
			face(Vector3(x-.045,h,.008),Vector3(x-.015,h-.063,-.028),
				Vector3(x+.034,h-.05,.026),Vector3.UP,DARK)
		torso([Vector4(.381,.115,.221,.055),Vector4(.444,.118,.218,.055),
			Vector4(.455,.133,.206,.049)],Color("bf8167"))
		tube([Vector4(-.366,.318,0.,.014),Vector4(-.414,.342,.023,.013),
			Vector4(-.453,.391,.019,.012),Vector4(-.461,.382,.043,.01),
			Vector4(-.457,.319,.051,.003)],coat,5)
		for s:float in [-1.,1.]:
			leg(true,s,-.278,.081,.271,s*.033-.014,.071)
			leg(false,s,.131,.078,.256,-s*.036+.005,.066)
			tube([Vector4(.188,.324,.066*s,.043),Vector4(.207,.383,.089*s,.046),
				Vector4(.234,.448,.123*s,.005)],coat.darkened(.23),5)
			face(Vector3(.254,.367,.085*s),Vector3(.224,.36,.129*s),
				Vector3(.236,.444,.12*s),Vector3.RIGHT,EAR)
			face(Vector3(.263,.267,.099*s),Vector3(.298,.274,.087*s),
				Vector3(.281,.247,.097*s),Vector3.BACK*s,DARK)
