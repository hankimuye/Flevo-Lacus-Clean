extends Node3D
## A chapter on the registered Urk terrain. Distances use the established
## east/south drawing grid. Ships and people are enlarged map symbols.
const Boats=preload("res://scripts/vissers_06P.gd")
const Visits=preload("res://scripts/bestuur_06P.gd")
const Marks=preload("res://scripts/kerkbaak_06P.gd")
const Old=preload("res://scripts/bakens_06O.gd")
const Tender=preload("res://scripts/schuit_06O.gd")
const TIMES:=[[0.,1661.],[6.,1661.36],[9.,1661.55],[15.,1661.91],[21.,1668.8],
	[25.,1676.9],[30.,1710.],[35.,1710.75],[40.,1720.],[45.,1751.],[50.,1768.],
	[55.,1779.],[60.,1780.85],[68.,1784.],[70.,1785.92],[76.,1786.95],[80.,1789.],
	[86.,1809.],[90.,1819.],[96.,1819.9],[101.,1830.],[106.,1830.9],[110.,1832.]]
const CHURCH:=Vector2(1.7,-.9)
const LIGHT:=Vector2(-94.8,143.1)
var banks:=preload("res://scripts/paalwerk_06P.gd").new()
var town:=Node3D.new()
var ship:MeshInstance3D
var landing:MeshInstance3D
var old:MeshInstance3D
var church:MeshInstance3D
var _church_steps:Dictionary={}
var _church_step:=-1
var fire:MeshInstance3D
var oil:MeshInstance3D
var mark:MeshInstance3D
var shuttle:MeshInstance3D
var fleet:Array[MeshInstance3D]=[]
var guests:Array[MeshInstance3D]=[]
var patrol:=false
var _stamp:=Vector2.INF
var _amount:=0.
const FRAMES:=[
	[1661.,-174.,302.,235.],[1661.38,-128.,233.,198.],[1661.53,-128.,233.,198.],
	[1661.80,-83.,154.,161.],[1661.95,-83.,154.,161.],
	[1668.5,-96.,217.,119.],[1676.8,-96.,217.,119.],
	[1709.,-92.,144.,146.],[1710.76,-92.,144.,146.],
	[1720.,49.,437.,64.],[1751.,481.,1275.,-122.],
	[1768.,1424.,512.,-335.],[1779.,1424.,420.,-335.],[1780.85,1424.,420.,-335.],
	[1782.40,562.,1110.,-133.],[1784.,-26.,269.,47.],
	[1785.9,-26.,237.,47.],[1786.89,18.,145.,4.],[1789.,18.,145.,4.],
	[1809.,-22.,290.,81.],[1819.,237.,401.,167.],[1830.9,237.,401.,167.],[1832.,198.,456.,88.]]

func focus(t:float)->Vector3:
	for i in range(1,FRAMES.size()):
		var a:Array=FRAMES[i-1]
		var b:Array=FRAMES[i]
		if t>b[0]:continue
		var u:=smoothstep(a[0],b[0],t)
		return Vector3(lerpf(a[1],b[1],u),exp(lerpf(log(a[2]),log(b[2]),u)),lerpf(a[3],b[3],u))
	return Vector3(198.,456.,88.)

func _item(form:ArrayMesh)->MeshInstance3D:
	var n:=MeshInstance3D.new()
	n.mesh=form
	n.hide()
	town.add_child(n)
	return n

func install()->void:
	name="UrkEnAmsterdam"
	hide()
	add_child(banks)
	banks.install()
	add_child(town)
	ship=_item(Boats.yacht())
	landing=_item(Tender.build())
	shuttle=_item(landing.mesh)
	old=_item(Old.successor())
	church=_item(Marks.church())
	_church_steps[Marks.LAST_STEP]=church.mesh
	fire=_item(Marks.early())
	oil=_item(Marks.late())
	mark=_item(Marks.kaap())
	var dress:=[Visits.person(0),Visits.person(1),Visits.person(2)]
	for kind in [2,0,0,0,0,1,2]:guests.append(_item(dress[kind]))
	var craft:=[Boats.fishing(0),Boats.fishing(1)]
	for i in 22:fleet.append(_item(craft[0 if i in [0,1,3,7,10,15] else 1]))

func _move(item:MeshInstance3D,p:Vector2,y:float,unit:float,yaw:float=0.)->void:
	item.visible=unit>.01
	if not item.visible:return
	item.position=Vector3(p.x,y,p.y)
	item.rotation.y=yaw
	item.scale=Vector3.ONE*unit

func _on_land(item:MeshInstance3D,p:Vector2,unit:float,yaw:float)->void:
	_move(item,p,banks.height_at(p),unit,yaw)

func _inspection(t:float)->void:
	var first:=smoothstep(1661.57,1661.74,t)*(1.-smoothstep(1661.91,1662.,t))
	var second:=smoothstep(1710.,1710.22,t)*(1.-smoothstep(1710.69,1710.96,t))
	var pass_by:=smoothstep(1660.9,1661.,t)*(1.-smoothstep(1661.87,1662.,t))
	var q:=smoothstep(1661.,1661.355,t)
	var anchorage:=Vector2(-131.,268.)
	var vessel:=Vector2(-284.,349.).lerp(anchorage,q)
	_move(ship,vessel,.45,208.*pass_by,.39+.04*sin(8.*(t-1661.)))
	var pier:=Vector2(-46.,196.)
	var meet:=Vector2(-91.,279.)
	var row:=smoothstep(1661.15,1661.42,t)-smoothstep(1661.51,1661.73,t)
	var strength:=smoothstep(1661.1,1661.18,t)*(1.-smoothstep(1661.68,1661.75,t))
	_move(landing,pier.lerp(meet,row),.48,98.*strength,-2.10+PI*smoothstep(1661.43,1661.51,t))
	# Anonymous map symbols. A local official points towards the shore.
	var approach:=1.-smoothstep(1661.66,1661.9,t)
	var walk:=1.-smoothstep(1710.1,1710.58,t)
	var points:=[Vector2(-74.,109.),Vector2(-71.,98.),Vector2(-62.,104.),Vector2(-61.,94.),Vector2(-52.,100.),Vector2(-56.,103.),Vector2(-71.,111.)]
	for i in guests.size():
		var p:Vector2=points[i]
		if i<5:p+=Vector2(21.,21.)*approach
		else:p+=Vector2(21.,-12.)*walk
		var angle:float=[-1.86,-1.32,-2.83,-2.17,-2.85,-2.57,-1.91][i]
		_on_land(guests[i],p,(first if i<5 else second)*(14. if i<5 else 16.),angle)

func _fisheries(t:float)->void:
	# Reede and open water remain distinct from the later south harbour.
	# Short tracks are composed only of clear reaches of model water.
	var offshore:=1.-smoothstep(1819.,1824.,t)

	var phase:float=(t-1661.)*.09
	var east:=[Vector2(1500,-402),Vector2(1540,-316),Vector2(1480,-221),Vector2(1603,-425),
		Vector2(1405,-169),Vector2(1613,-290),Vector2(1474,-120),Vector2(1557,-207),
		Vector2(1651,-363),Vector2(1680,-193),Vector2(1583,-113),Vector2(1425,-281)]
	for i in east.size():
		var p:Vector2=east[i]
		var yaw:=.37+.14*sin(phase+i*1.75)
		var born:=1. if i<3 else smoothstep(1674.+8.*i,1684.+8.*i,t)
		p+=Vector2(6.*sin(phase+i),4.*cos(phase+i*2.))
		_move(fleet[i],p,.39,(78. if i in [0,1,3,7,10] else 111.)*born*offshore*_amount,yaw)
	var trip:=smoothstep(1780.,1780.84,t)
	var q:=banks.join_at+Vector2(73.,23.)
	_move(shuttle,q.lerp(Vector2(1516.,-311.),trip),.39,88.*smoothstep(1780.,1780.17,t)*(1.-smoothstep(1780.85,1781.3,t)),.27)
	for i in 5:
		var u:=phase*.7+i*1.83
		var p:=Vector2(70.+105.*i+63.*sin(u),346.+61.*(i%2)+23.*cos(u))
		var born:=1. if i==0 else smoothstep(1663.+21.*i,1681.+21.*i,t)
		_move(fleet[12+i],p,.45,(78. if i==3 else 109.)*born*_amount,.12+.26*sin(u))
	# Approach in sequence through the western opening in the breakwater.
	for i in 5:
		var start:=1819.92+1.49*i
		var s:=clampf((t-start)/3.1,0.,1.)
		var target:Vector2=[Vector2(284.,182.),Vector2(263.,196.),Vector2(237.,193.),Vector2(213.,199.),Vector2(189.,196.)][i]
		var p:=Vector2(181.,344.).lerp(Vector2(178.,202.),smoothstep(.0,.48,s))
		# Pass below the small pier at x=253 before turning for the quay.
		if i<2:
			p=p.lerp(Vector2(267.,200.),smoothstep(.48,.86,s))
			p=p.lerp(target,smoothstep(.86,1.,s))
		else:p=p.lerp(target,smoothstep(.48,1.,s))
		_move(fleet[17+i],p,.45,59.*smoothstep(0.,.16,s)*(1.-smoothstep(1830.,1830.35,t)*.14)*_amount,1.59-1.47*smoothstep(.34,.61,s))

func update(b)->void:
	var t:float=b.year
	var amount:float=smoothstep(0.,.85,b._near_town())*(1.-smoothstep(1832.,1844.,t))
	var active:bool=b.in_works and b.mode=="urk" and (t>=1661. or (b.pilot.lesson and t>=1617.)) and amount>.001 and not banks.grid.is_empty()
	visible=active
	b.precinct.town.material_override.set_shader_parameter("lit_marks",active)
	b.surface.set_shader_parameter("amsterdam",amount if active else 0.)
	if not active:return
	if _stamp==Vector2(t,amount):return
	_stamp=Vector2(t,amount)
	_amount=amount
	banks.blend=smoothstep(1668.,1818.,t)
	banks.update_bank(t,amount)
	_inspection(t)
	_fisheries(t)
	var step:=Marks.church_step(t)
	# Swap a single mesh so the site stays on the same ground, follows
	# Bewoning and can be scrubbed backwards without a running animation.
	if step!=_church_step:
		_church_step=step
		if step>=0:
			if not _church_steps.has(step):_church_steps[step]=Marks.church(step)
			church.mesh=_church_steps[step]
	_on_land(old,CHURCH,88.*amount if step<0 else 0.,.22)
	_on_land(church,CHURCH,88.*amount if step>=0 else 0.,.22)
	var lamp:=smoothstep(1808.7,1809.,t)
	var anchor:=LIGHT.lerp(Vector2(-86.,119.),1.-smoothstep(1770.,1818.,t))
	_on_land(fire,anchor,102.*(1.-lamp)*amount,0.)
	_on_land(oil,anchor,102.*lamp*amount if t<=1832. else 0.,0.)
	_on_land(mark,Vector2(-53.,101.),47.*smoothstep(1785.6,1785.9,t)*amount if t<=1832. else 0.,0.)

func captions(b)->void:
	b.tag_rects.clear()
	var t:float=b.year
	var hidden:bool=b.surface.get_shader_parameter("hide_habitation")
	if not hidden and ship.visible and t<1661.7:
		b._tag("Amsterdamse delegatie",ship.position+Vector3.UP*66.,Vector2(0.,-20.),false,false,16)
	if not hidden and (guests[5].visible or guests[1].visible):
		var person:MeshInstance3D=guests[5] if guests[5].visible else guests[1]
		b._tag("Nicolaas Witsen" if guests[5].visible else "Bestuurders uit Amsterdam",person.position+Vector3.UP*18.,Vector2(46.,-20.),false,false,16)
	if not hidden and b.current.y<840.:
		if church.visible or old.visible:
			var caption:="Kerk"
			if church.visible:
				caption="Kerkje aan de Zee"
				if _church_step<Marks.LAST_STEP:
					if _church_step==0:caption="Fundering"
					elif _church_step<6:caption="Muren"
					elif _church_step<10:caption="Dak"
					else:caption="Kerktoren"
			b._tag(caption,Vector3(1.7,77.,-.9),Vector2(0.,-20.-b.top*42.),false,false,16)
		var item:=fire if fire.visible else oil
		b._tag("Vuurbaak",item.position+Vector3.UP*33.,Vector2(-20.,-19.-b.top*22.),false,false,15)
		if mark.visible and t<1787.:b._tag("Kaap",mark.position+Vector3.UP*11.75,Vector2(8.,-17.),false,false,14)
		if t>=1819.9:b._tag("Haven",Vector3(271.,0.,218.),Vector2(0.,10.),false,false,15)
	else:b._tag("Urk",Vector3(157.,75.,-32.),Vector2(0.,-16.),false,false,18)
	if t>=1750. and t<1819.:
		b._tag("Reede",Vector3(1551.,0.,-232.),Vector2(0.,28.),false,false,16)
		if t>=1780.:b._tag("Topshoofd",Vector3(banks.join_at.x+45.,7.,banks.join_at.y),Vector2(-14.,-30.),false,false,15)
	if t>1667. and t<1781. and b.current.y<630. and b.current.x<250.:
		b._tag("Paalwerk",Vector3(-165.,0.,103.),Vector2(-47.,12.),false,false,14)
