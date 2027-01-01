extends Control
## Animated travel vignettes. All coordinates are in the same 440 × 166
## frame. The story clock is the only time source, also while seeking.
const FRAME:=Vector2(440,166)
const INK:=Color("263b3c")
const LINEN:=Color("fff3d3")
const GOLD:=Color("edb255")
const RUST:=Color("a64d35")
const WOOD:=Color("814730")
const ROOF:=Color("3c5660")
const ROAD:=Color("ddbb78")
const GRASS:=Color("839457")
const LEAF:=Color("3c644e")
const SKIN:=Color("e5aa76")
const WATER:=Color("206574")

var _scene:=""
var _t:=0.
var _back:=false

func _ready()->void:
	mouse_filter=MOUSE_FILTER_IGNORE
	size=FRAME
	clip_contents=true

func toon(scene:String,tijd:float,terug:bool)->void:
	if scene==_scene and tijd==_t and terug==_back:return
	_scene=scene
	_t=tijd
	_back=terug
	queue_redraw()

func _at(x:=0.,y:=0.,s:=1.,flip:=false)->void:
	draw_set_transform(Vector2(x,y),0.,Vector2(-s if flip else s,s))

func _rect(x:float,y:float,w:float,h:float,ink:Color)->void:
	draw_rect(Rect2(x,y,w,h),ink)

func _points(xy:Array)->PackedVector2Array:
	var pts:=PackedVector2Array()
	pts.resize(xy.size()/2)
	for i in pts.size():pts[i]=Vector2(xy[i*2],xy[i*2+1])
	return pts

func _line(xy:Array,ink:=INK,width:=1.6)->void:
	draw_polyline(_points(xy),ink,width,true)

func _shape(xy:Array,ink:Color,edge:=0.)->void:
	var pts:=_points(xy)
	draw_colored_polygon(pts,ink)
	if edge>0.:
		pts.append(pts[0])
		draw_polyline(pts,INK,edge,true)

func _disc(x:float,y:float,r:float,ink:Color)->void:
	draw_circle(Vector2(x,y),r,ink,true,-1.,true)

func _sky()->void:
	_rect(0,0,440,166,Color("eed9ac"))
	_disc(342,43,33,Color("f6e2b4"))
	_disc(342,43,26,GOLD)
	for i in 3:
		var x:=fposmod(90.+i*167.+_t*1.6,570.)-65.
		var y:=19.+i*13.
		_disc(x,y,8,LINEN)
		_disc(x+11,y+2,6,LINEN)
		_shape([x-48,y+4,x+19,y+1,x+51,y+5,x-8,y+7],LINEN)
	for i in 3:
		var x:=fposmod(229.+i*19.+_t*6.,520.)-35.
		var y:=26.+(i%2)*7.+sin(_t+i)*2.
		var v:=y-3.+sin(_t*4.+i)*2.5
		_line([x-7,v,x-2,y-2,x,y,x+2,y-2,x+7,v],ROOF,1.3)

func _fields(x:float,water:bool)->void:
	# Two tiles per depth, with the far bank moving more slowly.
	for i in 2:
		_at(fposmod(x*.08,440.)-440.*i)
		_shape([0,72,48,62,81,66,103,63,149,67,228,52,289,63,322,62,355,69,390,63,440,72,440,120,0,120],Color("a7b490"))
		_shape([0,80,48,74,129,67,174,70,224,68,295,75,376,72,440,80,440,120,0,120],Color("778f75"))
	for i in 2:
		_at(fposmod(x*.29,440.)-440.*i)
		_shape([0,87,68,77,132,81,198,75,268,79,353,72,440,87,440,120,0,120],Color("c4be79"))
		_shape([0,89,80,82,147,90,221,88,283,81,354,85,440,89,440,120,0,120],GRASS)
		if water:
			_rect(0,92,440,8,LEAF)
			for k in 6:_disc(34.+k*12.,91.,5.+float(k%3)*1.8,LEAF)
	_at()
	if water:
		_rect(0,99,440,67,WATER)
		_rect(0,99,440,7,Color("639798"))
		_rect(0,106,440,12,Color("42838a"))
	else:
		_rect(0,102,440,64,GRASS)
		_shape([0,122,87,119,266,124,360,122,440,117,440,153,328,150,240,154,85,148,0,152],ROAD)
		_line([0,141,127,138,292,142,440,138],Color("c4945c"),2.5)
		for i in 18:
			var u:=fposmod(i*51.+x,490.)-30.
			_rect(u,123.+float(i*11%24),6.+float(i%7),1.3,Color("f5d894"))
		for i in 12:
			var u:=fposmod(i*71.+x*1.6,480.)-24.
			_line([u,163,u-5,153,u+3,161,u+6,150,u+7,160,u+13,154],LEAF,2.)
			_disc(u+10,156,2.,GOLD)

func _tree(x:float,y:float,s:float)->void:
	_at(x,y,s)
	_line([0,0,0,-29],WOOD,5.)
	_disc(0,-39,19,LEAF)
	_disc(10,-31,11,LEAF)
	_disc(-13,-31,12,LEAF)
	_disc(-9,-42,13,Color("628355"))
	_disc(2,-49,11,Color("77964f"))
	_line([-11,-33,0,-20,11,-38],INK,2.)
	_line([0,-41,0,-14],INK,2.4)

func _farm(x:float,y:float,s:float)->void:
	_at(x,y,s)
	_shape([0,0,0,-25,19,-49,40,-24,40,0],Color("e9cf9e"),1.4)
	_rect(39,-24,55,24,Color("c3996f"))
	for u in [3,20,37,55,73,93]:_rect(u,-26,2,26,WOOD)
	_line([0,-25,40,-25,40,-16,0,-16,0,-25,16,-16,20,-42,24,-16,39,-25],WOOD,1.7)
	_rect(13,-16,14,16,INK)
	_rect(45,-18,6,9,WOOD)
	_rect(79,-18,6,9,WOOD)
	_shape([19,-49,76,-49,100,-23,38,-23],WOOD,1.6)
	_shape([19,-50,76,-50,96,-28,36,-28],Color("bf8343"))
	_line([-4,-22,19,-51,40,-22],INK,3.)
	_line([22,-50,76,-50],GOLD,3.)

func _tower(x:float,y:float,s:float)->void:
	_at(x,y,s)
	_rect(-13,-65,26,66,Color("e4b782"))
	_rect(3,-65,10,66,Color("bc8866"))
	_rect(-14,-63,28,3,LINEN)
	_rect(-14,-44,28,3,LINEN)
	for k in [-8.,-2.,8.]:
		_disc(k,-55,2,INK)
		_rect(k-2,-55,4,8,INK)
	_rect(-7,-33,4,12,WOOD)
	_shape([-17,-64,0,-92,17,-64],ROOF,1.5)
	_shape([0,-92,17,-64,4,-64],INK)
	_line([0,-91,0,-102],INK,1.5)
	_line([-4,-98,4,-98],INK,1.5)

func _abbey()->void:
	_tree(409,109,1.55)
	_tree(365,104,1.)
	_tree(23,105,1.1)
	_tower(201,105,.93)
	_at()
	_rect(100,58,185,48,Color("e9bd89"))
	_shape([97,58,118,36,250,36,290,58],ROOF,1.8)
	_rect(210,58,76,5,LINEN)
	for x in [222,237,252,267]:
		_disc(x,72,4,WOOD)
		_rect(x-4,72,8,13,WOOD)
	_rect(78,48,91,62,Color("c48f69"))
	_shape([74,50,123,24,173,50],ROOF,1.6)
	_rect(79,50,89,4,LINEN)
	for x in [112,124,136]:
		_disc(x,65,4,INK)
		_rect(x-4,65,8,12,INK)
	_tower(91,113,1.06)
	_tower(156,113,1.06)
	_at()
	_shape([0,91,308,91,321,111,0,116],Color("cfa074"))
	_rect(0,88,309,5,WOOD)
	_rect(0,93,309,2,LINEN)
	_rect(100,85,48,30,Color("e6c499"))
	_disc(124,92,16,Color("e6c499"))
	_disc(124,95,13,INK)
	_rect(111,95,26,20,INK)
	_shape([112,115,137,115,186,125,104,129],ROAD)
	for i in 9:
		_disc(201+i*15,112,7+i%4*2,LEAF)
		_disc(198+i*15,108,5+i%3*2,GRASS)

# Feet at the origin. The travelling official wears the same mantle
# and shoulder bag on land and aboard the ship.
func _traveller(x:float,y:float,s:float,flip:bool,step:=0.)->void:
	_at(x,y,s,flip)
	for leg in [-1.,1.]:
		var foot:float=leg*(3.+7.*sin(step))
		var h:=minf(0.,-leg*cos(step)*4.)
		_line([leg*3,-19,foot,h-2,foot+5,h-2],INK,4.)
	var bob:=cos(2.*step)*1.
	_at(x,y+bob*s,s,flip)
	_shape([-6,-42,6,-42,12,-14,5,-12,-15,-15],ROOF,1.8)
	_shape([-10,-19,9,-18,10,-15,-12,-16],GOLD)
	_disc(1,-47,6.5,SKIN)
	_shape([-8,-42,-6,-53,-2,-56,6,-55,9,-51,2,-51,1,-44,7,-42,-10,-37],RUST,1.3)
	_line([-5,-42,6,-27],GOLD,2.)
	_rect(1,-30,10,9,WOOD)
	_line([1,-30,6,-26,11,-30],GOLD,1.3)
	_line([6,-39,8,-33,15,-36],INK,4.6)
	_line([17,-47,15,-2],WOOD,2.3)
	_disc(16,-36,2.7,SKIN)

func _wheel(x:float,y:float,turn:float)->void:
	_disc(x,y,15,INK)
	_disc(x,y,13,WOOD)
	_disc(x,y,11,ROAD)
	for i in 4:
		var r:=Vector2.from_angle(turn+i*PI*.25)*12.
		_line([x-r.x,y-r.y,x+r.x,y+r.y],WOOD,1.7)
	_disc(x,y,4.,INK)
	_disc(x,y,2.5,GOLD)

# Wagon origin on the road, facing right. Animated knees are offset
# diagonally. Wheel angle follows distance on the moving road.
func _cart(x:float,y:float,s:float,flip:bool,distance:float)->void:
	var gait:=distance/8.
	_at(x,y,s,flip)
	for i in 4:
		var fore:=i%2==0
		var knee:=gait+i*PI*.5
		var a:float=(153. if fore else 112.)+2.*i
		var b:=a+cos(knee)*10.
		var h:=minf(0.,sin(knee)*8.)
		var tone:=WOOD if i>=2 else INK
		_line([a,-37,a+(6. if fore else -6.)+sin(knee)*4.,-19+h*.6,b,h-3],tone,5.5)
		_line([b-2,h-2,b+5,h-2],INK,4.)
	var bob:=sin(gait*2.)*s*1.1
	_at(x,y+bob,s,flip)
	_shape([110,-52,101,-50,96,-44,91,-30,87,-23+sin(gait)*4,97,-25,101,-34,110,-42],INK)
	_shape([104,-43,106,-50,116,-55,142,-53,155,-57,169,-75,181,-73,188,-63,196,-54,192,-48,177,-54,173,-58,166,-41,160,-31,144,-32,122,-35,111,-32],Color("a05a36"),1.8)
	_shape([142,-53,153,-63,164,-73,175,-76,179,-84,181,-72,173,-71,162,-61,155,-50],INK)
	_disc(182,-65,1.8,INK)
	_line([176,-71,190,-51,195,-57],GOLD,2.2)
	_line([164,-63,151,-47,152,-34],INK,5.)
	_line([164,-63,151,-47,152,-34],GOLD,1.7)
	_line([185,-54,141,-49,88,-48],INK,1.4)
	_at(x,y,s,flip)
	_line([56,-23,151,-41],WOOD,5.)
	_line([57,-25,152,-43],GOLD,1.4)
	_disc(18,-42,10,GRASS)
	if _scene=="wagen":
		# The passenger keeps his staff and russet hood.
		_shape([24,-35,31,-60,42,-60,48,-36],ROOF,1.4)
		_disc(38,-65,6,SKIN)
		_shape([26,-55,31,-71,40,-73,46,-68,37,-68,35,-61,41,-59],RUST,1.3)
		_line([30,-55,41,-42],GOLD,2.)
		_line([37,-55,44,-49,51,-51],INK,4.)
		_line([52,-62,49,-36],WOOD,2.)
		_disc(51,-51,2.4,SKIN)
	else:
		_disc(36,-44,12,LINEN)
		_line([29,-54,38,-55,42,-61],WOOD,2.)
	_disc(71,-64,6,SKIN)
	_shape([62,-64,65,-71,73,-72,79,-67],RUST,1.)
	_shape([65,-58,74,-58,80,-43,86,-42,90,-28,84,-28,78,-36,59,-37],ROOF,1.6)
	_line([71,-56,78,-47,89,-49],INK,5.)
	_disc(89,-49,2.7,SKIN)
	_shape([0,-40,82,-40,76,-18,7,-18],WOOD,2.)
	for i in 3:_line([3+i*2,-37+i*6,79-i*2,-37+i*6],Color("c28249"),3.2)
	_line([13,-42,17,-20,64,-20,69,-42],INK,3.)
	_wheel(20,-15,distance/15.)
	_wheel(66,-15,distance/15.)

func _boat(x:float,y:float,s:float)->void:
	y+=sin(_t*1.9)*1.6
	if _scene=="schip":
		_traveller(x+(-30. if _back else 30.)*s,y-22.*s,.69*s,_back)
	_at(x,y,s,_back and _scene=="schip")
	_line([80,-110,80,-11],INK,5.)
	_line([80,-109,80,-17],Color("b47546"),2.)
	var flag:=sin(_t*4.)*2.
	_shape([80,-108,65,-107,46,-111+flag,53,-104+flag,46,-99+flag,80,-100],RUST)
	_line([5,-31,80,-94,165,-28],INK,1.6)
	_line([31,-93,17,-29],INK,1.2)
	_line([127,-93,149,-26],INK,1.2)
	_line([25,-94,132,-94],WOOD,4.)
	# Rounded belly of the square sail.
	var billow:=sin(_t*2.7)*1.7
	_shape([32,-93,126,-93,137+billow,-75,141+billow,-55,135,-34,113,-38,75,-40,43,-35,48,-53,45+billow,-74],LINEN,1.5)
	for k in [42,104]:
		_shape([k,-92,k+9,-92,k+19+billow,-72,k+22,-52,k+19,-39,k+10,-39,k+13,-53,k+10+billow,-72],Color("d88147"))
	_line([10,-32,155,-32],WOOD,3.)
	_shape([-2,-40,21,-31,50,-26,103,-25,141,-28,173,-42,158,-15,139,-2,32,-2,16,-14],WOOD,2.)
	_line([4,-34,24,-27,62,-21,112,-21,148,-26,168,-35],GOLD,3.)
	_line([14,-21,49,-15,133,-15,157,-22],INK,1.7)
	_line([22,-12,50,-9,127,-9,150,-12],Color("bf784d"),2.)
	_line([0,-42,19,-13],INK,4.)
	_line([155,-13,175,-46],INK,4.)

func _waves(top:int,bottom:int,scroll:float)->void:
	_at()
	for i in 32:
		var u:=fposmod(119.*i+scroll,492.)-43.
		var v:=top+(i*17)%(bottom-top)+sin(i+_t*2.)*1.8
		_rect(u,v,7.+(i*7)%29,1.6,Color("98c3b9") if i%3 else Color("4a9095"))

func _quay()->void:
	_farm(8,101,1.14)
	_tree(160,105,.93)
	_at()
	_shape([0,105,149,105,211,113,211,166,0,166],ROAD)
	_cart(5,124,.74,false,0.)
	_boat(257,139,.98)
	_at()
	_rect(0,127,226,40,WOOD)
	for i in 4:_line([0,130+8*i,225,130+8*i],Color("ad764a"),4.)
	for u in [24,96,173,218]:
		_rect(u-5,118,10,48,INK)
		_rect(u-3,118,4,48,WOOD)
		_rect(u-6,117,12,4,GOLD)
	_line([203,125,287,110],INK,7.)
	_line([203,123,287,108],ROAD,4.)
	# On the way home, the waterside view follows a sailing shot.
	var f:=clampf((_t-.55)/(7.5 if _back else 13.),0.,1.)
	if _back:f=1.-f
	var x:=lerpf(117.,284.,f)
	_traveller(x,126.-maxf(0.,x-203.)*.18,.85,_back,f*TAU*6.)
	_at()
	_line([285,141,365,140,396,141],LINEN,2.)

func _draw()->void:
	_sky()
	var sign_dir:=1. if _back else -1.
	match _scene:
		"abdij":
			_fields(0.,false)
			_abbey()
			var f:=clampf(_t/16.,0.,1.)
			if _back:f=1.-f
			_traveller(124.+262.*f,116.+22.*smoothstep(0.,.4,f),.63+.62*smoothstep(0.,.4,f),_back,f*TAU*8.)
		"wagen":
			var dx:=sign_dir*_t*41.
			_fields(dx,false)
			_tree(fposmod(112.+dx*.47,560.)-50.,106.,1.48)
			_tree(fposmod(158.+dx*.47,560.)-50.,106.,.98)
			_farm(fposmod(459.+dx*.47,600.)-118.,102.,1.14)
			var x:=123.+22.*sin(_t*.26-1.6)
			_cart(440.-x if _back else x,141.,1.,_back,absf(dx))
		"schip":
			var dx:=sign_dir*_t*27.
			_fields(dx,true)
			_waves(104,141,dx)
			var x:=130.+62.*sin(_t*.22-1.6)
			_boat(440.-x if _back else x,144.,1.15)
			_waves(145,166,dx*1.25)
			_line([x,144,x+132,143,x+169,141] if not _back else [440-x,144,308-x,143,271-x,141],LINEN,2.)
		"werf":
			_fields(0.,true)
			_waves(106,166,-_t*4.)
			_quay()
	_at()
