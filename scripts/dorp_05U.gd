extends RefCounted
## Low-poly map symbols in the existing dimensionless Urk scene.
## Building centres and route points come from the original hypothesis.
var keep:Node3D
var nave:Node3D
var tower:Node3D
var successor:Node3D
var road_mat:StandardMaterial3D
var _materials:Dictionary={}
var _labels:Dictionary={}
const MASONRY:="#d7bb91"
const RED:="#924c36"
const TIMBER:="#493935"
const SLATE:="#4a5056"
const AXIS:=-.355

func _part(parent:Node3D,at:Vector3,dims:Vector3,colour:String,roof:=false)->void:
	var part:=MeshInstance3D.new()
	if roof:
		var gable:=PrismMesh.new()
		gable.size=Vector3(dims.z,dims.y,dims.x)
		part.mesh=gable
		part.rotation.y=PI*.5
	else:
		var block:=BoxMesh.new()
		block.size=dims
		part.mesh=block
	if not _materials.has(colour):
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=Color(colour)
		mat.roughness=1.
		_materials[colour]=mat
	part.position=at
	part.material_override=_materials[colour]
	parent.add_child(part)

func _group(parent:Node3D,title:String)->Node3D:
	var group:=Node3D.new()
	group.name=title
	group.rotation.y=AXIS
	parent.add_child(group)
	return group

func _chapel(body:Node3D,old:bool)->void:
	var colour:=MASONRY if old else "#c79873"
	_part(body,Vector3(0,.045,0),Vector3(.269,.20,.153),colour)
	_part(body,Vector3(0,.149,0),Vector3(.288,.016,.179),TIMBER)
	_part(body,Vector3(0,.203,0),Vector3(.303,.105,.19),SLATE if old else RED,true)
	for side in [-1.,1.]:
		for x in [-.082,.0,.082]:
			_part(body,Vector3(x,.085,side*.077),Vector3(.025,.066,.005),TIMBER)
	_part(body,Vector3(.135,.04,0),Vector3(.008,.094,.049),TIMBER)
	if not old:
		# Distinct predecessor on the high ground, without the 1786 tower.
		_part(body,Vector3(-.085,.27,0),Vector3(.044,.075,.045),MASONRY)
		_part(body,Vector3(-.085,.324,0),Vector3(.063,.043,.066),SLATE,true)

func _belfry(body:Node3D)->void:
	_part(body,Vector3(0,.125,0),Vector3(.102,.33,.125),"#c9ac85")
	_part(body,Vector3(0,.29,0),Vector3(.121,.026,.148),TIMBER)
	_part(body,Vector3(0,.348,0),Vector3(.135,.096,.164),RED,true)
	for side in [-1.,1.]:
		_part(body,Vector3(0,.233,side*.063),Vector3(.034,.059,.006),TIMBER)
		_part(body,Vector3(side*.052,.233,0),Vector3(.006,.059,.034),TIMBER)

func _fortified_house(body:Node3D)->void:
	_part(body,Vector3.ZERO,Vector3(.306,.118,.24),"#80604d")
	_part(body,Vector3(0,.138,0),Vector3(.282,.202,.218),"#ae704e")
	_part(body,Vector3(0,.24,0),Vector3(.293,.022,.245),TIMBER)
	_part(body,Vector3(0,.305,0),Vector3(.319,.119,.265),SLATE,true)
	for side in [-1.,1.]:
		for x in [-.089,0.,.089]:
			_part(body,Vector3(x,.176,side*.11),Vector3(.027,.051,.007),TIMBER)
	_part(body,Vector3(-.146,.058,0),Vector3(.012,.116,.061),TIMBER)

func install(m)->void:
	for item in [m.church,m.fort,m.replacement]+m.farm_nodes:
		for child in item.get_children():
			if child is MeshInstance3D:child.hide()
	keep=_group(m.fort,"HuzeTotOrck")
	_fortified_house(keep)
	nave=_group(m.church,"Kapel")
	_chapel(nave,true)
	tower=_group(m.church,"Toren")
	tower.position=Vector3(-.169,0.,0.).rotated(Vector3.UP,AXIS)
	_belfry(tower)
	successor=_group(m.replacement,"KerkOpDeBult")
	_chapel(successor,false)
	for item in m.farm_nodes:
		var barn:=_group(item,"Boerderij")
		_part(barn,Vector3(0,.012,0),Vector3(.173,.113,.109),"#e0c397")
		_part(barn,Vector3(0,.102,0),Vector3(.201,.084,.144),"#97683b",true)
		_part(barn,Vector3(.038,.03,.055),Vector3(.037,.069,.006),TIMBER)
	m.earth_path=true
	m.street.material_override.albedo_color=Color("#dac388")
	road_mat=m.extension.material_override
	road_mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shore_driver.sea.set_shader_parameter("show_shoal",true)
	if m.year>=1350.:m._place_link(m.current_values)

# Capture the camera's label weights after decluttering. Every redraw
# starts from the same values, even during a rotation or in reverse.
func projected(m,t:float)->void:
	for label:Label3D in [m.church_label,m.fort.get_node("Label"),m.replacement.get_node("Label")]:
		_labels[label]=Vector2(label.modulate.a,label.outline_modulate.a)
	sample(m,t)

func _strength(node:Node3D,weight:float,label:Label3D=null)->void:
	node.visible=weight>.001
	node.scale=Vector3.ONE*maxf(.001,weight)
	if label and _labels.has(label):
		label.modulate.a=_labels[label].x*weight
		label.outline_modulate.a=_labels[label].y*weight

func sample(m,t:float)->void:
	# Presentation intervals, not dated construction or collapse events.
	var presence:=smoothstep(1380.5,1385.,t)*(1.-smoothstep(1436.,1449.5,t))
	_strength(keep,presence,m.fort.get_node("Label"))
	_strength(tower,1.-smoothstep(1593.,1597.5,t))
	_strength(nave,1.-smoothstep(1598.5,1599.5,t),m.church_label)
	_strength(successor,smoothstep(1599.5,1600.,t),m.replacement.get_node("Label"))
	var path:=1.-smoothstep(1567.,1569.55,t)
	road_mat.albedo_color=Color(Color("#d4c196"),path)
	m.extension.visible=path>.001 and m.extension_segments>0
	m.extension_label.hide()
	m.church_label.text="Oude kerk"
