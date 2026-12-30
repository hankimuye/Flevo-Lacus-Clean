extends RefCounted
## Crossed ard marks, ditch strips and a temporary fishing site. Colours
## and proportions are map symbols, never a tracing of an excavation plan.
const Form=preload("res://scripts/fauna_vorm_06F.gd")

static func furrows()->ArrayMesh:
	var a:=Builder.new()
	a.cultivate()
	return a.mesh()

static func channels()->ArrayMesh:
	var a:=Builder.new()
	for i in 2:
		var x:float=(i-.5)*.51
		a.strip(Vector3(x,0.,-1.82),Vector3(x,0.,1.79),.107,.018,Color("82633f"))
		a.strip(Vector3(x,0.,-1.74),Vector3(x,0.,1.74),.052,.026,Color("384c41"))
	return a.mesh()

static func stakes()->ArrayMesh:
	var a:=Builder.new()
	for j in [-1.,1.]:
		for i in 10:
			var p:=Vector3(.05+.098*i,0.,j*(.094+i*.098))
			var y:=.46+.085*sin(7.*i+j)
			a.tube([Vector4(p.x,-.14,p.z,.033),Vector4(p.x+.04,y,p.z,.025)],Color("835234"),5)
			if i>0:
				for k in 4:
					var v:=.15+k*.066
					a.tube([Vector4(p.x-.101,v,p.z-j*.098,.029),Vector4(p.x+.03,v+.02,p.z,.02)],Color("ac7040"),4)
	return a.mesh()

static func prints()->ArrayMesh:
	var a:=Builder.new()
	# Two halves per hoof. Uneven spacing and a slight bend in the trail.
	for i in 12:
		var x:=i*.289-1.60
		var z:=.16*sin(x*1.72)+(.137 if i%2==0 else -.137)
		for j in [-1.,1.]:
			var p:=Vector3(x,.027,z+j*.045)
			a.face(p+Vector3(-.085,0.,-.044),p+Vector3(-.09,0.,.04),p+Vector3(.095,0.,-.01*j),Vector3.UP,Color("65432c"))
	return a.mesh()

class Builder:
	extends Form.Sculpt
	func strip(a:Vector3,b:Vector3,w:float,y:float,tone:Color)->void:
		var n:=(b-a).cross(Vector3.UP).normalized()*w
		var last:=a+Vector3.UP*y
		for i in range(1,12):
			var p:=a.lerp(b,i/11.)+Vector3.UP*y+n*(.25*sin(i*.87)+.09*sin(2.4*i+a.x))
			face(last-n,last+n,p-n,Vector3.UP,tone)
			face(p-n,p+n,last+n,Vector3.UP,tone)
			last=p

	func cultivate()->void:
		var center:=Vector3.UP*.035
		for i in 40:
			var a:=edge(i*TAU/40.)+center
			var b:=edge((i+1)*TAU/40.)+center
			var soil:=Color("ad7444").darkened(.065+.025*sin(i*1.8))
			face(center,a,b,Vector3.UP,soil)
			face(a,b,b-2.*center,b,soil)
			face(a,b-2.*center,a-2.*center,a,soil)
		# A faint older direction, then the more visible last pass.
		# The outlines convey repeated cultivation, not the number of cuts.
		for i in range(-9,10):
			var x:=i*.31+.032*cos(i)
			var span:=1.68-.024*x*x
			strip(Vector3(x-.15,0.,-span),Vector3(x+.15,0.,span),.018,.044,Color("845432"))
		for i in range(-6,7):
			var z:=i*.25+.016*sin(i)
			var width:=3.05-.19*z*z
			var end:=-.67 if i==0 else width
			var a:=Vector3(-width,0.,z)
			var b:=Vector3(end,0.,z+.013*cos(i))
			strip(a,b,.026,.057,Color("613c27"))
			strip(a+Vector3.BACK*.045,b+Vector3.BACK*.045,.015,.059,Color("c68c50"))
		for i in 85:
			var p:=edge(i*2.39996)*(.963+.042*sin(7.*i))
			for j in [-1.,1.]:
				var w:=Vector3(.037,0.,.013*j)
				var end:=p+Vector3(.095*sin(i),.16+.073*sin(11.*i),j*.11)
				face(p-w,p+w,end,Vector3.UP,Color("b89543"))

	func edge(t:float)->Vector3:
		var x:=cos(t)
		var z:=sin(t)
		return Vector3(3.37*signf(x)*pow(absf(x),.46),0.,1.95*signf(z)*pow(absf(z),.46))*(1.+.037*sin(5.*t)+.018*cos(11.*t))
