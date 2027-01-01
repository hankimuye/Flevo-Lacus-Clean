extends SceneTree
## Inspect the geometry of the same individual parts used by dorp_06S.
const Fort=preload("res://scripts/bakens_06O.gd")
const Bethel=preload("res://scripts/bethel_06S.gd")
var failures:=0

func check(ok:bool,label:String)->void:
	if ok:return
	failures+=1
	push_error(label)

func inspect(part:ArrayMesh,label:String)->PackedVector3Array:
	check(part!=null and part.get_surface_count()==1,label+" in one draw")
	if part==null or part.get_surface_count()!=1:return PackedVector3Array()
	var arrays:=part.surface_get_arrays(0)
	var pts:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var colors:PackedColorArray=arrays[Mesh.ARRAY_COLOR]
	var valid:=not pts.is_empty() and pts.size()%3==0 and pts.size()==colors.size()
	for i in range(0,pts.size(),3):
		var normal:=(pts[i+1]-pts[i]).cross(pts[i+2]-pts[i])
		valid=valid and normal.is_finite() and normal.length_squared()>0.
	check(valid,label+" has complete, nondegenerate triangles with baked colours")
	return pts

func circle(pts:PackedVector3Array)->bool:
	var rim:=0
	for p in pts:
		if p.z< -19.70 and absf(Vector2(p.x,p.y-9.93).length()-2.56)<.01:rim+=1
	return rim>=24

func _initialize()->void:
	var keep:=Fort.keep()
	var fort:=inspect(keep,"Sterkte")
	var bounds:=keep.get_aabb()
	check(bounds.position.y<0. and bounds.end.y>.35 and bounds.end.y<.39,"Embedded foundation at map scale")
	check(bounds.position.x< -.19 and bounds.end.x<.18,"Entrance stairs to the west")
	var gallery:=false
	for p in fort:
		if p.y>.19 and p.y<.22 and p.z>.13:gallery=true
	check(gallery,"Raised shutters project beyond the gallery")
	check(Bethel.build(0,Bethel.REAR)==null and Bethel.build(1,Bethel.TURRET)==null,"No premature additions")
	var hall:=Bethel.build(0,Bethel.HALL)
	var rear:=Bethel.build(1,Bethel.REAR)
	var early:=Bethel.build(2,Bethel.TURRET)
	var nave:=Bethel.build(3,Bethel.HALL)
	var late:=Bethel.build(4,Bethel.TURRET)
	var modern:=Bethel.build(5,Bethel.HALL)
	var original:=inspect(hall,"1851 hall")
	var annex:=inspect(rear,"1867 consistory")
	inspect(early,"1870 turret")
	var before:=inspect(nave,"1885 nave")
	var tower:=inspect(late,"1910 steeple")
	var after:=inspect(modern,"1951 glazing")
	check(hall.get_aabb().size.x<nave.get_aabb().size.x,"1885 nave is wider")
	for wall in [original,before]:
		var aligned:=false
		for p:Vector3 in wall:
			if is_equal_approx(p.y,.58) and is_equal_approx(p.z,8.):aligned=true
		check(aligned,"Rear wall meets the consistory")
	check(early.get_aabb().end.y<late.get_aabb().end.y and rear.get_aabb().end.y>late.get_aabb().position.y,"Taller spire still anchored in the rear roof")
	check(not circle(before) and circle(after),"Round window only after the 1951 alteration")
	check(tower.size()+annex.size()+after.size()<18000,"Completed church stays under 6000 triangles")
	print("Sterkte and Bethelkerk 07C: %d and %d vertices, %d failed"%[fort.size(),tower.size()+annex.size()+after.size(),failures])
	quit(1 if failures else 0)
