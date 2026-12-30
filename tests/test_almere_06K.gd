extends "res://tests/test_landbouw_06H.gd"
## Play through the source transition and compare the same two views
## eastward from Urk. No synthetic shore or separate demonstration scene.
var region
var early
var terrain
var lens
var continuous:=true
var supported:=true
var pan:=0.
var zoom:=0.
var visible_steps:=0

func _grounded()->bool:
	for item in early.home+early.herd:
		var obj:MeshInstance3D=item.renderer
		if not obj.is_visible_in_tree():continue
		if not item.shadow.is_visible_in_tree() or not obj.transform.is_finite():return false
		if not is_equal_approx(obj.position.y,region.ecology._height(region,item.site)):return false
		if early._clearance(region,item)<=145.:return false
		var box:=obj.mesh.get_aabb()
		for i in 8:
			var p:Vector3=obj.transform*box.get_endpoint(i)
			if region.sample_at(p.x,p.z)<=120.:return false
	return true

func _advance_to(second:int)->void:
	var ticks:=roundi((second-app.valley_clock)*4.)
	for i in ticks:
		var frame:Vector3=region.framing
		var t:float=app.selected_date
		_quarter_steps(1)
		var now:Vector3=region.framing
		zoom=maxf(zoom,absf(log(now.y/frame.y)))
		pan=maxf(pan,Vector2(now.x-frame.x,now.z-frame.z).length()/frame.y)
		continuous=continuous and app.selected_date>=t and region.camera==lens and region.ground.mesh==terrain and now.is_finite() and one_canvas()
		if early.is_visible_in_tree():
			visible_steps+=1
			supported=supported and _grounded() and app.selected_date>920. and app.selected_date<1050.

func _rotation()->bool:
	var valid:=true
	var old:Transform3D=early.home[0].renderer.transform
	for view in ["tilt","top"]:
		f.move_to("region",view,0.)
		for i in 12:
			app._orient(i*TAU/12.)
			valid=valid and old==early.home[0].renderer.transform and _grounded()
			for item in early.home+early.herd:
				var obj:MeshInstance3D=item.renderer
				for corner in 8:
					var v:Vector3=obj.transform*obj.mesh.get_aabb().get_endpoint(corner)
					var screen:Vector2=lens.unproject_position(v)
					valid=valid and Rect2(6.,6.,1268.,708.).has_point(screen)
	app._orient(0.)
	f.move_to("region","tilt",0.)
	return valid

func _switches()->void:
	var gl:=DisplayServer.get_name()!="headless"
	var on:=PackedByteArray()
	if gl:on=await _pixels()
	var angle:Transform3D=lens.transform
	key(KEY_L)
	await flush()
	for layer in ["wildlife","habitation","vegetation"]:
		click(app.layers.rows[layer])
		check(_all_visible(early.home,layer!="habitation") and _all_visible(early.herd,layer!="wildlife") and region.ecology.visible==(layer!="vegetation") and _draws(lens,region.ground),"Only the chosen layer is hidden, including its shadows — "+layer)
		if gl:check(await _pixels()!=on,"Visible change in the rendered scene — "+layer)
		click(app.layers.rows[layer])
	key(KEY_ESCAPE)
	await flush()
	check(lens.transform==angle and not app.moving_time and app.selected_date==966.,"Switches keep the selected year and viewpoint")
	if gl:check(await _pixels()==on,"Original viewport restored byte for byte")

# Search locally, including the southern detour. A single wet point on
# the straight line cannot tell us whether the land areas have separated.
func _connected()->bool:
	var area:=Rect2i(-35,-55,169,114)
	var stack:Array[Vector2i]=[Vector2i.ZERO]
	var seen:={}
	while not stack.is_empty():
		var here:Vector2i=stack.pop_back()
		if here in seen or not area.has_point(here):continue
		seen[here]=true
		if region.sample_at(here.x*128.,here.y*128.)<=0.:continue
		if here==Vector2i(97,17):return true
		for delta:Vector2i in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			stack.append(here+delta)
	return false

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	region=f.regional
	early=region.early
	terrain=region.ground.mesh
	lens=region.camera
	check(not early.inspect and not early.visible,"The early medieval chapter is optional")
	await work_book(app.FLEVO)
	var start:Vector3=region.framing
	await work_book(app.PLAY_ALMERE)
	check(region.framing==start and app.selected_date==350. and app.moving_time and app.journey==app.Leg.OFF and region.lake_name.text=="Lacus Flevo","Unchanged view at the end of the Roman chapter")
	_advance_to(24)
	var wide:Vector3=region.framing
	check(app.selected_date==754. and region.lake_name.visible and region.lake_name.text=="Almere" and not early.visible,"The medieval lake name is visible on the regional map")
	_advance_to(43)
	check(region.framing==wide and app.selected_date==900. and _connected() and not early.visible,"The regional grid connects Urk and Schokland over land at 900")
	_advance_to(65)
	var close:Vector3=region.framing
	var home:Transform3D=early.home[0].renderer.transform
	check(app.selected_date==966. and early.inspect and _all_visible(early.home+early.herd,true) and not region.symbols.urk.visible and _grounded(),"One illustrative farm and herd with no later village")
	key(KEY_SPACE)
	await flush()
	_quarter_steps(4)
	check(not app.moving_time and app.selected_date==966. and region.framing==close,"Pause holds the farm portrait")
	key(KEY_SPACE)
	await flush()
	_advance_to(84)
	check(region.framing==wide and app.selected_date==990. and region.sample_at(6272.,1152.)<0. and _connected(),"Camera returns to the peat neck before it disappears")
	_advance_to(90)
	check(region.framing==wide and app.selected_date==1010. and not _connected(),"The break in the reconstructed grid is visible in the fixed regional view")
	_advance_to(99)
	check(region.framing==wide and app.selected_date==1070. and not _connected() and not early.visible,"Same camera at 1070 shows open water between the two areas")
	_advance_to(106)
	check(not app.moving_time and app.valley_clock<0. and app.selected_date==1100. and region.framing==region.FRAMES.region,"The regular regional framing returns at 1100")
	print("Maximum quarter-second camera changes, logarithmic zoom ",zoom,", relative pan ",pan,", farm samples ",visible_steps)
	check(continuous and pan<.19 and zoom<.19,"One camera, ground mesh and canvas with bounded changes throughout")
	check(supported and visible_steps>80,"Full footprints and all visible corners remain dry during playback")
	await work_book(app.URCH)
	check(region.framing==close and home==early.home[0].renderer.transform and not app.moving_time,"Bookmark reproduces the paused farm")
	check(_rotation(),"The entire farm stays in frame at twelve bearings, oblique and overhead")
	await _switches()
	app.layers.set_layer("habitation",false)
	await work_book(app.PEAT_LAND)
	check(region.framing==wide and not early.visible,"Earlier date restores the same peat overview")
	await work_book(app.URCH)
	check(_all_visible(early.home,false) and _all_visible(early.herd,true),"The habitation switch survives a rewind")
	app.layers.set_layer("habitation",true)
	await work_book(app.CHARTER)
	check(not early.inspect and not app.presentation.active and app.topic.text=="Urch in de oorkonde" and "Otto I" in app.intro.text,"The written evidence is in the reading panel")
	check(app.intro.position.y+app.intro.get_minimum_size().y<=app.key_box.position.y,"The caption clears the key")
	await work_book(app.AELMERE)
	check(region.framing==wide and app.selected_date==754.,"Aelmere bookmark")
	await work_book(app.NARROW)
	check(region.framing==wide and app.selected_date==990.,"Narrowing bookmark matches the chapter")
	await work_book(app.CHANNELS)
	check(region.framing==wide and app.selected_date==1070.,"Channels bookmark")
	await work_book(app.URCH)
	app.pick_year(1832.)
	_quarter_steps(4)
	check(not early.visible and board.surface.get_shader_parameter("erf_yard")==Vector3.ZERO and board.surface.get_shader_parameter("lake_detail")==0.,"No residual objects, yard or water tint in 1832")
	await work_book(app.RIDGE_HOME)
	check(region.p14.visible and not early.inspect and not early.visible and region.camera==lens,"The earlier house on Schokland still uses the shared terrain")
	print("Almere 06K: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
