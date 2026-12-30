extends Node3D
const DIR:="res://data_urk_05N/"
const Builder=preload("res://scripts/bouw_05N.gd")
const Paint=preload("res://scripts/dorp_05N.gdshader")
var atlas:ImageTexture
var stages:Array=[]
var phases:Array[ArrayMesh]=[]
var active:=false
var town:MeshInstance3D
var old_quays:MeshInstance3D
var new_quays:MeshInstance3D
var core_count:=0
var dates:=PackedFloat32Array()
var phase_pair:=Vector3.ZERO
var town_size:=0.
# Negative keeps the original independent timing for the archived scenes.
var survey_reveal:=-1.

func _read_json(key:String):
	return JSON.parse_string(FileAccess.get_file_as_string(DIR+key+".json"))

func _node(title:String,hydro:Texture2D,role:float)->MeshInstance3D:
	var m:=MeshInstance3D.new()
	m.name=title
	m.extra_cull_margin=160.
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat:=ShaderMaterial.new()
	mat.shader=Paint
	mat.set_shader_parameter("hydro",hydro)
	mat.set_shader_parameter("draw_type",role)
	m.material_override=mat
	add_child(m)
	return m

func setup(hydro:Texture2D)->bool:
	name="DorpEnHavens"
	hide()
	var hashes=_read_json("controle")
	if not hashes is Dictionary:return false
	for k in ["kern.json","haven.json","groei.json","havens.rgb"]:
		if hashes.get(k,"-")!=FileAccess.get_sha256(DIR+k):return false
	var bytes:=FileAccess.get_file_as_bytes(DIR+"havens.rgb")
	if bytes.size()!=3200*2560*3:return false
	atlas=ImageTexture.create_from_image(Image.create_from_data(3200,2560,false,Image.FORMAT_RGB8,bytes))
	var core:Dictionary=_read_json("kern")
	var growth:Array=_read_json("groei").buildings
	# Keep the old town intact. Replace only the coarse post-war sample.
	growth=growth.filter(func(r):return r[5]<=1945.34)
	for key in ["buurt_1946_06V","buurt_1976_06V","buurt_1990_06V","oost_06V"]:
		var rows=_read_json(key)
		if not rows is Array or rows.is_empty():return false
		for row in rows:
			# Distribute the reveal within its BAG year. Adjacent homes rise
			# together. This is not a reconstruction of completion days.
			row[5]+=.41+.54*fposmod(.0013*row[0]+.001*row[1],1.)
			growth.append(row)
	growth.sort_custom(func(a,b):return a[5]<b[5])
	core_count=core.blocks.size()
	for b in growth:dates.append(b[5])
	stages=_read_json("haven").stages
	if core_count==0 or dates.is_empty() or stages.size()>16 or stages.size()<2:return false
	town=_node("Wijken",hydro,0.)
	old_quays=_node("BestaandeKades",hydro,1.)
	new_quays=_node("NieuweKades",hydro,2.)
	town.mesh=Builder.new().village(core,growth)
	if town.mesh==null:return false
	for s in stages:
		var mesh:=Builder.new().docks(s)
		if mesh==null:return false
		phases.append(mesh)
	return true

func clear_view(surface:ShaderMaterial,banks:Texture2D)->void:
	if not active:return
	hide()
	if surface.get_shader_parameter("close_shores")==atlas:surface.set_shader_parameter("close_shores",banks)
	surface.set_shader_parameter("town_detail",0.)
	active=false

# The original interpolation approaches each survey from the preceding
# year. For documented works give the existing edge a window WITHIN the
# year instead. The Westhaven was tendered in May 1856. The fractions
# animate progress and do not represent dates of individual construction days.
func _harbour_clock(t:float)->float:
	if t>=1833. and t<1834.9:return 1833.+clampf((t-1834.)/.9,0.,1.)
	if t>=1836. and t<1837.9:return 1836.+clampf((t-1837.)/.9,0.,1.)
	if t>=1855. and t<1856.82:return 1855.+clampf((t-1856.40)/.42,0.,1.)
	# The Werkhaven contract dates to 29 April 1936. This drawing
	# phase represents the basin, not completion of the lock or pumps.
	if t>=1935. and t<1936.98:return 1935.+clampf((t-1936.33)/.65,0.,1.)
	if t>=1936.98 and t<1937.98:return 1936.+clampf((t-1937.02)/.96,0.,1.)
	return t

func _phase(t:float,present:float)->Vector3:
	t=_harbour_clock(t)
	var i:=0
	while i+1<stages.size() and t>=stages[i+1].year:i+=1
	if i==stages.size()-1:return Vector3(i,i,0.)
	var end:float=stages[i+1].year
	# The final observation is not a new construction date. Show it only
	# when moving to the modern survey, never on the c.2000 source.
	var u:=smoothstep(maxf(stages[i].year,end-1.),end,t)
	# The 1971 outline includes the 1960s auction apron. First make
	# enough land for the hall, later complete the southern quay edge.
	if end==1971.:u=.86*smoothstep(1963.3,1964.7,t)+.14*smoothstep(1970.,1971.,t)
	if end==1981.:u=smoothstep(1979.25,1981.,t)
	if end>2000.:u=smoothstep(.12,.61,present)
	return Vector3(i,i+1,u)

func show_year(surface:ShaderMaterial,t:float,present:float,modern:float,local:float)->void:
	if not active:
		active=true
		show()
		surface.set_shader_parameter("close_shores",atlas)
	surface.set_shader_parameter("town_detail",local)
	phase_pair=_phase(t,present)
	surface.set_shader_parameter("dock_pair",phase_pair)
	var first:=int(phase_pair.x)
	var second:=int(phase_pair.y)
	if old_quays.mesh!=phases[first]:old_quays.mesh=phases[first]
	if new_quays.mesh!=phases[second]:new_quays.mesh=phases[second]
	old_quays.visible=phase_pair.z<1.
	new_quays.visible=phase_pair.z>0.
	var takeover:=survey_reveal if survey_reveal>=0. else smoothstep(.62,.86,present)
	town_size=local*(1.-takeover)
	town.visible=town_size>.001
	var drainage:Vector2=surface.get_shader_parameter("dry_progress")
	for part in [town,old_quays,new_quays]:
		if not part.visible:continue
		var mat:ShaderMaterial=part.material_override
		mat.set_shader_parameter("date",t)
		mat.set_shader_parameter("sheds",1.-smoothstep(.61,.76,present))
		mat.set_shader_parameter("strength",town_size if part==town else local)
		mat.set_shader_parameter("coast",smoothstep(1850.,1924.,t))
		mat.set_shader_parameter("growth",phase_pair.z)
		mat.set_shader_parameter("phase_start",phase_pair.x)
		mat.set_shader_parameter("drainage",drainage.y)
		mat.set_shader_parameter("mix_survey",modern)
		if modern>0.:mat.set_shader_parameter("live",surface.get_shader_parameter("types_a"))
