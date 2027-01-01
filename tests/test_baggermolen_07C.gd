extends "res://tests/test_tijdschuif_07C.gd"
## The work fleet and the cutaway share the same reversible clock.
var cutaway
var mill

func _visible_at(seconds:float)->bool:
	return cutaway.is_visible_in_tree() and cutaway.prent.is_visible_in_tree() \
		and absf(cutaway.tijd-seconds)<.01 and absf(board.polder.baggerseconden-seconds)<.01

func _mechanism()->void:
	var drawing=cutaway.prent
	var run:float=drawing._length
	var top:float=drawing._arc
	var up:Transform2D=drawing.pose(.5*run)
	var down:Transform2D=drawing.pose(1.5*run+top)
	check(up.origin.y<down.origin.y and up.x.y<0. and down.x.y>0. and drawing.load_at(.5*run)==1.
		and drawing.load_at(1.5*run+top)==0.,"Only the ascending upper run carries clay")
	var tip:float=drawing.tipped_at()
	check(drawing.pose(tip).x.y>.99 and drawing.load_at(tip-9.)==1. and drawing.load_at(tip+9.)==0.,
		"The cup empties into the chute when facing down")
	var closed:=true
	var previous:Transform2D=drawing.pose(drawing.distance_at(3.1))
	var first:=previous
	for step in range(1,241):
		var pos:Transform2D=drawing.pose(drawing.distance_at(3.1+drawing.CYCLE*step/240.))
		closed=closed and previous.origin.distance_to(pos.origin)<4. and previous.x.dot(pos.x)>.97
		previous=pos
	check(closed and first.origin.distance_to(previous.origin)<.01,"The highlighted bucket makes one continuous circuit on screen")

func _clip()->void:
	var entries:=0
	for i in app.book.item_count:
		if app.book.get_item_id(i)==app.U_MOLEN:entries+=1
	check(entries==1,"Exactly one 1937 dredger entry")
	await work_book(app.U_MOLEN)
	check(app.work_playing and app.travel_seconds==0. and app._reisduur()==17. and app.topic.text=="De baggermolen",
		"The period menu starts the 17-second demonstration")
	for i in 8:app._process(.25)
	var angle:float=mill.wiel.rotation.z
	check(mill.wiel.is_visible_in_tree() and mill.emmers.instance_count>1 and board.camera.is_position_in_frustum(mill.wiel.global_position),
		"Wheel and bucket chain on the 3D dredger before the cutaway")
	app._process(.25)
	check(not is_equal_approx(angle,mill.wiel.rotation.z),"The wheel turns as the boat comes into view")
	app._choose_speed(4.)
	for i in 3:app._process(.25)
	await flush()
	check(_visible_at(5.25) and text_fits() and cutaway.tekst==app.intro.text,"Drawing, caption and 3D clock agree at 4×")
	click(app.play)
	angle=mill.wiel.rotation.z
	app._process(.25)
	check(not app.work_playing and _visible_at(5.25) and angle==mill.wiel.rotation.z,"Pause holds both views")
	app.layers.set_layer("habitation",false)
	app._process(.01)
	check(not cutaway.visible and (board.camera.cull_mask & mill.wiel.layers)==0,"Bewoning hides both views")
	app.layers.set_layer("habitation",true)
	app._process(.01)
	check(_visible_at(5.25) and (board.camera.cull_mask & mill.wiel.layers)!=0,"Restore the same paused machine")
	await _drag_to(app.seek,.65)
	check(not app.work_playing and _visible_at(app.travel_seconds) and app.travel_seconds>10.,"Local seek preserves pause")
	app._seek_trip(5.25)
	check(_visible_at(5.25) and is_equal_approx(angle,mill.wiel.rotation.z),"Backward seek restores the same wheel angle")
	click(app.play)
	await _drag_to(app.interface.slider,.5)
	check(app.work_playing and _visible_at(app.travel_seconds) and absf(app.travel_seconds-9.5)<.1,"Dragging while playing resumes at 4×")
	for i in 9:app._process(.25)
	check(not app.work_playing and app.interface.slider.ratio>.999 and not cutaway.visible,"The short clip stops back on the map")
	click(app.play)
	check(app.work_playing and app.travel_seconds==0.,"Replay begins at the work harbour")
	app._seek_trip(8.)
	click(app.journey_button)
	check(not cutaway.visible and board.polder.baggerseconden<0.,"Stop clears the cutaway and its clock")

func _tour()->void:
	app._atlas_home()
	await flush()
	app._choose_speed(1.)
	click(app.journey_button)
	var start:float=app._ijsduur+_shot("De baggermolen")
	print("Baggermolen in Hele reis at ",start)
	app._seek_trip(start-1.)
	check(app.topic.text=="De Werkhaven" and not cutaway.visible,"The work harbour precedes the demonstration")
	app._seek_trip(start+8.)
	app.presentation.toggle()
	await flush()
	var box:Rect2=cutaway.get_global_rect()
	check(_visible_at(8.) and app.reis.shots[app.beeld].lens=="bagger" and cutaway.expanded and cutaway._lines.size()<=4
		and board.get_global_rect().grow(.1).encloses(box) and not app.presentation.tools.get_global_rect().intersects(box)
		and not app.presentation.card.get_global_rect().intersects(box),"Enlarged cutaway clears the controls in Hele reis")
	app.presentation.toggle()
	await flush()
	app._seek_trip(start+16.)
	click(app.play)
	for i in 8:app._process(.25)
	check(app.work_playing and app.topic.text=="Van twee kanten" and not cutaway.visible and board.polder.baggerseconden<0.,
		"The tour continues with dike building and releases the machine clock")
	click(app.journey_button)

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	dikes=board.embankments
	f=app.field
	cutaway=app.bagger
	mill=board.polder.baggerdek
	await flush()
	_mechanism()
	await _clip()
	await _tour()
	print("Baggermolen 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed else 0)
