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
		_show_story(["BRONSTIJD","De oevers van de meren","Ten westen van Urk liggen twee grote meren. Een brede strook veen houdt ze uit elkaar. Langs de oevers brokkelt het veen af."])
	elif year_here>= -749 and year_here< -539:
		_show_story(["IJZERTIJD","Een boot uit één boom","Ten oosten van Urk, in het Kadoelerveld, vonden archeologen een deel van een boot uit één eikenstam. Zo’n smalle boot kon ook door ondiepe geulen varen."])
	elif year_here< -499:
		_show_story(["VAN BRONSTIJD NAAR IJZERTIJD","Een smalle strook veen","De zuidoever van het noordelijke meer schuift op. De strook veen tussen beide meren wordt steeds smaller."])
	elif year_here< -249:
		_show_story(["IJZERTIJD","De doorgang","Rond 400 v.Chr. komt er ten westen van Urk een opening in de strook veen. De twee meren raken met elkaar verbonden."])
	elif detail and year_here>= -11 and year_here<30:
		_show_story(["ROMEINSE TIJD","Zilver in het Urkerbos","In 1978 meldde iemand de vondst van elf Romeinse zilveren munten in het Urkerbos. Hoe ze daar kwamen, is onbekend. Munten konden via handel ver reizen."])
	elif detail and year_here>=30 and year_here<180:
		_show_story(["ROMEINSE TIJD","Schepen op het meer","Tacitus beschrijft hoe een Romeinse vloot over de meren naar zee voer. De route op de kaart is een mogelijkheid. We weten niet of de schepen langs Urk kwamen."])
	elif year_here<30:
		_show_story(["HET MERENGEBIED","Water naar het noorden","Door de opening kon ook water uit het zuidelijke meer via het noordelijke meer naar de Waddenzee stromen."])
	elif year_here<420:
		_show_story(["ROMEINSE TIJD","Van de Rijn via Flevo naar zee","Volgens de Romeinse schrijver Pomponius Mela stroomde een tak van de Rijn door het meer Flevo naar zee. De precieze loop van die rivier is onzeker."])
	elif year_here<735:
		_show_story(["VROEGE MIDDELEEUWEN","Een eiland in wording","Op het grote meer jaagt de wind de golven tegen de oevers. Die slaan stukken veen los. Waar het water het land omsluit, ontstaan eilanden."])
	elif detail and year_here<780:
		_show_story(["VROEGE MIDDELEEUWEN","Over het Almere","Volgens de schrijver Willibald stak Bonifatius op weg naar de Friezen een groot meer over. Willibald noemt dat meer Aelmere."])
	elif year_here<966:
		_show_story(["VROEGE MIDDELEEUWEN","Het Almere","Het Almere was een groot meer. De huidige stad Almere is ernaar genoemd. Urk en Schokland lagen mogelijk samen op één veeneiland in dat meer."])
	elif not detail:
		if mode==Narration.PLAY:
			_show_story(["MIDDELEEUWEN","Van Almere naar Zuiderzee","Een oorkonde uit 966 noemt het eiland ‘Urch’. Rond het eiland slaan golven steeds meer veen weg. Zo groeit het meer Almere uit tot de Zuiderzee."])
		elif year_here<1100:
			_show_story(["TIENDE EEUW","Urch in de oorkonde","In 966 schenkt keizer Otto I de helft van een eiland aan een klooster. In de oorkonde heet het eiland Urch."])
		elif year_here<1220:
			_show_story(["MIDDELEEUWEN","Het veen zakt","Boeren graven sloten om hun land droger te maken. Het veen zakt en bij hoog water lopen hun akkers nu eerder onder."])
		else:
			_show_story(["MIDDELEEUWEN","Van Almere naar Zuiderzee","De verbinding met de Waddenzee wordt breder. Bij storm slaan golven stukken veen weg. De stevige keileembult van Urk houdt langer stand."])
	elif year_here<985:
		_show_story(["TIENDE EEUW","Urch in de oorkonde","In 966 schenkt keizer Otto I een klooster de helft van een eiland in het Almere. In de oorkonde staat de oude naam van Urk, ‘Urch’."])
	elif year_here<1020:
		_show_story(["TIENDE EN ELFDE EEUW","Grasland aan het water","De oorkonde noemt ook land aan de overkant van de rivier de Nakala. Er staat dat mensen er hun vee mochten laten grazen."])
	elif year_here<1050:
		_show_story(["MIDDELEEUWEN","Water van twee kanten","Ten noorden van Urk liep de Naeghel. Ook vanuit het zuiden drong water het veen binnen. Tussen de geulen bleven steeds kleinere stukken land over."])
	elif year_here>=1082 and year_here<=1121:
		_show_story(["ROND 1100","Zilver in Stavoren","Adelhardus beheerde een hof op Urk. Bij Nagele haalde hij de geldbeheerder van de abdij op. In Stavoren moest hij de pacht in zilver betalen."])
	elif year_here>=1133 and year_here<=1149:
		_show_story(["VEENLAND","Sloten in het veen","Boeren groeven sloten om water af te voeren. Het veen droogde uit en zakte in. Door de lagere bodem nam het gevaar voor overstromingen toe."])
	elif year_here>=1175 and year_here<=1190:
		_show_story(["MARCNESSE","Wonen op een terp","Boeren hoogden hun erven op met aarde. Zo ontstonden terpen. Bij hoog water liepen de lage weiden onder terwijl de huizen nog droog stonden."])
	elif year_here>=1215 and year_here<=1235:
		_show_story(["ROND 1225","Zeven paar schoenen","De geldbeheerder van een abdij in Keulen komt op Urk geld en boter ophalen. Hij brengt ook een geschenk mee voor de Urkers, zeven paar schoenen."])
	elif year_here>=1325 and year_here<1350:
		_show_story(["DE HANZE","Onderweg naar Kampen","Kooplieden uit verschillende steden werkten samen in de Hanze. Hun brede zeilschepen, de koggen, voeren over de Zuiderzee naar Kampen. De Bult van Urk stak boven het water uit."])
	elif year_here<1170:
		_show_story(["MIDDELEEUWEN","Eilanden tussen de geulen","Bij Nagele en Marcnesse dringt het water steeds verder het veen binnen. Waar geulen het land doorsnijden, hebben bewoners een boot nodig om over te steken."])
	elif year_here<1280:
		_show_story(["MIDDELEEUWEN","Van Almere naar Zuiderzee","Door de bredere verbinding met de Waddenzee drong bij storm meer water naar binnen. Vooral de oevers van veen brokkelden snel af. De Zuiderzee groeide."])
	elif year_here<1340:
		_show_story(["ZUIDERZEE","Wonen aan de rand","Bij Kuinre zijn verder landinwaarts sporen van bewoning gevonden. Mogelijk trokken bewoners van Fenehuysen daarheen toen de zee hun land aantastte."])
	else:
		_show_story(["ZUIDERZEE","Urk en Schokland","Waar eerst veen lag, ligt nu veel open water. Onder Urk bleef een stevige hoogte van keileem liggen. Vergelijk de vorm van beide eilanden."])
