extends "res://tests/test_works_04Y.gd"
## Exercise the same scene, menu and playback clock as the desktop viewer.
## Sample the final caption after each tick, including very short interruptions.

func _overview()->void:
	app.pick_year(925.)
	await flush()
	click(app.play)
	var seen:Array[String]=[]
	var forward:=true
	for tick in 2400:
		if not app.moving_time or app.selected_date>=1350.:break
		var before:float=app.selected_date
		app._process(.0625)
		forward=forward and app.selected_date>=before
		if app.selected_date<930. or app.selected_date>=1350.:continue
		var title:String=app.topic.text
		if seen.is_empty() or seen[-1]!=title:seen.append(title)
	app._pause()
	check(forward and app.selected_date>=1350. and not seen.is_empty() and not seen.has(""),"Afspelen covers the medieval overview")
	var repeated:Array[String]=[]
	for title in seen:
		if seen.count(title)>1 and not repeated.has(title):repeated.append(title)
	check(seen.has("Urch in de oorkonde") and seen.has("Wichman en het klooster in Elten"),"The overview includes both charters")
	check(repeated.is_empty(),"No returning medieval cards after interruptions. Repeated: "+", ".join(repeated))
	for detail in ["Zilver in Stavoren","Sloten in het veen","Wonen op een terp","Zeven paar schoenen"]:
		check(not seen.has(detail),"Optional detail stays out of Afspelen: "+detail)

func _switch_modes()->void:
	app.pick_year(1225.)
	check(app.topic.text=="Zeven paar schoenen","Manual selection starts in detail")
	click(app.play)
	var copy:String=app.intro.text
	check(app.topic.text=="Van Almere naar Zuiderzee","Ordinary play changes the caption before the first tick")
	click(app.play)
	app._feedback()
	check(not app.moving_time and app.intro.text==copy,"Pause preserves the overview caption")
	click(app.play)
	check(app.moving_time and app.intro.text==copy,"Resume preserves the overview caption")
	app.pick_year(1225.)
	check(app.topic.text=="Zeven paar schoenen","Selecting the same date again restores the detail")

func _guided()->void:
	click(app.journey_button)
	for shot in app.reis.shots:
		if shot.start==850.:app._render_tour(shot.at)
	var seen:Array[String]=[]
	var charter_year:=-1
	var elten_year:=-1
	var prompts:=false
	for tick in 6000:
		if tick%60==0:await flush(1)
		app._process(.125 if app.selected_date<975. else .25)
		if app.selected_date>=1663.:break
		if app.selected_date<850.:continue
		var title:String=app.topic.text
		if title=="Urch in de oorkonde" and charter_year<0:charter_year=int(app.selected_date)
		if title=="Wichman en het klooster in Elten" and elten_year<0:
			elten_year=int(app.selected_date)
			check(app._kaartje=="" and "in leen" in app.intro.text,"Otto and the monk in Cologne leave the frame before Elten")
		prompts=prompts or "Schuif terug" in app.intro.text or "?" in title+app.intro.text
		if seen.is_empty() or seen[-1]!=title:seen.append(title)
	check(elten_year==968,"The second donation first appears in 968")
	check(charter_year==966,"The charter first appears in 966")
	check(seen.slice(0,9)==["Vikingen in de streek","Een erf aan het water","Urch in de oorkonde","Wichman en het klooster in Elten",
		"Onvrije mensen","Naerdinkland en Urk","De drie Friese gouwen","Zilver in Stavoren","Het veen zakt"],
		"Two separate charters, then the regional maps before the farming sequence")
	var ordered:=["Het veen zakt","Akkers in lange stroken","Wonen op een huisterp","De zee wint terrein","De pacht op Urk",
		"Vertrek uit Keulen","Bezoek uit Keulen","Aan land bij de hof","Zeven paar schoenen","Terug naar Keulen",
		"Een dorp dat opschuift","De graaf van Holland","Van Sudergo naar Westergo","De bisschop van Utrecht",
		"Kapers bij Kuinre","De heren van Kuinre","Van Urc in Kampen","Een kogge bij Urk","De familie Van Voorst",
		"Dirk van Zwieten","De Sterkte","Een zware pijlpunt","Herman van Kuinre","Een eed met vijf helpers","De hoge westkant","Alijt van Kuinre",
		"De klok van de oude kerk","Evert Zoudenbalch","De familie Zoudenbalch","Arent toe Boecop op Urk","Gerrit Zoudenbalch","Fuiken op het oude land",
		"Vrouwe Barbara van Essesteyn","Een kerk op de bult","Johan van de Werve","Stenen in het water","De regels van Johan",
		"Amsterdam wordt heer","Bezoek uit Amsterdam"]
	var prev:=-1
	var correct:=true
	for title in ordered:
		correct=correct and seen.count(title)==1 and seen.find(title)>prev
		prev=seen.find(title)
	check(app.selected_date>=1663. and correct,"The complete journey includes overlapping chapters exactly once, in chronological order")
	check(seen.has("Fuiken op het oude land") and not prompts,"The journey never asks the reader to rewind to 1559")
	if app.journey!=app.Leg.OFF:click(app.journey_button)

func _works_captions()->void:
	# The preceding test now ends on the local Amsterdam camera. Start
	# the independent regional examples on the regional map.
	app._atlas_home()
	for point in [[1949.6,"Ramspolbrug"],[1951.,"De Knardijk"],[1971.,"Over de Ketelbrug"],
			[1974.,"De Houtribdijk"],[board.dates[16],"Twee meren"],[1968.5,"Zuidelijk Flevoland"]]:
		app.pick_year(point[0])
		check(board.mode=="follow" and app.topic.text==point[1],"Regional caption at "+str(point[0])+" is "+point[1])

func _construction_stages()->void:
	for point in [[board.dates[10],"Opnieuw pompen","Weer onder water"],
			[app.S.RAM1,"Het eerste deel","Een brug in drie delen"],
			[board.dates[13],"Oostelijk Flevoland","De polder valt droog"]]:
		app.pick_year(point[0])
		var stamp:String=app.interface.date_label.text
		check(app.topic.text==point[1],"The selected construction date has its own caption: "+stamp)
		click(app.play)
		check(app.work_playing and app.topic.text==point[2] and app.interface.date_label.text==stamp,
			"The overview groups events without moving their dates: "+stamp)
		click(app.play)
		app._feedback()
		check(not app.work_playing and app.topic.text==point[2],"Pause keeps the explanation: "+stamp)
		app.pick_year(point[0])
		check(app.topic.text==point[1],"Reopening a grouped date restores its own caption: "+stamp)

func _bookmarks()->void:
	for example in [[app.FARM_EXAMPLE,-4209.,"Graan op de oeverwal"],
			[app.SILVER,1.,"Zilver in het Urkerbos"],[app.CHARTER,966.,"Urch in de oorkonde"],
			[app.MOUNDS,1180.,"Wonen op een terp"],[app.URBAR,1225.,"Zeven paar schoenen"]]:
		await work_book(example[0])
		if app.presentation.active:key(KEY_ESCAPE)
		await flush()
		check(not app.moving_time and app.selected_date==example[1] and app.topic.text==example[2],
			"Manual bookmark opens the original detail: "+example[2])

func _bult()->void:
	await work_book(app.PLAY_AMSTERDAM)
	check(board.amstel.patrol and app.work_playing,"Amsterdam tour starts")
	if app.presentation.active:key(KEY_ESCAPE)
	for stop in [[app.WITSEN,1710,"Witsen bekijkt de schade"],[app.NEW_CHURCH,1786,"Ook de toren wijst de weg"]]:
		await work_book(stop[0])
		if app.presentation.active:key(KEY_ESCAPE)
		check(board.amstel.patrol and not app.work_playing and floori(board.year)==stop[1] and app.topic.text==stop[2],
			"Amsterdam bookmark retains its own caption: "+stop[2])

	await work_book(app.PLAY_BULT)
	check(app.work_playing and not board.amstel.patrol and board.year==1668.,"Amsterdam returns to the 1668 overview")
	var seen:Array[String]=[]
	var church:=false
	var forward:=true
	for tick in 2400:
		if not app.work_playing:break
		var before:float=board.year
		app._process(.125)
		forward=forward and board.year>=before
		var title:String=app.topic.text
		if seen.is_empty() or seen[-1]!=title:seen.append(title)
		if floori(board.year)==1786 and title=="Een nieuwe kerk":church=true
	check(forward and not app.work_playing and board.year==1832.,"Overview moves forward to 1832")
	check(seen.count("De rand van het eiland")==1,"The coastal story appears only once")
	check(church,"Playback shows the general church story in 1786")
	for detail in ["Witsen bekijkt de schade","Voor anker op de Reede","Het Topshoofd","Ook de toren wijst de weg"]:
		check(not seen.has(detail),"Amsterdam detail stays out of the overview: "+detail)

	await work_book(app.PLAY_LEVEN)
	check(board.leven.lesson and app.work_playing,"Leven met het water starts")
	if app.presentation.active:key(KEY_ESCAPE)
	await work_book(app.PLAY_BULT)
	check(not board.leven.lesson and app.work_playing and board.year==1668. and app.topic.text=="Een licht op de klif",
		"Leven met het water returns to the 1668 overview")
	click(app.bult_buttons[1786])
	check(not app.work_playing and board.year==1786. and app.topic.text=="Een nieuwe kerk","The local 1786 button uses the general tour")

func _run()->void:
	root.size=Vector2i(1280,720)
	app=load(ProjectSettings.get_setting("application/run/main_scene")).instantiate()
	root.add_child(app)
	app.set_process(false)
	board=app.board
	f=app.field
	await flush()
	await _overview()
	_switch_modes()
	await _guided()
	_works_captions()
	_construction_stages()
	await _bookmarks()
	await _bult()
	print("Chronology 07C: %d passed, %d failed"%[passed,failed])
	quit(1 if failed else 0)
