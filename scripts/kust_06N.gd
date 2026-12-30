extends "res://scripts/kaartsymbool_06H.gd"
## One regional surface, with four types of response to disappearing peat.
## The dates inside the broad archaeological intervals are display choices.
const Farm=preload("res://scripts/boerderij_06M.gd")
const Fields=preload("res://scripts/ontginning_06M.gd")
const Castle=preload("res://scripts/burcht_06N.gd")
const Chapel=preload("res://scripts/kapel_06N.gd")
const Dike=preload("res://scripts/dijk_06N.gd")
const Hut=preload("res://scripts/hut_06G.gd")
const People=preload("res://scripts/mensen_06G.gd")
const Stock=preload("res://scripts/vee_06H.gd")
const TIMES:=[[0.,1150.],[14.,1190.],[20.,1200.],[31.,1220.],[45.,1250.],
	[52.,1270.],[63.,1295.],[74.,1307.],[82.,1316.],[93.,1330.],[101.,1340.],
	[110.,1350.],[121.,1360.],[129.,1372.],[140.,1384.],[145.,1388.],
	[157.,1396.],[169.,1405.],[174.,1410.],[184.,1418.],[191.,1423.],[206.,1435.]]
const KEYS:=["f1","f2","kuin","f-a","f-b","f-c","f-d","north","south"]
var inspect:=false
var top:=0.
var centres:={}
var homes:Array[Piece]=[]
var animals:Array[Piece]=[]
var growth:Array[Piece]=[]
var dikes:Array[Dike]=[]
var groups:={}
var _times:Array[Vector2]=[]
var _layers:=PackedByteArray()
enum Layer { FARM, TREE, CATTLE }
var _pieces:Array[Piece]=[]
var _axes:Array[Vector4]=[]
var _blocks:Array[Node3D]=[]

func view(r,frame:Vector3)->Vector3:
	var t:float=r.year
	if t<=1150. or t>=1435.:return frame
	var island:=Vector3(11900.,lerpf(3800.,6850.,top),1850.)
	var coast:=Vector3(12950.,16300.,-5660.)
	var both:=Vector3(14750.,lerpf(4630.,6650.,top),-13330.)
	var first:=Vector3(14000.,lerpf(1270.,1790.,top),-10780.)
	var second:=Vector3(13568.,lerpf(1060.,1600.,top),-15560.)
	var town:=Vector3(17180.,lerpf(1660.,2330.,top),-14040.)
	var chapel:=Vector3(11955.,lerpf(1110.,1670.,top),3960.)
	# Compare the two Schokland views at the very same scale and tilt.
	# Cross the long stretches of water only in a wider framing.
	if t<=1200.:return r._interpolate(frame,island,smoothstep(1150.,1190.,t))
	if t<=1220.:return r._interpolate(island,coast,smoothstep(1200.,1220.,t))
	if t<=1270.:return r._interpolate(coast,first,smoothstep(1220.,1250.,t))
	if t<=1316.:return r._interpolate(first,both,smoothstep(1270.,1295.,t))
	if t<=1340.:return r._interpolate(both,second,smoothstep(1316.,1330.,t))
	if t<=1350.:return r._interpolate(second,both,smoothstep(1340.,1350.,t))
	if t<=1388.:return r._interpolate(both,town,smoothstep(1350.,1360.,t))
	if t<=1396.:return r._interpolate(town,coast,smoothstep(1388.,1396.,t))
	if t<=1410.:return r._interpolate(coast,island,smoothstep(1396.,1405.,t))
	if t<=1423.:return r._interpolate(island,chapel,smoothstep(1410.,1418.,t))
	return r._interpolate(chapel,frame,smoothstep(1423.,1435.,t))

static func lens(t:float)->float:
	return smoothstep(1150.,1190.,t)*(1.-smoothstep(1423.,1435.,t))

static func detail(t:float,size:float)->float:
	return lens(t)*(1.-smoothstep(4900.,9200.,size))

# A single, irregular raised platform supports the whole group. All its
# buildings are checked together against the water at full map scale.
static func _village(i:int)->ArrayMesh:
	var s:=Hut.Builder.new()
	var up:=Vector3.UP*4.3
	var rim:=PackedVector3Array()
	var toe:=PackedVector3Array()
	var shoulder:=PackedVector3Array()
	for j in 36:
		var a:=TAU*j/36.
		var radial:=Vector3(cos(a),0.,sin(a))*(1.+.037*sin(5.*a+i))
		rim.append(up+radial*Vector3(16.,0.,13.8))
		shoulder.append(Vector3.UP*3.6+radial*Vector3(17.7,0.,15.))
		toe.append(radial*Vector3(23.,0.,20.)-Vector3.UP*.65)
	for j in 36:
		var b:=(j+1)%36
		s.face(up,rim[j],rim[b],Vector3.UP,Color("bca35f"))
		var path:=j in [8,9,10]
		s.quad(rim[j],rim[b],shoulder[b],shoulder[j],Vector3.UP,Color("c5a368") if path else Color("9ea456"))
		s.quad(shoulder[j],shoulder[b],toe[b],toe[j],Vector3.UP,Color("ad874c") if path else Color("758d47"))
	# Eastern choir. The other mounds have two longhouses and a shed.
	var buildings:=[Farm.build(i%2),Farm.build(1-i%2),Farm.build(2),People.build(2),Fields._hay()]
	if i==3:buildings[0]=Chapel.build()
	var sites:=[Vector3(-1.,0.,-4.7),Vector3(-4.,0.,5.4),Vector3(8.3,0.,4.),Vector3(2.4,0.,.54),Vector3(10.8,0.,-3.4)]
	for j in buildings.size():
		var data:Array=buildings[j].surface_get_arrays(0)
		var rot:=Basis(Vector3.UP,[0.,-.15+.07*i,1.22,-.5,.23][j])
		for p:Vector3 in data[Mesh.ARRAY_VERTEX]:
			s.points.append(up+sites[j]+rot*p*float([1.,.88,.88,2.1,2.7][j]))
		s.colours.append_array(data[Mesh.ARRAY_COLOR])
	return s.mesh()

func _add(layer:Array[Piece],key:String,mesh:ArrayMesh,p:Vector2,unit:float,turn:float,begin:float,end:=1500.)->void:
	var piece:=_make_piece(mesh,p,turn,unit)
	layer.append(piece)
	_pieces.append(piece)
	_times.append(Vector2(begin,end))
	_layers.append(Layer.TREE if is_same(layer,growth) else (Layer.CATTLE if is_same(layer,animals) else Layer.FARM))
	if not groups.has(key):groups[key]=[]
	groups[key].append(piece)

func _bank(path:PackedVector2Array,begin:float,finish:float,until:float,width:float)->void:
	var bank:=Dike.new()
	add_child(bank)
	bank.configure(path,begin,finish,until,width)
	dikes.append(bank)

func configure(r)->void:
	name="DijkenEnTerpen"
	hide()
	for marker in r.spec.places:
		if marker.id not in KEYS:continue
		centres[marker.id]=Vector2(marker.x,marker.z)
		for child in r.symbols[marker.id].get_children():_blocks.append(child)
	var farms:=[Farm.build(0),Farm.build(1),Farm.build(2)]
	var hay:=Fields._hay()
	var person:=People.build(2)
	var cow:=Stock.build(0)
	var bridge:=Fields._crossing()
	# Aligned with the field shader. Two independent occupation windows,
	# so the coast can retreat without sliding people across the map.
	for i in 2:
		var key:="f1" if i==0 else "f2"
		var p:Vector2=centres[key]
		var turn:=.29 if i==0 else -.71
		var axis:=Vector2.RIGHT.rotated(turn)
		_axes.append(Vector4(p.x,p.y,axis.x,axis.y))
		var begin:=1050. if i==0 else 1297.
		var end:=1316. if i==0 else 1500.
		for j in 3:
			var x:float=[0.,-260.,260.][j]
			var at:=p+axis*x
			var date:=begin+j*4.
			_add(homes,key,farms[(i+j)%2],at+axis.orthogonal()*(21.+11.*j),13.,-turn+j*.04,date,end-j*2.)
			_add(homes,key,bridge,at-axis.orthogonal()*(120.+.031*x),49.,-turn,date,end)
			_add(homes,key,hay,at+(Vector2(58.,-156.)).rotated(turn),43.,.5,date+3.,end)
			_add(homes,key,person,at+Vector2(-53.,54.).rotated(turn),32.,j-turn,date+5.,end)
			_add(animals,key,cow,at+Vector2(28.,253.+57.*j).rotated(turn),39.,1.3*j-turn,date+7.,end)
		_add(homes,key,farms[2],p+Vector2(-330.,-175.).rotated(turn),15.,1.31-turn,begin+8.,end)
		for j in 17:
			var pos:=Vector2((416.+fmod(77.*j,181.))*(-1. if j%2==0 else 1.),312.*cos(1.55*j+.6))
			_add(growth,key,Grove.build(j%3,j),p+pos.rotated(turn),80.+fmod(41.*j,77.),j*1.9,begin-30.,end+8.)
	# The original four dispersed farm anchors precede shared mounds.
	for j in 4:
		var key:String=KEYS[j+3]
		var p:Vector2=centres[key]
		var end:float=[1345.,1330.,1375.,1358.][j]
		_add(homes,key,Farm.build(j%2,true),p,16.,.13*j,1050.+j*5.,end)
		_add(homes,key,farms[2],p+Vector2(-205.,-46.),14.,-.51,1066.+j*6.,end-4.)
		_add(homes,key,hay,p+Vector2(146.,100.),45.,0.,1061.,end)
	# Keep the northern platform inside the dry cell adjoining its name.
	var raised:=[centres.north+Vector2(-100.,0.),Vector2(12175.,2170.),centres.south,Vector2(11880.,4440.)]
	for j in 4:
		var at:Vector2=raised[j]
		_add(homes,"terpen",_village(j),at,[11.9,12.8,12.8,14.][j],[.055,-.15,.14,0.][j],[1328.,1346.,1358.,1292.][j])
		for k in 6:
			var v:=Vector2(-537.-79.*sin(k*2.+j), (k-2.5)*125.+j*19.)
			_add(growth,"oever",Grove.build(k%3,j+k),at+v,97.+48.*sin(k*3.67),k,1100.)
		_add(animals,"oever",cow,at+Vector2(-699.-j*25.,-215.+j*161.),47.,2.,1338.+j)
		_add(animals,"oever",cow,at+Vector2(-791.-j*24.,-301.+j*163.),39.,2.5,1342.+j)
	# Local barrier and a second, longer line on the surviving ground.
	_bank([Vector2(10900.,-960.),Vector2(10570.,-350.),Vector2(10330.,650.),Vector2(10600.,1230.),Vector2(11120.,1720.)],1150.,1240.,1360.,106.)
	_bank([Vector2(11950.,-195.),Vector2(11815.,570.),Vector2(11795.,1570.),Vector2(11800.,2200.),Vector2(11610.,3040.),Vector2(11580.,3690.),Vector2(11470.,4390.),Vector2(11670.,4920.)],1290.,1408.,1500.,119.)
	# Kuinre. Leave the waterway free and the two ring walls apart.
	var town:Vector2=centres.kuin
	_bank([town+Vector2(-285.,-890.),town+Vector2(17.,-506.),town+Vector2(110.,-81.),town+Vector2(38.,392.),town+Vector2(210.,786.),town+Vector2(620.,1160.)],1190.,1380.,1500.,125.)
	for j in 8:
		var shift:=Vector2(-117.+67.*sin(j*.92-1.)+23.*sin(j*3.),-570.+j*158.+21.*sin(j*2.41))
		_add(homes,"kuin",farms[2 if j in [1,5] else j%2],town+shift,11.4+1.3*cos(j*1.33),.32*sin(j*1.67),1165.+j*23.)
		_add(homes,"kuin",hay,town+shift-Vector2(139.,43.*sin(j)),29.+j,1.,1170.+j*24.)
		_add(homes,"kuin",person,town+shift+Vector2(46.,65.),25.,1.7,1178.+j*24.)
		_add(growth,"kuin",Grove.build(j%3,j),town+Vector2(-360.+60.*sin(j),-510.+143.*j),94.+j*6.,j,1100.)
	_add(homes,"burcht1",Castle.build(false),town+Vector2(-675.,315.),9.6,.77,1208.,1377.)
	_add(homes,"burcht2",Castle.build(true),town+Vector2(1280.,-543.),9.1,-.63,1377.)

func _replace_blocks(weight:float)->void:
	for child in _blocks:
		child.visible=weight>.002
		child.scale=Vector3.ONE*maxf(.001,weight)

func clear_map(mat:ShaderMaterial)->void:
	hide()
	_replace_blocks(1.)
	mat.set_shader_parameter("kust_phase",Vector2.ZERO)
	mat.set_shader_parameter("kust_detail",0.)

# In the optional zoom, keep names with their settlement. In normal
# navigation the original positioning, collision and framing rules apply.
func _names(r)->void:
	var t:float=r.year
	var size:float=r.camera.size
	var zoom:=detail(t,size)
	if zoom<=0.:return
	for key in ["kuin","f1","f2","north","south"]:
		var p:Vector2=centres[key]
		var label:Label3D=r.labels[key]
		var w:=1.
		match key:
			"north","south":w=smoothstep(1375.,1390.,t)
			"f1":w=1.-smoothstep(1304.,1316.,t)
			"f2":w=smoothstep(1297.,1309.,t)
		var lift:=clampf(49.+172000./size,63.,192.)
		if key=="kuin":lift+=86.*(1.-smoothstep(2100.,3500.,size))
		if key in ["f1","f2"] and size>2400.:
			lift=lerpf(lift,41.,smoothstep(2400.,3750.,size))
		if key=="south" and size<3000.:
			# At the chapel the name refers to the southern community.
			p=p.lerp(Vector2(11880.,4440.),1.-smoothstep(1400.,3000.,size))
		var position3:=Vector3(p.x,72.,p.y)
		var anchor:Vector3=position3+r.camera.basis.y*lift*size/720.
		label.position=label.position.lerp(anchor,zoom)
		var pos:Vector2=r.camera.unproject_position(label.position)
		var point:Vector2=r.camera.unproject_position(position3)
		var edge:=minf(minf(pos.x-98.,1182.-pos.x),minf(pos.y-54.,650.-pos.y))
		w*=smoothstep(-8.,18.,minf(minf(point.x,1280.-point.x),minf(point.y,720.-point.y)))
		w*=smoothstep(0.,24.,edge)
		label.modulate.a=lerpf(label.modulate.a if label.visible else 0.,w,zoom)
		label.outline_modulate.a=label.modulate.a
		label.visible=label.modulate.a>.002
	# Keep the geographic name in the water beside the island.
	var regional:Label3D=r.labels.sch
	var reference:Vector3=Vector3(11900.,75.,1850.)-r.camera.basis.x*(size*.609)
	var island:=smoothstep(2600.,3600.,size)*(1.-smoothstep(7000.,8600.,size))
	var site:Vector2=r.camera.unproject_position(Vector3(11900.,75.,1850.))
	var w:=island*(1.-smoothstep(100.,330.,site.distance_to(Vector2(640.,360.))))
	regional.position=regional.position.lerp(reference,w)
	regional.modulate.a=lerpf(regional.modulate.a*(1.-zoom),1.,w)
	if w>.001:regional.show()
	regional.outline_modulate.a=regional.modulate.a
	if regional.modulate.a<.002:regional.hide()

func sync(r,update_labels:=true)->void:
	var t:float=r.year
	if t<=1050. or t>=1500. or r.index<0 or r.stage>=0.:
		if visible:clear_map(r.paint)
		return
	show()
	var legacy:=smoothstep(1470.,1500.,t)
	_replace_blocks(legacy)
	if update_labels and inspect and r.full_map:_names(r)
	var open1:=smoothstep(1050.,1085.,t)*(1.-smoothstep(1304.,1316.,t))
	var open2:=smoothstep(1297.,1322.,t)*(1.-legacy)
	r.paint.set_shader_parameter("kust_phase",Vector2(open1,open2))
	var intensity:=smoothstep(1150.,1180.,t)*(1.-legacy)
	r.paint.set_shader_parameter("kust_detail",intensity*(1.-smoothstep(11500.,20600.,r.camera.size)))
	r.paint.set_shader_parameter("strip_f1",_axes[0])
	r.paint.set_shader_parameter("strip_f2",_axes[1])
	for bank in dikes:bank.sync(r)
	var near:=1.-smoothstep(7300.,15400.,r.camera.size)
	for k in _pieces.size():
		var item:=_pieces[k]
		var dates:=_times[k]
		var strength:=smoothstep(dates.x,dates.x+12.,t)
		strength*=1.-smoothstep(dates.y-12.,dates.y,t) if dates.y<1500. else 1.-legacy
		if _layers[k]==Layer.TREE:
			strength*=near if r.ecology.vegetation else 0.
		elif _layers[k]==Layer.CATTLE:
			strength*=near if r.ecology.wildlife else 0.
		if strength>.002:strength*=smoothstep(82.,193.,_clearance(r,item))
		item.renderer.visible=strength>.002
		item.shadow.visible=item.renderer.visible
		if item.renderer.visible:_place(r,item,strength)
