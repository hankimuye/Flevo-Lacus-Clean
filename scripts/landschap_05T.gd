extends "res://scripts/landschap_05S.gd"
func _new_field():return preload("res://scripts/flight_05T.gd").new()

# A two-minute viewing pace. The narrow part of the passage, the change
# of map series and the last small islands each get time on screen.
const PLAY_PEAT:=280014
const PEAT_TIMES:=[
	[0.,-1499.],[16.,-499.],[25.,-399.],[34.,-249.],[47.,100.],
	[68.,800.],[75.,900.],[91.,1100.],[104.,1250.],[111.,1300.],[120.,1400.]]

func _add_prehistory()->void:
	super._add_prehistory()
	book.add_item("Speel de reis van meren naar veeneilanden af",PLAY_PEAT)

func _book_date(i:int)->void:
	if book.get_item_id(i)==PLAY_PEAT:
		_begin_chapter(PEAT_TIMES)
		field.regional.follow_passage=true
	else:
		super._book_date(i)

# The main viewer distinguishes a continuous overview from individual
# bookmarks and chapters. The standalone chapter keeps its own detail.
enum Narration {DETAIL, PLAY, JOURNEY}

func _narration()->Narration:
	return Narration.DETAIL

func _feedback()->void:
	super._feedback()
	if not unified or not canvas.visible or board.visible or field.shown_source!="model":return
	if field.area!="region" or selected_date< -1499. or selected_date>1400.:return
	if _study_weight()>=.5:return
	var mode:=_narration()
	var detail:=mode==Narration.DETAIL
	if detail and selected_date== -1499.:return
	var year_here:=int(selected_date)
	if year_here< -820 or (not detail and year_here< -499):
		_show_story(["BRONSTIJD","De oevers van de meren","Kijk ten westen van Urk. Tussen de twee meren ligt een brede strook veen. Welk meer komt het dichtst bij Urk?"])
	elif year_here>= -749 and year_here< -539:
		_show_story(["IJZERTIJD","Een boot uit één boom","In het Kadoelerveld, ten oosten van Urk, vonden archeologen een deel van een eiken boomstamboot. Waar kon je met zo’n boot komen?"])
	elif year_here< -499:
		_show_story(["VAN BRONSTIJD NAAR IJZERTIJD","Een smalle strook veen","Volg de zuidoever van het noordelijke meer. Waar is de strook veen tussen de twee meren het smalst?"])
	elif year_here< -249:
		_show_story(["IJZERTIJD","De doorgang","Volg de strook veen ten westen van Urk. Rond 400 v.Chr. ontstaat daar geleidelijk een verbinding tussen de twee meren."])
	elif detail and year_here>= -11 and year_here<30:
		_show_story(["ROMEINSE TIJD","Zilver in het Urkerbos","Volgens een vondstmelding uit 1978 vond iemand in het Urkerbos elf Romeinse zilveren munten. Hoe zou dat zilver bij Urk terecht zijn gekomen?"])
	elif detail and year_here>=30 and year_here<180:
		_show_story(["ROMEINSE TIJD","Schepen op het meer","De Romeinse schrijver Tacitus vertelt over schepen op de grote meren. Kijk waar je vanaf het zuidelijke meer naar het noorden kon varen."])
	elif year_here<30:
		_show_story(["HET MERENGEBIED","Water naar het noorden","Door de opening kon ook water uit het zuidelijke meer via het noordelijke meer naar de Waddenzee stromen."])
	elif year_here<420:
		_show_story(["ROMEINSE TIJD","Waar lag Flevo?","De Romeinse schrijver Pomponius Mela noemt een groot meer Flevo. Zoek de verbinding tussen de twee delen van het meer. Waar zie je nog veen?"])
	elif year_here<735:
		_show_story(["VROEGE MIDDELEEUWEN","Een eiland in wording","Op een groot meer kan de wind flinke golven opwekken. Die slaan stukken veen van de oevers los. Kijk waar het water het land omsluit."])
	elif detail and year_here<780:
		_show_story(["VROEGE MIDDELEEUWEN","Over het Almere","Willibald beschrijft hoe Bonifatius op weg naar de Friezen een groot water overstak. Hij noemt dat water Aelmere. Waar zie je het meer op de kaart?"])
	elif year_here<966:
		_show_story(["VROEGE MIDDELEEUWEN","Het Almere","Urk en Schokland lagen mogelijk op één groot veeneiland in het Almere. Volg de strook land tussen beide plekken."])
	elif not detail:
		if mode==Narration.PLAY:
			_show_story(["MIDDELEEUWEN","Van Almere naar Zuiderzee","Een oorkonde uit 966 noemt Urk ‘Urch’. Kijk hoe het water steeds meer veen rond het eiland wegslaat."])
		elif year_here<1100:
			_show_story(["TIENDE EEUW","Urch in de oorkonde","In 966 schenkt keizer Otto I de helft van een eiland aan een klooster. In de oorkonde heet het eiland Urch."])
		elif year_here<1220:
			_show_story(["MIDDELEEUWEN","Het veen zakt","Boeren graven sloten om hun land droger te maken. Het veen zakt. Wat gebeurt er nu bij hoog water?"])
		else:
			_show_story(["MIDDELEEUWEN","Van Almere naar Zuiderzee","De verbinding met de Waddenzee wordt breder. Bij storm slaan golven stukken veen weg. Vergelijk Urk en Schokland."])
	elif year_here<985:
		_show_story(["TIENDE EEUW","Urch in de oorkonde","Keizer Otto I schonk een klooster de helft van een eiland in het Almere. In de oorkonde heet het eiland Urch. Aan welke plaats doet die naam je denken?"])
	elif year_here<1020:
		_show_story(["TIENDE EN ELFDE EEUW","Grasland aan het water","De oorkonde noemt ook bezit aan de overkant van de rivier de Nakala. Er staat dat mensen dieren mochten laten grazen. Waar zou jij je vee laten lopen?"])
	elif year_here<1050:
		_show_story(["MIDDELEEUWEN","Waar breekt het water door?","Ten noorden van Urk liep de Naeghel. Kijk ook naar het zuiden. Wat gebeurt er als het water van twee kanten het veen binnendringt?"])
	elif year_here>=1082 and year_here<=1121:
		_show_story(["ROND 1100","Zilver in Stavoren","Adelhardus beheerde een hof op Urk. Bij Nagele haalde hij de geldbeheerder van de abdij op. In Stavoren moest hij de pacht in zilver betalen."])
	elif year_here>=1133 and year_here<=1149:
		_show_story(["VEENLAND","Sloten in het veen","Boeren groeven lange sloten om water af te voeren. Zo konden ze de grond gebruiken. Als veen uitdroogt, zakt de bodem. Wat gebeurt er dan bij hoog water?"])
	elif year_here>=1175 and year_here<=1190:
		_show_story(["MARCNESSE","Wonen op een terp","De boeren hoogden hun erven op met aarde. Zo bleef het huis bij hoog water langer droog. Welke grond liep dan het eerst onder water?"])
	elif year_here>=1215 and year_here<=1235:
		_show_story(["ROND 1225","Zeven paar schoenen","De kameraar beheerde geld voor de abdij in Keulen. Hij kwam geld en boter halen op Urk. Hij bracht zelf zeven paar schoenen mee. Dat was een geschenk."])
	elif year_here>=1325 and year_here<1350:
		_show_story(["DE HANZE","Onderweg naar Kampen","Kooplieden uit verschillende steden werkten samen in de Hanze. Koggen brachten goederen over de Zuiderzee naar Kampen. Waaraan kon een schipper Urk herkennen?"])
	elif year_here<1170:
		_show_story(["MIDDELEEUWEN","Eilanden tussen de geulen","Zoek Nagele en Marcnesse ten noordoosten van Urk. Kun je vanaf die plaatsen nog over land bij Urk of Schokland komen?"])
	elif year_here<1280:
		_show_story(["MIDDELEEUWEN","Van Almere naar Zuiderzee","De verbinding met de Waddenzee werd ruimer. Bij storm kon het water verder het veenland binnendringen. Welke stukken land worden het kleinst?"])
	elif year_here<1340:
		_show_story(["ZUIDERZEE","Wonen aan de rand","Waar het veen wegsloeg, moesten bewoners een andere plek zoeken. Kijk ook naar de kust bij Kuinre. Wat gebeurt er daar met Fenehuysen?"])
	else:
		_show_story(["ZUIDERZEE","Urk en Schokland","Waar eerst veen lag, ligt nu veel open water. Onder Urk bleef een stevige hoogte van keileem liggen. Vergelijk de vorm van beide eilanden."])
