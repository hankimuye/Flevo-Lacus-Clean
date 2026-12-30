extends "res://tests/test_landscape_05M.gd"
## Check both the undated advance and the calendar sequence in the real app.
const North=preload("res://scripts/noord_06D.gd")

func _at_year(t:float)->void:
	app.pick_year(t)
	if f.switching:f.advance_change(1.)
	f.move_to("region","tilt",0.)

func _same_inputs(r)->bool:
	var mat:ShaderMaterial=r.north_cover.crowns
	for key in ["ages","present_line","saale","climate_pair","climate_outer","ice_stop",
			"map_metres","ridge_mix","cover_tiles","cover_ink","empty_ice"]:
		if r.paint.get_shader_parameter(key)!=mat.get_shader_parameter(key):return false
	return true

func _channels(r)->bool:
	var dir:String=r.RIDGE_DIR
	var spec=JSON.parse_string(FileAccess.get_file_as_string(dir+"manifest.json"))
	var old:=FileAccess.get_file_as_bytes(dir+spec.file)
	var packed:PackedByteArray=r.modern.get_image().get_data()
	if packed.size()!=2048*2048*4:return false
	for k in 2048*2048:
		if packed[4*k]!=old[2*k] or packed[4*k+1]!=old[2*k+1]:return false
	for i in 12:
		var b:=North.summarize(r.ecology.chronology.model_grid(i))
		for y in 50:
			for x in 50:
				var j:=4*(y*50+x)
				var p:=4*(2048*y+i*50+x)+2
				if packed[p]!=b[j] or packed[p+1]!=b[j+1]:return false
				p+=4*50*2048
				if packed[p]!=b[j+2] or packed[p+1]!=b[j+3]:return false
	return true

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	f=app.field
	board=app.board
	await flush()
	var r=f.regional
	var n=r.north_cover
	var cam=r.camera
	var terrain=r.ground.mesh
	var grove=n.multimesh
	check(app.unified and board.view_ready and n.dates.size()==12 and n.visible and n.tiles.x==0.,"First map uses the 202 ka source")
	var sample:=PackedByteArray()
	sample.resize(160000)
	sample.fill(5)
	for j in 8:
		sample[j]=1
		sample[j+400]=2
		sample[j+800]=3
		sample[j+1200]=4
		sample[j+1600]=0
		sample[j+8]=3
	var group:=North.summarize(sample)
	check(group.slice(0,8)==PackedByteArray([32,32,32,32,0,0,32,0]) and group[400]==0,"Habitat counts are independent and missing cells do not become trees")
	sample[20]=6
	check(North.summarize(sample).is_empty() and North.summarize(sample.slice(1)).is_empty(),"Reject unknown codes and incomplete grids")
	if DisplayServer.get_name()!="headless":
		check(_channels(r),"Full GPU readback preserves each ridge and coast byte and both bands of all twelve tiles")
	check(n.sample_tiles(-148050.,-1.,0.)==Vector4.ZERO,"No calendar interpolation through the undated interval")
	check(n.palette(-188050.,-1.)==n.palette(0.,0.) and n.palette(-130050.,-1.)==n.palette(0.,1.),"Matched palette at both episode endpoints")
	app._go_stage(.46)
	var at_max:Vector4=n.ink
	check(r.stage>=0. and n.tiles==Vector4(1.,2.,1.,1.) and not n.visible,"Relative ice advance reaches the maximum without trees")
	app._go_stage(.54)
	check(n.ink==at_max and n.tiles==Vector4(2.,3.,0.,1.),"No visible source change at the standstill")
	app._go_stage(.75)
	check(not n.visible and r.camera.size<60000.,"Local till view has no oversize tree symbols")
	var continuous:=true
	for j in range(3,North.CENTRES.size()-1):
		var t:float=1950.-1000.*North.CENTRES[j]
		continuous=continuous and n.palette(t-.05,-1.).is_equal_approx(n.palette(t+.05,-1.))
	check(continuous,"Colour and woodland controls meet continuously at all intermediate dates")
	_at_year(-123050.)
	var warm:Vector4=n.tiles
	check(n.visible and n.ink.x==1. and warm.x==4. and _same_inputs(r),"Eemian terrain and canopy share the 125 ka data and the same coast")
	check(r.paint.get_shader_parameter("empty_ice")==1. and n.ice_free(n.empty_early,8.)==1.,"Empty ice fields are not mistaken for a nearby glacier")
	app._orient(.69)
	f.move_to("region","top",0.)
	check(n.multimesh==grove and _same_inputs(r) and n.tiles==warm,"Rotation and overhead view retain the same groves")
	app._orient(0.)
	_at_year(-98050.)
	var richer:float=n.ink.x
	_at_year(-88050.)
	check(richer>.5 and n.ink.x<.1,"Early Weichselian opening follows a woodland recovery")
	_at_year(-23550.)
	check(not n.visible and n.ink.z>.65 and n.tiles.x==7. and n.tiles.y==8. and r.northern_labels["Doggerland"].visible,"Cold plain is sparse even where models suggest taiga")
	app._book_date(app.book.get_item_index(app.ALLEROD))
	check(app.selected_date==-11550. and not app.moving_time and n.visible and _same_inputs(r),"Allerød bookmark restores woodland using the DATED-1 mask")
	var scene:Vector4=n.ink
	app._book_date(app.book.get_item_index(app.DRYAS))
	check(app.selected_date==-10250. and not n.visible and n.ink.x<.1 and not app.moving_time,"Younger Dryas bookmark returns to open ground")
	_at_year(-9050.)
	check(n.visible and n.ink.x>scene.x and n.tiles.z==1.,"Woodland returns after the cold spell")
	_at_year(-11550.)
	check(n.ink==scene and n.multimesh==grove and _same_inputs(r),"Backward seek reproduces the same symbols")
	app._line_changed(false)
	check(n.ink==scene and _same_inputs(r),"Reference coastline has no effect on tree placement")
	_at_year(-9020.)
	check(not n.visible and n.tiles.w==0.,"The valley approach retires continental vegetation")
	app._book_date(app.book.get_item_index(app.GROVE_EXAMPLE))
	check(r.ecology.visible and not n.visible and n.tiles==Vector4.ZERO,"Schokland uses only its own regional woodland")
	_at_year(-123050.)
	check(n.tiles==warm and n.visible and not r.ecology.visible,"Reverse from the Holocene to the Eemian")
	app.pick_year(app.MODERN_DATE)
	check(not n.visible and r.paint.get_shader_parameter("cover_tiles")==Vector4.ZERO,"A direct jump to Heden removes all continental symbols")
	_at_year(-123050.)
	check(n.visible and n.tiles==warm and n.multimesh==grove and terrain==r.ground.mesh and cam==r.camera,"Same terrain, camera and symbols after returning from Heden")
	print("Vegetatie 06D: %d passed, %d failed"%[passed,failed])
	quit(0 if failed==0 else 1)
