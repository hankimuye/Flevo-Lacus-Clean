extends Node3D
## POC-04V. Independent wide scene in the same display frame as the atlas.
## Symbols use dry model locations, not surveyed medieval coordinates.
const DATA:="res://data_eastern_region_04V/"
const GROUND_SHADER=preload("res://scripts/eastern_region_04V.gdshader")
const NX:=321
const NZ:=241
const STEP:=128.0
const X0:=-12288.0
const Z0:=-21120.0
var spec:Dictionary
var frames:Array[Dictionary]=[]
var ground:=MeshInstance3D.new()
var paint:=ShaderMaterial.new()
var camera:=Camera3D.new()
var symbols:Dictionary={}
var labels:Dictionary={}
var year:=-1.0
var view_id:="tilt"
const FRAMES:={"region":Vector3(8192,22960,-5760),"sch":Vector3(12200,9300,1700),"kuin":Vector3(14800,10000,-12900)}
var framing:=Vector3(8192,22960,-5760)
var index:=-1
var phase:=0.0
var river:Label3D
var north:Label3D

func configure()->bool:
	var parsed=JSON.parse_string(FileAccess.get_file_as_string(DATA+"manifest.json"))
	if not parsed is Dictionary or parsed.get("format")!="flevo-lacus-eastern-region-v1":return false
	spec=parsed
	var g:Dictionary=spec.grid
	if int(g.nx)!=NX or int(g.nz)!=NZ or g.x0!=X0 or g.z0!=Z0 or g.step!=STEP:return false
	if FileAccess.get_sha256("res://data_medieval_archipelago/manifest.json")!=spec.local_reference_sha256:return false
	var last:=-INF
	for f in spec.frames:
		var path:String=DATA+str(f.file)
		var data:=FileAccess.get_file_as_bytes(path)
		if data.size()!=NX*NZ*12 or FileAccess.get_sha256(path)!=f.sha256 or float(f.year)<=last:return false
		last=float(f.year)
		var img:=Image.create_from_data(NX,NZ,false,Image.FORMAT_RGBF,data)
		if img==null:return false
		frames.append({"year":last,"samples":data.to_float32_array(),"texture":ImageTexture.create_from_image(img)})
	if frames.size()<2 or frames[0].year!=800.0 or last!=1500.0:return false
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("#477e99")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color.WHITE
	env.environment.ambient_light_energy=.75
	add_child(env)
	var sun:=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-44,-43,0)
	sun.light_energy=.78
	add_child(sun)
	add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=22960
	camera.near=200
	camera.far=98000
	camera.current=true
	_terrain()
	for s in spec.places:_marker(s)
	north=_label("N",Color("#fcf4d8"),18.0)
	river=_label("Mogelijk de Naeghel",Color("#cef1ec"),14.7)
	set_view("tilt")
	return true

func _terrain()->void:
	var verts:=PackedVector3Array()
	var coords:=PackedVector2Array()
	var indices:=PackedInt32Array()
	verts.resize(NX*NZ)
	coords.resize(NX*NZ)
	indices.resize((NX-1)*(NZ-1)*6)
	var offset:=0
	for j in NZ:
		for i in NX:
			var k:=i+j*NX
			verts[k]=Vector3(X0+STEP*i,0,Z0+STEP*j)
			coords[k]=Vector2((i+.5)/NX,(j+.5)/NZ)
			if i==NX-1 or j==NZ-1:continue
			indices[offset]=k
			indices[offset+1]=k+1
			indices[offset+2]=k+NX
			indices[offset+3]=k+1
			indices[offset+4]=k+NX+1
			indices[offset+5]=k+NX
			offset+=6
	var a:=[]
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX]=verts
	a[Mesh.ARRAY_TEX_UV]=coords
	a[Mesh.ARRAY_INDEX]=indices
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
	ground.mesh=mesh
	ground.extra_cull_margin=500
	paint.shader=GROUND_SHADER
	for p in [["sea","#477e99"],["drowned","#629897"],["peat","#8b9b5b"],["bank","#dac794"],["till","#50745b"],["ground","#bec58b"]]:
		paint.set_shader_parameter(p[0],Color(p[1]))
	ground.material_override=paint
	add_child(ground)

func set_view(key:String)->void:
	if key not in ["tilt","top"]:return
	view_id=key
	frame_at(framing)

func frame_at(value:Vector3)->void:
	framing=value
	var centre:=Vector3(value.x,0,value.z)
	camera.size=value.y
	var tilt:=view_id=="tilt"
	camera.position=centre+(Vector3(0,38000,31500) if tilt else Vector3(0,50000,0))
	camera.look_at(centre,Vector3.UP if tilt else Vector3.FORWARD)
	var scale_factor:=value.y/22960.
	north.position=centre+Vector3(18400,250,-12900 if tilt else -10000)*scale_factor
	north.pixel_size=18.*scale_factor
	if year>=0:_update_markers()

# Keep labels readable when the map approaches a region. A cropped symbol
# never leaves its place name stranded on the visible edge of the map.
func _framed(pos:Vector3,margin:float)->bool:
	var p:=camera.unproject_position(pos)
	var screen:=get_viewport().get_visible_rect().size
	return p.x>=margin and p.x<screen.x-margin and p.y>=25 and p.y<screen.y-25

func _label(text:String,color:Color,pixel:float)->Label3D:
	var l:=Label3D.new()
	l.text=text
	l.font_size=42
	l.pixel_size=pixel
	l.outline_size=9
	l.outline_modulate=Color("#183343")
	l.modulate=color
	l.no_depth_test=true
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	add_child(l)
	return l

func _part(parent:Node3D,mesh:Mesh,at:Vector3,color:String)->void:
	var b:=MeshInstance3D.new()
	b.mesh=mesh
	b.position=at
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(color)
	b.material_override=mat
	parent.add_child(b)

func _marker(s:Dictionary)->void:
	var site:=Node3D.new()
	site.name=s.id
	add_child(site)
	symbols[s.id]=site
	if s.kind!="region":
		var huts:=[Vector2(-168,-58),Vector2(103,-100),Vector2(35,120)]
		if s.kind=="farm":huts=[Vector2.ZERO]
		if s.kind=="mound":
			var base:=CylinderMesh.new()
			base.top_radius=303
			base.bottom_radius=410
			base.height=93
			_part(site,base,Vector3(0,27,0),"#ab9158")
		for p in huts:
			var base_y:=67 if s.kind=="mound" else -14
			var block:=BoxMesh.new()
			block.size=Vector3(200,127,148)
			_part(site,block,Vector3(p.x,base_y+63,p.y),"#e4d6aa")
			var roof:=PrismMesh.new()
			roof.size=Vector3(225,97,170)
			_part(site,roof,Vector3(p.x,base_y+172,p.y),"#914d3b")
	if s.name!="":
		var color:=Color("#ffe09b") if s.kind=="uncertain" else Color("#fff9df")
		labels[s.id]=_label(s.name,color,17.4 if s.kind in ["core","region"] else 15.6)

func sample_at(x:float,z:float,channel:int=0)->float:
	return _triangle(x,z,channel,X0,Z0,NX,NZ,frames[index].samples,frames[index+1].samples)

func _triangle(x:float,z:float,channel:int,x0:float,z0:float,nx:int,nz:int,d0:PackedFloat32Array,d1:PackedFloat32Array)->float:
	var xx:=clampf((x-x0)/STEP,0,nx-1.0001)
	var zz:=clampf((z-z0)/STEP,0,nz-1.0001)
	var i:=floori(xx)
	var j:=floori(zz)
	var a:=xx-i
	var b:=zz-j
	var k:=(j*nx+i)*3+channel
	var ne:=lerpf(d0[k+3],d1[k+3],phase)
	var sw:=lerpf(d0[k+nx*3],d1[k+nx*3],phase)
	if a+b<=1.0:return (1.-a-b)*lerpf(d0[k],d1[k],phase)+a*ne+b*sw
	var se:=k+nx*3+3
	return (a+b-1.)*lerpf(d0[se],d1[se],phase)+(1.-b)*ne+(1.-a)*sw

func symbol_scale(s:Dictionary)->float:
	if s.id in ["nag","mar"]:
		return clampf(sample_at(s.x,s.z)/455.0,.48,1.15)
	return 1.0

func safe_spot(s:Dictionary)->bool:
	return _clearance(s)>12.

# The same footprint governs safety and the last visible part of a marker.
func _clearance(s:Dictionary)->float:
	var clearance:=INF
	var r:=float({"mound":390,"region":0,"farm":123}.get(s.kind,275))*symbol_scale(s)
	for p in [Vector2.ZERO,Vector2(-r,0),Vector2(r,0),Vector2(0,-r),Vector2(0,r),Vector2(-r*.8,-r*.6),Vector2(r*.8,-r*.6),Vector2(-r*.8,r*.6),Vector2(r*.8,r*.6)]:
		clearance=minf(clearance,sample_at(s.x+p.x,s.z+p.y))
	return clearance

func set_year(value:float)->void:
	if not is_finite(value):return
	var t:=clampf(value,800.,1500.)
	if t==year:return
	year=t
	var k:=0
	while k<frames.size()-2 and t>frames[k+1].year:k+=1
	if index!=k:
		index=k
		paint.set_shader_parameter("earlier",frames[k].texture)
		paint.set_shader_parameter("later",frames[k+1].texture)
	phase=inverse_lerp(frames[k].year,frames[k+1].year,t)
	paint.set_shader_parameter("phase",phase)
	_update_markers()

func _update_markers()->void:
	for s in spec.places:
		var node:Node3D=symbols[s.id]
		var enabled:bool=year>=s.start and year<s.stop
		node.scale=Vector3.ONE*symbol_scale(s)
		node.visible=enabled and safe_spot(s) and (s.id!="urk" or year>=1050)
		var dx:float=s.x+300
		var dz:float=s.z-120
		var hill:=exp(-pow(dx/(450 if dx<0 else 1100),2)-pow(dz/(900 if dz<0 else 550),2))
		var h:float=(72.+260.*hill)*smoothstep(0.,355.,sample_at(s.x,s.z))
		node.position=Vector3(s.x,h,s.z)
		if labels.has(s.id):
			var l:Label3D=labels[s.id]
			l.visible=node.visible or s.id in ["sch","urk"]
			l.position=Vector3(s.x+s.offset[0]*1000,320,s.z-s.offset[1]*1000)
			if s.id=="sch":
				l.position=Vector3(8850,320,2490) if year>=1050 else Vector3(11500,320,2050)
			if s.id=="urk" and year<1050:l.position=Vector3(0,400,0)
			if s.id=="mar":l.position=Vector3(4650,320,-6150)
			var ratio:=camera.size/22960.
			l.pixel_size=(17.4 if s.kind in ["core","region"] else 15.6)*ratio
			if s.id in ["kuin","f1","f2","north","south","urk","nag","mar"] and year>=1050:
				l.position=node.position.lerp(l.position,.48+.52*ratio)
				l.position.y=320
			if s.id=="sch":
				l.position.x+=950.*(1.-ratio)
			l.visible=l.visible and _framed(node.position,5) and _framed(l.position,l.text.length()*9.7+12.)
	river.visible=false
	if year>=900 and year<=1210:
		for p in [Vector2(-1200,-4150),Vector2(-1750,-3650),Vector2(-2100,-4800)]:
			if sample_at(p.x,p.y)<-250:
				river.position=Vector3(p.x,100,p.y)
				river.pixel_size=14.7*camera.size/22960.
				river.visible=_framed(river.position,100)
				break
