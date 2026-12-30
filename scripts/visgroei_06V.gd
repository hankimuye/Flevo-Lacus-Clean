extends Node3D
## Three workplaces, one landscape. Numbers of boats, crates and lorries
## indicate changes in activity. They do not count a fleet or landings.
## https://www.urkeruitgaven.nl/canon/vangen-verwerken-en-verkopen/
## https://www.flevolanderfgoed.nl/home/kunst/noordoostpolder/urk/mozaieken-ijsselmeerafslag.html
const Models=preload("res://scripts/afslag_06V.gd")
const EAST:=Vector2(273.,157.8)
const QuayBuilder=preload("res://scripts/afslag_06W.gd")
const QUAY:=Vector2(318.,358.)
const SOUTH:=.05
# In the southern hall's coordinate frame the office ends at X 76.95
# and the perpendicular hall begins at Z -19.3. Bridge both faces.
const RETURN_OFFSET:=Vector2(97.25,-1.15)
const STEM:=Vector2(417.,291.)
const WEST_FACE:=-PI*.5+.045
const LAKE_SITE:=Vector2(281.,356.)
const ANGLE:=PI*.5+.045
# The main rectangle of BAG 0184100000002627 is approximately
# x1840..1941, z1185..1315. Keep the loading apron on the east.
# Westwal 2, row 5793 of Urk's plan study 1271717LBE, appendix 4.
const WESTWAL:=Vector2(1890.5,1250.)
const SEA_OPEN:=1997.+170./365.
const LAKE_MOVE:=2001.+152./365.
const LANDING:=5.18
const BERTHS:=[226.,238.,250.,274.,286.,298.,319.]
var east:MeshInstance3D
var quay:MeshInstance3D
var wing:MeshInstance3D
var corner:MeshInstance3D
var apron:MeshInstance3D
var neighbours:MeshInstance3D
var achterhuis:MeshInstance3D
var apron_floor:MeshInstance3D
var fill:Array[MeshInstance3D]=[]
var inland:MeshInstance3D
var lake:Array[MeshInstance3D]=[]
var early:Array[MeshInstance3D]=[]
var cutters:Array[MeshInstance3D]=[]
var crates:Array[MeshInstance3D]=[]
var freight:Array[MeshInstance3D]=[]

func _add(form:Mesh,tag:String)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	node.name=tag
	node.mesh=form
	node.hide()
	add_child(node)
	return node

# One low foundation under each hall meets the quays at their actual
# rendered height. Negative skirts stay embedded during the terrain blend.
func _hall(stage:int)->ArrayMesh:
	var s:=Models.Industry.new()
	match stage:
		0:
			s.block(Vector3.ZERO,20.15,6.25,-5.,0.,s.FOOT)
			s.quayside()
		2:
			s.block(Vector3.BACK*11.,70.3,45.3,-4.1,0.,s.METAL)
			s.westwal()
	return s.mesh()

func install(b)->void:
	name="VisserijEnAfslag"
	hide()
	east=_add(_hall(0),"Oosthavenkade")
	quay=_add(QuayBuilder.new().first_hall(),"Schipperkade1965")
	wing=_add(QuayBuilder.new().offices(),"Uitbreiding1974")
	corner=_add(QuayBuilder.new().corner(),"Hoekdeel1982")
	apron=_add(QuayBuilder.new().cross_hall(),"Dwarshal1982")
	apron_floor=_add(QuayBuilder.new().surface(),"Laadterrein1981")
	neighbours=_add(QuayBuilder.new().south_block(),"Buren2001")
	achterhuis=_add(QuayBuilder.new().terminal(),"IJsselmeerafslag2001")
	var wall:=QuayBuilder.new().shoring()
	for i in 3:fill.append(_add(wall,"TijdelijkeRand%d"%i))
	inland=_add(_hall(2),"Westwal")
	var boat:=Models.cutter()
	var stack:=Models.fish_crates()
	var truck:=Models.truck()
	for i in 6:lake.append(_add(b.eiland.motor.mesh,"Motorbotter%d"%i))
	for i in 5:early.append(_add(b.polder.cutter.mesh,"Kotter%d"%i))
	for i in 13:cutters.append(_add(boat,"Boomkor%d"%i))
	for i in 15:crates.append(_add(stack,"Viskisten%d"%i))
	for i in 11:freight.append(_add(truck,"Koelwagen%d"%i))

func _place(node:MeshInstance3D,p:Vector2,y:float,yaw:float,size:float,scale_xz:=Vector2.ONE)->void:
	node.visible=size>.004
	if not node.visible:return
	node.position=Vector3(p.x,y,p.y)
	node.rotation.y=yaw
	node.scale=Vector3(scale_xz.x,size,scale_xz.y)

func _small(node:MeshInstance3D,p:Vector2,y:float,yaw:float,size:float)->void:
	_place(node,p,y,yaw,size,Vector2.ONE*size)

func _boats(t:float,k:float)->void:
	# Fixed moorings between the fingers at x263 and x309. Leave the
	# central fairway, both harbour mouths and the 1981 east fill free.
	# The last pre-war berths fade before we reuse any of them.
	for i in lake.size():
		var x:float=[275.,286.,309.,322.,266.,298.][i]
		var born:=1946.+.39*i if i<4 else 1950.+.6*(i-4)
		var use:=smoothstep(born,born+1.2,t)*(1.-smoothstep(1967.+3.*i,1974.+3.*i,t))
		_small(lake[i],Vector2(x,181.-(x-275.)*.16),.37,1.73,k*use)
	for i in early.size():
		var born:=1948.+1.98*i
		var use:=smoothstep(born,born+1.5,t)*(1.-smoothstep(1961.+1.25*i,1962.+1.25*i,t))
		var x:float=BERTHS[i]
		_small(early[i],Vector2(x,248.-.046*(x-222.)),.39,ANGLE,k*use)
	for i in cutters.size():
		var north:=i<BERTHS.size()
		var x:float=BERTHS[i] if north else 234.+15.*(i-BERTHS.size())
		var z:=(253. if north else 311.)-.046*(x-222.)
		var born:=1962.+1.25*i
		var use:=smoothstep(born,born+1.,t)
		# Larger cutters increasingly land at North Sea ports. A few
		# visiting boats remain. This is not the end of North Sea fishing.
		if i%4!=0:use*=1.-smoothstep(1979.+i*.63,1985.+i*.63,t)
		_small(cutters[i],Vector2(x,z),.39,ANGLE if north else ANGLE-PI,k*use)

# Temporary shoring on the two advancing shorelines. The coordinates
# track the common new_section() in haven_05N.gdshaderinc. The original
# masonry and its replacement are rendered from the existing atlas.
func _works(pair:Vector3,k:float)->void:
	for node in fill:node.hide()
	var progress:=pair.z*1.06-.03
	if progress<=0. or progress>=1.:return
	if pair.x==9.:
		var rise:=49.*progress
		var a:=232.+.715*rise
		var x:=(a+413.)*.5
		var z:=342.-.05*(x-232.)+rise
		var w:=smoothstep(0.,.07,progress)*(1.-smoothstep(.86,.97,progress))
		_place(fill[0],Vector2(x,z),.7,SOUTH,k*w,Vector2(413.-a,1.))
	if pair.x==10.:
		var w:=smoothstep(0.,.06,progress)*(1.-smoothstep(.88,.97,progress))
		for i in 2:
			var z:=276. if i==0 else 308.
			var x:=394.+.043*(z-229.)+(15.+47.*progress)*(-1. if i==0 else 1.)
			_place(fill[i+1],Vector2(x,z),.7,WEST_FACE,k*w,Vector2(91. if i==0 else 134.,1.))

func refresh(b,t:float,active:bool)->void:
	visible=active
	if not active:return
	var k:float=b.precinct.town_size
	var coast:float=b.coast_weight
	# Remove the old moorings before the final survey introduces new
	# timber piers. No moving path has to cross a changing structure.
	_boats(t,k*(1.-smoothstep(.01,.11,b.present_position)))
	var small:=smoothstep(1948.,1948.+291./366.,t)*(1.-smoothstep(1965.33,1966.,t))
	_works(b.precinct.phase_pair,k)
	# The 1965 *southern* roof never turns into the later cross hall.
	# Clear its site for the 2000 building work. This time window is
	# illustrative. The documented 2005 demolition is on the stem.
	var market:=smoothstep(1964.7,1965.+120./365.,t)*(1.-smoothstep(1999.32,2000.25,t))
	var larger:=smoothstep(1973.62,1974.49,t)*market
	var modern:=smoothstep(1981.04,1982.+141./365.,t)*(1.-smoothstep(2005.,2005.9,t))
	var yard:=smoothstep(1980.85,1981.2,t)
	var restaurant:=smoothstep(2000.27,LAKE_MOVE,t)
	var offshore:=smoothstep(1996.42,SEA_OPEN,t)
	var transfer:=smoothstep(SEA_OPEN,SEA_OPEN+.38,t)
	var ground:=.7+4.8*coast
	var level:=ground+(LANDING-.7)*k
	var floor_y:=lerpf(8.6,-23.68,coast)
	_place(east,EAST,lerpf(.7,LANDING,k*small),.165,k*small)
	_place(quay,QUAY,lerpf(ground,level,market),SOUTH,k*market)
	_place(wing,QUAY+Vector2(64.5,0.).rotated(-SOUTH),lerpf(ground,level,larger),SOUTH,k*larger)
	_place(apron_floor,Vector2(369.,282.),lerpf(ground,level-.08,yard),.045,k*yard)
	_place(apron,STEM,lerpf(ground,level,modern),WEST_FACE,k*modern)
	# Includes the 1997 move. Take the link down with the south block
	# during redevelopment, so it cannot remain as a detached segment.
	var joined:=minf(larger,modern)
	_place(corner,QUAY+RETURN_OFFSET.rotated(-SOUTH),lerpf(ground,level,joined),SOUTH,k*joined)
	_place(neighbours,Vector2(317.,363.),lerpf(ground,level,restaurant),SOUTH,k*restaurant)
	_place(achterhuis,LAKE_SITE,lerpf(ground,level,restaurant),SOUTH,k*restaurant)
	_place(inland,WESTWAL,floor_y,PI*.5,k*offshore,Vector2(.90,1.42))
	for i in 4:
		var x:=260.+9.*i
		var activity:=1. if i<2 else smoothstep(1962.,1963.,t)
		_small(crates[i],Vector2(x,175.-(x-230.)/6.),5.16,.165,k*small*activity)
	# Lake fish continue to be handled on the same site even after
	# the last sea-fish sales. Use the stem while the south is rebuilt.
	var on_stem:=smoothstep(1998.7,1999.29,t)
	var to_lake:=smoothstep(LAKE_MOVE,LAKE_MOVE+.3,t)
	for i in 3:
		var p:=QUAY+Vector2(-26.+19.*i,21.5).rotated(-SOUTH)
		var still_here:=market*(1.-on_stem)*(1.-transfer if i==1 else 1.)
		_small(crates[4+i],p,level+.02,SOUTH,k*still_here)
		var q:=STEM+Vector2(-25.+13.*i,20.).rotated(-WEST_FACE)
		_small(crates[12+i],q,level+.02,WEST_FACE,k*on_stem*(1.-to_lake))
	for i in 3:
		var p:=WESTWAL+Vector2(54.,15.+18.*i)
		_small(crates[7+i],p,floor_y+.01,PI*.5,k*transfer)
	var south:=to_lake*(1.-smoothstep(.1,.32,b.present_position))
	for i in 2:
		_small(crates[10+i],Vector2(276.+8.*i,378.),level+.02,SOUTH,k*south)
	var road:=smoothstep(1977.,1979.,t)*(1.-transfer)
	_small(freight[0],Vector2(395.,290.),level+.02,ANGLE,k*road*(1.-smoothstep(1980.7,1981.,t)))
	for i in 4:
		var q:=STEM+Vector2(-36.+16.*i,29.+3.*sin(.91*(t-1982.)+i)).rotated(-WEST_FACE)
		_small(freight[1+i],q,level+.03,WEST_FACE-PI*.5,k*modern*road)
	# Only short shunting movements on the paved yard. The year, not a
	# free-running clock, controls the motion in both directions.
	for i in 6:
		var bay:float=[0.,2.,5.,8.,10.,13.][i]
		var z:=.90*(64.4-6.85*bay)
		var x:=50.+9.*(.5-.5*cos((t-SEA_OPEN)*2.75+i*2.13))
		_small(freight[5+i],WESTWAL+Vector2(x,z),floor_y+.01,0.,k*transfer)
