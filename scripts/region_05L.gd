extends "res://scripts/saalien_region_05G.gd"
## Keep the ice overview inside its projected source even after returning
## from a steeply magnified view of Urk. Geography and dates are unchanged.
const ICE_PITCH:=50.4
const VILLAGE_START:=1050.
const LABEL_LEAD:=32.
const SYMBOL_RISE:=24.

func project_frame(frame:Vector3,angle:float,depth:float)->void:
	if year<JOIN:
		# Use the same easing as the 05E overview flight. Apply it before
		# projection so the camera origin and direction have the same pitch.
		var wide:=maxf(angle,deg_to_rad(ICE_PITCH))
		angle=lerpf(wide,angle,smoothstep(0.,.80,source_part))
	super.project_frame(frame,angle,depth)
	if year<=VILLAGE_START-LABEL_LEAD or year>=VILLAGE_START+SYMBOL_RISE:return
	if year<VILLAGE_START:
		_make_room()
	else:
		_reveal_places()

func _make_room()->void:
	# Both existing names change their cartographic offsets at 1050.
	# Work from the freshly projected 04V positions on each redraw, so
	# reverse playback and repeated camera changes follow the same path.
	var u:=smoothstep(VILLAGE_START-LABEL_LEAD,VILLAGE_START,year)
	var ratio:float=camera.size/FRAMES.region.y
	var marker:Vector3=symbols.urk.position
	var goal:=marker.lerp(Vector3(-1600.,320.,1700.),.48+.52*ratio)
	goal.y=320.
	var second:=Vector3(8850.+950.*(1.-ratio),320.,2490.)
	_slide_label("urk",goal,u)
	_slide_label("sch",second,u)

func _slide_label(key:String,goal:Vector3,u:float)->void:
	var l:Label3D=labels[key]
	l.position=l.position.lerp(goal,u)
	l.visible=_framed(symbols[key].position,5.) and _framed(l.position,l.text.length()*9.7+12.)

func _reveal_places()->void:
	# Apply visual scale only after the full-size dry-ground test. Never
	# show a settlement before its original start or on submerged ground.
	var u:=smoothstep(VILLAGE_START,VILLAGE_START+SYMBOL_RISE,year)
	for place in spec.places:
		if place.id!="urk" and place.start!=VILLAGE_START:continue
		var node:Node3D=symbols[place.id]
		if not node.visible:continue
		node.scale*=maxf(.0001,u)
		if place.id=="urk" or not labels.has(place.id):continue
		var l:Label3D=labels[place.id]
		l.modulate.a*=u
		l.outline_modulate.a*=u
