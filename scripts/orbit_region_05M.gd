extends "res://scripts/region_05L.gd"
## Orthographic turn around the existing map target. Only the projection is
## cropped. The timeline, source grid, terrain samples and target stay put.
const ICE_ANGLE:=0.06096044
const ICE_LIMIT:=798000. # 1600 km, less half a 4 km cell at either edge.
const HALF_WIDTH:=8./9. # SubViewport is 1280 by 720, KEEP_HEIGHT.
var bearing:=0.
var _at_900:=Vector3.ZERO
var _after_ice:=1.

# Project the four corners on the source axes. At height h, their centre
# shifts towards the camera by h*cot(pitch). The two extremes also bound
# every intermediate plane. Rect2 and Vector2 here refer to east and south.
func _span(at:Vector2,pitch:float,yaw:float,bounds:Rect2,height:float,half_width:float=HALF_WIDTH)->float:
	var dx:=sin(yaw)
	var dz:=cos(yaw)
	var rise:=height*cos(pitch)/sin(pitch)
	var high:=at+Vector2(dx,dz)*rise
	var space:Vector2=(high.min(at)-bounds.position).min(bounds.end-high.max(at))
	var reach:=.5/sin(pitch)
	var w:=half_width*absf(dz)+reach*absf(dx)
	var h:=half_width*absf(dx)+reach*absf(dz)
	return minf((space.x-1.)/w,(space.y-1.)/h)

func _regional_fit(frame:Vector3,pitch:float,yaw:float,grid:Vector4)->float:
	var bounds:=Rect2(grid.x,grid.y,grid.z*STEP,grid.w*STEP)
	var room:=_span(Vector2(frame.x,frame.z),pitch,yaw,bounds,500.)
	return minf(frame.y,room)

# Both sides of 1850 must yield the same frame. The works layer can
# gradually release this constraint as the larger map fills the screen.
func handover_span(pitch:float,yaw:float)->float:
	return _regional_fit(FRAMES.region,pitch,yaw,OLD_GRID)

func _frame_camera(centre:Vector3,angle:float,distance:float,northern:bool)->void:
	if bearing==0.:
		super._frame_camera(centre,angle,distance,northern)
		return
	if northern:
		# Keep inside both the northern source (rotated axes) and the
		# stretched display mesh (axes of the original regional surface).
		var at:=Vector2(centre.x,centre.z)
		var ice:=Rect2(-ICE_LIMIT,-ICE_LIMIT,2.*ICE_LIMIT,2.*ICE_LIMIT)
		var ice_fit:=_span(at.rotated(ICE_ANGLE),angle,bearing-ICE_ANGLE,ice,16072.)
		var r:=80000.*maxf(1.,framing.y/64000.)
		var mesh_fit:=_span(at,angle,bearing,Rect2(-r,-r,2.*r,2.*r),16072.)
		var approach:=lerpf(1.,_after_ice,smoothstep(0.,.80,source_part))
		camera.size=minf(framing.y*approach,minf(mesh_fit,ice_fit))
	else:
		var fitted:=_regional_fit(framing,angle,bearing,WIDE_GRID if year<900. else OLD_GRID)
		if year>800. and year<900.:
			# The wider and smaller data grids overlap at 900. Bring the
			# projection into the smaller bounds before the source changes.
			var ratio:=_regional_fit(_at_900,angle,bearing,OLD_GRID)/_at_900.y
			fitted=minf(fitted,framing.y*lerpf(1.,ratio,smoothstep(800.,900.,year)))
		camera.size=fitted
		_after_ice=fitted/framing.y
	camera.rotation=Vector3(-angle,bearing,0.)
	camera.position=centre+camera.basis.z*distance

func project_frame(frame:Vector3,angle:float,depth:float)->void:
	_at_900=frame
	super.project_frame(frame,angle,depth)
	if bearing!=0.:_clear_controls()

func _keep_urk_readable(turn_weight:float)->void:
	# The point stays on the terrain. Only the billboard may slide beside
	# it when its usual offset would put the name under a control.
	var node:Node3D=symbols.urk
	var l:Label3D=labels.urk
	if not node.visible or year<VILLAGE_START or l.modulate.a<.001:return
	var mark:=camera.unproject_position(node.position)
	var pos:=camera.unproject_position(l.position)
	var edge:=minf(minf(pos.x,1280.-pos.x),minf(pos.y-60.,651.-pos.y))
	if edge>=84.:return
	var room:=minf(minf(mark.x,1280.-mark.x),minf(mark.y-42.,674.-mark.y))
	if room<=0.:
		l.hide()
		return
	var side:=signf(pos.x-mark.x)
	if mark.x<145.:side=1.
	elif mark.x>1135.:side=-1.
	var safe:=Vector2(mark.x+side*78.,clampf(mark.y,102.,610.))
	var move:=(safe-pos)*(1.-smoothstep(36.,84.,edge))*turn_weight
	l.position+=(camera.basis.x*move.x-camera.basis.y*move.y)*(camera.size/720.)
	var fade:=lerpf(1.,smoothstep(0.,35.,room),turn_weight)
	l.modulate.a*=fade
	l.outline_modulate.a*=fade
	l.show()

func _clear_controls()->void:
	# Use actual billboard widths and keep the priority of the two
	# reference names. Each projection starts with fresh timeline opacity.
	var turn_weight:=smoothstep(0.,.07,absf(sin(.5*bearing)))
	_keep_urk_readable(turn_weight)
	var placed:Array[Rect2]=[]
	var order:Array=[labels.urk,labels.sch]
	for key in labels:
		if key not in ["urk","sch"]:order.append(labels[key])
	order.append(river)
	order.append_array(northern_labels.values())
	for l:Label3D in order:
		if not l.visible or l.modulate.a<.001:continue
		var p:=camera.unproject_position(l.position)
		var height:=float(l.font_size)*l.pixel_size*720./camera.size
		var width:=maxf(30.,l.text.length()*height*.55)+12.
		var box:=Rect2(p-Vector2(width*.5,height*.62),Vector2(width,height*1.24))
		var edge:=minf(minf(box.position.x,1280.-box.end.x),minf(box.position.y-60.,651.-box.end.y))
		var amount:=smoothstep(0.,18.,edge)
		for existing:Rect2 in placed:
			var delta:Vector2=(p-existing.get_center()).abs()-(existing.size+box.size)*.5
			amount=minf(amount,smoothstep(-4.,6.,maxf(delta.x,delta.y)))
		var alpha:=lerpf(1.,amount,turn_weight)
		l.modulate.a*=alpha
		l.outline_modulate.a*=alpha
		if l.modulate.a>.01:placed.append(box)
