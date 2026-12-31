extends "res://scripts/landschap_05P.gd"
## Two stops on the original phase slider. The 05P route and the time
## scale of dated years are independent of this part of the ice retreat.
const NEAR_TILL:=270862
const WIDE_TILL:=270938
func _new_field():return preload("res://scripts/flight_05Q.gd").new()

func _add_retreat_periods()->void:
	book.add_item("Saalien · Urk, Tollebeek en Schokland",NEAR_TILL)
	super._add_retreat_periods()
	book.add_item("Saalien · de stuwwallen rond Urk",WIDE_TILL)

func _book_date(i:int)->void:
	var id:=book.get_item_id(i)
	if id in [NEAR_TILL,WIDE_TILL]:
		board.touring=false
		book.select(0)
		_go_stage(.862 if id==NEAR_TILL else .938)
		return
	super._book_date(i)

func _episode_step(p:float,delta:float)->float:
	# Continue precisely through the change of pace, even on a long frame.
	var left:=minf(delta,.25)
	if p<.84:
		var step:=minf(left,(.84-p)*78.)
		left-=step
		p+=step/78.
	return p+left/260.

func _early_caption(t:int)->void:
	super._early_caption(t)
	if t>=Saal.MODEL_START or not episode_active or episode.progress<.84:return
	var p:float=episode.progress
	interface.date_label.text="Saalien  ·  terugtocht"
	if p<.895:
		_show_story(["SAALIEN","Buren van Urk","Ten oosten van Urk liggen twee kleinere hoogten van keileem. De ene ligt bij Tollebeek, de andere in het noordwesten van Schokland."])
	elif p<.927:
		_show_story(["SAALIEN","Ruggen in het land","In Midden-Nederland duwde het ijs de bodem voor zich uit en opzij. Zo ontstonden hoge ruggen van zand en grind, de stuwwallen van de Veluwe en het Gooi."])
	elif p<.962:
		_show_story(["SAALIEN","Van Texel tot Steenwijk","Volg de lagere ruggen van Texel via Wieringen en Gaasterland naar Steenwijk. Op veel plekken schoof het ijs later over de ruggen heen en liet er keileem achter."])
	else:
		_show_story(["SAALIEN","Na het landijs","Als het landijs smelt, stroomt er meer water naar zee en stijgt de zeespiegel. Op het land blijven de ruggen achter die het ijs heeft opgestuwd."])

func _feedback()->void:
	super._feedback()
	if not unified or not canvas.visible or board.visible or not episode_active or not saal_row:return
	if episode.progress>=.84 and episode.progress<.964:
		ice_key.get_child(4).color=Color("#917786")
		ice_key.get_child(5).text="Ruggen en hoogten"
		coast_button.text="Kust van nu" if field.regional.camera.size>115000. else "Kust buiten beeld"
