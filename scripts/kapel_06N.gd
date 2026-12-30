extends RefCounted
## Early Ens on the Zuidpunt. The short nave and three-sided east end
## follow the early phases described by Flevoland Erfgoed, Kerkruïne.
## Dimensions, heights, openings and roof treatment are illustrative.
## Ground Y=0, east +X, south +Z. The terrain provides the sandy rise.
const Hut=preload("res://scripts/hut_06G.gd")

static func build()->ArrayMesh:
	var s:=Chapel.new()
	s.nave()
	s.choir()
	return s.mesh()

class Chapel:
	extends Hut.Builder
	const STONE:=Color("e6c18f")
	const BRICK:=Color("c4734b")
	const SLATE:=Color("485767")
	const GLASS:=Color("283849")
	const UP:=Vector3.UP

	func wall(a:Vector3,b:Vector3,n:Vector3,h:float)->void:
		var sill:=UP*.42
		var trim:=UP*(h-.24)
		var top:=UP*h
		quad(a,b,b+sill,a+sill,n,BRICK.darkened(.23))
		quad(a+sill,b+sill,b+trim,a+trim,n,BRICK)
		quad(a+trim,b+trim,b+top,a+top,n,STONE)

	func opening(base:Vector3,n:Vector3,door:bool=false)->void:
		var span:=n.cross(UP)
		var w:=.82 if door else .36
		var top:=base+UP*(2.15 if door else 1.58)
		var peak:=top+UP*(.8 if door else .65)
		var tint:=BARK if door else GLASS
		var p:=base+n*.035
		var q:=top+n*.035
		quad(p-span*w,p+span*w,q+span*w,q-span*w,n,tint)
		face(q-span*w,q+span*w,peak+n*.035,n,tint)
		for side:float in [-1.,1.]:
			var inner:=span*w*side
			var outer:=span*(w+.17)*side
			quad(p+inner,p+outer,q+outer,q+inner,n,STONE)
			quad(q+inner,q+outer,peak+n*.035+UP*.24,peak+n*.035,n,STONE)

	func nave()->void:
		var west:=Vector3.LEFT*8.
		var east:=Vector3.RIGHT*2.25
		var half:=Vector3.BACK*3.7
		var rise:=UP*4.9
		var peak:=UP*8.95
		for side:float in [-1.,1.]:
			var n:=Vector3.BACK*side
			var offset:=half*side
			wall(west+offset,east+offset,n,4.9)
			for x:float in [-5.97,-2.87,.23]:
				opening(offset+Vector3.RIGHT*x+UP*1.57,n)
			var gable:=east if side>0. else west
			wall(gable-half,gable+half,Vector3.RIGHT*side,4.9)
			face(gable-half+rise,gable+half+rise,gable+peak,Vector3.RIGHT*side,BRICK)
			var eave:=offset+n*.26+rise-UP*.285
			var a:=west-Vector3.RIGHT*.18
			var b:=east+Vector3.RIGHT*.18
			quad(a+eave,b+eave,b+peak,a+peak,UP,SLATE)
			pole(a+eave,a+peak,.12,STONE)
		opening(west,Vector3.LEFT,true)
		opening(west+UP*4.52,Vector3.LEFT)
		pole(west+peak,east+peak,.13,SLATE.lightened(.18))
		var cross_base:=west+peak+Vector3.RIGHT*.23
		pole(cross_base,cross_base+UP*1.58,.10,BARK)
		pole(cross_base+UP*1.04-Vector3.BACK*.51,cross_base+UP*1.04+Vector3.BACK*.51,.087,BARK)

	func choir()->void:
		# Three sides of a regular octagon meet two straight bays.
		var centre:=Vector3.RIGHT*5.2
		var peak:=centre+UP*7.25
		var width:=2.8
		var corner:=tan(PI/8.)
		var end:=[Vector3(corner,0.,-1.),Vector3(1.,0.,-corner),
			Vector3(1.,0.,corner),Vector3(corner,0.,1.)]
		for i in 3:
			var a:Vector3=end[i]
			var b:Vector3=end[i+1]
			var n:=(a+b).normalized()
			wall(centre+a*width,centre+b*width,n,4.45)
			opening(centre+(a+b)*width*.5+UP*1.46,n)
			face(centre+a*3.02+UP*4.23,centre+b*3.02+UP*4.23,peak,UP,SLATE)
		for side:float in [-1.,1.]:
			var n:=Vector3.BACK*side
			var a:=Vector3.RIGHT*2.25
			var b:=centre+Vector3.RIGHT*corner*width
			wall(a+n*width,b+n*width,n,4.45)
			opening((a+b)*.5+n*width+UP*1.46,n)
			var eave:=n*3.02+UP*4.23
			quad(a+eave,centre+Vector3.RIGHT*corner*3.02+eave,peak,a+UP*7.25,UP,SLATE)
