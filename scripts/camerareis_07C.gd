extends RefCounted
## One continuous camera for the closing part of Hele reis. Calendar time
## doubles back after the auction and stops at 2027, so frame in film seconds.
## Only the camera uses this track. Actors still use their own local clocks.
const Track=preload("res://scripts/visserij_06R.gd")
var keys:Array=[]

# Fraction of the caption, east, vertical span, south, pitch, aim height.
# Two identical keys give a still view without stopping the clock.
func _add(shot,rows:Array)->void:
	for row:Array in rows:
		var t:float=shot.at+row[0]*shot.seconds
		assert(keys.is_empty() or t>keys[-1][0])
		keys.append([t,row[1],row[2],row[3],row[4],row[5] if row.size()>5 else 0.])

func build(shots:Array,b)->void:
	keys.clear()
	for shot in shots:
		if shot.start<1986.:continue
		if shot.lens=="toekomst":
			_motion(shot,b.morgen,true)
		elif shot.lens=="zee":
			_motion(shot,b.zee,false)
		elif shot.lens=="wijken":
			var end:Vector3=b.DISTRICTS.wijken
			_add(shot,[[.13,575.,1550.,173.,46.,5.],[.34,1530.,2280.,-23.,46.],
				[.59,end.x,end.y,end.z,43.],[1.,end.x,end.y,end.z,43.]])
		elif shot.lens=="hele_urk":
			var town:Vector3=b.DISTRICTS.hele_urk
			_add(shot,[[.29,town.x,town.y,town.z,44.],[.67,town.x,town.y,town.z,44.],
				[.93,1850.,1070.,1000.,45.]])
		elif shot.lens=="grens":
			# Keep both ends of the municipal boundary visible as it changes.
			var frame:=[1300.,6200.,200.,42.] if shot.start>=2001. else [700.,3800.,0.,42.]
			_add(shot,[[.18]+frame,[.76]+frame])
		elif shot.lens=="routes":
			_add(shot,[[.29,1210.,1747.,-1193.,45.],[.72,1199.,1664.,-1205.,45.]])
		elif shot.lens=="groei":
			if shot.start==1986.:
				# Leave the Schipperkade at the precise last harbour pose.
				b.groei.harbour=true
				var last:Vector4=b.groei.framing(shot.start)
				b.groei.harbour=false
				_add(shot,[[0.,last.x,last.y,last.z,49.,last.w],
					[.28,620.,840.,117.,48.,11.],[.45,1180.,1380.,-231.,47.,13.],
					[.64,1569.,920.,-442.,46.,11.],[.78,1569.,970.,-442.,46.,11.]])
			elif shot.start==1993.:
				# From the forest edge, cross the canal once to the fish processors.
				_add(shot,[[.12,1250.,2300.,-68.,46.,10.],[.39,1360.,845.,929.,47.,10.],
					[.68,1360.,845.,929.,47.,10.],[.99,750.,1430.,523.,49.,13.]])
			elif shot.start==2000.:
				_add(shot,[[.16,1120.,1840.,314.,46.,12.],[.35,2050.,1050.,260.,44.,11.],
					[.52,2235.,552.,251.,43.,10.],[.72,2235.,552.,251.,43.,10.]])
			else:
				_add(shot,[[.12,2330.,1180.,238.,45.,12.],[.35,2490.,507.,241.,43.,10.],
					[.68,2540.,500.,243.,43.,10.],[.95,1970.,1910.,134.,45.,12.]])
		elif shot.lens=="kade":
			_harbour(shot)
		elif shot.lens=="urk":
			_add(shot,[[.19,662.,2100.,23.,44.,8.],[.43,315.,1160.,206.,42.,5.],
				[.70,315.,1160.,206.,42.,5.],[.95,902.,3290.,205.,42.]])

func _harbour(shot)->void:
	if shot.start<1997.:
		_add(shot,[[.19,470.,659.,338.,49.,11.],[.36,470.,659.,338.,49.,11.],
			[.71,1130.,1930.,757.,49.,17.],[.96,1630.,1220.,1090.,49.,14.]])
	elif shot.start<1998.:
		_add(shot,[[.24,1880.,409.,1230.,49.,10.],[.48,1920.,225.,1250.,49.,10.],
			[.94,1920.,225.,1250.,49.,10.]])
	elif shot.start<1999.:
		_add(shot,[[.39,1440.,1670.,917.,49.,14.],[.55,1130.,1980.,757.,49.,18.],
			[.77,1130.,1980.,757.,49.,18.]])
	elif shot.start<2000.:
		_add(shot,[[.12,506.,841.,406.,49.,11.],[.51,363.,328.,307.,49.,8.]])
	elif shot.start<2002.:
		_add(shot,[[.36,331.,148.,355.,49.,8.],[.97,331.,148.,355.,49.,8.]])
	else:
		_add(shot,[[.45,350.,298.,283.,49.,8.],[.78,330.,340.,276.,49.,8.]])

# Preserve the truck, marina, crane and bridge close-ups. Convert their
# key times to film seconds before interpolating, so the slope carries
# through a change in reading time. Never interpolate yaw or the top toggle.
func _motion(shot,scene,future:bool)->void:
	var interval:Vector2=shot.action
	var saved:float=scene.seconds
	for key:Array in scene.SHOTS:
		var t:float=key[0]
		if t<=interval.x or t>interval.y:continue
		if future and t<=2.:continue # approach Port of Urk directly from the east
		if not future and t==69.:continue
		scene.seconds=t
		var u:=inverse_lerp(interval.x,interval.y,t)
		var frame:=Vector4(key[1],key[2],key[3],key[4])
		var pitch:float=scene.inclination()
		# Give the close views room to pull back. Leave the bridge and
		# crane a little earlier, without retiming their movement.
		if future:
			match t:
				14.8:frame.y=1950.
				17.:frame.y=1150.
				21.:frame.y=148.
				23.:
					frame.y=178.
					u=inverse_lerp(interval.x,interval.y,22.)
				46.:frame.y=181.
				49.:
					frame.y=228.
					u=inverse_lerp(interval.x,interval.y,47.5)
		else:
			match t:
				85.5:frame.y=96.
				87.:
					frame=Vector4(2090.,267.,1374.,-21.)
					pitch=36.
				90.:
					_add(shot,[[inverse_lerp(interval.x,interval.y,88.6),1900.,920.,1235.,42.,-17.]])
					frame.y=1800.
				95.:pitch=41.
				98.:frame.y=95.
				99.:frame.y=97.
				106.5:frame.y=96.
				110.:frame.y=615.
		_add(shot,[[u,frame.x,frame.y,frame.z,pitch,frame.w]])
	scene.seconds=saved

func apply(b,t:float)->void:
	if keys.is_empty() or t<keys[0][0]:return
	b.reisbeeld=Vector4(Track.interpolate(keys,t,1),Track.interpolate(keys,t,2,true),
		Track.interpolate(keys,t,3),Track.interpolate(keys,t,5))
	b.reishoek=Track.interpolate(keys,t,4)
