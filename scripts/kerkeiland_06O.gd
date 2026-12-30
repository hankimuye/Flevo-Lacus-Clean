extends RefCounted
## A separate set of close views for the existing local scene. Only the
## optional chapter takes this path. Camera bearing still belongs to the user.
const TIMES:=[[0.,1385.],[7.,1400.],[17.,1450.],[28.,1559.],[36.,1568.],
	[42.,1569.],[52.,1570.],[55.,1572.],[62.,1581.],[70.,1592.],
	[78.,1598.],[82.,1599.],[88.,1600.],[100.,1630.],[108.,1662.],[115.,1663.]]
var active:=false
var moment:=-1.

func _label(cam:Camera3D,n:Label3D,anchor:Vector3,lift:float,alpha:float,used:Array[Vector2])->void:
	var tip:=anchor+cam.basis.y*lift*cam.size/720.
	var pixel:=cam.unproject_position(tip)
	var clear:=minf(minf(pixel.x-100.,1180.-pixel.x),minf(pixel.y-57.,649.-pixel.y))
	if pixel.x<300.:clear=minf(clear,535.-pixel.y)
	for mark in used:
		var gap:Vector2=(pixel-mark).abs()
		clear=minf(clear,maxf(gap.x-168.,gap.y-31.))
	alpha*=smoothstep(0.,26.,clear)
	n.modulate.a=alpha
	n.outline_modulate.a=alpha
	n.position=tip-n.get_parent_node_3d().position
	n.pixel_size=cam.size*.00078
	if alpha>.08:used.append(pixel)

func project(f,t:float)->void:
	if not active or f.new_period or f.depth<.72:return
	var m=f.close
	var cam:Camera3D=m.camera
	var tilt:float=f.top
	var zoom:=smoothstep(.72,1.,f.depth)*(1.-smoothstep(0.,.9,f.turn))
	if zoom<=0.:return
	var pitch:=lerpf(deg_to_rad(30.),PI*.5,smoothstep(0.,1.,tilt))
	var opening:=smoothstep(1396.,1482.,t)
	var channel:=smoothstep(1559.,1568.,t)*(1.-smoothstep(1581.,1596.,t))
	var ending:=smoothstep(1623.,1663.,t)
	var focus:=Vector3(-.146,.43,.281).lerp(Vector3(-1.21,.306,-.040),opening)
	focus=focus.lerp(Vector3(-1.65,.222,-.256),channel)
	focus=focus.lerp(Vector3(0.,.09*(1.-tilt),0.),ending)
	var height:=lerpf(1.31,2.37,opening)
	height=lerpf(height,1.82,channel)
	# Keep the long axis of the island in frame during a quarter turn.
	var angle:float=f.regional.bearing
	height+=opening*(.17+.82*tilt)*pow(absf(sin(angle-.3)),2.)
	height=lerpf(height,cam.size,ending)
	var ordinary_focus:Vector3=cam.position-cam.basis.z*9.
	var ordinary_pitch:float=lerpf(deg_to_rad(38.5),PI*.5,tilt)
	cam.rotation=Vector3(-lerpf(ordinary_pitch,pitch,zoom*(1.-ending)),angle,0.)
	cam.position=ordinary_focus.lerp(focus,zoom)+cam.basis.z*9.
	cam.size=lerpf(cam.size,height,zoom)
	# One label per feature. Suppress a secondary label when it would
	# cover another or leave the frame. All origins remain in model space.
	var labels:Array[Vector2]=[]
	# From above the height of a tower no longer separates the caption
	# from the roof. Leave room for the plan at the current bearing.
	var clearance:=tilt*(.14+.085*absf(sin(angle-.30)))*720./cam.size
	_label(cam,m.church_label,m.church.position+Vector3.UP*.403,31.+clearance,1.-smoothstep(1598.5,1599.5,t),labels)
	_label(cam,m.fort.get_node("Label"),m.fort.position+Vector3.UP*.386,27.+clearance,1.-smoothstep(1436.,1449.5,t),labels)
	_label(cam,m.replacement.get_node("Label"),m.replacement.position+Vector3.UP*.36,31.+clearance,smoothstep(1599.5,1600.,t),labels)
	_label(cam,m.street_label,Vector3(-.50,.561,.084),46.,(1.-channel)*(1.-smoothstep(1583.,1599.,t)),labels)
