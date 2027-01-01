extends "res://scripts/region_05T.gd"

var marker_weight:=0.
var marker_at:=Vector2.ZERO
var stroke_weight:=0.
var full_map:=false

# A text anchor, not a boundary or an archaeological find. The middle of
# an existing 4 km cell on the southern North Sea plain, west of Urk.
const DOGGER_CELL:=Vector2i(154,174)
var _older_plain:=PackedVector2Array()
var _younger_plain:=PackedVector2Array()

const Ridge=preload("res://scripts/zandrug_06I.gd")
var coast:=preload("res://scripts/kust_06N.gd").new()
var peat_farms:=preload("res://scripts/ontginning_06M.gd").new()
var voyage:=preload("res://scripts/vaart_06L.gd").new()
var viking:=preload("res://scripts/vikingvaart_07C.gd").new()
var early:=preload("res://scripts/erf_06K.gd").new()
var travel:=preload("res://scripts/vaarwater_06J.gd").new()
var p14:=preload("res://scripts/schokland_06I.gd").new()
var ridge_size:=0.
var farming:=preload("res://scripts/landbouw_06H.gd").new()
var camps:=preload("res://scripts/verblijf_06G.gd").new()
var fauna:=preload("res://scripts/fauna_06F.gd").new()
var ecology:=preload("res://scripts/ecology_06C.gd").new()
var north_cover:=preload("res://scripts/noord_06D.gd").new()

func _layer_ready(stage:StringName)->void:
	if is_inside_tree():get_tree().call_group(&"atlas_loading", &"layer_ready", stage)

func _ridge_texture(bytes:PackedByteArray)->ImageTexture:
	_layer_ready(&"climate")
	return north_cover.pack_maps(bytes,ecology.chronology)

func _retain_field(epoch:int,bytes:PackedByteArray,form:bool)->void:
	ecology.retain(epoch,bytes,form)
	if form and ecology.relief.size()==ANCHORS.size():_layer_ready(&"valleys")

func configure()->bool:
	add_child(ecology)
	add_child(camps)
	camps.configure()
	add_child(farming)
	farming.configure()
	add_child(voyage)
	voyage.configure()
	add_child(viking)
	viking.configure()
	add_child(early)
	early.configure()
	add_child(travel)
	travel.configure()
	add_child(p14)
	p14.configure()
	add_child(fauna)
	fauna.configure(ICE_ANGLE)
	add_child(north_cover)
	north_cover.hide()
	add_child(north_cover.grasses)
	north_cover.grasses.hide()
	if not ecology.configure():return false
	_layer_ready(&"ecology")
	if not super.configure():return false
	_layer_ready(&"relief")
	add_child(peat_farms)
	peat_farms.configure(self)
	add_child(coast)
	coast.configure(self)
	if ecology.marsh.size()!=zones.size() or ecology.relief.size()!=3:return false
	var offset:=((Vector2(DOGGER_CELL)+Vector2(.5,.5))-Vector2(200.,200.)).rotated(-ICE_ANGLE)*4000.
	var plate:=_label("Doggerland",Color("#fff2c9"),16.)
	plate.position=Vector3(offset.x,72.,offset.y)
	plate.hide()
	northern_labels[plate.text]=plate
	return true

# Read the cell while source images are already in memory. No texture
# readback, second disk read or new shader sampler. Distances in kilometres.
func _north_texture(img:Image,columns:int)->ImageTexture:
	var samples:=PackedVector2Array()
	var unit:=.001 if columns==4 else 1.
	for k in range(15 if columns==4 else 100):
		var at:=DOGGER_CELL+Vector2i(k%columns,k/columns)*400
		var q:=img.get_pixelv(at)
		samples.append(Vector2(-q.r,q.g)*unit)
	if columns==4:_younger_plain=samples
	else:_older_plain=samples
	fauna.retain(img,columns)
	_layer_ready(&"glaciers" if columns==4 else &"north")
	return super._north_texture(img,columns)

# Use the same limited slopes and eased source handover as ice_shore().
func _slope(a:Vector2,b:Vector2)->Vector2:
	return .5*(a.sign()+b.sign())*a.abs().min(b.abs())

func _plain_clearance()->Vector2:
	if climate_index<0.:
		var k:=mini(13,floori(age_index))
		return _younger_plain[k].lerp(_younger_plain[k+1],age_index-k)
	return ice_clearance(_older_plain)

func ice_clearance(samples:PackedVector2Array)->Vector2:
	var i:=mini(106,floori(climate_index))
	var u:=climate_index-i
	var a:=samples[tile_ids[i]]
	var b:=samples[tile_ids[i+1]]
	if i==106:return a.lerp(b,smoothstep(0.,1.,u))
	var d:=b-a
	var m0:=_slope(a-samples[tile_ids[maxi(0,i-1)]],d)
	var m1:=_slope(d,samples[tile_ids[mini(106,i+2)]]-b)
	return (a.lerp(b,u)+u*(1.-u)*((1.-u)*(m0-d)-u*(m1-d))).clamp(a.min(b),a.max(b))

func _plain_name()->void:
	var plate:Label3D=northern_labels["Doggerland"]
	if year<=-115050. or year>=JOIN or not installed:
		plate.hide()
		return
	# Require room on ice-free land. These are typographic margins.
	var clear:=_plain_clearance()
	var weight:=smoothstep(8.,32.,minf(clear.x,clear.y))
	weight*=smoothstep(-115050.,-113050.,year)
	# Keep the geographic name legible as the optional close view fades
	# out the modern reference. Honour edge and collision fades.
	var zoom:=fauna.plain_lens(year,ecology.wildlife)
	if zoom>0.:
		var opacity:=smoothstep(115000.,415000.,camera.size)
		plate.modulate.a*=lerpf(1.,1./maxf(.01,opacity),zoom)
		paint.set_shader_parameter("line_alpha",.8*lerpf(opacity,.60,zoom) if coast_on else 0.)
	plate.modulate.a*=weight
	plate.outline_modulate.a=plate.modulate.a
	plate.visible=plate.visible and plate.modulate.a>.001
	# Replace the modern orientation caption smoothly. K only switches
	# off the modern reference, never the name of the exposed landscape.
	var sea:Label3D=northern_labels["Noordzee van nu"]
	sea.modulate.a*=1.-weight
	sea.outline_modulate.a=sea.modulate.a
	sea.visible=sea.visible and sea.modulate.a>.001

# Retain a large enough terrain mesh for any bearing. Crop only the
# orthographic view, without moving the data, the labels or the wildlife.
func _northern_frame()->Vector3:
	var wide:=super._northern_frame()
	return _interpolate(wide,Vector3(-198000.,620000.,-84000.),fauna.plain_lens(year,ecology.wildlife))

func _frame_camera(centre:Vector3,angle:float,distance:float,northern:bool)->void:
	var lens:=fauna.plain_lens(year,ecology.wildlife) if northern else 0.
	if lens>0.:
		angle=lerpf(angle,lerpf(deg_to_rad(32.),PI*.5,smoothstep(deg_to_rad(50.4),PI*.5,angle)),lens)
	super._frame_camera(centre,angle,distance,northern)
	if lens>0.:camera.size=minf(camera.size,lerpf(framing.y,242000.,lens))

# The optional trip starts inside the regional frame and eases back
# to its ordinary extent. No second viewport or camera is involved.
func _basin_view(pullback:float)->Vector3:
	var wide:=super._basin_view(pullback)
	if full_map and travel.inspect:return travel.view(self,wide)
	if not full_map or not p14.inspect:return wide
	var focus:=Ridge.lens(year)
	var p:=Ridge.REF+Ridge.CENTER
	return _interpolate(wide,Vector3(p.x,ridge_size,p.y),focus)

func _regional_view(frame:Vector3)->Vector3:
	if _valley_frame.y>0.:return _valley_frame
	if full_map and coast.inspect:return coast.view(self,frame)
	if full_map and peat_farms.inspect:return peat_farms.view(self,frame)
	if full_map and voyage.inspect:return voyage.view(self,frame)
	if full_map and early.inspect:
		if viking.guided:
			# The grid transition must fit the actual frame at 900. Fitting the
			# whole atlas here would crop the mast when the map is rotated.
			_at_900=viking.LAKE
			return viking.view(self,frame)
		return early.view(self,frame)
	return frame

# The calendar continues while the caption changes. First retreat far
# enough to see both banks, then approach the next site. Keep this path
# a function of date so replay, tilt and seeking need no transition state.
var _valley_frame:=Vector3.ZERO

func _valley_flight(t:float,top:float)->Vector3:
	var hunter:=_site_view(camps.Places.HUNTERS,1160.)
	var dune:=_site_view(camps.Places.DUNE,1160.)
	var beavers:=Vector3(14400.,2020.,2050.)
	var levee:=_site_view(camps.Places.LEVEE-Vector2(0.,185.),lerpf(1530.,2160.,top))
	var ridge:=_site_view(Ridge.REF+Ridge.CENTER,lerpf(1530.,2350.,top))
	var marsh:=Vector3(0.,10300.,1250.)
	var valley:=Vector3(5100.,26800.,2550.)
	var banks:=Vector3(6650.,18500.,5630.)
	if t< -6880.:return _interpolate(LAKES,hunter,smoothstep(-7499.,-7125.,t))
	if t< -6490.:return _interpolate(hunter,marsh,smoothstep(-6880.,-6490.,t))
	if t< -5639.:return _interpolate(marsh,dune,smoothstep(-6490.,-6089.,t))
	if t< -5070.:return _interpolate(dune,valley,smoothstep(-5639.,-5070.,t))
	if t< -4260.:return _interpolate(valley,beavers,smoothstep(-5070.,-4550.,t))
	if t< -4229.:return _interpolate(beavers,banks,smoothstep(-4260.,-4229.,t))
	if t< -3999.:return _interpolate(banks,levee,smoothstep(-4229.,-4199.,t))
	if t< -3824.:return _interpolate(levee,banks,smoothstep(-3999.,-3824.,t))
	return _interpolate(banks,ridge,smoothstep(-3824.,-3649.,t))

func _site_view(point:Vector2,span:float)->Vector3:
	return Vector3(point.x,span,point.y)

func project_frame(frame:Vector3,angle:float,depth:float)->void:
	# In the enlarged map, lower the eye for the closer woodland views.
	# The top view, existing rotation and the continental flight are unchanged.
	if full_map and year> -8999. and year<1350.:
		var lens:=smoothstep(-8999.,-8679.,year)*(1.-smoothstep(900.,1350.,year))
		lens*=1.-smoothstep(12400.,17100.,frame.y)
		angle=lerpf(angle,lerpf(deg_to_rad(30.),PI*.5,smoothstep(deg_to_rad(50.4),PI*.5,angle)),lens)
		frame.y*=1.-.29*lens
		var bank:=fauna.bank_lens(year)*(1.-smoothstep(100.,3000.,Vector2(frame.x,frame.z).distance_to(Vector2(12200.,1700.))))
		frame=_interpolate(frame,Vector3(14400.,2020.,2050.),bank)
		frame=camps.lens(frame,year,depth,angle)
	var stop:=camps.hunter_lens(year)
	_valley_frame=Vector3.ZERO
	if full_map and camps.follow_hunters and year> -7499. and year< -3649.:
		var top:=smoothstep(deg_to_rad(50.4),PI*.5,angle)
		_valley_frame=_valley_flight(year,top)
		var pitch:=30.+3.*(1.-smoothstep(-6880.,-6490.,year))+smoothstep(-3824.,-3649.,year)
		pitch=lerpf(pitch,50.4,smoothstep(2200.,25000.,_valley_frame.y))
		angle=lerpf(deg_to_rad(pitch),PI*.5,top)
	elif stop>0.:
		var center:=camps.Places.HUNTERS
		var top:=smoothstep(deg_to_rad(50.4),PI*.5,angle)
		angle=lerpf(angle,lerpf(deg_to_rad(33.),PI*.5,top),stop)
		frame=_interpolate(frame,Vector3(center.x,1160.,center.y),stop)
	if full_map and p14.inspect:
		var top:=smoothstep(deg_to_rad(50.4),PI*.5,angle)
		ridge_size=lerpf(1530.,2350.,top)
		var focus:=Ridge.lens(year)
		angle=lerpf(angle,lerpf(deg_to_rad(31.),PI*.5,top),focus)
	if full_map and travel.inspect:
		travel.top=smoothstep(deg_to_rad(50.4),PI*.5,angle)
		angle=lerpf(angle,lerpf(deg_to_rad(29.),PI*.5,travel.top),travel.lens(year))
	if full_map and early.inspect:
		early.top=smoothstep(deg_to_rad(50.4),PI*.5,angle)
		angle=lerpf(angle,lerpf(deg_to_rad(30.),PI*.5,early.top),early.Bank.lens(year))
		if viking.inspect:
			viking.top=early.top
			angle=lerpf(angle,lerpf(deg_to_rad(30.),PI*.5,viking.top),viking.focus())
	if full_map and peat_farms.inspect:
		peat_farms.top=smoothstep(deg_to_rad(50.4),PI*.5,angle)
		var pitch:=lerpf(deg_to_rad(32.),PI*.5,peat_farms.top)
		var w:=smoothstep(1000.,1050.,year)*(1.-smoothstep(1315.,1350.,year))
		angle=lerpf(angle,pitch,w)
	if full_map and coast.inspect:
		coast.top=smoothstep(deg_to_rad(50.4),PI*.5,angle)
		var pitch:=lerpf(deg_to_rad(31.),PI*.5,coast.top)
		angle=lerpf(angle,pitch,coast.lens(year))
	if full_map and voyage.inspect:
		voyage.top=smoothstep(deg_to_rad(50.4),PI*.5,angle)
		var pitch:=lerpf(deg_to_rad(29.),PI*.5,voyage.top)
		angle=lerpf(angle,pitch,voyage.visit()+voyage.passage())
	super.project_frame(frame,angle,depth)
	if full_map and (early.inspect or (voyage.inspect and voyage.visit()>0.)) and camera.size<9600.:
		var fade:=smoothstep(3200.,9600.,camera.size)
		for label:Label3D in [labels.urk,river]:
			label.modulate.a*=fade
			label.outline_modulate.a*=fade
			if fade<=0.:label.hide()
	if full_map and p14.inspect and camera.size<12000.:
		var sch:Label3D=labels.sch
		var strength:=smoothstep(3000.,12000.,camera.size)
		sch.modulate.a*=strength
		sch.outline_modulate.a*=strength
		if strength<=0.:sch.hide()
	_plain_name()
	viking.sync(self)
	if paint.shader!=GROUND_SHADER:
		ecology.sync(self)
		north_cover.sync(self)
		fauna.sync(self)
		camps.sync(self)
		farming.sync(self)
		p14.sync(self)
		travel.sync(self)
		early.sync(self)
		voyage.sync(self)
		peat_farms.sync(self)
		coast.sync(self)
	# The continental atlas has its own outline. Bring in the RCE line
	# only as the regional grid takes over. Retire it before the works.
	var approach:=1.-ice_weight
	var wide:=smoothstep(12700.,22600.,camera.size)
	stroke_weight=approach*wide*(1.-smoothstep(.20,.39,depth))*(1.-smoothstep(1500.,1800.,year))
	paint.set_shader_parameter("reference_stroke",.56*stroke_weight if coast_on else 0.)
	var title:Label3D=labels.urk
	marker_weight=approach*wide*(1.-smoothstep(850.,1030.,year))*(1.-smoothstep(.16,.29,depth))
	if not title.visible or marker_weight<=0.:
		marker_weight=0.
		return
	# Present Urk is a point of orientation, never an early settlement.
	# Offset only the type. The dot stays on the project origin.
	var anchor:=Vector3(0.,0.,0.)
	var px:=camera.size/720.
	marker_at=camera.unproject_position(anchor)
	var room:=minf(minf(marker_at.x-45.,1200.-marker_at.x),minf(marker_at.y-84.,642.-marker_at.y))
	marker_weight*=smoothstep(0.,24.,room)
	# Keep the nearby till high point visible even when the map turns.
	var crest:=camera.unproject_position(Vector3(896.,400.,-768.))
	var dx:=maxf(34.,crest.x-marker_at.x+23.)
	title.position=title.position.lerp(anchor+(camera.basis.x*dx+camera.basis.y*18.)*px,marker_weight)
	if full_map:
		labels.sch.modulate.a*=1.-marker_weight
		labels.sch.outline_modulate.a*=1.-marker_weight
