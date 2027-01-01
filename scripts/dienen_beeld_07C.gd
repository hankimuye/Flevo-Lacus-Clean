extends "res://scripts/keulen_beeld_07C.gd"
## Anonymous journey around 1920. Reuse the travel panel, colours and
## drawing primitives. Every motion depends only on the current shot time.
const NAVY:=Color("1c303d")
const GLASS:=Color("447582")
const GREEN:=Color("296057")
const BRICK:=Color("a4553e")
const LUGGAGE:=Color("bc6539")

func toon(scene:String,tijd:float,terug:=false)->void:
	super.toon(scene,tijd,terug)

# Side view with feet at the origin. Daughter, mother and host have
# distinct silhouettes. A pale cap, dark skirt and bib suggest Urker dress.
enum Rol { MEISJE, MOEDER, GASTVROUW }

func _person(who:Rol,x:float,y:float,s:float,dist:=0.,walk:=0.,wave:=0.)->void:
	var girl:=who==Rol.MEISJE
	var host:=who==Rol.GASTVROUW
	var gait:=dist/4.
	var skirt:=Color("344762") if girl else (GREEN if host else NAVY)
	var bib:=Color("c26445") if girl else (Color("95b9a2") if host else Color("567984"))
	_at(x,y,s,host)
	for leg in [-1.,1.]:
		var fx:float=(3.+sin(gait)*8.*walk)*leg
		var fy:float=minf(0.,-cos(gait)*4.*walk*leg)
		_line([leg*3.,-17,fx,fy-2,fx+5.,fy-2],NAVY,4.2)
	_at(x,y+s*cos(gait*2.)*walk*.85,s,host)
	_shape([-10,-54,8,-54,9,-38,18,-9,4,-7,-19,-9,-9,-39],skirt,1.3)
	_shape([1,-37,9,-37,16,-11,0,-10],LINEN if host else ROOF)
	for i in 3:_line([-8.+5.*i,-33,-13.+7.*i,-12],Color("ffffff25"),1.2)
	_shape([-9,-54,1,-57,10,-53,8,-40,-7,-40],bib)
	_line([-9,-38,9,-38],LINEN,1.4)
	_disc(1,-62,8,SKIN)
	_shape([7,-64,11,-60,7,-60],SKIN)
	_disc(5,-62,1.,INK)
	_disc(-6,-65,5.,WOOD)
	_shape([-6,-65,1,-71,9,-66,2,-66,-3,-59,-6,-58],WOOD)
	if host:
		_disc(-8,-64,5.,WOOD)
	else:
		_shape([-11,-61,-11,-67,-7,-72,2,-74,9,-71,10,-67,1,-68,-5,-60],LINEN,1.)
		_line([-4,-67,-7,-57,-11,-55],LINEN,3.)
		_disc(-3,-59,2.1,GOLD)
	if not girl:
		_line([-6,-51,1,-39,8+9*wave,-31-18*wave],skirt,6.)
		_disc(8+9*wave,-31-18*wave,3.,SKIN)
		return
	var arm:=4.+3.*sin(gait)*walk
	_line([-6,-50,-6,-40,arm,-30],NAVY,5.5)
	_line([arm-4.,-25,arm-3.,-30,arm+3.,-30,arm+4.,-25],INK,2.)
	_disc(arm,-30,2.8,SKIN)
	_rect(arm-13.,-26,26,16,INK)
	_rect(arm-12.,-25,24,14,LUGGAGE)
	_line([arm-7.,-25,arm-7.,-11,arm+7.,-11,arm+7.,-25],WOOD,2.)
	_rect(arm-12.,-22,24,1,GOLD)

func _steam(x:float,y:float,pace:float)->void:
	for i in 10:
		var age:=fposmod(i*.1+_t*pace,1.)
		var puff:=Color(ROOF,.55*(1.-age))
		_disc(x-age*108.,y-36.*age+sin(age*12.+_t)*3.,4.+age*15.,puff)

func _waterfront()->void:
	_rect(0,91,440,75,WATER)
	_rect(0,91,440,20,Color("3c8189"))
	_rect(0,91,440,4,Color("75a3a0"))
	_waves(98,165,-_t*24.)
	# Distant bult and white tower with its dark lantern.
	var x:=-_t*11. if _scene=="boot" else 0.
	_at(x,0.)
	_shape([-2,76,45,68,95,71,174,88,212,90,212,95,-2,95],LEAF)
	for i in 6:
		var u:=i*24.-9.
		var v:=65.+absf(2.-i)*3.
		_rect(u,v,23,17,WOOD)
		_rect(u+7,v+5,5,7,LINEN)
		_shape([u-2,v,u+6,v-10,u+15,v-10,u+25,v],BRICK)
	_shape([46,80,51,36,64,36,69,80],LINEN,1.1)
	_rect(48,34,19,4,NAVY)
	_rect(52,25,11,9,NAVY)
	_rect(54,27,6,6,GOLD)
	_shape([49,25,57,18,66,25],NAVY)
	for i in 3:_rect(56,44+i*12,3,6,ROOF)
	_at()

# Unnamed steam ferry, with both figures on the open aft deck.
func _ferry(x:float,y:float,s:float,sailing:bool)->void:
	y+=sin(_t*2.)*1.35
	_at(x,y,s)
	_steam(119.,-95.,.39)
	_line([35,-25,35,-86,116,-41,216,-102,273,-27],ROOF,1.2)
	_line([216,-103,216,-24],WOOD,2.6)
	_line([35,-89,35,-22],WOOD,2.)
	_shape([35,-87,9,-85,7,-72,35,-74],LINEN)
	_line([9,-84,34,-86],RUST,4.)
	_line([8,-74,34,-76],Color("365782"),4.)
	_shape([108,-94,127,-94,132,-48,113,-48],NAVY)
	_line([110,-82,128,-82],GOLD,5.)
	_rect(106,-96,23,5,NAVY)
	_rect(72,-52,150,30,LINEN)
	_rect(68,-55,157,5,WOOD)
	_rect(147,-76,47,21,WOOD)
	_rect(143,-78,54,4,NAVY)
	for i in 4:_rect(150+i*11,-73,8,13,GLASS)
	_rect(81,-47,13,22,WOOD)
	for i in 9:_rect(99+i*13,-47,9,13,GLASS)
	_disc(144,-39,9.,RUST)
	_disc(144,-39,5.,LINEN)
	if sailing:
		_person(Rol.MOEDER,x+47.*s,y-27.*s,.31*s)
		_person(Rol.MEISJE,x+60.*s,y-27.*s,.25*s)
		_at(x,y,s)
	for u in range(20,271,17):_rect(u,-38,1.6,13,INK)
	_line([18,-38,270,-38],LINEN,2.)
	_shape([0,-31,47,-25,218,-25,285,-35,274,-1,22,-1,8,-12],NAVY,1.8)
	_line([3,-29,46,-23,219,-23,282,-33],GOLD,2.2)
	_line([12,-16,48,-12,226,-12,278,-17],LINEN,1.8)
	for i in 16:_disc(41+i*14,-18,2.2,LINEN)
	_line([15,-3,58,-1,268,-1,285,-6,302,-3],LINEN,2.)
	if sailing:_line([-104,0,-77,-4,-27,-3,1,-9,25,-1],Color("a5d6c6"),3.)
	_at()

func _harbour()->void:
	_waterfront()
	_ferry(197.,135.,.83,false)
	_rect(0,126,259,40,WOOD)
	for i in 6:_rect(0,128+i*7,258,4,Color("b67b50"))
	_rect(0,124,259,5,ROAD)
	for i in [9,104,235]:
		_rect(i,149,14,18,INK)
		_rect(i-2,146,18,6,ROOF)
	_line([259,128,298,111],INK,7.)
	_line([258,125,298,108],ROAD,5.)
	var dist:=_t*26.
	_person(Rol.MOEDER,32.+dist,144.,1.18,dist,1.)
	_person(Rol.MEISJE,81.+dist,144.,.93,dist,1.)

func _steam_wheel(x:float,r:float)->Vector2:
	var angle:=_t*(93.+21.)/r
	var y:=133.-r
	_disc(x,y,r+1.,NAVY)
	_disc(x,y,r-1.,RUST)
	for i in 5:
		var v:=Vector2.from_angle(angle+PI*i/5.)*(r-2.)
		_line([x-v.x,y-v.y,x+v.x,y+v.y],NAVY,1.8)
	_disc(x,y,2.,GOLD)
	return Vector2(x,y)+Vector2.from_angle(angle)*r*.58

func _railway()->void:
	_rect(0,83,440,83,GRASS)
	for i in 19:
		var x:=fposmod(i*43.-_t*9.,480.)-20.
		_disc(x,87.,8.+i%5*2.,Color("77916d"))
	_rect(0,99,440,6,Color("c4be79"))
	# Distant drainage mill, turning slowly beyond the train.
	var mill:=Vector2(237.-_t*16.,42.)
	_at(mill.x,mill.y)
	_shape([-17,46,-7,-4,8,-4,18,46],WOOD)
	_shape([-13,2,0,-12,12,2],NAVY)
	for i in 4:
		var blade:=Vector2.from_angle(_t*.45+i*PI*.5)
		var flap:=blade.orthogonal()*6.
		draw_line(Vector2.ZERO,blade*38.,ROOF,2.,true)
		draw_colored_polygon(PackedVector2Array([blade*8.,blade*37.,blade*37.+flap,blade*8.+flap]),Color("846246"))
	_at()
	_rect(0,136,440,12,ROOF)
	for i in 24:_rect(fposmod(i*20.-_t*93.,480.)-20.,135.,13,6,WOOD)
	_rect(0,133,440,3,INK)
	var offset:=81.+_t*21.
	_at(offset,0.)
	# Luggage and passenger carriages.
	for i in 2:
		var start:=-154.-i*157.
		_rect(start,73,144,42,GREEN)
		_rect(start-2,69,148,6,INK)
		_rect(start,109,144,2,GOLD)
		for j in 8:
			var u:=start+6.+j*17.
			_rect(u,80,13,22,ROAD)
			_rect(u+1,81,11,20,GLASS)
			if j%3!=0:
				_disc(u+5,91,3.8,LINEN)
				_rect(u+1,95,9,6,NAVY)
		for u in [start+21,start+120]:_steam_wheel(u,8.)
		_rect(start,114,165,5,NAVY)
	_steam(121.,51.,.68)
	_rect(0,64,49,49,GREEN)
	_rect(-4,60,55,5,NAVY)
	_rect(9,72,24,24,ROAD)
	_rect(11,74,20,20,NAVY)
	_rect(48,76,108,33,NAVY)
	_rect(50,81,105,4,ROOF)
	for x in [59,93,136]:_rect(x,76,3,33,GOLD)
	_rect(112,53,18,25,NAVY)
	_rect(108,50,26,6,INK)
	_disc(74,70,10.,GOLD)
	_rect(64,70,20,9,GOLD)
	_rect(0,105,166,10,BRICK)
	_rect(154,88,10,19,INK)
	_disc(162,91,4.,GOLD)
	_steam_wheel(24,12)
	var a:=_steam_wheel(59,17)
	var b:=_steam_wheel(103,17)
	_steam_wheel(143,10)
	_line([a.x,a.y,b.x,b.y,142,111],LINEN,3.)
	_at()
	for i in 24:
		var x:=fposmod(i*36.-_t*148.,500.)-28.
		_line([x,166,x-4,151,x+3,161,x+9,149],LEAF,2.)
		if i%2:_disc(x+9,151,3.,GOLD)

func _windows(x:float,y:float)->void:
	_rect(x-3,y-3,33,45,LINEN)
	_rect(x,y,27,40,GLASS)
	_line([x+13,y,x+13,y+40],LINEN,2.)
	_rect(x,y+15,27,2,LINEN)
	_rect(x-5,y+41,37,4,INK)

func _welcome()->void:
	# Amsterdam quay and stepped gables receding across the water.
	_rect(0,95,440,38,WATER)
	for i in 5:
		var x:=i*36.-5.
		var y:=32.+i%3*9.
		var wall:Color=[WOOD,BRICK,ROOF,Color("d89564"),GREEN][i]
		_rect(x,y,34,96-y,wall)
		for j in 4:_rect(x+4.*j,y-4.*j,34.-8.*j,5,wall)
		for j in 3:
			for k in 3:_rect(x+5+k*10,y+6+j*14,5,9,ROAD)
	_rect(0,91,166,7,INK)
	_waves(101,123,-_t*2.)
	_rect(0,128,440,38,Color("ceab85"))
	for i in 22:_rect(i*22%440,131+(i*7)%34,18,2,Color("b38a68"))
	_rect(155,0,285,130,BRICK)
	_rect(155,0,7,130,WOOD)
	_rect(155,106,285,25,ROOF)
	_rect(155,40,285,4,ROAD)
	for i in [180,225,349,393]:
		_windows(i,-23)
		_windows(i,52)
	_rect(267,22,72,108,LINEN)
	_rect(262,18,82,6,ROOF)
	_rect(273,29,60,99,NAVY)
	_rect(276,31,54,13,GLASS)
	_rect(273,45,60,4,LINEN)
	var opened:=smoothstep(3.,4.7,_t)
	var width:=60.-48.*opened
	_rect(333.-width,49,width,79,GREEN)
	_rect(333.-width*.87,57,width*.74,36,Color("3c7664"))
	_disc(333.-width+4.,97,2.,GOLD)
	_rect(261,128,84,7,INK)
	_rect(255,135,96,7,ROOF)
	if opened>.6:
		var p:=smoothstep(3.9,5.7,_t)
		_person(Rol.GASTVROUW,306.-16.*p,129.,.99,16.*p,sin(p*PI),sin(PI*smoothstep(5.,9.,_t)))
	var approach:=smoothstep(0.,3.7,_t)
	var farewell:=smoothstep(7.,10.,_t)
	var dist:=132.*approach
	var wave:=sin(smoothstep(6.,11.,_t)*PI)
	_person(Rol.MOEDER,42.+dist,150.,1.24,dist,sin(approach*PI),wave)
	_person(Rol.MEISJE,85.+dist+40.*farewell,150.-9.*farewell,.99,dist+40.*farewell,sin(approach*PI)+sin(farewell*PI))

func _draw()->void:
	_sky()
	match _scene:
		"kade":_harbour()
		"boot":
			_waterfront()
			_ferry(7.+_t*24.,137.,1.,true)
		"trein":_railway()
		"deur":_welcome()
	_at()
