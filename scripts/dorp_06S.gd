extends Node3D
## The same local grid, clock and quays as the fleet. See design/Dorp_06S.md.
const Chapel=preload("res://scripts/bethel_06S.gd")
const Light=preload("res://scripts/vuurtoren_06S.gd")
const Cruise=preload("res://scripts/visserij_06R.gd")
const People=preload("res://scripts/buurt_06S.gd")
const Marks=preload("res://scripts/kerkbaak_06P.gd")
const SiteMesh=preload("res://scripts/bakens_06O.gd")
const SITE:=Vector2(118.76,99.78)
const ANGLE:=-.284
const LIGHT:=Vector2(-101.2,121.7)
const TIMES:=[[0.,1818.],[2.,1819.],[9.,1819.98],[11.,1830.],[13.,1831.],
	[14.,1834.],[16.8,1834.9],[18.,1834.98],[21.,1836.],[23.,1836.43],[26.,1836.54],
	[29.,1836.65],[31.,1839.],[34.,1840.],[36.,1844.33],[39.,1844.99],
	[42.,1845.53],[44.,1845.89],[46.,1845.99],[49.,1850.],[51.,1851.58],
	[55.,1851.94],[57.,1852.],[60.,1856.40],[64.5,1856.82],[66.,1856.98],[69.,1866.],
	[71.,1867.],[75.,1867.99],[77.,1870.],[80.,1870.98],[81.,1876.],
	[82.,1878.9],[84.,1885.],[91.,1885.99],[93.,1886.],[96.,1899.],
	[100.,1900.99],[101.,1901.2],[106.,1901.84],[110.,1901.97]]
# Camera centre east, span, south and height. Only the optional chapter
# uses these positions. Bearing stays in the hands of the visitor.
const SHOTS:=[
	[0.,200.,365.,139.,7.],[3.,244.,223.,194.,4.],[9.,242.,205.,199.,4.],
	[13.,209.,220.,204.,4.],[18.,183.,242.,198.,4.],
	[20.,228.,236.,118.,17.],[22.,277.,90.,12.,31.],
	[24.,275.,20.,4.,34.],[27.8,274.,18.,4.,34.],
	[31.2,207.,198.,22.,22.],[33.,49.,290.,61.,21.],
	[35.,-86.,126.,122.,16.],[37.,-98.,52.,129.,16.],[41.,-98.,52.,129.,16.],
	[44.,-101.,29.,121.,17.],[46.,-101.,29.,121.,17.],
	[48.5,2.,233.,102.,18.],[51.,119.,39.,100.,18.],[56.,119.,39.,100.,18.],
	[60.,137.,215.,205.,5.],[64.,108.,183.,205.,5.],[67.,160.,241.,187.,8.],
	[71.,119.,50.,104.,20.],[80.,119.,50.,104.,20.],
	[84.,119.,49.,100.,22.],[91.,119.,49.,100.,22.],[92.,119.,49.,100.,22.],
	[95.,14.,215.,102.,21.],[96.,14.,215.,102.,21.],
	[100.,-101.,33.,120.,25.],[106.,-101.,33.,120.,25.],
	[107.,-101.,33.,120.,25.],[110.,12.,260.,90.,21.]]
var lesson:=false
var ground:=preload("res://scripts/paalwerk_06P.gd").new()
var kaap:MeshInstance3D
var old_light:MeshInstance3D
var tower:Array[MeshInstance3D]=[]
var crown:MeshInstance3D
var fog_bell:MeshInstance3D
var fog_horn:MeshInstance3D
var keepers:Array[MeshInstance3D]=[]
var hall:MeshInstance3D
var rear:MeshInstance3D
var bell:MeshInstance3D
var large:MeshInstance3D
var steeple:MeshInstance3D
var window:MeshInstance3D
var doorway:MeshInstance3D
var neighbours:Array[MeshInstance3D]=[]

static func clock(t:float)->float:
	for i in range(1,TIMES.size()):
		var a:Array=TIMES[i-1]
		var b:Array=TIMES[i]
		if t<=b[1]:return lerpf(a[0],b[0],clampf(inverse_lerp(a[1],b[1],t),0.,1.))
	return TIMES[-1][0]

func framing(t:float)->Vector4:
	var s:=clock(t)
	return Vector4(Cruise.interpolate(SHOTS,s,1),Cruise.interpolate(SHOTS,s,2,true),
		Cruise.interpolate(SHOTS,s,3),Cruise.interpolate(SHOTS,s,4))

func _add(form:ArrayMesh)->MeshInstance3D:
	var item:=MeshInstance3D.new()
	item.mesh=form
	item.hide()
	add_child(item)
	return item

func install()->void:
	name="HavenKerkEnLicht"
	hide()
	add_child(ground)
	old_light=_add(Marks.late())
	kaap=_add(Marks.kaap())
	for i in 4:tower.append(_add(Light.build(i,1 if i==3 else 0)))
	crown=_add(Light.build(3,2))
	fog_bell=_add(Light.fog_bell())
	fog_horn=_add(Light.fog_horn())
	for passage in [false,true]:keepers.append(_add(Light.keeper(passage)))
	hall=_add(Chapel.build(0,Chapel.HALL))
	rear=_add(Chapel.build(1,Chapel.REAR))
	bell=_add(Chapel.build(2,Chapel.TURRET))
	large=_add(Chapel.build(3,Chapel.HALL))
	steeple=_add(Chapel.build(4,Chapel.TURRET))
	window=_add(Chapel.build(5,Chapel.HALL))
	var stone:=SiteMesh.Mason.new()
	# Details on an existing cadastral gable, no new house footprint.
	var east:=Vector3.RIGHT
	stone.block(Vector3.ZERO,.12,.85,-1.1,2.75,Color("f3d8a9"))
	stone.panel(east*.135,east,.7,2.59,Color("332822"))
	stone.block(east*.36,.37,.93,-.6,.13,Color("958675"))
	for z:float in [-2.1,2.1]:
		var centre:=Vector3(0.,1.04,z)
		stone.block(centre,.1,.58,1.,2.71,Color("fae4b8"))
		stone.panel(centre+east*.13,east,.48,1.56,Color("2e4447"))
		stone.panel(centre+east*.16,east,.034,1.56,Color("efcd98"))
		stone.panel(centre+east*.16+Vector3.UP*.77,east,.49,.067,Color("efcd98"))
	doorway=_add(stone.mesh())
	var forms:=[People.build(0),People.build(1),People.build(2),People.build(3)]
	for i in [0,3,1,2,2,0,1,3,0,2,1,3]:neighbours.append(_add(forms[i]))

# The frame stands on the diagonal between two 16 m grid vertices.
# Include the school and barrack pads used by village_level in the shader.
func _mark_base(p:Vector2,t:float)->float:
	var school:=(p-Vector2(-17.,79.)).rotated(PI-.43).abs()-Vector2(43.,34.)
	var camp:=(p-Vector2(-66.,64.)).rotated(1.10).abs()-Vector2(49.,31.)
	var a:=smoothstep(1895.72,1896.,t)*(1.-smoothstep(0.,14.,maxf(school.x,school.y)))
	var c:=smoothstep(1914.99,1915.03,t)*(1.-smoothstep(0.,14.,maxf(camp.x,camp.y)))
	return lerpf(ground._height(p),23.5,maxf(a,c))

func _beacons(b,t:float,amount:float)->void:
	var a=b.amstel
	var p:Vector2=a.LIGHT
	kaap.hide()
	if t>1832. and t<1923.8:
		var base:=lerpf(_mark_base(Vector2(-48.,96.),t),_mark_base(Vector2(-64.,112.),t),5./16.)
		a._move(kaap,Vector2(-53.,101.),base,47.*amount*(1.-smoothstep(1923.,1923.8,t)))
	# The square and round structures overlap in time, on separate sites.
	var old:=lerpf(102.,56.,smoothstep(1832.,1837.,t))*(1.-smoothstep(1845.17,1845.47,t))
	a._move(old_light,p,ground.height_at(p),old*amount if t>1832. else 0.)
	# Bring the house, light and bell to one level without moving the shore.
	var y:=ground.height_at(LIGHT)+.10
	_footing(b,Vector2(smoothstep(1836.8,1837.3,t)*amount,y-.10))
	# First signal 13 October 1906. The horn went on trial in
	# November 1917, while the bell was retained as a fall-back.
	a._move(fog_bell,LIGHT,y,amount if 1906.78<=t and t<1918.39 else 0.)
	a._move(fog_horn,LIGHT,y,amount if 1917.89<=t and t<1952. else 0.)
	var house:=smoothstep(1837.,1837.9,t)*amount
	for i in 2:a._move(keepers[i],LIGHT,y,house if i==int(t>=1845.5) else 0.)
	var stage:=0 if t<1845.87 else (1 if t<1876. else (2 if t<1901.2 else 3))
	for i in 4:tower[i].hide()
	crown.hide()
	if t<1844.38:return
	var shaft:=tower[stage]
	a._move(shaft,LIGHT,y,amount)
	if stage==0:
		shaft.scale.y=amount*maxf(.002,smoothstep(1844.38,1845.33,t))
	elif stage==3:
		# Raise the lantern as one piece. Do not stretch the optic.
		var height:=lerpf(Light.LOW,Light.HIGH,smoothstep(1901.2,1901.82,t))
		shaft.scale.y=amount*height/Light.HIGH
		a._move(crown,LIGHT,y+(height-Light.HIGH)*amount,amount)

func _raise(item:MeshInstance3D,progress:float,amount:float,foot:=0.)->void:
	item.visible=progress>.002
	if not item.visible:return
	item.position=Vector3(SITE.x,12.01+foot*(1.-progress)*amount,SITE.y)
	item.rotation.y=ANGLE
	item.scale=Vector3(1.,progress,1.)*amount

func _church(t:float,amount:float)->void:
	_raise(hall,smoothstep(1851.67,1851.88,t)*(1.-smoothstep(1885.,1885.26,t)),amount)
	_raise(rear,smoothstep(1867.,1867.89,t),amount)
	_raise(bell,smoothstep(1870.,1870.86,t) if t<1910. else 0.,amount,13.8)
	_raise(large,smoothstep(1885.31,1885.93,t) if t<1951. else 0.,amount)
	_raise(steeple,smoothstep(1910.,1910.86,t),amount,13.8)
	_raise(window,1. if t>=1951. else 0.,amount)

func _gathering(b,t:float,amount:float)->void:
	# A small group on the village street stands for people coming to
	# hear the sermon. Their number is independent of the signatures.
	var at_home:=t<1840.
	var u:=t-1836. if at_home else (t-1851. if t<1885. else t-1885.)
	var present:=smoothstep(.39,.48,u)*(1.-smoothstep(.64,.73,u)) if at_home else smoothstep(.85,.94,u)*(1.-smoothstep(.99,1.2,u))
	var street:=smoothstep(1835.,1836.,t)*(1.-smoothstep(1837.,1839.,t))
	b.amstel._move(doorway,Vector2(268.79,4.3),ground.height_at(Vector2(262.96,1.9)),amount if street>.01 else 0.,-.121)
	var yard_positions:=[Vector2(270.2,4.3),Vector2(271.6,3.7),Vector2(271.3,5.2),
		Vector2(273.1,5.7),Vector2(272.5,2.6),Vector2(273.7,4.2),Vector2(274.7,6.3),Vector2(275.3,5.2),
		Vector2(275.,3.),Vector2(276.6,6.2),Vector2(277.1,7.4),Vector2(277.7,5.)]
	for i in neighbours.size():
		var n:=neighbours[i]
		n.hide()
		if present<.005:continue
		var row:=float(i/4)
		var col:=float(i%4)-1.5
		var q:=smoothstep(.4+.009*i,.54+.009*i,u) if at_home else smoothstep(.85+.006*i,.96+.006*i,u)
		var p:Vector2=yard_positions[i]+(1.-q)*Vector2(6.1,2.2)
		var y:=ground.height_at(p)
		if not at_home:
			p=SITE+Vector2(col*2.1+sin(i)*.28,(-9. if t<1885. else -20.4)-row*1.4-(1.-q)*3.).rotated(-ANGLE)
			y=12.015
		b.amstel._move(n,p,y,(2.12+.21*cos(i*2.3))*amount*present,(PI if at_home else ANGLE-PI*.5)+.32*sin(i))

func _footing(b,site:Vector2)->void:
	b.surface.set_shader_parameter("keeper_site",site)
	b.precinct.town.material_override.set_shader_parameter("keeper_site",site)

func _materials(b,enabled:bool,pad:float)->void:
	var mat:ShaderMaterial=b.precinct.town.material_override
	mat.set_shader_parameter("landmarks",enabled)
	mat.set_shader_parameter("church_site",pad)
	b.surface.set_shader_parameter("church_site",pad)
	if not enabled:
		_footing(b,Vector2.ZERO)
		b.surface.set_shader_parameter("village_works",Vector4.ZERO)
		b.surface.set_shader_parameter("hall_parts",Vector3.ZERO)

func clear(b)->void:
	lesson=false
	hide()
	_materials(b,false,0.)

func refresh(b)->void:
	var t:float=b.year
	var amount:float=b.precinct.town_size
	visible=b.in_works and t>=1818. and b.mode in ["urk","follow"] and b.precinct.active and amount>.001
	_materials(b,visible and t>1832.,smoothstep(1850.,1851.54,t)*amount if visible else 0.)
	if not visible:return
	if ground.grid.is_empty():ground.grid=FileAccess.get_file_as_bytes(b.HYDRO).to_float32_array()
	ground.blend=smoothstep(1850.,1924.,t)
	_beacons(b,t,amount)
	_church(t,amount)
	_gathering(b,t,amount)
	var meeting:=smoothstep(1835.,1836.,t)*(1.-smoothstep(1837.,1839.,t))
	var high:=smoothstep(1901.2,1901.82,t)
	var shaft:=smoothstep(1844.38,1845.33,t)
	b.surface.set_shader_parameter("village_works",Vector4(meeting,smoothstep(1837.,1837.9,t),shaft,shaft*(11.+5.25*high))*amount)
	b.surface.set_shader_parameter("hall_parts",Vector3(hall.scale.y if hall.visible else 0.,
		rear.scale.y if rear.visible else 0.,large.scale.y if large.visible else (amount if window.visible else 0.)))

func captions(b)->void:
	b.tag_rects.clear()
	if b.surface.get_shader_parameter("hide_habitation"):return
	var t:float=b.year
	var s:=clock(t)
	if s<19. or (s>59. and s<68.):
		if t>=1819.9:b._tag("Oosthaven" if t>=1856.82 else "Haven",Vector3(251.,2.,201.),Vector2.ZERO,false,false,16)
		if t>=1856.82:b._tag("Westhaven",Vector3(98.,2.,196.),Vector2.ZERO,false,false,16)
	elif t>=1851.89 and b.current.y>140.:
		b._tag("Vuurtoren",tower[3 if t>=1901.2 else (2 if t>=1876. else 1)].position+Vector3.UP*19.,Vector2(0.,-15.),false,false,16)
		b._tag("Gereformeerde kerk" if t>=1892. else "Kerk van de afgescheidenen",Vector3(SITE.x,32.,SITE.y),Vector2(0.,-17.),false,false,16)

func story(t:float)->Array:
	if t<1819.:return ["URK","Waar liggen de schuiten?","De vissers leggen hun schuiten voor anker op de rede. Storm en drijvend ijs kunnen de touwen breken. De vissers willen een veilige haven."]
	if t<1830.:return ["URK","Twee ingangen","In 1819 krijgt Urk een haven voor zo’n vijftig schuiten. De buitenste dam ligt los van de wal. Aan beide kanten kunnen schippers naar binnen."]
	if t<1834.:return ["URK","De haven slibt dicht","In 1826 kunnen 24 schuiten de haven niet in. Het ijs snijdt hun touwen door. In 1830 maken de bouwers de haven langer en dieper."]
	if t<1836.:return ["URK","Ook voor andere schippers","In 1834 komt er meer ruimte in de haven. In datzelfde jaar verlaten dominee Hendrik de Cock en zijn gemeente in Ulrum de Hervormde Kerk. De Afscheiding begint."]
	if t<1837.:return ["URK","13 juli 1836 · De Afscheiding","De Cock preekt in een woonhuis. Er komen veel mensen luisteren. 31 Urkers tekenen de akte van afscheiding. De hervormden blijven naar het Kerkje aan de Zee gaan. Beide groepen zijn protestants."]
	if t<1840.:return ["URK","Een eigen plek","In 1837 wordt het westelijke havenhoofd langer en krijgt de vuurbaak een draailicht. In 1839 kopen de afgescheidenen een vroegere herberg om er kerkdiensten te houden."]
	if t<1844.38:return ["URK","Bliksem op de vuurbaak","In 1840 slaat de bliksem in de vierkante vuurbaak. De toren wordt gerepareerd. Toch komt er een nieuwe toren naast de woning van de lichtwachter."]
	if t<1845.87:return ["URK","Van vierkant naar rond","Op 18 mei 1844 leggen de bouwers de eerste steen van de ronde vuurtoren. Ze verplaatsen de lantaarn en het lichttoestel van de oude vuurbaak naar de nieuwe toren."]
	if t<1851.:return ["URK","Het licht op de nieuwe toren","Op 15 november 1845 brandt het licht voor het eerst op de ronde toren. Wie op de Zuiderzee vaart, kan zo in het donker Urk herkennen."]
	if t<1856.:return ["URK","De eerste kerkzaal","De vroegere herberg is te klein. Op 2 september 1851 leggen de bouwers de eerste steen van een kerk. In november komt de gemeente er al samen. Hier staat nu de Bethelkerk."]
	if t<1867.:return ["URK","Twee havenkommen","De vloot groeit. In 1856 komt er ten westen van de oude haven een tweede kom bij. Zo ontstaan de Westhaven en de Oosthaven."]
	if t<1870.:return ["URK","Aan de achterkant","In 1867 bouwen de afgescheidenen een stuk aan de achterkant van hun kerk. Houd dat deel in het oog. Het blijft staan als de kerkzaal later verdwijnt."]
	if t<1876.:return ["URK","Een scheepsbel op het dak","In 1870 komt er een klein torentje op de kerk. Er hangt een scheepsbel in."]
	if t<1885.:return ["URK","Onderhoud op het eiland","In 1876 krijgt de vuurtoren nieuwe lenzen. In 1877 wordt de Westhaven uitgediept en in 1878 de Oosthaven."]
	if t<1899.:return ["URK","Een grotere kerkzaal","In 1885 breken de bouwers de zaal uit 1851 af. De uitbouw en het torentje blijven staan. De nieuwe zaal krijgt drie deuren en een hoog dak. Dat dak zit sommige schippers in de weg."]
	if t<1901.:return ["ZUIDERZEE","Waar is het licht?","Wie ten noordoosten van Urk vaart, kan het licht achter het nieuwe kerkdak zien verdwijnen. In 1899 komt er een plan om de vuurtoren te verhogen."]
	return ["URK","Weer zichtbaar op zee","In 1901 wordt de vuurtoren ruim vijf meter hoger. Het licht komt boven het kerkdak uit. In oktober kan het tijdelijke hulplicht weg."]
