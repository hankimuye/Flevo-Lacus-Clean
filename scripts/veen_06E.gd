extends RefCounted
## Broad regional illustration. See design/Vegetatie_06E.md. The final
## 06C date remains the last pollen-based key for that separate sequence.
const START:=-1499.
const END:=1438.

static func sample(seq,t:float,stage:float)->Dictionary:
	if stage>=0. or t<=START or not is_finite(t) or t>=END:
		var old:Dictionary=seq.context(t,stage)
		# Continue the last style into the wetland interpretation instead
		# of letting the pilot fade away just before 1500 BCE.
		if t> -1899. and old.mode=="regional":old.strength=1.
		return old
	var late:=smoothstep(950.,1250.,t)
	var edge:=smoothstep(1080.,1340.,t)
	var base:Vector4=seq.weights[-1]
	# No new species chronology during the gap. Open peat and a narrow
	# riparian fringe follow the changing ground and lake geometry.
	return {"mode":"peat","strength":1.-smoothstep(1340.,END,t),
		"style":base.lerp(Vector4(.21,.17,.22,.46),edge),
		"clearance":late,"deer":0.}

# Relative proximity to existing settlement symbols, calculated once.
# Drawing a clearing never relies on whether houses are visible.
static func vicinity(point:Vector2,places:Array)->Vector2:
	var weight:=Vector2.ZERO
	for place in places:
		if place.kind=="region" and place.id!="sch":continue
		var d:=point.distance_to(Vector2(place.x,place.z))
		var core:bool=place.id=="urk" or place.id=="sch"
		var span:=1750. if core else 960.
		var v:=1.-smoothstep(400.,span,d)
		if place.start<=1050:weight.x=maxf(weight.x,v)
		else:weight.y=maxf(weight.y,v)
	return weight

static func opening(t:float,near:Vector2)->float:
	return maxf(near.x*smoothstep(930.,1050.,t),near.y*smoothstep(1260.,1325.,t))
