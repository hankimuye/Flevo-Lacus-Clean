extends RefCounted
## Anonymous neighbours for the 1830s house gathering. Standing height
## about one, facing east. Clothing and poses are illustrative.
const People=preload("res://scripts/mensen_06G.gd")

static func build(kind:int)->ArrayMesh:
	var person:=Neighbour.new()
	person.dress(posmod(kind,4))
	for i in person.points.size():person.points[i]*=.96
	return person.mesh()

class Neighbour:
	extends People.Figure
	const LINEN:=Color("fff2d8")
	const DARK:=Color("212934")

	func dress(k:int)->void:
		var skirt:=k>=2
		var cloth:Color=[DARK,Color("74624e"),Color("c38938"),Color("758892")][k]
		coat=[Color("2c3541"),Color("617b84"),Color("383544"),Color("623a34")][k]
		skin=[Color("dc9668"),Color("ce8657"),Color("e3aa7e"),Color("cc8e64")][k]
		hair=Color("503124")
		for s:float in [-1.,1.]:
			var x:=s*(.077 if k%2 else .034)
			var z:=s*.071
			form([Vector4(x+.038,0.,.09,.049),Vector4(x,.063,.055,.046)],LEATHER,z)
			if not skirt:
				tube([Vector4(x,.046,z,.044),Vector4(x*.57+.02,.27,z,.058),
					Vector4(0.,.48,z,.083)],cloth)
			var elbow:=Vector4(.023,.582,.172*s,.045)
			var hand:=Vector4(.105,.434,.155*s,.036)
			if skirt:hand=Vector4(.18,.54+.031*s,.035*s,.035)
			elif s>0.:hand=Vector4(.228,.65 if k==0 else .55,.114,.04)
			tube([Vector4(.003,.736,.125*s,.06),elbow,elbow.lerp(hand,.83)],coat)
			tube([elbow.lerp(hand,.8),hand],skin)
		form([Vector4(-.008,.468 if skirt else (.426 if k else .314),.131,.17),
			Vector4(0.,.56,.108,.13),Vector4(.01,.741,.118,.161),Vector4(.011,.797,.068,.09)],coat)
		form([Vector4(.018,.773,.11,.118),Vector4(.026,.835,.067,.07)],LINEN if k!=1 else Color("9e4a34"))
		head(.03,.819,1 if k==1 else 2)
		if skirt:
			form([Vector4(-.016,.085,.192,.222),Vector4(0.,.53,.116,.144)],DARK)
			form([Vector4(.116,.118,.073,.155),Vector4(.101,.546,.033,.11)],cloth)
			form([Vector4(.017,.534,.133,.147),Vector4(.014,.571,.121,.139)],cloth)
			form([Vector4(-.041,.852,.085,.107),Vector4(.005,.93,.119,.123),
				Vector4(.003,1.012,.094,.111),Vector4(-.024,1.042,.051,.072)],LINEN)
			for s:float in [-1.,1.]:
				form([Vector4(.034,.851,.05,.027),Vector4(.03,.951,.065,.035)],LINEN,s*.091)
		else:
			form([Vector4(.017,.922,.111,.103),Vector4(.013,.979,.12,.111),
				Vector4(-.018,1.035,.087,.09)],DARK if k==0 else Color("754637"))
			if k==0:form([Vector4(.108,.928,.079,.098),Vector4(.097,.95,.081,.096)],DARK)
			else:form([Vector4(0.,.53,.13,.151),Vector4(0.,.568,.118,.147)],LEATHER)
