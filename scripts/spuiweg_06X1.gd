extends Node3D
## Spatial scenario, not engineering drawings. See design/Spuiweg_06X1.md.
const CROSSING:=Vector3(3824.,0.,-152.)
const POND_START:=Vector2(3710.,-965.)
const POND_END:=Vector2(3880.,-495.)
const Mason=preload("res://scripts/bakens_06O.gd").Mason
var crossing:=Node3D.new()
var leaf:=MeshInstance3D.new()
var groves:Array[MeshInstance3D]=[]
var paint:ShaderMaterial
var age:=0.

class Span:
	extends Mason
	const STEEL:=Color("30657e")
	const DECK:=Color("505859")
	const KERB:=Color("f3dfac")
	const PIER:=Color("9e9b88")
	func part(a:float,b:float,ya:float,yb:float)->void:
		var p:=S*a+U*ya
		var q:=S*b+U*yb
		var dx:=E*6.8
		quad(p-dx,q-dx,q+dx,p+dx,U,DECK)
		for sign_x:float in [-1.,1.]:
			var w:=dx*sign_x
			quad(p+w,q+w,q+w-U*1.8,p+w-U*1.8,w,STEEL)
			var x:=w*.83
			quad(p+x+U*.10,q+x+U*.10,q+w+U*.10,p+w+U*.10,U,KERB)
			pole(p+w+U*1.3,q+w+U*1.3,.24,KERB)
			for j in 6:
				var v:=p.lerp(q,float(j)/6.)+w
				pole(v,v+U*1.3,.19,STEEL)
		quad(p-dx-U*1.8,q-dx-U*1.8,q+dx-U*1.8,p+dx-U*1.8,-U,PIER)
		for end in [p,q]:
			quad(end-dx,end+dx,end+dx-U*1.8,end-dx-U*1.8,S,STEEL)
	func banks()->void:
		for side:float in [-1.,1.]:
			part(side*14.,side*32.,8.,6.5)
			# Let the ramp end beneath the painted approach.
			part(side*32.,-62. if side<0. else 54.,6.5,1.55)
			block(S*(side*15.6),6.6,1.65,-11.,6.1,PIER)
			block(S*(side*32.),6.6,1.72,-29.,4.7,PIER)
			for sign_x:float in [-1.,1.]:
				var p:=E*sign_x*6.4+S*side*16.
				block(p,.35,.35,7.9,12.8,STEEL)
				block(p,.63,.63,11.4,12.5,Color("ef7851"))
				for j in 4:
					var v:=E*sign_x*(9.+5.4*j)+S*side*(11.4+.65*j)
					block(v,.59,.59,-8.,3.4,OAK)
					block(v,.61,.61,3.4,4.,KERB)
		# Low operator's cabin on the approach.
		var hut:=S*24.+E*8.
		block(hut,2.1,3.,-29.,7.,PIER)
		block(hut,2.6,3.5,7.,12.,LIMESTONE)
		block(hut,2.7,3.6,9.,11.6,STEEL)
		block(hut,3.1,3.8,12.,12.65,SLATE)
	func sapling(p:Vector3,h:float,tint:Color)->void:
		block(p,.8,.8,-2.,.41*h,OAK)
		tube([Vector4(p.x,p.y+h*.24,p.z,1.),Vector4(p.x,p.y+h*.47,p.z,h*.32),Vector4(p.x,p.y+h*.76,p.z,h*.24),Vector4(p.x,p.y+h,p.z,.45)],tint,6)

func install(b)->void:
	name="Spuiweg"
	paint=b.surface
	paint.set_shader_parameter("spui_crossing",Vector2(CROSSING.x,CROSSING.z))
	paint.set_shader_parameter("spui_storage",Vector4(POND_START.x,POND_START.y,POND_END.x,POND_END.y))
	visibility_changed.connect(_update_paint)
	crossing.name="Urkervaart"
	add_child(crossing)
	crossing.position=CROSSING
	crossing.rotation.y=deg_to_rad(35.)
	var bridge:=Span.new()
	bridge.banks()
	var ends:=MeshInstance3D.new()
	ends.mesh=bridge.mesh()
	crossing.add_child(ends)
	var lifting:=Span.new()
	lifting.part(0.,28.,0.,0.)
	leaf.mesh=lifting.mesh()
	leaf.position=Vector3(0.,8.,-14.)
	crossing.add_child(leaf)
	# Use the same elevation field as the modern ground, at its 8 m
	# grid centres. Trees sit directly on the visible 16 m grid nodes.
	var ground:=FileAccess.get_file_as_bytes(b.WATER_FILE).to_float32_array()
	var axis:=POND_START.direction_to(POND_END)
	var occupied:={}
	for k in 6:
		var clump:=Span.new()
		var origin:=POND_START+axis*(50.+k*80.)
		var y:=-25.
		for j in 10:
			var along:=float(j/2)*16.-32.
			var bank:=(53.+5.*sin(k*53.+j*3.3))*(1. if j%2==0 else -1.)
			var pos:=origin+axis*along+Vector2(axis.y,-axis.x)*bank
			pos=(pos-Vector2(8.,8.)).snapped(Vector2(16.,16.))+Vector2(8.,8.)
			# Leave space for open water even after snapping to the grid.
			if occupied.has(pos) or absf((pos-POND_START).dot(axis.orthogonal()))<43.:continue
			var cell:=2*((512+roundi(pos.y/8.))*1025+512+roundi(pos.x/8.))
			if ground[cell]<5.:continue
			occupied[pos]=true
			clump.sapling(Vector3(pos.x,6.*ground[cell+1]-y,pos.y),14.+4.*sin(k*31.+j*5.2),Color("276f53") if j%3 else Color("609244"))
		if clump.points.is_empty():continue
		var grove:=MeshInstance3D.new()
		grove.position.y=y
		grove.mesh=clump.mesh()
		grove.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(grove)
		groves.append(grove)
	refresh(b,2027.,0.)

func _update_paint()->void:
	if paint!=null:paint.set_shader_parameter("spui_age",age if is_visible_in_tree() else 0.)

func refresh(b,year:float,_seconds:float)->void:
	age=clampf(year-2030.,0.,10.)
	_update_paint()
	crossing.visible=age>2.04
	crossing.scale.y=maxf(.001,smoothstep(2.04,2.52,age))
	leaf.visible=age>2.47
	leaf.scale.z=maxf(.001,smoothstep(2.47,2.83,age))
	leaf.rotation.x=-1.08*(1.-smoothstep(2.87,3.54,age))
	for i in groves.size():
		var planted:=5.1+.48*i
		var stage:=smoothstep(planted,planted+1.5,age)
		groves[i].visible=stage>.01 and b.forest_enabled
		if stage>.01:groves[i].scale.y=stage
