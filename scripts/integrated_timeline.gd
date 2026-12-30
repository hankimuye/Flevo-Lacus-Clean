extends "res://scripts/main.gd"
## Complete Holocene-to-modern proof of concept; older ice age trials stay separate.
const Early=preload("res://scripts/integrated_early_surface.gd")
const EARLY_OFFSET:=6.0
var early:Node3D
var integrated_ready:=false

func _ready()->void:
	super._ready()
	if not ready_ok:return
	early=Early.new()
	early.name="EarlyGeography"
	add_child(early)
	if not early.configure(landscape.water.material_override):
		ready_ok=false
		push_error("Integrated early geography could not be configured")
		get_tree().quit(1)
		return
	# The world uses local coordinates at every date. Initial bearing matches the previous regional scene.
	orbit_camera.set_azimuth(180.0-rad_to_deg(asin(0.060922688058304024)))
	var labels:Array[String]=["9,000 BCE","2027 CE"]
	interface.configure_timeline_range(EARLY_OFFSET+timeline_stages.size()-1,labels)
	interface.feedback.text="Drag to rotate • variable date scale"
	integrated_ready=true
	apply_date(Early.START)

func apply_date(date:float)->void:
	if not integrated_ready:
		super.apply_date(date)
		return
	if date>=Early.END:
		early.visible=false
		engineering.visible=true
		super.apply_date(date)
		return
	early.visible=true
	selected_date=clampf(roundf(date),Early.START,Early.END-1)
	early.select_year(int(selected_date))
	landscape.visible=false
	corrected_surface.visible=false
	modern_surface.visible=false
	corrected_active=false
	modern_active=false
	engineering.clear_stage()
	engineering.visible=false
	drainage.set_active(false,selected_date)
	interface.modern_building_credit.visible=false
	_set_relief_lighting(false)
	orbit_camera.set_radius(Early.authored_radius(selected_date))
	_show_selected_date()

func _show_selected_date()->void:
	if not integrated_ready:
		super._show_selected_date()
		return
	if selected_date>=Early.END:
		super._show_selected_date()
		interface.slider.set_value_no_signal(interface.slider.value+EARLY_OFFSET)
		return
	var k:int=early.interval_index
	interface.show_state(Timeline.display_date(selected_date),float(k)+early.fraction)
	if Early.YEARS.has(int(selected_date)):
		interface.notice.text="RCE SOURCE MAP • SAMPLE-BASED LAND / WATER AND LANDFORM COLOURS"
	else:
		interface.notice.text="ILLUSTRATIVE SHORELINE BETWEEN %s AND %s"%[Timeline.display_date(Early.YEARS[k]),Timeline.display_date(Early.YEARS[k+1])]
	interface.notice.text+="\nSCHEMATIC ELEVATION • NOT MEASURED HISTORICAL HEIGHT OR VEGETATION"
	if selected_date>=Early.ZOOM_START:
		interface.notice.text+="\nAUTHORED APPROACH TO URK • TRANSITION TO LOCAL TERRAIN COLOURS"

func _request_slider(p:float)->void:
	if p>=EARLY_OFFSET:
		super._request_slider(p-EARLY_OFFSET)
		return
	var k:=clampi(floori(p),0,Early.YEARS.size()-2)
	pending_date=roundf(lerpf(float(Early.YEARS[k]),float(Early.YEARS[k+1]),p-k))
	has_pending=true

func _keyboard_date(key:int,control:bool)->void:
	var base:=pending_date if has_pending else selected_date
	if key==KEY_HOME:
		pending_date=Early.START
		has_pending=true
		return
	if key==KEY_END:
		super._keyboard_date(key,control)
		return
	var backward:=key in [KEY_LEFT,KEY_DOWN,KEY_PAGEDOWN]
	if base<Early.END or (base==Early.END and backward):
		pending_date=Early.START if backward else Early.END
		if backward:
			for i in range(Early.YEARS.size()-1,-1,-1):
				if Early.YEARS[i]<base:
					pending_date=Early.YEARS[i]
					break
		else:
			for y in Early.YEARS:
				if y>base:
					pending_date=y
					break
		has_pending=true
		return
	super._keyboard_date(key,control)
