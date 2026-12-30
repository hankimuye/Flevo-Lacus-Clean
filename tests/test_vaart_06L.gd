extends "res://tests/test_landbouw_06H.gd"
## Drive the actual chapter, including the two fixed-year intervals.
var r
var v
var terrain
var lens
var continuous:=true
var peak_zoom:=0.
var peak_pan:=0.
var ferry_margin:=INF
var cog_margin:=INF
var land_margin:=INF
var held:=true
var ferry_steps:=0
var cog_steps:=0
var walk_step:=0.

func _advance_to(second:int)->void:
	var ticks:=roundi((second-app.valley_clock)*4.)
	for i in ticks:
		var frame:Vector3=r.framing
		var t:float=app.selected_date
		var feet:Vector3=v.visitor.position
		_quarter_steps(1)
		var now:Vector3=r.framing
		peak_zoom=maxf(peak_zoom,absf(log(now.y/frame.y)))
		peak_pan=maxf(peak_pan,Vector2(now.x-frame.x,now.z-frame.z).length()/frame.y)
		continuous=continuous and frame.is_finite() and app.selected_date>=t and one_canvas() and r.camera==lens and r.ground.mesh==terrain
		if v.ferry.is_visible_in_tree():
			ferry_steps+=1
			ferry_margin=minf(ferry_margin,v.clearance(r,v.ferry))
			for actor in v.objects+[v.host]:
				var p:Vector3=actor.position
				land_margin=minf(land_margin,r.sample_at(p.x,p.z))
			if v.seconds>=45. and v.seconds<=80.:
				held=held and r.year==1225. and app.selected_date==1225. and not v.cog.visible
				walk_step=maxf(walk_step,v.visitor.position.distance_to(feet))
		if v.cog.is_visible_in_tree():
			cog_steps+=1
			cog_margin=minf(cog_margin,v.clearance(r,v.cog))
			if v.seconds>=120. and v.seconds<=136.:
				held=held and r.year==1340. and app.selected_date==1340. and not v.landing.visible

func _framed(node:MeshInstance3D,world:Transform3D)->bool:
	for i in 8:
		var screen:Vector2=lens.unproject_position(world*node.mesh.get_aabb().get_endpoint(i))
		if not Rect2(0.,0.,1280.,720.).has_point(screen):return false
	return true

func _turn(ship:bool)->bool:
	var in_frame:=true
	for side in ["tilt","top"]:
		f.move_to("region",side,0.)
		for i in 12:
			app._orient(i*TAU/12.)
			if ship:
				var hull:MeshInstance3D=v.cog.get_child(0)
				in_frame=in_frame and _framed(hull,v.cog.transform*hull.transform)
			else:
				for part in [v.pouch,v.objects[0],v.objects[1],v.objects[2]]:
					in_frame=in_frame and _framed(part,part.transform)
	app._orient(0.)
	f.move_to("region","tilt",0.)
	return in_frame

func _filters()->void:
	var gl:=DisplayServer.get_name()!="headless"
	var on:=PackedByteArray()
	if gl:on=await _pixels()
	var angle:Transform3D=lens.transform
	key(KEY_L)
	await flush()
	click(app.layers.rows.habitation)
	var masked:=true
	for piece in [v.ferry.get_child(0),v.pier,v.visitor.body,v.host.body,v.pouch,v.objects[1],v.objects[2],v.shadows[0],v.cog.get_child(0)]:
		masked=masked and not _draws(lens,piece)
	check(masked and _draws(lens,v.clumps[0]) and _draws(lens,r.ground),"Bewoning masks craft, occupants, possessions and shadows but retains wild plants and terrain")
	if gl:check(await _pixels()!=on,"The rendered farm loses its habitation layer")
	click(app.layers.rows.habitation)
	click(app.layers.rows.vegetation)
	check(_draws(lens,v.pouch) and not v.clumps.any(func(s):return s.visible),"The wild plants alone follow Begroeiing")
	click(app.layers.rows.vegetation)
	click(app.layers.rows.wildlife)
	check(_draws(lens,v.visitor.body) and _draws(lens,v.ferry.get_child(0)),"Dieren does not hide the crew or vessel")
	click(app.layers.rows.wildlife)
	key(KEY_ESCAPE)
	await flush()
	check(lens.transform==angle and not app.moving_time and v.seconds==72.,"Layer controls preserve a paused exchange")
	if gl:check(await _pixels()==on,"All layers restore the same rendered pixels")

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	r=f.regional
	v=r.voyage
	terrain=r.ground.mesh
	lens=r.camera
	check(not v.inspect and not v.visible,"No visitors by default")
	await work_book(app.PLAY_PORT)
	check(app.selected_date==1100. and app.moving_time and app.journey==app.Leg.OFF and r.framing==r.FRAMES.region,"Optional chapter starts at the end of 06K")
	_advance_to(10)
	check(app.selected_date==1120. and not v.visible and not v.ferry.visible,"No later payment at the time of the Stavoren lease")
	_advance_to(45)
	var start:Transform3D=v.ferry.transform
	check(v.ferry.visible and not v.board.visible and not v.cog.visible,"The crew approach the west bank before disembarkation")
	_advance_to(51)
	var arrival:Transform3D=v.ferry.transform
	check(arrival.origin.x>start.origin.x and v.visitor.position.is_equal_approx(arrival*v.DECK),"The chamberlain travels in the open boat")
	key(KEY_SPACE)
	await flush()
	_quarter_steps(2)
	check(not app.moving_time and v.seconds==51. and v.ferry.transform==arrival,"Pause holds the arrival even within the same printed year")
	key(KEY_SPACE)
	await flush()
	_advance_to(60)
	check(v.board.visible and v.visitor.position.x>v.PORT.x and v.visitor.position.x<v.WALK_END.x and v.ferry.position==v.STOP,"The chamberlain leaves the boat by the plank and moves along the landing")
	_advance_to(68)
	check(v.pouch.position.x>v.TABLE.x and v.visitor.position.is_equal_approx(v.VISITOR),"The local payer still holds the money")
	_advance_to(72)
	var exchanged:Transform3D=v.pouch.transform
	check(absf(v.pouch.position.x-v.TABLE.x)<.001 and v.pouch.position.y>v.TABLE.y+60.,"Both hands meet over the trestle")
	_advance_to(77)
	check(v.pouch.position.x<v.TABLE.x and v.host.hands[0].position.y<v.visitor.hands[0].position.y,"The chamberlain receives the pouch and the payer withdraws")
	_advance_to(102)
	check(not v.visible and r.paint.get_shader_parameter("ridge_yard")==Vector4.ZERO and app.selected_date==1280.,"The site clears before the regional Zuiderzee view")
	_advance_to(120)
	var launch_ok:=_turn(true)
	var a:Vector3=v.cog.position
	_advance_to(128)
	var cog:Transform3D=v.cog.transform
	_advance_to(136)
	check(launch_ok and _turn(true),"Hull and rigging fit at both ends of the crossing in all tested views")
	check(a.x<cog.origin.x and cog.origin.x<v.cog.position.x and a.z<v.cog.position.z and v.cog.visible,"A trading cog passes offshore heading southeast")
	_advance_to(150)
	print("Maximum zoom ",peak_zoom,", relative pan ",peak_pan,", visitor step ",walk_step,", ferry clearance ",ferry_margin,", cog ",cog_margin,", land ",land_margin)
	check(ferry_margin>0. and ferry_steps>130 and cog_margin>0. and cog_steps>90,"Hull, oars, rigging and wake corners stay over water")
	check(held and land_margin>180. and walk_step<49.,"The visit and voyage each hold their year and the exchange stays on dry land")
	check(continuous and peak_zoom<.19 and peak_pan<.19 and r.framing==r.FRAMES.region,"One camera and terrain with continuous bounded movement")
	check(not v.visible and not v.inspect and not app.moving_time and app.valley_clock<0. and app.selected_date==1350.,"The regular map returns at 1350")
	await work_book(app.AT_TABLE)
	check(not app.moving_time and v.pouch.transform==exchanged and v.landing.is_visible_in_tree(),"The bookmark restores the exact handover")
	check(_turn(false),"Money, grain, butter and shoes remain in frame at twelve bearings and two angles")
	await _filters()
	await work_book(app.AT_PIER)
	check(v.ferry.transform==arrival and not v.board.visible,"Rewinding restores the same boat and removes the gangplank")
	await work_book(app.AT_SEA)
	check(v.cog.transform==cog and _turn(true),"The cog remains in view on rotation and tilt")
	for example in [[app.URBAR,"Zeven paar schoenen"],[app.AT_NAGELE,"Zilver in Stavoren"],[app.HANSE,"Onderweg naar Kampen"]]:
		await work_book(example[0])
		check(not app.presentation.active and not v.visible and app.topic.text==example[1] and app.intro.position.y+app.intro.get_minimum_size().y<=app.key_box.position.y,"Reading panel fits — "+example[1])
	await work_book(app.PLAY_VISIT)
	app._choose_speed(.5)
	_quarter_steps(8)
	check(v.seconds==40. and app.moving_time,"Direct visit shortcut honours half speed")
	app._choose_speed(1.)
	app.pick_year(1832.)
	_quarter_steps(4)
	check(not v.visible and not v.inspect and not app.moving_time and app.valley_clock<0. and board.surface.get_shader_parameter("ridge_yard")==Vector4.ZERO,"Manual navigation releases the chapter and clears all its objects")
	await work_book(app.URCH)
	check(r.early.visible and not v.visible and r.camera==lens,"The 966 farm remains independent")
	print("Vaart 06L: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
