extends "res://scripts/afslag_06V.gd".Industry
## Quay chronology and plan evidence in design/Haven_06W.md.
## Length along local X. Separate meshes keep the long hall intact while
## the two additions rise, and while the wider stem is being reclaimed.
const PAVING:=Color("ab9f88")
const BROWN:=Color("956047")
const ZINC:=Color("849297")

func _doors(x:float,z:float,count:int,side:float,trim:Color)->void:
	var n:=S*side
	for i in count:
		var p:=E*((2.*i+1.-count)*x/count)+n*(z+.03)
		panel(p,n,2.34,4.1,SHADE)
		panel(p+n*.05+U*.27,n,2.03,3.67,trim)
		panel(p+n*.10+U*2.5,n,1.87,.78,ICE)
		block(p+E*2.46,.13,.12,0.,4.47,WHITE)
	block(n*(z+.89),x,1.01,4.26,4.5,SLATE)
	block(n*(z+1.9),x,.1,4.12,4.56,WHITE)

func _clerestory(c:Vector3,x:float,z:float)->void:
	var top:=c+U*8.45
	var dx:=E*(x+.21)
	for side:float in [-1.,1.]:
		var edge:=c+S*side*z+U*5.63
		quad(edge-dx,edge+dx,top+dx,top-dx,U,ZINC)
		var end:=c+E*side*x
		face(end+U*5.6-S*z,end+U*5.6+S*z,end+U*8.45,E*side,WHITE)
		panel(end+E*side*.05+U*5.93,E*side,z*.52,.86,GLASS)
		for i in 12:
			var q:=edge+E*((i-5.5)*x/6.)
			pole(q,q+(top-edge),.085,METAL)
	block(c,x-.75,1.09,8.,8.74,GLASS)
	block(c,x-.59,.95,8.74,8.94,ICE)

func first_hall()->ArrayMesh:
	block(Vector3.ZERO,52.4,19.2,-5.,0.,PAVING)
	block(Vector3.ZERO,52.,17.,0.,5.64,WHITE)
	block(Vector3.ZERO,52.06,17.06,0.,.66,BROWN)
	for side:float in [-1.,1.]:
		_clerestory(S*8.5*side,52.,8.5)
		_doors(51.9,17.,12,side,COLD)
		for i in 4:
			var p:=E*52.1*side+S*(i-1.5)*8.4
			panel(p+U*1.5,E*side,3.,2.26,GLASS)
			panel(p+U*1.5+E*side*.04,E*side,.12,2.26,WHITE)
	return mesh()

func offices()->ArrayMesh:
	# About 900 m², on the same axis. Upper floor faces the water.
	block(Vector3.ZERO,12.5,18.85,-5.,0.,PAVING)
	block(Vector3.ZERO,12.45,18.,0.,6.,BROWN)
	block(Vector3.ZERO,12.55,18.07,6.,6.48,ROOF)
	for side:float in [-1.,1.]:
		_doors(12.3,18.,3,side,COLD)
		var c:=S*11.8*side
		block(c,12.39,6.,6.42,9.5,WHITE)
		block(c,12.64,6.2,9.5,9.89,ZINC)
		for i in 6:
			panel(c+E*(i-2.5)*4.+S*6.05*side+U*7.,S*side,1.71,1.62,GLASS)
		panel(c+E*12.45+U*7.,E,4.98,1.62,GLASS)
	for i in 3:block(E*(i-1.)*7.,1.18,4.8,6.47,6.81,ICE)
	return mesh()

func cross_hall()->ArrayMesh:
	# The longer frontage with the loading canopy faces the paved yard.
	block(Vector3.ZERO,43.,17.8,-5.,0.,PAVING)
	block(Vector3.ZERO,42.65,16.,0.,7.5,WHITE)
	block(Vector3.ZERO,42.71,16.1,0.,1.1,BROWN)
	block(Vector3.ZERO,42.85,16.2,6.62,7.53,COLD)
	block(Vector3.ZERO,43.,16.5,7.52,7.89,Color("adbabd"))
	for side:float in [-1.,1.]:
		_doors(40.,16.,10,side,ROOF)
		panel(E*42.7*side+U*2.1,E*side,13.,2.2,GLASS)
		for i in 4:
			var q:=S*7.6*side+E*(i-1.5)*20.
			block(q,8.,1.75,7.89,8.32,ZINC)
			block(q,7.7,1.5,8.32,8.41,ICE)
	for i in 4:
		var p:=E*(i-1.5)*4.6
		block(p,1.85,1.89,7.89,9.,WHITE)
		tube([Vector4(p.x,9.,0.,1.3),Vector4(p.x,9.31,0.,1.3)],SLATE,8)
	return mesh()

func corner()->ArrayMesh:
	# Local south-quay axes. The dark return fills the space between
	# the east face of the 1974 offices and the south end of the new
	# hall. A small overlap at both joins avoids a seam at low angles.
	# This is one exterior envelope. No interior route is assumed.
	var c:=Vector3.ZERO
	var roof:=Color("63737a")
	block(c,20.58,18.65,-5.,-.02,PAVING)
	block(c,20.55,18.63,-.1,6.02,BROWN)
	block(c,20.61,18.69,.01,.67,SLATE)
	block(c,20.67,18.76,5.85,6.29,roof)
	# Continue the rhythm of the southern elevation around the corner.
	_doors(20.36,18.63,5,1.,COLD)
	block(S*18.73,20.67,.11,5.91,6.41,METAL)
	block(E*20.64,.12,18.74,5.91,6.41,METAL)
	for i in 6:
		var p:=E*20.63+S*(i-2.5)*5.86
		panel(p+U*2.73,E,2.54,1.68,GLASS)
		panel(p+U*2.73+E*.04,E,.09,1.68,WHITE)
	# Subtle roof seams, distinct from the two higher, light roofs.
	for i in 5:
		block(E*(i-2.)*6.9,.07,18.52,6.29,6.38,ROOF)
	return mesh()

func terminal()->ArrayMesh:
	# Small IJsselmeer auction with an upper dining floor. Its footprint
	# is anchored to the west end, separate from the former cross hall.
	block(Vector3.ZERO,15.9,17.1,-5.,0.,PAVING)
	block(Vector3.ZERO,15.2,15.6,0.,5.,BROWN)
	_doors(15.,15.6,4,1.,COLD)
	block(Vector3.ZERO,15.45,15.93,4.97,8.51,WHITE)
	for side:float in [-1.,1.]:
		for j in 7:
			panel(S*16.*side+E*4.32*(j-3)+U*5.67,S*side,1.92,2.23,GLASS)
			panel(E*15.52*side+S*4.32*(j-3)+U*5.67,E*side,1.92,2.23,GLASS)
		var c:=S*7.97*side
		var dx:=E*15.8
		for sign_z:float in [-1.,1.]:
			var edge:=c+S*8.03*sign_z+U*8.47
			var top:=c+U*11.75
			quad(edge-dx,edge+dx,top+dx,top-dx,U,SLATE)
			var end:=c+E*15.45*sign_z
			face(end+U*8.45+S*8.,end+U*8.45-S*8.,end+U*11.75,E*sign_z,WHITE)
	return mesh()

func surface()->ArrayMesh:
	block(Vector3.ZERO,29.6,44.8,-5.,0.,PAVING)
	for i in 9:
		block(E*13.+S*(i-4.)*9.,14.,.12,.02,.065,WHITE)
	for i in 6:
		var p:=-E*28.7+S*(i-2.5)*16.8
		block(p,.44,.44,0.,1.1,SLATE)
		block(p,.51,.51,1.1,1.36,Color("dbac47"))
	return mesh()

func shoring()->ArrayMesh:
	# Unit length along X, scaled to the current edge of the fill.
	block(Vector3.ZERO,.5,1.27,-4.,1.92,FOOT)
	block(Vector3.ZERO,.5,1.37,1.92,2.36,LIMESTONE)
	return mesh()

func south_block()->ArrayMesh:
	# BAG 0184100000001698 and 0184100000001695, both dated 2001.
	# Two small neighbours east of the auction. No auction activity here.
	for j in 2:
		var c:=E*(j*27.)
		var wall:=BROWN if j==0 else WHITE
		var roof:=SLATE if j==0 else ROOF
		var h:=8.2 if j==0 else 6.1
		block(c,10.44,9.9,-5.,0.,PAVING)
		block(c,10.22,9.43,0.,h,wall)
		for side:float in [-1.,1.]:
			var end:=c+E*side*10.22+U*h
			face(end-S*9.43,end+S*9.43,end+U*2.52,E*side,wall)
			var top:=c+U*(h+2.52)
			var edge:=c+S*9.8*side+U*(h-.06)
			var dx:=E*10.48
			quad(top-dx,top+dx,edge+dx,edge-dx,U,roof)
			for i in 4:
				var p:=c+S*side*9.49+E*(i-1.5)*5.
				panel(p+U*.66,side*S,1.81,2.82,GLASS)
				panel(p+U*(h-2.48),side*S,1.81,1.58,GLASS)
		block(c+S*10.,10.38,1.,3.63,3.99,WHITE)
	return mesh()
