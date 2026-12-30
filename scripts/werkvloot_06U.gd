extends RefCounted
## IJsselmeer, 1930s. The Polygoon newsreel describes both bucket
## dredging near Urk and the grabs used to close the last gap.
## https://nimk.openbeelden.nl/media/27585/Urk_is_geen_eiland_meer.nl
## https://www.flevolanderfgoed.nl/home/herinneringsmonumenten/noordoostpolder-4/urk-2/herdenkingssteen-dijksluiting.html
## Steam machinery and bucket chain, contemporary Dutch comparison:
## https://stoomvaart.nl/stoomwerktuigen/baggermolen-vooruit/
## Generic types. Colours, dimensions, deck fittings and crew are illustrative.
## Units are drawing metres. Hull centred on X, bow +X, water at y = 0.
const Ship=preload("res://scripts/kogge_06L.gd")
const HOOK:=Vector3(17.,13.,0.)

static func dredger()->ArrayMesh:
	var s:=Works.new()
	s.mill()
	return s.mesh()

static func barge(loaded:=true)->ArrayMesh:
	var s:=Works.new()
	s.scow(loaded)
	return s.mesh()

static func tug()->ArrayMesh:
	var s:=Works.new()
	s.steamer()
	return s.mesh()

static func crane()->ArrayMesh:
	var s:=Works.new()
	s.pontoon_crane()
	return s.mesh()

# Place the two falls at HOOK. Scale only Y by the drop in metres.
static func hoist()->ArrayMesh:
	var s:=Works.new()
	for side:float in [-1.,1.]:
		var p:=Vector3(0.,0.,.16*side)
		s.rod(p,p+Vector3.DOWN,.046,s.CABLE,5)
	return s.mesh()

# Attach at HOOK - Vector3.UP * drop. Jaws descend 2.45 m when closed.
static func grab(open:=false)->ArrayMesh:
	var s:=Works.new()
	s.clamshell(open)
	return s.mesh()

class Works:
	extends Ship.Cog
	const X:=Vector3.RIGHT
	const Y:=Vector3.UP
	const Z:=Vector3.BACK
	const CABLE:=Color("292e36")
	const STEEL:=Color("525f66")
	const HULL:=Color("31424a")
	const PRIMER:=Color("9b4328")
	const DECK:=Color("947557")
	const TILL:=Color("916340")
	const PAINT:=Color("ebd8b1")
	const RUST:=Color("b8562a")
	const OCHRE:=Color("e1a339")
	const GLASS:=Color("25404e")
	const TEAL:=Color("286b63")

	func hand(p:Vector3,turn:float)->void:
		var first:=points.size()
		sailor(Vector3.ZERO,turn,Color("36546b"),CABLE)
		for i in range(first,points.size()):points[i]=p+points[i]*1.62

	func bollard(p:Vector3)->void:
		timber(p+Y*.055,Vector3(.71,.11,.38),STEEL)
		for side:float in [-1.,1.]:
			var a:=p+X*.19*side
			rod(a,a+Y*.46,.115,CABLE)
			rod(a+Y*.41,a+Y*.49,.154,STEEL)

	func funnel(p:Vector3,h:float,r:float)->void:
		var d:=Vector3(-.07,1.,0.)*h
		rod(p,p+d*.98,r,CABLE,10)
		rod(p,p+d*.13,r*1.27,STEEL,10)
		rod(p+d*.63,p+d*.822,r*1.017,RUST,10)
		rod(p+d*.72,p+d*.759,r*1.036,PAINT,10)
		rod(p+d*.95,p+d,r*1.09,STEEL,10)
		rod(p+d*.999,p+d*1.003,r*.88,Color("15191c"),10)

	func cabin_box(p:Vector3,length:float,width:float,tint:Color)->void:
		timber(p+Y*1.08,Vector3(length,2.16,width),tint)
		timber(p+Y*2.19,Vector3(length+.42,.16,width+.38),PAINT)
		timber(p+Y*2.30,Vector3(length+.36,.09,width+.32),STEEL)
		for s:float in [-1.,1.]:
			var front:=p+X*s*length*.5+Y*1.47
			var side:=p+Z*s*width*.5+Y*1.47
			var panes:=maxi(2,roundi(width))
			for i in panes:
				var q:=front+Z*width*((i+.5)/panes-.5)
				timber(q,Vector3(.08,.88,.82*width/panes),PAINT)
				timber(q+X*s*.042,Vector3(.07,.71,.68*width/panes),GLASS)
			panes=maxi(2,roundi(length))
			for i in panes:
				var q:=side+X*length*((i+.5)/panes-.5)
				timber(q,Vector3(.76*length/panes,.89,.08),PAINT)
				timber(q+Z*s*.043,Vector3(.62*length/panes,.70,.07),GLASS)

	func pontoon(length:float,width:float,slot:=false)->void:
		# The dredger's stem is forked so that the bucket chain can pass
		# through the waterline between the two sides of the pontoon.
		var half:=length*.5
		var gap:=1.26 if slot else 0.
		for s:float in [-1.,1.]:
			var beam:=width*.5-gap
			var p:=Z*s*(gap+beam*.5)
			timber(p+Y*.4,Vector3(length,1.75,beam),HULL)
			timber(p+Y*.02,Vector3(length+.06,.35,beam+.075),PRIMER)
			timber(p+Y*1.232,Vector3(length+.09,.13,beam+.105),CABLE)
			timber(p+Y*1.341,Vector3(length,.092,beam),DECK)
			rod(p+Z*s*beam*.5-X*half+Y*1.389,p+Z*s*beam*.5+X*half+Y*1.389,.085,OCHRE,4)
			for d:float in [-1.,1.]:
				bollard(Vector3((half-.87)*d,1.39,s*(width*.5-.54)))
		if slot:
			var l:=half+4.5
			timber(X*(l*.5-half)+Y*.43,Vector3(l,1.84,2.*gap),HULL)
			timber(X*(l*.5-half)+Y*1.34,Vector3(l,.091,2.*gap),DECK)

	func lattice(a:Vector3,b:Vector3,depth:float,r:float,n:int)->void:
		# Riveted open-work girder in the vertical plane of the boom.
		var up:=Z.cross((b-a).normalized())*depth*.5
		for signum:float in [-1.,1.]:
			rod(a+up*signum,b+up*signum,r,RUST,4)
		for i in n:
			var p:=a.lerp(b,float(i)/n)
			var q:=a.lerp(b,float(i+1)/n)
			var d:=up*(1. if i%2==0 else -1.)
			rod(p-d,q+d,r*.63,OCHRE,4)
			if i%2==0:rod(p-d,p+d,r*.55,RUST,4)
		rod(b-up,b+up,r,RUST,4)

	func pontoon_crane()->void:
		pontoon(19.,7.)
		var hub:=X*1.1
		rod(hub+Y*1.38,hub+Y*1.82,2.32,CABLE,12)
		rod(hub+Y*1.8,hub+Y*2.06,2.17,STEEL,12)
		timber(Vector3(.29,2.2,0.),Vector3(8.16,.40,4.77),TEAL)
		# Boiler, counterweight, operator cabin and cable drum.
		timber(Vector3(-2.92,3.44,0.),Vector3(2.24,2.15,4.59),HULL)
		timber(Vector3(-2.94,4.57,0.),Vector3(2.32,.17,4.7),STEEL)
		funnel(Vector3(-3.15,4.61,0.),3.9,.39)
		cabin_box(Vector3(1.65,2.38,1.42),2.55,1.77,TEAL)
		rod(Vector3(.15,3.13,-2.03),Vector3(.15,3.13,.43),.58,CABLE,10)
		for s:float in [-1.,1.]:
			var base:=Vector3(3.49,2.94,s*.96)
			var end:=HOOK+Vector3(0.,.39,s*.34)
			var apex:=Vector3(-.56,9.86,s*1.28)
			rod(base,base-Y*.64,.24,STEEL)
			lattice(base,end,1.25,.147,15)
			rod(Vector3(-2.69,4.57,s*1.8),apex,.152,RUST,4)
			rod(Vector3(1.71,2.36,s*.41),apex,.151,RUST,4)
			rod(apex,end,.059,CABLE)
			rod(apex,Vector3(-3.47,2.39,s*1.91),.057,CABLE)
			rod(Vector3(.15,3.48,-.92+.51*s),end+Y*.37,.049,CABLE)
			for i in 8:
				var p:=base.lerp(end,i/8.)
				rod(p,p-Z*p.z,.073,STEEL,4)
		rod(Vector3(-.56,9.86,-1.44),Vector3(-.56,9.86,1.44),.33,CABLE,8)
		rod(HOOK+Y*.39-Z*.52,HOOK+Y*.39+Z*.52,.424,STEEL,10)
		for i in 5:
			timber(Vector3(-6.29,1.5,-1.27+i*.56),Vector3(3.37,.225,.54),DECK.lightened(.15))
		hand(Vector3(6.47,1.4,2.),.5)

	func clamshell(opened:bool)->void:
		var pivot:=Vector3(0.,-1.03,0.)
		rod(-Z*.33,Z*.33,.147,STEEL,8)
		rod(pivot-Z*1.10,pivot+Z*1.10,.16,OCHRE,8)
		for s:float in [-1.,1.]:
			var spread:=.77*s if opened else 0.
			var start:=points.size()
			# A curved lower shell with two end plates and a cutting lip.
			var outline:=PackedVector3Array([Vector3(0.,-1.03,0.),Vector3(1.3*s,-1.03,0.),
				Vector3(1.21*s,-1.60,0.),Vector3(.88*s,-2.1,0.),
				Vector3(.54*s,-2.37,0.),Vector3(0.,-2.45,0.)])
			for t:float in [-1.,1.]:
				var offset:=Z*.88*t
				for i in range(1,5):
					face(pivot+offset,outline[i]+offset,outline[i+1]+offset,offset,STEEL)
			for i in range(1,5):
				var a:=outline[i]
				var b:=outline[i+1]
				var edge:=Z*.88
				panel(a-edge,b-edge,b+edge,a+edge,Vector3(s,-1.,0.),STEEL if i!=4 else CABLE)
			var lip:=outline[1]
			rod(lip-Z*.93,lip+Z*.93,.104,RUST)
			for i in range(start,points.size()):
				points[i]=pivot+(points[i]-pivot).rotated(Z,spread)
			for t:float in [-1.,1.]:
				var joint:=pivot+(lip-pivot).rotated(Z,spread)+Z*.77*t
				rod(joint,Z*.19*t,.077,OCHRE)
				rod(pivot+Z*.94*t,joint,.096,RUST)
		if not opened:
			form([Vector4(0.,-1.04,1.26,.86),Vector4(-.16,-.68,.45,.54)],TILL)

	func mill()->void:
		pontoon(34.,9.,true)
		# The engine room, banded steam funnel, pilothouse and winches.
		cabin_box(Vector3(-10.26,1.38,0.),9.5,5.6,TEAL)
		cabin_box(Vector3(-6.63,3.73,0.),2.67,4.9,DECK)
		funnel(Vector3(-12.17,3.70,0.),7.35,.654)
		for s:float in [-1.,1.]:
			var post:=Vector3(13.7,1.36,s*2.74)
			var crown:=Vector3(13.7,9.31,s*1.44)
			rod(post,crown,.2,RUST,4)
			rod(crown,Vector3(16.35,1.42,2.79*s),.21,RUST,4)
			rod(crown,Vector3(8.14,1.39,2.72*s),.17,RUST,4)
			rod(crown,Vector3(13.7,.49,s*.88),.049,CABLE)
			var foot:=Vector3(1.9,1.38,2.14*s)
			var top:=Vector3(1.42,11.48,1.7*s)
			rod(foot,top,.235,RUST,4)
			rod(top,Vector3(-3.84,1.38,s*2.54),.201,RUST,4)
			rod(top,crown,.056,CABLE)
			rod(top,Vector3(-15.88,1.43,s*3.98),.052,CABLE)
			var box:=Vector3(9.24,1.66,s*2.81)
			timber(box,Vector3(2.,.55,1.87),STEEL)
			rod(box+Y*.75-Z*.74,box+Y*.75+Z*.74,.53,CABLE,8)
			# Port and starboard chutes over the open hopper barges.
			var a:=Vector3(-.26,8.48,.59*s)
			var b:=Vector3(-.26,2.95,9.50*s)
			var edge:=X*.98
			panel(a+edge,b+edge,b-edge,a-edge,Y,Color("7a6455"))
			for t:float in [-1.,1.]:
				var u:=a+edge*t
				var v:=b+edge*t
				panel(u,v,v+Y*.68,u+Y*.68,edge*t,STEEL)
				rod(u+Y*.68,v+Y*.68,.084,OCHRE,4)
				rod(v+Y*.65,Vector3(u.x,11.,s*1.65),.043,CABLE)
			rod(Vector3(-1.45,11.12,s*1.64),Vector3(1.41,11.12,s*1.64),.18,STEEL,4)
			rod(Vector3(-1.45,11.12,s*1.64),Vector3(-3.84,1.38,s*2.54),.151,RUST,4)
		rod(Vector3(13.7,9.31,-1.65),Vector3(13.7,9.31,1.65),.369,STEEL,8)
		timber(Vector3(.25,11.44,0.),Vector3(4.03,.26,4.03),TEAL)
		var head_at:=Vector3(1.65,9.67,0.)
		var bottom:=Vector3(18.95,-3.78,0.)
		var axis:=(head_at-bottom).normalized()
		var normal:=axis.cross(Z)
		for side:float in [-1.,1.]:
			lattice(bottom+Z*.73*side,head_at+Z*.73*side,1.16,.138,19)
			rod(head_at+Z*.74*side,head_at+Z*1.96*side,.94,STEEL,10)
			rod(head_at+Z*1.94*side,head_at+Z*2.05*side,.42,OCHRE,8)
		# Loaded cups ascend on top. Empty cups return below the girder.
		for i in 17:
			var a:=bottom.lerp(head_at,(i+.55)/17.)
			if a.y< -1.35:continue
			for side:float in [-1.,1.]:
				var p:=a+normal*.56*side
				var q:=p+normal*.61*side-axis*.44*side
				var rim:=Z*.59
				var lip:=p+axis*.47*side
				var high:=q+axis*.87*side
				panel(q-rim,q+rim,high+rim,high-rim,normal*side,STEEL)
				panel(q-rim,q+rim,p+rim,p-rim,-axis*side,STEEL)
				for v:float in [-1.,1.]:
					var e:=rim*v
					panel(p+e,q+e,high+e,lip+e,e,STEEL)
				rod(high-rim,high+rim,.055,OCHRE,4)
				if side>0.:panel(high-rim,high+rim,lip+rim,lip-rim,axis,TILL)
		hand(Vector3(6.1,1.39,3.36),.44)
		hand(Vector3(-8.35,1.39,-3.69),1.37)

	func scow(loaded:bool)->void:
		# Coamings rise above a recessed well. The laden barge rides lower.
		var deck:=.76 if loaded else 1.28
		var rim:=deck+.46
		for s:float in [-1.,1.]:
			timber(Vector3(0.,(deck-.49)*.5,2.67*s),Vector3(21.,deck+.49,.66),HULL)
			timber(Vector3(0.,deck,2.67*s),Vector3(21.,.11,.76),DECK)
			timber(Vector3(0.,deck+.22,2.41*s),Vector3(20.44,.46,.16),RUST)
			timber(Vector3(0.,rim,2.41*s),Vector3(20.54,.088,.24),OCHRE)
			timber(Vector3(0.,deck*.57,3.02*s),Vector3(21.,.127,.097),CABLE)
			var a:=X*s*10.21
			timber(a+Y*(rim*.5),Vector3(.19,rim,5.05),STEEL)
			var d:=X*s*10.5+Y*deck
			var e:=X*s*12.5+Y*(deck+.22)
			panel(d-Z*3.,d+Z*3.,e+Z*1.94,e-Z*1.94,Y,DECK)
			panel(e-Z*1.94,e+Z*1.94,e+Z*1.94-Y*1.86,e-Z*1.94-Y*1.86,X*s,HULL)
			for v:float in [-1.,1.]:
				var c:=d+Z*v*3.
				var q:=e+Z*v*1.94
				panel(c,q,q-Y*1.86,c-Y*1.65,Z*v,HULL)
				rod(c,q,.08,CABLE)
				bollard(d+X*.85*s+Z*1.44*v+Y*.09)
			timber(d-X*.17*s,Vector3(.34,.08,5.99),DECK)
		timber(Vector3(0.,.037,0.),Vector3(20.49,.08,4.73),Color("4e4240"))
		if loaded:
			# Broad irregular ridge of dredged till below the chutes.
			var last:=PackedVector3Array()
			for i in 15:
				var row:=PackedVector3Array()
				var h:=pow(maxf(0.,sin(PI*i/14.)),.32)
				for j in 5:
					var u:=.5*j-1.
					var y:=.62+.36*h+h*(1.-absf(u))*(1.1+.22*sin(i*1.87+j))
					row.append(Vector3(-10.19+i*20.38/14.,y,u*2.36+.34*h*(1.-absf(u))*sin(i*.9)))
					if i>0 and j>0:
						panel(last[j-1],row[j-1],row[j],last[j],Y,TILL.lightened(.045*((i+2*j)%3)))
				last=row
		else:
			for i in 10:
				timber(Vector3(i*2.-9.,.16,0.),Vector3(.18,.21,4.76),STEEL)

	func steamer()->void:
		# Rounded stern, raked bow and a raised rubbing strake.
		var sections:Array[Vector4]=[Vector4(-8.5,.26,1.44,-7.28),Vector4(-7.94,1.22,1.38,-6.91),
			Vector4(-6.43,1.79,1.28,-6.05),Vector4(-4.22,2.09,1.11,-4.17),Vector4(-.06,2.19,1.16,-.05),
			Vector4(3.87,2.01,1.36,3.71),Vector4(6.12,1.54,1.54,5.61),Vector4(7.54,.83,1.76,6.94),
			Vector4(8.5,.051,1.97,7.73)]
		for s:float in [-1.,1.]:
			var prev:=PackedVector3Array()
			for m in sections:
				var a:=Vector3(m.x,m.z,m.y*s)
				var b:=Vector3(m.w,-.46,m.y*.76*s)
				var row:=PackedVector3Array([b,b.lerp(a,.34),a-Y*.44,a-Y*.27,a,
					a-Z*.11*s,Vector3(m.x,.88,m.y*s*.89),Vector3(m.x,.88,0.)])
				if not prev.is_empty():
					for i in 7:
						var tint:Color=[PRIMER,HULL,CABLE,TEAL,PAINT,STEEL,DECK][i]
						panel(prev[i],prev[i+1],row[i+1],row[i],Y if i==4 or i==6 else Z*s,tint)
					rod(prev[2],row[2],.126,CABLE,6)
				prev=row
		rod(Vector3(-7.28,-.46,0.),Vector3(-8.5,1.44,0.),.26,HULL,8)
		rod(Vector3(7.73,-.46,0.),Vector3(8.5,1.94,0.),.105,CABLE,6)
		timber(Vector3(-.02,1.49,0.),Vector3(8.18,1.24,2.93),PAINT)
		timber(Vector3(-.02,2.14,0.),Vector3(8.41,.14,3.01),TEAL)
		cabin_box(Vector3(2.38,2.19,0.),2.48,2.74,OAK)
		funnel(Vector3(-1.39,2.22,0.),5.27,.529)
		for s:float in [-1.,1.]:
			for i in 5:
				var q:=Vector3(-3.24+i*1.53,1.58,1.48*s)
				rod(q,q+Z*s*.061,.231,RUST,8)
				rod(q+Z*s*.062,q+Z*s*.098,.176,GLASS,8)
			var vent:=Vector3(-2.85,2.22,s*.84)
			rod(vent,vent+Y*1.41,.18,PAINT,8)
			rod(vent+Y*1.41-X*.15,vent+Y*1.41+X*.37,.287,PAINT,8)
			rod(vent+Y*1.41+X*.37,vent+Y*1.41+X*.4,.225,RUST,8)
			bollard(Vector3(-6.84,.88,s*1.11))
		rod(Vector3(-5.11,.88,0.),Vector3(-5.11,2.21,0.),.182,STEEL)
		rod(Vector3(-5.11,2.1,-.67),Vector3(-5.11,2.1,.67),.102,CABLE)
		rod(Vector3(5.19,.88,0.),Vector3(4.95,6.16,0.),.083,OAK)
		rod(Vector3(5.,5.51,-.74),Vector3(5.,5.51,.74),.062,OAK)
		rod(Vector3(4.95,6.16,0.),Vector3(8.21,1.84,0.),.032,CABLE,4)
		hand(Vector3(-5.5,.88,.86),.96)
