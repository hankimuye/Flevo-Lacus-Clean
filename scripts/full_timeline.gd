extends "res://scripts/integrated_timeline.gd"
## Complete date selection from the Saalien to the 2027 presentation.
const Ice=preload("res://scripts/integrated_ice_surface.gd")
const DatedIce=preload("res://scripts/dated_ice_surface.gd")
const EarlierIce=preload("res://scripts/earlier_ice_surface.gd")
const ICE_OFFSET:=12.0
@export var enable_dated_motion:=false
@export var enable_earlier_motion:=false
var ice_age:Node3D
var full_ready:=false

func _ready()->void:
	super._ready()
	if not integrated_ready:return
	_layer_ready(&"holocene")
	ice_age=EarlierIce.new() if enable_earlier_motion else (DatedIce.new() if enable_dated_motion else Ice.new())
	ice_age.name="IceAgeGeography"
	add_child(ice_age)
	if not ice_age.configure():
		ready_ok=false
		push_error("Regional ice-age source data could not be configured")
		get_tree().quit(1)
		return
	_layer_ready(&"ice")
	var labels:Array[String]=["200,000 BCE","2027 CE"]
	interface.configure_timeline_range(ICE_OFFSET+EARLY_OFFSET+timeline_stages.size()-1,labels)
	interface.feedback.text="Drag to rotate • variable date scale"
	full_ready=true
	apply_date(Ice.YEARS[0])

# Only the extended regional sequence fills the old 30 to 25 ka gap.
func _has_climate_series()->bool:return false

func apply_date(date:float)->void:
	if not full_ready:
		super.apply_date(date)
		return
	if date>=Early.START:
		ice_age.visible=false
		super.apply_date(date)
		return
	var final_anchor:int=Ice.YEARS[-1]
	if (enable_dated_motion and DatedIce.is_intermediate(roundf(date))) or (enable_earlier_motion and EarlierIce.earlier_interval(roundf(date))>=0):
		selected_date=roundf(date)
		ice_age.select_motion(selected_date)
	elif _has_climate_series() and roundf(date)>Ice.YEARS[7] and roundf(date)<Ice.YEARS[8]:
		# Keep the preceding source in the reference atlas, with its own label.
		selected_date=roundf(date)
		ice_age.select_anchor(7)
	elif date>=final_anchor:
		selected_date=clampf(roundf(date),final_anchor,Early.START-1)
		ice_age.select_anchor(Ice.YEARS.size()-1)
	else:
		var index:=Ice.nearest_anchor(date)
		selected_date=Ice.YEARS[index]
		ice_age.select_anchor(index)
	ice_age.visible=true
	early.visible=false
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
	# Freeze the 11 ka source geometry while approaching the RCE crop.
	orbit_camera.set_view(Ice.authored_radius(selected_date),ice_age.centre_height())
	_show_selected_date()

func _show_selected_date()->void:
	if not full_ready:
		super._show_selected_date()
		return
	if selected_date>=Early.START:
		super._show_selected_date()
		interface.slider.set_value_no_signal(interface.slider.value+ICE_OFFSET)
		if selected_date==Early.START:
			interface.notice.text+="\nSOURCE REFINEMENT: LANDFORMS ARE NOT VEGETATION"
		return
	if enable_dated_motion and ice_age.moving_active:
		var k:int=ice_age.motion_left_index
		interface.show_state("~"+Timeline.display_date(selected_date),k+ice_age.motion_fraction)
		var source_label:="KRAPP MODEL" if k<DatedIce.FIRST_INDEX else "DATED-1"
		interface.notice.text="%s %d–%d KA BP • ILLUSTRATIVE MOVING ICE MARGIN"%[source_label,Ice.AGES[k],Ice.AGES[k+1]]
		interface.notice.text+="\nKRAPP LAND / WATER & BIOMES: %d KA BP MODEL HELD"%Ice.AGES[ice_age.motion_background_index]
		interface.notice.text+="\nILLUSTRATIVE RELIEF • NO OBSERVED INTERMEDIATE MARGIN"
		if k<DatedIce.FIRST_INDEX:interface.notice.text+="\nSPARSE MODEL DATES • TIMING IS ILLUSTRATIVE"
		return
	var i:int=ice_age.selected_index
	var p:=float(i)
	if i==Ice.YEARS.size()-1:
		p+=Ice.bridge_fraction(selected_date)
	if selected_date>Ice.YEARS[-1]:
		interface.show_state("~"+Timeline.display_date(selected_date),p)
		interface.notice.text="11 KA BP CLIMATE MODEL HELD • CAMERA APPROACH ONLY\nBROAD FOREST CONTEXT, NO DETAILED RIVERS OR LOCAL GROUND HEIGHT\n9,000 BCE SWITCHES TO RCE LANDFORM EVIDENCE"
		return
	interface.show_state("~"+Timeline.display_date(selected_date),p)
	var source:="Krapp et al. climate-model ice mask"
	if Ice.AGES[i]==150:source="Batchelor MIS 6 extent • illustrative date"
	elif Ice.AGES[i]<=25:source="DATED-1 most-credible ice margin"
	interface.notice.text="%s • %d ka BP • %s"%[Ice.PERIODS[i],Ice.AGES[i],source]
	interface.notice.text+="\nKRAPP MODEL LAND / WATER AND BROAD BIOMES • DISCRETE STATE"
	interface.notice.text+="\nILLUSTRATIVE ICE RELIEF • NOT MEASURED ICE OR GROUND HEIGHT"
	if i==0:interface.notice.text+="\n202 KA BP SOURCE ≈ 200,051 BCE"

func _request_slider(p:float)->void:
	if p>=ICE_OFFSET:
		super._request_slider(p-ICE_OFFSET)
		return
	var last:=ICE_OFFSET-1.0
	if p>=last:
		pending_date=roundf(lerpf(float(Ice.YEARS[-1]),float(Early.START),p-last))
	elif (_has_climate_series() and p>=7. and p<8.) or (enable_dated_motion and p>=DatedIce.FIRST_INDEX) or (enable_earlier_motion and floori(p) in EarlierIce.EARLIER_PAIRS):
		var k:=clampi(floori(p),0,Ice.YEARS.size()-2)
		pending_date=roundf(lerpf(float(Ice.YEARS[k]),float(Ice.YEARS[k+1]),p-k))
	else:
		pending_date=float(Ice.YEARS[clampi(roundi(p),0,Ice.YEARS.size()-1)])
	has_pending=true

func _keyboard_date(key:int,control:bool)->void:
	var base:=pending_date if has_pending else selected_date
	if key==KEY_HOME:
		pending_date=Ice.YEARS[0]
		has_pending=true
		return
	if key==KEY_END:
		super._keyboard_date(key,control)
		return
	var backward:=key in [KEY_LEFT,KEY_DOWN,KEY_PAGEDOWN]
	if base<Early.START or (base==Early.START and backward):
		pending_date=Ice.YEARS[0] if backward else Early.START
		if backward:
			for i in range(Ice.YEARS.size()-1,-1,-1):
				if Ice.YEARS[i]<base:
					pending_date=Ice.YEARS[i]
					break
		else:
			for y in Ice.YEARS:
				if y>base:
					pending_date=y
					break
		has_pending=true
		return
	super._keyboard_date(key,control)
