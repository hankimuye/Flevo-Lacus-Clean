extends Node3D
## The same signed distances as the moving island. Find the exposed
## shore by rays from the bult. Height follows the terrain triangles.
var grid:PackedFloat32Array
var blend:=0.
var west:MultiMeshInstance3D
var rails:MultiMeshInstance3D
var stone:MultiMeshInstance3D
var head:MultiMeshInstance3D
var join_at:=Vector2.ZERO
var max_error:=0.
const CLIFF:=Vector2(-102.,139.)

func _batch(form:Mesh,count:int,ink:Color)->MultiMeshInstance3D:
	var item:=MultiMeshInstance3D.new()
	var m:=MultiMesh.new()
	m.transform_format=MultiMesh.TRANSFORM_3D
	m.use_colors=true
	m.mesh=form
	m.instance_count=count
	m.visible_instance_count=0
	for i in count:
		m.set_instance_color(i,Color(ink*(.72+.24*absf(sin(i*2.62))),1.))
	item.multimesh=m
	add_child(item)
	return item

func install()->void:
	var round_post:=CylinderMesh.new()
	round_post.radial_segments=6
	round_post.rings=0
	round_post.height=1.
	round_post.bottom_radius=.56
	round_post.top_radius=.47
	var plank:=BoxMesh.new()
	var boulder:=SphereMesh.new()
	boulder.height=1.
	boulder.radius=.5
	boulder.radial_segments=6
	boulder.rings=2
	for piece in [round_post,plank,boulder]:
		var tint:=StandardMaterial3D.new()
		tint.vertex_color_use_as_albedo=true
		tint.vertex_color_is_srgb=true
		tint.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		piece.material=tint
	west=_batch(round_post,600,Color("a66c39"))
	rails=_batch(plank,300,Color("774124"))
	stone=_batch(boulder,470,Color("beb59d"))
	head=_batch(plank,100,Color("99683f"))

func distance_at(p:Vector2)->float:
	var uv:=p*.125+Vector2(168.,288.)
	var i:=(int(uv.x)+int(uv.y)*513)*4
	var f:=uv-uv.floor()
	var a:=lerpf(grid[i],grid[i+1],blend)
	var b:=lerpf(grid[i+4],grid[i+5],blend)
	var c:=lerpf(grid[i+2052],grid[i+2053],blend)
	var d:=lerpf(grid[i+2056],grid[i+2057],blend)
	return lerpf(lerpf(a,b,f.x),lerpf(c,d,f.x),f.y)

func _height(p:Vector2)->float:
	var hill:=((p-Vector2(82.,-19.))/Vector2(352.,224.)).length_squared()
	var y:=smoothstep(0.,48.,distance_at(p))*(11.+69.*exp(-hill))
	var slope:=1.-smoothstep(344.,675.,p.distance_to(Vector2(152.,0.)))
	var port:=smoothstep(14.,151.,p.y)*(1.-smoothstep(550.,760.,p.y))*smoothstep(-150.,-35.,p.x)*(1.-smoothstep(670.,840.,p.x))
	return lerpf(y-.49*slope*maxf(0.,y-6.),.7,port)

func height_at(p:Vector2)->float:
	var low:=(p/16.).floor()*16.
	var f:=(p-low)/16.
	var b:=_height(low+Vector2(16,0))
	var c:=_height(low+Vector2(0,16))
	if f.x+f.y<1.:return _height(low)*(1.-f.x-f.y)+b*f.x+c*f.y
	return _height(low+Vector2(16,16))*(f.x+f.y-1.)+b*(1.-f.y)+c*(1.-f.x)

func _bank(origin:Vector2,dir:Vector2,length:float)->Vector2:
	var lo:=0.
	var hi:=length
	for i in 13:
		var mid:=(lo+hi)*.5
		if distance_at(origin+dir*mid)>0.:lo=mid
		else:hi=mid
	var edge:=origin+dir*(lo+hi)*.5
	max_error=maxf(max_error,absf(distance_at(edge)))
	return edge

func _put(batch:MultiMeshInstance3D,i:int,p:Vector2,y:float,w:float,h:float,d:float,angle:=0.)->void:
	var basis:=Basis(Vector3.UP,-angle).scaled_local(Vector3(w,h,d))
	batch.multimesh.set_instance_transform(i,Transform3D(basis,Vector3(p.x,y,p.y)))

func update_bank(t:float,weight:float)->void:
	max_error=0.
	var reach:=56.*smoothstep(1662.,1668.,t)+57.*smoothstep(1675.,1678.,t)+185.*smoothstep(1710.,1720.,t)+1080.*smoothstep(1751.,1789.,t)
	var n:=0
	var r:=0
	var s:=0
	var last:=Vector2.ZERO
	var last_height:=0.
	for i in 239:
		var direction:=Vector2.from_angle(1.10+.014*i)
		var p:=_bank(Vector2.ZERO,direction,390.)
		var span:=p.distance_to(CLIFF)
		var show:=smoothstep(0.,12.,reach-span)*weight
		show*=1.-smoothstep(1819.,1819.25,t)*smoothstep(60.,99.,p.x)
		show*=1.-smoothstep(108.,155.,p.x)
		var height:=show*(5.4+.62*sin(3.66*i))
		if show>.01:
			_put(west,n,p,height*.5-1.2,2.05,height+2.4,2.05)
			n+=1
			if last_height>0. and p.distance_to(last)<10.:
				_put(rails,r,p.lerp(last,.5),height*.48,p.distance_to(last)+.4,height*.8,1.32,(p-last).angle())
				r+=1
			var second:=smoothstep(1667.,1668.,t)*(1.-smoothstep(48.,83.,span))
			if second>.02:
				_put(west,n,p+direction*3.4,height*.35-1.,1.74,height*second+2.,1.74)
				n+=1
			var apron:=smoothstep(1776.,1780.,t)*(1.-smoothstep(72.,119.,span))
			if apron>.01:
				for j in 3:
					var q:=p+direction*(4.+j*2.1)+direction.orthogonal()*sin(i+j)
					var size:=(2.1+.68*cos(i*1.93+j))*apron*show
					_put(stone,s,q,.22,1.65*size,size,1.3*size,i*.38+j)
					s+=1
		last=p
		last_height=height
	west.multimesh.visible_instance_count=n
	rails.multimesh.visible_instance_count=r
	stone.multimesh.visible_instance_count=s
	# Topshoofd, a different feature from the proposed southern dam.
	# The ground contact moves with the model's eastern shore.
	var w:=smoothstep(1779.,1780.,t)*(1.-smoothstep(1819.,1832.,t))*weight
	join_at=_bank(Vector2(1030.,-357.),Vector2.RIGHT,650.)
	var count:=0
	for i in 17:
		var a:=clampf(17.*w-i,0.,1.)
		if a<=.001:break
		var p:=join_at+Vector2((i+.5*a)*5.-1.,0.)
		_put(head,count,p,1.3*a,5.2*a,3.*a,9.)
		count+=1
		for side in [-1.,1.]:
			_put(head,count,p+Vector2(0,4.5*side),1.94*a,2.7*a,4.55*a,1.6)
			count+=1
	head.multimesh.visible_instance_count=count
