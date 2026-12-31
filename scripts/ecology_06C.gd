extends Node3D
## Cartographic symbols, attached to the same terrain as the moving water.
## Candidate positions and shape variants never depend on the date or camera.
const Bank=preload("res://scripts/oever_06K.gd")
const Waters=preload("res://scripts/vaarwater_06J.gd")
const Ridge=preload("res://scripts/zandrug_06I.gd")
const Places=preload("res://scripts/plek_06G.gd")
const Peat=preload("res://scripts/veen_06E.gd")
const MeshKit=preload("res://scripts/grove_mesh_06C.gd")
var chronology:=preload("res://scripts/vegetation_06C.gd").new()
var current:Dictionary={}
var vegetation:=true
var wildlife:=true
var batches:Array[MultiMesh]=[]
# Optional inspection at the renderer boundary. The dummy driver used by
# headless builds discards instance transforms after submission.
var inspect_instance:Callable
var count:=PackedInt32Array()
var sites:Array[Site]=[]
var marsh:Array[PackedByteArray]=[]
var relief:Array[PackedByteArray]=[]
var _heights:Dictionary={}
var _height_date:=INF
var _last:=Vector2(INF,INF)
var _pose:=Transform3D.IDENTITY
var _visible_sites:Array[Site]=[]
var _ready_sites:=false
const NX:=1025
const ORIGIN:=483*NX+576
const STEP:=128.
const HAUNTS:=[Vector2(10950.,3120.),Vector2(14700.,-1150.)]

class Site:
	var p:Vector2
	var k:int
	var plane:Vector2i
	var blend:Vector2
	var variant:int
	var size:float
	var angle:float
	var density:float
	var ticket:float
	var deer:=false
	var opening:=Vector2.ZERO
	var local_bank:=0.
	var ridge:=false
	var waterside:=false
	var almere:=false
	var detail_rank:=0.
	var farm_opening:=0.
	var clearing:=Vector3.ZERO
	var reeds:=Places.Site.NONE
	var near:=Vector2.ZERO

func configure()->bool:
	hide()
	name="WoodlandAndMarsh"
	return chronology.configure()

# Share the verified bytes of the regional epochs with the terrain loader.
func retain(t:int,raw:PackedByteArray,shape:bool)->void:
	if t< -8999 or t>800:return
	if shape:relief.push_front(raw)
	else:marsh.push_front(raw)

static func site_at(p:Vector2)->Site:
	var s:=Site.new()
	s.p=p
	s.k=ORIGIN+roundi(p.x/STEP)+NX*roundi(p.y/STEP)
	var cell:=(p/STEP-Vector2.ONE)*.5
	s.plane=Vector2i(cell.floor())*2+Vector2i.ONE
	s.blend=cell-cell.floor()
	return s

func _seed(p:Vector2,v:int,h:float,turn:float,density:float,ticket:float,deer:bool=false)->void:
	var s:=site_at(p)
	s.variant=v
	s.size=h
	s.angle=turn
	s.density=density
	s.ticket=ticket
	s.deer=deer
	sites.append(s)

func _plant(places:Array)->void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=603124
	var patches:=FastNoiseLite.new()
	patches.seed=1959
	patches.frequency=.00042
	patches.fractal_octaves=3
	# A softened footprint around the study area, well beyond both close views.
	for z in range(-58,59):
		for x in range(-58,101):
			var p:=Vector2(x+rng.randf_range(-.46,.46),z+rng.randf_range(-.46,.46))*305.
			var delta:=p-Vector2(clampf(p.x,0.,12000.),clampf(p.y,0.,1700.))
			var envelope:=1.-smoothstep(11200.,16600.,delta.length())
			if envelope<=0.:continue
			var noise:=patches.get_noise_2d(p.x,p.y)
			var w:=envelope*clampf(.46+noise*2.3,0.,1.)
			if p.distance_to(HAUNTS[0])<570. or p.distance_to(HAUNTS[1])<490.:continue
			var rank:=rng.randf()
			if rank>w+.12:continue
			_seed(p,rng.randi_range(0,2),rng.randf_range(197.,351.),rng.randf_range(-PI,PI),w,rank)
			# Younger and smaller silhouettes in dense stands.
			if w>.82 and rank<.38:
				var off:=Vector2.from_angle(rng.randf()*TAU)*rng.randf_range(140.,211.)
				_seed(p+off,rng.randi_range(0,2),rng.randf_range(119.,240.),rng.randf_range(-PI,PI),w,rank+.03)
	# The positions are drawn clearings near Schokland, not find coordinates.
	for center:Vector2 in HAUNTS:
		var j:=0
		for d:Vector2 in [Vector2(-367.,-69.),Vector2(-92.,129.),Vector2(72.,-205.),Vector2(254.,-88.)]:
			if center==HAUNTS[1] and j==2:break
			_seed(center+d,j%3,174. if j==0 else 118.+j*7.,[.33,-.39,-.15,2.89][j],1.,0.,true)
			j+=1
	# Broken reed fringes near the two occupation sites. Keep
	# the previous random sequence and its animal groups untouched.
	for i in 170:
		var p:=Places.LEVEE+Vector2(rng.randf_range(-1810.,1810.),rng.randf_range(-1180.,950.))
		_seed(p,i%3,rng.randf_range(45.,95.),rng.randf_range(-PI,PI),0.,0.)
		sites.back().reeds=Places.Site.LEVEE
	for i in 145:
		var p:=Places.DUNE+Vector2(rng.randf_range(-1200.,1210.),rng.randf_range(-1120.,-220.))
		_seed(p,i%3,rng.randf_range(42.,78.),rng.randf_range(-PI,PI),0.,0.)
		sites.back().reeds=Places.Site.DUNE
	# Keep the old random sequence. The additional sites carry a wet wood
	# or a reed tuft according to distance from the dated waterline.
	for i in 470:
		var p:=Ridge.REF+Vector2(rng.randf_range(-2200.,1300.),rng.randf_range(-1770.,1840.))
		_seed(p,i%3,rng.randf_range(105.,180.),rng.randf_range(-PI,PI),rng.randf(),rng.randf())
		var edge:=(p-Ridge.REF-Ridge.CENTER).length()
		sites.back().size*=1.-smoothstep(1020.,1700.,edge)
		sites.back().ridge=true
	# Closely spaced seeds for the two low-angle lake views. A seed is
	# selected by the dated shoreline below, never by a vessel's position.
	for i in 1560:
		var east:=i<610
		var span:=Vector2(2050.,1880.) if east else Vector2(3650.,3200.)
		var v:=Vector2(rng.randf_range(-1.,1.),rng.randf_range(-1.,1.))
		var p:Vector2=(Waters.EAST if east else Waters.WEST)+v*span
		var soften:=1.-smoothstep(.72,1.,v.length())
		_seed(p,i%3,rng.randf_range(105.,205.)*soften,rng.randf_range(-PI,PI),rng.randf(),rng.randf())
		sites.back().waterside=true
	# Add seeds last to keep all preceding periods deterministic.
	for i in 660:
		var v:=Vector2(rng.randf_range(-1.,1.),rng.randf_range(-1.,1.))
		var p:=Bank.CENTER+v*Vector2(2250.,2110.)
		var edge:=1.-smoothstep(.72,1.,v.length())
		_seed(p,i%3,rng.randf_range(89.,164.)*edge,rng.randf_range(-PI,PI),rng.randf(),rng.randf())
		sites.back().almere=true
	for site in sites:
		site.farm_opening=Bank.clearing(site.p)
		site.detail_rank=rng.randf()
		site.near=Peat.vicinity(site.p,places)
		site.opening=Places.opening(site.p)
		site.clearing=Places.clearing(site.p)
		site.local_bank=Places.riverbank(site.p)
	count.resize(16)
	for i in 16:
		var node:=MultiMeshInstance3D.new()
		var m:=MultiMesh.new()
		m.transform_format=MultiMesh.TRANSFORM_3D
		m.mesh=MeshKit.build(i/3,i%3)
		m.instance_count=sites.size() if i==15 else (8 if i>=12 else sites.size()/2)
		m.visible_instance_count=0
		m.custom_aabb=AABB(Vector3(-19000.,-200.,-19000.),Vector3(52000.,1600.,40000.))
		node.multimesh=m
		node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		batches.append(m)
		add_child(node)
	_ready_sites=true

# Mirror the three tidal type channels and their crossing clock at a source node.
func _zone(r,k:int,channel:int)->float:
	var i:int=r.index
	var j:=3*k+channel
	var a:=marsh[i][j]-128.
	var b:=marsh[i+1][j]-128.
	if i>=r.timing.size():return lerpf(a,b,r.phase)
	var cut:float=r.timing[i].raw[k*4+channel+1]/255.
	var u:float=r.phase
	if cut<=0. or cut>=1.:return lerpf(a,b,u)
	if u<cut:return a*(cut-u)/cut
	return b*(u-cut)/(1.-cut)

# The visible 160 km PlaneMesh has 625 intervals. Its vertices fall on odd
# multiples of 128 m. Use the same relief profile and shoreline as dal_05S.
func _vertex(r,x:int,z:int)->float:
	var k:=ORIGIN+x+NX*z
	if _heights.has(k):return _heights[k]
	var p:=Vector2(x*STEP,z*STEP)
	if r.year>Peat.START:
		var d:float=r.sample_at(p.x,p.y)
		var rise:=d*.01
		var local:=(p-Vector2(-300.,120.))/Vector2(450. if p.x< -300. else 1100.,900. if p.y<120. else 550.)
		var hill:=exp(-local.length_squared())
		if rise>0. and rise<3.55:
			var bank:=smoothstep(-1499.,-920.,r.year)*(1.-smoothstep(1400.,1438.,r.year))
			var peat:=smoothstep(.05,.6,r.sample_at(p.x,p.y,1))
			rise+=.83*bank*peat*(1.-hill)*smoothstep(0.,1.45,rise)*(1.-smoothstep(1.45,3.55,rise))
		var h:float=smoothstep(0.,3.55,rise)*(72.+260.*hill)
		_heights[k]=h
		return h
	var d:float=r._shore_at(k)
	# Most visible vertices are on the flat 72-unit reference surface.
	var i:int=r.index
	if d>=355. and (abs(x)>28 or abs(z)>24):
		if i==3 or (relief[i][4*k+2]==112 and relief[mini(2,i+1)][4*k+2]==112):
			_heights[k]=72.
			return 72.
	var a:=(p-Vector2(-300.,120.))/Vector2(450. if p.x< -300. else 1100.,900. if p.y<120. else 550.)
	var h:=72.+260.*exp(-a.length_squared())
	if i<3:
		var v:float=r.phase
		var b:=mini(i+1,2)
		var rise:=(lerpf(relief[i][4*k+2],relief[b][4*k+2],v)-112.)/255.
		var crest:=maxf(0.,rise)
		var profile:=420.*minf(1.,1.8*crest/(crest+.45))+145.*minf(rise,0.)
		var clear:=1.
		if absf(profile)>.01:
			clear=(1.-smoothstep(-1.25,1.25,_zone(r,k,1)))*(1.-smoothstep(-1.25,1.25,_zone(r,k,2)))
		var mask:=lerpf(relief[i][4*k+3],relief[b][4*k+3],v)/255.
		h=lerpf(h,72.+profile*clear,mask*(1.-smoothstep(-3849.,-2749.,r.year)))
	h*=smoothstep(0.,355.,d)
	_heights[k]=h
	return h

func _height(r,s:Site)->float:
	var a:=s.plane
	var f:=s.blend
	var b:=_vertex(r,a.x+2,a.y)
	var c:=_vertex(r,a.x,a.y+2)
	if f.x+f.y<=1.:return (1.-f.x-f.y)*_vertex(r,a.x,a.y)+f.x*b+f.y*c
	return (f.x+f.y-1.)*_vertex(r,a.x+2,a.y+2)+(1.-f.y)*b+(1.-f.x)*c

# The local slopes of the same triangle used by _height. A low body and
# its contact shade must follow both axes of the bank when viewed closely.
func tangent(r,s:Site)->Basis:
	var p:=s.plane
	var b:=_vertex(r,p.x+2,p.y)
	var c:=_vertex(r,p.x,p.y+2)
	var grad:Vector2
	if s.blend.x+s.blend.y<=1.:
		var a:=_vertex(r,p.x,p.y)
		grad=Vector2(b-a,c-a)/(2.*STEP)
	else:
		var d:=_vertex(r,p.x+2,p.y+2)
		grad=Vector2(d-c,d-b)/(2.*STEP)
	return Basis(Vector3(1.,grad.x,0.),Vector3.UP,Vector3(0.,grad.y,1.))

# Match the display bank in landscape_04Z.gdshader for the small set of
# foreground reeds only. Retain the separate check on the source terrain.
static func _kernel(d:float)->float:
	var a:=maxf(0.,1.-.16*d*d)
	return a*a*a

static func _dune_edge(r,s:Site)->float:
	var grid:=s.p/STEP
	var f:=grid-grid.round()
	var damp:=0.
	var total:=0.
	for j in range(-2,3):
		var row:=_kernel(j-f.y)
		for i in range(-2,3):
			var w:=row*_kernel(i-f.x)
			damp+=w*(1.-smoothstep(-52.,104.,r._shore_at(s.k+i+j*NX)))
			total+=w
	return 1260.*(.278-damp/total)

func _write(key:int,at:Vector3,basis:Basis)->void:
	var tr:=Transform3D(basis,at)
	batches[key].set_instance_transform(count[key],tr)
	if inspect_instance.is_valid():inspect_instance.call(key,count[key],tr)
	count[key]+=1

func _draw_site(r,s:Site,kind:int,h:float)->void:
	if h<2.:return
	var y:=_height(r,s)
	var at:=Vector3(s.p.x,y,s.p.y)
	var span:=h*(.72 if kind==4 else 1.)
	_write(kind*3+s.variant,at,Basis(Vector3.UP,s.angle).scaled(Vector3.ONE*h))
	_write(15,at+Vector3.UP*2.,Basis.IDENTITY.scaled(Vector3.ONE*span))

func set_layers(plants:bool,animals:bool)->void:
	vegetation=plants
	wildlife=animals
	_last=Vector2(INF,INF)

func clear_map(mat:ShaderMaterial)->void:
	hide()
	_last=Vector2(INF,INF)
	mat.set_shader_parameter("woodland",Vector4.ZERO)
	mat.set_shader_parameter("water_paint",0.)
	mat.set_shader_parameter("bank_detail",0.)
	mat.set_shader_parameter("lake_detail",0.)
	mat.set_shader_parameter("levee_ink",Vector3.ZERO)
	mat.set_shader_parameter("dune_ink",Vector3.ZERO)
	mat.set_shader_parameter("ridge_ink",Vector4.ZERO)
	mat.set_shader_parameter("fen_ink",Vector2.ZERO)

func sync(r)->void:
	# Raised settlements continue on the same grid past the vegetation
	# window. Invalidate cached heights even when plants are out of view.
	if _height_date!=r.year:
		_heights.clear()
		_height_date=r.year
	current=Peat.sample(chronology,r.year,r.stage)
	if current.mode not in ["regional","peat"] or current.strength<=0. or r.index<0:
		clear_map(r.paint)
		return
	var style:Vector4=current.style
	var alpha:float=current.strength
	var size:float=r.camera.size
	var late:=smoothstep(-2200.,-1499.,r.year)
	var focus:=1.-smoothstep(13500.,19900.+8500.*late,size)
	var local:=Ridge.local_weight(r.year)
	var detail:=local*(1.-smoothstep(2700.,5700.,size))
	var wet_belt:=Ridge.belt(r.year)
	var uses:=Ridge.activities(r.year)
	var carr:=Places.window(r.year,-3599.,-3310.,-2780.,-2500.)+Places.window(r.year,-1820.,-1610.,-1500.,-1359.)
	var tint:=Vector4(Ridge.REF.x,Ridge.REF.y,local,smoothstep(-3699.,-1649.,r.year))
	r.paint.set_shader_parameter("ridge_ink",tint if vegetation and local>0. else Vector4.ZERO)
	var occupation:=Places.activity(r.year)
	var stop:=Places.hunters(r.year)
	var farm:=Vector3(Places.cultivation(r.year),Places.herding(r.year),Places.fishery(r.year))
	var local_bank:=Places.wetland(r.year)
	var local_dune:=Places.window(r.year,-6649.,-6099.,-5659.,-5499.)
	r.paint.set_shader_parameter("dune_ink",Vector3(Places.DUNE.x,Places.DUNE.y,local_dune*(1.-smoothstep(1650.,4800.,size))))
	r.paint.set_shader_parameter("levee_ink",Vector3(Places.LEVEE.x,Places.LEVEE.y,local_bank) if vegetation else Vector3.ZERO)
	r.paint.set_shader_parameter("water_paint",alpha)
	var close:=1.-smoothstep(2200.,5300.,size)
	var lakes:=Places.window(r.year,-1130.,-840.,370.,510.)
	# At the two-lake scale the peat wash carries the vegetation. Fade
	# the thousands of individual tufts out before the fixed overview.
	focus*=1.-lakes*smoothstep(12100.,21500.,size)
	var detail_lake:=lakes*(1.-smoothstep(3600.,8200.,size))
	var landing:float=r.voyage.visit() if r.full_map and r.voyage.inspect else 0.
	var local_peat:=Places.window(r.year,680.,850.,1080.,1190.)*(1.-smoothstep(3100.,7600.,size))
	if r.full_map and r.peat_farms.inspect:
		local_peat=maxf(local_peat,r.peat_farms.detail(r.year,size))
	if r.full_map and r.coast.inspect:
		local_peat=maxf(local_peat,r.coast.detail(r.year,size))
	if r.full_map and r.voyage.inspect:
		local_peat=maxf(local_peat,landing+r.voyage.passage())
	r.paint.set_shader_parameter("lake_detail",maxf(detail_lake,local_peat))
	r.paint.set_shader_parameter("bank_detail",close if current.mode=="regional" else 0.)
	r.paint.set_shader_parameter("fen_ink",Vector2(late,current.get("clearance",0.)) if vegetation else Vector2.ZERO)
	r.paint.set_shader_parameter("woodland",Vector4(style.x,style.y,style.z,alpha) if vegetation else Vector4.ZERO)
	if focus<=0. or (not vegetation and (not wildlife or current.deer<=0.)):
		hide()
		_last=Vector2(INF,INF)
		return
	if not _ready_sites:_plant(r.spec.places)
	var pose:Transform3D=r.camera.transform
	if _last==Vector2(r.year,size) and _pose==pose:return
	var refresh:=_pose!=pose or _last.y!=size
	_pose=pose
	_last=Vector2(r.year,size)
	count.fill(0)
	var base:=alpha*focus
	# Project the site bases into the orthographic view. Margin includes crown
	# height, exaggerated relief, shadows and both oblique and vertical views.
	var right:=Vector2(pose.basis.x.x,pose.basis.x.z)
	var up:=Vector2(pose.basis.y.x,pose.basis.y.z)
	var center:=Vector2(r.framing.x,r.framing.z)
	var xlimit:=size*8./9.+580.
	var ylimit:=size*.5+840.
	if refresh:
		_visible_sites.clear()
		for s in sites:
			var rel:=s.p-center
			if absf(rel.dot(right))<=xlimit and absf(rel.dot(up))<=ylimit:_visible_sites.append(s)
	# Sparse silhouettes over the continuous peat wash at regional
	# scales. Stable ranks bring plants back gradually as the eye moves in.
	var overview:=Places.window(r.year,350.,600.,1120.,1300.)*smoothstep(5300.,15700.,size)
	var yard:=Bank.activity(r.year)
	for s in _visible_sites:
		var yard_fade:=1.
		if landing>0.:
			var delta:=(s.p-Vector2(-1800.,-105.))/Vector2(862.,619.)
			yard_fade=lerpf(1.,smoothstep(1.,1.24,delta.length()),landing)
			if yard_fade<=0.:continue
		if r.year>1040. and r.year<1325. and s.p.x>3500. and s.p.x<6700.:
			var reclaimed:float=r.peat_farms.cleared(s.p,r.year)
			# Scale down the large regional wetland symbols in the
			# foreground. Local sedges now show the height of the bank.
			if r.full_map and r.peat_farms.inspect:
				yard_fade*=1.-.86*r.peat_farms.detail(r.year,size)
			if r.full_map and r.coast.inspect:
				yard_fade*=1.-r.coast.detail(r.year,size)
			yard_fade*=1.-reclaimed
			if yard_fade<=0.:continue
		if s.deer and (not wildlife or current.deer<=0.):continue
		if not s.deer and not vegetation:continue
		if s.almere:
			if local_peat>0.:
				var clear:=yard*s.farm_opening
				_lake_fringe(r,s,yard_fade*base*local_peat*(1.-clear))
			continue
		if s.waterside:
			if detail_lake>0.:_lake_fringe(r,s,base*detail_lake)
			continue
		if s.ridge and detail<=0.:continue
		var opening:=1.-clampf(s.clearing.dot(farm),0.,1.)
		if local>0. and s.p.distance_squared_to(Ridge.REF)<6400000.:
			opening*=1.-Ridge.clearing(s.p,uses)
		if opening<=0.:continue
		if s.ridge:
			_bank_plants(r,s,base*opening*detail,carr,wet_belt)
			continue
		if s.reeds!=Places.Site.NONE:
			var fringe:=local_bank*s.local_bank if s.reeds==Places.Site.LEVEE else local_dune
			if fringe<=0.:continue
			var distance:float=r.sample_at(s.p.x,s.p.y)
			var strip:=smoothstep(66.,130.,distance)*(1.-smoothstep(260.,420.,distance))
			if s.reeds==Places.Site.DUNE:
				if distance<=66.:continue
				var bank:=_dune_edge(r,s)
				strip=smoothstep(66.,115.,distance)*smoothstep(0.,48.,bank)*(1.-smoothstep(110.,208.,bank))
			_draw_site(r,s,3,s.size*base*fringe*strip*opening)
			continue
		if current.mode=="peat":
			var detail_weight:=1.-smoothstep(.0,.11,overview-s.detail_rank)
			if detail_weight>0.:_wetland(r,s,yard_fade*base*detail_weight,style,yard)
			continue
		var shore:float=r._shore_at(s.k)
		if shore<=40.:continue
		var salt:=smoothstep(-2.,3.,_zone(r,s.k,1))
		# The coarse marsh class cannot resolve freshwater levee woods.
		# Local plant evidence changes only the illustration of vegetation.
		salt*=1.-s.local_bank*local_bank
		if salt>.99:continue
		var peat_code:=_zone(r,s.k,2)
		var peat:=smoothstep(-2.,4.,peat_code)
		var wet:=maxf(peat,1.-smoothstep(220.,1020.,shore))
		var h:=base*s.size*(1.-salt)*smoothstep(40.,118.,shore)
		if s.deer:
			_draw_site(r,s,4,h*current.deer*smoothstep(275.,600.,r.sample_at(s.p.x,s.p.y))*(1.-peat))
			continue
		h*=opening*(1.-s.opening.dot(occupation))
		if stop>0.:
			h*=1.-stop*(1.-smoothstep(432.,640.,s.p.distance_to(Places.HUNTERS)))
		var woodland:=lerpf(.90*style.x-.10*style.w,.50*style.y,wet)
		# Dense bog interiors stay open. Floodplains and wet woodland differ.
		var bog:=smoothstep(8.,40.,peat_code)
		woodland*=1.-.87*bog
		var canopy:=smoothstep(-.075,.075,s.density*woodland-s.ticket)
		if canopy<.001 and wet<.001:continue
		var d:float=r.sample_at(s.p.x,s.p.y)
		if d<=65.:continue
		var tree:=h*canopy*smoothstep(120.,375.,d)
		var wet_tree:=smoothstep(.25,.85,wet)
		var kind:=2 if s.angle>1.6 else 0
		_draw_site(r,s,kind,tree*(1.-wet_tree))
		_draw_site(r,s,1,tree*wet_tree*.88)
		var blade:=smoothstep(-.06,.09,style.z*(.5+.45*s.density)-s.ticket)
		_draw_site(r,s,3,.42*h*wet*blade*(1.-canopy)*(1.-bog)*smoothstep(65.,165.,d))
	for i in batches.size():batches[i].visible_instance_count=count[i]
	visible=count[15]>0

# Illustrative succession. First the alder carr, then a more open,
# wetter sedge belt and finally young trees on the higher ground again.
func _bank_plants(r,s:Site,base:float,carr:float,wet_belt:float)->void:
	var d:float=r.sample_at(s.p.x,s.p.y)
	if d<=65.:return
	var h:=base*s.size*smoothstep(65.,156.,d)
	var rim:=1.-smoothstep(220.,670.,d)
	var wood:=smoothstep(-.08,.08,.08+.41*carr+.09*(1.-wet_belt)-s.ticket)*smoothstep(250.,525.,d)
	var reed:=smoothstep(-.08,.08,.12+.53*rim+.25*wet_belt-s.density)
	_draw_site(r,s,1,h*wood)
	_draw_site(r,s,3,h*(1.-wood)*(.24+.27*rim)*reed)

# Taller trees on firmer margins, low sedges closer to the water.
# Preserve open peat in the interior. Plant colours follow the same clock.
func _lake_fringe(r,s:Site,base:float)->void:
	var d:float=r.sample_at(s.p.x,s.p.y)
	if d<=72. or d>=1570.:return
	var h:=s.size*base*smoothstep(72.,170.,d)*(1.-smoothstep(870.,1570.,d))
	var wood:=smoothstep(260.,550.,d)*smoothstep(-.08,.08,.28-s.ticket)
	var tuft:=smoothstep(-.09,.09,.82-.58*smoothstep(270.,825.,d)-s.density)
	_draw_site(r,s,1,h*wood)
	_draw_site(r,s,3,h*(1.-wood)*.54*tuft)

# Signed shores from 05B/05A and the medieval regional raster use the
# same metres but different strides. sample_at selects the active grid.
func _wetland(r,s:Site,base:float,style:Vector4,yard:float)->void:
	var t:float=r.year
	var p:=s.p
	var d:float=r.sample_at(p.x,p.y)
	if d<=65.:return
	var bridge:=smoothstep(Peat.START,-1099.,t)
	var native:=smoothstep(800.,900.,t)
	var salt:=0.
	var code:=0.
	if native<1.:
		if r.index<marsh.size()-1:
			code=_zone(r,s.k,2)
			salt=smoothstep(-2.,3.,_zone(r,s.k,1))
		else:
			code=marsh[9][3*s.k+2]-128.
			salt=smoothstep(-2.,3.,marsh[9][3*s.k+1]-128.)
	var peat:=smoothstep(-2.,4.,code)
	if native>0.:
		peat=lerpf(peat,smoothstep(.15,.80,r.sample_at(p.x,p.y,1)),native)
		salt*=1.-native
	var bank:=1.-smoothstep(260.,1000.,d)
	var rim:=smoothstep(65.,170.,d)
	if bridge<1.:
		# Match the 06C nearest-cell cue at 1500 BCE, then give way
		# to the sampled distance. Actual dry ground is checked above.
		var old:float=r.broad[4].samples[3*s.k]
		bank=lerpf(1.-smoothstep(220.,1020.,old),bank,bridge)
		rim=lerpf(smoothstep(40.,118.,old),rim,bridge)
	var wet:=maxf(peat,bank)
	var thicket:=smoothstep(8.,40.,code)
	var bog:=lerpf(thicket,peat*(1.-bank),bridge)
	var h:=base*s.size*(1.-salt)*rim
	var clearing:=maxf(Peat.opening(t,s.near),yard*s.farm_opening)
	h*=1.-clearing
	if h<=2.:return
	var wood:=lerpf(.90*style.x-.10*style.w,.5*style.y,wet)
	wood=lerpf(wood,wood+bank*.23*style.y,bridge)
	wood*=1.-.87*bog
	var canopy:=smoothstep(-.075,.075,s.density*wood-s.ticket)
	var tree:=h*canopy*smoothstep(120.,375.,d)
	var wet_tree:=smoothstep(.25,.85,wet)
	_draw_site(r,s,2 if s.angle>1.6 else 0,tree*(1.-wet_tree))
	_draw_site(r,s,1,tree*wet_tree*.88)
	var blade:=smoothstep(-.06,.09,style.z*(.5+.45*s.density)-s.ticket)
	# Sparse, low sedges on the peat interior, taller fringing reeds.
	var belt:=lerpf(1.-bog,maxf(bank,.24*peat),bridge)
	var tuft:=lerpf(.42,.64,bridge)*h*wet*blade*(1.-canopy)*belt*smoothstep(65.,165.,d)
	_draw_site(r,s,3,tuft)
