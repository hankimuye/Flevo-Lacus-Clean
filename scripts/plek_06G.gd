extends RefCounted
## Locations in regional display metres. Their difference from the published
## archaeological area centres is documented in design/Bewoning_06G.md.
enum Site { NONE, DUNE, LEVEE, HUNTERS }
# An illustrative clearing on dry terrain, not a recorded find site.
const HUNTERS:=Vector2(-1750.,1580.)
const DUNE:=Vector2(1740.,890.)
const LEVEE:=Vector2(-620.,9710.)
const DUNE_YEAR:=-5899.
const LEVEE_YEAR:=-4149.

static func window(t:float,a:float,b:float,c:float,d:float)->float:
	return smoothstep(a,b,t)*(1.-smoothstep(c,d,t))

static func hunters(t:float)->float:
	return window(t,-7439.,-7249.,-6700.,-6560.)

static func activity(t:float)->Vector2:
	# Presentation intervals within the excavated periods. These numbers
	# never measure the lifespan of an individual shelter.
	return Vector2(window(t,-6199.,-5999.,-5769.,-5529.),window(t,-4179.,-4159.,-4069.,-4029.))

static func wetland(t:float)->float:
	return window(t,-4500.,-4249.,-4000.,-3800.)

static func riverbank(p:Vector2)->float:
	return 1.-smoothstep(1020.,2030.,p.distance_to(LEVEE))

static func opening(p:Vector2)->Vector2:
	return Vector2(1.-smoothstep(385.,630.,p.distance_to(DUNE)),1.-smoothstep(490.,720.,p.distance_to(LEVEE)))

# Modelled onset ranges, not dates of individual farms. Fishing on the
# river starts before this example of cultivation and continues alongside it.
static func cultivation(t:float)->float:
	return window(t,-4239.,-4199.,-4079.,-3999.)

static func herding(t:float)->float:
	return window(t,-4199.,-4169.,-4079.,-3999.)

static func fishery(t:float)->float:
	return window(t,-4329.,-4269.,-4069.,-3979.)

static func clearing(p:Vector2)->Vector3:
	var d:=p-LEVEE
	return Vector3(1.-smoothstep(425.,630.,d.distance_to(Vector2(-641.,128.))),
		1.-smoothstep(263.,386.,d.distance_to(Vector2(568.,148.))),
		1.-smoothstep(130.,205.,d.distance_to(Vector2(365.,-260.))))
