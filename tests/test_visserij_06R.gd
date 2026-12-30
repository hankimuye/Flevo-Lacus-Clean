extends "res://tests/test_landbouw_06H.gd"
## Drive the actual menu, camera, 1890 season and both layer states.
var fleet
var eye:Camera3D
var terrain:Mesh
var chart:PackedFloat32Array
var dock:PackedByteArray
var continuity:=true
var safe:=true
var dry_berth:=false
var widest_shift:=0.
var widest_zoom:=0.
var sea_poses:=0
var moorings:=0
var max_west:=0.

func _count(items:Array)->int:
	var n:=0
	for item in items:
		if item.is_visible_in_tree():n+=1
	return n

func _state()->Array:
	var state:=[board.current,eye.transform,eye.size,board.surface.get_shader_parameter("fishing_wake")]
	for part in fleet.berths+fleet.flotilla+fleet.lots+fleet.underway:
		state.append(part.transform if part.visible else null)
	return state

func _wet(phase:int,p:Vector2)->bool:
	var x:=floori(p.x+80.)+800*(phase%4)
	var y:=floori(p.y-80.)+640*floori(phase*.25)
	return dock[(3200*y+x)*3+1]>180

func _moored()->void:
	var k:=int(board.precinct.phase_pair.x)
	for i in fleet.berths.size():
		var ship:MeshInstance3D=fleet.berths[i]
		if not ship.visible:continue
		moorings+=1
		var length:float=ship.scale.x*(.32 if i<12 else 1.)
		var berth:=Vector2(ship.position.x,ship.position.z)
		for x in [-.21,0.,.21]:
			for z in [-.57,0.,.57]:
				if not _wet(k,berth+Vector2(x,z)*length):dry_berth=true
		if berth.x>152. and berth.x<200.:dry_berth=true

func _crossing()->void:
	for ship in fleet.flotilla:
		if not ship.visible:continue
		var p:=Vector2(ship.position.x,ship.position.z)
		max_west=minf(max_west,p.x)
		if p.length()<840.:
			if p.y<414. and not (p.x>150. and p.x<195.):safe=false
			continue
		sea_poses+=1
		# Nine samples round the illustrated hull, including the bowsprit.
		for x in [-.57,0.,.68]:
			for z in [-.19,0.,.19]:
				var q:Vector2=p+Vector2(x,z).rotated(-ship.rotation.y)*ship.scale.x
				var cell:=Vector2i((q/64.).round())+Vector2i(1250,1250)
				if not Rect2i(0,0,2501,2501).has_point(cell) or chart[cell.y*2501+cell.x]>=0.:safe=false

func _frame()->void:
	var prev:Vector3=board.current
	var t:float=board.year
	app._process(.25)
	var now:Vector3=board.current
	continuity=continuity and eye==board.camera and board.region.ground.mesh==terrain and board.year>t and board.island_focus==1. and board.precinct.active
	widest_shift=maxf(widest_shift,Vector2(now.x-prev.x,now.z-prev.z).length()/prev.y)
	widest_zoom=maxf(widest_zoom,absf(log(now.y/prev.y)))
	_moored()
	_crossing()

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	fleet=board.fish
	eye=board.camera
	terrain=board.region.ground.mesh
	chart=FileAccess.get_file_as_bytes("res://data_regional_base/rce1850_schematic.f32").to_float32_array()
	dock=FileAccess.get_file_as_bytes("res://data_urk_05N/havens.rgb")
	check(not fleet.visible and not fleet.lesson,"Fleet absent on startup")
	await work_book(app.PLAY_FLEET)
	check(fleet.lesson and app.work_playing and app.on_bult and app.presentation.active and app.journey==app.Leg.OFF,"Optional chapter opens from menu")
	check(board.year==1800. and _count(board.amstel.fleet)>=12 and _count(fleet.berths)==0,"Anchorage precedes southern harbour")
	var saved:=[]
	var marks:=[]
	for i in range(1,441):
		_frame()
		if i in [72,100,132,272,440]:marks.append(_count(fleet.berths))
		if i==292:saved=_state()
		if i==220:check(fleet.flotilla[0].position.x<fleet.flotilla[1].position.x,"Leader heading west")
		if i==300:
			var front:Vector3=fleet.flotilla[0].transform.basis.x
			var aft:Vector3=fleet.flotilla[1].transform.basis.x
			check(front.x<0. and aft.x>0. and _count(fleet.flotilla)==3,"Different skippers make different choices")
	print("Mooring counts ",marks," samples ",moorings," regional poses ",sea_poses," westernmost ",max_west)
	print("Maximum shift per 0.25 s ",widest_shift," log zoom ",widest_zoom)
	check(continuity and widest_shift<.19 and widest_zoom<.31,"Same terrain and camera over 440 steps with bounded motion")
	check(marks[0]>0 and marks[0]<marks[1] and marks[1]<marks[2] and marks[3]<marks[2] and marks[4]>marks[3],"Growth, departures and return")
	check(not dry_berth and moorings>10000,"Berths on water inside the harbour, entrance kept clear")
	check(safe and sea_poses>200 and max_west< -66000.,"Hull samples in open regional water through the Marsdiep")
	check(board.year==1900. and not app.work_playing and app.seek.get_parent().get_child(1).text=="1900","Chapter stops at 1900")
	app._seek_works(73.*app.seek.max_value/app.DURATION_V)
	check(saved==_state(),"Seeking backwards reproduces every ship, wake and camera")
	var fixed:Transform3D=fleet.flotilla[0].transform
	app._orient(.76)
	check(eye.transform!=saved[1] and fleet.flotilla[0].transform==fixed,"Orbit leaves the hull registered")
	app._orient(0.)
	board.set_camera("urk",true,0.)
	check(eye.basis.z.y>.999 and fleet.flotilla[0].transform==fixed,"Overhead view")
	board.set_camera("urk",false,0.)
	var i:=0
	for id in app.FLEET_STOPS:
		await work_book(id)
		check(not app.work_playing and fleet.lesson and absf(board.year-app.FLEET_DATES[id])<.00001,"Menu date "+str(id))
		check(app.topic.text==fleet.story(board.year)[1] and app.intro.text==fleet.story(board.year)[2],"Chapter text "+str(id))
		app.bult_buttons[app.bult_buttons.keys()[i]].pressed.emit()
		check(absf(board.year-app.FLEET_DATES[id])<.00001,"Shortcut "+str(i))
		i+=1
	check(_count(fleet.lots)==4 and fleet.lots[2].mesh!=fleet.lots[3].mesh,"Distinct catches at the quay")
	app.layers.set_layer("habitation",false)
	check(not _draws(eye,fleet.lots[2]) and not _draws(eye,fleet.berths[0]) and _draws(eye,board.precinct.old_quays),"Layer hides catches and boats while retaining quays")
	await work_book(app.MARSDIEP)
	check(not _draws(eye,fleet.flotilla[1]) and board.surface.get_shader_parameter("hide_habitation"),"Layer preference follows time")
	app.layers.set_layer("habitation",true)
	check(_draws(eye,fleet.flotilla[1]) and fleet.flotilla[1].is_visible_in_tree(),"Restore at sea")
	var old:float=app.work_clock
	app._choose_speed(.5)
	key(KEY_SPACE)
	await flush()
	app._process(.25)
	key(KEY_SPACE)
	await flush()
	check(not app.work_playing and is_equal_approx(app.work_clock-old,.125),"Space and half speed")
	app._seek_works(app.seek.max_value)
	app._play()
	check(app.work_playing and board.year==1800. and fleet.lesson,"Replay returns to anchorage")
	await work_book(app.VOC)
	check(not fleet.lesson and not fleet.visible and board.pilot.lesson and app.bult_buttons[1819].text=="VOC","Pilot chapter retains its own buttons")
	await work_book(1856)
	check(not fleet.lesson and fleet.visible and _count(fleet.berths)>0 and board.port_only,"Ordinary harbour bookmark")
	await work_book(app.ROWING)
	check(not fleet.visible and not fleet.lesson and board.surface.get_shader_parameter("fishing_wake")==Vector4.ZERO,"No objects or wake in prehistoric view")
	app.pick_year(1950.)
	check(not fleet.visible and not fleet.lesson,"No nineteenth-century symbols in polder era")
	print("Visserij 06R: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
