extends Node3D
## Local east / south in metres. These groups illustrate a scenario.
## See design/Wonen_06X1.md for plan references and timing.
const Mason=preload("res://scripts/bakens_06O.gd").Mason
var phases:Array=[]
var town
var homes:Array[Vector2]=[]
var surface:PackedFloat32Array
var s:Mason
var canopy:=Mason.new()
var plantings:Array[MeshInstance3D]=[]
var turn:=0
var origin:=Vector2(2444.,207.)
var axis:=Vector2.RIGHT
var pitch:=1.596

func _point(x:float,z:float)->Vector2:
	return origin+pitch*(axis*x-axis.orthogonal()*z)

func _height(p:Vector2)->float:
	var uv:=(p-Vector2(8.,8.))/16.
	var i:=((floori(uv.y)*2+513)*1025+513+floori(uv.x)*2)*2+1
	var f:=uv-uv.floor()
	var a:=surface[i]
	var b:=surface[i+4]
	var c:=surface[i+4100]
	var d:=surface[i+4104]
	return 6.*(a+(b-a)*f.x+(c-a)*f.y if f.x+f.y<=1. else d+(c-d)*(1.-f.x)+(b-d)*(1.-f.y))

func _dry(p:Vector2)->bool:
	if not town.clear_at(p,3.):return false
	return surface[((512+roundi(p.y/8.))*1025+512+roundi(p.x/8.))*2]>16.

func _xyz(p:Vector2,h:float)->Vector3:
	return Vector3(p.x,_height(p)+h,p.y)

func _finish(label:String,start:float,duration:float)->void:
	if s.points.size()>0:
		var part:=MeshInstance3D.new()
		part.name=label
		part.mesh=s.mesh()
		part.layers=1<<18
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(part)
		phases.append([part,start,duration])
		if not canopy.points.is_empty():
			var line:=MeshInstance3D.new()
			line.mesh=canopy.mesh()
			line.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.add_child(line)
			plantings.append(line)
	canopy=Mason.new()
	s=Mason.new()

func _house(p:Vector2,e:Vector2,high:=false)->void:
	if not _dry(p) or not town.clear_at(p,10.):return
	for h in homes:
		if p.distance_squared_to(h)<225.:return
	homes.append(p)
	turn+=1
	var v:=Vector3(e.x,0.,e.y)
	var w:=Vector3(-e.y,0.,e.x)
	var l:=v*(9. if high else 5.8)
	var d:=w*(7. if high else 5.3)
	var c:=_xyz(p,0.)
	var wall:=Color(["c9936f","d7b58e","ca8a62","deb891","be7755"][turn%5])
	var cover:=Color(["516276","a04d38","6a6765","b9593b","984a32","475765"][turn%6])
	var top:=c+Vector3.UP*(24. if high else 11.+float(turn%3))
	var base:=c-Vector3.UP*5.
	for k:float in [-1.,1.]:
		var edge:=top+d*k
		s.quad(base-l+d*k,base+l+d*k,edge+l,edge-l,w*k,wall)
		s.quad(base-d+l*k,base+d+l*k,top+d+l*k,top-d+l*k,v*k,wall)
		if not high:
			var peak:=top+Vector3.UP*6.
			s.face(top+l*k-d,top+l*k+d,peak+l*k,v*k,wall)
			s.quad(edge-l,edge+l,peak+l,peak-l,w*k+Vector3.UP,cover)
		else:
			for j in 4:
				s.panel(edge+.08*w*k-Vector3.UP*(4.+5.*j),w*k,7.7,1.7,Color("5d6b75"))
	if high:s.quad(top-l-d,top+l-d,top+l+d,top-l+d,Vector3.UP,Color("928c80"))

func _tree(p:Vector2)->void:
	if not _dry(p):return
	var c:=_xyz(p,0.)
	var hue:=Color("44775d") if int(p.x)%2 else Color("668452")
	canopy.block(c,.63,.63,-2.,5.,Color("74583f"))
	canopy.tube([Vector4(c.x,c.y+3.,c.z,1.5),Vector4(c.x,c.y+7.,c.z,4.2),Vector4(c.x,c.y+13.,c.z,.3)],hue,5)

func _lane(a:Vector2,b:Vector2,width:float,tint:Color,trees:=false)->void:
	var e:=(b-a).normalized().orthogonal()
	var n:=ceili(a.distance_to(b)/7.)
	for j in n:
		var p:=a.lerp(b,j/float(n))
		var q:=a.lerp(b,(j+1.)/n)
		if not _dry(p) or not _dry(q):continue
		var side:=e*width
		s.quad(_xyz(p-side,.44),_xyz(p+side,.44),_xyz(q+side,.44),_xyz(q-side,.44),Vector3.UP,tint)
		if trees and j%4==1:_tree(p+e*(width+4.))

func _path(coords:Array,water:=false)->void:
	for i in range(2,coords.size(),2):
		var a:=_point(coords[i-2],coords[i-1])
		var b:=_point(coords[i],coords[i+1])
		_lane(a,b,6. if water else 4.4,Color("387990" if water else "a08972"),not water)

func _row(x:float,z:float,u:float,v:float,sides:=2)->void:
	var a:=_point(x,z)
	var b:=_point(u,v)
	var e:=(b-a).normalized()
	_lane(a,b,2.7,Color("ae997d"))
	var count:=floori(a.distance_to(b)/17.)
	for j in count:
		var p:=a.lerp(b,(j+.5)/count)
		for k in sides:
			var pos:=p+e.orthogonal()*(14. if k==0 else -14.)
			if (j+3*k)%7==4:_tree(pos)
			else:_house(pos,e)

func install(b,ground:PackedFloat32Array,next_batch:Signal)->void:
	name="NieuweWijken"
	surface=ground
	s=Mason.new()
	town=b.buurten
	# Het Nieuwe Dorp and the entire north bank are in the OSM layer.
	# Rectangular plots running parallel to the edge of the polder.
	_path([529,104,647,260,715,316])
	_path([621,278,690,225])
	for i in 4:
		var x:=516.+i*17.
		var z:=94.-i*12.
		_row(x,z,x+105.,z+151.,1)
		if i==1:_house(_point(509,75),Vector2(.82,-.57),true)
		_finish("Akkers"+str(i),2026.7+.74*i,1.10)
	await next_batch
	_row(650,274,678,316)
	_row(680,253,707,293)
	_path([671,350,733,308],true)
	_finish("Werf",2029.1,1.1)
	_path([305,179,323,230,505,187,538,204],true)
	for i in 2:
		_row(325,184+20*i,465,112+26*i,1)
		_finish("Oevers"+str(i),2030.+i,1.)
	await next_batch
	_path([327,474,333,628,714,623,731,595,733,445,658,347])
	_path([325,475,305,256])
	for i in 3:
		_row(343,499+i*44,488,498+i*44)
		_row(308,505+i*42,308,534+i*42)
		_finish("Terpen"+str(i),2031.6+i*.55,1.)
		await next_batch
	_path([721,400,622,455,534,516,591,603],true)
	for i in 4:
		_row(529+i*40,469-i*28,593+i*40,573-i*28)
		_row(334+i*95,666,419+i*95,666)
		_row(334+i*95,698,419+i*95,698)
		_finish("Erven"+str(i),2033.2+i*.52,1.)
		if i%2==1:await next_batch
	# Urk Oost, compact indicative blocks inside the two parcels, leaving
	# the existing farm by the Urkerweg outside the illustrated area.
	origin=Vector2(3183.,226.)
	axis=Vector2(.819,-.574).normalized()
	pitch=1.
	_path([36,-317,464,-317,464,-195],true)
	for i in 5:
		var x:=47.+i*110.
		for offset in [0.,46.]:
			_row(x+offset,-603,x+offset,-360)
			_row(x+offset,-271,x+offset,(-148. if 164.<x+offset and x+offset<434. else -54.))
		_finish("UrkOost"+str(i),2035.45+i*.79,1.15)
		await next_batch
	surface=PackedFloat32Array()

func refresh(b,year:float,_seconds:float)->void:
	for grove in plantings:grove.visible=b.forest_enabled
	for entry in phases:
		var p:MeshInstance3D=entry[0]
		var amount:=smoothstep(entry[1],entry[1]+entry[2],year)
		p.visible=amount>.001
		p.position.y=-40.*(1.-amount)
