extends "res://tests/test_tijdschuif_07C.gd"
## Play both dates from the period menu and again inside Hele reis.
## The two clips share a panorama but must never share their local clock.
var prent

func _frame()->Array:
	var art=prent.ramp if prent.ramp.visible else prent.gedenkteken
	var time:float=art.t if prent.ramp.visible else art._t
	return [prent.scene,app.topic.text,prent.tekst,app.selected_date,time,art.get_transform()]

func _fits()->bool:
	var rect:Rect2=prent.get_global_rect()
	if not board.get_global_rect().grow(.1).encloses(rect):return false
	if not app.presentation.active:return app.intro.is_visible_in_tree() and text_fits()
	if rect.intersects(app.presentation.card.get_global_rect()) or rect.intersects(app.presentation.tools.get_global_rect()):return false
	if prent._lines.size()>3 or " ".join(prent._lines)!=app.intro.text:return false
	for line in prent._lines:
		if prent._font.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x>prent.size.x-44.:return false
	return true

func _clip(id:int,date:float,scenes:Array,titles:Array,cut:int,duration:int)->void:
	await work_book(id)
	var stamp:=str(floori(date))
	var storm:bool=id==app.RAMPJAAR
	check(app.work_playing and app.travel_seconds==0. and app._reisduur()==duration and not app.dienen.visible and not app.keulen.visible,"Local start and duration "+stamp)
	var seen:=[]
	var captions:=[]
	var valid:=true
	var clocks:=true
	var motion:=true
	var framed:=true
	var before:Array
	for i in duration*4+1:
		if i>0:app._process(.25)
		var u:=float(i)/(duration*4)
		clocks=clocks and app.selected_date==date and absf(app.interface.slider.ratio-u)<.001 and absf(app.seek.ratio-u)<.001
		# The room starts its own animation. Water and gulls continue
		# through the change from the nameplates to the full monument.
		var phase:float=prent.ramp.t if storm else prent.gedenkteken._t
		var expected:=i*.25-cut if storm and i>=cut*4 else i*.25
		motion=motion and absf(phase-expected)<.002
		if not storm:
			var head:Vector2=prent.gedenkteken.get_transform()*Vector2(500,15)
			framed=framed and (head.x>=prent.prent.size.x or head.y>0.)
			framed=framed and prent.gedenkteken.get_global_rect().grow(.1).encloses(prent.prent.get_global_rect())
		if i==(cut-5)*4:before=_frame()
		if i==(cut+5)*4:
			click(app.play)
			click(app.rewind_button)
			check(not app.work_playing and app.travel_seconds==cut-5 and _frame()==before,"Ten seconds back restores the earlier image, caption and motion "+stamp)
			click(app.play)
			for tick in 40:app._process(.25)
		if not seen.is_empty() and seen[-1]==prent.scene:continue
		await flush(1)
		seen.append(prent.scene)
		captions.append(app.topic.text)
		valid=valid and _fits() and prent.tekst==app.intro.text and prent.is_visible_in_tree()
		valid=valid and prent.ramp.is_visible_in_tree()==storm and prent.gedenkteken.is_visible_in_tree()!=storm
		if prent.scene=="namen":check("1883" in prent.tekst,"The memorial connects back to the storm")
		if storm:valid=valid and prent.ramp.binnen==(prent.scene=="thuis")
		else:valid=valid and (prent.gedenkteken.scale.x>1.)==(prent.scene=="namen")
	check(valid and scenes==seen and titles==captions,"Both pictures and captions appear in order "+stamp)
	if not storm:check(framed,"The moving view covers the frame and leaves room above the figure")
	check(motion,"The moving scene follows the clock across both captions "+stamp)
	check(clocks,"Both sliders advance on a fixed date "+stamp)
	check(not app.work_playing and prent.is_visible_in_tree() and prent.scene==scenes[-1],"Hold the last picture "+stamp)
	click(app.play)
	check(app.work_playing and app.travel_seconds==0. and prent.scene==scenes[0],"Replay from the beginning "+stamp)
	app._choose_speed(4.)
	await _drag_to(app.interface.slider,.75)
	check(app.work_playing and prent.scene==scenes[1] and absf(app.travel_seconds-.75*duration-1.)<.1,"Resume at 4× after seeking "+stamp)
	click(app.play)
	await _drag_to(app.seek,.25)
	check(not app.work_playing and prent.scene==scenes[0] and absf(app.travel_seconds-.25*duration)<.1,"Local slider seeks back while paused "+stamp)
	app._choose_speed(1.)

func _passage(start:float,end:float,first:String,last:String)->void:
	var at:float=app._ijsduur+start
	app._seek_trip(at-1.)
	check(not prent.visible and app.topic.text==first,"Preceding passage "+first)
	click(app.play)
	for i in 8:app._process(.25)
	check(app.work_playing and prent.is_visible_in_tree() and app._kort_begin<0.,"Automatic entry after "+first)
	click(app.play)
	app.presentation.toggle()
	await flush()
	for moment in [at+6.,app._ijsduur+end-6.]:
		app._seek_trip(moment)
		await flush()
		var frame:=_frame()
		app._seek_trip(at-1.)
		app._seek_trip(moment)
		await flush()
		check(_fits() and prent.expanded and prent.is_visible_in_tree() and _frame()==frame,"Seek restores the same large picture and caption "+str(frame[0]))
	app.presentation.toggle()
	await flush()
	app._seek_trip(app._ijsduur+end-1.)
	click(app.play)
	for i in 8:app._process(.25)
	check(app.work_playing and not prent.visible and app.topic.text==last,"Automatic return to "+last)

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	dikes=board.embankments
	f=app.field
	prent=app.vissersleed
	await flush()
	check(app.book.get_item_index(app.RAMPJAAR)<app.book.get_item_index(app.DIENEN) and app.book.get_item_index(app.DIENEN)<app.book.get_item_index(app.MONUMENT),"Chronological order in the menu")
	await _clip(app.RAMPJAAR,1883.+64./365.,["storm","thuis"],["De storm van 1883","De kinderen die achterblijven"],19,38)
	await work_book(app.DIENEN)
	check(not prent.visible and app.dienen.is_visible_in_tree() and app.travel_seconds==0. and app._reisduur()==32.,"Switch directly to the journey of 1920")
	await _clip(app.MONUMENT,1968.+131./366.,["namen","monument"],["De namen op de muur","Het Vissersmonument"],21,40)
	click(app.journey_button)
	check(not prent.visible and app.journey==app.Leg.OFF and "Vissersmonument" not in app.seek.tooltip_text,"Stop releases the panorama and the local slider")
	app._atlas_home()
	await flush()
	click(app.journey_button)
	await _passage(app.reis.ramp_start,app.reis.ramp_eind,"UK en een nummer","Een grotere kerkzaal")
	await _passage(app.reis.monument_start,app.reis.monument_eind,"De eerste stroken land","De laatste grote polder")
	click(app.journey_button)
	print("Vissersleed 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed else 0)
