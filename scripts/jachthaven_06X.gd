extends Node3D
## A busy summer day, not a berth register. See design/Jachthaven_06X.md.
## The last survey's water mask and the real stage-12 piers jointly
## constrain these illustrative positions of moored boats.
const Boat=preload("res://scripts/jacht_06X.gd")
const Layer=preload("res://scripts/bewoning_06E.gd")
var berths:Array[Dictionary]=[]
var _boats:Array[MeshInstance3D]=[]
var _meshes:Dictionary={}
var _previous:=-1.

func install(b)->void:
	name="JachthavenUrk"
	hide()
	var chart:=Chart.new()
	chart.shore=FileAccess.get_file_as_bytes(b.TOWN_FILE)
	chart.surface=FileAccess.get_file_as_bytes(b.WATER_FILE).to_float32_array()
	chart.docks=b.precinct.stages[-1]
	# Westhaven. Keep the centre line and western boatyard open.
	_row(chart,"Westhaven",Vector2(29,168),Vector2(49,171),4,1)
	_row(chart,"Westhaven",Vector2(57,171),Vector2(96,175),8,1)
	_row(chart,"Westhaven",Vector2(104,175),Vector2(145,179),8,1)
	_row(chart,"Westhaven",Vector2(67,223),Vector2(145,223),15,-1)
	# Oosthaven, two staggered rows clear of the intermediate pontoon.
	_row(chart,"Oosthaven",Vector2(220,177),Vector2(248,173),6,1)
	_row(chart,"Oosthaven",Vector2(257,171),Vector2(303,163),9,1)
	_row(chart,"Oosthaven",Vector2(311,162),Vector2(345,155),7,1)
	_row(chart,"Oosthaven",Vector2(352,155),Vector2(380,149),6,1)
	_row(chart,"Oosthaven",Vector2(219,217),Vector2(382,209),30,-1)
	# Dormakade, both sides of each floating pontoon. The southern
	# fingers opposite the auction stay available for the IJsselmeer fleet.
	for i in [6,7,8]:
		var pier:Array=chart.docks.piers[i]
		var a:=Vector2(pier[0][0],pier[0][1])
		var z:=Vector2(pier[1][0],pier[1][1])
		for side in [-1,1]:
			_row(chart,"Dormakade",a.lerp(z,.23),a.lerp(z,.95),8,side)

func _row(chart:Chart,basin:String,start:Vector2,end:Vector2,n:int,side:int)->void:
	var direction:=start.direction_to(end)
	var offshore:=Vector2(-direction.y,direction.x)*side
	for i in n:
		# Position-based variation keeps the other rows fixed if a berth
		# is removed. No RNG state or motion depends on playback direction.
		var anchor:=start.lerp(end,float(i)/(n-1))
		var code:=absi(roundi(anchor.x*213.+anchor.y*109.)+side*17)
		if code%13==0:continue
		var kind:=(code/23)%5
		var sailing:=kind<3
		var length:=8.8+float((code/7)%29)*.1
		if kind==4:length-=1.5
		var scale_factor:=length/10.
		var width:=3.24*scale_factor
		var centre:=Vector2.ZERO
		for gap in [2.4,3.8,5.2,6.6]:
			var p:=anchor+offshore*(length*.5+float(gap))
			if chart.clear(p,offshore,length,width):
				centre=p
				break
		if centre==Vector2.ZERO:continue
		var bow:=offshore if code%5!=1 else -offshore
		var paint:=(code/13)%6
		var key:=kind*6+paint
		if not _meshes.has(key):_meshes[key]=Boat.new().build(kind,paint)
		var boat:=MeshInstance3D.new()
		boat.name=("Zeiljacht" if sailing else "Motorboot")+str(berths.size())
		boat.mesh=_meshes[key]
		boat.layers=Layer.MASK
		boat.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		boat.rotation.y=-bow.angle()
		boat.position=Vector3(centre.x,.11,centre.y)
		boat.scale=Vector3.ONE*scale_factor
		add_child(boat)
		_boats.append(boat)
		berths.append({"basin":basin,"centre":centre,"bow":bow,"length":length,"width":width,"sail":sailing})

func refresh(b,_t:float,active:bool)->void:
	# The modern endpoint can still have a nominal map year of 2000.
	# Wait until the final harbour mesh and its survey coastline agree.
	var amount:=smoothstep(.68,.967,b.present_position)*smoothstep(.95,1.,b.coast_weight)
	visible=active and b.precinct.active and amount>.001
	if not visible or is_equal_approx(_previous,amount):return
	_previous=amount
	for i in _boats.size():
		var f:=smoothstep(float(i%7)*.043,.68+float(i%7)*.05,amount)
		_boats[i].visible=f>.003
		if f>.003:_boats[i].scale=Vector3.ONE*berths[i].length*.1*f

var _works:=0.

# Temporarily free the north quay. Do not change permanently stored
# positions or invent a destination for the boats being moved.
func set_works(amount:float)->void:
	if amount==_works:return
	_works=amount
	for i in berths.size():
		var p:Vector2=berths[i].centre
		if p.x<249. or p.x>358. or p.y>196.:continue
		var factor:=1.-amount
		_boats[i].visible=factor>.002
		_boats[i].scale=Vector3.ONE*berths[i].length*.1*maxf(.001,factor)

class Chart:
	# Short-lived copy of the validated 05J shoreline and elevation.
	var shore:PackedByteArray
	var surface:PackedFloat32Array
	var docks:Dictionary
	func _height(x:int,z:int)->float:
		var j:=2*((513+2*z)*1025+513+2*x)
		return 6.*surface[j+1]*smoothstep(0.,4.,surface[j])
	func _wet(p:Vector2)->bool:
		var x:=roundi(p.x*.5)+1024
		var z:=roundi(p.y*.5)+1024
		if shore[(2049*z+x)*4+3]>123:return false
		# 625 squares centre the origin in a cell. Vertices fall at 8 + 16n.
		x=floori((p.x-8.)/16.)
		z=floori((p.y-8.)/16.)
		var f:=p*.0625-Vector2(x+.5,z+.5)
		var a:=_height(x+1,z)
		var b:=_height(x,z+1)
		if f.x+f.y<1.:return (1.-f.x-f.y)*_height(x,z)+f.x*a+f.y*b<.41
		return (f.x+f.y-1.)*_height(x+1,z+1)+(1.-f.y)*a+(1.-f.x)*b<.41
	func _free(p:Vector2)->bool:
		for j in 2:
			var paths:Array=docks.walls if j==0 else docks.piers
			for i in paths.size():
				var path:Array=paths[i]
				var width:float=docks.widths[i] if j==0 else 2.1
				var clearance:=width*(.63 if width>=7. else .46)+.41
				for k in range(1,path.size()):
					var a:=Vector2(path[k-1][0],path[k-1][1])
					var b:=Vector2(path[k][0],path[k][1])
					if Geometry2D.get_closest_point_to_segment(p,a,b).distance_to(p)<clearance:return false
		return true
	func clear(p:Vector2,axis:Vector2,length:float,width:float)->bool:
		var along:=axis*length*.5
		var across:=Vector2(-axis.y,axis.x)*width*.5
		for i in range(-5,6):
			for j in range(-1,2):
				var point:=p+along*(i*.2)+across*j
				if not _wet(point):return false
				if (absi(i)==5 or (j!=0 and i%2==0)) and not _free(point):return false
		return true
