extends Node3D
## Eastbound example on the north bank of the Urkervaart.
## https://www.urkeruitgaven.nl/canon/regulier-bereikbaar/
const Industry=preload("res://scripts/afslag_06V.gd").Industry
const OFS:=1.35
const START:=Vector2(1267.,469.)
const END:=Vector2(2291.,481.)
var bus:=MeshInstance3D.new()

class Coach:
	extends Industry
	const CREAM:=Color("ffe8b5")
	const RED:=Color("b23b26")
	func build()->ArrayMesh:
		var mid:=-E*.61
		# Two-tone coachwork, bonnet and a slightly crowned roof.
		block(mid,4.35,1.15,.52,1.47,RED)
		block(mid,4.37,1.17,1.34,1.43,METAL)
		block(mid,4.34,1.14,1.46,2.77,CREAM)
		block(mid,4.38,1.18,2.74,2.87,WHITE)
		block(mid,4.29,1.02,2.86,2.98,CREAM)
		block(E*4.25,.62,.77,.68,1.49,RED)
		block(E*4.38,.65,1.11,.5,.72,METAL)
		panel(E*4.89+U*.81,E,.51,.59,SHADE)
		for j in 5:panel(E*4.91+U*(.86+j*.11),E,.49,.032,METAL)
		for side:float in [-1.,1.]:
			var n:=S*side
			panel(E*3.75+n*.55+U*1.65,E,.47,.86,GLASS)
			panel(-E*4.97+n*.51+U*1.67,-E,.42,.8,GLASS)
			panel(E*4.91+n*.73+U*.85,E,.13,.22,CREAM)
			for j in 8:
				var p:=E*(-4.30+1.05*j)+n*1.16
				panel(p+U*1.59,n,.463,.96,GLASS)
				panel(p+n*.01+U*2.35,n,.463,.045,METAL)
				if side>0. and j==7:
					panel(p+U*.62,n,.46,.88,CREAM)
					panel(p+n*.02+U*.7,n,.35,.64,GLASS)
					panel(p+n*.03+U*.6,n,.035,1.96,SHADE)
			for x:float in [-3.02,3.98]:
				tube([Vector4(x,.52,side*.77,.52),Vector4(x,.52,side*1.22,.52)],SHADE,14)
				tube([Vector4(x,.52,side*1.22,.29),Vector4(x,.52,side*1.25,.29)],METAL,10)
				tube([Vector4(x,.52,side*1.25,.16),Vector4(x,.52,side*1.27,.16)],RED,8)
		return mesh()

func install(_b)->void:
	name="Urkerweg"
	bus.name="Lijnbus"
	bus.layers=1<<18
	bus.mesh=Coach.new().build()
	bus.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(bus)
	clear()

func clear()->void:
	hide()
	bus.hide()

static func position_at(t:float)->Vector2:
	# The straight shared by network.json and routes_05O.gdshaderinc.
	var x:=1383.+1000.*(t-1948.755)
	return START.lerp(END,(x-START.x)/(END.x-START.x))+Vector2.DOWN*OFS

static func _height(z:float)->float:
	# 05K polder.rgbaf stores signed distance 480-z along this reach.
	# Interpolate island_relief between 16 m terrain rows either side.
	var row:=floorf((z-8.)/16.)*16.+8.
	return 6.*lerpf(smoothstep(0.,44.,480.-row),smoothstep(0.,44.,464.-row),(z-row)/16.)

func refresh(b)->void:
	var t:float=b.year
	if not b.in_works or b.mode not in ["urk","follow"] or t<=1948.675 or t>=1948.82:
		clear()
		return
	var alpha:float=b._near_town()*smoothstep(1948.675,1948.696,t)*(1.-smoothstep(1948.794,1948.82,t))
	if alpha<.001:
		clear()
		return
	show()
	bus.show()
	var p:=position_at(t)
	var bank:=_height(p.y-1.1)
	var verge:=_height(p.y+1.1)
	bus.position=Vector3(p.x,(bank+verge)*.5+.02,p.y)
	bus.rotation=Vector3(atan2(bank-verge,2.2),-(END-START).angle(),0.)
	# Keep the coach opaque. At the eastern end of the view _near_town
	# is below one even at street level. Alpha blending would also draw
	# the far windows and wheels through the roof on Compatibility.
	bus.scale=Vector3.ONE*smoothstep(.001,.75,alpha)
