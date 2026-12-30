extends Node3D
## Shared objects in the local landscape. Only framing, date pacing and
## text belong to this particular chapter. See design/Leven_06Y.md.
const Flight=preload("res://scripts/visserij_06R.gd")
const SINK:=1945.+104./365.
const OPEN:=1950.+68./365.
const TIMES:=[[0.,1786.9],[4.5,1818.],[8.,1845.9],[9.8,1861.],[11.6,1875.46],[12.5,1875.55],
	[13.4,1875.77],[15.2,1890.245],[19.6,1890.78],[22.3,1891.],[25.9,1901.96],[29.5,1904.96],
	[32.1,1905.45],[36.6,1911.75],[38.4,1912.],[42.8,1915.7],[45.5,1916.],[48.2,1922.9],
	[50.,1923.85],[52.7,1924.70],[55.3,1924.85],[58.,1938.6],[60.7,1939.35],[65.2,1939.93],
	[67.8,1942.9],[70.5,SINK-1./365.],[72.3,SINK],[74.1,SINK+.90/365.],[75.9,SINK+1./365.],
	[77.6,1946.],[81.2,1948.6],[83.,1948.70],[88.,1948.745],[90.,1948.765],[94.,1948.79],[96.,1948.89],[98.,1949.],[101.,OPEN-1./365.],
	[103.,OPEN],[107.,OPEN+.9/365.],[110.,1950.3]]
# Seconds, centre X, camera span, centre Z, height above the water plane.
const SHOTS:=[[0.,-8.,239.,106.,20.],[3.6,-73.,107.,109.,24.],[8.,-76.,94.,108.,22.],
	[8.9,-76.,94.,108.,22.],[10.7,28.,269.,195.,6.],[12.5,98.,89.,251.,4.],
	[14.3,16.,308.,312.,3.],[15.2,-90.,187.,390.,3.],[19.6,98.,80.,251.,4.],[20.5,98.,80.,251.,4.],
	[24.1,100.,335.,226.,4.],[26.8,159.,164.,168.,6.],[30.3,141.,54.,169.,9.],[33.,141.,44.,169.,9.],
	[36.6,137.,38.,169.,9.],[38.4,137.,38.,169.,9.],[40.6,50.,222.,110.,13.],
	[42.8,-49.,20.,54.,25.],[44.6,-49.,20.,54.,25.],[47.3,-72.,93.,106.,28.],
	[50.,-72.,93.,106.,28.],[51.3,4.,309.,234.,8.],[52.7,39.,92.,293.,4.],[55.3,39.,92.,293.,4.],
	[58.,275.,561.,201.,9.],[60.7,514.,140.,240.,5.],[62.5,514.,38.,240.,4.],
	[65.2,514.,38.,240.,4.],[67.8,565.,306.,370.,4.],[70.5,617.,64.,492.,2.],
	[72.3,617.,46.,492.,2.],[75.9,617.,42.,492.,2.],[78.4,306.,737.,351.,5.],
	[81.2,39.,92.,293.,4.],[83.,39.,92.,293.,4.],
	[85.35,702.,1145.,367.,4.],[87.85,1371.,55.,471.7,1.8],[89.,1383.,38.,471.7,1.8],
	[90.15,1394.,55.,471.7,1.8],[92.5,827.,1010.,362.,4.],[94.8,194.,246.,171.,7.],
	[96.,199.,149.,163.,9.],[98.,199.,149.,163.,9.],
	[101.,174.,34.,118.,14.],[103.,174.,22.,118.,14.],[107.,174.,22.,118.,14.],[110.,178.,245.,139.,12.]]
var lesson:=false
var veer:=preload("res://scripts/veer_06Y.gd").new()
var zouterij:=preload("res://scripts/zouterij_06Y.gd").new()
var water:=preload("res://scripts/drinkwater_06Y.gd").new()
var road:=preload("res://scripts/bus_06Y.gd").new()
var sluis:=preload("res://scripts/sluis_06Y.gd").new()

func install(b)->void:
	name="LevenMetHetWater"
	for part in [veer,zouterij,sluis,road]:
		add_child(part)
		part.install(b)
	add_child(water)
	water.install()
	hide()

func clear()->void:
	lesson=false
	for part in get_children():part.clear()
	hide()

func refresh(b)->void:
	visible=b.in_works and b.mode in ["urk","follow"] and b.year>=1875. and b.year<1960.
	if not visible:
		for part in get_children():
			if part.visible:part.clear()
		return
	veer.refresh(b)
	zouterij.refresh(b)
	water.refresh(b)
	sluis.refresh(b)
	road.refresh(b)

static func clock(t:float)->float:
	for i in range(1,TIMES.size()):
		var a:Array=TIMES[i-1]
		var b:Array=TIMES[i]
		if t<=b[1]:return lerpf(a[0],b[0],clampf(inverse_lerp(a[1],b[1],t),0.,1.))
	return 110.

static func framing(t:float)->Vector4:
	var s:=clock(t)
	return Vector4(Flight.interpolate(SHOTS,s,1),Flight.interpolate(SHOTS,s,2,true),
		Flight.interpolate(SHOTS,s,3),Flight.interpolate(SHOTS,s,4))

static func calendar(t:float)->String:
	if t>=SINK and t<SINK+1./365.:return "15 april 1945"
	if t>=OPEN and t<OPEN+1./365.:return "10 maart 1950"
	return str(floori(t))

func story(t:float)->Array:
	if t<1809.:return ["URK","Een toren wijst de weg","Schippers herkennen Urk aan de kerktoren. Bij de herbouw van de kerk komt er een houten baken bij de vuurbaak. Kun je die kaap vinden?"]
	if t<1875.:return ["URK","Twee bakens naast elkaar","De kaap blijft staan, ook als in 1845 de ronde vuurtoren er komt. Welk baken heb je overdag nodig en welk in het donker?"]
	if t<1905.:return veer.story(t)
	if t<1915.:return zouterij.story(t)
	if t<1919.:return ["URK","Veertig meter diep","De meeste Urkers vangen regenwater op. Bij de barak van de geïnterneerde officieren boren arbeiders in 1915 een put. Op veertig meter diepte vinden ze schoon water."]
	if t<1924.:return ["URK","De kaap verdwijnt","Het houten baken was tijdelijk bedoeld. Pas in 1923 halen de Urkers het weg. De gemeente heeft intussen de waterput van het kamp overgenomen."]
	if t<1924.+242./366.:return veer.story(t)
	if t<1939.:return ["URK","Een kraan in huis","Op 30 augustus 1924 opent Urk zijn eigen waterleiding. Er zijn 55 aansluitingen. Hoe komen de andere gezinnen aan drinkwater als het lang droog blijft?"]
	if t<1944.:return ["URK","De putten vallen droog","Voor de bouw van de sluis pompen arbeiders de bouwput leeg. Ook het grondwater op Urk zakt. In 1939 valt de watervoorziening uit. Schepen en tankwagens brengen drinkwater."]
	if t<SINK:return ["URKERSLUIS","Een smalle doorgang","De sluis verbindt de Urkervaart met het IJsselmeer. Wat betekent het voor de scheepvaart als deze doorgang dichtgaat?"]
	if t<1946.:return ["URKERSLUIS","De doorgang versperd","Op 15 april 1945 laten Duitse militairen twee schepen zinken om de sluis te blokkeren. De volgende ochtend verlaten de laatste Duitse militairen Urk."]
	if t>=1948.70 and t<1948.79:return ["URKERWEG","Naar Kampen over de weg","De bus rijdt langs de Urkervaart naar Emmeloord. Vandaar kun je verder naar Kampen. Waarom is de boot voor een reis naar Enkhuizen nog steeds handig?"]
	if t<zouterij.OPEN_EAST:return veer.story(t)
	if t<1950.:return zouterij.story(t)
	return ["URK","Water uit Overijssel","Een pomp stuwt het water omhoog naar de Bult. Op 10 maart 1950 draait de burgemeester een brandkraan open. In een jaar tijd zijn ruim 900 aansluitingen gemaakt."]

func captions(b)->void:
	b.tag_rects.clear()
	if not b.camera.get_cull_mask_value(19) or b.surface.get_shader_parameter("hide_habitation"):return
	var t:float=b.year
	var mark:MeshInstance3D=b.amstel.mark if t<=1832. else b.dorp.kaap
	if mark.is_visible_in_tree() and (t<1875. or (t>=1919. and t<1924.)):
		b._tag("Kaap",mark.position+Vector3.UP*11.75,Vector2(0,-16),false,false,15)
	elif t>=1948.70 and t<1948.79 and road.is_visible_in_tree():
		b._tag("Urkerweg",road.bus.position+Vector3.UP*5.,Vector2(0,-18),false,false,15)
	elif veer.is_visible_in_tree() and veer.boat.visible and (t<1905. or (t>=1924. and t<1939.) or (t>=1946. and t<zouterij.OPEN_EAST)):
		b._tag(veer.service,veer.boat.position+Vector3.UP*11.,Vector2(0,-15),false,false,15)
	elif t>=1905. and t<1915.:
		b._tag("Westhaven",Vector3(137.,1.,187.),Vector2.ZERO,false,false,15)
	elif t>=1944. and t<1946.:
		b._tag("Urkersluis",Vector3(642.,5.,500.),Vector2.ZERO,false,false,15)
	elif t>=zouterij.OPEN_EAST and t<1950.:
		b._tag("Oosthaven",Vector3(245.,2.,198.),Vector2.ZERO,false,false,15)
