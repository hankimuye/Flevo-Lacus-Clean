extends Node3D
## A camera trip, not a reconstruction of a specific boat's track.
## Holds in 1975 and 2027 let seconds pass without inventing extra years.
const Track=preload("res://scripts/visserij_06R.gd")
const FISHING:=Vector3(-73800.,0.,-28000.)
const TIMES:=[
	[0.,1970.],[4.,1972.],[10.,1974.],[16.,1975.],[40.,1975.],
	[48.,1978.],[52.,1982.2],[54.,1982.85],[56.,1996.],[59.,1997.75],
	[61.,2001.6],[63.,2005.96],[68.,2027.],[110.,2027.]]
# Near the western margin, reduce span before centring on the fleet.
# At sea the moving centre below is added to the focus, not the coast.
const SHOTS:=[
	[0.,292.,304.,243.,9.],[3.,295.,205.,261.,7.],
	[5.,228.,1080.,158.,12.],[7.,-3670.,10052.,-1650.,2.],
	[9.6,-27400.,42700.,-14700.,0.],[11.,-42000.,34500.,-21000.,0.],
	[13.,-67500.,11150.,-27400.,0.],[14.5,-73315.,2510.,-28000.,0.],
	[16.8,-73804.,292.,-28000.,1.],[19.,-73821.,76.,-28000.,2.],
	[22.,-73802.,34.,-28000.,3.],[25.,-73802.,34.,-28000.,3.],
	[29.,-73823.,62.,-28000.,1.],[34.,-73825.,64.,-28000.,1.],
	[37.,-73827.,67.,-28000.,1.],[39.,-73820.,88.,-28000.,1.],
	[41.5,-73800.,730.,-28000.,0.],[44.,-70400.,8310.,-27200.,0.],
	[46.5,-41600.,35900.,-19300.,0.],[48.,-23100.,43900.,-10540.,0.],
	[50.,-1250.,7180.,-825.,8.],[52.4,363.,490.,260.,8.],
	[54.,361.,332.,277.,8.],[56.6,1080.,1750.,726.,10.],
	[59.,1900.,445.,1250.,8.],[62.,1870.,858.,1180.,6.],
	[64.,1770.,1320.,1020.,0.],[67.,1860.,702.,1210.,-20.],
	[69.,1891.,209.,1285.,-20.],[72.,1891.,185.,1284.,-20.],
	[74.5,1956.,75.,1317.,-21.],[76.,1970.,57.,1342.,-21.],[78.,1974.,62.,1371.,-21.],
	[81.,1999.,83.,1393.,-21.],[83.,2037.,70.,1398.,-21.],[84.,2059.,68.,1398.,-21.],[85.5,2091.,79.,1398.,-21.],
	[87.,2124.,169.,1396.,-23.],[90.,1160.,1520.,746.,-11.],
	[92.5,367.,562.,301.,5.],[95.,226.,219.,228.,4.],
	[98.,104.,79.,204.,5.],[99.,106.,77.,204.,5.],
	[101.,206.,162.,200.,5.],[103.,265.,124.,200.,5.],[105.5,265.,79.,252.,4.],[106.5,265.,81.,252.,4.],[110.,278.,500.,266.,8.]]
var lesson:=false
var seconds:=0.
var kotter:=preload("res://scripts/boomkor_06X.gd").new()
var waves:=MeshInstance3D.new()
var sea_material:=ShaderMaterial.new()

func install()->void:
	name="Visreis"
	hide()
	add_child(kotter)
	kotter.install()
	var plane:=PlaneMesh.new()
	plane.size=Vector2(1640.,1640.)
	waves.mesh=plane
	waves.name="Noordzeegolven"
	sea_material.shader=preload("res://scripts/noordzee_06X.gdshader")
	waves.material_override=sea_material
	waves.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	waves.position=FISHING+Vector3.UP*.045
	add_child(waves)

func reset()->void:
	lesson=false
	seconds=0.
	hide()

func displacement()->float:
	# A short illustrative tow. The viewer stays with the vessel.
	return (seconds-29.)*2.35*smoothstep(14.,17.,seconds)*(1.-smoothstep(41.,44.,seconds))

func framing()->Vector4:
	return Vector4(Track.interpolate(SHOTS,seconds,1)+displacement(),
		Track.interpolate(SHOTS,seconds,2,true),Track.interpolate(SHOTS,seconds,3),
		Track.interpolate(SHOTS,seconds,4))

func inclination()->float:
	var road:=smoothstep(72.,76.,seconds)*(1.-smoothstep(85.,88.,seconds))
	var marina:=smoothstep(95.,98.,seconds)*(1.-smoothstep(106.,109.,seconds))
	return 45.-16.*road-18.*marina-15.*smoothstep(19.,22.,seconds)*(1.-smoothstep(25.,29.,seconds))+10.*smoothstep(27.,32.,seconds)*(1.-smoothstep(35.,40.,seconds))

func refresh(b)->void:
	var at_sea:=lesson and seconds>12. and seconds<46.
	visible=at_sea and b.in_works and b.year>=1970. and b.year<1980. and b.mode=="urk" and not b.port_only
	if not visible:return
	kotter.position=FISHING+Vector3.RIGHT*displacement()
	kotter.move(seconds)
	sea_material.set_shader_parameter("elapsed",seconds)
	sea_material.set_shader_parameter("strength",1.-smoothstep(490.,1750.,b.current.y))

func captions(b)->void:
	b.tag_rects.clear()
	if b.current.y>6800.:
		b._tag("Urk",Vector3(98.,28.,14.),Vector2(0.,-15.),true,false,17)
		b._tag("IJsselmeer",Vector3(-18800.,0.,-13600.),Vector2.ZERO,false,false,18)
		b._tag("Den Helder",Vector3(-55400.,0.,-32700.),Vector2(0.,-19.),true,false,16)
		b._tag("Noordzee",Vector3(-67900.,0.,-20700.),Vector2.ZERO,false,false,19)
	elif seconds>=12. and seconds<46.:
		if b.current.y>=150.:b._tag("Noordzee",FISHING,Vector2(0.,-105.),false,false,18)
	elif b.camera.get_cull_mask_value(19):
		if b.current.y>=500.:b._tag("Urk",Vector3(156.,64.,-12.),Vector2(0.,-16.),false,false,18)
		if seconds>=58. and seconds<91.:
			b._tag("Westwal",Vector3(1890.,-8.,1170.),Vector2(0.,-20.),false,false,16)
		if b.current.y>320.:
			for mark in [["Westhaven",95.,200.],["Oosthaven",282.,186.],["Nieuwe Haven",264.,282.],["Werkhaven",510.,314.]]:
				b._tag(mark[0],Vector3(mark[1],0.,mark[2]),Vector2.ZERO,false,false,14)

func story()->Array:
	if seconds<6.:return ["URK","Van de haven naar zee","In de jaren zeventig varen Urker vissers met grote kotters naar de Noordzee. Daar vangen ze onder meer schol en tong."]
	if seconds<18.:return ["NOORDZEE","De visgronden","We kijken over Noord-Holland naar de Noordzee. Voor de kust vist een Urker kotter op platvis."]
	if seconds<27.:return ["1975","Twee netten tegelijk","Vanaf de mast steken twee lange gieken naar buiten. Aan de kabels sleept de kotter aan elke kant een net over de zeebodem."]
	if seconds<41.:return ["BOOMKOR","Kettingen schrikken platvis op","Een stalen buis voor elk net houdt de opening breed. Die buis heet de boom. Kettingen bewegen over de bodem en schrikken platvis op. De netten volgen vlak erachter."]
	if seconds<55.:return ["AAN WAL","Van de zeehaven naar Urk","Steeds vaker lossen de vissers hun vangst in een zeehaven. Koelwagens brengen de kisten naar de veiling op Urk."]
	if seconds<68.:return ["WESTWAL","De afslag verhuist","In 1997 verhuist de veiling van zeevis van de haven naar het bedrijventerrein aan de overkant van de Urkervaart. De veiling voor IJsselmeervis blijft bij de haven."]
	if seconds<80.:return ["WESTWAL","Vis de veiling in en uit","Koelwagens leveren de vis af aan de westkant. Binnen sorteren medewerkers de vis op soort en maat. Na de verkoop gaat de vis aan de oostkant weer de wagens in."]
	if seconds<91.:return ["DOMINEESWEG","Onderweg met de vangst","Vrachtwagens rijden af en aan. In de gekoelde laadruimte blijft de vis koud tijdens het vervoer naar de visbedrijven en hun klanten."]
	return ["HAVEN VAN URK","Een zomer in de haven","In de Westhaven en Oosthaven liggen veel zeiljachten en motorboten. Ook als de zeilen zijn opgeborgen, steken de hoge masten van de zeiljachten boven de kade uit."]
