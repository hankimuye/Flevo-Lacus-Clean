extends "res://scripts/board_05O.gd"
## Camera paths use map coordinates and the same underlying year as the
## coast, building stock, roads and bridge. No scene switches at the cuts.
const LOCK_ROAD:=Vector3(3690.,5650.,890.)
const EDGE:=Vector3(1160.,1350.,-1250.)
const BOTH:=Vector3(820.,1550.,-405.)
const HIGHWAY:=Vector3(6200.,10600.,-2500.)
var touring:=false

func set_camera(key:String,above:bool,seconds:float=1.35)->void:
	if key!="urk":touring=false
	super.set_camera(key,above,seconds)

func past(t:float)->void:
	touring=false
	super.past(t)

func _fly(a:Vector3,b:Vector3,begin:float,end:float)->Vector3:
	# Normalizing first also supports intervals of a few weeks.
	var u:=smoothstep(0.,1.,inverse_lerp(begin,end,year))
	if is_equal_approx(a.y,b.y):return a.lerp(b,u)
	return _flight(a,b,u)

func _village_frame()->Vector3:
	var port:=_fly(KERN,KAAI,1850.,1903.)
	return _fly(port,Vector3(311.,770.,182.),1914.,1936.)

func _tour_frame()->Vector3:
	if year<1939.:return _fly(_village_frame(),ISLE,1936.8,1939.)
	if year<=1943.:return ISLE
	if year<=1948.6:return _fly(ISLE,Vector3(5090.,7620.,-1880.),1943.,1948.4)
	if year<=1953.:return _fly(Vector3(5090.,7620.,-1880.),LOCK_ROAD,1948.6,1951.5)
	if year<=1962.:return _fly(LOCK_ROAD,FOREST,1953.,1956.7)
	if year<=1965.5:return _fly(FOREST,CROSSING,1962.,1965.5)
	if year<=Structure.K_OPEN:return _fly(CROSSING,KETEL,1965.5,1967.91)
	if year<=1970.75:return _fly(KETEL,CROSSING,Structure.K_OPEN,1970.75)
	if year<=1973.:return _fly(CROSSING,NORTH_ROAD,1970.75,1972.92)
	if year<=1976.:return _fly(NORTH_ROAD,HIGHWAY,1973.,1975.8)
	if year<=1984.:return _fly(HIGHWAY,KOM,1976.,1979.5)
	if year<=1990.:return _fly(KOM,ISLE,1984.,1989.6)
	var ward:=_fly(ISLE,EDGE,1990.,1996.)
	return _flight(ward,BOTH,smoothstep(.03,.88,present_position))

func target()->Vector3:
	if mode=="urk" and touring and not port_only:return _tour_frame()
	if mode=="follow":
		# Start and end at the exact regional handovers. The island is
		# seen twice: first its harbours, later the young forest.
		if year>=1850. and year<1927.:
			if year<1855.:return _fly(OLD,KERN,1850.,1855.)
			return _fly(_village_frame(),NORTH,1907.,1927.)
		if year>=1958. and year<1965.:
			if year<1961.:return _fly(FLEVO,FOREST,1958.,1960.5)
			return _fly(FOREST,FLEVO,1962.5,1965.)
		if year>=1970.66 and year<1974.9:
			if year<1972.92:return _fly(KETEL,NORTH_ROAD,1970.66,1972.65)
			return _fly(NORTH_ROAD,FLEVO,1973.26,1974.9)
	return super.target()

func _goal_scale()->float:
	var scale_at_end:=super._goal_scale()
	if mode=="follow" and year>=1850. and year<1927.:
		var close:=smoothstep(1850.,1855.,year)*(1.-smoothstep(1907.,1927.,year))
		return lerpf(scale_at_end,1.28,close)
	return scale_at_end

func set_projection()->void:
	super.set_projection()
	if not attached or not in_works or mode!="follow":return
	if year>=1850. and year<1894.:
		# The original handover faded labels all the way to 1894.
		# The village now arrives earlier. Keep regional symbols off roofs.
		var leave:=smoothstep(1850.18,1851.55,year)
		for node in region.symbols.values():
			if leave>=1.:node.hide()
			else:node.scale*=maxf(.0001,1.-leave)
		for label in region.labels.values():
			label.modulate.a*=1.-leave
			label.outline_modulate.a*=1.-leave
		names.modulate.a=smoothstep(1851.55,1852.65,year)

func _captions()->void:
	super._captions()
	if not in_works or muted or mode=="routes" or not (mode=="follow" or touring):return
	if year>=1946. and current.y>5400. and current.y<13000.:
		_tag("Emmeloord",Vector3(10540.,0.,-5290.),Vector2(0.,-21.),false,false,16)
	if year>=Structure.K_OPEN and current.y>4800. and current.y<12500.:
		_tag("Ketelbrug",Vector3(3550.,8.,5530.),Vector2(-45.,-21.),false,false,14)
