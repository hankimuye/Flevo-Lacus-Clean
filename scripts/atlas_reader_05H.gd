extends "res://scripts/saalien_atlas_05G.gd"
## Presentation for the Atlas reached from the continuous viewer. The archived
## scenes keep their original evidence catalogues and checked data files.
const ATLAS_HELP := """Het gele punt geeft aan waar Urk nu ligt.

Kies een periode of sleep de tijdschuif. Met de pijltoetsen ga je naar een volgend of vorig moment. De tijdstappen verschillen per periode.

Sleep over de kaart om te draaien en te kantelen. Met het muiswiel zoom je in en uit. Klik op de zoomfactor om terug te gaan naar het overzicht.

Vergelijk de twee ijstijden of bekijk twee landschappen rond Urk naast elkaar. Let op wat er bij het gele punt verandert.

Kies linksboven Terug naar 3D of druk op Esc. Je gaat verder bij het gekozen jaar. Je kunt ook via Ga naar periode… een andere plek op de tijdlijn kiezen."""

func _ready()->void:
	super._ready()
	if not unified:return
	# Keep the existing navigation and licence actions in this panel.
	learner_detail_button.hide()
	learner_context.hide()
	legend.note.hide()
	if is_instance_valid(archipelago):archipelago.river.text="Naeghel"
	legend.profiles.relative.title="Landijs in het Saalien"
	legend.profiles.regional_reference.title="Land en water"
	legend.profiles.archipelago.entries[1].label="Keileem"
	for key in ["regional_reference","regional_works"]:
		legend.profiles[key].entries[-1].label="Buiten het kaartgebied"
	for key in ["relief_modern","relief_2000","base:relief_modern","base:relief_2000"]:
		legend.profiles[key].entries[3].label="Hoogte van het terrein"
	chapter_choice.tooltip_text="Kies een periode in de geschiedenis van Urk."
	help_button.tooltip_text="Zo gebruik je de kaart en de tijdlijn."
	for label in help_dialog.find_children("*","RichTextLabel",false,false):
		label.text=ATLAS_HELP
	interface.date_label.tooltip_text="Tijdvak of jaar op de kaart"
	interface.slider.tooltip_text="Sleep door de tijd of gebruik de pijltoetsen. Met Home en End ga je naar het begin en einde."
	source_credits_button.tooltip_text="Bekijk de naamsvermeldingen en licenties."
	zoom_reset_button.tooltip_text="Terug naar het overzicht (1×)."
	zoom_in_button.tooltip_text="Inzoomen tot 2×."
	# The return action belongs at the start of the navigation, independent
	# of the changing caption height and the attribution row.
	var navigation:=chapter_choice.get_parent()
	east_button.reparent(navigation,false)
	navigation.move_child(east_button,0)
	east_button.text="Terug naar 3D"
	east_button.tooltip_text="Terug naar het landschap bij het gekozen jaar (Esc)"
	east_button.custom_minimum_size=Vector2(133,34)
	for state in ["normal","hover","pressed"]:
		var bg:=StyleBoxFlat.new()
		bg.set_corner_radius_all(5)
		bg.bg_color=Color("#9dded0") if state=="normal" else Color("#c4f5e9")
		east_button.add_theme_stylebox_override(state,bg)
		east_button.add_theme_color_override("font_"+("" if state=="normal" else state+"_")+"color",Color("#112934"))
	scale_option.tooltip_text="Vergelijk Urk op verschillende momenten vanaf dezelfde afstand."
	milestone_choice.tooltip_text="Kies een moment in de geschiedenis van de Zuiderzee."
	milestone_choice.set_item_text(0,"1850 · de Zuiderzee")
	milestone_choice.set_item_text(17,"ca. 2000 · het IJsselmeer")
	archipelago_toggle.tooltip_text="Wissel tussen de eilanden met nederzettingen en de kustlijn."
	holocene_button.text="Vergelijk twee kaarten rond Urk"
	_atlas_landforms()
	_setup_atlas_comparisons()

# The base map used to give every dry point the same shade, including all
# of 9000 BCE. Use the regional key on the existing Atlas geometry. The
# original colour option and the 250 BCE handover stay untouched.
func _atlas_landforms()->void:
	const FILE:="res://data_integrated/landforms_05H.rgba"
	const SIZE:=1024*201*4
	var data:=FileAccess.get_file_as_bytes(FILE)
	if data.size()!=6*SIZE or FileAccess.get_sha256(FILE)!="d27a285994d9b428d8518a9c8d823eac9dfe850b985be2dd769840cffac2d2bb":
		push_error("Cannot load the six Flevo Lacus landform palettes.")
		return
	var forms:=[{"label":"Rivierdal","rgb":[158,114,84]},
		{"label":"IJstijdgrond","rgb":[119,104,135]},
		{"label":"Zandgrond","rgb":[190,197,139]},
		{"label":"Veenland","rgb":[139,155,91]},
		{"label":"Kwelder","rgb":[212,175,109]},
		{"label":"Water","rgb":[71,126,153]},
		{"label":"Oever","rgb":[185,175,125]}]
	for k in 6:
		var name_key:="rce:%d"%k
		var img:=Image.create_from_data(1024,201,false,Image.FORMAT_RGBA8,data.slice(k*SIZE,(k+1)*SIZE))
		styled_textures[name_key]=ImageTexture.create_from_image(img)
		legend.profiles["base:"+name_key]={"title":"Landschap","entries":forms.slice(0,3) if k==0 else forms,"note":""}
		var between:=forms.duplicate()
		if k==5:between.append({"label":"Overig land","rgb":[113,149,97]})
		legend.profiles["base:rce:%d-%d"%[k,k+1]]={"title":"Landschap","entries":between,"note":""}


func _setup_atlas_comparisons()->void:
	# Static captions in the two optional comparison panels. The changing
	# pair of local maps is handled by the existing selection signals below.
	for node in comparison.panel.find_children("*","Label",true,false):
		var label:=node as Label
		if label.text.begins_with("Batchelor") or label.text.begins_with("DATED-1"):
			label.hide()
		elif label.text.begins_with("Grootste uitbreiding"):
			label.text="Grootste ijsuitbreiding"
	for node in holocene_comparison.panel.find_children("*","Label",true,false):
		var label:=node as Label
		if label.text==holocene_comparison.manifest.footer:
			label.text="In 966 noemt een oorkonde Urk al een eiland. Wanneer het water Urk en Schokland van elkaar scheidde, weten we niet precies."
		elif label.text.begins_with("Twee RCE-"):
			label.text="Het gele punt geeft op beide kaarten de plek van het huidige Urk aan."
	_format_source_comparison_dates()

func _format_source_comparison_dates()->void:
	for i in range(2):
		var anchor:Dictionary=holocene_comparison.manifest.anchors[holocene_comparison.pair_index+i]
		holocene_comparison.dates[i].text=DutchDates.year_label(anchor.year)
		holocene_comparison.site_labels[i].text="Bij Urk · "+str(anchor.site_label)
		if anchor.year==-249:
			holocene_comparison.summaries[i].text="Ten westen van Urk verbindt een doorgang het noordelijke en het zuidelijke meer."

func _update_view_feedback()->void:
	super._update_view_feedback()
	if not classroom_ready:return
	if interface.feedback.text.begins_with("Camera nadert Urk"):
		interface.feedback.text="Camera nadert Urk"
	elif interface.feedback.text.begins_with("Vergroot"):
		interface.feedback.text="Ingezoomd"
	interface.feedback.tooltip_text="Sleep om te draaien of te kantelen. Zoom met het muiswiel."

func _show_selected_date()->void:
	super._show_selected_date()
	if not unified or canvas.visible:return
	learner_context.hide()
	style_button.text="Kaartkleuren wisselen"
	archipelago_toggle.text="Kustlijn" if not archipelago_source_mode else "Veeneilanden"
	if episode_active:
		source_button.text="Terug naar de ijsrand" if source_peek else "Bekijk het grootste ijsdek"
	_atlas_story()

func _atlas_card(stamp:String,heading:String,body:String)->void:
	interface.date_label.text=stamp
	learner_title.text=heading
	learner_summary.text=body

func _atlas_story()->void:
	var t:=selected_date
	if regional_active:
		_atlas_works()
	elif modern_active:
		_atlas_card(DutchDates.year_label(t),"Urk aan het IJsselmeer","Vanuit de oude kern bij de haven groeide Urk naar het oosten, de polder in.")
	elif corrected_active:
		_atlas_card("ca. 2000","Het oude eiland","De Bult steekt nog steeds boven de vlakke polder uit. Daar liggen de oude straten van Urk.")
	elif learner_profile_id=="ice_maximum" or episode_active:
		var phase:="grootste ijsdek"
		if not source_peek and episode_active and episode.progress!=.5:
			phase="opmars" if episode.progress<.5 else "terugtocht"
		_atlas_card("Saalien · "+phase,"IJs uit het noorden","Tijdens het Saalien schoof het landijs over de plek van het huidige Urk. Bij het smelten van het ijs kwam die grond weer vrij.")
	elif t<Early.START:
		# The Atlas holds the earlier map throughout this gap in its ice series.
		var age:float=Ice.YEARS[7] if t>Ice.YEARS[7] and t<Ice.YEARS[8] else t
		var value:=200000 if age==Saal.BEGIN else 50*roundi(-age/50.)
		var stamp:="ca. "+DutchDates.grouped(value)+" v.Chr."
		if t< -126050:
			_atlas_card(stamp,"Het Saalien","In deze ijstijd bereikte het landijs Midden-Nederland. Vergelijk de ijsrand met de plek van Urk.")
		elif t< -113050:
			_atlas_card(stamp,"Het Eemien","Het werd warmer en de zee steeg. Kijk naar het water tussen Nederland en Engeland.")
		elif t< -9700:
			_atlas_card(stamp,"Het Weichselien","Veel water zat in het landijs. De zeespiegel lag zo laag dat je over de bodem van de zuidelijke Noordzee naar Engeland kon lopen.")
		else:
			_atlas_card(stamp,"Het wordt warmer","De zee stijgt. Kijk hoeveel land er nog tussen Nederland en Engeland ligt.")
	elif t==Early.START:
		_atlas_card("9.000 v.Chr.","De Oer-Vecht","Ten zuiden van Urk lag een breed rivierdal. Volg het dal tussen de hogere zandgronden.")
	elif t< -1499:
		_atlas_card(DutchDates.year_label(t),"Water uit het westen","De zee drong de rivierdalen binnen. Vergelijk twee kaarten om te zien waar veen groeide.")
	elif t<800:
		_atlas_card(DutchDates.year_label(t),"Meren in het veen","Golven slaan stukken veen weg. Kijk hoe de meren groter worden en elkaar bereiken.")
	elif t<1500:
		_atlas_card(DutchDates.year_label(t),"Urk en de veeneilanden","De golven sloegen het zachte veen makkelijk weg. De stevige keileembult van Urk hield langer stand.")
	else:
		_atlas_card(DutchDates.year_label(t),"De kust van Urk","De golven slaan tegen de steile westkant. Zoek de hogere grond bij Urk.")

func _atlas_works()->void:
	var index:=mini(floori(regional_position-REGION_START+0.00000001),17)
	if index==0:
		_atlas_card("1850","De Zuiderzee","Urk en Schokland lagen in de Zuiderzee. Wie van het vasteland kwam, reisde meestal per schip.")
		return
	if index==17:
		_atlas_card("ca. 2000","Het IJsselmeer","Urk en Schokland steken nog boven de Noordoostpolder uit. De oude haven van Urk ligt nog aan het water. Schokland ligt midden in de polder.")
		return
	# Retain the documented event date. During a transition show the years
	# it spans, keeping 1975 as the last view before the map of ca. 2000.
	var item:=milestone_choice.get_item_text(index).split(" · ",true,1)
	var stamp:=item[0]
	var heading:="Zuiderzeewerken"
	if item.size()>1:heading=item[1].left(1).to_upper()+item[1].substr(1)
	if regional_position>REGION_START+index+.00000001 and index<16:
		var stages:Array=regional_engineering.manifest.stages
		var first:=floori(stages[index].t)
		var last:=floori(stages[index+1].t)
		stamp=str(first) if first==last else "%d–%d"%[first,last]
		heading="De Zuiderzeewerken"
	var body:="Gemalen pompen water uit de Wieringermeer. Binnen de dijk zakt het water en komt de bodem droog te liggen."
	if index==4:body="De Afsluitdijk scheidt de Zuiderzee van de Waddenzee. Zo ontstaat het IJsselmeer."
	elif index in [5,6,7,8]:body="Binnen de dijken komt de bodem van het IJsselmeer droog te liggen. Urk ligt nu aan de rand van de polder en Schokland midden op het land."
	elif index in [9,10,11]:body="In 1945 liep de Wieringermeer opnieuw onder water. Volg de polder tot de bodem weer droogvalt."
	elif index in [12,13,14,15]:body="Tussen de Noordoostpolder en Oostelijk Flevoland blijft het Ketelmeer liggen. Langs het oude land blijven smalle randmeren over."
	elif index==16:body="Aan de ene kant van de Houtribdijk ligt het IJsselmeer. Aan de andere kant ligt het Markermeer."
	_atlas_card(stamp,heading,body)
