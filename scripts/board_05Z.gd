extends "res://scripts/board_05Y.gd"

const DISTRICTS:={"wijken":Vector3(2460.,1540.,-193.),"hele_urk":Vector3(1690.,2700.,175.)}
# Absolute shot in chart space. A zero span hands control back to the atlas.
var reisbeeld:=Vector4.ZERO
var reishoek:=0.
var grenzen:=preload("res://scripts/grenzen_07C.gd").new()
var buurten:=preload("res://scripts/oost_06X2.gd").new()
var _dem:Texture2D
var _regional_grid:=false

func setup(base,works)->bool:
	if not super.setup(base,works):return false
	if not buurten.setup(FileAccess.get_file_as_bytes(WATER_FILE).to_float32_array()):return false
	urban.add_child(buurten)
	_dem=surface.get_shader_parameter("local_dem")
	surface.set_shader_parameter("map_style",1.)
	surface.set_shader_parameter("camp_ink",Vector4.ZERO)
	return true

func _shore_grid(on:bool)->void:
	if on==_regional_grid:return
	_regional_grid=on
	if not on:surface.set_shader_parameter("reference_stroke",0.)
	surface.set_shader_parameter("local_dem",reference_fields.forms_b if on else _dem)

func past(t:float)->void:
	reisbeeld=Vector4.ZERO
	grenzen.actief=false
	amstel.hide()
	amstel.patrol=false
	fish.lesson=false
	fish.hide()
	if attached:dorp.clear(self)
	if attached:eiland.clear(self)
	if attached:polder.clear()
	if attached:
		groei.clear()
		leven.clear()
		ijstocht.clear(self)
		morgen.reset(self)
		surface.set_shader_parameter("future_survey",false)
		zee.reset()
		jachthaven.hide()
		koelvervoer.hide()
	picture.self_modulate=Color.WHITE
	if attached:surface.set_shader_parameter("fishing_wake",Vector4.ZERO)
	if attached:pilot.reset(surface)
	super.past(t)
	if attached:_shore_grid(true)

func display(t:float,first:Vector2,last:Vector2)->void:
	if mode in DISTRICTS and present_position<.999:
		mode="follow"
		moving=false
	if attached and _regional_grid:
		region.ecology.clear_map(surface)
		region.north_cover.clear_map(surface)
		region.fauna.clear_map()
		region.camps.clear_map(surface)
		region.farming.clear_map()
		region.p14.hide()
		region.travel.hide()
		region.early.hide()
		region.voyage.hide()
		region.peat_farms.clear_map(surface)
		region.coast.clear_map(surface)
		surface.set_shader_parameter("erf_yard",Vector3.ZERO)
		surface.set_shader_parameter("ridge_yard",Vector4.ZERO)
	_shore_grid(false)
	super.display(t,first,last)

var ijstocht:=preload("res://scripts/ijstocht_07C.gd").new()
var leven:=preload("res://scripts/leven_06Y.gd").new()
var morgen:=preload("res://scripts/toekomst_06X1.gd").new()
var zee:=preload("res://scripts/visreis_06X.gd").new()
var jachthaven:=preload("res://scripts/jachthaven_06X.gd").new()
var koelvervoer:=preload("res://scripts/koelvervoer_06X.gd").new()
var traffic_seconds:=0.
var groei:=preload("res://scripts/groei_06V.gd").new()
var polder:=preload("res://scripts/polder_06U.gd").new()
var eiland:=preload("res://scripts/eiland_06T.gd").new()
var dorp:=preload("res://scripts/dorp_06S.gd").new()
var fish:=preload("res://scripts/visserij_06R.gd").new()
var pilot:=preload("res://scripts/pilotage_06Q.gd").new()
var amstel:=preload("res://scripts/amsterdam_06P.gd").new()

func attach(field)->void:
	if attached:return
	super.attach(field)
	if OS.has_feature("ios"):
		preload("res://scripts/ios_render.gd").configure(field, DisplayServer.screen_get_size(), DisplayServer.screen_get_scale())
	region.add_child(amstel)
	amstel.install()
	region.add_child(pilot)
	pilot.install()
	region.add_child(fish)
	fish.install()
	region.add_child(dorp)
	dorp.install()
	region.add_child(eiland)
	eiland.install()
	region.add_child(polder)
	polder.install(self)
	region.add_child(groei)
	groei.install(self)
	region.add_child(morgen)
	morgen.hide()
	region.add_child(zee)
	zee.install()
	region.add_child(jachthaven)
	jachthaven.install(self)
	region.add_child(koelvervoer)
	koelvervoer.install(self)
	region.add_child(leven)
	leven.install(self)
	region.add_child(ijstocht)
	ijstocht.install()

func animate_traffic(delta:float)->void:
	if not morgen.lesson and not zee.lesson and visible and in_works and koelvervoer.visible:
		traffic_seconds+=minf(delta,.25)
		koelvervoer.move(self,traffic_seconds)
		screen.render_target_update_mode=SubViewport.UPDATE_ONCE

func _early_grid(data:PackedFloat32Array)->void:
	amstel.banks.grid=data

func set_forest_enabled(on:bool)->void:
	super.set_forest_enabled(on)
	if not buurten.groups.is_empty():buurten.present(urban.amount,morgen.year if morgen.lesson else 0.,on)
	if morgen.lesson and morgen.spui!=null:
		# A paused view must react to the layer switch immediately.
		morgen.spui.refresh(self,morgen.year,morgen.seconds)
		morgen.wonen.refresh(self,morgen.year,morgen.seconds)

func _keep_survey()->bool:
	return morgen.lesson and mode=="urk" and not port_only

func _survey_frame()->bool:
	# Keep the same dated shoreline and streets when pulling back to show
	# the boundary. Their reveal still depends on the year, never the zoom.
	return reisbeeld.y>0. or super._survey_frame()

func _valid_view(key:String)->bool:
	return key in DISTRICTS or super._valid_view(key)

func target()->Vector3:
	if reisbeeld.y>0.:return Vector3(reisbeeld.x,reisbeeld.y,reisbeeld.z)
	if mode in DISTRICTS and present_position>=.999:return DISTRICTS[mode]
	if _keep_survey() and held_view.y<=0.:
		var f:=morgen.framing()
		return Vector3(f.x,f.y,f.z)
	if ijstocht.active(self):
		var f:=ijstocht.framing(self)
		return Vector3(f.x,f.y,f.z)
	if leven.lesson and mode=="urk" and not port_only and held_view.y<=0.:
		var f:=leven.framing(year)
		return Vector3(f.x,f.y,f.z)
	if zee.lesson and mode=="urk" and not port_only and held_view.y<=0.:
		var f:=zee.framing()
		return Vector3(f.x,f.y,f.z)
	if groei.lesson and mode=="urk" and not port_only and held_view.y<=0.:
		var f:=groei.framing(year)
		return Vector3(f.x,f.y,f.z)
	if polder.lesson and mode=="urk" and not port_only and held_view.y<=0.:
		var f:=polder.framing(year)
		return Vector3(f.x,f.y,f.z)
	if eiland.lesson and mode=="urk" and not port_only and held_view.y<=0.:
		var f:=eiland.framing(year)
		return Vector3(f.x,f.y,f.z)
	if dorp.lesson and mode=="urk" and not port_only and held_view.y<=0.:
		var f:=dorp.framing(year)
		return Vector3(f.x,f.y,f.z)
	if fish.lesson and mode=="urk" and not port_only and held_view.y<=0.:
		var f:=fish.framing(year)
		return Vector3(f.x,f.y,f.z)
	if pilot.lesson and mode=="urk" and not port_only and held_view.y<=0.:
		var f:=pilot.framing(year)
		return Vector3(f.x,f.y,f.z)
	if amstel.patrol and mode=="urk" and not port_only and held_view.y<=0. and year<1832.:return amstel.focus(year)
	return super.target()

func set_projection()->void:
	super.set_projection()
	if not attached or not in_works or not amstel.is_inside_tree():return
	# Direct entry at the cadastre must show the same beacon and church
	# as a visit via the earlier years. The later grid is already pinned.
	if mode=="urk" and year>=1832. and year<1844. and amstel.banks.grid.is_empty():
		var raw:=FileAccess.get_file_as_bytes(HYDRO).to_float32_array()
		for i in range(0,raw.size(),4):raw[i+1]=raw[i]
		amstel.banks.grid=raw
	amstel.update(self)
	pilot.refresh(self)
	fish.refresh(self)
	dorp.refresh(self)
	eiland.refresh(self)
	polder.refresh(self)
	groei.refresh(self)
	zee.refresh(self)
	jachthaven.refresh(self,year,in_works)
	koelvervoer.refresh(self,year,in_works)
	var clock:=zee.seconds-68. if zee.lesson else traffic_seconds
	koelvervoer.move(self,morgen.seconds if morgen.lesson else clock)
	morgen.refresh(self)
	leven.refresh(self)
	ijstocht.refresh(self)
	if not morgen.lesson:surface.set_shader_parameter("future_survey",_survey_frame() and urban.amount>.001)
	buurten.present(urban.amount,morgen.year if morgen.lesson else 0.,forest_enabled)
	picture.self_modulate=Color.WHITE.lerp(Color(.49,.62,.82),polder.dusk)

# The touch layout draws the same source lines in points, outside the
# downsampled labels. Leave the original attribution on other platforms.
var mobile_credits := false

func _label_offset(text:String,offset:Vector2)->Vector2:
	# Leave the walking route southeast of Ramspol clear.
	if text=="Ramspol" and ijstocht.active(self):return offset
	return super._label_offset(text,offset)

func _captions()->void:
	if in_works and not mobile_credits:buurten.credit(self)
	if grenzen.actief and in_works and not muted:
		grenzen.draw(self)
		return
	if mode in DISTRICTS and in_works and not muted:
		tag_rects.clear()
		if camera.get_cull_mask_value(19):
			for v in [["Urk",170.,-40.],["Urkerhard",2080.,-86.],["Oranjewijk",2700.,-254.],["Zeeheldenwijk",3270.,750.],["Urkervaart",2000.,512.]]:
				_tag(v[0],Vector3(v[1],0.,v[2]),Vector2(0,-15),false,false,15)
		return
	if _keep_survey() and not muted and in_works:
		morgen.captions(self)
		return
	if ijstocht.active(self) and in_works and not muted:
		ijstocht.captions(self)
		return
	if leven.lesson and not muted and in_works and not port_only and mode=="urk":
		leven.captions(self)
		return
	if zee.lesson and not muted and in_works and not port_only and mode=="urk":
		zee.captions(self)
		return
	if groei.lesson and not muted and in_works and not port_only and mode=="urk":
		groei.captions(self)
		return
	if polder.lesson and not muted and in_works and not port_only and mode=="urk":
		polder.captions(self)
		return
	if eiland.lesson and not muted and in_works and not port_only and mode=="urk":
		eiland.captions(self)
		return
	if dorp.visible and dorp.lesson and not muted and in_works and not port_only:
		dorp.captions(self)
		return
	if fish.visible and fish.lesson and not muted and in_works and not port_only:
		fish.captions(self)
		return
	if pilot.visible and not muted and in_works and not port_only and (pilot.lesson or (pilot.merchant.visible and current.y>3000.)):
		pilot.captions(self)
		return
	if amstel.visible and not muted and in_works and not port_only:
		amstel.captions(self)
		return
	super._captions()

func _built_area()->float:
	# Include the eastern streets and the whole industrial estate in
	# the same detail pass, even when the visitor centres on Polderwijk.
	var centre:=Vector2(current.x,current.z)
	var edge:=1.-smoothstep(2650.,3800.,centre.length())
	var close_up:=1.-smoothstep(3210.,5100.,current.y)
	return maxf(super._near_town(),edge*close_up*smoothstep(1946.,1950.,year))

func _goal_scale()->float:
	if reisbeeld.y>0.:return 1.18
	# The two village bookmarks share the same overhead crop too.
	if (leven.lesson or morgen.lesson or zee.lesson or groei.lesson or polder.lesson) and mode=="urk" and not port_only:return 1.18
	return super._goal_scale()

func _position_camera(pitch:float)->void:
	if reisbeeld.y>0.:
		super._position_camera(lerpf(deg_to_rad(reishoek),PI*.5,top))
		camera.position.y+=reisbeeld.w*(1.-top)
		return
	var onboard:=fish.lesson and mode=="urk" and not port_only and held_view.y<=0.
	if onboard:
		var dock:=1.-smoothstep(18.,290.,current.y)
		pitch=lerpf(pitch,lerpf(deg_to_rad(53.),PI*.5,top),dock)
	var local_chapter:=(eiland.lesson or polder.lesson) and mode=="urk" and not port_only and held_view.y<=0.
	if local_chapter:
		pitch=lerpf(pitch,lerpf(deg_to_rad(36.),PI*.5,top),1.-smoothstep(100.,400.,current.y))
	if polder.lesson and local_chapter:
		# A steeper view keeps the quay, entrance and passing hulls
		# distinct. Do not change a player's bearing or overhead choice.
		var s:=polder.clock(year)
		var water_view:=maxf(smoothstep(17.,20.,s)*(1.-smoothstep(23.,27.,s)),smoothstep(48.,51.,s)*(1.-smoothstep(55.,57.,s)))
		water_view=maxf(water_view,smoothstep(86.,88.,s)*(1.-smoothstep(90.,93.,s)))
		var village:=maxf(1.-smoothstep(0.,2.5,s),smoothstep(107.,110.,s))
		pitch=lerpf(pitch,lerpf(deg_to_rad(40.),PI*.5,top),village)
		pitch=lerpf(pitch,lerpf(deg_to_rad(58.),PI*.5,top),water_view)
		var greeting:=smoothstep(39.7,41.7,s)*(1.-smoothstep(42.7,44.2,s))
		pitch=lerpf(pitch,lerpf(deg_to_rad(18.),PI*.5,top),greeting)
	var expanding:=groei.lesson and mode=="urk" and not port_only and held_view.y<=0.
	if expanding:
		var angle:=lerpf(33.,53.,smoothstep(120.,895.,current.y))
		angle=49. if groei.harbour else lerpf(40.,angle,smoothstep(0.,3.,groei.clock(year)))
		pitch=lerpf(deg_to_rad(angle),PI*.5,top)
	var offshore:=zee.lesson and mode=="urk" and not port_only and held_view.y<=0.
	if offshore:pitch=lerpf(deg_to_rad(zee.inclination()),PI*.5,top)
	var future:=_keep_survey() and held_view.y<=0.
	if future:pitch=lerpf(deg_to_rad(morgen.inclination()),PI*.5,top)
	var life:=leven.lesson and mode=="urk" and not port_only and held_view.y<=0.
	if life:pitch=lerpf(deg_to_rad(lerpf(32.,51.,smoothstep(52.,315.,current.y))),PI*.5,top)
	var winter:=ijstocht.active(self)
	if winter:pitch=lerpf(deg_to_rad(ijstocht.inclination(self)),PI*.5,top)
	super._position_camera(pitch)
	if winter:camera.position.y+=ijstocht.framing(self).w*(1.-top)
	if life:camera.position.y+=leven.framing(year).w*(1.-top)
	if future:camera.position.y+=morgen.framing().w*(1.-top)
	if offshore:camera.position.y+=zee.framing().w*(1.-top)
	if expanding:camera.position.y+=groei.framing(year).w*(1.-top)
	if local_chapter:
		var aim:=polder.framing(year).w if polder.lesson else eiland.framing(year).w
		camera.position.y+=aim*(1.-top)
	if dorp.lesson and mode=="urk" and not port_only and held_view.y<=0.:camera.position.y+=dorp.framing(year).w*(1.-top)
	if onboard:camera.position.y+=fish.framing(year).w*(1.-top)
	if pilot.lesson and mode=="urk" and not port_only:
		camera.position.y+=pilot.framing(year).w*(1.-top)
	if amstel.patrol and mode=="urk" and not port_only:
		# The oblique close-up is aimed at the church itself. Its tower
		# stands on the high ground, well above the zero of the water.
		var aim:=smoothstep(1783.,1786.86,year)*(1.-smoothstep(1789.,1809.,year))
		camera.position.y+=54.*aim*(1.-top)

# The close chart stays registered during the whole turn at sea. Replacing
# it with the regional shoreline on the way out would shift the island
# relative to the Vormt and substitute a different sampler under the ship.
func _on_course()->bool:
	if not in_works or mode!="urk":return false
	return (pilot.lesson and year>=1617. and year<1706.) or (fish.lesson and year>=1800. and year<=1900.)

func _near_town()->float:
	return 1. if _keep_survey() or _on_course() else _built_area()

func _use_island(active:bool)->void:
	super._use_island(active or _on_course())

func _frame_island()->void:
	if not _on_course():
		super._frame_island()
		return
	island_focus=1.
	surface.set_shader_parameter("island_focus",1.)
	surface.set_shader_parameter("island_mix",1.)
	_lower_dikes(1.)
