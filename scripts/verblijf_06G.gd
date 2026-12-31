extends "res://scripts/kaartsymbool_06H.gd"
## The camp illustrations use the existing regional scene. Children and
## their shadows share Bewoning's camera bit, including while paused.
const Places=preload("res://scripts/plek_06G.gd")
const Hut=preload("res://scripts/hut_06G.gd")
const People=preload("res://scripts/mensen_06G.gd")
const Items=preload("res://scripts/gerei_06G.gd")
var follow_hunters:=false
var view:=Places.Site.NONE
var current:=Places.Site.NONE

var hunters:Array[Piece]=[]
var dune:Array[Piece]=[]
var levee:Array[Piece]=[]

func configure()->void:
	name="PrehistoricHabitation"
	hide()
	# Local offsets are deliberately fixed, even when the time is reversed.
	var crouching:=People.build(1)
	var walking:=People.build(2)
	var carrying:=People.build(0)
	var fire:=Items.build(0)
	var flint:=Items.build(3)
	# A short stop. No pottery, cultivated fields or permanent buildings.
	_put(hunters,fire,Vector2(-63.,28.),.44,119.)
	_put(hunters,flint,Vector2(117.,116.),-.28,119.)
	_put(hunters,crouching,Vector2(128.,34.),PI+.83,139.)
	_put(hunters,walking,Vector2(-239.,-81.),-.69,139.)
	_put(hunters,carrying,Vector2(170.,-180.),PI+.54,139.)
	_put(dune,Hut.build(false),Vector2(-162.,-64.),.40,104.)
	_put(dune,fire,Vector2(34.,75.),.22,104.)
	_put(dune,flint,Vector2(128.,160.),.53,104.)
	_put(dune,crouching,Vector2(129.,76.),PI+.35,104.)
	_put(dune,walking,Vector2(279.,-78.),PI+.46,104.)
	_put(levee,Hut.build(true),Vector2(-174.,-26.),-PI*.25,84.)
	_put(levee,Items.build(1),Vector2(172.,120.),-.2,84.)
	_put(levee,Items.build(2),Vector2(43.,172.),-.33,84.)
	_put(levee,crouching,Vector2(250.,149.),PI-.3,84.)
	_put(levee,carrying,Vector2(174.,-84.),PI+.74,84.)
	_put(levee,walking,Vector2(-11.,279.),.45,84.)

func _put(group:Array[Piece],model:ArrayMesh,offset:Vector2,turn:float,unit:float)->void:
	var center:=Places.DUNE if is_same(group,dune) else Places.LEVEE
	if is_same(group,hunters):center=Places.HUNTERS
	group.append(_make_piece(model,center+offset,turn,unit))

func hunter_lens(t:float)->float:
	if not follow_hunters and view!=Places.Site.HUNTERS:return 0.
	return Places.window(t,-7499.,-7125.,-6880.,-6500.)

func lens(frame:Vector3,t:float,depth:float,angle:float)->Vector3:
	if view not in [Places.Site.DUNE,Places.Site.LEVEE]:return frame
	var early:=view==Places.Site.DUNE
	var amount:=Places.window(t,-6599.,-6089.,-5639.,-5249.) if early else Places.window(t,-4629.,-4259.,-3999.,-3649.)
	amount*=smoothstep(.04,.18,depth)
	if amount<=0.:return frame
	var center:=Places.DUNE if early else Places.LEVEE
	# Keep the boat upstream in the frame also when looking straight down.
	if not early:center.y-=185.
	var scale:=1160. if early else lerpf(1530.,2160.,smoothstep(.53,1.48,angle))
	var aim:=Vector3(center.x,scale,center.y)
	# Logarithmic zoom with a simultaneous pan, identical in both directions.
	var size:=exp(lerpf(log(frame.y),log(scale),amount))
	var p:=frame.lerp(aim,amount)
	p.y=size
	return p

func _visible(group:Array[Piece],on:bool)->void:
	for item in group:
		item.renderer.visible=on
		item.shadow.visible=on

func clear_map(surface:ShaderMaterial)->void:
	if current==Places.Site.NONE:return
	_visible(hunters,false)
	_visible(dune,false)
	_visible(levee,false)
	hide()
	current=Places.Site.NONE
	surface.set_shader_parameter("camp_ink",Vector4.ZERO)

func sync(r)->void:
	var window:=Places.activity(r.year)
	var focus:=1.-smoothstep(12800.,22000.,r.camera.size)
	var stop:=Places.hunters(r.year)
	var weight:=maxf(stop,maxf(window.x,window.y))*focus
	if weight<.005 or r.stage>=0. or r.index<0 or r.ecology.current.get("mode","")!="regional":
		clear_map(r.paint)
		return
	var early:=window.x>0.
	var group:=dune if early else levee
	var center:=Places.DUNE if early else Places.LEVEE
	if stop>0.:
		group=hunters
		center=Places.HUNTERS
	var margin:=INF
	for item in group:
		margin=minf(margin,_clearance(r,item))
	weight*=smoothstep(95.,230.,margin)
	if weight<.005:
		clear_map(r.paint)
		return
	var target:=Places.Site.DUNE if early else Places.Site.LEVEE
	if stop>0.:target=Places.Site.HUNTERS
	if current!=target:
		_visible(hunters,target==Places.Site.HUNTERS)
		_visible(dune,target==Places.Site.DUNE)
		_visible(levee,target==Places.Site.LEVEE)
		current=target
		show()
	r.paint.set_shader_parameter("camp_ink",Vector4(center.x,center.y,480. if target==Places.Site.LEVEE else 380.,weight))
	for item in group:
		_place(r,item,weight)
