extends RefCounted
## Working parts of the 1937 bucket dredger. Everything is relative to the
## vessel and sampled from one clock, including spoil already in the chute.
const Yard=preload("res://scripts/werkvloot_06U.gd")
const COUNT:=44
const PERIOD:=1.2 # illustrative seconds per bucket
const RELEASE:=.47*PI
const CLUMPS:=7
var emmers:MultiMesh
var lading:MultiMesh
var stroom:MultiMesh
var wiel:MeshInstance3D

# Five bucket pitches per turn of the upper tumbler. The two straight
# runs account for the remainder of the closed chain.
var _axis:=Yard.FOOT.direction_to(Yard.HEAD)
var _length:=Yard.FOOT.distance_to(Yard.HEAD)
var _pitch:=2.*_length/(COUNT-5)
var _radius:=5.*_pitch/TAU
var _lip:Vector3

func _batch(parent:Node3D,form:ArrayMesh,count:int)->MultiMesh:
	var node:=MultiMeshInstance3D.new()
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.mesh=form
	batch.instance_count=count
	node.multimesh=batch
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return batch

func install(parent:Node3D)->void:
	emmers=_batch(parent,Machine.new().cup(),COUNT)
	lading=_batch(parent,Machine.new().load_mesh(),COUNT/2+2)
	stroom=_batch(parent,Machine.new().clay(),3*CLUMPS)
	wiel=MeshInstance3D.new()
	wiel.mesh=Machine.new().tumbler()
	wiel.position=Yard.HEAD
	parent.add_child(wiel)
	_lip=_pose(_length+_radius*RELEASE)*Vector3(.51,.48,0.)
	turn(0.,false)

# Travel from the submerged wheel to the deck and back along the underside.
# The same local forward axis drives the links, the scoops and their loads.
func _pose(distance:float)->Transform3D:
	var arc:=PI*_radius
	var back:=distance>=_length+arc
	var run:=distance-(_length+arc if back else 0.)
	var axis:Vector3=-_axis if back else _axis
	var along:=axis.rotated(Vector3.BACK,maxf(0.,run-_length)/_radius)
	var out:=along.cross(Vector3.BACK)
	var start:=Yard.HEAD if back else Yard.FOOT
	return Transform3D(Basis(along,out,Vector3.FORWARD),start+axis*minf(run,_length)+out*_radius)

func turn(seconds:float,alongside:bool)->void:
	var advance:=seconds/PERIOD
	wiel.rotation.z=fposmod(advance,5.)*TAU/5.
	var full:=0
	for i in COUNT:
		var distance:=fposmod(advance+i,COUNT)*_pitch
		var pose:=_pose(distance)
		emmers.set_instance_transform(i,pose)
		var angle:=(distance-_length)/_radius
		if angle<RELEASE+.32:
			var amount:=1.-smoothstep(RELEASE-.24,RELEASE+.32,angle)
			var load_at:=pose.translated_local(Vector3(.33+.20*(1.-amount),.34,0.))
			lading.set_instance_transform(full,load_at.scaled_local(Vector3.ONE*amount))
			full+=1
	lading.visible_instance_count=full
	# As the map symbols appear and recede, the berth spacing stays fixed.
	# Wait until the actual end of the chute hangs over the hold.
	var age:=fposmod(advance-(_length+_radius*RELEASE)/_pitch,1.)*PERIOD
	_spill(age,alongside)

func _spill(age:float,alongside:bool)->void:
	# Several buckets can be on the chute together. Release a short pulse
	# of clumps per bucket, slide down the steel and fall into the hold.
	var count:=0
	if alongside:
		for i in 3*CLUMPS:
			var j:=i%CLUMPS
			var t:=age+floorf(float(i)/CLUMPS)*PERIOD-.048*j
			if t<0. or t>2.66:continue
			var x:=.48*sin(j*4.12)
			var end:=Yard.OUTLET+Vector3(x,.18,0.)
			var begin:=Yard.INLET+Vector3(x*.6,.18,0.)
			var p:Vector3
			if t<.51:
				var u:=t/.51
				p=_lip.lerp(begin,u)+Vector3(0.,1.26*u*(1.-u),x*(1.-u))
			elif t<2.43:
				var u:=(t-.51)/1.92
				p=begin.lerp(end,u*(.35+.65*u))
			else:
				var u:=t-2.43
				p=end+Vector3(0.,-4.75*u-4.9*u*u,7.66*u)
			var size:=(.21+.045*cos(4.5*j))*smoothstep(0.,.09,t)*(1.-smoothstep(2.57,2.66,t))
			var axes:=Basis(Vector3.RIGHT,t*3.+j).scaled_local(Vector3(1.22,1.,1.33)*size)
			stroom.set_instance_transform(count,Transform3D(axes,p))
			count+=1
	stroom.visible_instance_count=count

class Machine:
	extends Yard.Works

	func cup()->ArrayMesh:
		var rim:=Z*.59
		var heel:=Vector3(-.27,.04,0.)
		var back:=Vector3(-.42,.59,0.)
		var lip:=Vector3(.44,.62,0.)
		var base:=Vector3(.32,.04,0.)
		panel(back-rim,back+rim,lip+rim,lip-rim,Y,STEEL)
		panel(back-rim,back+rim,heel+rim,heel-rim,-X,STEEL)
		panel(heel-rim,heel+rim,base+rim,base-rim,-Y,CABLE)
		for side:float in [-1.,1.]:
			var e:=rim*side
			panel(heel+e,back+e,lip+e,base+e,e,STEEL.lightened(.18))
			rod(e-X*.57,e+X*.57,.076,CABLE,4)
			rod(e,e+Z*.11*side,.123,OCHRE,6)
		rod(lip-rim,lip+rim,.062,OCHRE,4)
		return mesh()

	func load_mesh()->ArrayMesh:
		# The mouth of each ascending bucket faces along the chain.
		var edge:=Z*.57
		var a:=Vector3(-.06,-.29,0.)
		var b:=Vector3(.14,.08,0.)
		var c:=Vector3(.055,.245,0.)
		panel(a-edge,a+edge,b+edge,b-edge,X,TILL.lightened(.18))
		panel(b-edge,b+edge,c+edge,c-edge,X,TILL)
		form([Vector4(.08,.19,.28,.53),Vector4(.12,.31,.26,.45),Vector4(.09,.37,.09,.22)],TILL.lightened(.14),0.,6)
		return mesh()

	func clay()->ArrayMesh:
		form([Vector4(0.,-.81,.6,.54),Vector4(.08,0.,1.,.98),Vector4(-.07,.72,.44,.53)],TILL.lightened(.18),0.,5)
		return mesh()

	func tumbler()->ArrayMesh:
		rod(-Z*1.96,Z*1.96,.79,CABLE,5)
		for side:float in [-1.,1.]:
			var hub:=Z*1.96*side
			rod(hub,hub+Z*.09*side,.87,STEEL,10)
			rod(hub,hub+Z*.19*side,.23,OCHRE,8)
			for i in 5:
				var p:=hub+Z*.11*side
				rod(p,p+X.rotated(Z,TAU*i/5.)*.77,.089,OCHRE,4)
		return mesh()
