extends "res://scripts/bakens_06O.gd".Mason
## Staversekade 1, zomerbeeld voor de kaart van nu. Twee BAG-contouren
## met één doorlopend terras. Maten en dakhelling benaderd uit de lokale
## 3DBAG-laag, inrichting schematisch. +X langs de gevel, +Z naar het meer.
## https://hetstrandpaviljoenurk.nl/
## https://kontent-structures.com/nl/projecten/terrasoverkapping-strandpaviljoen-urk/
const Bouwer=preload("res://scripts/bakens_06O.gd").Mason
const ZAAL:=Vector2(134.65,248.25)
const DOUCHES:=Vector2(126.10,258.85)
const DEK:=3.30
const ROEST:=Color("c35e31")
const STAAL:=Color("303d44")
const RUIT:=Color("7eb0bc")
const BETON:=Color("eee1bf")

func _zaal()->void:
	# De hoge rand van het lessenaarsdak staat boven de glazen pui.
	block(.95*S,5.,4.05,DEK,6.20,ROEST)
	for signum:float in [-1.,1.]:
		var rand:=5.*signum*E
		face(rand+6.20*U-3.1*S,rand+6.20*U+5.*S,rand+7.92*U+5.*S,rand,ROEST)
		for z:float in [-.95,2.1]:
			var p:=rand*1.003+S*z+DEK*U
			panel(p,signum*E,.66,2.7,STAAL)
			panel(p+signum*.04*E+.08*U,signum*E,.52,2.44,RUIT)
	var laag:=6.16*U-3.30*S
	var hoog:=7.97*U+5.23*S
	var span:=5.16*E
	quad(laag-span,laag+span,hoog+span,hoog-span,U,Color("9d4529"))
	for i in range(-4,5):
		var rib:=i*1.12*E
		pole(laag+rib,hoog+rib,.055,ROEST)
	block(5.*S,5.,.04,6.20,7.92,ROEST)
	panel(5.06*S+DEK*U,S,4.76,3.8,STAAL)
	for i in 6:
		var voet:=5.1*S+(i-2.5)*1.54*E+(DEK+.08)*U
		panel(voet,S,.68,3.5,RUIT)
		panel(voet+.02*S,S,.68,.72,Color("497480"))
	panel(-3.13*S+DEK*U,-S,1.3,2.6,STAAL)
	for x:float in [-.57,.57]:
		panel(-3.16*S+(DEK+.13)*U+x*E,-S,.49,2.25,RUIT)

func _parasol(p:Vector3)->void:
	block(p,.83,.66,.72,.84,Color("b07649"))
	pole(p,p+2.95*U,.09,STAAL)
	for x:float in [-1.17,1.17]:
		block(p+x*E,.25,.6,.1,.56,Color("966a46"))
	# Licht en schaduw tussen de banen van het doek.
	for i in 8:
		var a:=p+2.25*U+1.98*E.rotated(U,i*TAU/8.)
		var b:=p+2.25*U+1.98*E.rotated(U,(i+1)*TAU/8.)
		face(a,b,p+2.95*U,U,Color("fff9e6") if i%2 else Color("e1dabe"))
		quad(a,b,b-.17*U,a-.17*U,a+b-2.*p,Color("fbf6db"))

func _terras()->void:
	block(5.2*S,5.1,10.3,DEK-.39,DEK-.06,ROEST)
	block(5.2*S,5.,10.2,DEK-.06,DEK,Color("c69b6b"))
	# Open balustrade en vlaggen aan de strandzijde.
	for signum:float in [-1.,1.]:
		var x:=4.92*signum
		for i in 6:
			block(x*E+(5.2+2.*i)*S,.06,.06,DEK,DEK+1.32,STAAL)
		block(x*E+10.2*S,.07,5.05,DEK+1.2,DEK+1.33,STAAL)
		for z:float in [7.6,12.58]:_parasol(x*.50*E+z*S+DEK*U)
		var hoek:=x*E+15.2*S
		pole(hoek+DEK*U,hoek+8.45*U,.075,BETON)
		var top:=hoek+8.36*U
		var punt:=top+1.36*E-.32*S-.20*U
		quad(top,punt,punt-.98*U,top-.98*U,S,Color("f7f5e9") if signum>0. else Color("457798"))
	for i in range(-2,3):
		block(i*1.64*E+15.2*S,.06,.06,DEK,DEK+1.32,STAAL)
	block(15.2*S,4.95,.07,DEK+1.2,DEK+1.33,STAAL)

func _strandtrap()->void:
	var bordes:=-5.12*E+4.1*S
	for i in 16:
		var y:=DEK-i*.22
		block(bordes-(i+.5)*.34*E,.17,.8,y-.26,y,Color("bd875d"))
	for z:float in [-.76,.76]:
		var rand:=bordes+z*S+DEK*U
		var onder:=rand-5.3*E-3.42*U
		pole(rand,rand+U,.065,STAAL)
		pole(onder,onder+U,.065,STAAL)
		pole(rand+U,onder+U,.08,STAAL)
		pole(rand-.18*U,onder-.18*U,.13,STAAL)

func _onderbouw()->void:
	block(Vector3.ZERO,4.96,5.,-1.,DEK-.39,Color("58473d"))
	block(13.64*S,4.89,1.78,-1.,DEK-.39,BETON)
	for signum:float in [-1.,1.]:
		var rand:=4.78*signum*E
		for i in range(-9,10):
			panel(signum*4.97*E+i*.5*S-.46*U,signum*E,.055,3.3,Color("392f2a"))
		panel(signum*4.99*E+3.1*S-.3*U,signum*E,.77,2.6,STAAL)
		for z:float in [7.,11.,15.2]:
			block(rand+z*S,.22,.22,-1.,DEK-.39,BETON)
		panel(4.92*signum*E+13.55*S-.55*U,signum*E,.64,2.76,STAAL)
	# De gekleurde douchewand wordt met enkele golven aangeduid.
	for i in 24:
		var x:=-4.8+.4*i
		var a:=x*E+15.45*S
		var b:=a+.4*E
		var h:=1.22+.52*sin(x*1.6)
		var k:=1.22+.52*sin((x+.4)*1.6)
		quad(a-U,b-U,b+k*U,a+h*U,S,Color("74b4aa"))
		quad(a+h*U,b+k*U,b+(k+.46)*U,a+(h+.46)*U,S,Color("df8f6d"))

func append_to(batch:Bouwer,base:float)->void:
	_onderbouw()
	_terras()
	_strandtrap()
	_zaal()
	var as_zee:=(DOUCHES-ZAAL).normalized()
	var richting:=Basis(U,atan2(as_zee.x,as_zee.y)).scaled(Vector3(1.,2.,1.))
	var wereld:=Transform3D(richting,Vector3(ZAAL.x,base,ZAAL.y))
	batch.points.append_array(wereld*points)
	batch.colours.append_array(colours)
