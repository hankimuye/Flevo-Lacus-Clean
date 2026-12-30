extends Node3D
## A short, illustrative stretch of quay, not a works drawing.
const Parts=preload("res://scripts/servicehaven_06X1.gd").Works
var pontoon:=Node3D.new()
var crane:=MeshInstance3D.new()
var wall:=MeshInstance3D.new()
var opening:=0.

func install()->void:
	position=Vector3(230.,0.,175.)
	rotation.y=atan2(13.,78.)
	# Z increases towards the channel. Advance the floating crane along
	# the quay and stack sheets behind it.
	var steel:=Parts.new()
	steel.block(Vector3(36.,0.,2.4),36.,.46,-4.,4.6,steel.DARK)
	for i in 72:
		steel.block(Vector3(.36+i,0.,2.91),.26,.25,-3.,4.6,steel.ROOF)
	steel.block(Vector3(36.,0.,2.1),36.,1.14,4.6,5.,steel.LIMESTONE)
	wall.mesh=steel.mesh()
	wall.position.x=37.
	add_child(wall)
	add_child(pontoon)
	var deck:=MeshInstance3D.new()
	deck.mesh=Parts.new().deck()
	deck.scale=Vector3(.47,.51,.53)
	pontoon.add_child(deck)
	crane.mesh=Parts.new().crane()
	crane.position=Vector3(3.,1.89,0.)
	crane.scale=Vector3(.385,.40,.385)
	pontoon.add_child(crane)
	var ram:=Parts.new()
	ram.block(Vector3(0.,0.,29.),1.,.80,-1.,19.,ram.AMBER)
	ram.block(Vector3(0.,0.,29.),2.1,1.44,11.,16.,ram.SIGNAL)
	var guide:=MeshInstance3D.new()
	guide.mesh=ram.mesh()
	crane.add_child(guide)

func refresh(year:float,seconds:float)->void:
	opening=smoothstep(2028.42,2028.7,year)*(1.-smoothstep(2029.77,2030.,year))
	var progress:=smoothstep(2028.72,2029.79,year)
	var run:=smoothstep(2028.74,2029.7,year)
	pontoon.visible=opening>.001
	pontoon.position=Vector3(36.+68.*run,0.,14.4)
	pontoon.scale=Vector3.ONE*maxf(.001,opening)
	crane.rotation.y=PI+.062*sin(4.2*seconds)
	wall.visible=progress>.001
	wall.scale.x=maxf(.001,progress)
