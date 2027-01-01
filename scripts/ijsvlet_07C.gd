extends Node3D
## Urker ijsvlet, c. 1900. Drawing metres, bow -Z, runners on y = 0.
## The oak hull size, glij-ijzers and trekzelen follow Flevoland Erfgoed.
## https://www.flevolanderfgoed.nl/home/kunst/noordoostpolder/urk/hulp-en-steen.html
## Illustrative crew, seating, colours and provisions.
const Werf=preload("res://scripts/kogge_06L.gd")
const X:=Vector3.RIGHT
const Y:=Vector3.UP
const Z:=Vector3.BACK
const MANNEN:=10
const BANK:=1.15
const IJZER:=Color("38434a")
const JAS:=Color("193852")
const BROEK:=Color("273346")
const LAARS:=Color("382d28")
const WANT:=Color("9e572a")
const TOUW:=Color("764224")
const KOPER:=Color("e4a344")
# At Ramspol the crew can leave the boat behind. Pose the walkers
# relative to the stationary hull, so a change of heading or map scale
# affects the entire walking group without changing the moored boat.
var te_voet:=0.
var ploeg:=Transform3D.IDENTITY
var _lopers:=Transform3D.IDENTITY
var romp:MeshInstance3D
var jassen:Array[MultiMesh]=[]
var bovenbeen:MultiMesh
var onderbeen:MultiMesh
var laarzen:MultiMesh
var mouwen:MultiMesh
var handen:MultiMesh
var trekzelen:MultiMesh
var riemen:MultiMesh
var schaduw:MultiMesh

func _groep(label:String,vorm:ArrayMesh,aantal:int)->MultiMesh:
	var deel:=MultiMeshInstance3D.new()
	deel.name=label
	var groep:=MultiMesh.new()
	groep.transform_format=MultiMesh.TRANSFORM_3D
	groep.mesh=vorm
	groep.instance_count=aantal
	deel.multimesh=groep
	deel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(deel)
	return groep

func bouw()->void:
	if romp!=null:return
	romp=MeshInstance3D.new()
	romp.name="EikenVlet"
	romp.mesh=Vorm.new().schuit()
	add_child(romp)
	for i in 2:
		jassen.append(_groep("IJslopers"+str(i+1),Vorm.new().visser(i),5))
	bovenbeen=_groep("Broeken",Vorm.new().deel(.125,.108,BROEK),20)
	onderbeen=_groep("Kappen",Vorm.new().deel(.116,.08,LAARS),20)
	laarzen=_groep("Schoenen",Vorm.new().schoen(),20)
	mouwen=_groep("Mouwen",Vorm.new().deel(.096,.081,JAS),40)
	handen=_groep("Wanten",Vorm.new().want(),20)
	trekzelen=_groep("Trekzelen",Vorm.new().deel(.026,.026,TOUW),8)
	riemen=_groep("Roeiriemen",Vorm.new().riem(),6)
	schaduw=_groep("Contact",Vorm.new().vlek(),11)
	beweeg(0.,0.,0.,0.)

# Each limb spans two joints. The local y axis runs between them.
func _staaf(groep:MultiMesh,i:int,a:Vector3,b:Vector3)->void:
	var as_y:=b-a
	var as_x:=as_y.cross(Z if absf(as_y.normalized().z)<.98 else X).normalized()
	groep.set_instance_transform(i,_lopers*Transform3D(Basis(as_x,as_y,as_x.cross(as_y).normalized()),a))

func _knik(a:Vector3,b:Vector3,richting:Vector3,lengte:float)->Vector3:
	var d:=a.direction_to(b)
	var hoogte:=sqrt(maxf(.001,lengte*lengte-.25*a.distance_squared_to(b)))
	return (a+b)*.5+richting.slide(d).normalized()*hoogte

# Sample every pose directly from the journey clock, including boarding.
# Eight pullers and two pushers move alongside the hull before stepping in.
# The crew can board on the ice, before the hull reaches open water.
func beweeg(t:float,varen:float,lopen:float,water:float)->void:
	_lopers=ploeg if te_voet>0. else Transform3D.IDENTITY
	var uit:=smoothstep(.76,1.,water)*smoothstep(.86,1.,varen)
	var slag:=TAU*t*.62
	romp.position.y=water*(-.234+.016*sin(slag))
	var vlak:=maxf(.001,1.-water)
	schaduw.set_instance_transform(0,Transform3D(Basis.from_scale(Vector3(1.11*vlak,1.,4.32*vlak)),Vector3(.1,.009,.05)))
	trekzelen.visible_instance_count=8 if varen<.39 and te_voet<.18 else 0
	riemen.visible_instance_count=6 if uit>.001 else 0
	for i in MANNEN:
		_man(i,t,varen,lopen,slag,uit)

func _man(i:int,t:float,v:float,tempo:float,slag:float,uit:float)->void:
	var rij:=i>>1
	var kant:float=-1. if i%2==0 else 1.
	var duwer:=rij==4
	var roeier:=rij>0 and rij<4
	var bank:=(rij-2)*BANK
	var stap:=TAU*t*.86+i*2.35
	var wissel:=.029*(3-rij if not duwer else 0)+.016*(i%2)
	var langs:=smoothstep(wissel,.52+wissel,v)
	var aan:=smoothstep(.48+wissel,.89+wissel,v)
	var draai:=smoothstep(.015,.39,v)
	var pas:=maxf(tempo,sin(PI*langs))*(1.-aan)
	var druk:=.5+.5*cos(stap*2.)
	var trek:=Vector3(kant*(1.32-.235*rij),0.,-9.08+rij*1.35+.19*kant)
	if duwer:trek=Vector3(kant*.52,0.,4.64+.10*kant)
	if te_voet>0.:
		var rijpad:=Vector3(kant*1.14,0.,-9.08+rij*1.35+.19*kant)
		if duwer:
			# Pass outside both gunwales before joining the other pairs.
			trek.x=kant*(.52+.99*smoothstep(.02,.21,te_voet)-.37*smoothstep(.78,1.,te_voet))
			trek.z=lerpf(trek.z,rijpad.z,smoothstep(.15,1.,te_voet))
		else:trek=trek.lerp(rijpad,smoothstep(.10,.52,te_voet))
	var voet:=trek.lerp(Vector3(1.38*kant,0.,bank),langs)
	# Clear the sharp post as each pair passes the prow or stern.
	voet.x+=kant*.52*sin(PI*langs)
	var heup:=voet+Y*(.885-.045*druk*pas)
	heup=heup.lerp(Vector3(kant*.355,.82+romp.position.y,bank),aan)
	heup.y+=.48*sin(PI*aan)
	var bocht:=Basis(Y,-kant*PI*draai)
	var leun:=lerpf((.18+.32*pas)*(1.-langs),(.055+.26*tempo*uit*cos(slag)) if roeier else .03,aan)
	leun=lerpf(leun,.055+.066*pas,smoothstep(.02,.28,te_voet))
	var jas:=Transform3D(bocht*Basis(X,-leun),heup)
	jassen[(rij+i)%2].set_instance_transform(rij,_lopers*jas)
	var grond:=maxf(.001,1.-aan)
	schaduw.set_instance_transform(i+1,_lopers*Transform3D(Basis.from_scale(Vector3(.33*grond,1.,.51*grond)),voet+Vector3(.08,.013,.03)))
	if not duwer and v<.39 and te_voet<.18:
		var oog:=Vector3(.086*kant,1.,-4.18)
		var zeel:=jas*Vector3(.22*kant,.39,.09)
		_staaf(trekzelen,i,oog,zeel.lerp(oog,smoothstep(.04,.4,maxf(v,te_voet*2.15))))
	# Every rowlock is the fulcrum of the oar. A submerged blade travels
	# aft on the power stroke and lifts free for the recovery.
	var dol:=Vector3(kant*(.99-.026*bank*bank),1.09+romp.position.y,bank+.18)
	var voor:=.445*cos(slag)*tempo
	var laag:=.18+tempo*(.12+.128*sin(slag))
	var richting:=Vector3(kant*sqrt(1.-laag*laag-voor*voor),-laag,-voor)
	if roeier and uit>.001:
		var op:=Y.slide(richting).normalized()
		var as_riem:=Basis(richting,op,richting.cross(op))
		riemen.set_instance_transform(i-2,Transform3D(as_riem.scaled_local(Vector3(uit,1.,1.)),dol))
	for j in 2:
		var s:float=-1. if j==0 else 1.
		var n:=2*i+j
		var dij:=heup+bocht.x*.114*s
		var enkel:=voet+bocht*Vector3(.129*s,.105+.145*pas*maxf(0.,s*sin(stap)),.34*s*cos(stap)*pas)
		# Step one foot over the gunwale first, then bring the other in.
		var over:=aan+kant*s*.137*sin(PI*aan)
		enkel=enkel.lerp(heup+bocht*Vector3(s*.121,-.375,-.49),over)
		enkel.y+=.71*sin(PI*over)
		var knie:=_knik(dij,enkel,-bocht.z+Y*aan,.441)
		_staaf(bovenbeen,n,dij,knie)
		_staaf(onderbeen,n,knie,enkel)
		laarzen.set_instance_transform(n,_lopers*Transform3D(bocht,enkel))
		var schouder:=jas*Vector3(.206*s,.49,0.)
		var greep:=jas*Vector3(.21*s,.31,-.23)
		if duwer:greep=greep.lerp(Vector3(.105*s+.06*kant,1.08,4.14),1.-smoothstep(0.,.26,v))
		if te_voet>0.:
			var slinger:=Vector3(.282*s,-.052,-.079-.30*s*cos(stap)*pas)
			greep=greep.lerp(heup+slinger,smoothstep(.0,.20,te_voet))
		var hand:=heup+bocht*Vector3(.19*s,.165,-.405)
		if roeier:hand=hand.lerp(dol-richting*(.68+.086*s*kant),uit)
		greep=greep.lerp(hand,aan)
		var elleboog:=_knik(schouder,greep,bocht.x*.47*s-Y+bocht.z*(1.-aan),.332)
		_staaf(mouwen,n*2,schouder,elleboog)
		_staaf(mouwen,n*2+1,elleboog,greep)
		handen.set_instance_transform(n,_lopers*Transform3D(bocht,greep))

class Vorm:
	extends Werf.Cog

	func deel(breed:float,smal:float,kleur:Color)->ArrayMesh:
		form([Vector4(0.,-.083,breed,breed),Vector4(0.,1.085,smal,smal)],kleur,0.,6)
		return mesh()

	func schoen()->ArrayMesh:
		timber(Vector3(0.,-.022,-.067),Vector3(.169,.122,.32),LAARS)
		timber(Vector3(0.,-.092,-.069),Vector3(.174,.027,.338),IJZER)
		return mesh()

	func want()->ArrayMesh:
		rod(Y*-.081,Y*.085,.084,WANT,6)
		return mesh()

	func vlek()->ArrayMesh:
		form([Vector4(0.,-.0005,1.,1.),Vector4(0.,0.,1.,1.)],Color.WHITE,0.,12)
		var vlak:=mesh()
		var verf:=StandardMaterial3D.new()
		verf.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		verf.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		verf.albedo_color=Color(.095,.198,.28,.32)
		vlak.surface_set_material(0,verf)
		return vlak

	func visser(soort:int)->ArrayMesh:
		var kraag:=Color("b5542d") if soort else Color("cd9b54")
		var wol:=Color("304e67") if soort else JAS
		var vel:=Color("dd9768")
		form([Vector4(0.,-.083,.216,.186),Vector4(0.,.24,.211,.156),
			Vector4(0.,.467,.266,.179),Vector4(0.,.56,.166,.14)],wol)
		# Woollen scarf, wind-burned face, turned-up brim, peaked cap.
		form([Vector4(0.,.533,.189,.161),Vector4(0.,.617,.165,.146)],kraag,-.021)
		form([Vector4(0.,.607,.098,.116),Vector4(0.,.69,.142,.144),
			Vector4(0.,.797,.131,.14)],vel,-.032)
		timber(Vector3(0.,.697,-.173),Vector3(.049,.046,.048),vel)
		if soort:form([Vector4(0.,.571,.08,.08),Vector4(0.,.665,.143,.125)],LAARS,-.062)
		var muts:=Color("262831") if soort else Color("233c56")
		form([Vector4(0.,.746,.164,.174),Vector4(0.,.803,.165,.176),
			Vector4(0.,.891,.126,.136),Vector4(0.,.917,.057,.058)],muts,-.025)
		if soort:timber(Vector3(0.,.76,-.157),Vector3(.26,.029,.161),muts)
		else:rod(Vector3(0.,.79,-.025),Vector3(0.,.824,-.025),.165,Color("55728a"),8)
		for s:float in [-1.,1.]:
			rod(Vector3(.134*s,.46,-.136),Vector3(.18*s,.21,-.104),.023,HEM,4)
			rod(Vector3(.124*s,.52,.109),Vector3(.155*s,.22,.115),.022,HEM,4)
		return mesh()

	func riem()->ArrayMesh:
		rod(X*-.83,X*2.41,.039,PLANK,6)
		rod(X*-.14,X*.16,.056,PITCH)
		rod(X*-.85,X*-.60,.041,RAIL)
		timber(X*2.40,Vector3(.72,.204,.056),RAIL)
		return mesh()

	func zak(p:Vector3)->void:
		form([Vector4(p.x,p.y,.163,.137),Vector4(p.x,p.y+.309,.232,.203),
			Vector4(p.x+.034,p.y+.5,.079,.072),Vector4(p.x+.049,p.y+.605,.119,.10)],CLOTH,p.z,6)
		rod(p+Vector3(.034,.482,0.),p+Vector3(.034,.522,0.),.10,TOUW,6)
		rod(p+Vector3(.019,.296,0.),p+Vector3(.019,.343,0.),.234,Color("99451f"),6)

	# Z, half beam, sheer, depth of the flat bottom. Clinker-built skin.
	const SPANTEN:=[Vector4(-4.18,.042,1.19,.52),Vector4(-3.64,.481,1.107,.306),
		Vector4(-2.87,.745,1.039,.176),Vector4(-1.78,.913,.985,.156),
		Vector4(0.,.98,.951,.156),Vector4(1.78,.913,.985,.156),
		Vector4(2.87,.745,1.039,.176),Vector4(3.64,.481,1.107,.306),Vector4(4.18,.042,1.19,.52)]

	func rand(q:Vector4,s:float,u:float)->Vector3:
		return Vector3(q.y*s*(.67+.33*sin(PI*.5*u)),lerpf(q.w,q.z,u),q.x)

	func schuit()->ArrayMesh:
		var hout:=[Color("2e2722"),Color("442f24"),Color("533726"),Color("643822"),Color("844524"),Color("382826")]
		for s:float in [-1.,1.]:
			for i in range(1,SPANTEN.size()):
				var a:Vector4=SPANTEN[i-1]
				var b:Vector4=SPANTEN[i]
				for j in 6:
					var d:=j/6.
					var p:=rand(a,s,d)
					var q:=rand(b,s,d)
					var lip:=Vector3(.02*s,.012,0.)
					panel(p,q,q+lip,p+lip,-Y,PITCH)
					panel(p+lip,q+lip,rand(b,s,d+1./6.),rand(a,s,d+1./6.),X*s,hout[j])
				var ra:=rand(a,s,1.)
				var rb:=rand(b,s,1.)
				rod(ra,rb,.044,PLANK)
				rod(ra-Y*.125,rb-Y*.125,.023,RAIL)
				var binnen:=X*s*.053
				panel(ra-binnen,rb-binnen,rand(b,s,.1),rand(a,s,.1),-X*s,OAK)
				panel(rand(a,s,.12),rand(b,s,.12),Vector3(0.,b.w+.10,b.x),Vector3(0.,a.w+.10,a.x),Y,PLANK)
				rod(ra-binnen,rand(a,s,.12)-binnen,.039,PITCH)
			# Pair of iron-edged runners, curving up at either end.
			var lijn:Array[Vector4]=[Vector4(.32*s,.30,-3.69,.067),Vector4(.32*s,.11,-3.16,.085),
				Vector4(.32*s,.11,3.16,.085),Vector4(.32*s,.30,3.69,.067)]
			tube(lijn,PITCH,6)
			for k in lijn.size():
				lijn[k].y-=.078
				lijn[k].w=.034
			tube(lijn,IJZER,4)
			rod(Vector3(0.,.48,4.18*s),Vector3(0.,1.322,4.18*s),.066,PITCH,6)
			rod(Vector3(0.,1.20,4.18*s),Vector3(0.,1.26,4.18*s),.069,KOPER,6)
			timber(Z*3.35*s+Y*.64,Vector3(.812,.075,.94),OAK)
			for i in range(-1,2):
				var dol:=Vector3(s*(.99-.026*i*i*BANK*BANK),.98,BANK*i+.18)
				rod(dol,dol+Y*.157,.041,IJZER)
		for i in range(-2,3):
			var z:=BANK*i
			timber(Vector3(0.,.74,z),Vector3(1.84-.055*z*z,.083,.32),RAIL)
		for i in range(-2,3):
			timber(Vector3(.177*i,.292,0.),Vector3(.163,.029,5.55),OAK if i%2 else PLANK)
		zak(Vector3(-.155,.70,3.41))
		zak(Vector3(.128,.711,3.57))
		for k in 3:
			var r:=.26-.046*k
			for i in 10:
				var p:=Vector3(.038,.731,-3.25)
				var h:=X*r
				rod(p+h.rotated(Y,TAU*i/10.),p+h.rotated(Y,TAU*(i+1)/10.),.022,HEM,4)
		return mesh()
