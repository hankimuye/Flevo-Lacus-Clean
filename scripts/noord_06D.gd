extends MultiMeshInstance3D
## Continental symbols and four broad habitat weights. No local sites.
## All thresholds below control ink/visibility, never geographic boundaries.
const CENTRES:=[202.,190.,132.,129.,125.,119.,115.,109.,100.,90.,81.,70.,50.,30.,27.,20.,15.,14.,13.5,12.2,11.7,11.]
# ka BP above. Tree emphasis, grass vs heath, sparse cover, evergreen shape.
const INK:=[
	Vector4(.44,.62,.13,.76),Vector4(.20,.58,.26,.90),
	Vector4(.035,.46,.29,.91),Vector4(.48,.71,.04,.67),
	Vector4(1.,.87,0.,.12),Vector4(.87,.77,0.,.34),
	Vector4(.42,.48,.08,.86),Vector4(.02,.42,.30,.92),
	Vector4(.63,.55,.04,.94),Vector4(.06,.43,.18,.91),
	Vector4(.54,.55,.06,.93),Vector4(.018,.46,.34,.92),
	Vector4(.07,.73,.16,.88),Vector4(.02,.65,.37,.92),
	Vector4(0.,.42,.84,.96),Vector4(0.,.37,.96,.96),
	Vector4(0.,.57,.66,.87),Vector4(.28,.69,.15,.28),
	Vector4(.48,.68,.05,.44),Vector4(.02,.23,.29,.48),
	Vector4(.045,.34,.20,.50),Vector4(.61,.68,.04,.55)]
const MAXIMUM:=Vector4(0.,.30,.79,.90)
const SHADE:=preload("res://scripts/kronen_06D.gdshader")
const SIDE:=2048
const TILE:=50
const MOUNTAIN_SIDE:=400
const MOUNTAIN_PATH:="res://data_hoogte_07C/europa.json"
var grasses:=MultiMeshInstance3D.new()
var blades:=ShaderMaterial.new()
var enabled:=true
var dates:=PackedFloat64Array()
var empty_early:=PackedFloat32Array()
var empty_late:=PackedFloat32Array()
var tiles:=Vector4.ZERO
var ink:=Vector4.ZERO
var crowns:=ShaderMaterial.new()

# Aggregate 8 x 8 cells. Class 0 and the unresolved class 5 leave a
# residual weight for neutral substrate. Do not fill missing source pixels.
@warning_ignore_start("integer_division")
static func summarize(grid:PackedByteArray)->PackedByteArray:
	if grid.size()!=160000:return PackedByteArray()
	var b:=PackedByteArray()
	b.resize(TILE*TILE*4)
	for j in grid.size():
		var v:=grid[j]
		if v>5:return PackedByteArray()
		if v>=1 and v<=4:b[((j/3200)*TILE+(j%400)/8)*4+v-1]+=1
	for j in b.size():b[j]=roundi(b[j]*255./64.)
	return b

# The relief sampler already uses R and G. Preserve those bytes exactly.
# BA, upper strip: forest and open woodland. Lower strip: grass and tundra.
func pack_maps(ridges:PackedByteArray,sequence)->ImageTexture:
	if sequence.regional.size()!=12 or ridges.size()!=SIDE*SIDE*2:return null
	var img:=Image.create_from_data(SIDE,SIDE,false,Image.FORMAT_RG8,ridges)
	img.convert(Image.FORMAT_RGBA8)
	var data:=img.get_data()
	# Both series have some entirely ice-free frames. There the constant
	# -24 km is a placeholder, not an ice front just beyond each grove.
	var early=JSON.parse_string(FileAccess.get_file_as_string("res://data_saalien_05G/manifest.json"))
	var late=JSON.parse_string(FileAccess.get_file_as_string("res://data_weichsel_05F/manifest.json"))
	empty_early.clear()
	empty_late.clear()
	for frame in early.frames:empty_early.append(1. if frame.ice_samples==0 else 0.)
	for frame in late.frames:empty_late.append(1. if frame.ice==0 else 0.)
	dates.clear()
	for i in 12:
		var values:=summarize(sequence.model_grid(i))
		if values.is_empty():return null
		dates.append(sequence.regional[i].t)
		for cell in TILE*TILE:
			var k:=((cell/TILE)*SIDE+TILE*i+cell%TILE)*4+2
			data[k]=values[cell*4]
			data[k+1]=values[cell*4+1]
			k+=4*SIDE*TILE
			data[k]=values[cell*4+2]
			data[k+1]=values[cell*4+3]
	# The free BA rows below the vegetation contain both relative height
	# and hillshade, registered to the 400 x 400 glacial grid.
	var relief=JSON.parse_string(FileAccess.get_file_as_string(MOUNTAIN_PATH))
	if not relief is Dictionary or relief.get("grid",{}).get("cells",0)!=MOUNTAIN_SIDE:return null
	var count:=MOUNTAIN_SIDE*MOUNTAIN_SIDE
	var pixels:=Marshalls.base64_to_raw(relief.get("data","")).decompress(count*2,FileAccess.COMPRESSION_DEFLATE)
	if pixels.size()!=count*2:return null
	for j in count:
		var k:=((2*TILE+j/MOUNTAIN_SIDE)*SIDE+j%MOUNTAIN_SIDE)*4+2
		data[k]=pixels[2*j]
		data[k+1]=pixels[2*j+1]
	img.set_data(SIDE,SIDE,false,Image.FORMAT_RGBA8,data)
	return ImageTexture.create_from_image(img)
@warning_ignore_restore("integer_division")

# x/y are indices, z blends *weights*, w fades into the river valley.
# Composite tile 2 is used exclusively with the relative animation clock.
func sample_tiles(t:float,stage:float,approach:float)->Vector4:
	if stage>=0.:
		if stage<=.5:return Vector4(1.,2.,smoothstep(0.,.46,stage),1.)
		return Vector4(2.,3.,smoothstep(.54,1.,stage),1.)
	if t<dates[0] or t>=-8999. or (t>dates[1] and t<dates[3]):return Vector4.ZERO
	if t<=dates[1]:return Vector4(0.,1.,smoothstep(dates[0],dates[1],t),1.)
	var i:=clampi(dates.bsearch(t,false)-1,3,10)
	return Vector4(i,i+1,smoothstep(dates[i],dates[i+1],t),1.-smoothstep(.18,.58,approach))

static func palette(t:float,stage:float)->Vector4:
	if stage>=0.:
		if stage>=1.:return INK[2]
		if stage<=.5:return INK[1].lerp(MAXIMUM,smoothstep(0.,.46,stage))
		return MAXIMUM.lerp(INK[2],smoothstep(.54,1.,stage))
	var age:=(1950.-t)*.001
	for j in range(1,CENTRES.size()):
		if age==CENTRES[j]:return INK[j]
		if age>CENTRES[j]:
			var start:float=201.949 if j==1 else CENTRES[j-1]
			return INK[j-1].lerp(INK[j],1.-smoothstep(CENTRES[j],start,age))
	return INK[-1]

static func ice_free(flags:PackedFloat32Array,index:float)->float:
	if index<0.:return 0.
	var i:=mini(floori(index),flags.size()-2)
	return lerpf(flags[i],flags[i+1],smoothstep(0.,1.,index-i))

func clear_map(surface:ShaderMaterial)->void:
	hide()
	grasses.hide()
	if tiles==Vector4.ZERO:return
	tiles=Vector4.ZERO
	ink=Vector4.ZERO
	surface.set_shader_parameter("cover_tiles",tiles)
	surface.set_shader_parameter("cover_ink",ink)
	surface.set_shader_parameter("empty_ice",0.)

func sync(r)->void:
	# Relief is independent of the vegetation filter, and fades before
	# the close views of the Dutch ridges and the river valley.
	var hills:=smoothstep(255000.,520000.,r.camera.size) if r.installed and r.year<r.JOIN else 0.
	r.paint.set_shader_parameter("upland_weight",hills)
	if not enabled or not r.installed or r.year>=r.JOIN:
		clear_map(r.paint)
		return
	tiles=sample_tiles(r.year,r.stage,r.source_part)
	ink=palette(r.year,r.stage)
	r.paint.set_shader_parameter("cover_tiles",tiles)
	r.paint.set_shader_parameter("cover_ink",ink)
	var empty:=ice_free(empty_early,r.saal_index) if r.saal_index>=0. else ice_free(empty_late,r.climate_index)
	r.paint.set_shader_parameter("empty_ice",empty)
	var size:=smoothstep(220000.,570000.,r.camera.size)*tiles.w
	visible=size>0. and ink.x>.105
	# At the Doggerland close scale the tufts remain legible between the
	# animals. Their size falls with the camera, unlike tree symbols.
	var tuft_size:=smoothstep(90000.,230000.,r.camera.size)*tiles.w
	tuft_size*=lerpf(.36,1.,smoothstep(245000.,665000.,r.camera.size))
	grasses.visible=tuft_size>0. and ink.x<.61
	if not visible and not grasses.visible:return
	if visible:
		if not multimesh:_grow()
		crowns.set_shader_parameter("crown_scale",size)
	if grasses.visible:
		if not grasses.multimesh:_sow()
		blades.set_shader_parameter("crown_scale",tuft_size)
	# Follow the actual material, including the special ice and coast fields
	# at source handovers. The exact same shader functions gate the symbols.
	for key in ["ages","present_line","saale","climate_pair","climate_outer","ice_stop",
			"map_metres","ridge_mix","cover_tiles","cover_ink","empty_ice","upland_weight"]:
		var value=r.paint.get_shader_parameter(key)
		if visible:crowns.set_shader_parameter(key,value)
		if grasses.visible:blades.set_shader_parameter(key,value)

# Short fans represent grasses, sedges and other low vegetation. A separate
# batch keeps the treeless periods treeless, even with both layers enabled.
func _sow()->void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=70703
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.mesh=_tuft_mesh()
	batch.instance_count=3900
	batch.custom_aabb=AABB(Vector3(-840000.,-2000.,-840000.),Vector3(1680000.,50000.,1680000.))
	for i in batch.instance_count:
		var at:=Vector3(rng.randf_range(-760000.,760000.),0.,rng.randf_range(-760000.,760000.))
		batch.set_instance_transform(i,Transform3D(Basis(Vector3.UP,rng.randf()*TAU),at))
		batch.set_instance_custom_data(i,Color(rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	blades.shader=SHADE
	blades.set_shader_parameter("low_cover",true)
	grasses.material_override=blades
	grasses.multimesh=batch

static func _tuft_mesh()->ArrayMesh:
	var s:=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 7:
		var direction:=Vector3.RIGHT.rotated(Vector3.UP,TAU*j/7.)
		var width:=direction.cross(Vector3.UP)*.16
		var foot:=direction*.14
		var tip:=direction*(.72 if j%2==0 else .44)+Vector3.UP*(.46 if j%2==0 else .81)
		s.set_uv(Vector2(0.,.17+.12*j))
		for p in [foot-width,foot+width,tip]:s.add_vertex(p)
	return s.commit()

func _grow()->void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=62043
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.use_custom_data=true
	batch.mesh=_crown_mesh()
	batch.instance_count=1800*5
	batch.custom_aabb=AABB(Vector3(-840000.,-2000.,-840000.),Vector3(1680000.,50000.,1680000.))
	for grove in 1800:
		var at:=Vector2(rng.randf_range(-753000.,753000.),rng.randf_range(-753000.,753000.))
		var rank:=rng.randf()
		for j in 5:
			var point:=at+Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(6500.,26000.)
			var i:=grove*5+j
			batch.set_instance_transform(i,Transform3D(Basis.IDENTITY,Vector3(point.x,0.,point.y)))
			batch.set_instance_custom_data(i,Color(.68*rank+.32*rng.randf(),rng.randf(),rng.randf(),rng.randf()))
	crowns.shader=SHADE
	material_override=crowns
	multimesh=batch

# Shared miniature with a narrow trunk, light and dark crown facets and
# a short ground shadow. UVs carry the part type and light for the shader.
static func _crown_mesh()->ArrayMesh:
	var s:=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 5:
		var a:=Vector3.RIGHT.rotated(Vector3.UP,TAU*j/5.)
		var b:=Vector3.RIGHT.rotated(Vector3.UP,TAU*(j+1)/5.)
		var foot:=Vector3.UP*.28
		var hip:=Vector3.UP*.60
		var l:=foot+a*.235
		var m:=foot+b*.235
		var u:=hip+a*.36
		var v:=hip+b*.36
		var light:=clampf(.54-.30*a.x+.36*a.z,.1,.9)
		s.set_uv(Vector2(0.,light))
		for point in [l,u,v,l,v,m]:s.add_vertex(point)
		s.set_uv(Vector2(0.,light+.10))
		for point in [u,Vector3.UP,v]:s.add_vertex(point)
		s.set_uv(Vector2(1.,0.))
		for point in [a*.072,foot+Vector3.UP*.085,b*.072]:s.add_vertex(point)
		s.set_uv(Vector2(2.,0.))
		var offset:=Vector3(.36,.014,-.21)
		for point in [offset,offset+a*Vector3(.56,0.,.21),offset+b*Vector3(.56,0.,.21)]:s.add_vertex(point)
	return s.commit()
