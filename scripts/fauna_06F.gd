extends Node3D
## Dated illustrations on the existing surface. The anchors are
## composition choices, never find spots or inferred migration routes.
const Mammoth=preload("res://scripts/mammoet_06F.gd")
const Reindeer=preload("res://scripts/rendier_06F.gd")
const Beaver=preload("res://scripts/bever_06F.gd")
const Ecology=preload("res://scripts/ecology_06C.gd")
const Grove=preload("res://scripts/grove_mesh_06C.gd")
enum Kind { MAMMOTH, REINDEER, BEAVER }
enum View { NORMAL, PLAIN, BANK }
var view:=View.NORMAL
# The main routes can borrow the Doggerland framing without changing
# a chosen bookmark or extending the animals' dated habitat windows.
var follow_plain:=false

class Animal:
	var kind:Kind
	var cell:Vector2i
	var distances:=PackedVector2Array()
	var late_cell:Vector2i
	var late_place:Vector2
	var late_distances:=PackedVector2Array()
	var site:Ecology.Site
	var place:Vector2
	var height:float
	var turn:float
	var body:MeshInstance3D
	var shade:MeshInstance3D

var animals:Array[Animal]=[]
var _angle:float

func configure(angle:float)->void:
	name="PrehistoricWildlife"
	hide()
	_angle=angle
	# Positions on the same 4 km grid as the name Doggerland.
	_plain(Kind.MAMMOTH,0,Vector2i(154,201),26700.,-.19)
	_plain(Kind.MAMMOTH,1,Vector2i(135,191),23600.,.27)
	_plain(Kind.MAMMOTH,3,Vector2i(143,202),14500.,-.08)
	_plain(Kind.MAMMOTH,2,Vector2i(163,190),21500.,-.48)
	_plain(Kind.REINDEER,0,Vector2i(153,158),20100.,PI+.18)
	_plain(Kind.REINDEER,1,Vector2i(170,163),19300.,PI-.32)
	_plain(Kind.REINDEER,2,Vector2i(162,155),15100.,PI+.41)
	_bank(0,Vector2(14500.,1800.),101.,-2.85)
	_bank(1,Vector2(14900.,2030.),87.,-.24)

func _piece(mesh:ArrayMesh)->MeshInstance3D:
	var piece:=MeshInstance3D.new()
	piece.mesh=mesh
	piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(piece)
	piece.hide()
	return piece

func _animal(kind:Kind,v:int,h:float,heading:float)->Animal:
	var a:=Animal.new()
	a.kind=kind
	a.height=h
	a.turn=heading
	match kind:
		Kind.MAMMOTH:a.body=_piece(Mammoth.build(v))
		Kind.REINDEER:a.body=_piece(Reindeer.build(v))
		Kind.BEAVER:a.body=_piece(Beaver.build(v))
	a.shade=_piece(_footprint(kind,heading,v))
	animals.append(a)
	return a

func _plain(kind:Kind,v:int,cell:Vector2i,h:float,heading:float)->void:
	var a:=_animal(kind,v,h,heading)
	a.cell=cell
	a.place=(Vector2(cell)-Vector2(199.5,199.5)).rotated(-_angle)*4000.
	# Separate Late Glacial illustration in the northeastern lowlands.
	# Reuse the three shapes, without suggesting a known migration path.
	if kind==Kind.REINDEER:
		a.late_cell=[Vector2i(220,180),Vector2i(229,183),Vector2i(226,195)][v]
		a.late_place=(Vector2(a.late_cell)-Vector2(199.5,199.5)).rotated(-_angle)*4000.

func _bank(v:int,p:Vector2,h:float,heading:float)->void:
	var a:=_animal(Kind.BEAVER,v,h,heading)
	a.site=Ecology.site_at(p)
	a.place=p

# Capture only the relevant texels while the original texture is loaded.
func retain(img:Image,columns:int)->void:
	for a in animals:
		if a.kind==Kind.BEAVER:continue
		if columns==4:
			if a.kind!=Kind.REINDEER:continue
			a.late_distances.resize(15)
			for k in 15:
				var q:=img.get_pixelv(a.late_cell+Vector2i(k%4,k/4)*400)
				a.late_distances[k]=Vector2(-q.r,q.g)*.001
			continue
		a.distances.resize(100)
		for k in 100:
			var q:=img.get_pixelv(a.cell+Vector2i(k%10,k/10)*400)
			a.distances[k]=Vector2(-q.r,q.g)

func select_view(plain:bool,bank:bool)->void:
	view=View.PLAIN if plain else (View.BANK if bank else View.NORMAL)

static func _window(t:float,start:float,rise:float,fall:float,end:float)->float:
	return smoothstep(start,rise,t)*(1.-smoothstep(fall,end,t))

func plain_lens(t:float,wildlife:bool)->float:
	if view!=View.PLAIN and not (view==View.NORMAL and follow_plain and wildlife):return 0.
	return _window(t,-48050.,-42550.,-40050.,-35050.)

func bank_lens(t:float)->float:
	return _window(t,-5299.,-4599.,-4099.,-3399.) if view==View.BANK else 0.

func clear_map()->void:
	if not visible:return
	hide()
	for a in animals:
		a.body.hide()
		a.shade.hide()

func _at_water(r,a:Animal)->float:
	var e=r.ecology
	var d:float=r.sample_at(a.place.x,a.place.y)
	# An interpolated shoreline value is not a guaranteed Euclidean
	# clearance. Sample a full-size footprint before easing the symbol.
	var shore:=_window(d,180.,210.,335.,460.)
	if shore<=0.:return 0.
	var fresh:=1.-smoothstep(-6.,0.,e._zone(r,a.site.k,1))
	var margin:=d
	for i in 24:
		var q:=a.place+Vector2.from_angle(i*TAU/24.)*a.height*1.86
		margin=minf(margin,r.sample_at(q.x,q.y))
	return shore*fresh*smoothstep(8.,45.,margin)

# Darkest at the feet. The wider, softer shadow follows the sun rather
# than turning with the camera. Both patches share one draw per animal.
static func _patch(s:Grove.Shape,centre:Vector3,x:Vector3,z:Vector3,alpha:float)->void:
	var edge:=Color("#1c2119",0.)
	for i in 16:
		var a:=TAU*i/16.
		var b:=TAU*(i+1)/16.
		s.points.append_array([centre,centre+x*cos(a)+z*sin(a),centre+x*cos(b)+z*sin(b)])
		s.colours.append_array([Color("#211b17",alpha),edge,edge])

static func _footprint(kind:Kind,turn:float,v:int)->ArrayMesh:
	var s:=Grove.Shape.new()
	var axis:=Basis(Vector3.UP,turn)
	var down:=Vector3(.55,0.,.45)
	var offset:float=[-.29,-.16,.33][kind]
	if kind==Kind.MAMMOTH and v==3:offset=-.15
	var base:=axis.x*offset
	var length:float=[.84,.56,1.58][kind]
	var width:float=[.41,.25,.68][kind]
	_patch(s,base,axis.x*length,axis.z*width,.68)
	_patch(s,base+.51*down,axis.x*length*1.12+.32*down*signf(axis.x.dot(down)),axis.z*width*1.34,.53)
	return s.finish(true)

func _show(a:Animal,p:Vector2,y:float,h:float,ground:Basis)->void:
	var at:=Vector3(p.x,y,p.y)
	var axis:=Basis(Vector3.UP,a.turn)
	var transform3:=ground.scaled(Vector3.ONE*h)
	a.body.transform=Transform3D(transform3*axis,at)
	var lift:=1.6 if a.kind==Kind.BEAVER else 36.
	a.shade.transform=Transform3D(transform3,at+Vector3.UP*lift)
	a.body.show()
	a.shade.show()

func sync(r)->void:
	if not r.ecology.wildlife or r.stage>=0.:
		clear_map()
		return
	# BP uses 1950. Regional years use astronomical numbering (1 BCE = 0).
	var bp:float=1950.-r.year
	var mammoth:=_window(bp,42310.,42850.,43950.,44640.)
	var reindeer:=_window(bp,42150.,42750.,44800.,46940.)
	# Brief examples of other periods, not dates of arrival/extinction.
	reindeer+=_window(bp,32700.,33400.,34900.,35500.)
	var late:=_window(bp,13900.,14200.,14600.,14900.)+_window(bp,11700.,12000.,12600.,12900.)
	var bank:=_window(r.year,-4899.,-4599.,-3999.,-3699.)
	bank*=1.-smoothstep(10000.,15500.,r.camera.size)
	if maxf(bank,maxf(mammoth,reindeer+late))<=0.:
		clear_map()
		return
	var any:=false
	for a in animals:
		var p:=a.place
		var y:=72.
		var ground:=Basis.IDENTITY
		var amount:=0.
		if a.kind==Kind.BEAVER:
			if bank>0. and r.index>=0 and r.ecology.current.get("mode","")=="regional":
				amount=bank*_at_water(r,a)
				if amount>0.:
					y=r.ecology._height(r,a.site)
					ground=r.ecology.tangent(r,a.site)
		elif late>0. and a.kind==Kind.REINDEER and a.late_distances.size()==15:
			var k:=mini(13,floori(r.age_index))
			var cleared:=a.late_distances[k].lerp(a.late_distances[k+1],r.age_index-k)
			amount=late*smoothstep(28.,42.,minf(cleared.x,cleared.y))
			p=a.late_place
		elif r.climate_index>=0. and not a.distances.is_empty():
			var clearance:Vector2=r.ice_clearance(a.distances)
			var space:=minf(clearance.x,clearance.y)
			amount=mammoth if a.kind==Kind.MAMMOTH else reindeer
			amount*=smoothstep(28.,42.,space)
		var h:=a.height*amount
		if h<1.:
			a.body.hide()
			a.shade.hide()
			continue
		_show(a,p,y,h,ground)
		any=true
	visible=any
