extends "res://scripts/continuous_style_timeline.gd"
## POC-03V: a dimensionless inset synchronized to the inherited atlas clock.
## Do not write the inset into registered geography or move the geographic Urk centre.
const EspeloInset=preload("res://scripts/espelo_timeline_inset.gd")
const CONTEXT_START:=1500.0
const CONTEXT_END:=1850.0
var espelo_inset:PanelContainer
var espelo_button:Button
var espelo_ready:=false

func _ready()->void:
	super._ready()
	if not late_style_ready:return
	espelo_inset=EspeloInset.new()
	espelo_inset.name="EspeloIllustrativeInset"
	interface.root.add_child(espelo_inset)
	espelo_inset.configure()
	espelo_inset.date_requested.connect(_request_espelo_date)
	espelo_inset.dismissed.connect(_close_espelo)
	espelo_button=Button.new()
	espelo_button.name="EspeloDetailButton"
	espelo_button.add_theme_font_size_override("font_size",14)
	espelo_button.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	espelo_button.pressed.connect(_toggle_espelo)
	interface.notice.get_parent().add_child(espelo_button)
	espelo_ready=true
	_show_selected_date()

func _in_espelo_range(value:float)->bool:
	return value>=EspeloInset.FIRST and value<=EspeloInset.LAST

func _show_selected_date()->void:
	super._show_selected_date()
	if not espelo_ready:return
	espelo_button.visible=selected_date>=CONTEXT_START and selected_date<=CONTEXT_END
	if not _in_espelo_range(selected_date):
		if espelo_inset.visible:_close_espelo(false)
	else:
		interface.notice.text+="\nEspelo: het eilandje is op deze hoofdkaart niet afzonderlijk zichtbaar."
		if espelo_inset.visible:
			espelo_inset.show_year(selected_date)
			legend.hide()
	_update_espelo_button()

func _update_espelo_button()->void:
	if espelo_inset.visible:
		espelo_button.text="Sluit de Espelo-illustratie"
	elif _in_espelo_range(selected_date):
		espelo_button.text="Bekijk Espelo · schematische illustratie"
	else:
		espelo_button.text="Ga naar 1570 · Espelo (illustratie)"

func _toggle_espelo()->void:
	if not espelo_ready or not espelo_button.visible:return
	if espelo_inset.visible:
		_close_espelo()
		return
	dragging=false
	if not _in_espelo_range(selected_date):
		# The button explicitly announces this jump; otherwise opening preserves date.
		has_pending=false
		pending_episode=-1.0
		apply_date(1570)
	espelo_inset.show_year(selected_date)
	espelo_inset.show()
	legend.hide()
	_update_espelo_button()
	espelo_inset.close_button.grab_focus()

func _request_espelo_date(value:float)->void:
	if not espelo_inset.visible or not is_finite(value):return
	dragging=false
	pending_episode=-1.0
	pending_date=clampf(roundf(value),EspeloInset.FIRST,EspeloInset.LAST)
	has_pending=true

func _close_espelo(restore_focus:bool=true)->void:
	espelo_inset.hide()
	# Source comparisons are normally mutually exclusive through their date ranges.
	legend.visible=not comparison.visible and not holocene_comparison.visible
	_update_espelo_button()
	if restore_focus and espelo_button.visible:espelo_button.grab_focus()

func _input(event:InputEvent)->void:
	if espelo_ready and espelo_inset.visible and event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE:
		_close_espelo()
		get_viewport().set_input_as_handled()
		return
	super._input(event)
