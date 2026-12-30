extends "res://scripts/kaartsymbool_06H.gd"
## One site on the existing moving terrain. Contact samples use the
## unaltered dated map, including the western bank and open channel.
const Ground=preload("res://scripts/zandrug_06I.gd")
const Traces=preload("res://scripts/sporen_06I.gd")
const House=preload("res://scripts/zandhuis_06I.gd")
const Ard=preload("res://scripts/eergetouw_06I.gd")
const Gear=preload("res://scripts/gerei_06G.gd")
const People=preload("res://scripts/mensen_06G.gd")
const Stock=preload("res://scripts/vee_06H.gd")
const Fishing=preload("res://scripts/visserij_06H.gd")
var inspect:=false
var home:Array[Piece]=[]
var field:Array[Piece]=[]
var drains:Array[Piece]=[]
var visit:Array[Piece]=[]
var grazing:Array[Piece]=[]
var oxen:Piece
var implement:Piece
var weir:Piece
var hoofmarks:Piece

func _add(group:Array[Piece],mesh:ArrayMesh,offset:Vector2,turn:float,unit:float)->Piece:
	var piece:=_make_piece(mesh,Ground.REF+offset,turn,unit)
	group.append(piece)
	return piece

func configure()->void:
	name="SchoklandP14"
	hide()
	var standing:=People.build(0)
	var walking:=People.build(2)
	var crouched:=People.build(1)
	var clay:=Gear.build(2)
	var pit:=Gear.build(1)
	# The long axis of the house is SW to NE, the entrance faces SE.
	_add(home,House.build(),Ground.HOUSE,.25*PI,63.)
	_add(home,standing,Vector2(-693.,-108.),1.92,83.)
	_add(home,clay,Vector2(-621.,-61.),.24,89.)
	_add(home,walking,Vector2(-479.,-125.),-2.94,89.)
	_add(home,pit,Vector2(-827.,-15.),.13,89.)
	_add(home,crouched,Vector2(-915.,-13.),-.16,84.)
	# A single field replaces the house after an interval with no dwelling.
	_add(field,Traces.furrows(),Ground.FIELD,Ground.ANGLE,97.)
	oxen=_make_piece(Ard.build(true),Ground.REF+Ground.FIELD,Ground.ANGLE,102.)
	implement=_make_piece(Ard.build(false),Ground.REF+Ground.FIELD,Ground.ANGLE,102.)
	_add(field,standing,Vector2(-529.,245.),2.88,96.)
	_add(field,pit,Vector2(-438.,-44.),.21,86.)
	_add(field,crouched,Vector2(-529.,-35.),0.,90.)
	_add(drains,Traces.channels(),Vector2(-1395.,76.),-.17,97.)
	# Low-water activity. No Bronze Age house on the excavated plot.
	_add(visit,pit,Ground.HEARTH,-.24,99.)
	_add(visit,crouched,Ground.HEARTH+Vector2(-99.,1.),0.,98.)
	_add(visit,clay,Ground.HEARTH+Vector2(13.,88.),-.41,109.)
	_add(visit,Fishing.build(1),Vector2(-317.,-118.),-.21,102.)
	_add(visit,walking,Vector2(-444.,-126.),-.52,94.)
	weir=_make_piece(Traces.stakes(),Ground.REF+Vector2(182.,104.),.24,122.)
	_add(grazing,Stock.build(0),Vector2(-329.,350.),-.33,123.)
	_add(grazing,Stock.build(1),Vector2(-489.,420.),.25,116.)
	hoofmarks=_make_piece(Traces.prints(),Ground.REF+Vector2(-755.,344.),-.08,102.)

func _show_piece(r,item:Piece,w:float,lift:float=0.)->void:
	var draw:=w>.005
	item.renderer.visible=draw
	item.shadow.visible=draw and item not in [hoofmarks,drains[0],field[0],weir,implement]
	if draw:
		_place(r,item,w,lift)
		if item==oxen:
			item.shadow.position+=item.renderer.transform.basis.x*Ard.OX_X

func _on_land(r,items:Array[Piece],weight:float)->void:
	if weight>0.:
		var safe:=INF
		for item in items:safe=minf(safe,_clearance(r,item))
		weight*=smoothstep(80.,160.,safe)
	for item in items:_show_piece(r,item,weight)

func sync(r)->void:
	r.paint.set_shader_parameter("ridge_yard",Vector4.ZERO)
	var t:float=r.year
	if t<= -3699. or t>= -1699. or r.stage>=0. or r.index<0 or r.ecology.current.get("mode","")!="regional":
		hide()
		return
	var focus:=1.-smoothstep(12700.,20500.,r.camera.size)
	var parts:=Ground.activities(t)*focus
	if parts==Vector4.ZERO:
		hide()
		return
	_on_land(r,home,parts.x)
	_on_land(r,field,parts.y)
	_on_land(r,drains,parts.z)
	_on_land(r,visit,parts.w)
	var center:=Ground.REF
	var strength:=0.
	if home[0].renderer.visible:
		center+=Ground.HOUSE+Vector2(133.,150.)
		strength=parts.x
	elif visit[0].renderer.visible:
		center+=Ground.HEARTH
		strength=parts.w*.7
	if strength>0.:
		r.paint.set_shader_parameter("ridge_yard",Vector4(center.x,center.y,473. if parts.x>0. else 279.,strength))
	var stock:bool=r.ecology.wildlife
	var team:=parts.y if stock else 0.
	# Avoid a suspended yoke if cattle are hidden. Both meshes use exactly
	# the same transform, even during the first and final display frames.
	if team>0.:team*=smoothstep(80.,160.,minf(_clearance(r,oxen),_clearance(r,implement)))
	_show_piece(r,oxen,team,6.*team)
	_show_piece(r,implement,team,6.*team)
	_on_land(r,grazing,parts.w if stock else 0.)
	_show_piece(r,hoofmarks,parts.w if stock and grazing[0].renderer.visible and _clearance(r,hoofmarks)>95. else 0.)
	_show_piece(r,weir,parts.w*smoothstep(12.,60.,_clearance(r,weir,true)) if parts.w>0. else 0.,.6)
	show()
