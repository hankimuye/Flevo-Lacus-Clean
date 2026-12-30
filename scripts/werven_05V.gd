extends "res://scripts/bouw_05N.gd"
## Keep the 05N footprints and roof sequence. The order in which roofs
## rise illustrates two settlement strips and the later filling of gaps.
## It assigns no observed date of construction to an individual footprint.
const DENSITY:=[[0,1580.],[17,1617.],[23,1656.],[50,1661.],[100,1789.],[100,1804.],[155,1831.]]
var order:=PackedFloat32Array()

func build(core:Dictionary)->ArrayMesh:
	var ranked:=[]
	order.resize(core.blocks.size())
	for i in core.blocks.size():
		var mid:=Vector2.ZERO
		for point in core.blocks[i]:mid+=_point(point)
		mid/=core.blocks[i].size()
		# The three isolated footprints near the shore belong to a
		# different stage from the older rows on the flank of the hill.
		if mid.y>85.:
			order[i]=1806.+clampf((mid.x-280.)*.12,0.,16.)
			continue
		var across:=mid.y-.30*(mid.x-180.)
		var band:=minf(absf(across+76.),absf(across-12.))
		var rank:=band+.14*absf(mid.x-164.)+.32*maxf(mid.x-289.,0.)
		ranked.append(Vector2(rank,i))
	ranked.sort()
	if ranked.size()!=DENSITY[-1][0]:return null
	var k:=1
	for j in ranked.size():
		while j>=DENSITY[k][0]:k+=1
		var a:Array=DENSITY[k-1]
		var b:Array=DENSITY[k]
		order[int(ranked[j].y)]=lerpf(a[1],b[1],float(j+1-a[0])/(b[0]-a[0]))
	return village(core,[])

func _home(ring:PackedVector2Array,_t:float)->void:
	super._home(ring,order[seq])

func _house(loop:PackedVector2Array,height:float,peak:float,roof:Color)->void:
	# The church site predates the church of 1786.
	if seq==order.size():when=Vector2(1660.,1.)
	super._house(loop,height,peak,roof)

func _tower(c:Vector2,h:float,r:float,side:Color,cap:Color)->void:
	if when.y>0.:when=Vector2(1786.,1.)
	elif when.y== -1.:when.x=1660.
	super._tower(c,h,r,side,cap)
