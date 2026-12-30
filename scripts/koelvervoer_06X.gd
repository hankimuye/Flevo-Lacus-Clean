extends Node3D
## Modern endpoint. The Westwal auction receives fish on the west side
## and dispatches it from the east. See design/Koelvervoer_06X.md.
const Industry=preload("res://scripts/afslag_06V.gd").Industry
const FLOOR_Y:=-23.68
const SPACING:=15.
const SIZE:=Vector3(1.43,1.08,1.20)
# Seconds, x, z, dx/dt, dz/dt. Right-hand traffic on the 05O N352.
# Incoming lorries turn off before reversing into a west-facing bay.
const ARRIVE:=[
	[0.,2525.,1396.53,-22.,-.072],
	[24.,1999.,1394.8,-21.,-.069],
	[25.,1978.,1392.4,-21.,-2.42],
	[28.,1915.,1385.1,-21.,-2.42],
	[29.,1895.,1382.8,-20.,-3.8],
	[33.,1827.,1361.8,-12.,-4.8],
	[36.,1804.,1334.,0.,-12.],
	[40.,1804.,1287.,0.,-10.],
	[42.,1794.,1272.,-7.,0.],
	[43.,1790.,1272.,0.,0.],
	[44.,1790.,1272.,0.,0.],
	[54.,1834.8,1272.,0.,0.],
	[60.,1834.8,1272.,0.,0.]]
# A different vehicle departs the cold store. The stagger leaves time
# to cross the oncoming lane before merging on the south side.
const DEPART:=[
	[0.,1942.,1295.6,0.,0.],
	[3.,1958.,1295.6,8.,0.],
	[6.,1974.,1312.,0.,9.],
	[11.,1974.,1375.,0.,13.],
	[14.,1999.,1399.2,16.,.0526],
	[40.,2570.,1401.08,22.,.072],
	[45.,2570.,1401.08,0.,0.]]

var fleet:Array[MeshInstance3D]=[]
var terminal:=Node3D.new()
var clock:=0.
var amount:=0.
var ground:PackedFloat32Array

class Details:
	extends Industry

	func emblem(p:Vector3,n:Vector3,h:Vector3)->void:
		var join:=p-E*1.08
		face(join,-E*2.35+p+h*.96,-E*2.35+p-h*.96,n,BLUE)
		quad(join,p+E*.54+h,p+E*2.35,p+E*.54-h,n,COLD)
		var eye:=p+E*1.32+h*.18+n*.025
		quad(eye-E*.14,eye+h*.17,eye+E*.14,eye-h*.17,n,WHITE)

	func reefer()->ArrayMesh:
		lorry()
		for side:float in [-1.,1.]:
			var n:=S*side
			emblem(-E*1.27+U*2.73+n*1.28,n,U*.89)
			panel(-E*5.+n*.94+U*.72,-E,.16,.28,BRICK)
		emblem(-E*1.27+U*3.86,U,-S)
		block(E*3.88,1.03,1.18,3.18,3.25,BLUE)
		# Two external cooling fans on the reefer unit.
		for side:float in [-1.,1.]:
			var k:=side*.44
			tube([Vector4(2.68,3.69,k,.25),Vector4(2.68,3.76,k,.25)],SLATE,8)
		return mesh()

	func yards()->ArrayMesh:
		# Service parking extends the west apron over the building shadow
		# in the 05J texture where no corresponding urban mesh is present.
		block(Vector3(1810.,0.,1286.),32.,27.3,-4.1,0.,METAL)
		block(Vector3(1977.,0.,1286.),6.6,27.3,-4.1,0.,METAL)
		block(Vector3(1838.,0.,1329.6),26.,16.3,-4.1,0.,METAL)
		for j in 8:
			block(Vector3(1817.+6.*j,0.,1335.),.098,8.,.01,.046,WHITE)
		for j in 7:
			var p:=Vector3(1842.83,0.,1265.+7.*j)
			panel(p,-E,2.52,4.48,SHADE)
			panel(p-E*.08+U*.32,-E,2.,4.,METAL)
			panel(p-E*.10+U*2.92,-E,1.85,.56,GLASS)
			block(p-E*1.63,1.94,3.4,4.53,4.87,COLD)
		for i in 8:
			block(Vector3(1831.,0.,1261.5+7.*i),10.,.098,.01,.046,WHITE)
		for i in 16:
			block(Vector3(1946.,0.,1311.04-6.165*i),9.,.098,.01,.046,WHITE)
		return mesh()

func _add(parent:Node3D,label:String,shape:Mesh)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	node.name=label
	node.layers=1<<18
	node.mesh=shape
	parent.add_child(node)
	return node

func install(b)->void:
	name="Koelvervoer"
	hide()
	add_child(terminal)
	terminal.name="Westwal"
	terminal.position.y=FLOOR_Y
	# Keep the same 06V model on the same foundation during the handover.
	var hall:=_add(terminal,"Visveiling",b.groei.fish.inland.mesh)
	hall.rotation.y=PI*.5
	hall.position=Vector3(1890.5,0.,1250.)
	hall.scale=Vector3(.90,1.,1.42)
	_add(terminal,"Laadperrons",Details.new().yards())
	var truck:=Details.new().reefer()
	for i in 7:
		fleet.append(_add(self,("Aanvoer" if i<4 else "Afvoer")+str(i),truck))
	for p:Vector2 in [Vector2(1834.8,1286.),Vector2(1834.8,1307.),Vector2(1942.,1283.3),Vector2(1942.,1246.3)]:
		var parked:=_add(terminal,"Koelwagen",truck)
		parked.position=Vector3(p.x,0.,p.y)
		parked.rotation.y=PI if p.x<1890. else 0.
		parked.scale=SIZE
	# Only read the rows touched by the roads. City survey validation is
	# already part of board_05J.setup. Keep the CPU copy below 200 KiB.
	var file:=FileAccess.open(b.WATER_FILE,FileAccess.READ)
	file.seek((512+157)*1025*8)
	ground=file.get_buffer(21*1025*8).to_float32_array()
	_add(self,"Toegangen",_driveways())

# Interpolate the actual 16 m ground triangles of heden_05J. All these
# vertices lie more than 4 m inland on the 05J survey.
func _height(p:Vector2)->float:
	# The 160 km plane has 625 intervals, so the origin is in the
	# middle of a cell. In local coordinates vertices start at 8 mod 16.
	var uv:=(p-Vector2(8.,8.))/16.
	var f:=uv-uv.floor()
	var i:=((floori(uv.y)*2-156)*1025+513+floori(uv.x)*2)*2+1
	var a:=ground[i]
	var b:=ground[i+4]
	var c:=ground[i+4100]
	var d:=ground[i+4104]
	var h:=a+(b-a)*f.x+(c-a)*f.y if f.x+f.y<=1. else d+(c-d)*(1.-f.x)+(b-d)*(1.-f.y)
	return lerpf(FLOOR_Y,h*6.+.05,smoothstep(1313.3,1333.,p.y))

func _driveways()->ArrayMesh:
	var s:=Details.new()
	for i in 2:
		var x:=1804. if i==0 else 1974.
		var end:=1354. if i==0 else 1394.
		# Follow the grade across the width too. The 16 m terrain changes
		# slope in the middle of the flared junctions.
		var rows:=PackedVector3Array()
		for j in 97:
			var z:=lerpf(1313.3,end,j/96.)
			var w:=5.6+smoothstep(end-17.,end,z)*4.
			for k in 21:
				var p:=Vector2(x+w*(k-10)*.1,z)
				var n:=rows.size()
				rows.append(Vector3(p.x,_height(p)+.14,p.y))
				if j>0 and k>0:
					s.quad(rows[n-22],rows[n-21],rows[n],rows[n-1],Vector3.UP,Color("534e46"))
	return s.mesh()

static func _at(route:Array,seconds:float)->Vector2:
	for i in range(1,route.size()):
		var end:Array=route[i]
		if seconds>end[0]:continue
		var start:Array=route[i-1]
		var dt:float=end[0]-start[0]
		var t:=clampf((seconds-start[0])/dt,0.,1.)
		var p:=Vector2(start[1],start[2])
		var q:=Vector2(end[1],end[2])
		return p.bezier_interpolate(p+Vector2(start[3],start[4])*dt/3.,q-Vector2(end[3],end[4])*dt/3.,q,t)
	return Vector2(route[-1][1],route[-1][2])

func refresh(b,_t:float,active:bool)->void:
	amount=b.reveal*(1.-smoothstep(1570.,1840.,b.current.y))
	visible=active and amount>.001 and b.coast_weight>.999
	if not visible:return
	# The historical instance normally shrinks as the modern survey grows.
	# This roof already exists by then and its footprint is still needed.
	b.groei.fish.inland.hide()
	move(b,clock)

func move(_b,seconds:float)->void:
	clock=seconds
	if not visible:return
	for i in fleet.size():
		var incoming:=i<4
		var route:Array=ARRIVE if incoming else DEPART
		var t:=fposmod(seconds+(20. if incoming else 1.)+SPACING*(i if incoming else i-4),route[-1][0])
		var p:=_at(route,t)
		var forward:=_at(route,t+.075)-_at(route,t-.075)
		if incoming and t>=43.:forward=Vector2.LEFT
		elif forward.length_squared()<.00001:forward=Vector2.RIGHT
		else:forward=forward.normalized()
		var fade:=smoothstep(0.,1.7,t)*(1.-smoothstep(57.,60.,t)) if incoming else smoothstep(0.,.86,t)*(1.-smoothstep(38.,40.,t))
		var truck:=fleet[i]
		truck.visible=fade*amount>.001
		if not truck.visible:continue
		var front:=_height(p+forward*5.)
		var back:=_height(p-forward*5.)
		truck.position=Vector3(p.x,maxf(_height(p),.5*(front+back))+.07,p.y)
		truck.rotation=Vector3(0.,-forward.angle(),atan2(front-back,10.))
		truck.scale=SIZE*(amount*fade)
