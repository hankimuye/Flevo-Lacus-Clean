extends "res://scripts/board_05N.gd"

const FOREST:=Vector3(1370.,3020.,-1010.)
const CROSSING:=Vector3(2470.,8520.,3570.)
const NORTH_ROAD:=Vector3(5850.,9900.,-1030.)
var lanes:=preload("res://scripts/routes_05O.gd").new()
var forest_enabled:=true

func set_forest_enabled(on:bool)->void:
	if forest_enabled==on:return
	forest_enabled=on
	surface.set_shader_parameter("forest_enabled",on)
	if not attached or not in_works:return
	# A paused view also needs the new canopy, ground colour and caption.
	lanes.show_time(surface,year,camera.size,coast_weight,forest_enabled)
	screen.render_target_update_mode=SubViewport.UPDATE_ONCE
	names.queue_redraw()

func setup(base,works)->bool:
	if not super.setup(base,works):return false
	return lanes.setup(local_textures.types_a)

func attach(field)->void:
	if attached:return
	super.attach(field)
	region.add_child(lanes)

func past(t:float)->void:
	if attached:lanes.clear_view(surface)
	super.past(t)

func _valid_view(key:String)->bool:
	return key=="routes" or super._valid_view(key)

func _route_frame()->Vector3:
	var far:=Vector3(5090.,7620.,-1880.)
	var frame:=_flight(far,Vector3(3890.,5760.,1050.),smoothstep(1948.5,1951.,year))
	frame=_flight(frame,FOREST,smoothstep(1952.55,1955.8,year))
	var planted:=smoothstep(1955.8,1958.5,year)*(1.-smoothstep(1960.,1963.,year))
	if planted>0.:frame=_flight(frame,Vector3(1460.,2230.,-1340.),planted)
	frame=_flight(frame,CROSSING,smoothstep(1963.5,1968.,year))
	frame=_flight(frame,NORTH_ROAD,smoothstep(1970.65,1972.82,year))
	frame=_flight(frame,Vector3(6290.,10600.,-2540.),smoothstep(1973.,1975.,year))
	frame=_flight(frame,FOREST,smoothstep(1977.,1987.,year))
	frame=_flight(frame,Vector3(1160.,1350.,-1250.),smoothstep(1987.,1996.,year))
	return _flight(frame,Vector3(820.,1550.,-405.),smoothstep(.1,.94,present_position))

func target()->Vector3:
	if mode=="routes":return _route_frame()
	var frame:=super.target()
	if mode=="urk" and not port_only:
		var visit:=smoothstep(1950.,1956.,year)*(1.-smoothstep(1963.,1969.,year))
		if visit>0.:return _flight(frame,Vector3(1070.,2660.,-695.),visit)
	return frame

func _near_town()->float:
	var vicinity:=(1.-smoothstep(3210.,5100.,current.y))*(1.-smoothstep(2180.,3800.,Vector2(current.x,current.z).length()))
	return maxf(super._near_town(),vicinity*smoothstep(1946.,1950.,year))

func set_projection()->void:
	super.set_projection()
	if not attached or not in_works:return
	lanes.show_time(surface,year,camera.size,coast_weight,forest_enabled)

func _captions()->void:
	if mode!="routes" or present_phase>.5:
		super._captions()
	elif in_works and not muted:
		tag_rects.clear()
		_tag("Urk",Vector3(160.,52.,-42.),Vector2(-26.,-20.),false,false,18)
		_tag("IJsselmeer",Vector3(-730.,0.,180.),Vector2.ZERO,false,false,16)
		if year>=Structure.K_OPEN-.0000001:_tag("Ketelbrug",Vector3(3550.,8.,5530.),Vector2(-45.,-21.),false,false,14)
		if year>=1946.:_tag("Emmeloord",Vector3(10540.,0.,-5290.),Vector2(0.,-21.),false,false,16)
	if muted or not in_works or year<1946. or current.y>15500. or current.y<995.:return
	if year>=Structure.K_OPEN-.0000001:_tag("A6",Vector3(4820.,5.,4119.),Vector2(27.,4.),false,false,16)
	if forest_enabled and year>=1956.:_tag("Urkerbos",Vector3(1240.,18.,-1640.),Vector2.ZERO,false,false,16)
	if year>=1952.:_tag("Domineesweg",Vector3(3110.,4.,1397.),Vector2(0.,17.),false,false,14)
	if year>=1957. and current.y<5150.:_tag("Staartweg",Vector3(2030.,5.,-907.),Vector2(0.,19.),false,false,14)
	if year>=1959.6 and current.y<5150.:_tag("Vormtweg",Vector3(878.,5.,-1875.),Vector2(-45.,-16.),false,false,14)
	if year>=1947. and current.y>1700.:_tag("Urkerweg",Vector3(1700.,5.,472.),Vector2(0.,-17.),false,false,14)
