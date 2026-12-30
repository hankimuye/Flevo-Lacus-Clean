extends "res://scripts/landschap_05H.gd"
## The last camera move has its own position on the timeline, but no
## additional calendar years. Both sliders address exactly the same move.
const ReturnBoard=preload("res://scripts/board_05I.gd")
const REGIONAL_CLOCK:=167.4
const URK_CLOCK:=178.4
var recent_key:=false

func _make_board()->WorksMap:return ReturnBoard.new()
func _end_year()->int:return 2000
func _work_end()->float:return CORRECTED_DATE
func _use_local_atlas(p:float)->bool:
	return p>=MODERN_STOP or (p>=DETAIL_STOP and (not unified or overview_requested or not is_instance_valid(board) or not board.view_ready))

func _works_range()->bool:
	return is_instance_valid(board) and board.view_ready and regional_active and regional_position>REGION_START and regional_position<MODERN_STOP

func _create_map()->void:
	super._create_map()
	if not board.view_ready:return
	clock_knots.append_array([[153.4,board.dates[16]],[REGIONAL_CLOCK,CORRECTED_DATE],[URK_CLOCK,CORRECTED_DATE]])
	seek.max_value=URK_CLOCK-3.6
	seek.tooltip_text="Volg de dijken en de polders. Het laatste stuk brengt je dichter bij Urk."
	book.set_item_text(book.get_item_index(14),"ca. 2000 · Urk van dichtbij")
	book.set_item_text(book.get_item_index(15),"2027 · Urk in de Atlas")
	quick[2000]=_button(date_controls,"2000",55,true)
	quick[2000].hide()
	for b in quick.values():b.custom_minimum_size.x=55.
	quick[2000].pressed.connect(_to_polder)
	quick[2000].tooltip_text="Bekijk de Noordoostpolder. Met Afspelen ga je verder naar Urk."

func _to_polder()->void:
	_pause()
	overview_requested=false
	dragging=false
	has_pending=false
	pending_full_position=-1.
	pending_episode=-1.
	_select_full_position(REGION_REFERENCE)
	board.set_camera("follow",board.overhead,0.)
	_refresh_camera()
	_feedback()

func _book_date(index:int)->void:
	var id:=book.get_item_id(index)
	if id==14:
		book.select(0)
		overview_requested=false
		pick_year(CORRECTED_DATE)
		board.set_camera("follow",board.overhead,0.)
		_refresh_camera()
		_feedback()
		return
	super._book_date(index)

func _board_date(amount:float)->void:
	var u:=clampf(regional_position-REGION_REFERENCE,0.,1.)
	if not self_driven and regional_position>=REGION_REFERENCE:
		work_clock=lerpf(REGIONAL_CLOCK,URK_CLOCK,u)
	board.approach_urk=u
	super._board_date(amount)

func _drive_works()->void:
	if work_clock<REGIONAL_CLOCK:
		super._drive_works()
		return
	self_driven=true
	var u:=clampf(inverse_lerp(REGIONAL_CLOCK,URK_CLOCK,work_clock),0.,1.)
	_select_full_position(REGION_REFERENCE+u)
	self_driven=false

func _play()->void:
	# The date can already be 2000 when playback has more to show.
	if board.visible and not work_playing and selected_date==CORRECTED_DATE and work_clock<URK_CLOCK:
		_hide_references()
		work_playing=true
		play.text="Pauze"
		return
	super._play()

func _show_original()->void:
	if board.visible and regional_position>=DETAIL_STOP:
		var p:=regional_position
		overview_requested=true
		_leave()
		_select_full_position(p)
		return
	super._show_original()

func _show_selected_date()->void:
	super._show_selected_date()
	if unified and corrected_active and not canvas.visible and is_instance_valid(board) and board.view_ready:
		east_button.visible=true
		east_button.text="Regio 3D"

func _open_east()->void:
	if unified and corrected_active and not canvas.visible:
		overview_requested=false
		_select_full_position(maxf(DETAIL_STOP,local_hold_position))
		return
	super._open_east()

func _update_guide(enabled:bool)->void:
	if board.visible and selected_date>board.dates[16]:
		if recent_key:return
		recent_key=true
		var colors:=["#ffb850","#ca926c","#50745b","#9eae61"]
		var names:=["Dijk of kade","Bebouwing","Hoge grond","Polder"]
		for i in 4:
			guide.get_child(i*2).color=Color(colors[i])
			guide.get_child(i*2+1).text=names[i]
		return
	if recent_key:
		recent_key=false
		bridge_guide=not enabled
	super._update_guide(enabled)

func _feedback()->void:
	super._feedback()
	if not unified or not canvas.visible or not board.visible or not board.view_ready or selected_date<=board.dates[16]:return
	var t:=selected_date
	interface.date_label.text="ca. 2000" if t>=CORRECTED_DATE else str(floori(t))
	var local:bool=board.mode=="urk" or (board.mode=="follow" and board.approach_urk>=.61)
	if t<1985. and not local:
		_show_story(["IJSSELMEER","Twee meren","De Houtribdijk scheidt het IJsselmeer van het Markermeer. Bij storm stuiten de golven op de dijk. Zo beschermt de dijk de oevers van beide meren."])
	elif local:
		_show_story(["URK","Water uit de polder","De oude dorpskern ligt op een bult van keileem. In de lage polder komt grondwater omhoog. Dat heet kwel. Gemaal Vissering pompt het water naar het IJsselmeer."])
	else:
		_show_story(["NOORDOOSTPOLDER","Twee oude eilanden","Urk en Schokland lagen allebei in de Zuiderzee. Urk ligt nu aan het IJsselmeer. Rond Schokland zie je aan alle kanten polderland."])
