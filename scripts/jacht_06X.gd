extends "res://scripts/bakens_06O.gd".Mason
## Anonymous contemporary hulls. Local bow +X, deck level above Y=0.
## The rig stays furled while moored. Colour and scale are illustrative.
const CREAM:=Color("faf4df")
const WHITE:=Color("f7faf6")
const GLASS:=Color("304d61")
const TEAK:=Color("c38b52")
const STEEL:=Color("cbdee0")
const HULLS:=[Color("f5f2e5"),Color("eae9d9"),Color("e7eee8"),Color("203e60"),Color("1c696f"),Color("813d32")]
const SAILS:=[Color("183349"),Color("ac4832"),Color("186a83"),Color("318da6"),Color("224977"),Color("d8b576")]

func build(kind:int,paint:int)->ArrayMesh:
	var sail:=kind<3
	var colour:Color=HULLS[paint]
	var canvas:Color=SAILS[(paint+kind)%6]
	var sport:=kind==4
	_hull(sail,colour,canvas,.68 if sport else .94)
	if sail:
		_cabin(.25,1.96,.97,.94,1.43)
		# Mast, two stays, spreaders and the secured boom.
		var peak:=Vector3(1.,11.1+kind*1.35,0.)
		var boom:=Vector3(1.,2.55,0.)
		pole(Vector3(1.,1.4,0.),peak,.093,STEEL)
		pole(peak,E*4.86+U*1.14,.033,STEEL)
		pole(peak,-E*4.74+U*1.06,.029,STEEL)
		for side:float in [-1.,1.]:
			var end:=Vector3(1.,6.76,side*1.12)
			pole(Vector3(1.,6.76,0.),end,.045,WHITE)
			pole(peak,end,.029,STEEL)
			pole(end,E*.64+U*.98+S*side*1.48,.027,STEEL)
		pole(boom-E*.08,boom-E*4.52,.18,canvas)
		pole(boom-U*.17,boom-E*4.54-U*.17,.051,STEEL)
		block(-E*2.85,1.13,1.08,.96,1.06,TEAK)
		block(-E*2.80,.82,.65,1.06,1.09,GLASS)
		if kind==1:block(-E*2.,.57,1.03,1.53,1.68,canvas)
	elif sport:
		block(-E*1.4,2.38,1.07,.69,.78,canvas)
		block(E*.63,.15,1.04,.78,1.35,GLASS)
		block(E*.63,.18,1.06,1.35,1.44,STEEL)
		for side:float in [-1.,1.]:block(-E*1.38+S*.97*side,2.,.2,.78,1.09,CREAM)
	else:
		_cabin(-.37,2.93,1.18,.94,2.17)
		_cabin(.64,1.33,.96,2.17,3.04)
		block(-E*3.86,.55,1.05,.98,1.1,TEAK)
		pole(E*.05+U*3.02,E*.05+U*4.16,.09,STEEL)
		block(E*.05,.29,.12,3.88,4.12,WHITE)
	return mesh()

func _cabin(x:float,half_x:float,half_z:float,bottom:float,top:float)->void:
	var c:=E*x
	var belt:=lerpf(bottom,top,.36)
	block(c,half_x,half_z,bottom,belt,CREAM)
	block(c,half_x-.05,half_z-.04,belt,top-.10,GLASS)
	block(c,half_x,half_z,top-.1,top,WHITE)
	block(c+E*half_x*.36,.31,.43,top,top+.035,GLASS)
	for side:float in [-1.,1.]:
		for i in 3:
			block(c+E*half_x*(i-1.)*.64+S*side*(half_z-.03),.048,.035,belt,top,WHITE)

func _hull(sail:bool,tint:Color,stripe:Color,freeboard:float)->void:
	var stations:=[Vector3(-5.,.97,.1),Vector3(-3.75,1.42,.03),Vector3(-1.,1.62,0.),
		Vector3(1.37,1.54,.02),Vector3(3.43,.95,.1),Vector3(4.96,.038,.29)]
	if not sail:
		stations[0]=Vector3(-5.,1.42,.0)
		stations[1]=Vector3(-3.75,1.57,.0)
	var paints:=[GLASS,tint,stripe,CREAM,TEAK,CREAM]
	for side:float in [-1.,1.]:
		var last:=PackedVector3Array()
		for q:Vector3 in stations:
			var rim:=E*q.x+U*(q.z+freeboard)
			var width:=S*side*q.y
			var edge:=PackedVector3Array([E*q.x+width*.73-U*.81,E*q.x+width*.92+U*.08,
				rim+width-U*.3,rim+width-U*.18,rim+width,rim+width*.78,rim])
			if not last.is_empty():
				for i in paints.size():
					quad(last[i],edge[i],edge[i+1],last[i+1],S*side if i<4 else U,paints[i])
			if q.x==-5. or q.x>4.9:
				for i in 4:
					var v:=edge[i]
					var w:=edge[i+1]
					quad(v,w,Vector3(w.x,w.y,0.),Vector3(v.x,v.y,0.),E*signf(q.x),paints[i])
			last=edge
