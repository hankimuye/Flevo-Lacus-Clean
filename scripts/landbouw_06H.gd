extends "res://scripts/kaartsymbool_06H.gd"
## Swifterbant S3/S4 in their regional setting. All positions are relative
## to the existing levee. Display intervals and sources in Landbouw_06H.md.
const Places=preload("res://scripts/plek_06G.gd")
const Plot=preload("res://scripts/akker_06H.gd")
const Stock=preload("res://scripts/vee_06H.gd")
const Fishing=preload("res://scripts/visserij_06H.gd")
const Gear=preload("res://scripts/gerei_06G.gd")
const People=preload("res://scripts/mensen_06G.gd")
var fields:Array[Piece]=[]
var herd:Array[Piece]=[]
var fishing:Array[Piece]=[]
var boat:Piece

func _add(group:Array[Piece],mesh:ArrayMesh,offset:Vector2,turn:float,unit:float)->Piece:
	var piece:=_make_piece(mesh,Places.LEVEE+offset,turn,unit)
	group.append(piece)
	return piece

func configure()->void:
	name="Swifterbant"
	hide()
	_add(fields,Plot.build(false),Vector2(-712.,-32.),-.30,88.)
	_add(fields,Plot.build(true),Vector2(-689.,222.),-.11,78.)
	_add(fields,People.build(1),Vector2(-434.,153.),2.84,89.)
	_add(herd,Stock.build(0),Vector2(560.,44.),-.58,114.)
	_add(herd,Stock.build(1),Vector2(710.,128.),2.62,108.)
	_add(herd,Stock.build(2),Vector2(417.,273.),.28,108.)
	_add(fishing,Fishing.build(1),Vector2(326.,-280.),.37,110.)
	_add(fishing,People.build(1),Vector2(411.,-246.),2.65,89.)
	_add(fishing,_gathering(),Vector2(-184.,289.),-.27,96.)
	boat=_add(fishing,Fishing.build(0),Vector2(-47.,-904.),.07,93.)
	# Check the entire hull at intermediate cross sections too.
	for i in range(-3,4):
		var mid:=boat.site.p+Vector2.from_angle(-.07)*float(i)*36.
		for side in [-30.,0.,30.]:boat.samples.append(mid+Vector2.from_angle(PI*.5-.07)*side)

# A basket of gathered fruit beside a hunting bow.
# The bow and container are illustrative, not traced artefacts.
func _gathering()->ArrayMesh:
	var art:=Gear.Objects.new()
	var straw:=Color("da993b")
	var shade:=Color("8f4e26")
	var p:=Vector3(.32,0.,-.12)
	art.profile(p,[Vector2(.20,0.),Vector2(.24,.08),Vector2(.25,.11),
		Vector2(.28,.22),Vector2(.29,.26),Vector2(.26,.26),Vector2(.25,.22)],
		[shade,straw,shade,straw,straw,shade],.02)
	for i in 15:
		var centre:=p+Vector3(.16*cos(i*2.4),.28,.16*sin(i*2.4))*sqrt((i+1.)/15.)
		centre.y=.26+.055*(1.-i/15.)
		var fruit:=Color(["ba4523","d89f37","8d932f"][i%3])
		art.profile(centre,[Vector2(.048,-.054),Vector2(.071,0.),Vector2(.042,.051)],[fruit,fruit],.04)
	art.tube([Vector4(-.69,.035,.16,.012),Vector4(-.46,.035,-.03,.024),
		Vector4(-.17,.035,-.12,.031),Vector4(.10,.035,-.03,.024),Vector4(.33,.035,.16,.012)],shade,5)
	art.tube([Vector4(-.69,.035,.16,.009),Vector4(.33,.035,.16,.009)],Color("e7c68e"),4)
	return art.mesh()

func clear_map()->void:
	hide()

func _show_piece(r,item:Piece,amount:float)->bool:
	var water:=item==boat
	if amount>0.:
		var margin:=_clearance(r,item,water)
		amount*=smoothstep(8.,32.,margin) if water else smoothstep(95.,230.,margin)
	var on:=amount>.005
	item.renderer.visible=on
	item.shadow.visible=on
	if on:_place(r,item,amount,.9 if water else 0.)
	return on

func sync(r)->void:
	var t:float=r.year
	if t<= -4329. or t>= -3979. or r.stage>=0. or r.index<0 or r.ecology.current.get("mode","")!="regional":
		clear_map()
		return
	var focus:=1.-smoothstep(12800.,22000.,r.camera.size)
	var crop:=focus*Places.cultivation(t)
	var stock:=focus*Places.herding(t) if r.ecology.wildlife else 0.
	var fish:=focus*Places.fishery(t)
	var any:=false
	for piece in fishing:
		if _show_piece(r,piece,fish):any=true
	for i in fields.size():
		var growth:=crop*smoothstep(-4199.,-4179.,t) if i==1 else crop
		if _show_piece(r,fields[i],growth):any=true
	for i in herd.size():
		var weight:=stock*smoothstep(-4179.,-4159.,t) if i==2 else stock
		if _show_piece(r,herd[i],weight):any=true
	visible=any
