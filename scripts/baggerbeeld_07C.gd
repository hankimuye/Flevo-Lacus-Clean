extends "res://scripts/keulen_beeld_07C.gd"
## Side section, with the discharge chute and adjacent barge folded into
## the picture plane. The same bucket scoops, lifts, tips and returns.
const HEAD:=Vector2(360,80)
const FOOT:=Vector2(669,301)
const RADIUS:=22.
const COUNT:=18
const CYCLE:=9.6
const NAVY:=Color("123441")
const PALE:=Color("ffefcb")
const GLOW:=Color("ffc652")
const METAL:=Color("567784")
const CLAY:=Color("b36835")
const TILL:=Color("e3984d")
const TEAL:=Color("27706e")
const OXIDE:=Color("ad492e")
var _up:=(HEAD-FOOT).normalized()
var _length:=FOOT.distance_to(HEAD)
var _arc:=PI*RADIUS
var _span:=2.*(_length+_arc)

func _ready()->void:
	mouse_filter=MOUSE_FILTER_IGNORE
	size=Vector2(820,384)
	clip_contents=true

# Distance along the closed track. +X in the bucket frame is the cutting
# direction. +Y points away from the ladder, including around both wheels.
func distance_at(seconds:float)->float:
	return (seconds-3.85)*_span/CYCLE

func pose(distance:float)->Transform2D:
	var d:=fposmod(distance,_span)
	var normal:=Vector2(-_up.y,_up.x)
	var a:=_up.angle()
	if d<_length:return Transform2D(a,FOOT+normal*RADIUS+_up*d)
	d-=_length
	if d<_arc:
		var turn:=-d/RADIUS
		return Transform2D(a+turn,HEAD+normal.rotated(turn)*RADIUS)
	d-=_arc
	if d<_length:return Transform2D(a-PI,HEAD-normal*RADIUS-_up*d)
	var bend:=-(d-_length)/RADIUS
	return Transform2D(a-PI+bend,FOOT-normal.rotated(bend)*RADIUS)

func tipped_at()->float:
	# The mouth points down as it passes the left side of the upper wheel.
	return _length+(_up.angle()+PI*1.5)*RADIUS

func load_at(distance:float)->float:
	var d:=fposmod(distance+_arc,_span)-_arc
	return smoothstep(-.82*_arc,-.26*_arc,d)*(1.-smoothstep(tipped_at()-8.,tipped_at()+7.,d))

func _landscape()->void:
	_rect(0,0,820,207,Color("f8eaca"))
	_rect(0,0,820,72,Color("f6e5c4"))
	_disc(751,60,35,Color("f7ce80"))
	_disc(751,60,28,Color("efb752"))
	for i in 3:
		var x:=fposmod(90.+i*317.+_t*1.7,970.)-75.
		var y:=58.+i*29.
		_disc(x,y,11.,LINEN)
		_disc(x+15,y+2,8.,LINEN)
		_shape([x-51,y+5,x-8,y+1,x+26,y,x+56,y+6,x+22,y+7],LINEN)
	for i in 4:
		var x:=665.+(i%2)*37.+_t*3.+i*8.
		var y:=85.+i*11.+sin(_t+i)*2.
		var wing:=sin(_t*3.+i*1.4)*3.
		_line([x-7,y-2+wing,x,y,x+7,y-3+wing],METAL,1.8)
	# The island on the horizon provides a scale reference, not a survey.
	_shape([0,154,52,148,72,153,131,159,202,162,315,175,750,171,820,166,820,207,0,207],Color("96a790"))
	for i in 13:
		var x:=i*13.+1.
		var y:=149.+i*1.3+3.*sin(i)
		_rect(x,y,12,11,Color("e6cd96") if i%2 else Color("8c9482"))
		_shape([x-2,y,x+4,y-6,x+11,y-6,x+14,y],Color("a66c51"))
	_shape([47,151,51,113,60,113,64,151],PALE)
	_rect(48,112,15,3,METAL)
	_rect(51,105,9,7,METAL)
	_shape([48,105,55,99,63,105],OXIDE)
	_rect(53,107,5,4,GLOW)
	_rect(0,172,820,212,Color("699eaa"))
	_rect(0,203,820,181,Color("247582"))
	_rect(0,245,820,139,Color("216875"))
	_rect(0,292,820,92,Color("1e5b69"))
	for i in 72:
		var x:=fposmod(i*187.+i*i*31.+_t*(5.+i%3),870.)-25.
		var y:=175.+fposmod(i*43.1,146.)
		_line([x,y,x+8,y-1.6,x+16,y,x+24,y-1.1],Color("b1e6d460"),1.6)

func _bottom()->void:
	_shape([0,304,87,308,156,306,259,315,360,313,474,325,602,328,643,341,674,341,703,318,731,307,820,300,820,384,0,384],Color("926144"),2.)
	_shape([0,304,87,308,156,306,259,315,360,313,474,325,602,328,643,341,674,341,703,318,731,307,820,300,820,316,752,319,706,329,679,352,641,352,593,339,498,339,374,327,260,329,128,321,0,322],Color("c68a50"))
	_shape([0,359,78,346,180,345,277,353,422,348,524,362,611,360,689,372,734,355,820,346,820,384,0,384],Color("714c3b"))
	for i in 54:
		var x:=(i*93+i*i*41+37)%820
		var y:=322.+(i*47+i*i*11)%59
		if x>375 and y<350:continue
		_disc(x,y,1.6+(i%3),Color("dda767") if i%3 else WOOD)
	for i in 16:
		var stage:=fposmod(_t*1.75+i*.379,1.)
		var x:=680.+i%5*4.+stage*23.
		var y:=326.-stage*(19.+i%4*9.)-i%5*3.
		_disc(x,y,(1.-stage)*5.,Color(TILL,.77*(1.-stage)))

func _ship()->void:
	# Raked funnel, steam cabin and the two steel gantries.
	for i in 6:
		var s:=fposmod(_t*.45+i/6.,1.)
		_disc(277.-s*58.,88.-s*44.+2.*sin(s*16.),5.+s*9.,Color(ROOF,.28*(1.-s)))
	_shape([275,167,267,88,286,88,293,167],NAVY)
	_shape([269,108,288,108,289,118,270,118],OXIDE)
	_rect(265,85,23,5,METAL)
	_rect(264,137,100,42,TEAL)
	_rect(260,132,108,6,NAVY)
	for i in 4:
		_rect(268+i*22,144,16,19,PALE)
		_rect(270+i*22,146,12,15,METAL)
	# A split bow gives the ladder room to pass through the hull.
	_shape([255,174,600,174,586,221,281,221,266,205],NAVY,2.)
	_shape([267,205,590,205,586,218,280,218],OXIDE)
	_rect(253,172,349,7,WOOD)
	_rect(254,171,348,3,GLOW)
	for i in 14:
		_disc(281+i*22,189,4.1,METAL)
		_disc(281+i*22,189,2.4,INK)
	for i in 7:_rect(430.+i*24.,154.,2,18,NAVY)
	_line([429,154,575,154],NAVY,2.)
	_line([570,172,561,112,541,172],OXIDE,5.)
	_line([561,112,356,42,275,166],NAVY,2.)
	_line([561,112,697,282],NAVY,2.)
	_disc(561,112,6,NAVY)
	_line([319,174,344,43,376,43,403,174],OXIDE,8.)
	_line([321,172,374,48,344,48,401,172],RUST,3.)
	_rect(334,37,51,7,NAVY)
	_rect(336,34,47,3,GLOW)
	# The receiving hopper and side chute are seen in section.
	_shape([349,113,335,130,202,181,180,169,286,126,287,113],METAL,2.)
	_line([286,126,181,168],GLOW,3.)
	_line([348,116,331,127,202,176],NAVY,2.)

func _barge()->void:
	var amount:=smoothstep(2.35,13.55,_t)
	_at(0.,amount*5.)
	_shape([28,180,244,180,233,208,219,218,59,218,44,208],NAVY,2.)
	_shape([42,204,235,204,219,218,59,218],OXIDE)
	_rect(39,171,13,9,INK)
	_rect(222,171,14,9,INK)
	# The increasing heap is illustrative. The hold is open at the top.
	var h:=8.+22.*amount
	_shape([58,188,76,184,100,181-h*.3,142,182-h*.73,173,183-h,187,184-h*.91,201,187-h*.51,218,188],CLAY)
	_line([98,181-h*.3,142,182-h*.73,173,183-h,187,184-h*.91,200,187-h*.51],TILL,5.)
	_rect(23,180,226,11,TEAL)
	_rect(22,178,228,4,GLOW)
	for i in 3:
		_disc(56.+i*81,197,9.,INK)
		_disc(56.+i*81,197,4.,METAL)
	_at()

func _discharge(travel:float)->void:
	# Every packet starts when a bucket turns over the top tumbler. Gravity,
	# the inclined chute and a short free fall lead into the same hold.
	var spacing:=_span/COUNT
	var age:=fposmod(travel-tipped_at(),spacing)/(_span/CYCLE)
	for n in 3:
		for i in 8:
			var u:=age+n*CYCLE/COUNT-i*.021
			if u<0. or u>1.17:continue
			var x:=321.-i*.76
			var y:=88.+i*.75
			if u<.27:
				y+=33.*pow(u/.27,2.)
				x-=10.*u
			elif u<.96:
				var ratio:=pow((u-.27)/.69,1.45)
				x=lerpf(x-2.7,194.,ratio)
				y=lerpf(119.,165.,ratio)+i*.42
			else:
				var k:=(u-.96)/.21
				x=194.-k*22.
				y=165.+16.*k*k
			var surface:=175.-17.*smoothstep(2.35,13.55,_t)
			if u<.96 or y<surface:_disc(x,y,4.2-i%3*.65,TILL if i%3 else WOOD)

func _tumbler(center:Vector2,sides:int,travel:float)->void:
	draw_set_transform(center,-travel/RADIUS)
	var ring:=PackedVector2Array()
	for i in sides:ring.append(Vector2.from_angle(i*TAU/sides)*RADIUS)
	draw_colored_polygon(ring,NAVY)
	for v in ring:
		draw_line(Vector2.ZERO,v,METAL,5.,true)
		draw_circle(v*.81,2.6,GLOW)
	_disc(0,0,10,OXIDE)
	_disc(0,0,5,PALE)
	_at()

func _ladder(travel:float)->void:
	var normal:=Vector2(-_up.y,_up.x)
	draw_line(FOOT,HEAD,NAVY,25.,true)
	for i in 18:
		var mid:=FOOT.lerp(HEAD,(i+.5)/18.)
		var v:=normal*(11. if i%2==0 else -11.)
		draw_line(mid-v-_up*10.6,mid+v+_up*10.6,OXIDE,4.,true)
	for side:float in [-1.,1.]:
		draw_line(FOOT+normal*12.*side,HEAD+normal*12.*side,METAL,4.,true)
		draw_line(FOOT+normal*RADIUS*side,HEAD+normal*RADIUS*side,NAVY,5.,true)
	_tumbler(HEAD,5,travel)
	_tumbler(FOOT,6,travel)
	for i in COUNT:
		var d:=travel+i*_span/COUNT
		var form:=pose(d)
		draw_set_transform_matrix(form)
		var amount:=load_at(d)
		# A gold stripe distinguishes one bucket throughout its circuit.
		_shape([-14,1,-15,11,-10,19,15,20,10,3],GLOW if i==0 else METAL,2.5)
		_shape([-10,5,-11,11,-8,15,10,16,7,6],NAVY)
		if amount>.01:
			_shape([-8,6,-5,13,9+6*amount,17,11+8*amount,14,9+8*amount,9,7,6],TILL)
		_line([13,19,18,21],PALE,3.)
		_disc(-6,0,3.7,NAVY)
		_disc(-6,0,1.8,PALE)
		if i==0:_line([-12,3,-12,10,-8,17,14,18],GLOW,4.)
	_at()
	for side:float in [-1.,1.]:
		for i in 2:
			var p:=FOOT.lerp(HEAD,.34+i*.29)+normal*side*62.
			draw_set_transform(p,(_up*side).angle())
			_shape([-16,-3,1,-3,1,-9,16,0,1,9,1,3,-16,3],GLOW if side>0. else PALE,1.4)
	_at()

func _callout(x:float,y:float,title:String,to:Vector2,below:=false)->void:
	var font:=ThemeDB.fallback_font
	var w:=font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x
	var edge:=y-16. if below else y+16.
	draw_line(Vector2(x,edge),to,NAVY,2.2,true)
	draw_circle(to,4.,NAVY)
	draw_circle(to,2.3,GLOW)
	_rect(x-w*.5-11.,y-16.,w+22.,32.,NAVY)
	draw_string(font,Vector2(x-w*.5,y+7.),title,HORIZONTAL_ALIGNMENT_LEFT,-1,20,PALE)

func _draw()->void:
	_landscape()
	_ship()
	_barge()
	_bottom()
	var travel:=distance_at(_t)
	_ladder(travel)
	_discharge(travel)
	_line([0,204,150,204,212,205,393,204,582,205,820,204],Color("d4f7edb5"),2.)
	_rect(0,0,201,36,NAVY)
	draw_string(ThemeDB.fallback_font,Vector2(16,25),"DOORSNEDE  ·  1937",HORIZONTAL_ALIGNMENT_LEFT,-1,17,GLOW)
	_callout(185,74,"Goot",Vector2(238,150))
	_callout(522,39,"Volle emmers",Vector2(456,93))
	_callout(137,259,"Transportbak",Vector2(151,213),true)
	_callout(334,267,"Lege emmers",Vector2(404,163),true)
	_callout(522,357,"Keileem",Vector2(629,337),true)
	draw_rect(Rect2(1,1,818,382),PALE,false,2.)
