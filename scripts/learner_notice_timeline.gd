extends "res://scripts/late_scale_comparison.gd"
## POC-03Y only changes how the active source is explained.
const LearnerEvidence=preload("res://scripts/learner_evidence.gd")
var learner_catalogue= LearnerEvidence.new()
var learner_ready:=false
var learner_profile_id:=""
var learner_panel:PanelContainer
var learner_title:Label
var learner_summary:Label
var learner_context:Label
var learner_detail_button:Button
var learner_dialog:AcceptDialog
var learner_details:RichTextLabel

func _ready()->void:
	super._ready()
	if not comparison_scale_ready:return
	if not learner_catalogue.configure():
		push_error("Learning notice catalogue failed verification")
		ready_ok=false
		get_tree().quit(1)
		return
	var header:VBoxContainer=interface.notice.get_parent()
	learner_panel=PanelContainer.new()
	learner_panel.name="LearningSourceNotice"
	learner_panel.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	var style:=StyleBoxFlat.new()
	style.bg_color=Color("#192734f5")
	style.set_corner_radius_all(9)
	style.set_content_margin(SIDE_LEFT,12)
	style.set_content_margin(SIDE_RIGHT,12)
	style.set_content_margin(SIDE_TOP,8)
	style.set_content_margin(SIDE_BOTTOM,8)
	learner_panel.add_theme_stylebox_override("panel",style)
	header.add_child(learner_panel)
	header.move_child(learner_panel,interface.notice.get_index())
	var stack:=VBoxContainer.new()
	stack.custom_minimum_size.x=350
	stack.add_theme_constant_override("separation",4)
	learner_panel.add_child(stack)
	learner_title=_notice_label(stack,15,Color("#f5d88a"))
	learner_summary=_notice_label(stack,14,Color("#f8f6e8"))
	learner_context=_notice_label(stack,13,Color("#e4d8ac"))
	learner_detail_button=Button.new()
	learner_detail_button.text="Bronnen en uitleg"
	learner_detail_button.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN
	learner_detail_button.add_theme_font_size_override("font_size",14)
	learner_detail_button.pressed.connect(_open_learner_details)
	stack.add_child(learner_detail_button)
	# Keep the original Label and its exact, state-dependent technical text.
	# Earlier scenes, tests and provenance remain valid.
	interface.notice.hide()
	learner_dialog=AcceptDialog.new()
	learner_dialog.name="LearningSourceDetails"
	learner_dialog.title="Bronnen en uitleg"
	learner_dialog.exclusive=true
	learner_dialog.transient=true
	learner_dialog.get_ok_button().text="Sluiten"
	learner_dialog.confirmed.connect(_restore_learner_focus)
	learner_dialog.canceled.connect(_restore_learner_focus)
	# A plain AcceptDialog label can expand to the full height of its text.
	# Use a bounded scrolling text area so even the longest notice fits.
	learner_details=RichTextLabel.new()
	learner_details.name="DetailedEvidenceText"
	learner_details.bbcode_enabled=false
	learner_details.fit_content=false
	learner_details.scroll_active=true
	learner_details.custom_minimum_size=Vector2(550,340)
	learner_details.add_theme_font_size_override("normal_font_size",15)
	learner_dialog.add_child(learner_details)
	learner_dialog.get_label().hide()
	interface.root.add_child(learner_dialog)
	learner_ready=true
	_show_selected_date()

func _notice_label(stack:VBoxContainer,pixels:int,color:Color)->Label:
	var label:=Label.new()
	label.add_theme_font_size_override("font_size",pixels)
	label.add_theme_color_override("font_color",color)
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(label)
	return label

func _show_selected_date()->void:
	super._show_selected_date()
	if not learner_ready:return
	learner_profile_id=learner_catalogue.classify(self)
	var p:Dictionary=learner_catalogue.profiles[learner_profile_id]
	learner_title.text=p.title
	learner_summary.text=p.summary
	var context:PackedStringArray=[]
	if _in_espelo_range(selected_date):
		context.append("Espelo ontbreekt op de hoofdkaart; ligging en vorm onbekend.")
	if _in_late_context(selected_date) and view_mode!=ViewMode.AUTO:
		context.append("Gelijke kijkafstand; niet even nauwkeurig.")
	learner_context.text="\n".join(context)
	learner_context.visible=not context.is_empty()
	# The original source label remains current even while it is hidden.
	# The dialog also keeps the unabridged notice, including source-specific dates,
	# measured/proxy heights, omitted buildings and palette-dependent caveats.
	var detail:String="Bij: "+interface.date_label.text+"\n\n"+str(p.explanation)+"\n\nBron: "+str(p.source)
	if not context.is_empty():detail+="\n\n"+"\n".join(context)
	detail+="\n\nTechnische broninformatie (origineel):\n"+interface.notice.text
	learner_details.text=detail

func _open_learner_details()->void:
	if not learner_ready:return
	dragging=false
	learner_dialog.popup_centered(Vector2i(610,440))
	learner_details.scroll_to_line(0)
	learner_dialog.get_ok_button().grab_focus()

func _restore_learner_focus()->void:
	learner_detail_button.grab_focus()
