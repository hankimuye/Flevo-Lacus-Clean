extends "res://scripts/ice_age_learning_timeline.gd"
## POC-03O adds a legend only; inherited geographic states are not modified.
const Legend=preload("res://scripts/timeline_map_legend.gd")
var legend:PanelContainer
var legend_ready:=false

func _ready()->void:
	super._ready()
	if not comparison_ready:return
	legend=Legend.new()
	legend.name="TimelineMapLegend"
	interface.root.add_child(legend)
	if not legend.configure():
		push_error("Map legend catalogue could not be verified")
		ready_ok=false
		get_tree().quit(1)
		return
	compare_button.pressed.connect(func():legend.hide())
	comparison.dismissed.connect(func():legend.show())
	legend_ready=true
	_show_selected_date()

func _show_selected_date()->void:
	super._show_selected_date()
	if not legend_ready:return
	var key:String
	if selected_date<Early.START:
		if episode_active and not source_peek:
			key="relative"
		elif ice_age.moving_active:
			key="motion:%d"%ice_age.motion_background_index
		else:
			key="climate:%d"%ice_age.selected_index
	elif selected_date<Early.END:
		var k:int=early.interval_index
		key="rce:%d"%k if early.fraction==0.0 else "rce:%d-%d"%[k,k+1]
		if early.fraction==0.0:
			interface.notice.text="RCE-LANDSCHAPSKAART • LAND, WATER EN LANDSCHAPSTYPEN\nSchematische hoogte; geen gemeten historische hoogte of vegetatie."
		else:
			interface.notice.text="OVERGANG TUSSEN TWEE RCE-KAARTEN • KUSTLIJN SCHEMATISCH\nGeen gedateerde tussenkaart; landschapskleuren mengen.\nSchematische hoogte; geen vegetatiekaart."
		if selected_date>=Early.ZOOM_START:
			interface.notice.text+="\nCamera nadert Urk; kleuren gaan over in lokaal terrein."
	elif modern_active:key="relief_modern"
	elif corrected_active:key="relief_2000"
	elif selected_date>1850.0:key="engineering"
	else:key="local"
	if not legend.select_profile(key):
		push_error("Missing legend profile: "+key)
	legend.visible=not comparison.visible
