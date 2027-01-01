extends "res://tests/test_works_04Y.gd"
## Time the actual captions and visible herds in the main scene. The
## calendar, episode clock and engineering clock need not advance equally.
const STEP:=.25

func _herds_visible()->bool:
	var r=f.regional
	if not r.fauna.is_visible_in_tree() or r.camera.size>300000.:return false
	var count:=0
	for animal in r.fauna.animals:
		if animal.body.is_visible_in_tree() and animal.body.scale.y>=.95*animal.height and r.camera.is_position_in_frustum(animal.body.global_position):
			count+=1
	return count==7

func _replay()->void:
	click(app.journey_button)
	for i in 48:app._process(.125)
	var early:float=app.counter
	var text:String=app.intro.text
	for i in 80:app._process(.125)
	var later:float=app.counter
	click(app.play)
	click(app.rewind_button)
	check(not app.moving_time and app.travel_seconds==6. and is_equal_approx(app.counter,early) and app.intro.text==text,
		"Paused replay restores the caption and the paced position ten seconds earlier")
	for i in 16:app._process(.125)
	check(app.travel_seconds==6. and is_equal_approx(app.counter,early),"A pause never consumes reading time")
	click(app.play)
	for i in 80:app._process(.125)
	check(app.travel_seconds==16. and is_equal_approx(app.counter,later),"Resume repeats the same ten seconds without restarting the passage")
	click(app.journey_button)

func _route(guided:bool)->void:
	var name:="Afspelen · Hele reis" if guided else "Kort overzicht"
	var speed:=2. if guided else 1.
	app._choose_speed(speed)
	app.pick_year(app._opening_year())
	f.move_to("region","tilt",0.)
	await flush()
	if guided:click(app.play)
	else:await work_book(app.KORT_OVERZICHT)
	check((app.journey==app.Leg.ICE) if guided else (app.journey==app.Leg.OFF),name+" starts in the intended mode")
	var seconds:=0.
	var since:=0.
	var title:String=app.topic.text
	var body:String=app.intro.text
	var short:Array[String]=[]
	var seen:={}
	var repeats:=false
	var animals:=0.
	var elapsed_step:=STEP/speed
	var forward:=true
	var previous:float=app.selected_date
	var next_shot:=0
	var complete:=true
	for i in 85*60*4:
		if not (app.moving_time or app.work_playing or app._wait_for_region):break
		if title=="Mammoeten en rendieren" and _herds_visible():animals+=STEP
		if guided and app.beeld>=0 and app.beeld!=next_shot-1:
			complete=complete and app.beeld==next_shot and app.topic.text==app.reis.shots[app.beeld].copy[1] and app.intro.text==app.reis.shots[app.beeld].copy[2]
			next_shot+=1
		var prior:int=app.beeld
		app._process(elapsed_step)
		if f.running:f.advance(elapsed_step)
		if f.switching:f.advance_change(elapsed_step)
		if board.moving:board.advance(elapsed_step)
		seconds+=STEP
		forward=forward and (_story_order(prior,previous) if guided else app.selected_date>=previous-.00001)
		previous=app.selected_date
		if title!=app.topic.text or body!=app.intro.text or not (app.moving_time or app.work_playing or app._wait_for_region):
			var key:=title+"\n"+body
			repeats=repeats or seen.has(key)
			seen[key]=true
			var target:=maxf(10.,4.+.4*body.split(" ",false).size())
			if seconds-since+.00001<target:
				short.append("%s (%.2f / %.2f)"%[title,seconds-since,target])
			since=seconds
			title=app.topic.text
			body=app.intro.text
		if i%80==0:await flush(1)
	print(name," at ",speed,"x, ",seen.size()," passages in ",seconds," normal-speed seconds. Herds visible for ",animals," s.")
	check(forward and not app.work_playing and not app.moving_time and app.selected_date==app.MODERN_DATE and seen.size()>75,
		name+" finishes with no unexplained changes of date")
	if guided:check(complete and board.morgen.year==2040. and app.interface.date_label.text=="2040" and next_shot==app.reis.shots.size(),"Main Play shows every scripted passage in sequence")
	check(not repeats,name+" has no returning passages")
	check(short.is_empty(),name+" meets the reading budget for every passage. Short: "+", ".join(short))
	check("Urker vissers" in " ".join(seen.keys()) and "mammoetbotten" in " ".join(seen.keys()),name+" connects the herds to Urk's North Sea fishermen")
	check(animals>=20.,name+" gives both herds at least twenty seconds at normal speed")

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	_replay()
	await _route(false)
	await _route(true)
	print("Leestijd 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed else 0)
