extends "res://tests/test_fauna_06F.gd"
## Real atlas data, camera, figures, dated clearances and visual switches.
const North=preload("res://scripts/noord_06D.gd")
const Places=preload("res://scripts/plek_06G.gd")
const Layer=preload("res://scripts/bewoning_06E.gd")

func _uplands(r)->void:
	var data=JSON.parse_string(FileAccess.get_file_as_string(North.MOUNTAIN_PATH))
	var grid=JSON.parse_string(FileAccess.get_file_as_string("res://data_glacial_05E/manifest.json")).grid
	var pixels:=Marshalls.base64_to_raw(data.data).decompress(320000,FileAccess.COMPRESSION_DEFLATE)
	check(data.grid==grid and pixels.size()==320000,"ETOPO5 uses the same EPSG:3035 grid and two bytes per cell")
	var aligned:=true
	# Wales, Ardennes, Harz, Scottish Highlands and southern Norway.
	for cell:Vector2i in [Vector2i(42,187),Vector2i(199,268),Vector2i(284,226),Vector2i(53,61),Vector2i(224,24)]:
		aligned=aligned and pixels[(400*cell.y+cell.x)*2]>60
	for cell:Vector2i in [Vector2i(200,198),Vector2i(150,158),Vector2i(214,191)]:
		var j:=2*(400*cell.y+cell.x)
		aligned=aligned and pixels[j]==0 and pixels[j+1]==128
	check(aligned,"Regional highlands stand out, with neutral shade at Urk and the marine plain")
	if DisplayServer.get_name()!="headless":
		var packed:PackedByteArray=r.modern.get_image().get_data()
		var intact:=true
		for j in 160000:
			var p:=((100+j/400)*2048+j%400)*4+2
			intact=intact and packed[p]==pixels[2*j] and packed[p+1]==pixels[2*j+1]
		check(intact,"Both topography bands survive GPU upload below the older habitat maps")

func _camps(r)->void:
	var c=r.camps
	_goto(-6999.,"region")
	c.follow_hunters=true
	f.draw_frame()
	var reachable:bool=r.camera.size<1350. and c.current==Places.Site.HUNTERS and c.hunters.size()==5
	for item in c.hunters:
		var model:MeshInstance3D=item.renderer
		reachable=reachable and model.visible and item.shadow.visible and model.layers==Layer.MASK
		reachable=reachable and c._clearance(r,item)>230.
		reachable=reachable and Rect2(205.,105.,870.,435.).has_point(r.camera.unproject_position(model.global_position))
		reachable=reachable and is_equal_approx(model.global_position.y,r.ecology._height(r,item.site))
	for item in c.dune+c.levee:reachable=reachable and not item.renderer.visible
	check(reachable,"A separate hearth, flint and three people stand on dry terrain in the close view")
	app.layers.set_layer("habitation",false)
	check(not r.camera.get_cull_mask_value(Layer.LAYER),"The stop observes the Bewoning filter")
	app.layers.set_layer("habitation",true)
	c.follow_hunters=false
	f.draw_frame()
	check(r.camera.size>13000. and c.hunter_lens(-6999.)==0.,"Manual overview can leave the automatic camp framing")
	_goto(-6400.,"urk")
	check(not c.visible and c.hunter_lens(-6400.)==0.,"No claim of a continuous occupation until Urk-E4")
	_goto(Places.DUNE_YEAR,"urk")
	check(c.visible and c.current==Places.Site.DUNE and not c.hunters[0].renderer.visible,"The later Urk-E4 vignette remains distinct")

func _ruler_clearance(r)->void:
	var zoom_row:Control=app.gauge.get_parent()
	var old_size:Vector2i=root.size
	var height:float=r.camera.size
	check(app.ruler.is_visible_in_tree() and zoom_row.is_visible_in_tree() and app._ruler_metres()==200,
		"The hunter camp has a 200 m scale beside the zoom row")
	for viewport in [Vector2i(1280,720),Vector2i(1024,768),Vector2i(1728,1117)]:
		root.size=viewport
		await flush()
		var fits:=true
		for span in [75.,380.,height,1820.,3390.,6799.,16999.,37999.,115000.,450000.,1600000.]:
			r.camera.size=span
			var width:float=app._ruler_metres()*f.size.y/r.camera.size
			var end:Vector2=app.ruler.get_global_transform()*Vector2(width+2.,0.)
			fits=fits and width>0. and width<=app.ruler.size.x and end.x<zoom_row.get_global_rect().position.x
		r.camera.size=height
		check(fits,"The entire scale stays left of the zoom controls at "+str(viewport))
	root.size=old_size
	await flush()

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	var r=f.regional
	_uplands(r)
	_goto(-41050.,"region")
	var old:=_poses()
	check(_counts()==Vector3i(4,3,0) and _grounded(),"All seven animals remain on dry Doggerland")
	_goto(-32050.,"region")
	check(_counts()==Vector3i(0,3,0) and _grounded(),"A second pre-maximum reindeer illustration on the plain")
	_goto(-20000.,"region")
	var n=r.north_cover
	check(_counts()==Vector3i.ZERO and not n.visible and n.grasses.visible and n.ink.z>.8,"Sparse ground cover at the glacial maximum without trees or herds")
	check(n.grasses.multimesh.mesh.get_surface_count()==1 and n.blades.get_shader_parameter("low_cover")==true,"The low vegetation has its own grass mesh")
	app.layers.set_layer("vegetation",false)
	check(not n.grasses.visible and r.paint.get_shader_parameter("upland_weight")>.95,"Removing plants keeps mountain relief")
	app.layers.set_layer("vegetation",true)
	var safe:=true
	for t in [-12550.,-10250.]:
		_goto(t,"region")
		safe=safe and _counts()==Vector3i(0,3,0) and n.grasses.visible and n.ink.z<.70
		for a in r.fauna.animals:
			if not a.body.visible:continue
			var k:=floori(r.age_index)
			var clear:Vector2=a.late_distances[k].lerp(a.late_distances[k+1],r.age_index-k)
			safe=safe and minf(clear.x,clear.y)>42. and a.late_place.x>0.
			safe=safe and a.body.position==Vector3(a.late_place.x,72.,a.late_place.y)
			safe=safe and r.camera.is_position_in_frustum(a.body.global_position)
	check(safe,"Late Glacial reindeer on ice-free lowland, clear of the dated shoreline")
	app.layers.set_layer("wildlife",false)
	check(_counts()==Vector3i.ZERO and n.grasses.visible,"Removing animals leaves the tundra vegetation")
	app.layers.set_layer("wildlife",true)
	_goto(-41050.,"region")
	check(old==_poses(),"Reverse playback restores the original Doggerland positions")
	_camps(r)
	check(not n.grasses.visible and r.paint.get_shader_parameter("upland_weight")==0.,"Local maps are free of continental symbols and displacement")
	app._book_date(app.book.get_item_index(app.JAGERS))
	check(app.selected_date==-6999. and r.camps.current==Places.Site.HUNTERS and r.camera.size<1350. and not app.moving_time,
		"Period selection opens a paused hunter-gatherer scene at 7000 BCE")
	await _ruler_clearance(r)
	var stop:=false
	for shot in app.reis.shots:
		if not (shot.start<=-6999. and shot.finish> -6999.):continue
		app._render_tour(shot.at+.5*shot.seconds)
		stop=r.camps.follow_hunters and r.camps.current==Places.Site.HUNTERS and r.camera.size<1350.
		break
	check(stop,"The uninterrupted journey visits the camp without a bookmark")
	print("Prehistorie 07C: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
