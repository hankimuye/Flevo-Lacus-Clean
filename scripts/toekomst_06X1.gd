extends Node3D
## A detachable, reversible scenario over the modern survey. Seconds are
## presentation time. Intermediate years are an illustrated sequence.
const PathTrack=preload("res://scripts/visserij_06R.gd")
const YEARS:=[[0.,2027.],[9.,2027.75],[15.,2028.4],[17.,2028.55],[25.,2030.],
	[32.,2031.48],[38.,2031.92],[43.,2032.42],[49.,2033.58],[57.,2034.85],
	[65.,2036.],[72.,2037.3],[84.,2039.1],[91.,2040.],[110.,2040.]]
const SHOTS:=[
	[0.,525.,1480.,75.,0.],[2.,1350.,2100.,934.,-8.],
	[4.,2610.,520.,1540.,-18.],[6.,2620.,460.,1540.,-18.],
	[9.,3210.,643.,735.,-19.],[13.,3425.,583.,472.,-18.],
	[14.8,2590.,1650.,429.,-11.],[17.,406.,862.,212.,6.],
	[19.,310.,220.,189.,6.],[21.,303.,115.,190.,6.],[23.,292.,137.,188.,6.],
	[25.,507.,1190.,615.,0.],[28.,1870.,1160.,2100.,0.],
	[32.,1890.,925.,2150.,0.],[34.,1950.,928.,2122.,1.],
	[38.,3920.,2930.,254.,0.],[40.,3820.,2180.,218.,-6.],
	[43.,3824.,464.,-152.,2.],[46.,3824.,152.,-152.,2.],[49.,3824.,198.,-152.,2.],
	[51.,3350.,1840.,580.,2.],[54.,1950.,1230.,2180.,4.],
	[57.,1948.,262.,2138.,14.],[60.,1948.,252.,2138.,14.],
	[63.,2490.,1680.,1520.,-10.],[66.,3330.,1000.,853.,-18.],
	[71.,3410.,1480.,-535.,-13.],[75.,3680.,1170.,-718.,-13.],
	[79.,3180.,998.,-248.,-17.],[83.,3180.,925.,-244.,-17.],
	[86.,3100.,1130.,-220.,-10.],[90.,1570.,2180.,45.,-3.],
	[94.,389.,920.,78.,16.],[96.,393.,930.,64.,16.],
	[100.,701.,1640.,-215.,9.],[104.,1070.,2160.,-54.,4.],
	[109.,1610.,3840.,565.,0.],[110.,1610.,3840.,565.,0.]]
var seconds:=0.
var year:=2027.
var lesson:=false
var haven
var wonen
var spui
var kade
var ring:=PackedVector3Array()

func seek(s:float)->void:
	seconds=s
	year=PathTrack.interpolate(YEARS,s,1)

func framing()->Vector4:
	return Vector4(PathTrack.interpolate(SHOTS,seconds,1),PathTrack.interpolate(SHOTS,seconds,2,true),
		PathTrack.interpolate(SHOTS,seconds,3),PathTrack.interpolate(SHOTS,seconds,4))

func inclination()->float:
	var angle:=43.
	for shot in [[18.,21.,23.,25.,-10.],[42.,45.,48.,51.,-12.],[54.,57.,60.,63.,-14.]]:
		angle+=float(shot[4])*smoothstep(shot[0],shot[1],seconds)*(1.-smoothstep(shot[2],shot[3],seconds))
	return angle+14.*smoothstep(95.,109.,seconds)

func reset(b)->void:
	if lesson:
		b.jachthaven.set_works(0.)
		b.surface.set_shader_parameter("spui_age",0.)
		b.surface.set_shader_parameter("future_survey",false)
	lesson=false
	hide()
	seek(0.)

# Only the guided tour calls prepare in advance. Each call resumes a
# single batch while this branch of the scene tree is still hidden.
signal _next_batch
var _prepared_port

func _read_field(path:String)->PackedFloat32Array:
	var file:=FileAccess.open(path,FileAccess.READ)
	var values:=PackedFloat32Array()
	# The survey is compressed in a mounted map pack. Decode in small
	# blocks, then share the same height field between homes and bridge.
	const BLOCK:=512*1024
	var length:=file.get_length()
	for offset in range(0,length,BLOCK):
		if offset>0:await _next_batch
		values.append_array(file.get_buffer(mini(BLOCK,length-offset)).to_float32_array())
	return values

func prepare(b)->void:
	if _prepared_port!=null:return
	if _next_batch.has_connections():
		_next_batch.emit()
		return
	# Instantiate each group just as its child nodes can be attached.
	# Closing the scene midway must leave no detached models behind.
	var ground:=await _read_field(b.WATER_FILE)
	spui=preload("res://scripts/spuiweg_06X1.gd").new()
	add_child(spui)
	spui.install(b,ground)
	await _next_batch
	wonen=preload("res://scripts/wonen_06X1.gd").new()
	add_child(wonen)
	await wonen.install(b,ground,_next_batch)
	ground=PackedFloat32Array()
	var port:=preload("res://scripts/servicehaven_06X1.gd").new()
	add_child(port)
	await port.install(b,_next_batch)
	await _next_batch
	kade=preload("res://scripts/kadewerk_06X1.gd").new()
	add_child(kade)
	kade.install()
	_register(self)
	var hydro:=await _read_field(b.HYDRO)
	ring=await _coast(hydro)
	_prepared_port=port

func refresh(b)->void:
	if not lesson:return
	visible=b.mode=="urk" and not b.port_only and b.in_works
	b.surface.set_shader_parameter("future_survey",visible)
	if not visible:return
	# A direct jump or the standalone scenario needs every batch now.
	if haven==null:
		prepare(b)
		while _next_batch.has_connections():_next_batch.emit()
		haven=_prepared_port
	kade.refresh(year,seconds)
	b.jachthaven.set_works(kade.opening)
	haven.refresh(b,year,seconds)
	wonen.refresh(b,year,seconds)
	spui.refresh(b,year,seconds)

func _register(node:Node)->void:
	if node is VisualInstance3D:node.layers=1<<18
	for child in node.get_children():_register(child)

# Trace zero crossings on the existing 8 m Kadaster 1924 distance field.
# Each crossing is identified by its grid edge, never by rounded coordinates.
# The historical hydrography file has no saddle cells or exact zeros.
func _coast(values:PackedFloat32Array)->PackedVector3Array:
	var xy:={}
	var links:={}
	var ids:=[0,1,514,513,0]
	for z in range(160,335):
		if z==220 or z==280:await _next_batch
		for x in range(135,373):
			var base:=513*z+x
			var dry:=values[base*4+1]>0.
			if (values[(base+1)*4+1]>0.)==dry and (values[(base+513)*4+1]>0.)==dry and (values[(base+514)*4+1]>0.)==dry:continue
			var edges:=[]
			for j in 4:
				var a:int=base+ids[j]
				var b:int=base+ids[j+1]
				var h:=values[4*a+1]
				var k:=values[4*b+1]
				if (h>0.)==(k>0.):continue
				var edge:=mini(a,b)*2+(j%2)
				edges.append(edge)
				if xy.has(edge):continue
				var p:=Vector3(a%513,0,a/513)
				var q:=Vector3(b%513,0,b/513)
				xy[edge]=Vector3(-1344.,0.,-2304.)+8.*p.lerp(q,h/(h-k))
				links[edge]=[]
			if edges.size()!=2:return PackedVector3Array()
			links[edges[0]].append(edges[1])
			links[edges[1]].append(edges[0])
	var ring_line:=PackedVector3Array()
	var used:={}
	for anchor in links:
		if used.has(anchor):continue
		var points:=PackedVector3Array()
		var cur:int=anchor
		var previous:=-1
		while not used.has(cur):
			if links[cur].size()!=2:return PackedVector3Array()
			used[cur]=true
			points.append(xy[cur])
			var options:Array=links[cur]
			var next:int=options[1] if options[0]==previous else options[0]
			previous=cur
			cur=next
		if cur==anchor and points.size()>ring_line.size():
			points.append(points[0])
			ring_line=points
	return ring_line

func _island(b)->void:
	var weight:=smoothstep(99.,104.,seconds)
	if weight<=0. or ring.is_empty():return
	var p:=PackedVector2Array()
	# The orthographic projection is affine. Compute the map basis once
	# for this frame, retaining the player's live camera bearing.
	var c:Vector2=b.project(Vector3.ZERO)
	var dx:Vector2=(b.project(Vector3(1000.,0.,0.))-c)*.001
	var dz:Vector2=(b.project(Vector3(0.,0.,1000.))-c)*.001
	for v in ring:p.append(c+v.x*dx+v.z*dz)
	var width:=lerpf(3.5,2.95,smoothstep(102.,109.,seconds))
	b.names.draw_polyline(p,Color(.04,.15,.18,.24*weight),width+5.,true)
	b.names.draw_polyline(p,Color(.13,.17,.16,.85*weight),width+1.7,true)
	b.names.draw_polyline(p,Color(1.,.875,.48,weight),width,true)

func captions(b)->void:
	b.tag_rects.clear()
	_island(b)
	if not b.camera.get_cull_mask_value(19):return
	for label in [["Urk",142.,-57.,17],["Port of Urk",2550.,1510.,15],
			["Oranjewijk",2680.,-230.,15],["Zeeheldenwijk",3260.,794.,15],["Urkerbos",1310.,-1500.,15],
			["IJsselmeer",-660.,510.,16]]:
		if label[0]=="Urkerbos" and not b.forest_enabled:continue
		if b.current.y>=760.:
			b._tag(label[0],Vector3(label[1],0.,label[2]),Vector2(0,-18),false,false,label[3])
	if b.current.y>812. and year>=2032.:
		b._tag("Servicehaven",Vector3(1600.,0.,2310.),Vector2(0,16),false,false,15)
	if b.current.y>1000. and year>=2031.:
		b._tag("Spuiweg",Vector3(4090.,0.,701.),Vector2(32,-15),false,false,14)
	if year>=2036. and b.current.y>500.:
		b._tag("Urk Oost",Vector3(3170.,0.,-285.),Vector2(0,-12),false,false,15)
	if seconds>=17. and seconds<24. and b.current.y>380.:
		b._tag("Oosthaven",Vector3(291.,0.,191.),Vector2(0,-14),false,false,14)

func story()->Array:
	if seconds<7.:return ["PORT OF URK","Werken achter de dijk","Het bedrijventerrein Port of Urk ligt achter de dijk. Aan de kant van het IJsselmeer is een haven voor schepen gepland."]
	if seconds<16.:return ["ZEEHELDENWIJK","Huizen langs de vaart","In Het Nieuwe Dorp wonen al mensen. De volgende buurt heet De Akkers. De rechte lijnen van de akkers en de sloten komen terug in de straten van de wijk."]
	if seconds<25.:return ["OOSTHAVEN","Ruimte voor de kraan","De gemeente wil een kilometer kademuur vervangen. Tijdens het werk moeten de boten weg. Daarna kunnen ze langs de nieuwe kade aanleggen."]
	if seconds<36.:return ["IJSSELMEER","Een haven buiten de dijk","Hier zie je hoe de nieuwe servicehaven eruit zou kunnen zien. De dammen breken de golven van het IJsselmeer. Achter de dammen kunnen schepen aan de kade liggen."]
	if seconds<42.:return ["SPUIWEG","Een weg naar de A6","Huizen en bedrijven trekken verkeer aan. De provincie onderzoekt een verbinding van de A6 via de Domineesweg en de Urkerweg naar de Staartweg."]
	if seconds<51.:return ["URKERVAART","Over de vaart","In dit toekomstbeeld kruist een beweegbare brug de Urkervaart. Voor schepen met een hoge mast of een hoog stuurhuis kan de brug open."]
	if seconds<62.:return ["SERVICEHAVEN","Werken aan schepen","Op een werf bouwen en repareren vakmensen schepen. Vanaf het IJsselmeer kunnen ook grote schepen de werf bereiken zonder door de smalle Urkersluis te varen."]
	if seconds<68.:return ["ZEEHELDENWIJK","Verder de polder in","De Zeeheldenwijk ligt ten zuiden van de Urkervaart. Na De Akkers kunnen ook De Oevers, Het Eiland, De Terpen en De Erven volgen."]
	if seconds<77.:return ["WATER EN GROEN","Ruimte voor regenwater","Bij het Urkerdwarspad wil de gemeente ruimte maken om regenwater op te vangen. Een groene strook kan het Urkerbos verbinden met de oevers van de vaart."]
	if seconds<89.:return ["URK OOST","Plannen voor Urk Oost","De gemeente onderzoekt waar ten oosten van Urk huizen en voorzieningen kunnen komen. Tussen de huizen is ook ruimte nodig voor groen en de opvang van regenwater."]
	if seconds<99.:return ["URK","Terug naar de bult","De oude huizen staan op de hoge Bult bij de haven. De straten naar het oosten lopen zonder onderbreking door van het vroegere eiland naar de polder."]
	return ["1924 EN 2040","De kust van het oude eiland","De gouden lijn volgt de kust van Urk in 1924. Op de plek van de nieuwe woonwijken ten oosten van het eiland lag toen de Zuiderzee."]
