extends "res://scripts/works_map_04Y.gd"
## One regional mesh, camera, material and render target across 1850.
## The two sets of controls draw over that same 3D world.
const Terrain=preload("res://scripts/landscape_04Z.gdshader")
const WIER:=Vector3(-38800.,28300.,-21100.)
const FLEVO:=Vector3(-8100.,55500.,18800.)
const BASIN:=Vector3(-7500.,76000.,-3100.)
const NIJKERK:=1967.+283./365.
const REPAIRED:=1945.+216./365.
var attached:=false
var in_works:=false
var region
var breach_open:=false
var east_water:=Vector2.ZERO
var wm_sections:Array=[]
var east_knots:Array=[]

func _land_shader()->Shader:return Terrain
func _paths(works)->bool:
	return embankments.setup(works,"res://data_works_04Z/sections.json","flevo-works-04Z-v1",54,12)
func _extra_scale()->float:
	if mode=="all":return 1.
	return 1.+.16*smoothstep(1850.,1927.,year)

func setup(base,works)->bool:
	if not super.setup(base,works):return false
	# Correct two event dates only in the working copy. Keep the 04C
	# files, hash and independent validation of the original model intact.
	var stages:Array=works.manifest.stages
	stages[10].t=1945.+220./365.
	stages[10].label="9 augustus 1945 · opnieuw bemalen"
	stages[10].info="De hoofdgemalen pompen weer water uit de Wieringermeer."
	stages[13].t=1957.+179./365.
	stages[13].label="29 juni 1957 · einde geregelde afmaling"
	stages[13].info="Het peil is lager dan het diepste maaiveld. Er staan nog plassen."
	works.manifest.drainage[0].redrain=stages[10].t
	works.manifest.drainage[2].end=stages[13].t
	for i in range(9,18):dates.append(float(stages[i].t))
	east_knots=[[dates[12],0.],[1956.+333./366.,.210352044],[1956.+361./366.,.228667277],
		[1957.+58./365.,.240515734],[1957.+86./365.,.249289091],[dates[13],1.]]
	surface.set_shader_parameter("drowned",Color("#629897"))
	var road:Dictionary=embankments.paths.wm_east
	var p:Vector3=road.pts[2]
	var q:Vector3=road.pts[5]
	for item in embankments.fronts:
		if item.id!="wm_east":continue
		wm_sections.append(item.mat)
		item.mat.set_shader_parameter("station",Vector2(item.a,item.b)*road.length)
		item.mat.set_shader_parameter("old_start",Vector2(p.x,p.z))
		item.mat.set_shader_parameter("old_end",Vector2(q.x,q.z))
		item.mat.set_shader_parameter("bypass",Vector2(road.chain[2],road.chain[5])*road.length)
	return true

func attach(field)->void:
	if attached:return
	region=field.regional
	var temporary:=screen
	region.ground.mesh=temporary.get_child(2).mesh
	region.ground.material_override=surface
	region.paint=surface
	region.index=-1
	region.year=-1.
	embankments.reparent(region,false)
	screen=field.wide
	camera=region.camera
	camera.far=235000.
	picture.texture=screen.get_texture()
	temporary.queue_free()
	attached=true
	region.set_year(field.year)
	past(field.year)
	field.draw_frame()

func past(t:float)->void:
	if not attached:return
	in_works=false
	embankments.hide()
	breach_open=false
	water=Vector2.ZERO
	east_water=Vector2.ZERO
	surface.set_shader_parameter("resolution_blend",smoothstep(1800.,1850.,t))
	surface.set_shader_parameter("relief_blend",smoothstep(1600.,1850.,t))
	surface.set_shader_parameter("dry_progress",water)
	surface.set_shader_parameter("later_polders",east_water)

func display(t:float,first:Vector2,last:Vector2)->void:
	if not in_works:
		for node in region.symbols.values()+region.labels.values():node.hide()
		region.river.hide()
		region.north.hide()
		embankments.show()
		surface.set_shader_parameter("resolution_blend",1.)
		surface.set_shader_parameter("relief_blend",1.)
		in_works=true
	breach_open=t>=dates[9] and t<REPAIRED
	for mat in wm_sections:
		mat.set_shader_parameter("straight",t<REPAIRED)
		mat.set_shader_parameter("breached",breach_open)
	east_water=last
	surface.set_shader_parameter("later_polders",last)
	set_date(t,first)

func set_projection()->void:
	super.set_projection()
	if not attached or not in_works:return
	# Keep the original place labels on their 3D anchors during handover.
	# Switching labels must not make the underlying shoreline jump.
	var k:=smoothstep(1850.,1894.,year) if mode=="follow" else 1.
	names.modulate.a=smoothstep(.35,1.,k)
	if k<1.:
		region.set_year(1850.)
		region._update_markers()
		var opacity:=1.-smoothstep(.0,.65,k)
		for node in region.symbols.values():
			node.scale*=maxf(.0001,opacity)
			if opacity<=.0001:node.hide()
		for label in region.labels.values():
			label.modulate.a=opacity
			label.outline_modulate.a=opacity
			if opacity<=.0001:label.hide()
	else:
		for node in region.symbols.values()+region.labels.values():node.hide()

func target()->Vector3:
	if mode=="all":return BASIN
	if mode!="follow" or year<=dates[8]:return super.target()
	if year<dates[9]:return NOP.lerp(WIER,smoothstep(dates[8],dates[9],year))
	return WIER.lerp(FLEVO,smoothstep(dates[11],1950.,year))

func _captions()->void:
	super._captions()
	if not view_ready or muted or year<dates[8]:return
	if breach_open:
		var gap:=embankments.point_at("wm_east",13550./embankments.paths.wm_east.length)
		_gate(gap,false)
		_tag("Dijk doorgebroken",gap,Vector2(93.,-20.),false,true,15)
	if year>=1967.5 and year<dates[14]+.002:
		_gate(embankments.point_at("zf_south",.72),year>=NIJKERK)
		_gate(embankments.point_at("zf_south",.94),year>=dates[14])
	if year>=1950.8:
		_tag("Knardijk",Vector3(-7900,0,25000),Vector2.ZERO,false,true,15)
	if year>=dates[12]:
		_tag("Oostelijk Flevoland",Vector3(3100,0,16800),Vector2.ZERO,false,year<dates[13],17)
	if year>=dates[14]:
		_tag("Zuidelijk Flevoland",Vector3(-18400,0,32700),Vector2.ZERO,false,year<dates[15],17)
	if year>=1963.:
		_tag("Houtribdijk",Vector3(-16700,0,5560),Vector2(-56.,15.),false,true,16)
	if year>=dates[16]:
		_tag("IJsselmeer",Vector3(-8100,0,500),Vector2.ZERO,false,false,17)
		_tag("Markermeer",Vector3(-28600,0,17700),Vector2.ZERO,false,false,18)
