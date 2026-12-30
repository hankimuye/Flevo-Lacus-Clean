extends RefCounted
## POC-03Y: evidence categories describe the displayed model, never a confidence score.
const CATALOGUE="res://data_learning_notice/manifest.json"
var profiles:Dictionary={}
func configure()->bool:
	var m=JSON.parse_string(FileAccess.get_file_as_string(CATALOGUE))
	if not m is Dictionary or m.get("format")!="flevo-lacus-learning-notices-v1":return false
	for path in m.sources:
		# Historical code hashes are provenance. Edited scripts must remain runnable.
		if str(path).ends_with(".gd"):continue
		if FileAccess.get_sha256("res://"+str(path))!=str(m.sources[path]):return false
	profiles=m.profiles
	for k in profiles:
		var p:Dictionary=profiles[k]
		for field in ["title","summary","explanation","source"]:
			if not p.has(field) or not p[field] is String or p[field].is_empty():return false
	return profiles.size()==17

func classify(app)->String:
	# Use the actual source mode, not the text of a date or the slider position.
	var y:float=app.selected_date
	if y<app.Early.START:
		if app.episode_active:return "ice_maximum" if app.source_peek else "ice_episode"
		if app.ice_age.moving_active:
			return "ice_motion_model" if app.ice_age.motion_left_index<app.DatedIce.FIRST_INDEX else "ice_motion_dated"
		if y>app.Ice.YEARS[-1]:return "ice_held"
		var i:int=app.ice_age.selected_index
		if i==2:return "ice_maximum"
		return "ice_dated" if i>=app.DatedIce.FIRST_INDEX else "ice_model"
	if app.modern_active:return "modern"
	if app.corrected_active:return "relief_2000"
	if app.drainage.active:return "drainage"
	if y>1850:return "dikes"
	if y<app.Early.END:
		return "rce_map" if app.early.fraction==0.0 else "rce_transition"
	var stage:Dictionary=app.timeline_stages[app.selected_stage_index]
	if y!=float(stage.date):
		if y>=800 and y<1250:return "regional_transition"
		return "rce_transition"
	if y in [900.0,1100.0]:return "regional_map"
	if y==1850:return "map_1850"
	if y>=1250:return "coastal_map"
	return "rce_map"
