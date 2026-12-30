extends "res://scripts/legend_learning_timeline.gd"
## POC-03P: show local evidence without changing the existing 3D geometry or time controls.
const LocalComparison=preload("res://scripts/urk_holocene_comparison.gd")
var holocene_comparison:Control
var holocene_button:Button
var holocene_ready:=false
@export var extend_to_flevo:=false

func _ready()->void:
	super._ready()
	if not legend_ready:return
	holocene_comparison=LocalComparison.new()
	holocene_comparison.name="UrkHoloceneComparison"
	interface.root.add_child(holocene_comparison)
	if not holocene_comparison.configure(extend_to_flevo):
		push_error("Urk Holocene source comparison failed verification")
		ready_ok=false
		get_tree().quit(1)
		return
	holocene_button=Button.new()
	holocene_button.text="Vergelijk bronkaarten rond Urk"
	holocene_button.add_theme_font_size_override("font_size",14)
	holocene_button.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	interface.notice.get_parent().add_child(holocene_button)
	holocene_button.pressed.connect(func():
		dragging=false
		legend.hide()
		holocene_comparison.open_for_date(selected_date)
	)
	holocene_comparison.dismissed.connect(func():
		legend.show()
		if holocene_button.visible:holocene_button.grab_focus()
	)
	holocene_ready=true
	_show_selected_date()

func _show_selected_date()->void:
	super._show_selected_date()
	if not holocene_ready:return
	holocene_button.visible=selected_date>=Early.START and selected_date<=(800.0 if extend_to_flevo else Early.END)
	if not holocene_button.visible:
		if holocene_comparison.visible:holocene_comparison.close_comparison()
		return
	if extend_to_flevo and selected_date>Early.END:
		_show_flevo_notice()
		if holocene_comparison.visible:legend.hide()
		return
	var i:=Early.YEARS.find(int(selected_date))
	if i>=0:
		var a:Dictionary=holocene_comparison.manifest.anchors[i]
		interface.notice.text="RCE-LANDSCHAPSKAART • %s v.Chr.\n%s\nSchematische hoogte; geen gemeten historische hoogte of vegetatie."%[str(int(a.bce)),_wrap_notice(str(a.summary))]
		if selected_date==Early.END:interface.notice.text+="\nDe 3D-weergave toont algemene landkleuren."
	else:
		var k:int=early.interval_index
		var a:Dictionary=holocene_comparison.manifest.anchors[k]
		var b:Dictionary=holocene_comparison.manifest.anchors[k+1]
		interface.notice.text="TUSSEN %d EN %d v.Chr. • SCHEMATISCHE OVERGANG\nGeen gedateerde tussenkaart; landschapskleuren mengen.\nVergelijk de bronkaarten voor het kaartverschil."%[int(a.bce),int(b.bce)]
		if selected_date>=Early.ZOOM_START:interface.notice.text+="\nCamera nadert Urk; kleuren gaan over in lokaal terrein."
	if holocene_comparison.visible:legend.hide()

func _show_flevo_notice()->void:
	var records:Array=holocene_comparison.manifest.anchors
	if selected_date==100.0 or selected_date==800.0:
		var a:Dictionary=records[7 if selected_date==100.0 else 8]
		interface.notice.text="RCE-LANDSCHAPSKAART • %s\n%s\nSchematische hoogte; geen exacte historische kustlijn."%[str(a.label),_wrap_notice(str(a.summary))]
		if selected_date==800.0:interface.notice.text+="\n966: Urk wordt als eiland vermeld; de afscheidingsdatum is onbekend."
	else:
		var k:=6 if selected_date<100.0 else 7
		interface.notice.text="TUSSEN %s EN %s • SCHEMATISCHE OVERGANG\nGeen gedateerde tussenkaart; kustlijn verandert tussen bronkaarten.\nDe datum van eilandvorming is onbekend."%[str(records[k].label),str(records[k+1].label)]

func _wrap_notice(value:String)->String:
	var result:=""
	var line:=""
	for word in value.split(" "):
		if line.length()+word.length()>70:
			result+=line+"\n"
			line=word
		else:
			line+=(" " if not line.is_empty() else "")+word
	return result+line

func _input(event:InputEvent)->void:
	if holocene_ready and holocene_comparison.visible:
		if event is InputEventKey and event.pressed:
			if event.keycode==KEY_ESCAPE:
				holocene_comparison.close_comparison()
				get_viewport().set_input_as_handled()
			elif event.keycode in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_PAGEUP,KEY_PAGEDOWN,KEY_HOME,KEY_END]:
				get_viewport().set_input_as_handled()
		return
	super._input(event)

func _unhandled_input(event:InputEvent)->void:
	if holocene_ready and holocene_comparison.visible:return
	super._unhandled_input(event)
