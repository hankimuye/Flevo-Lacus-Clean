extends "res://scripts/landschap_05I.gd"
## Position 43 is Urk c.2000. Position 44 is the recent survey compilation.
## There is no annual series of surveyed intermediate years.
const TodayBoard=preload("res://scripts/board_05J.gd")
const TODAY_CLOCK:=193.4
var _recent_guide:=false
var _bookmark:=-1.
var _bookmark_anchor:=-1.
var _bookmark_mode:="follow"
var _bookmark_top:=false

func _make_board()->WorksMap:return TodayBoard.new()
func _end_year()->int:return 2027
func _end_label()->String:return "Nu"
func _work_end()->float:return MODERN_DATE
func _use_local_atlas(p:float)->bool:
	return p>=DETAIL_STOP and (not unified or overview_requested or not is_instance_valid(board) or not board.view_ready)

func _inside_range()->bool:
	return super._inside_range() or (overview_requested and (corrected_active or modern_active))

func _works_range()->bool:
	return is_instance_valid(board) and board.view_ready and regional_active and regional_position>REGION_START and regional_position<=MODERN_STOP

func _create_map()->void:
	super._create_map()
	if not board.view_ready:return
	clock_knots.append([TODAY_CLOCK,MODERN_DATE])
	seek.max_value=TODAY_CLOCK-3.6
	seek.tooltip_text="Volg de aanleg van de polders en bekijk de haven van Urk van dichtbij."
	book.set_item_text(book.get_item_index(15),"Heden · Urk en de haven")
	chapter_choice.set_item_text(15,"Heden · Urk en de haven")
	milestone_choice.set_item_text(19,"Heden · Urk")
	interface.endpoint_row.get_child(-1).text="Heden"
	quick[2027]=_button(date_controls,"Nu",48,true)
	quick[2027].hide()
	quick[2027].pressed.connect(_today)
	quick[2027].tooltip_text="Bekijk de haven en de woonwijken van Urk."
	# A single shortcut returns to the local endpoint in either camera angle.
	for b in quick.values():b.custom_minimum_size.x=51.

func _today()->void:
	overview_requested=false
	pick_year(MODERN_DATE)
	board.set_camera("follow",board.overhead,0.)
	_refresh_camera()
	_feedback()

func _book_date(index:int)->void:
	if book.get_item_id(index)==15:
		book.select(0)
		_today()
		return
	super._book_date(index)

func _show_selected_date()->void:
	if unified and regional_active and regional_position>DETAIL_STOP and _works_range():
		selected_date=MODERN_DATE if regional_position-DETAIL_STOP>=TodayBoard.ARRIVAL-.00000001 else CORRECTED_DATE
	super._show_selected_date()
	if unified and modern_active and not canvas.visible and is_instance_valid(board) and board.view_ready:
		east_button.text="Regio 3D"
		east_button.visible=true
		interface.date_label.text="Heden"

func _board_date(amount:float)->void:
	var u:=clampf(regional_position-DETAIL_STOP,0.,1.)
	board.present_position=u
	super._board_date(amount)
	if not self_driven and u>0.:work_clock=lerpf(URK_CLOCK,TODAY_CLOCK,u)

func _drive_works()->void:
	if work_clock<=URK_CLOCK:
		super._drive_works()
		return
	self_driven=true
	var u:=clampf(inverse_lerp(URK_CLOCK,TODAY_CLOCK,work_clock),0.,1.)
	_select_full_position(DETAIL_STOP+u)
	self_driven=false

func _play()->void:
	if board.visible and not work_playing and selected_date==MODERN_DATE and work_clock<TODAY_CLOCK:
		_hide_references()
		work_playing=true
		play.text="Pauze"
		return
	super._play()

func _show_original()->void:
	_bookmark=-1.
	if board.visible and regional_position>=DETAIL_STOP:
		# The Atlas contains two independent snapshots. On return, resume
		# the exact intermediate position unless a different date was chosen.
		_bookmark=regional_position
		_bookmark_anchor=MODERN_STOP if selected_date==MODERN_DATE else DETAIL_STOP
		_bookmark_mode=board.mode
		_bookmark_top=board.overhead
		overview_requested=true
		_leave()
		_select_full_position(_bookmark_anchor)
		return
	super._show_original()

func _open_east()->void:
	if unified and (corrected_active or modern_active) and not canvas.visible:
		var p:=MODERN_STOP if modern_active else maxf(DETAIL_STOP,local_hold_position)
		var keep:=_bookmark>=DETAIL_STOP and p==_bookmark_anchor
		overview_requested=false
		_select_full_position(_bookmark if keep else p)
		if keep:
			board.set_camera(_bookmark_mode,_bookmark_top,0.)
			_refresh_camera()
			_feedback()
		_bookmark=-1.
		return
	_bookmark=-1.
	super._open_east()

func _update_guide(enabled:bool)->void:
	var today:bool=board.visible and selected_date==MODERN_DATE and board.mode in ["urk","follow","wijken","hele_urk"]
	if today:
		if _recent_guide:return
		_recent_guide=true
		var colors:=["#477e99","#af6043","#50745b","#9eae61"]
		var names:=["Water","Bebouwing","Hoge grond","Polder"]
		for i in 4:
			guide.get_child(i*2).color=Color(colors[i])
			guide.get_child(i*2+1).text=names[i]
		return
	if _recent_guide:
		_recent_guide=false
		recent_key=selected_date<=board.dates[16]
	super._update_guide(enabled)

func _feedback()->void:
	super._feedback()
	if not unified or not canvas.visible or not board.visible or not board.view_ready:return
	lenses.urk.text="Haven" if selected_date==MODERN_DATE else "Urk"
	if regional_position<=DETAIL_STOP:return
	if board.mode not in ["urk","follow","wijken","hele_urk"]:
		interface.date_label.text="ca. 2000"
		quick[2027].set_pressed_no_signal(false)
		quick[2000].set_pressed_no_signal(true)
		return
	if selected_date==MODERN_DATE:
		interface.date_label.text="Heden"
		if board.mode=="urk":
			_show_story(["URK","De haven","Tussen de havendammen varen schepen het IJsselmeer op. Verder naar het oosten ligt de Urkersluis. Die verbindt het meer met de lager gelegen Urkervaart."])
			return
		_show_story(["URK","Urk aan het IJsselmeer","De oude dorpskern ligt op de hoge grond bij de haven. Verder naar het oosten staan de huizen in de polder. Waar zie je hoog en laag het duidelijkst?"])
	elif board.present_position>.10:
		interface.date_label.text="2000 – nu"
		_show_story(["URK","Van meer naar polder","Aan de zuidkant van het oude dorp liggen de havens. Via de Urkersluis varen schepen van het IJsselmeer naar de Urkervaart, de polder in."])
