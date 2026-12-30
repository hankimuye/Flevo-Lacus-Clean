extends Node3D
## Only the voyage and camera timing are special to this lesson. The town,
## coast, fire, people and water are projected on the regular works map.
const Sculpt=preload("res://scripts/tonnen_06Q.gd")
const Visitors=preload("res://scripts/bestuur_06P.gd")
const Ship=preload("res://scripts/retourschip_06Q.gd")
const Skiff=preload("res://scripts/schuit_06O.gd")
const TIMES:=[[0.,1617.68],[7.,1617.98],[15.,1628.01],[20.,1628.94],
	[24.,1660.],[26.,1661.51],[31.,1661.685],[37.,1661.915],[39.,1661.97],
	[43.,1662.25],[48.,1662.90],[54.,1677.],[61.,1680.],[94.,1681.],
	[102.,1700.],[110.,1705.9]]
const BUOYS:=[Vector2(-6650,3270),Vector2(-4370,1610),Vector2(-2580,650),
	Vector2(-3220,-1030),Vector2(-5180,-1670),Vector2(-5210,-3280)]
const SITES:=[
	[1617.68,-42.,247.,81.,29.],[1617.98,-78.,94.,114.,23.],
	[1628.01,-4.,112.,12.,44.],[1628.94,-4.,112.,12.,44.],
	[1660.,9.,188.,30.,38.],[1661.51,-3.,112.,13.,44.],[1661.685,-3.,112.,13.,44.],
	[1661.915,-74.,106.,108.,24.],[1661.97,-74.,106.,108.,24.],
	[1662.25,-48.,88.,136.,12.],[1662.90,-48.,88.,136.,12.],
	[1677.,-105.,720.,114.,0.],[1680.,-3070.,6480.,885.,0.],
	[1681.,-3070.,6660.,-680.,0.],[1700.,79.,612.,25.,12.],
	[1705.9,-6.,116.,13.,44.]]
var lesson:=false
var depths:=true
var merchant:MeshInstance3D
var tender:MeshInstance3D
var keeper:MeshInstance3D
var store:MeshInstance3D
var goods:MeshInstance3D
var marks:Array[MeshInstance3D]=[]
var walkers:Array[MeshInstance3D]=[]
var party:Array[MeshInstance3D]=[]

func _add(form:ArrayMesh)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=form
	n.hide()
	add_child(n)
	return n

func install()->void:
	name="LangsDeVormt"
	hide()
	merchant=_add(Ship.build())
	tender=_add(Skiff.build())
	var ton:=Sculpt.ton()
	for p in BUOYS:marks.append(_add(ton))
	store=_add(Sculpt.coal())
	goods=_add(Sculpt.cargo())
	var clothing:=[Visitors.person(0),Visitors.person(1),Visitors.person(2)]
	keeper=_add(clothing[2])
	for i in 13:walkers.append(_add(clothing[0 if i==0 else (1 if i in [3,5,6,8] else 2)]))
	for i in [0,1,2,2]:party.append(_add(clothing[i]))

# One illustrative outward crossing. The tangent supplies heading, the
# signed chart coordinates keep the wake attached when the map rotates.
static func course(u:float)->Vector2:
	var v:=2.*u-1.
	return Vector2(-3500.-3800.*v*v,400.-4500.*v)

static func heading(u:float)->float:
	return atan2(-4500.,-7600.*(2.*u-1.))

func framing(t:float)->Vector4:
	var frame:=Vector4.ZERO
	for i in range(1,SITES.size()):
		var a:Array=SITES[i-1]
		var b:Array=SITES[i]
		if t>b[0] and i<SITES.size()-1:continue
		var f:=smoothstep(a[0],b[0],t)
		frame=Vector4(lerpf(a[1],b[1],f),exp(lerpf(log(a[2]),log(b[2]),f)),lerpf(a[3],b[3],f),lerpf(a[4],b[4],f))
		break
	var u:=t-1680.
	if u<=0. or u>=1.:return frame
	var p:=course(u)
	# Start wide, follow the ship through the turn, then reveal the entire
	# gap between the shoals. The viewing angle stays with the user.
	var approach:=smoothstep(.09,.34,u)*(1.-smoothstep(.43,.65,u))
	var close:=smoothstep(.58,.71,u)*(1.-smoothstep(.755,.93,u))
	var detail:=maxf(approach,close)
	var shift:=smoothstep(.02,.32,u)*(1.-smoothstep(.82,.99,u))
	var follow:=maxf(detail,shift*.42)
	var span:=exp(lerpf(log(frame.y),log(lerpf(803.,1340.,smoothstep(.49,.66,u))),detail))
	return Vector4(lerpf(frame.x,p.x+close*176.,follow),span,lerpf(frame.z,p.y,follow),detail*76.)

func _parish(b,t:float)->void:
	var a=b.amstel
	var local:float=smoothstep(0.,.85,b._near_town())
	var early:=smoothstep(1628.,1628.54,t)*(1.-smoothstep(1629.,1638.,t))
	var preek:=smoothstep(1661.42,1661.55,t)*(1.-smoothstep(1661.69,1661.8,t))
	var late:=smoothstep(1699.,1704.,t)*(1.-smoothstep(1706.,1709.,t))
	# Vignettes, not membership totals. Catholics could also hear a sermon.
	var gathering:=maxf(early,maxf(preek,late))
	for i in walkers.size():
		var size:=gathering if i<4 else (maxf(preek,late) if i<9 else late)
		var p:=Vector2(-14.,6.)
		if i>0:
			var row:=floorf((i-1)/3.)
			var col:=float((i-1)%3)-1.
			var along:float=clampf(.87*early+.93*preek+late-.035*i,0.,1.)
			p+=Vector2(-5.-5.25*col-1.74*row+1.31*sin(i*2.1),8.+6.*row+11.*(1.-along)+1.8*cos(i*3.67))
		a._on_land(walkers[i],p,local*size*(9. if i==0 else 7.3+.4*cos(i)), -2.12 if i==0 else 1.12+.26*sin(i))
	# The ship comes to grief off the island. Only the subsequent dispute
	# over the cargo is located on land, without pinning down the wreck.
	var mediation:=smoothstep(1662.,1662.23,t)*(1.-smoothstep(1662.88,1663.34,t))*local
	a._on_land(goods,Vector2(-48.,136.),mediation,.21)
	for i in 4:
		var offset:Vector2=[Vector2(-9.,-4.),Vector2(7.,-5.),Vector2(9.,4.),Vector2(-11.,4.)][i]
		a._on_land(party[i],Vector2(-48.,136.)+offset*(1.+.45*(1.-smoothstep(1662.22,1662.82,t))),mediation*9.3,-(-offset).angle())
	var coals:=smoothstep(1661.968,1662.2,t)*(1.-smoothstep(1786.,1809.,t))
	a._on_land(store,Vector2(-69.,122.),local*coals,.23)
	var walk:=smoothstep(1617.69,1617.96,t)
	a._on_land(keeper,Vector2(-61.,123.).lerp(Vector2(-77.,118.),walk),local*8.*(1.-smoothstep(1618.,1622.,t)),2.87)

func reset(mat:ShaderMaterial)->void:
	lesson=false
	hide()
	mat.set_shader_parameter("vaarwater",0.)
	mat.set_shader_parameter("voc_wake",Vector4.ZERO)

func refresh(b)->void:
	var t:float=b.year
	visible=b.in_works and t>=1617. and t<1813. and not b.amstel.banks.grid.is_empty()
	var weight:=smoothstep(1616.,1617.,t)*(1.-smoothstep(1795.,1813.,t)) if visible else 0.
	b.surface.set_shader_parameter("vaarwater",weight)
	var wake:=Vector4.ZERO
	if visible:
		_parish(b,t)
		var u:=t-1680.
		var p:=course(clampf(u,0.,1.))
		var d:=heading(u)
		var extent:=235.*smoothstep(0.,.062,u)*(1.-smoothstep(.936,1.,u))
		b.amstel._move(merchant,p,.45,extent,-d)
		if merchant.visible:wake=Vector4(p.x,p.y,d,extent)
		# The tender tends the mark, independent of the VOC vessel.
		for j in marks.size():
			b.amstel._move(marks[j],BUOYS[j],.49,weight*39.,0.)
			marks[j].rotation.z=.092*sin(11.*u+j)
		var toward:=smoothstep(.36,.675,u)-smoothstep(.736,.96,u)
		var skiff:Vector2=BUOYS[3]+Vector2(69.,68.).lerp(Vector2(324.,268.),1.-toward)
		b.amstel._move(tender,skiff,.49,535.*smoothstep(.26,.4,u)*(1.-smoothstep(.915,1.,u)),2.49-PI*smoothstep(.69,.768,u))
	b.surface.set_shader_parameter("voc_wake",wake)

func captions(b)->void:
	b.tag_rects.clear()
	var hidden:bool=b.surface.get_shader_parameter("hide_habitation")
	var t:float=b.year
	if b.current.y>1150. or (t>=1680. and t<1681.):
		if merchant.visible and not hidden:
			b._tag("VOC-schip",merchant.position+Vector3.UP*merchant.scale.y,Vector2(0.,-20.),false,false,17)
		if depths:
			b._tag("Val van Urk",Vector3(-3630.,0.,-640.),Vector2(-26.,-18.),false,false,19)
			b._tag("Enkhuizerzand",Vector3(-6660.,0.,-140.),Vector2.ZERO,false,false,17)
			b._tag("De Vormt",Vector3(-1000.,0.,-489.),Vector2(-9.,4.),false,false,16)
		b._tag("Urk",Vector3(143.,50.,-26.),Vector2(0.,-17.),false,false,18)
		if b.current.y<2550. and not hidden:
			b._tag("Ton",marks[3].position+Vector3.UP*68.,Vector2(28.,-20.),false,false,15)
		return
	if hidden:return
	if goods.visible:b._tag("Lading van de Samuel",goods.position,Vector2(0.,-93.),false,false,17)
	elif walkers[0].visible:
		b._tag("Petrus Salebien" if t<1638. else ("Preek op Urk" if t<1662. else "Kerk op de bult"),b.amstel.old.position+Vector3.UP*28.,Vector2(0.,-17.),false,false,16)
	elif b.amstel.fire.visible:
		b._tag("Vuurbaak",b.amstel.fire.position+Vector3.UP*33.,Vector2(-16.,-23.),false,false,16)
		if b.amstel.guests[0].visible:b._tag("Inspectie",b.amstel.guests[1].position+Vector3.UP*19.,Vector2(25.,-32.),false,false,16)
		b._tag("Kerk",b.amstel.old.position+Vector3.UP*28.,Vector2(0.,-17.),false,false,15)
