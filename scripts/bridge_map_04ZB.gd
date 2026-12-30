extends "res://scripts/works_map_04Z.gd"
const Structure=preload("res://scripts/bridges_04ZB.gd")
const PATCH:="res://data_bridges_04ZB/kampereiland.bin"
const KETEL:=Vector3(3569.5,790.,5510.5)
const RAM:=Vector3(16954.,426.,5485.5)
var bridges:=Structure.new()
var local_patch:ImageTexture
var local_edges:ImageTexture
var connected:=false


func setup(base,works)->bool:
	if not super.setup(base,works):return false
	var raw:=FileAccess.get_file_as_bytes(PATCH)
	if raw.size()!=64*64*4 or FileAccess.get_sha256(PATCH)!="8d50e0a32e612bb4e40955157296d2410543a976676e11f69561fe8af5e8139c":return false
	local_patch=ImageTexture.create_from_image(Image.create_from_data(64,64,false,Image.FORMAT_RF,raw))
	surface.set_shader_parameter("ramspol_grid",local_patch)
	var banks:="res://data_bridges_04ZB/banks.rgf"
	var data:=FileAccess.get_file_as_bytes(banks)
	if data.size()!=512*256*8 or FileAccess.get_sha256(banks)!="2e5fa7107142151ded3543d6ea12e53f60fe6383a6526a3d1016c2a29cd0166e":return false
	local_edges=ImageTexture.create_from_image(Image.create_from_data(512,256,false,Image.FORMAT_RGF,data))
	surface.set_shader_parameter("close_shores",local_edges)
	return true

func attach(field)->void:
	if attached:return
	super.attach(field)
	region.add_child(bridges)
	bridges.build()
	bridges.hide()
	connected=true

func past(t:float)->void:
	super.past(t)
	if not attached:return
	bridges.hide()
	if connected and bridges.last_year>1850.:bridges.update_year(t)
	surface.set_shader_parameter("accretion",0.)
	surface.set_shader_parameter("edge_detail",0.)

func display(t:float,first:Vector2,last:Vector2)->void:
	# Gradual silting is a visual scenario. No dated outline is inferred
	# from the year printed on the 1955 sheet.
	surface.set_shader_parameter("accretion",smoothstep(1850.,1934.,t))
	bridges.show()
	bridges.update_year(t)
	super.display(t,first,last)

func _valid_view(key:String)->bool:
	return key in ["ketel","ram"] or super._valid_view(key)

func _flight(base:Vector3,goal:Vector3,amount:float)->Vector3:
	if amount<=0.:return base
	if amount>=1.:return goal
	var z:=exp(lerpf(log(base.y),log(goal.y),amount))
	var p:=base.lerp(goal,inverse_lerp(base.y,goal.y,z))
	p.y=z
	return p

func target()->Vector3:
	if mode=="ketel":return KETEL
	if mode=="ram":return RAM
	var frame:=super.target()
	if mode!="follow":return frame
	if year>=1946. and year<1950.:
		var u:=smoothstep(1946.,1947.,year)*(1.-smoothstep(1949.40,1950.,year))
		# Use a fixed wide starting point while zooming. The shared
		# view then rejoins the older tour without a position jump.
		return _flight(frame,RAM,u)
	if year>=1968.61 and year<1974.9:
		var u:=smoothstep(1968.61,1968.94,year)*(1.-smoothstep(1970.66,1974.9,year))
		return _flight(frame,KETEL,u)
	return frame

func set_projection()->void:
	super.set_projection()
	if not connected or not in_works:return
	# Keep the approach landforms readable in close-up. At basin scale
	# these two narrow crossings are identified by their names.
	surface.set_shader_parameter("edge_detail",1.-smoothstep(1500.,3400.,camera.size))
	var near:=1.-smoothstep(2500.,12500.,camera.size)
	bridges.ketel.visible=year>=Structure.WORKS and near>.001
	bridges.ram.visible=year>=1940.9 and near>.001
	# Prevent the wide-view dike symbols from obscuring the road deck.
	if current.y<3000.:embankments.show_at(year,maxf(11.,camera.size*.011))

func _captions()->void:
	super._captions()
	if not connected or muted or not in_works:return
	var k:=Structure.K_CENTRE
	var r:=Structure.R_CENTRE
	if current.y<2500. and absf(current.x-k.x)<800.:
		_tag("Kamperhoek",Structure.K_SOUTH,Vector2(112.,40.),false,false,16)
		_tag("Zwolse Hoek",Structure.K_NORTH,Vector2(97.,58.),false,false,16)
		_tag("Ketelmeer",k+Vector3(325,0,320),Vector2.ZERO,false,false,18)
		_tag("IJsselmeer",k+Vector3(-340,0,-305),Vector2.ZERO,false,false,18)
		if year>=1970.22:
			var leaf:Vector3=bridges.valves[0].global_position
			_tag("Beweegbaar deel",leaf,Vector2(-108.,-38.),true,true,15)
		elif year>=Structure.PIERS:
			var p:=bridges.columns[6].global_position
			_tag("Pijlers",p,Vector2(72.,43.),false,false,15)
	elif current.y<2000. and absf(current.x-r.x)<500.:
		_tag("Ramsdiep",r+Vector3(-91,0,-138),Vector2(-46.,0),false,false,16)
		_tag("Ramsgeul",r+Vector3(103,0,65),Vector2(53.,0),false,false,16)
		_tag("Kampereiland",Structure.R_SOUTH,Vector2(140.,46.),false,false,17)
		_tag("Noordoostpolder",Structure.R_NORTH,Vector2(-146.,-83.),false,false,17)
		if year>=Structure.RAM2:
			_tag("Brugklep",bridges.ram.to_global(Vector3(38.,39.,0.)),Vector2(65.,-10.),true,true,15)
	elif current.y>=2500.:
		if year>=Structure.WORKS:_tag("Ketelbrug",k,Vector2(-60.,21.),true,year<Structure.K_OPEN,15)
		if year>=1947.:_tag("Ramspolbrug",r,Vector2(71.,14.),true,year<Structure.R_OPEN,15)
