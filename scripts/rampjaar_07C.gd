extends Control
## A North Sea fishing vessel and a room on Urk. Both are illustrations,
## with no attempt to identify a specific boat or family home.
const FRAME:=Vector2(820,320)
var binnen:=false
var t:=0.

func _ready()->void:
	mouse_filter=MOUSE_FILTER_IGNORE
	size=FRAME
	clip_contents=true

func toon(home:bool,seconds:float)->void:
	binnen=home
	t=seconds
	queue_redraw()

func _draw()->void:
	if binnen:_room()
	else:_sea()

func _shape(xy:Array,ink:Color)->void:
	var path:=PackedVector2Array()
	for i in range(0,xy.size(),2):path.append(Vector2(xy[i],xy[i+1]))
	draw_colored_polygon(path,ink)

func _line(xy:Array,ink:Color,width:=1.)->void:
	var path:=PackedVector2Array()
	for i in range(0,xy.size(),2):path.append(Vector2(xy[i],xy[i+1]))
	draw_polyline(path,ink,width,true)

func _rect(x:float,y:float,w:float,h:float,ink:Color)->void:
	draw_rect(Rect2(x,y,w,h),ink)

func _sky(start:Color,end:Color,depth:float)->void:
	for i in 48:
		_rect(0.,i*depth/48.,820.,depth/48.+1.,start.lerp(end,i/47.))

func _swell(x:float,layer:int)->float:
	var k:=x/(16.+layer*6.)-t*(2.5-.16*layer)+layer*2.7
	return (3.+3.7*layer)*(sin(k)+.3*sin(2.*k+.86)+.28*sin(k*.58+1.6*layer))

func _waterline(x:float,layer:int)->float:
	return [153.,162.,177.,201.,232.,271.,313.][layer]+_swell(x,layer)

func _breakers(layer:int)->void:
	var tones:=[Color("68868d"),Color("516f7a"),Color("395866"),Color("214452"),Color("153441"),Color("102835"),Color("0c1d2b")]
	var edge:=PackedVector2Array()
	for x in range(-10,841,5):
		edge.append(Vector2(x,_waterline(x,layer)))
	var water:=edge.duplicate()
	water.append_array(PackedVector2Array([Vector2(840,390),Vector2(-10,390)]))
	draw_colored_polygon(water,tones[layer])
	draw_polyline(edge,Color("98c3c6a9"),1.1+.2*layer,true)
	# Foam rides the crests. Only the peaks catch the faint light.
	var span:=16.+layer*6.
	for n in range(-1,12):
		var x:=fposmod((n*TAU+4.8-layer*2.7+t*(2.5-.16*layer))*span,span*TAU*13.)-span*TAU
		if x< -130. or x>935.:continue
		var y:=_waterline(x,layer)
		var a:=.46+.16*sin(n*14.+t*3.)
		var h:=2.+layer*1.35
		_shape([x-span,y+h,x-.42*span,y-h*.45,x,y-h*.4,x+span*.43,y-h,
			x+.86*span,y-h*.33,x+span*.4,y,x+1.24*span,y+h*1.2,
			x+.55*span,y+h*.63,x,y+h*.24],Color(.75,.9,.88,a))
		if layer>1:
			_line([x-span*.6,y+h*2.,x+span*.25,y+1.2*h,x+span*.9,y+h*2.],
				Color("77babb66"),1.7)
			for j in 5:
				var p:=fposmod(t*1.35+j*.21+float(n)*.71,1.)
				var dot:=Vector2(x+span*p*1.45,y-h*(.7+sin(PI*p)*(1.+.4*(j%3))))
				draw_circle(dot,1.+float(j%3)*.65,Color(.78,.89,.85,.85*(1.-p)))

func _boat(x:float,layer:int,s:float)->void:
	var h:=_waterline(x,layer)
	var angle:=atan2(_waterline(x+37.*s,layer)-_waterline(x-37.*s,layer),74.*s)
	draw_set_transform(Vector2(x,h-2.*s),angle*.61,Vector2.ONE*s)
	var wood:=Color("15222a")
	var canvas:=Color("8b6251")
	var rim:=Color("e1ae76")
	# Low, reefed sail, a high stem, a broad leeboard and an unnumbered hull.
	_line([20,-5,19,-144],wood,5.)
	_line([19,-139,122,-30,18,-116,-105,-17],wood,1.65)
	_line([18,-123,-76,-14],wood,1.)
	_line([19,-93,-43,-107],wood,4.)
	_line([18,-28,-99,-31],wood,5.)
	_shape([-39,-105,16,-92,16,-31,-95,-34,-78,-44,-63,-65],canvas)
	_shape([-39,-105,-54,-76,-81,-42,-95,-34,-65,-43,-46,-70],Color("b78b6b"))
	_shape([-48,-62,-6,-83,16,-92,16,-32,-86,-34,-45,-41,-6,-64],Color("654f48"))
	_line([-38,-104,16,-92,16,-32,-93,-34],Color("c79974"),2.)
	_line([31,-113,57,-31,124,-30],wood,1.5)
	_shape([30,-111,48,-49,55,-32,116,-32],Color("ae8970"))
	_shape([31,-110,66,-47,116,-32,62,-34],Color("87675a"))
	_line([37,-95,54,-58,78,-46],Color("d4ac8e"),1.3)
	_line([118,-31,146,-40],wood,5.)
	_shape([-115,-15,-69,-10,-6,-10,49,-14,101,-28,126,-42,113,-9,84,12,-86,15,-107,2],wood)
	_shape([-110,-10,-64,-2,7,-4,68,-13,110,-27,94,-8,55,2,-52,10,-97,1],Color("523b32"))
	_line([-114,-14,-65,-8,3,-9,52,-14,101,-27,125,-41],rim,2.7)
	_line([-109,-10,-72,-5,-6,-5,51,-11,94,-21],Color("b67242"),2.1)
	_line([126,-43,114,-8],wood,6.)
	_shape([-112,-13,-130,-14,-129,7,-108,10],wood)
	_shape([-54,-12,-49,-20,-9,-18,0,-10],wood)
	_shape([4,-8,30,-13,29,6,18,16,6,15,0,3],Color("0c1a21"))
	_line([5,-6,26,-11,27,6],Color("9e7048"),2.)
	if layer>=3:
		draw_circle(Vector2(-70,-18),10.,Color("ffd28021"))
		draw_circle(Vector2(-70,-18),3.,Color("ffe5a2"))
	draw_set_transform(Vector2.ZERO)

func _sea()->void:
	_sky(Color("142231"),Color("a7b2ae"),168.)
	_shape([0,5,217,27,281,50,522,62,584,85,820,87,820,119,606,106,
		370,101,171,66,280,88,0,61],Color("354958"))
	_shape([0,0,820,0,820,45,675,51,814,74,581,62,436,45,302,42,200,27,0,18],Color("172735"))
	_shape([0,62,160,91,254,97,312,115,153,100,0,91],Color("617583"))
	_shape([820,98,638,101,528,115,570,123,734,115,820,139],Color("70828b"))
	_shape([122,137,313,126,361,129,509,121,422,132,278,136,188,144],Color("c6cac0"))
	_shape([0,105,234,124,165,127,30,123,0,130],Color("465c69"))
	for layer in 7:
		if layer==1:_boat(652.+t*1.35,1,.31)
		if layer==3:_boat(363.+t*2.5+sin(t*.6)*6.,3,1.04)
		_breakers(layer)
	for i in 152:
		var speed:=.75+.13*(i%4)
		var x:=fposmod(i*193.1+t*251.*speed,900.)-54.
		var y:=fposmod(i*83.1+t*126.*speed,376.)-42.
		var length:=10.+(i%5)*7.
		draw_line(Vector2(x,y),Vector2(x+length,y+length*.50),Color("cde4e52f"),1.25,true)

func _window()->void:
	_sky(Color("7899a1"),Color("eed4a7"),121.)
	_shape([220,52,325,63,427,62,326,68,205,61],Color("f0dfc7"))
	_shape([373,85,503,71,583,68,631,80,487,80],Color("f7e6cc"))
	_shape([201,93,305,96,454,108,308,103],Color("f7e6cc"))
	draw_circle(Vector2(501,113),39.,Color("ffefbb63"))
	draw_circle(Vector2(501,113),24.,Color("fff5cf"))
	_rect(0,120,820,95,Color("78999b"))
	for i in 12:
		var y:=122.+i*5.7
		var m:=504.+sin(i*1.71+t*.9)*8.
		var w:=32.-i*.9+9.*cos(i+t*1.2)
		_shape([m-w,y,m+w,y,m+w*.6,y+1.6,m-w*1.2,y+2.7],Color("fbe4b379"))
		for j in 4:
			var x:=231.+fposmod(i*43.+82.*j+t*(4.+.6*j),379.)
			draw_line(Vector2(x,y+3),Vector2(x+16.+7.*j,y+3),Color("345d6b66"),1.7)
	_shape([200,139,246,136,250,146,304,145,339,151,341,201,200,201],Color("405b61"))
	_shape([620,128,575,133,550,140,549,142,498,151,423,162,405,201,650,201],Color("415e60"))
	_line([419,161,500,151,552,142],Color("927e57"),3.)
	for i in 12:
		var x:=419.+i*13.
		_line([x,166.-1.9*i,x,157.-1.9*i],Color("2b4342"),2.6)
	var rim:=Color("362d28")
	_rect(0,0,234,320,Color("46352d"))
	_rect(594,0,226,320,Color("422f29"))
	_rect(0,193,820,127,Color("352828"))
	for x in [9.,61.,113.,165.,614.,670.,726.,782.]:
		_rect(x,0,4,270,Color("281f21"))
		_rect(x+4,0,2,270,Color("795440"))
		_rect(x+7,0,17,270,Color("ffffff06"))
	_rect(0,0,820,16,Color("211d21"))
	_rect(209,10,410,15,rim)
	_rect(216,24,396,4,Color("aa8055"))
	for x in [213,584]:
		_rect(x,18,26,185,rim)
		_rect(x+5,23,11,175,Color("745236"))
		_rect(x+18,20,2,175,Color("a6825f"))
	for x in [354,471]:
		_rect(x,25,7,170,rim)
		_rect(x+7,26,2,168,Color("c69f6c"))
	_rect(236,85,354,6,rim)
	_rect(239,91,345,2,Color("c59f70"))
	_rect(201,192,422,13,Color("231e22"))
	_rect(202,189,420,4,Color("c59963"))
	_shape([235,28,246,28,283,187,269,187],Color("fff3d725"))
	_shape([485,28,505,28,563,187,537,187],Color("fff3d71b"))
	# A gathered curtain and the diagonal shaft of light on the boards.
	_shape([578,26,609,26,618,181,566,181,577,132,588,101],Color("ab8964"))
	_shape([573,24,595,24,600,108,585,176,565,180,582,102],Color("dac299"))
	_line([583,26,592,105,574,176],Color("fff5cd"),3.)
	_shape([215,205,337,205,198,311,0,311],Color("c3844535"))
	_shape([412,205,601,205,642,320,410,320],Color("9e6d4532"))
	_rect(0,264,820,56,Color("211d20"))
	_shape([256,264,542,264,669,320,84,320],Color("674736"))
	for y in [278.,301.]:_rect(0,y,820,3,Color("2c2021"))

func _furniture()->void:
	var oak:=Color("251e20")
	var light:=Color("b67a46")
	# The unoccupied chair on the far side of the table.
	for x in [121.,206.]:
		_rect(x,138,12,168,oak)
		_rect(x+9,138,3,147,light)
		draw_circle(Vector2(x+6,137),8.,oak)
		draw_circle(Vector2(x+9,135),3.,light)
	for y in [148.,174.,200.]:
		_rect(131,y,76,13,oak)
		_rect(133,y,73,3,light)
	_rect(121,242,141,16,oak)
	_rect(123,242,139,4,light)
	_rect(250,248,11,63,oak)
	_shape([-20,217,180,217,251,238,-20,238],Color("a0663f"))
	_rect(-20,237,270,23,Color("312324"))
	_rect(-20,236,270,5,light)
	_rect(197,260,32,60,Color("251d1f"))
	_rect(221,260,6,60,Color("614232"))
	_shape([108,206,151,206,146,218,139,222,119,222,113,216],Color("cec3a1"))
	_line([150,207,158,208,156,215,146,215],Color("dfd2ad"),3.)
	_rect(110,208,40,4,Color("547477"))
	var flicker:=sin(t*3.)+cos(t*6.7)*.4
	for j in 7:draw_circle(Vector2(55,164),92.-11.*j+flicker,Color("ffbd5b0a"))
	_rect(48,175,14,40,Color("ecce96"))
	_rect(44,211,22,10,Color("533726"))
	_rect(33,221,44,4,Color("d4a756"))
	_shape([55,150+flicker*2,61,165,57,173,51,172,49,164],Color("ffb747"))
	draw_circle(Vector2(55,166),4.,Color("fff4bf"))

func _at_the_window()->void:
	# A woman looking out over the Zuiderzee. Her gaze will be echoed
	# by the bronze figure many years later.
	var dress:=Color("19232a")
	_shape([345,131,359,126,361,115,390,110,391,125,405,132,417,147,431,182,414,192,
		398,166,404,198,436,288,419,299,342,299,308,289,336,198,333,171,323,193,
		297,189,321,143],dress)
	_shape([345,179,357,191,326,284,316,285],Color("364147"))
	_shape([393,173,400,177,432,286,409,290,400,233],Color("465157"))
	_shape([357,202,362,202,345,285,366,292,330,289],Color("2e393e"))
	_shape([372,202,375,208,384,287,374,284],Color("303a40"))
	_shape([396,136,406,139,431,182,416,186],Color("465258"))
	_line([402,131,413,142,433,182,420,188],Color("d7ac76"),2.4)
	_line([320,145,300,184,317,187],Color("67635b"),2.)
	_line([337,188,369,192,401,188],Color("907960"),5.)
	_shape([341,134,355,126,392,126,407,136,394,162,353,162],Color("754a3b"))
	_line([339,134,352,165,395,165,407,135],Color("cab98e"),2.7)
	_shape([351,115,352,91,362,79,383,77,399,86,400,98,405,107,399,108,396,119,388,122,355,124],Color("b47751"))
	_shape([348,117,344,100,348,85,372,77,394,83,398,96,390,106,389,126,362,132],Color("342622"))
	_shape([341,101,346,84,358,76,380,75,395,80,402,90,387,87,381,107,382,121,
		357,123,340,115],Color("e4ddc5"))
	_shape([342,101,364,91,383,88,372,117,351,113],Color("afa99c"))
	_line([346,87,369,79,392,82,399,88],Color("fff5da"),3.)
	_line([383,86,382,114,393,127],Color("fff3c8"),3.)
	draw_circle(Vector2(397,111),3.,Color("f4c463"))

func _cradle()->void:
	# Hand-built wooden cradle, blanket and runners in the foreground.
	var wood:=Color("6e412d")
	var rim:=Color("d29558")
	for x in [496.,627.]:
		_line([x-26,289,x-17,299,x+14,305,x+43,305,x+65,299,x+75,289],Color("241d1d"),9.)
		_line([x-26,286,x-14,296,x+15,301,x+44,301,x+66,294],rim,2.)
	_shape([469,228,644,215,707,237,695,286,510,290,478,280],wood)
	_shape([474,226,506,213,542,224,617,218,651,211,674,228,646,245,518,258],Color("e6d9bb"))
	_shape([481,221,508,212,532,220,512,225,484,226],Color("fff1d2"))
	_shape([471,225,521,240,535,294,479,282],Color("966340"))
	_shape([520,240,709,231,693,287,534,295],Color("58382b"))
	_line([470,224,520,240,710,230],rim,5.)
	for i in 3:_line([526+i*3,253+i*15,700-i*3,244+i*15],Color("93593b"),2.)
	for x in [537.,675.]:
		_shape([x,236,x+13,236,x+10,291,x,291],wood)
		draw_circle(Vector2(x+6,244),2.,rim)
	_shape([548,227,591,222,608,238,605,275,593,271,582,277,566,272,567,239],Color("91a6a0"))
	_line([565,238,609,235],Color("e2d5a5"),4.)
	_line([568,264,581,269,592,265,607,269],Color("425e66"),4.)
	_line([581,240,581,264],Color("b7c8b7"),4.)

func _room()->void:
	_window()
	_furniture()
	_at_the_window()
	_cradle()
