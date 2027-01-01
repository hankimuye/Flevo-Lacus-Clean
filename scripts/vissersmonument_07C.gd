extends Control
## A view across the memorial towards the IJsselmeer in 1968.
## The sculpted folds stay still. Only the water and gulls move.
const FRAME:=Vector2(820,320)
const SHADE:=Color("192934")
const BRONZE:=Color("354344")
const PATINA:=Color("54605a")
const LIGHT:=Color("918368")
const RIM:=Color("e7bc81")
var _t:=0.

func _ready()->void:
	size=FRAME
	mouse_filter=MOUSE_FILTER_IGNORE
	clip_contents=true

func toon(seconds:float)->void:
	_t=seconds
	queue_redraw()

func _shape(xy:Array,ink:Color)->void:
	var path:=PackedVector2Array()
	for i in range(0,xy.size(),2):
		path.append(Vector2(xy[i],xy[i+1]))
	draw_colored_polygon(path,ink)

func _sky()->void:
	for i in 36:
		draw_rect(Rect2(0,i*4,820,5),Color("8faebb").lerp(Color("ffdaa3"),i/35.))
	var sun:=Vector2(227,105)
	for r in [80.,59.,44.,32.]:
		draw_circle(sun,r,Color("ffe2a848"),true,-1.,true)
	draw_circle(sun,23.,Color("fff3cf"),true,-1.,true)
	_shape([0,24,44,28,92,42,115,42,177,53,85,54,49,49,0,49],Color("f9ebd487"))
	_shape([0,59,80,61,97,65,161,70,78,71,0,67],Color("fff2dbb9"))
	_shape([820,9,694,25,614,36,695,37,674,40,820,33],Color("fceddcb3"))
	_shape([820,63,760,68,719,64,654,75,583,80,745,81,820,78],Color("7e8d9251"))
	_shape([820,84,718,82,689,85,659,89,820,88],Color("fff1d2ac"))
	_shape([0,105,143,107,169,112,251,115,291,119,159,118,102,115,0,114],Color("d5987796"))
	_shape([820,133,603,125,514,126,436,118,359,123,271,131,396,131,656,138,820,137],Color("8d788144"))
	_shape([0,132,79,128,168,132,205,136,23,136,0,139],Color("8d788155"))
	for i in 3:
		var x:=fposmod([424.,458.,482.][i]-_t*(7.+i*.32),900.)-40.
		var y:=float([61.,50.,67.][i])+sin(_t*.45+i)*3.
		var wing:=4.+3.5*sin(2.5*_t+i*1.6)
		var s:=1.-i*.22
		draw_set_transform(Vector2(x,y),-.08*sin(_t+i),Vector2(s,s))
		_shape([-14,-wing*.6,-7,-wing,0,-1,7,-wing,14,-wing*.6,7,2.-wing,0,2,-7,2.-wing],Color("455662"))
	draw_set_transform(Vector2.ZERO)

func _water()->void:
	for i in 14:
		draw_rect(Rect2(0,143+i*6,820,7),Color("819da1").lerp(Color("326275"),i/13.))
	draw_rect(Rect2(0,143,820,2),Color("4e7282"))
	for i in 92:
		var row:=i%14
		var x:=float((i*179)%850)-24.+sin(i*1.7+_t*.85)*4.
		var y:=146.+row*4.2+sin(_t*1.7+i)*.76
		var ink:=Color("efe3c185") if i%3==0 else Color("23536489")
		draw_line(Vector2(x,y),Vector2(x+6+i%24,y),ink,1.+.04*row,true)
	# Broken reflections widen towards the shore.
	for i in 39:
		var x:=227.+sin(13.*i+_t*.61)*(12.+.85*i)
		var y:=144.+i*1.6+.7*sin(_t*1.84+i*.47)
		var span:=19.+11.*sin(i*6.9+_t*1.25)
		draw_line(Vector2(x-span,y),Vector2(x+span,y),Color("ffdfaa",.7-.009*i),1.6,true)

func _gras()->void:
	# A few tufts just beyond the wall.
	for x in [9.,36.,65.,727.,768.,802.]:
		for i in 11:
			var base:=float(x)+i*3.-15.
			var h:=12.+8.*sin(i*1.7+x*.2)
			var lean:=7.+5.*cos(i*2.2)
			var ink:=Color("646e59") if i%2 else Color("939268")
			_shape([base,204,base+2,204,base+lean,204-h],ink)

func _plein()->void:
	draw_rect(Rect2(0,221,820,99),Color("b1a293"))
	var y:=225.
	for row in 10:
		var w:=23.+row*4.
		var h:=5.+row*1.4
		for i in range(-1,ceili(820./w)):
			var x:=w*(i+.5*(row%2))
			draw_rect(Rect2(x+1.,y+1.,w-1.,h-1.),Color("c2b5a2").lerp(Color("e5cbaa"),.5+.45*sin(i*7.+row*5.)))
		y+=h
	_shape([0,210,820,210,820,235,0,254],Color("4b52614a"))
	# Only a section of the original wall is in frame. Short gold strokes
	# suggest the engraved lines without inventing any names or dates.
	draw_rect(Rect2(0,206,820,35),Color("774e43"))
	for i in 5:
		draw_rect(Rect2(0,208+7*i,820,1),Color("c69673"))
	draw_rect(Rect2(0,202,820,5),Color("553e3b"))
	draw_rect(Rect2(0,202,820,2),Color("d8b287"))
	for i in 16:
		var x:=54.*i-17.
		draw_rect(Rect2(x+2,213,44,24),Color("543e3a"))
		draw_rect(Rect2(x,210,44,24),SHADE)
		_shape([x,210,x+33,210,x+12,234,x,234],Color("ffffff0b"))
		for j in 6:
			var start:=Vector2(x+5.,213.+j*3.5)
			draw_line(start,start+Vector2(18+(j*13+i*5)%10,0),Color("d3bf91be"),.9)
			draw_line(start+Vector2(30,0),start+Vector2(34,0),Color("d3bf91be"),.9)

func _sokkel()->void:
	_shape([473,288,571,275,820,294,820,320,707,320,498,300],Color("27395064"))
	_shape([474,282,557,278,575,281,575,298,499,302,474,294],Color("29323b"))
	_shape([474,282,499,288,499,302,474,294],Color("6d6864"))
	_shape([474,282,551,277,575,281,499,290],Color("a59882"))
	_shape([479,181,553,179,570,182,570,282,500,287,479,281],Color("333942"))
	_shape([479,181,500,185,500,287,479,281],Color("696662"))
	_shape([479,181,553,179,570,182,500,185],Color("a79883"))
	draw_line(Vector2(479,182),Vector2(479,281),RIM,1.)
	for i in 7:
		var y:=202.+4.*i
		var w:=17. if i==3 or i==6 else 42.
		draw_line(Vector2(535.-w*.5,y),Vector2(535.+w*.5,y-.5),Color("d7c6a9"),1.)

func _krans()->void:
	# White flowers at the foot of the monument after the unveiling.
	_shape([524,300,568,296,611,304,547,309],Color("413f4966"))
	for i in 28:
		var a:=TAU*i/28.
		var p:=Vector2(544.+27.*cos(a)+9.*sin(a),273.+23.*sin(a))
		draw_circle(p,9.,Color("223739"),true,-1.,true)
		draw_line(p,p+Vector2.from_angle(a-.3)*12.,Color("667357"),3.,true)
	for i in 28:
		var a:=TAU*i/28.
		var p:=Vector2(544.+27.*cos(a)+9.*sin(a),273.+23.*sin(a))
		draw_circle(p,4.+sin(i*13.),Color("dbcfb1"),true,-1.,true)
		draw_circle(p+Vector2(-1,-1.5),3.7,Color("fff6df"),true,-1.,true)
		draw_circle(p+Vector2(sin(i)*5.,cos(i)*5.),2.2,Color("f6ead3"),true,-1.,true)
	for k in 2:
		var a:=Vector2(536.+k*4,252)
		var b:=Vector2(536.+k*15,279)
		var c:=Vector2(557.+k*17,300-k*4)
		for j in 3:
			var u:=Vector2(j*2.7,-j*.6)
			var ink:Color=[Color("394869"),Color("fff2d6"),Color("ae5244")][j]
			draw_polyline(PackedVector2Array([a+u,b+u,c+u]),ink,2.7,true)

func _voet()->void:
	_shape([491,193,538,191,555,193,555,198,506,199,491,197],BRONZE)
	_shape([491,193,538,191,555,193,507,195],LIGHT)

func _rok()->void:
	# The wind fills the apron and the skirt above the narrow footing.
	_shape([506,86,544,88,566,103,581,123,595,152,591,159,580,164,
		583,175,576,182,554,188,539,194,510,196,501,191,497,177,
		494,141,496,116],SHADE)
	_shape([503,95,511,104,500,131,504,162,502,188,497,174,494,141,496,116],PATINA)
	_shape([496,119,499,144,501,174,497,171,494,140],LIGHT)
	_shape([508,105,526,140,535,173,515,192,509,183,515,165,506,148],BRONZE)
	_shape([514,147,528,168,516,180,520,164],PATINA)
	_shape([506,184,520,158,514,177,507,192],LIGHT)
	_shape([572,142,583,175,576,182,553,188,542,192,563,178],BRONZE)
	_shape([550,160,566,148,570,170,554,185,541,191,545,179],PATINA)
	_shape([561,155,564,165,554,179,560,166],LIGHT)
	_shape([511,87,540,84,565,99,580,118,595,152,575,150,553,161,526,143,505,151,499,134,497,114],BRONZE)
	_shape([505,92,521,103,519,117,512,135,505,151,499,134,497,114],PATINA)
	_shape([506,93,512,106,502,132,501,114],LIGHT)
	_shape([520,94,550,121,553,161,526,143,510,149,523,127],SHADE)
	_shape([522,95,545,115,557,151,549,142,531,137,518,144,526,123],PATINA)
	_shape([527,105,539,117,543,134,534,129],LIGHT)
	_shape([540,94,561,107,575,130,584,144,569,139,560,144,557,120],SHADE)
	_shape([543,89,565,99,580,118,594,148,580,131,559,106],PATINA)
	_shape([511,86,532,91,545,99,556,115,541,105,521,98],LIGHT)
	_shape([505,93,498,117,500,129,496,117],RIM)

func _vrouw()->void:
	# Facing the land, with her face turned back over one shoulder.
	_shape([495,37,505,33,505,44,520,47,531,60,534,75,545,87,551,91,
		535,97,507,92,500,79,488,75,482,62,482,52,495,44],SHADE)
	_shape([500,42,518,47,525,59,520,71,494,68,486,55,487,48],BRONZE)
	_shape([503,44,516,48,520,60,512,54],PATINA)
	_shape([487,47,496,44,503,48,502,58,497,67,487,72,482,62,482,52],PATINA)
	_shape([483,51,489,48,492,55,489,66,485,62],LIGHT)
	_shape([484,50,495,44,488,51,482,59],RIM)
	_shape([488,71,501,63,526,74,545,88,538,91,517,82,500,81],BRONZE)
	_shape([489,70,499,65,516,72,501,71,497,77],LIGHT)
	_shape([500,74,518,74,533,83,540,90,520,82],PATINA)
	_shape([536,88,549,90,554,95,546,95],LIGHT)
	_shape([504,84,519,84,537,91,520,88,506,89],PATINA)
	# Hair gathered behind the uncovered head and a small lit profile.
	_shape([492,43,485,43,483,38,479,37,482,31,482,25,487,18,498,16,
		506,19,510,23,515,24,517,32,513,37,505,37,504,47,494,48],SHADE)
	_shape([494,39,501,25,508,22,510,29,505,35,501,44,506,50,495,47],BRONZE)
	_shape([482,31,482,25,491,24,494,30,492,36,496,42,485,43,483,38,479,37],PATINA)
	_shape([482,31,482,25,489,25,484,29,489,31,484,33,485,37,479,37],LIGHT)
	_shape([481,31,483,26,483,32,479,37],RIM)
	_shape([485,34,492,33,488,39,485,40],BRONZE)
	_shape([482,25,487,18,498,16,506,19,497,20,489,23],LIGHT)
	_shape([485,23,493,19,504,19,496,24,491,29,490,25],BRONZE)
	_shape([512,25,516,26,517,31,513,34,514,29],PATINA)

func _draw()->void:
	_sky()
	_water()
	_gras()
	_plein()
	_sokkel()
	_krans()
	draw_set_transform(Vector2(42.,0.),0.,Vector2(.92,.92))
	_voet()
	_rok()
	_vrouw()
	draw_set_transform(Vector2.ZERO)
