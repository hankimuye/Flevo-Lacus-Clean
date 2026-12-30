extends RefCounted
## POC-03Z: presentation only; use astronomical years internally, Dutch civil
## years for display. BP source dates remain recorded in original source details.
const Timeline=preload("res://scripts/timeline.gd")
const MONTHS:=["januari","februari","maart","april","mei","juni","juli","augustus","september","oktober","november","december"]

static func grouped(value:int)->String:
	var digits:=str(absi(value))
	var result:=""
	for i in range(digits.length()):
		if i>0 and (digits.length()-i)%3==0:result+="."
		result+=digits[i]
	return ("-" if value<0 else "")+result

static func year_label(value:float, approximate:bool=false)->String:
	var astronomical:=floori(value)
	var bce:=astronomical<=0
	var civil:=1-astronomical if bce else astronomical
	# Ancient ice map labels are intentionally rounded to a millennium.
	if approximate:civil=maxi(1,roundi(civil/1000.0)*1000)
	return ("ca. " if approximate else "")+(grouped(civil) if bce else str(civil))+(" v.Chr." if bce else " n.Chr.")

static func day_label(value:float)->String:
	# Use the existing calendar decoder (including leap years).
	var date:=Timeline.modern_day(value)
	var y:int=date.year
	var ordinal:int=date.ordinal
	for m in range(12):
		var length:int=Timeline.MONTH_DAYS[m]+(1 if m==1 and Timeline.is_leap(y) else 0)
		if ordinal<length:return "%d %s %d"%[ordinal+1,MONTHS[m],y]
		ordinal-=length
	return year_label(value)

static func selected_label(app)->String:
	var y:float=app.selected_date
	match app.learner_profile_id:
		"ice_episode":
			var p:float=app.episode.progress
			var phase:="aangroei" if p<0.5 else ("maximum" if p==0.5 else "terugtrekking")
			return "Saalien: "+phase+" (schematisch)"
		"ice_maximum":
			# The MIS 6 maximum is an extent reference, not a dated snapshot.
			return "Saalien: grootste ijsuitbreiding"
		"ice_motion_model","ice_motion_dated":
			return year_label(y,true)+" · ijsrand in het model"
		"ice_held":
			return year_label(y,true)+" · kaart blijft gelijk"
		"ice_model","ice_dated":
			return year_label(y,true)+" · bronkaart"
		"rce_map","regional_map","coastal_map","map_1850":
			return year_label(y)+" · reconstructie"
		"rce_transition","regional_transition":
			return year_label(y)+" · tussenbeeld"
		"dikes":
			var event:="verbinding Urk–Lemmer" if app.selected_stage_index==app.EngineeringStages.SHORE_END+1 else "ringdijk gesloten"
			return day_label(y)+" · "+event
		"drainage":
			if y==app.drainage.start:return day_label(y)+" · start drooglegging"
			if y==app.drainage.finish:return day_label(y)+" · officieel droog"
			return day_label(y)+" · drooglegging in het model"
		"relief_2000":
			return "ca. "+year_label(y)+" · hoogtemodel"
		"modern":
			return year_label(y)+" · recente gegevens"
	return year_label(y)
