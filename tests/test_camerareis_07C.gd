extends "res://tests/test_tijdschuif_07C.gd"
## Sample the actual chart camera across scene changes. A long jump in
## metres can be fine at map scale but disastrous from a street close-up.

func _sweep()->void:
	var start:=_shot("Nieuwe buurten in de polder")-.2
	var end:float=app.reis.duration
	var eye:Camera3D=board.camera
	var last:Vector3
	var pitch:=0.
	var pan:=0.
	var zoom:=0.
	var tilt:=0.
	var steady:=true
	var visible_town:=true
	var prepared:=false
	var hops:=0
	var old:=-1
	var amount:=0.
	for i in range(floori((end-start)*10.)+1):
		var t:=start+.1*i
		app._render_tour(t)
		var view:Vector3=board.current
		view.y=eye.size
		var angle:=rad_to_deg(asin(eye.basis.z.y))
		if i>0:
			var delta:=Vector2(view.x-last.x,view.z-last.z)
			pan=maxf(pan,delta.length()/minf(last.y,view.y))
			zoom=maxf(zoom,absf(log(view.y/last.y)))
			tilt=maxf(tilt,absf(angle-pitch))
		if old!=app.beeld:hops+=1
		old=app.beeld
		steady=steady and board.camera==eye and board.visible and view.is_finite() and view.y>0.
		if board.year>=2019.:
			visible_town=visible_town and board.urban.amount+.00001>=amount
			amount=board.urban.amount
		if t<app.reis.toekomst_start and t>=app.reis.toekomst_start-.2:
			prepared=board.morgen.haven==null and not board.morgen.is_visible_in_tree() and not board.morgen.ring.is_empty()
		last=view
		pitch=angle
		if i%150==0:await flush(1)
	print("Peak per 0.1s: pan/span ",pan,", log zoom ",zoom,", tilt ",tilt,", captions ",hops)
	check(steady and hops>=30,"One camera from Schipperkade through the 2040 comparison")
	check(pan<.085,"No cut across town on the way to the next caption")
	check(zoom<.08,"No sudden zoom to or from the municipal boundaries")
	check(tilt<1.,"No tilt step at the survey/scenario handover")
	check(visible_town and amount==1.,"The streets and buildings stay on the map when it pulls back")
	check(prepared,"Future geometry is ready but hidden until the scenario begins")

func _controls()->void:
	var at:float=app._ijsduur+_shot("Bijna vijf vierkante kilometer erbij")
	app._seek_trip(at-1.6)
	var eye:Camera3D=board.camera
	var held:=eye.transform
	var span:=eye.size
	app._process(.25)
	check(held==eye.transform and span==eye.size,"Pause holds a moving view")
	app._seek_trip(at+16.)
	app._seek_trip(at-1.6)
	check(eye.transform.is_equal_approx(held) and is_equal_approx(span,eye.size),"Scrub back to the same point during a zoom")
	board.bearing=.65
	board.top=1.
	board.overhead=true
	board.set_projection()
	app._choose_speed(4.)
	click(app.play)
	for i in 12:app._process(.1)
	check(app.work_playing and board.grenzen.jaar==2001 and board.grenzen.actief and eye.basis.z.y>.999 and is_equal_approx(board.bearing,.65),"4x preserves bearing and top view through the boundary")
	click(app.journey_button)
	check(board.reisbeeld.y==0. and app.journey==app.Leg.OFF,"Stop releases the guided camera")

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	dikes=board.embankments
	await flush()
	click(app.play)
	await _sweep()
	_controls()
	print("Camerareis 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed>0 else 0)
