extends Node3D
## Two figures share a world-space hand target as the pouch changes hands.
const Kit=preload("res://scripts/pacht_06L.gd")
var limbs:Array[MeshInstance3D]=[]
var arms:Array[MeshInstance3D]=[]
var hands:Array[MeshInstance3D]=[]
var body:MeshInstance3D

func _make(mesh:ArrayMesh)->MeshInstance3D:
	var item:=MeshInstance3D.new()
	item.mesh=mesh
	item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(item)
	return item

func build(visitor:bool)->void:
	body=_make(Kit.torso(visitor))
	var leg:=Kit.leg()
	var sleeve:=Kit.sleeve(visitor)
	var fingers:=Kit.hand()
	for i in 2:
		limbs.append(_make(leg))
		arms.append(_make(sleeve))
		arms.append(_make(sleeve))
		hands.append(_make(fingers))

func _segment(item:MeshInstance3D,a:Vector3,b:Vector3)->void:
	var u:=(b-a).normalized()
	var v:=Vector3.BACK.cross(u).normalized()
	item.transform=Transform3D(Basis((b-a)/.30,v,u.cross(v)),a)

func pose(steps:float,stride:float,reach:float,target:Vector3)->void:
	var sway:=sin(steps)*stride
	var lift:=absf(sway)*.017
	body.position.y=lift
	for i in 2:
		var side:=1. if i else -1.
		limbs[i].position=Vector3(0.,.45+.045*stride*maxf(0.,side*cos(steps)),side*.073)
		limbs[i].rotation.z=side*sway*.42
		var shoulder:=Vector3(0.,.72+lift,.159*side)
		var rest:=Vector3(.134-sway*.156*side,.319+lift,.157*side)
		var hand:=rest.lerp(transform.affine_inverse()*target+Vector3(0.,-.035,side*.081),reach)
		var span:=hand-shoulder
		var down:=Vector3(-.46,-1.,.23*side).slide(span.normalized()).normalized()
		var elbow:=(hand+shoulder)*.5+down*sqrt(maxf(.002,.081-.25*span.length_squared()))
		_segment(arms[2*i],shoulder,elbow)
		_segment(arms[2*i+1],elbow,hand)
		hands[i].position=hand
