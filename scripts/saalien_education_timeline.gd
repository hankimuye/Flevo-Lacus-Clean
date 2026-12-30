extends "res://scripts/full_timeline.gd"
## The Saalien demonstration is indexed by RELATIVE slider position, never by an inferred date.
const Episode=preload("res://scripts/saalien_episode_surface.gd")
const EPISODE_START:=1.0
const EPISODE_PEAK:=2.0
const EPISODE_END:=3.0
var episode:MeshInstance3D
var episode_ready:=false
var episode_active:=false
var source_peek:=false
var saved_progress:=0.5
# -1 distinguishes normal date requests from relative episode requests.
var pending_episode:=-1.0
var source_button:Button

func _ready()->void:
	super._ready()
	if not full_ready:return
	episode=Episode.new()
	episode.name="IllustrativeSaalienEpisode"
	ice_age.add_child(episode)
	if not episode.configure(ice_age):
		ready_ok=false
		push_error("Saalien demonstration could not be configured")
		get_tree().quit(1)
		return
	source_button=Button.new()
	source_button.text="Bekijk bronkaart maximum"
	source_button.add_theme_font_size_override("font_size",14)
	source_button.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	source_button.visible=false
	source_button.pressed.connect(_toggle_peak_reference)
	# Existing header; no second UI or second camera.
	interface.notice.get_parent().add_child(source_button)
	episode_ready=true

func apply_date(date:float)->void:
	# Exact dated/model-source navigation remains available independently.
	if episode_ready:
		episode_active=false
		source_peek=false
		episode.visible=false
		source_button.visible=false
		interface.feedback.text="Drag to rotate • variable date scale"
	super.apply_date(date)

func _select_episode(p:float)->void:
	if not episode_ready or not is_finite(p):return
	if not episode_active:
		# Use the inherited maximum source as the base scene context, not as
		# the date of any intermediate position. Relative progress is separate.
		super.apply_date(Ice.YEARS[2])
		episode_active=true
	source_peek=false
	episode.select_progress(p)
	ice_age.surface.visible=false
	ice_age.motion_surface.visible=false
	episode.visible=true
	orbit_camera.set_view(Ice.WIDE,episode.centre_height())
	source_button.visible=true
	source_button.text="Bekijk bronkaart maximum"
	interface.feedback.text="Sleep om te draaien"
	_show_selected_date()

func _toggle_peak_reference()->void:
	if not episode_active:return
	if source_peek:
		_select_episode(saved_progress)
		return
	saved_progress=episode.progress
	source_peek=true
	episode.visible=false
	ice_age.select_anchor(2)
	orbit_camera.set_view(Ice.WIDE,ice_age.centre_height())
	source_button.text="Terug naar animatie"
	_show_selected_date()

func _show_selected_date()->void:
	if not episode_ready or not episode_active:
		super._show_selected_date()
		if episode_ready and selected_date in [Ice.YEARS[1],Ice.YEARS[3]]:
			interface.show_state("ca. %d.000 jaar geleden"%Ice.AGES[ice_age.selected_index],float(ice_age.selected_index))
			interface.notice.text="SAALIEN • KRAPP-KLIMAATMODEL"
			interface.notice.text+="\nBronkaart: model van land, water, ijs en vegetatie."
			interface.notice.text+="\nAndere bron dan de schematische landijsanimatie."
		return
	if source_peek:
		interface.show_state("Saalien: bronkaart",EPISODE_PEAK)
		interface.notice.text="MIS 6 • GROOTSTE UITBREIDING (BATCHELOR)\nKrapp-achtergrond • geen exact gedateerde ijsgrens.\nIJsreliëf is schematisch."
		return
	var p:float=episode.progress
	var phase:="aangroei" if p<0.5 else ("maximum" if p==0.5 else "terugtrekking")
	interface.show_state("Saalien: "+phase,lerpf(EPISODE_START,EPISODE_END,p))
	var covered:int=episode.covered_at_urk()
	var status:="Urk is ijsvrij" if covered==0 else ("Urk ligt onder het landijs" if covered==4 else "Urk ligt bij de ijsrand")
	interface.notice.text="SCHEMATISCHE ANIMATIE • GEEN EXACTE DATERING\nRegionale Drenthe-glaciatie: ca. 170.000–150.000 jaar geleden.\n"+status+" in dit voorbeeld. IJsreliëf niet gemeten.\nWit: ijs • blauw: water • beige: land • grijs: onbekend\nAan de uiteinden wisselt de kaart van bron."

func _request_slider(p:float)->void:
	pending_episode=-1.0
	if episode_ready and p>EPISODE_START and p<EPISODE_END:
		pending_episode=(p-EPISODE_START)/(EPISODE_END-EPISODE_START)
		has_pending=true
		return
	super._request_slider(p)

func _process(delta:float)->void:
	if has_pending and ready_ok:
		if pending_episode>=0:
			var p:=pending_episode
			pending_episode=-1
			has_pending=false
			_select_episode(p)
			return
		if episode_active:
			has_pending=false
			apply_date(pending_date)
			return
	super._process(delta)

func _keyboard_date(key:int,control:bool)->void:
	var p:float=interface.slider.value
	if has_pending and pending_episode>=0:p=lerpf(EPISODE_START,EPISODE_END,pending_episode)
	if key not in [KEY_HOME,KEY_END]:
		var backward:=key in [KEY_LEFT,KEY_DOWN,KEY_PAGEDOWN]
		var enters:=((p==EPISODE_START and not backward) or (p==EPISODE_END and backward))
		if episode_ready and (enters or (p>EPISODE_START and p<EPISODE_END)):
			var target:float
			if control or key in [KEY_PAGEUP,KEY_PAGEDOWN]:
				target=ceilf(p-0.000001)-1.0 if backward else floorf(p+0.000001)+1.0
			else:
				target=roundf((p+(-0.1 if backward else 0.1))*10.0)/10.0
			_request_slider(clampf(target,EPISODE_START,EPISODE_END))
			return
	pending_episode=-1.0
	super._keyboard_date(key,control)
