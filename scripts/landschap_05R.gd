extends "res://scripts/landschap_05Q.gd"
## Calendar time belongs to the two dated series. The intervening camera
## movement only uses phase and elapsed display seconds.
const PLAY_TILL:=280012
const FIRST_ICE_SECONDS:=18.
const ICE_WINDOW:="ca. 188.000–130.000 v.Chr."
const TILL_START:=.46
const TILL_END:=.938
# End phase, seconds per full unit of phase. The camera/ice are at rest
# at the changes of pace. Reuse the 05Q clock after the local view.
const PACES:=[[.54,78.],[.70,18./.16],[.80,78.],[.84,8./.04]]
var till_trip:=false

func _add_saalien_periods()->void:
	book.add_item("Speel de vorming van de Urker bult af",PLAY_TILL)
	super._add_saalien_periods()

func _book_date(index:int)->void:
	if book.get_item_id(index)!=PLAY_TILL:
		super._book_date(index)
		return
	book.select(0)
	board.touring=false
	_go_stage(TILL_START)
	till_trip=true
	_play()

func _early_caption(t:int)->void:
	super._early_caption(t)
	if episode_active and t<Saal.MODEL_START:
		# The same interval remains visible even as the phase text changes.
		evidence.text=ICE_WINDOW

func _next_counter(delta:float)->float:
	if counter<Saal.LAST_MODEL:
		var rate:=(Saal.LAST_MODEL-Saal.BEGIN)/FIRST_ICE_SECONDS
		return minf(Saal.LAST_MODEL,counter+clampf(delta,0.,.25)*rate)
	return super._next_counter(delta)

func _episode_step(p:float,delta:float)->float:
	var remaining:=clampf(delta,0.,.25)
	for segment in PACES:
		var limit:float=segment[0]
		if p>=limit:continue
		var pace:float=segment[1]
		var seconds:=(limit-p)*pace
		if remaining<seconds:return p+remaining/pace
		remaining-=seconds
		p=limit
	return super._episode_step(p,remaining)

func _present_date()->void:
	# A date choice or manual scrub cancels the stop. Pausing, resuming
	# or changing the camera keeps it. Normal full playback never arms it.
	if not self_driven:till_trip=false
	super._present_date()

func _select_episode(p:float)->void:
	var reached:=self_driven and till_trip and p>=TILL_END
	super._select_episode(TILL_END if reached else p)
	if reached:
		till_trip=false
		_pause()
