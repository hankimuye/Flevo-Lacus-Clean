extends "res://scripts/learner_notice_timeline.gd"
## POC-03Z: translate the visible UI without changing the existing time engine.
const DutchDates=preload("res://scripts/dutch_date_labels.gd")
var dutch_ready:=false
const TIME_HINT:="Tijdstappen verschillen per periode"
const SLIDER_HELP:="Sleep de schuifknop of gebruik de pijltjestoetsen. Home: begin. End: einde. De tijdstappen verschillen per periode."
const DATE_HELP:="Gekozen modelmoment. Een datum bij een tussenbeeld is geen historische waarneming. IJstijddata zijn afgerond; de Saalien-animatie heeft geen exacte datering."

func _ready()->void:
	super._ready()
	if not learner_ready:return
	# Keep the existing slider's value, range and signals. Only its three
	# display labels and tooltips are replaced.
	var labels:Array[String]=[DutchDates.year_label(float(Ice.YEARS[0]),true),TIME_HINT,DutchDates.year_label(MODERN_DATE)]
	interface._set_endpoint_labels(labels)
	interface.slider.tooltip_text=SLIDER_HELP
	interface.date_label.tooltip_text=DATE_HELP
	# Existing source-map comparison captions already use Dutch era notation.
	# Format their thousands consistently when a comparison opens/changes pair.
	holocene_button.pressed.connect(_format_source_comparison_dates)
	holocene_comparison.previous.pressed.connect(_format_source_comparison_dates)
	holocene_comparison.next.pressed.connect(_format_source_comparison_dates)
	dutch_ready=true
	_show_selected_date()

func _show_selected_date()->void:
	super._show_selected_date()
	if not dutch_ready:return
	var label:=DutchDates.selected_label(self)
	interface.date_label.text=label
	# The preceding controller produced the full evidence details. Localize
	# only the heading, preserving every byte of its explanatory/technical body.
	var details:=learner_details.text
	var boundary:=details.find("\n\n")
	if boundary>=0:
		learner_details.text="Bij: "+label+details.substr(boundary)
	_update_view_feedback()

func _update_view_feedback()->void:
	super._update_view_feedback()
	if dutch_ready and not _in_late_context(selected_date):
		interface.feedback.text="Sleep om te draaien"

func _format_source_comparison_dates()->void:
	for i in range(2):
		var a:Dictionary=holocene_comparison.manifest.anchors[holocene_comparison.pair_index+i]
		holocene_comparison.dates[i].text="%s • bron %d m"%[DutchDates.year_label(float(a.year)),int(a.source_pitch_m)]
