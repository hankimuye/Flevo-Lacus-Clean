extends RefCounted
## Local reading of Schokland-P14. The nominal table point is just east
## of a modelled bank. See design/Schokland_06I.md for the display offsets.
const Places=preload("res://scripts/plek_06G.gd")
const REF:=Vector2(12517.,1446.)
const FIELD:=Vector2(-950.,100.)
const HOUSE:=Vector2(-850.,-300.)
const HEARTH:=Vector2(-520.,50.)
const CENTER:=Vector2(-435.,45.)
const ANGLE:=-.27

# Four independent visibility weights. There is a genuine gap in the
# illustration. The sequence does not imply continuous residence.
static func activities(t:float)->Vector4:
	return Vector4(Places.window(t,-3699.,-3639.,-3559.,-3449.),
		Places.window(t,-2549.,-2469.,-2269.,-2199.),
		Places.window(t,-2429.,-2369.,-2189.,-2019.),
		Places.window(t,-1999.,-1889.,-1779.,-1699.))

static func lens(t:float)->float:
	return Places.window(t,-3899.,-3699.,-1659.,-1249.)

static func local_weight(t:float)->float:
	return Places.window(t,-3939.,-3739.,-1549.,-1359.)

static func belt(t:float)->float:
	return Places.window(t,-2319.,-1959.,-1759.,-1509.)

static func clearing(p:Vector2,active:Vector4)->float:
	var q:=p-REF
	var home:=1.-smoothstep(440.,660.,q.distance_to(HOUSE+Vector2(140.,155.)))
	var field:=1.-smoothstep(460.,650.,q.distance_to(FIELD))
	var bank:=1.-smoothstep(385.,565.,q.distance_to(HEARTH))
	return maxf(maxf(active.x*home,active.y*field),maxf(active.z*field,active.w*bank))
