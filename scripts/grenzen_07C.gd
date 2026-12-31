extends RefCounted
## Boundary changes of GM0184. Bars show transferred land (CBS),
## while the outline also includes water. See docs/poc-07c/water.md.
const OVERDRACHT:={1950:101,1963:371,1978:37,1992:103,2001:483,2019:164}
const INKT:=Color("112f3df2")
const WIT:=Color("fffbed")
const GOUD:=Color("ffdb88")
const ZEE:=Color("8dd9c7")

# Only trace portions that can be read from a published map. Drawing
# metres relative to the project origin. See docs/poc-07c/water.md.
# Het Oversticht (1989), kaart 1, dotted segment north of the old island.
const NOORD_1950:=[Vector2(-185,-845),Vector2(790,-845)]
# Provinciaal Blad 2018 nr. 9250, p. 4. Common inland reach, followed
# by the two stretches replaced on 1 January 2019. No lake boundaries.
const LAND:=[Vector2(940,-2110),Vector2(1050,-1960),Vector2(1210,-2060),
	Vector2(2180,-2200),Vector2(3340,-2190),Vector2(3270,-1800),
	Vector2(3200,-1690),Vector2(4140,-390),Vector2(3300,210),
	Vector2(3790,900),Vector2(3740,1000),Vector2(3740,1400),Vector2(2860,1420)]
const BOS_OUD:=[Vector2(40,-1490),Vector2(220,-1490),LAND[0]]
const BOS_NIEUW:=[BOS_OUD[0],Vector2(50,-2260),Vector2(700,-2260),
	Vector2(700,-2170),Vector2(870,-2180),LAND[0]]
const ZUID_OUD:=[LAND[-1],Vector2(1920,1420),Vector2(1740,1380),
	Vector2(1540,1230),Vector2(1400,1470)]
const ZUID_NIEUW:=[LAND[-1],Vector2(2860,1670),Vector2(3200,2200),
	Vector2(2290,2810),ZUID_OUD[-1]]
var actief:=false
var jaar:=0
var seconden:=2.

func _points(b,route:Array)->PackedVector2Array:
	var pts:=PackedVector2Array()
	for v:Vector2 in route:
		pts.append(b.project(Vector3(v.x,6.,v.y)))
	return pts

func _line(b,route:Array,tint:Color)->void:
	var pts:=_points(b,route)
	b.names.draw_polyline(pts,INKT,5.,true)
	b.names.draw_polyline(pts,tint,2.4,true)

func _change(b,old:Array,later:Array,u:float)->void:
	if jaar==2001:
		_line(b,old,GOUD)
		return
	var area:=_points(b,later)
	for i in range(old.size()-2,0,-1):
		area.append(b.project(Vector3(old[i].x,6.,old[i].y)))
	b.names.draw_colored_polygon(area,Color(GOUD,.44*u))
	var path:=_points(b,old)
	for i in range(1,path.size()):
		b.names.draw_dashed_line(path[i-1],path[i],INKT,4.,6.,true,true)
		b.names.draw_dashed_line(path[i-1],path[i],WIT,1.8,6.,true,true)
	_line(b,later,GOUD)

func draw(b)->void:
	if not actief or not OVERDRACHT.has(jaar):return
	b.tag_rects.clear()
	var u:=smoothstep(0.,1.6,seconden)
	var key:=""
	if jaar==1950:
		_line(b,NOORD_1950,GOUD)
		key="Deel noordgrens · schets"
	if jaar in [2001,2019]:
		_line(b,LAND,GOUD)
		_change(b,BOS_OUD,BOS_NIEUW,u)
		_change(b,ZUID_OUD,ZUID_NIEUW,u)
		key="Gemeentegrens · schets"
	var i:=OVERDRACHT.keys().find(jaar)
	var h:=61.+24.*i+(24. if key!="" else 0.)+(22. if jaar==2019 else 0.)
	var w:=clampf(b.size.x*.265,230.,286.)
	var box:=Rect2(14.,62.,w,h)
	b.tag_rects.append(box)
	var pen:=box.position+Vector2(12.,23.)
	var n:Control=b.names
	var font:=ThemeDB.fallback_font
	n.draw_rect(box,INKT)
	n.draw_string(font,pen,"Extra land voor Urk · CBS",HORIZONTAL_ALIGNMENT_LEFT,-1,16,WIT)
	for y:int in OVERDRACHT:
		if y>jaar:break
		pen.y+=24.
		var amount:int=OVERDRACHT[y]
		var col:=GOUD if jaar==y else ZEE
		var length:float=(w-144.)*amount/483.
		if jaar==y:length*=u
		n.draw_string(font,pen,str(y),HORIZONTAL_ALIGNMENT_LEFT,-1,15,col)
		n.draw_rect(Rect2(pen+Vector2(48.,-10.),Vector2(length,8.)),col)
		n.draw_string(font,pen+Vector2(w-107.,0.),"+%d ha"%amount,HORIZONTAL_ALIGNMENT_RIGHT,82,15,col)
	if key!="":n.draw_string(font,pen+Vector2(0.,24.),key,HORIZONTAL_ALIGNMENT_LEFT,-1,14,GOUD)
	if jaar==2019:
		n.draw_dashed_line(pen+Vector2(0.,41.),pen+Vector2(23.,41.),WIT,2.,4.)
		n.draw_string(font,pen+Vector2(30.,46.),"oud",HORIZONTAL_ALIGNMENT_LEFT,-1,14,WIT)
		n.draw_line(pen+Vector2(88.,41.),pen+Vector2(112.,41.),GOUD,2.)
		n.draw_string(font,pen+Vector2(119.,46.),"nieuw",HORIZONTAL_ALIGNMENT_LEFT,-1,14,GOUD)
	b._tag("Urk",Vector3(175.,33.,-60.),Vector2(5.,-20.),true,false,17)
	b._tag("Noordoostpolder",Vector3(4610.,8.,480.),Vector2.ZERO,false,false,16)
	if jaar==2019:
		b._tag("Urkerveld",Vector3(345.,6.,-2050.),Vector2(69.,-15.),true,true,15)
		b._tag("Haven en bedrijven",Vector3(2350.,6.,2170.),Vector2(108.,8.),true,true,15)
