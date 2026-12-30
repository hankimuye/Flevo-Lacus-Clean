extends "res://scripts/kaartsymbool_06H.gd"
## The field pattern and the farms share a fixed local coordinate system.
## The only source of lost ground is the existing regional shoreline record.
const Farm=preload("res://scripts/boerderij_06M.gd")
const People=preload("res://scripts/mensen_06G.gd")
const Stock=preload("res://scripts/vee_06H.gd")
const Wattle=preload("res://scripts/erf_06K.gd")
const Objects=preload("res://scripts/gerei_06G.gd")
const Hut=preload("res://scripts/hut_06G.gd")
const TIMES:=[[0.,1000.],[11.,1045.],[18.,1065.],[33.,1100.],[37.,1112.],
	[46.,1132.],[55.,1150.],[62.,1165.],[73.,1200.],[86.,1240.],
	[98.,1270.],[111.,1315.],[123.,1350.]]
const KEYS:=["nag","mar"]
var inspect:=false
var top:=0.
var homes:Array[Piece]=[]
var animals:Array[Piece]=[]
var growth:Array[Piece]=[]
var _pieces:Array[Piece]=[]
enum Layer { YARD, HERD, PLANTS }
var _opening:=PackedFloat32Array()
var _layers:=PackedByteArray()
var _margin:=[0.,0.]
var _centres:=PackedVector2Array()
var _split:=0
var _axes:Array[Vector4]=[]
var _origin:=Vector2.ZERO
var _turn:=0.
var _scale:=1.

func _close(r,i:int)->Vector3:
	var centre:=_centres[i]
	centre+=Vector2(0.,-47.)-Vector2(sin(r.bearing),cos(r.bearing))*162.*(1.-top)
	return Vector3(centre.x,lerpf(1080.,1750.,top)*(1. if i==0 else .70),centre.y)

func view(r,frame:Vector3)->Vector3:
	var t:float=r.year
	if t<=1000. or t>=1350.:return frame
	var pair:=_centres[0].lerp(_centres[1],.5)
	var middle:=Vector3(pair.x,lerpf(3240.,4700.,top),pair.y)
	# Always zoom out before crossing the channel. Do not leave the bank
	# behind during the comparison of the two islands between 1200 and 1315.
	if t<=1112.:return r._interpolate(frame,_close(r,0),smoothstep(1000.,1065.,t))
	if t<=1132.:return r._interpolate(_close(r,0),middle,smoothstep(1112.,1132.,t))
	if t<=1150.:return r._interpolate(middle,_close(r,1),smoothstep(1132.,1150.,t))
	if t<=1200.:return r._interpolate(_close(r,1),middle,smoothstep(1165.,1200.,t))
	return r._interpolate(middle,frame,smoothstep(1315.,1350.,t))

static func detail(t:float,size:float)->float:
	return smoothstep(1000.,1040.,t)*(1.-smoothstep(1315.,1350.,t))*(1.-smoothstep(4900.,9200.,size))

# A few rough boards carry the path over the long drainage ditch.
static func _crossing()->ArrayMesh:
	var s:=Hut.Builder.new()
	for i in 7:
		var z:=(i-3)*.16
		var p:=Vector3(-.47-.02*sin(i*2.),.081,z-.075)
		var edge:=p+Vector3(.95+.025*cos(i),0.,0.)
		var back:=Vector3.BACK*.15
		s.quad(p,edge,edge+back,p+back,Vector3.UP,Color("c09558") if i%2==0 else Color("cda16a"))
		s.quad(p+back,edge+back,edge+back-.06*Vector3.UP,p+back-.06*Vector3.UP,Vector3.BACK,Color("785336"))
	for side:float in [-1.,1.]:
		for end:float in [-1.,1.]:
			var base:=Vector3(.45*side,-.045,.40*end)
			s.pole(base,base+Vector3.UP*.32,.054)
	return s.mesh()

static func _hay()->ArrayMesh:
	var s:=Objects.Objects.new()
	s.profile(Vector3.ZERO,[Vector2(.59,.0),Vector2(.74,.32),Vector2(.58,.92),Vector2(.16,1.39),Vector2(.04,1.45)],
		[Color("af7139"),Color("d59a42"),Color("e5b153"),Color("f1c768")],.083,.89)
	return s.mesh()

func _at(group:Array[Piece],model:ArrayMesh,x:float,z:float,unit:float,turn:float=0.,begin:float=1060.)->void:
	var p:=_origin+Vector2(x,z).rotated(_turn)*_scale
	var piece:=_make_piece(model,p,turn-_turn,unit*_scale)
	group.append(piece)
	_pieces.append(piece)
	_opening.append(begin)
	_layers.append(Layer.PLANTS if is_same(group,growth) else (Layer.HERD if is_same(group,animals) else Layer.YARD))

func configure(r)->void:
	name="Veenerven"
	hide()
	var models:=[Farm.build(0),Farm.build(1),Farm.build(2)]
	var hurdles:=Wattle._hurdle()
	var worker:=People.build(2)
	var milker:=People.build(0)
	var bridge:=_crossing()
	var hay:=_hay()
	var cattle:=Stock.build(0)
	var calf:=Stock.build(1)
	var clumps:=[Grove.build(3,0),Grove.build(3,2)]
	for i in 2:
		# Retain the original anchors and label visibility tests. Their
		# block icons give way to the same 3D farms at all viewer scales.
		var place:Dictionary=r.spec.places.filter(func(s):return s.id==KEYS[i])[0]
		_origin=Vector2(place.x,place.z)
		_centres.append(_origin)
		for block in r.symbols[KEYS[i]].get_children():block.hide()
		_turn=.18 if i==0 else -.36
		_scale=1. if i==0 else .68
		var axis:=Vector2.RIGHT.rotated(_turn)/_scale
		_axes.append(Vector4(_origin.x,_origin.y,axis.x,axis.y))
		if i==1:
			_split=_pieces.size()
			models[0]=Farm.build(0,true)
			models[1]=Farm.build(1,true)
			# Two raised houses with outbuildings and a pasture. Keep the
			# collecting ditch open between the bridge and the next yard.
			_at(homes,models[1],-8.,-44.,14.,-.03,1050.)
			_at(homes,models[0],-263.,-105.,12.,-.21,1063.)
			_at(homes,models[2],239.,-43.,15.,.14,1073.)
			_at(homes,models[2],-285.,213.,12.,-.24,1081.)
			_at(homes,bridge,0.,120.,52.,.05,1054.)
			_at(homes,bridge,-260.,112.,46.,.12,1067.)
			_at(homes,hurdles,-305.,28.,30.,-.14,1067.)
			_at(homes,hurdles,184.,41.,30.,.15,1077.)
			_at(homes,hurdles,292.,23.,27.,.07,1078.)
			_at(homes,hurdles,158.,-81.,29.,1.54,1074.)
			_at(homes,hay,43.,233.,46.,-.03,1063.)
			_at(homes,hay,-30.,269.,38.,-.02,1074.)
			_at(homes,worker,54.,63.,32.,-.46,1058.)
			_at(homes,milker,-195.,38.,33.,-1.17,1069.)
			_at(animals,cattle,-19.,-247.,39.,1.73,1068.)
			_at(animals,calf,62.,-308.,34.,2.42,1070.)
			_at(animals,cattle,288.,217.,41.,-.13,1078.)
		else:
			_at(homes,models[0],0.,-22.,14.,.04,1050.)
			_at(homes,models[1],-258.,-49.,13.,-.08,1062.)
			_at(homes,models[1],257.,-8.,14.,.095,1076.)
			_at(homes,models[2],93.,-133.,13.,1.40,1066.)
			_at(homes,models[2],-306.,-196.,14.,-.31,1080.)
			_at(homes,bridge,0.,120.,54.,-.05,1050.)
			_at(homes,bridge,-260.,112.,50.,.06,1062.)
			_at(homes,bridge,260.,128.,48.,.01,1076.)
			_at(homes,hurdles,-67.,191.,28.,-.08,1075.)
			_at(homes,hurdles,83.,196.,27.,.01,1077.)
			_at(homes,hurdles,113.,254.,29.,1.55,1078.)
			_at(homes,hurdles,-145.,-218.,29.,1.50,1070.)
			_at(homes,hay,-66.,-147.,48.,.1,1064.)
			_at(homes,hay,6.,-221.,37.,.1,1074.)
			_at(homes,hay,353.,-190.,44.,-.23,1082.)
			_at(homes,worker,-77.,65.,32.,-.24,1054.)
			_at(homes,milker,44.,43.,33.,-1.72,1054.)
			_at(homes,worker,218.,74.,31.,2.78,1079.)
			_at(animals,cattle,-45.,249.,41.,-.73,1062.)
			_at(animals,calf,31.,297.,34.,2.42,1065.)
			_at(animals,cattle,-14.,383.,40.,.23,1075.)
			_at(animals,cattle,-255.,-322.,40.,1.85,1085.)
		for j in 9:
			var x:float=[-409.,409.,-481.,504.,-93.,154.,309.,-465.,489.][j]
			var z:float=[72.,47.,-68.,-141.,-216.,-312.,287.,339.,211.][j]
			if i==1:
				x+=22.*cos(8.12*j)
				z+=46.*sin(31.21*j)
			_at(growth,Grove.build(j%3,i+j),x,z,80.+fmod(123.*j,81.),j*1.7,1015.)
		for j in 19:
			var side:=1. if j%2==0 else -1.
			var pos:=Vector2(side*(428.+fmod(211.*j,188.)),300.*sin(1.48*j+2.*i))
			_at(growth,Grove.build(1+(j%2),j),pos.x,pos.y,44.+fmod(47.*j,64.),j*2.,1019.)
		for j in 30:
			var x:float=(128.+(260. if j%3==0 else 0.))*(-1. if j%2==0 else 1.)
			var z:float=(205.+fmod(j*73.,398.))*(1. if j%4<2 else -1.)
			_at(growth,clumps[j%2],x+18.*sin(j*4.),z,16.+fmod(j*13.,18.),j*2.16,1010.)

func clear_map(mat:ShaderMaterial)->void:
	hide()
	mat.set_shader_parameter("strip_phase",Vector3.ZERO)

func sync(r,update_labels:bool=true)->void:
	var t:float=r.year
	if t<=1000. or t>=1350. or r.index<0 or r.stage>=0.:
		if visible:clear_map(r.paint)
		return
	show()
	var detail_strength:=1.-smoothstep(5200.,14000.,r.camera.size)
	for i in 2:
		r.paint.set_shader_parameter("strip_"+KEYS[i],_axes[i])
		var p:=_centres[i]
		var d:float=r.sample_at(p.x,p.y)
		_margin[i]=smoothstep(85.,235.,d)
		var label:Label3D=r.labels[KEYS[i]]
		# A regional offset can fall off screen even when the village
		# itself is in the centre. Anchor the name again in the close view.
		var close:bool=inspect and r.full_map and r.camera.size<=5000.
		if update_labels and (label.visible or (close and r.symbols[KEYS[i]].visible)):
			# Preserve the original label offsets outside the close-up.
			var alpha:float=label.modulate.a*smoothstep(103.,192.,d)
			if close:alpha=smoothstep(1050.,1074.,t)*smoothstep(112.,227.,d)
			var nearby:=1.-smoothstep(5000.,8200.,r.camera.size)
			var anchor:=Vector3(p.x,75.,p.y)
			var offset:Vector3=r.camera.basis.y*minf(173.,46.+191000./r.camera.size)*(r.camera.size/720.)
			label.position=label.position.lerp(anchor+offset,nearby)
			var pos:Vector2=r.camera.unproject_position(label.position)
			alpha*=smoothstep(0.,20.,minf(minf(pos.x-75.,1205.-pos.x),minf(pos.y-54.,660.-pos.y)))
			label.modulate.a=alpha
			label.outline_modulate.a=alpha
			label.visible=alpha>.002
	var settle:=smoothstep(1040.,1105.,t)
	r.paint.set_shader_parameter("strip_phase",Vector3(settle,_margin[0],_margin[1]))
	for k in _pieces.size():
		var item:=_pieces[k]
		var wild:=_layers[k]==Layer.PLANTS
		var strength:=smoothstep(_opening[k],_opening[k]+19.,t)
		if wild:
			strength*=detail_strength if r.ecology.vegetation else 0.
		else:
			strength*=_margin[0 if k<_split else 1]
			if _layers[k]==Layer.HERD and not r.ecology.wildlife:strength=0.
		if strength>.002:
			var margin:=_clearance(r,item)
			strength*=smoothstep(76.,167. if wild else 204.,margin)
		item.renderer.visible=strength>.002
		item.shadow.visible=strength>.002
		if item.renderer.visible:_place(r,item,strength)

func cleared(p:Vector2,t:float)->float:
	var clear:=0.
	for i in 2:
		var rel:Vector2=p-_centres[i]
		var a:=_axes[i]
		var d:=maxf(absf(rel.x*a.z+rel.y*a.w),absf(rel.y*a.z-rel.x*a.w))
		clear=maxf(clear,1.-smoothstep(588.,835.,d))
	return clear*smoothstep(1040.,1095.,t)*(1.-smoothstep(1260.,1325.,t))
