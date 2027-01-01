extends RefCounted
## Elapsed time orders the scenes. Most dates join, but a parallel story
## may return to a few years earlier. The landscape always uses the date
## of the scene on screen. The two sliders always use elapsed time.
## Dates before the common era use the atlas' astronomical year numbers.
# Opening chapter seek markers measured at 1x. Normal playback and
# replay still use the live ice model and its exact fractional clock.
# During the Saalien the demonstration has phases, not dated snapshots.
const INTRO:=446.
const ICE_PHASES:=[[29.5,0.],[54.5,.32],[75.25,.45],[88.,.54],[106.,.70],
	[123.5,.80],[138.25,.84],[159.5,.895],[177.,.927],[195.5,.962],[214.,1.]]
const ICE_DATES:=[[0.,-199999.],[16.25,-194044.],[29.5,-188050.],[214.,-130050.],
	[229.75,-126041.],[246.75,-113050.],[268.25,-77748.],[284.75,-52943.],
	[292.5,-48050.],[298.5,-44990.],[302.5,-42690.],[305.,-42000.],
	[311.,-41050.],[327.,-40900.],[329.5,-40360.],[340.5,-35050.],
	[350.5,-32050.],[359.75,-28050.],[367.5,-24050.],[379.,-23050.],
	[397.,-18968.],[413.,-16040.],[430.75,-11882.],[INTRO,-9050.]]

class Shot:
	var terugblik:=false
	var start:float
	var finish:float
	var lens:String
	var copy:Array
	var action:Vector2
	var seconds:float
	var at:float

const KEULEN:=["966","Urch in de oorkonde","Keizer Otto de Grote schenkt de helft van Urk aan het Sint-Pantaleonklooster in Keulen. De oorkonde noemt het eiland Urch en vermeldt ook weiden en visrechten."]
const ELTEN:=["968","Wichman en het klooster in Elten","Graaf Wichman geeft grond aan het vrouwenklooster dat hij in Elten sticht. Zijn deel van Urk heeft hij in leen van Otto. Daarom draagt de keizer dat deel over."]

var camera:=preload("res://scripts/camerareis_07C.gd").new()
var shots:Array[Shot]=[]
var duration:=0.
var toekomst_start:=0.
var keulen_start:=0.
var keulen_terug:=0.
var keulen_eind:=0.
# The storm and the commemoration have their own place in the chronology.
const STORM:=1883.+64./365. # 6 March, end of the storm night
const ONTHULLING:=1968.+131./366. # 11 May, a leap year
var ramp_start:=0.
var ramp_eind:=0.
var monument_start:=0.
var monument_eind:=0.
var vlet_start:=0.
var vlet_eind:=0.
var dienen_start:=0.
var dienen_eind:=0.
const BAGGER_DUUR:=17.
var _year:=-9050.
var _board

func _verder(year:float)->void:
	assert(year>_year)
	_year=year

# Start a related sequence in the same period without animating backwards.
# This is the only way to step back. Each such cut gets a visible date cue.
func _intussen(year:float)->void:
	assert(year<_year and _year-year<=6.)
	_year=year

func add(until:float,lens:String,copy:Array,action:=Vector2.ZERO,minimum:=14.)->void:
	assert(until>=_year and copy.size()==3 and not copy[2].is_empty())
	var shot:=Shot.new()
	shot.start=_year
	shot.finish=until
	shot.lens=lens
	shot.terugblik=not shots.is_empty() and _year<shots[-1].finish
	shot.copy=copy
	shot.action=action
	shot.seconds=maxf(minimum,preload("res://scripts/landschap_05X.gd").reading_seconds(copy[2])+1.)
	shot.at=duration
	shots.append(shot)
	duration+=shot.seconds
	_year=until

# Reuse one complete caption from the relevant short chapter. Its
# original cut points cannot interrupt the caption mid-sentence.
func local(until:float,lens:String,sample:float)->void:
	var copy:Array
	if lens=="ring":copy=_board.polder.story(sample)
	elif lens=="kade":copy=_board.groei._harbour_story(sample)
	else:copy=_board.get(lens).story(sample)
	add(until,lens,copy)

func build(b)->void:
	_board=b
	_vroeg()
	_eiland()
	_oorlog()
	_polder()
	_toekomst()
	camera.build(shots,b)
	_board=null

# One uninterrupted map per direction in the main tour. The local visit
# uses the same captions and motion in the short and detailed versions.
func _keulen()->void:
	keulen_start=duration
	add(1225.,"keulen_heen",["RECONSTRUCTIE","Vertrek uit Keulen","De kameraar beheert de inkomsten van de abdij in Keulen. Hoe hij naar Urk reist, weten we niet. De heenreis via Deventer is een reconstructie."],Vector2.ZERO,17.)
	_bezoek_keulen()
	keulen_terug=duration
	add(1225.,"keulen_terug",["KLOOSTERREGISTER","Terug naar Keulen","Volgens het register moet een wagen de reizigers in Deventer of Zutphen ophalen. De afspraken lopen tot Neuss. Het laatste stuk naar Keulen is een reconstructie."],Vector2.ZERO,17.)
	keulen_eind=duration

func _bezoek_keulen()->void:
	add(1225.,"vaart",["RECONSTRUCTIE","Bezoek uit Keulen","In het register heet Urk Hurch. De bewoners moeten zorgen dat er voor de kameraar en zijn gezelschap voor vier dagen eten is."],Vector2(31,45))
	add(1225.,"vaart",["RECONSTRUCTIE","Aan land bij de hof","De bezoeker komt in een kleine boot aan. Via een loopplank gaat hij aan land. De hof is de boerderij waar de inkomsten uit het grondbezit bijeenkomen."],Vector2(45,62),17.)
	add(1225.,"vaart",["PACHT","Zeven paar schoenen","Op 12 juni ontvangt de kameraar tweeënhalf pond in Deventer geld. Ook krijgt hij boter. Zelf brengt hij volgens oud gebruik zeven paar schoenen mee als geschenk."],Vector2(62,80),18.)

# The separate itinerary has its own clock and one explanation per stop.
# The register prescribes the return journey. Only the reconstruction reverses it.
func bouw_keulen()->void:
	_year=1225.
	keulen_start=duration
	var heen:=[
		["Vertrek uit Keulen","De kameraar beheert de inkomsten van de abdij van Sint-Pantaleon. Hij reist naar Urk. De heenreis is een reconstructie. We volgen de terugweg in omgekeerde volgorde."],
		["Langs de Rijn naar Neuss","We volgen de Rijn naar het noorden. Neuss is de eerste halte op onze kaart en de laatste plaats die de monniken voor de terugweg noemen."],
		["Een hof in Binsheim","Het klooster bezit ook grond in Binsheim. Vanuit een grote boerderij, de hof, beheert iemand de grond van de abdij in de omgeving."],
		["Lüttingen bij Xanten","Ook in Lüttingen heeft het klooster een hof. De beheerders van zulke boerderijen moeten onderweg voor de reizigers zorgen."],
		["Bij Kleef","In de buurt van Kleef ligt Warbeyen. Hier buigt onze route af van de Rijn naar de Achterhoek. Waar het gezelschap de rivier overstak, weten we niet."],
		["Hengelo in de Achterhoek","In het Gelderse Hengelo ligt een hof van de abdij. Op de terugreis zal de beheerder van deze hof met een wagen naar de IJssel komen."],
		["Aan boord op de IJssel","We laten het gezelschap hier aan boord gaan. Het register noemt voor de terugweg twee mogelijke plaatsen aan de IJssel. De reizigers konden naar Deventer of naar Zutphen."],
		["Over de Zuiderzee naar Urk","De IJssel stroomt uit in de Zuiderzee. Aan de overkant ligt Urk. Het register noemt 8 juni, de feestdag van de heilige Medardus, voor het bezoek."]
	]
	for i in heen.size():
		add(1225.,"keulen_heen",["RECONSTRUCTIE",heen[i][0],heen[i][1]],Vector2(i,i),16.)
	_bezoek_keulen()
	keulen_terug=duration
	var terug:=[
		["Terug naar Keulen","Het kloosterregister beschrijft wie de reizigers op de terugweg moet helpen. Het gezelschap verlaat Urk. Hoe het precies naar de IJssel voer, weten we niet."],
		["Deventer óf Zutphen","Vanuit een van deze twee steden moet de kameraar de beheerder van de hof in Hengelo laten komen. Die moet de reizigers met zijn wagen ophalen."],
		["Een avond en een ochtend","De beheerder moet het gezelschap ’s avonds en de volgende ochtend te eten geven. Mogelijk overnachten de reizigers bij hem op de hof in Hengelo."],
		["De wagen naar Warbeyen","De beheerder uit Hengelo moet de reizigers helemaal naar Warbeyen brengen. In het register staat de oude naam van die plaats, Werbede."],
		["Verder naar Lüttingen","Vanuit Warbeyen gaat het gezelschap door naar Lüttingen. Hier neemt de volgende beheerder het vervoer over. Zo verdelen de hoven het werk."],
		["Een nacht in Binsheim","In Binsheim kunnen de reizigers overnachten. Voor het volgende deel van de reis moet de beheerder van deze hof paarden leveren."],
		["Met paarden naar Neuss","De afspraak over de paarden geldt tot Neuss. Hier eindigt de beschrijving van de terugweg in het kloosterregister."],
		["Weer bij de abdij","Het laatste stuk van Neuss naar Keulen is een reconstructie. Zo komt de pacht van de boeren op Urk uiteindelijk bij de abdij van Sint-Pantaleon terecht."]
	]
	for i in terug.size():
		var bron:="RECONSTRUCTIE" if i==7 else ("MOGELIJKE HALTE" if i==2 else "KLOOSTERREGISTER")
		add(1225.,"keulen_terug",[bron,terug[i][0],terug[i][1]],Vector2(i,i),16.)
	keulen_eind=duration

func _vroeg()->void:
	add(-8999.,"dal",["HOLOCEEN","Dichter bij Urk","De paarse stip wijst de plek van Urk aan. Ten zuiden ervan stroomt de voorloper van de Vecht door een breed dal."])
	add(-7499.,"dal",["DOGGERLAND","Jagen langs de rivieren","Ook na de ijstijd wonen er mensen op Doggerland. Ze jagen, vissen en verzamelen planten. Door de stijgende zee worden hun jachtgebieden steeds kleiner."])
	add(-7125.,"jagers",["MIDDENSTEENTIJD","Kamp op de hoge grond","In het bos en langs het water vinden mensen voedsel. Op een droge hoogte kunnen ze overnachten. Je ziet een voorbeeld van zo’n kamp."])
	add(-6880.,"jagers",["MIDDENSTEENTIJD","Jagers en verzamelaars","Een groep kan een tijd op dezelfde plek blijven. Als de trek van de vis of het seizoen verandert, trekken de mensen verder."])
	add(-6089.,"duin",["VEENGROEI","Planten onder water","De zeespiegel stijgt en in het binnenland komt ook het grondwater hoger. In de natte grond vergaan dode planten langzaam. Zo ontstaat veen."])
	add(-5639.,"duin",["ROND URK","Een kamp op een rivierduin","Op een zandduin bij het latere Urk zijn resten van een kamp gevonden. Vanaf zo’n droge plek konden mensen gemakkelijk bij de vis in de rivier."])
	add(-4550.,"dal",["DAL VAN DE VECHT","Eb en vloed","Via de geulen dringt zeewater ver het dal binnen. Bij eb vallen de zandplaten droog. Op de hogere randen van het wad groeien planten."])
	add(-4260.,"bevers",["SCHOKLAND","Bevers aan de oever","In het water zijn bevers veilig voor veel roofdieren. Ze knagen takken af voor hun voedsel en gebruiken hout en modder om een burcht te bouwen."])
	add(-4199.,"akker",["SWIFTERBANT","Graan op de oeverwal","Als de kreek overstroomt, blijft langs de oever zand en klei liggen. Op die hogere strook bewerken mensen de grond en verbouwen ze gerst."])
	add(-3999.,"akker",["SWIFTERBANT","Boeren die ook vissen","De bewoners houden runderen en telen graan. In de kreken vangen ze vis. Ook jagen ze en verzamelen ze nog steeds wilde planten."])
	add(-3649.,"akker",["NIEUWE STEENTIJD","Een droge plek bij de rivier","In de natte laagte steken zandruggen boven het water uit. Op zo’n rug bij Schokland konden mensen een huis bouwen."])
	add(-3399.,"rug",["SCHOKLAND","Een huis in het zand","Van de houten palen zijn donkere plekken in de grond over. De rijen paalgaten laten zien waar de wanden van het huis stonden."])
	add(-2749.,"rug",["NIEUWE STEENTIJD","Hunebedden in Drenthe","Boeren van de trechterbekercultuur bouwden in Drenthe grafkamers van zwerfkeien. In diezelfde tijd vingen mensen bij het huidige Emmeloord vis met fuiken."])
	add(-2499.,"rug",["VEEN EN MEREN","Het wad groeit dicht","Zand en klei vullen geulen op. Waar het water minder vaak komt, groeien planten. Tussen de meren ontstaat nieuw veen."])
	add(-2199.,"beker",["SCHOKLAND","De klokbekercultuur","De versierde bekers uit deze tijd lijken op omgekeerde klokken. Bij Schokland vonden archeologen ook ploegsporen. Een houten ploeg trok krassen door de akker."])
	add(-1999.,"rug",["SCHOKLAND","Te nat om te ploegen","Het grondwater stijgt. Een laag zand bedekt de akker. Verder naar het westen graven mensen oude greppels weer open."])
	add(-1699.,"rug",["BRONSTIJD","Terug met het vee","Als de oever droogvalt, brengen mensen er hun vee. In de natte bodem bij Schokland zijn zelfs de afdrukken van hoeven bewaard gebleven."])
	add(-1249.,"rug",["BRONSTIJD","Meren groeien","Golven slaan stukken veen van de oevers. De meren worden groter. Tussen de meren blijft voorlopig een strook veen liggen."])
	add(-639.,"flevo",["IJZERTIJD","Water als weg","Door het drassige veen is lopen moeilijk. Over een meer of door een geul kunnen mensen met een boot ook zware spullen vervoeren."])
	add(-564.,"flevo",["KADOELERVELD","Een boot uit één stam","Door een boomstam uit te hollen maken mensen een smalle boot. Zo’n boot is teruggevonden bij het Kadoelerveld. De vaartocht is een voorbeeld."])
	add(-399.,"flevo",["IJZERTIJD","Twee meren bij Urk","Ten westen van Urk ligt een noordelijk en een zuidelijk meer. Een smalle strook veen scheidt de twee."])
	add(-209.,"flevo",["IJZERTIJD","Een doorgang in het veen","Het water breekt door de strook veen. De twee meren raken met elkaar verbonden. Wanneer de doorgang precies ontstond, weten we niet."])
	add(1.,"flevo",["FLEVO","Van zuid naar noord","Via de opening kan water uit het zuidelijke meer door het noordelijke meer naar de Waddenzee stromen. Stormen maken de doorgang breder."])
	add(15.,"flevo",["FLEVO","Zilver uit de Romeinse tijd","In 1978 meldde iemand de vondst van elf Romeinse munten in het Urkerbos. Door handel kon geld ver reizen. Wie het meenam, weten we niet."])
	add(44.,"flevo",["ROMEINSE TIJD","Schepen op de meren","Volgens Tacitus voer de vloot van Germanicus in het jaar 16 over de meren naar zee. Of de schepen langs het latere Urk kwamen, weten we niet."])
	add(145.,"mela",["ROND 44 NA CHR.","De verbinding die Mela beschrijft","Volgens de Romeinse schrijver Mela stroomt een tak van de Rijn via het meer Flevo naar zee. Het schip volgt een mogelijke route."])
	add(350.,"flevo",["ROMEINSE TIJD","Het meer Flevo","De oevers veranderen voortdurend. De beschrijving van Mela helpt ons het gebied te begrijpen, maar is geen nauwkeurige kaart."])
	add(754.,"almere",["VROEGE MIDDELEEUWEN","Van Flevo naar het Almere","In de middeleeuwen heet het water hier het Almere. Dit is de naam van een meer. De huidige stad Almere is pas veel later op drooggelegde grond gebouwd."])
	add(850.,"almere",["HET ALMERE","Langs de veenoever","Tussen de hoge gronden van Urk en Schokland ligt nog veen. Water stroomt door de geulen naar het meer. Wind en golven tasten de oevers aan."])
	add(900.,"vikingen",["ALMERE · RECONSTRUCTIE","Vikingen in de streek","Op Wieringen is een Vikingschat gevonden. Misschien voeren Vikingen ook langs Urk. Sommigen vermoeden dat er Vikingen op Urk bleven wonen. Bewijs daarvoor ontbreekt."],Vector2(0,1),14.6)
	add(966.,"almere",["URK","Een erf aan het water","Op de hogere grond bij Urk is ruimte voor een boerderij. Vanaf het erf kunnen bewoners zowel het weiland als het water bereiken. De gebouwen zijn een reconstructie."])
	add(968.,"otto",KEULEN,Vector2.ZERO,20.)
	add(970.,"almere",ELTEN,Vector2.ZERO,20.)
	add(1000.,"almere",["ELTEN","Onvrije mensen","De akte van Elten rekent ook mensen tot de bezittingen van het klooster. Zij waren onvrij. Of er Urkers bij waren, staat er niet bij."])
	# Read both regional maps before following the rent collector. Then
	# hold the same farm camera from the first drainage ditch to the rent.
	add(1080.,"gooi",["ROND 1000","Naerdinkland en Urk","Aan de zuidkant van het Almere ligt Naerdinkland, het huidige Gooi. Het klooster in Elten heeft daar rechten, net als op een deel van Urk."],Vector2.ZERO,24.)
	add(1100.,"gouwen",["FRIESLAND","De drie Friese gouwen","Een gouw is een streek met een eigen bestuur. De Middelzee scheidt Westergo van Oostergo. Verder naar het zuiden ligt Sudergo, met de haven van Stavoren."],Vector2.ZERO,26.)
	add(1102.,"vaart",["ROND 1100","Zilver in Stavoren","Adelhardus beheert een hof op Urk. Bij Nagele haalt hij de geldbeheerder van de abdij op. In Stavoren moet hij de pacht in zilver betalen."],Vector2(0,10))
	add(1112.,"erven",["VEENDORPEN","Het veen zakt","Boeren graven sloten om hun grond droger te maken. Het veen klinkt in en zakt. Daardoor komt het land steeds lager te liggen ten opzichte van het water."])
	add(1150.,"erven",["NAGELE","Akkers in lange stroken","De sloten verdelen de grond in smalle akkers. In de polder vonden onderzoekers sporen van een verdwenen dorp. Mogelijk lag hier het middeleeuwse Nagele."])
	add(1180.,"erven",["MARCNESSE","Wonen op een huisterp","Een boer hoogt de plek onder zijn huis op. Zo blijft het erf bij hoogwater langer droog. Rondom de terp zakt het veen verder."])
	add(1200.,"erven",["ZUIDERZEE","De zee wint terrein","Bij storm verdwijnt land aan de rand van het erf. Waar eerst akkers lagen, staat nu water. Sommige boeren moeten hun boerderij verplaatsen."])
	add(1225.,"erven",["ROND 1225","De pacht op Urk","Boeren betalen pacht voor het gebruik van kloostergrond. Het klooster in Keulen legt vast wat de bezoekers op Urk krijgen en wie hen op de terugweg helpt."])
	_keulen()
	add(1280.,"kust",["KUINRE","Een dorp dat opschuift","Een latere kaart toont de naam Fenehuysen op twee plaatsen bij Kuinre. Mogelijk verhuisden bewoners naar het noordwesten toen het water hun oude woonplaats bedreigde."])
	add(1300.,"holland",["1280","De graaf van Holland","De abdis van Elten verpacht haar rechten in Naerdinkland aan Floris V. De graaf van Holland krijgt er zeggenschap en betaalt het klooster daar jaarlijks voor."],Vector2.ZERO,24.)
	add(1315.,"westergo",["FRIESLAND","Van Sudergo naar Westergo","Bij overstromingen in de twaalfde eeuw verloor Sudergo veel land. Het ging grotendeels op in Westergo. De havenstad Stavoren bleef apart staan."],Vector2.ZERO,24.)
	add(1320.,"sticht",["DE GEWESTEN","De bisschop van Utrecht","De bisschop bestuurt het Nedersticht rond Utrecht en het Oversticht aan de andere kant van de IJssel. Daartussen ligt de Veluwe, die bij Gelre hoort."],Vector2.ZERO,26.)
	add(1328.,"kust",["KUINDERBOS","Een sloot boven het land","In oude sloten bleef klei achter. Na de drooglegging van de polder zakte het veen ernaast verder weg. De vroegere sloten liggen daardoor nu hoger."])
	add(1331.,"kust",["ZUIDERZEE","Kapers bij Kuinre","Sommige heren van Kuinre vallen handelsschepen aan. In 1328 mag Jan van Kuinre van de graaf van Holland goederen van zijn Friese tegenstanders buitmaken."],Vector2.ZERO,17.)
	add(1336.,"kust",["1331","De heren van Kuinre","De graaf van Holland geeft Jan van Kuinre het recht om op Urk over zware misdrijven te oordelen. Ook de familie Van Voorst heeft er gezag."])
	add(1339.,"vaart",["ZUIDERZEE","Een vaarweg naar Kampen","Kampen aan de IJssel groeit uit tot een belangrijke handelsstad. Ook enkele welgestelde Urkers verhuizen erheen. Misschien speelt het verlies van landbouwgrond daarbij een rol."],Vector2(116,119))
	add(1340.,"vaart",["1339","Van Urc in Kampen","In 1339 sterft de rijke Mathias van Urc in Kampen. Zijn naam verwijst naar het eiland. In Kamper archieven staat ook de spelling Van Urck."],Vector2(119,120))
	add(1340.,"vaart",["HANZE","Een kogge bij Urk","Een kogge is een breed vrachtschip met een groot vierkant zeil. Zo’n schip kon op weg naar Kampen langs Urk varen."],Vector2(120,136),16.)
	add(1364.,"kust",["KUINRE","Een burcht bij de dijk","Bij Kuinre konden de heren van Kuinre vanaf hun burcht het verkeer over het water in de gaten houden. De dijk beschermde het achterland."])
	add(1380.,"kust",["1364","De familie Van Voorst","Roderik van Voorst volgt zijn vader op. De graaf van Holland geeft hem rechten op Urk en op Emmeloord, in het noorden van Schokland."])
	add(1381.,"west",["URK","De Oude Straat","Langs de flank van de keileembult ligt een rij boerderijen. De weg erlangs loopt naar de hoge westkant van het eiland."])
	add(1385.,"west",["1381","Dirk van Zwieten","Albrecht van Beieren geeft Dirk van Zwieten het gezag over Urk en Emmeloord. Op Urk laat Albrecht een versterkt huis bouwen om de zeeroof te bestrijden."],Vector2.ZERO,19.)
	add(1386.,"west",["ROND 1385","De Sterkte","In het Huze tot Orck houdt een kasteelheer met zijn soldaten de wacht. Hier zie je hoe de Sterkte er aan de Oude Straat kan hebben uitgezien."],Vector2.ZERO,19.)
	add(1388.,"west",["WIJK 6-6","Een zware pijlpunt","Bij Wijk 6-6 zijn een spanhaak en pijlpunten gevonden. Eén pijlpunt is zo zwaar dat de onderzoekers denken aan een kruisboog op een vast onderstel."],Vector2.ZERO,19.)
	add(1400.,"kust",["KUINRE","Een tweede burcht","De oude burcht bij Kuinre verdwijnt. Verder landinwaarts komt een nieuwe versterking. Ook hier dwingt het water de bewoners om te verhuizen."])
	add(1412.,"kust",["SCHOKLAND","Vier buurten op terpen","Gezinnen gaan dichter bij elkaar wonen op vier grote terpen. Bij Ens staat op de hoge grond ook een kapel."])
	add(1415.,"west",["1412","Herman van Kuinre","Dirk verkoopt de Sterkte aan Herman van Kuinre. Ook Johanna van Voorst draagt haar rechten over. Nu heeft één heer het gezag over beide delen van Urk."])
	add(1420.,"west",["1415","Een eed met vijf helpers","Herman legt de rechten van de inwoners vast. Wie zijn onschuld wil bewijzen, kan op zijn knieën een eed afleggen. Vijf anderen moeten zijn eed bevestigen."])
	add(1439.,"west",["URK","De hoge westkant","Aan de westkant slaan golven de grond weg. Daar ontstaat een steile rand van keileem. Aan de andere kant loopt het land langzaam af."])
	add(1461.,"west",["ROND 1439","Alijt van Kuinre","Alijt volgt haar vader Herman op. De zee slaat steeds meer land weg. Alijt krijgt minder inkomsten en heeft moeite om het klooster in Elten te betalen."])
	add(1476.,"west",["1461","De klok van de oude kerk","In 1461 krijgt de oude kerk een luidklok. Als die eeuwen later scheurt, wordt ze in 1936 opnieuw gegoten. De klok hangt nu in het Kerkje aan de Zee."])
	add(1479.,"west",["1476","Evert Zoudenbalch","Evert Zoudenbalch uit Utrecht wordt heer van Urk en Emmeloord. Veel Urkers zien Gerrit Entszoon nog als hun heer. Ze weigeren Evert pacht te betalen."])
	add(1500.,"west",["1479","De familie Zoudenbalch","Gerrit Entszoon geeft zijn aanspraken op. Ruim een eeuw lang blijft het gezag over Urk en Emmeloord in handen van de Utrechtse familie Zoudenbalch."])
	add(1540.,"west",["VEE OP URK","Melk en kalveren","Een koe geeft melk nadat ze een kalf heeft gekregen. Op het eiland is weinig grasland. Boeren houden maar een deel van de kalveren om later oude koeien te vervangen."])
	add(1559.,"west",["DE OUDE STRAAT","Botten vertellen een verhaal","Boeren konden kalveren verkopen of jong slachten. Botten en tanden verraden de leeftijd. Veel kalfsbotten kunnen wijzen op melkveehouderij."])
	add(1567.,"west",["1559","Arent toe Boecop op Urk","De Kamper kroniekschrijver Arent toe Boecop is getrouwd met Lubbe van Urck. Op het kerkhof van Urk ziet hij vijf stenen grafkisten, verbonden met een ijzeren ketting."],Vector2.ZERO,18.)
	add(1568.,"west",["1567","Gerrit Zoudenbalch","Gerrit volgt zijn broer op als heer van Urk. Hij woont in Utrecht. Samen met zijn vrouw Barbara zet hij zich in voor de katholieke kerk op Urk."])
	add(1570.,"west",["DE OUDE KERK","Een weg verdwijnt","De oude kerk stond mogelijk in het verlengde van de Oude Straat. De zee slaat aarde weg langs het pad. Uiteindelijk stroomt water over de lage strook."])
	add(1585.,"west",["ROND 1570","Roeien naar de kerk","De kerk kan bij de stormvloed van 1570 op een eilandje zijn komen te staan. In deze reconstructie moeten kerkgangers het laatste stuk roeien."])
	add(1598.,"west",["URK","Fuiken op het oude land","Waar koeien graasden, staan nu fuiken. De hoepels houden de ingang open. De vis zwemt steeds verder de fuik in en kan moeilijk terug."])
	add(1599.,"west",["1598","Een baken verdwijnt","In 1598 vraagt Urk hulp bij de herbouw van de omgevallen kerktoren. Schippers gebruikten de toren om vanaf het water hun koers te bepalen."])
	add(1600.,"west",["1599","Vrouwe Barbara van Essesteyn","Na Gerrits dood erft zijn zus Walraven Zoudenbalch de rechten op Urk. In de praktijk bestuurt zijn weduwe, vrouwe Barbara van Essesteyn, het eiland."],Vector2.ZERO,19.)
	add(1616.,"west",["ROND 1600","Een kerk op de bult","Barbara wil dat de Urkers de katholieke mis kunnen blijven vieren. Op de bult verrijst een nieuwe kerk. Mogelijk betaalt Barbara mee aan de bouw."])
	add(1617.68,"west",["1616","Johan van de Werve","Door schulden moet de familie Zoudenbalch haar rechten verkopen. Johan van de Werve wordt de nieuwe heer van Urk en Emmeloord."],Vector2.ZERO,18.)

func _eiland()->void:
	add(1617.99,"pilot",["VUURBAAK","Een vuur voor de schippers","Op 1 september 1617 brandt op Urk het eerste kolenvuur. De vuurstoker houdt het ’s nachts aan. Schippers betalen mee via het vuurgeld."])
	add(1629.,"pilot",["URK","Een kleine gemeente","In 1628 krijgt Urk zijn eerste gereformeerde predikant, Petrus Salebien. De meeste inwoners blijven voorlopig katholiek."])
	add(1644.,"west",["OUDE KERKEILAND","Stenen in het water","Ook het laatste stukje van het oude kerkeiland verdwijnt onder water. Op de plek waar de kerk kan hebben gestaan, zie je nog een ondiepte."])
	add(1660.,"pilot",["HET LANDRECHT","De regels van Johan","Johan van de Werve legt de rechten en plichten van de inwoners vast in 32 artikelen. Zelfs de eed met vijf helpers uit Hermans tijd staat er nog in."])
	add(1661.,"pilot",["1660","Amsterdam wordt heer","Amsterdam koopt de rechten op Urk en Emmeloord van Johan van de Werve. De stad wil het eiland behouden als baken voor haar schepen."])
	add(1661.56,"amstel",["1661","Bezoek uit Amsterdam","Op 21 augustus varen Urker bestuurders hun Amsterdamse gasten tegemoet. Het grote schip blijft voor de kust liggen. Met een kleine boot komen de gasten aan land."],Vector2.ZERO,18.)
	add(1661.76,"amstel",["URK","Samen naar de preek","De bezoekers wonen een preek bij. Ook katholieke Urkers komen er luisteren. De Amsterdammers willen meer gereformeerden in het bestuur van het eiland."])
	add(1661.92,"amstel",["1661","Op de rand van de klif","De bezoekers meten nog maar dertig voet tussen de vuurbaak en de zee. Als nog meer grond wegspoelt, dreigt de vuurbaak in zee te vallen."])
	add(1662.,"pilot",["SCHEEPVAART","De Commissie van de Pilotage","Amsterdam, Hoorn, Enkhuizen en Medemblik houden samen toezicht op loodsen, tonnen en bakens. De schippers moeten het vuur ook bij slecht weer kunnen zien."])
	add(1662.99,"pilot",["1662","Sinaasappelen en witte port","Het schip de Samuel loopt vast. Dominee Landswerven bemiddelt tussen de Urker vissers en een Amsterdamse koopman over de geborgen lading."])
	add(1677.,"amstel",["URK","De kaart van 1668","Op een oude kaart is te zien hoe de huizen dicht bij elkaar op de bult staan. Het lage land aan de oostkant biedt ruimte voor vee."])
	add(1680.,"pilot",["URK","Geloof op het eiland","De Amsterdamse burgemeester Valckenier probeert katholieke gebruiken terug te dringen. In 1677 stuurt de bisschop nog een priester naar Urk."])
	add(1680.29,"pilot",["ZUIDERZEE","Het Val van Urk","Tussen het Enkhuizerzand en de stenige Vormt ligt een diepere geul. Geladen schepen moeten deze bocht volgen om niet vast te lopen."])
	add(1680.61,"pilot",["ZUIDERZEE","Een VOC-schip naar Texel","Een loods helpt de schipper de vaargeul te volgen. Een schip uit Amsterdam kan met weinig lading over de Zuiderzee varen en bij Texel verder worden beladen."])
	add(1681.,"pilot",["SCHEEPVAART","Tussen de tonnen","Schippers houden de tonnen en het vuur op Urk in het oog. Met een stuk lood aan een lijn meten ze hoeveel water er onder hun schip staat."])
	add(1710.,"pilot",["URK","Dezelfde kerk, andere tijden","Rond 1700 zijn steeds meer Urkers gereformeerd. Zowel de invloed van Amsterdam als het werk van predikanten op het eiland speelt daarbij een rol."])
	add(1711.,"amstel",["1710","Witsen bekijkt de schade","Na een zware storm komt de Amsterdamse burgemeester Nicolaas Witsen zelf kijken. De zuidwestkant van het eiland heeft dringend een betere zeewering nodig."])
	add(1711.5,"amstel",["1711","Een loterij voor de zeewering","Amsterdam organiseert een loterij. Met de opbrengst betaalt het stadsbestuur mee aan de bescherming van Urk en van Emmeloord op Schokland."])
	add(1712.,"amstel",["1711","Het boek van Van Diepen","Dominee Wernerus van Diepen begint aan de ene kant van zijn boek met huwelijken en aan de andere met dopen. Zo kun je nu je Urker voorouders terugvinden."],Vector2.ZERO,18.)
	_verder(1720.)
	add(1751.,"amstel",["URK","Palen tegen de golven","Een scherm van ingeheide palen breekt de kracht van de golven. Zo proberen de bouwers het dorp en de vuurbaak tegen verdere afslag te beschermen."])
	add(1780.,"amstel",["VÓÓR DE HAVEN","Voor anker op de Reede","Aan de oostkant van Urk liggen de visschuiten voor anker op de Reede. Het eiland geeft beschutting tegen westenwind. Bij storm en ijsgang kunnen de touwen breken."])
	add(1781.,"amstel",["1780","Het Topshoofd","Een dam van palen en zeegras geeft de schuiten meer beschutting. Vissers roeien vanaf de dam naar hun schip."])
	add(1786.15,"amstel",["URK","Een baken op het land","De oude kerk moet plaatsmaken voor een nieuwe. Omdat schippers de kerktoren gebruiken om hun koers te bepalen, komt er tijdelijk een houten baken bij de vuurbaak."])
	add(1786.99,"amstel",["1786","De bouw van het Kerkje aan de Zee","Op de bult verrijst de nieuwe kerk. Op 17 december 1786 komen de Urkers er voor het eerst bijeen. Vanaf zee is het torentje weer te zien."],Vector2.ZERO,21.)
	add(1800.,"amstel",["URK","Het dorp achter het palenscherm","Rond 1789 staan er ongeveer honderd huizen op de bult. Langs de kust beschermt een rij palen het dorp. Aan de lage kant grazen koeien."])
	local(1818.,"fish",1803.)
	local(1819.,"dorp",1818.5)
	local(1819.98,"dorp",1819.94)
	add(1830.,"amstel",["URK","Van de Reede naar de haven","Schuiten varen nu tussen de dammen door naar een beschutte ligplaats bij het dorp. Vissers kunnen hun vangst veel dichter bij huis aan wal brengen."])
	local(1832.,"dorp",1830.92)
	add(1834.,"fish",["1832","Urk op de minuutkaart","Landmeters tekenden voor het kadaster elk perceel op een kaart, de minuutkaart. Die laat zien hoe dicht de huizen op de bult bij elkaar stonden."])
	local(1836.,"dorp",1834.94)
	local(1837.,"dorp",1836.59)
	local(1840.,"dorp",1839.)
	local(1844.38,"dorp",1840.)
	local(1845.87,"dorp",1844.87)
	local(1845.99,"dorp",1845.96)
	local(1851.,"leven",1845.99)
	local(1853.,"dorp",1851.96)
	add(1854.,"urk",["1853","Vee op een klein eiland","Pieter Harting noemt 85 runderen, 18 kalveren en 4 paarden op Urk. De boeren houden de runderen vooral voor de melk. Voor een steeds grotere kudde ontbreekt het grasland."])
	local(1856.4,"fish",1854.)
	local(1856.99,"dorp",1856.83)
	local(1867.,"fish",1857.5)
	local(1870.,"dorp",1867.95)
	local(1875.46,"dorp",1870.95)
	local(1875.77,"leven",1875.55)
	local(1882.,"dorp",1878.)
	add(STORM,"fish",["1882","UK en een nummer","Op Urk worden 179 grote vissersschepen ingeschreven. Elk schip krijgt de letters UK en een eigen nummer. Zo is op zee te zien waar het thuishoort."])
	ramp_start=duration
	add(STORM,"storm",["5 OP 6 MAART 1883","De storm van 1883","In de nacht van 5 op 6 maart overvalt een noordwesterstorm de vissers op de Noordzee. Acht Urker schuiten vergaan. Meer dan 25 Urker vissers komen om."],Vector2.ZERO,19.)
	add(STORM,"thuis",["URK","De kinderen die achterblijven","Op Urk verliezen meer dan vijftig kinderen hun vader. Vier van hen verliezen diezelfde nacht ook hun opa. De jongste is nog maar een halfjaar oud."],Vector2.ZERO,19.)
	ramp_eind=duration
	local(1886.,"dorp",1885.97)
	add(1889.,"fish",["URK","Ook de kleine boten","Nu krijgen ook kleine boten, zoals jollen en roeiboten, een nummer. Eind 1886 staan er ruim 260 vaartuigen op de lijst van Urk."])
	local(1890.,"fish",1889.)
	local(1890.26,"fish",1890.19)
	local(1890.349,"fish",1890.33)
	local(1890.413,"fish",1890.377)
	local(1890.53,"fish",1890.482)
	local(1890.70,"fish",1890.66)
	local(1891.,"leven",1890.78)
	local(1896.,"fish",1892.)
	local(1900.,"eiland",1897.48)
	local(1901.,"dorp",1900.9)
	local(1902.,"dorp",1901.89)
	local(1903.1,"eiland",1903.)
	# A single winter reconstruction between the new harbour and the town hall.
	# Hold the calendar while the men cross the ice, then resume at the village.
	vlet_start=duration
	add(1903.1,"ijsvlet",["ROND 1900 · RECONSTRUCTIE","Een eiland in het ijs","De Zuiderzee vriest dicht. De postboot kan Urk niet meer bereiken. Tien mannen trekken de houten ijsvlet op glij-ijzers voort."],Vector2(0.,14.))
	add(1903.1,"ijsvlet",["ZUIDERZEE","Een slee die kan varen","Bij een wak stappen de mannen in en roeien ze naar de overkant. Urkers noemen deze zware tochten ‘bloedreizen’."],Vector2(14.,28.))
	add(1905.,"ijsvlet",["VIA SCHOKLAND EN RAMSPOL","Met de ijsvlet naar Kampen","Meestal nemen de Urkers op Schokland de post over. Soms trekken ze door naar Ramspol en lopen ze verder naar Kampen voor proviand."],Vector2(28.,44.),16.)
	vlet_eind=duration
	local(1908.,"eiland",1905.63)
	local(1911.,"eiland",1910.5)
	_intussen(1905.)
	local(1905.5,"leven",1905.45)
	local(1914.,"leven",1911.75)
	local(1914.9,"eiland",1914.56)

func _oorlog()->void:
	# Internering, de waterput en de latere bestemming van de barak.
	local(1915.04,"eiland",1914.998)
	add(1915.29,"eiland",["EERSTE WERELDOORLOG","Een barak op de Bult","Er komen meer officieren naar Urk. Op de hoge kant van het eiland verrijst een houten barak. Om het terrein komt een hek."])
	local(1915.55,"eiland",1915.29)
	local(1915.80,"leven",1915.7)
	local(1916.01,"eiland",1915.999)
	add(1916.055,"eiland",["ZUIDERZEE","De stormvloed van januari","In de nacht van 13 op 14 januari 1916 stijgt het water tot 2,63 meter boven NAP. Het weiland loopt onder. De Bult, waar ook de barak staat, blijft droog."])
	local(1917.25,"eiland",1916.8)
	add(1918.2,"eiland",["URK","De barak blijft staan","In mei 1917 vertrekken de laatste officieren naar Zeist. Op Urk blijft de houten barak voorlopig leeg."])
	local(1918.95,"eiland",1918.5)
	local(1920.,"eiland",1919.35)
	dienen_start=duration
	add(1920.,"dienen",["ROND 1920","Een dienstmeisje naar Amsterdam","Op Urk kunnen veel jongens met de vissers mee. Voor meisjes is er weinig betaald werk. Daarom brengt deze moeder haar dertienjarige dochter naar een Joods gezin in Amsterdam."],Vector2.ZERO,18.)
	add(1920.,"dienen",["AMSTERDAM","In dienst bij een gezin","Ze stuurt haar loon naar huis. Veel Urker dienstmeisjes werken tot ze trouwen. Ongeveer één op de drie blijft buiten Urk wonen."])
	dienen_eind=duration
	local(1924.,"leven",1923.85)
	local(1924.66,"leven",1924.5)
	local(1924.85,"leven",1924.76)
	local(1927.,"eiland",1924.95)
	local(1932.13,"eiland",1932.06)

	# Blijf bij het overzicht van de Zuiderzee tot de Afsluitdijk dicht is.
	_intussen(1927.)
	add(1930.11,"noord",["ZUIDERZEE","De eerste polderdijk","Bij Noord-Holland sluiten dijkwerkers een deel van de Zuiderzee af. In de Wieringermeer kunnen gemalen nu water uit het omringde gebied pompen."])
	add(1932.13,"noord",["1930","De Wieringermeer valt droog","Binnen de dijk zakt het water. Het drooggevallen land is eerst nog te nat om te bewerken. Via sloten en greppels kan het verder drogen."])
	add(1932.4043715847,"noord",["ZUIDERZEE","De Afsluitdijk","Van verschillende kanten groeit de dijk tussen Noord-Holland en Friesland. Door het laatste gat, de Vlieter, stroomt nog zeewater."])
	add(1932.49,"noord",["28 MEI 1932","Van Zuiderzee naar IJsselmeer","De laatste opening gaat dicht. De getijden verdwijnen. Rivierwater stroomt nog wel het meer in en via sluizen kan het water naar de Waddenzee."])

	# Van de bouwvloot naar de handdruk op de dijk.
	local(1934.3,"polder",1933.)
	local(1935.25,"polder",1934.94)
	local(1936.2,"polder",1935.67)
	local(1937.04,"polder",1936.98)
	add(1938.16,"bagger",_board.polder.story(1937.4),Vector2.ZERO,BAGGER_DUUR)
	local(1939.71,"polder",1939.23)
	local(1939.+275./365.,"polder",1939.7522)
	local(1939.756,"polder",1939.755)
	add(1940.35,"polder",["URK","Een schiereiland","Urk is nu een schiereiland. Aan de oostkant ligt nog open water. Om ook dat stuk van het IJsselmeer droog te leggen, moet de dijk van Urk naar Ramspol nog dicht."])

	# Eén beeld van de ring en het zakkende peil. Pas daarna naar het gemaal.
	_verder(1940.8)
	add(1940.90984,"ring",["NOVEMBER 1940","De laatste openingen","Bij het Zwolsche Diep en De Voorst sluiten arbeiders de openingen in de dijk. Zolang er nog een gat is, kan het IJsselmeerwater de polder in."])
	local(1940.94808743169,"ring",1940.934)
	add(1941.01643835616,"ring",["13 DECEMBER 1940","De ring is dicht","De dijk om de Noordoostpolder is klaar. Binnen de dijk staat nu nog evenveel water als erbuiten. De gemalen moeten het verschil gaan maken."])
	add(1942.51,"ring",["NOORDOOSTPOLDER","Het peil zakt","Op 7 januari 1941 begint het gemaal bij Lemmer te pompen. In april helpt het gemaal bij De Voorst mee. De hoogste delen van de bodem vallen het eerst droog."],Vector2.ZERO,27.)
	add(1942.68767123288,"ring",["NOORDOOSTPOLDER","Het laatste water","Tussen Urk en Schokland komt de bodem boven water. De laagste stukken blijven het langst nat. Met greppels en sloten maken arbeiders de grond geschikt voor landbouw."],Vector2.ZERO,20.)
	add(1942.+305./365.,"ring",["9 SEPTEMBER 1942","De Noordoostpolder valt droog","De Noordoostpolder geldt nu als droog. Urk ligt aan de rand van het nieuwe land. Schokland ligt midden in de polder. Het gemaal bij Urk moet nog beginnen."])
	add(1942.958,"pomp",["2 NOVEMBER 1942","Gemaal Vissering","Een stoommachine drijft de pomp aan. De draaiende waaier stuwt het water uit de lage polder omhoog naar het IJsselmeer. Ook na de drooglegging blijft dat nodig als het regent."],Vector2.ZERO,23.)

	# Terug naar de mensen op Urk tijdens de aanleg van de polder.
	_intussen(1939.33)
	local(1939.93,"leven",1939.5)
	_verder(1940.35)
	add(1940.365,"polder",["URK","De vloot moet weg","Terwijl de dijk nog open is, valt Duitsland Nederland binnen. Op 12 mei 1940 stuurt de overheid de Urker botters naar Amsterdam. Zo kan het Duitse leger er het IJsselmeer niet mee oversteken."])
	local(1940.8,"polder",1940.54)
	_verder(1942.34)
	add(1942.51,"urk",_board.polder.story(1942.39))
	_verder(1942.958)
	local(1943.4,"polder",1942.9607)
	local(1944.84,"polder",1944.56)
	local(1944.878,"polder",1944.85)
	local(1945.2,"polder",1944.8801)
	local(1945.+105./365.,"leven",1945.+104.89/365.)
	add(1945.30,"polder",["URK","De laatste bezettingsdagen","Op 16 april vertrekken de laatste Duitse militairen uit Urk. Drie dagen later vallen op het plein voor het raadhuis twee doden door een schot van een politieagent."])
	local(1945.34,"polder",1945.31)
	_intussen(1945.+106./365.)
	add(1945.32,"noord",["17 APRIL 1945","De Wieringermeer loopt vol","Op 17 april 1945 blazen Duitse militairen de dijk van de Wieringermeer op twee plaatsen op. Het water van het IJsselmeer stroomt over de akkers."])
	add(1946.,"noord",["WIERINGERMEER","Opnieuw droog","Een nieuwe dam sluit in augustus de doorbraken af. De gemalen kunnen de polder weer leegpompen. Eind 1945 ligt de bodem opnieuw boven water."])

func _polder()->void:
	# Van de boot in de bus en via de nieuwe oeververbinding naar Kampen.
	local(1947.,"groei",1946.)
	_verder(1948.35)
	local(1948.7,"leven",1948.68)
	add(1948.79,"leven",["URKERWEG","Naar Kampen over de weg","De bus rijdt via Emmeloord naar Kampen. Bij Ramspol loopt de weg nog dood bij het water. Daar brengt een pont het verkeer naar de overkant."])
	_intussen(1947.)
	add(1948.91,"ram",["RAMSPOL","Pijlers in het water","Van Kampen naar de polder moet het verkeer over twee wateren. In 1947 begint de aanleg van de vaste verbinding. Eerst komen er betonnen funderingen."])
	add(1949.18,"ram",["RAMSPOL","Twee bruggen","Stalen delen overspannen de Ramsgeul. Voor het Ramsdiep is de pont nog nodig. Tussen de twee wateren ligt een dam."])
	add(1949.19,"ram",["MAART 1949","Een brug met een klep","In drie dagen plaatsen de bouwers de twee vaste delen en de brugklep boven het Ramsdiep. De klep kan omhoog om schepen door te laten."])
	add(1949.38,"ram",["RAMSPOL","De weg naar Kampen","Op 11 mei 1949 gaat de verbinding open voor verkeer. Voortaan kan de bus over twee bruggen en een dam naar Kampen rijden."])
	_intussen(1948.79)
	local(1948.91,"leven",1948.89)
	_verder(1949.38)
	local(1950.,"kade",1949.4)
	local(1950.25,"leven",1950.19)
	add(1950.495,"grens",["1 APRIL 1950","Het eiland krijgt poldergrond","Urk krijgt 101 hectare erbij. De grond komt van het openbaar lichaam dat de polder bestuurt. De gemeente Noordoostpolder bestaat dan nog niet."])
	add(1954.7,"routes",["URK","Wegen langs de vaart","De Urkerweg volgt het water naar Emmeloord. Aan de andere kant van de sluis loopt de Domineesweg naar het oosten, richting Nagele."])
	local(1956.65,"groei",1956.6)
	local(1961.96,"groei",1961.94)
	_intussen(1956.65)
	add(1957.6,"follow",["OOSTELIJK FLEVOLAND","Een tweede grote polder","In 1956 sluit de ringdijk om Oostelijk Flevoland. In 1957 is ook dit deel van de vroegere Zuiderzee drooggemalen. De Knardijk wordt de grens met de volgende polder."])
	add(1960.,"routes",["URK","Een bos op de zeebodem","Ten noorden van het dorp planten arbeiders het Urkerbos. Langs de dijk liggen stenen die het landijs hier lang geleden achterliet."])
	add(1963.42,"routes",["URKERBOS","Wegen door het bos","De Staartweg loopt langs de zuidkant van het bos. De Vormtweg buigt door het bos in de richting van de dijk."])
	add(1964.,"grens",["1 JUNI 1963","Een nieuwe gemeentegrens","Het dorp groeit over de rand van het vroegere eiland. Een strook van 371 hectare gaat van de gemeente Noordoostpolder naar Urk."])

	# De afslag en het werk aan de wal, daarna de brug van oever tot oever.
	local(1965.32,"kade",1964.6)
	local(1966.3,"kade",1965.9)
	add(1967.58,"kade",["SCHIPPERKADE","Een nieuwe hal","In de nieuwe hal aan de Burgemeester J. Schipperkade komt de platvis uit de Noordzee binnen. Op de wal vinden steeds meer mensen werk als sorteerder, fileerder of chauffeur."])
	_ketelbrug()

	# De polder en de herdenking krijgen elk een eigen, ononderbroken bezoek.
	_intussen(1967.774)
	add(ONTHULLING,"follow",["ZUIDELIJK FLEVOLAND","De eerste stroken land","Terwijl aan de Ketelbrug wordt gebouwd, sluit in oktober 1967 de dijk rond Zuidelijk Flevoland. De gemalen pompen het water weg. In februari 1968 verschijnen de eerste stroken land."])
	add(1968.6,"follow",["ZUIDELIJK FLEVOLAND","De laatste grote polder","Op 29 mei 1968 wordt Zuidelijk Flevoland droog verklaard. De Knardijk ligt nu tussen twee polders."])
	_intussen(ONTHULLING)
	monument_start=duration
	add(ONTHULLING,"namen",["URK","De namen op de muur","In de loop van de tijd zijn honderden Urker vissers op zee omgekomen. Vaak is er geen graf. Urkers zamelen geld in voor een monument. Op de muur staan ook namen uit 1883."],Vector2.ZERO,21.)
	add(ONTHULLING,"monument",["11 MEI 1968","Het Vissersmonument","Op 11 mei 1968 onthult koningin Juliana het Vissersmonument op Urk. De bronzen vissersvrouw kijkt over haar schouder naar zee. Zij staat voor de mensen die achterbleven."],Vector2.ZERO,19.)
	monument_eind=duration
	local(1970.,"groei",1969.93)
	_verder(1971.95)
	add(1973.6,"routes",["FLEVOLAND","Naar Emmeloord over de A6","Vanaf de Ketelbrug loopt een nieuwe weg door de polder naar Emmeloord. De afslag bij de Domineesweg verbindt Urk met deze route."])
	_verder(1975.)
	add(1975.9,"follow",["IJSSELMEER","De Houtribdijk","Tussen Enkhuizen en Lelystad gaat de dijk dicht. Ten zuidwesten ontstaat het Markermeer. De geplande polder in dat meer komt er uiteindelijk niet."])
	_vis_en_wonen()

func _ketelbrug()->void:
	# Match the 3D construction clock, including the winter pause and opening.
	var brug=_board.bridges
	_intussen(brug.WORKS)
	add(brug.PIERS,"ketel",["KETELMEER","Zand voor de opritten","Bij de Kamperhoek en de Zwolse Hoek spuiten arbeiders zand op. Zo maken ze aan beide oevers een oprit voor de Ketelbrug."])
	add(1968.83,"ketel",["AUGUSTUS 1967","Pijlers in het Ketelmeer","Op stevige voeten in het meer komen pijlers. Daarop rust straks het wegdek. De volgorde waarin je de pijlers ziet verschijnen is een reconstructie."])
	add(1969.08,"ketel",["KETELMEER","Een brug vanaf beide oevers","De opritten verkleinen de afstand die de brug moet overspannen. Boven het water werken de bouwers vanaf de pijlers verder."])
	add(brug.FROST,"ketel",["KETELBRUG","In evenwicht","Aan beide kanten van een pijler komt tegelijk een betonnen stuk wegdek. Zo blijft het geheel in evenwicht. De delen groeien naar elkaar toe."])
	add(brug.THAW,"ketel",["WINTER 1969–1970","IJs op het meer","De vorst legt de bouw stil. De drijvende kraan kan door het ijs de brug niet bereiken. Na de dooi gaat het werk verder."])
	add(brug.K_OPEN,"ketel",["KETELBRUG","Ruimte voor schepen","De beweegbare delen van de Ketelbrug kunnen omhoog. Zo kunnen ook hoge schepen tussen het IJsselmeer en het Ketelmeer blijven varen."])
	add(brug.K_OPEN,"ketel",["15 JULI 1970","De Ketelbrug gaat open","De brug verbindt de Noordoostpolder met Oostelijk Flevoland. Voor verkeer uit het zuiden wordt de reis naar Urk veel korter."],Vector2(0,4.3))

func _vis_en_wonen()->void:
	# Dezelfde kotter van de haven naar de visgronden, dan terug naar Urk.
	_intussen(1971.)
	add(1973.,"zee",["URK","Kotters in de haven","Grotere kotters varen vanuit de haven naar zee. Vissers vangen op de Noordzee onder meer schol en tong."],Vector2(1.3,6))
	add(1975.,"zee",["NOORDZEE","Naar de visgronden","Voor de kust van Noord-Holland liggen de visgronden van de Urker kotters. We volgen een schip dat hier met twee netten op platvis vist."],Vector2(6,18))
	add(1975.,"zee",["1975","De boomkorkotter","Aan beide kanten van de kotter steekt een lange arm naar buiten. Zo’n arm heet een giek. Aan kabels bij de gieken hangen de twee netten."],Vector2(18,28),18.)
	add(1975.,"zee",["BOOMKOR","Twee netten over de bodem","Een stalen buis, de boom, houdt elk net open. Kettingen slepen over de bodem en schrikken platvis op. De netten volgen vlak erachter."],Vector2(28,40),19.)
	add(1975.,"zee",["AAN WAL","Terug naar de haven","Na een reis op de Noordzee moet de vangst naar de afslag. In de haven van Urk is steeds meer ruimte nodig om al die vis te lossen en te verkopen."],Vector2(40,52),18.)

	# Wonen op het oude eiland en in de aangrenzende polder.
	add(1976.,"groei",["SCHELPENHOEK EN WAAIERSHOEK","Wonen op de zeebodem","Ook buiten de haven verandert Urk. Tussen de Staartweg en De Noord bouwen Urkers huizen op de vroegere zeebodem. Veel woningen hebben lichte bakstenen en donkere daken."])
	local(1978.34,"groei",1977.33)
	add(1978.67,"grens",["1 MEI 1978","Ruimte voor het groeiende dorp","Urk wordt 37 hectare groter. Het gaat om grond van de buurgemeente Noordoostpolder. Een hectare is een stuk grond van honderd bij honderd meter."])
	add(1979.15,"groei",["URK","De wijk Hooiland","In de jaren zeventig breidt Urk verder uit. Op de voormalige zeebodem komen straten, woningen en voorzieningen. Aan de kust blijft de oude kern herkenbaar."])

	# Volg de Schipperkade van de eerste uitbreiding tot de aanvoer per vrachtwagen.
	_intussen(1974.15)
	local(1974.68,"kade",1974.65)
	local(1979.15,"kade",1978.95)
	local(1982.39,"kade",1981.8)
	add(1983.,"kade",["SCHIPPERKADE","De vangst komt over de weg","Op 22 mei 1982 opent de vernieuwde visafslag. Aan de waterkant meren vissersschepen af. Aan de landkant rijden koelwagens met kisten vis de kade op."],Vector2(52,54.1))
	add(1986.,"kade",["VISAFSLAG","De kotter blijft aan zee","Grote kotters lossen steeds vaker in zeehavens als Harlingen en IJmuiden. De koelwagens brengen de vangst naar Urk. Zo kan de vis hier worden verkocht terwijl de kotter aan de kust ligt."])
	local(1992.,"groei",1989.93)
	add(1992.6,"grens",["1 JANUARI 1992","De grens schuift op","Noordoostpolder staat 103 hectare af aan Urk. De gemeentegrens ligt nu verder van het vroegere eiland."])
	add(1993.,"routes",["URK","Een dorp aan de bosrand","Tussen het oude eiland en de bosrand liggen nu woonwijken. De Staartweg en de Vormtweg verbinden het dorp met het bos."])
	local(1996.42,"groei",1993.9)

	# Houd de twee visafslagen in beeld tot het oude gebouw is gesloopt.
	local(1997.46,"kade",1997.25)
	add(1998.1,"kade",["WESTWAL","De zeevis verhuist","In 1997 verhuist de veiling van zeevis naar de overkant van de Urkervaart. De veiling voor vis uit het IJsselmeer blijft in de haven."],Vector2(58,59.2))
	add(1999.3,"kade",["WESTWAL","Twee afslagen","Voor de handelaren maakt het nu uit welke vis ze willen kopen. Voor schol en tong moeten ze naar de Westwal. Voor vis uit het IJsselmeer gaan ze nog naar de haven."])
	local(2000.,"kade",1999.6)
	local(2002.,"kade",2001.68)
	local(2005.96,"kade",2005.95)
	_intussen(2000.)
	local(2001.,"groei",2000.92)
	add(2001.45,"grens",["1 JANUARI 2001","Bijna vijf vierkante kilometer erbij","483 hectare poldergrond gaat over naar Urk. Het grondgebied van de gemeente groeit in één keer met bijna vijf vierkante kilometer."])
	local(2005.,"groei",2004.72)
	_verder(2005.96)
	add(2019.,"urk",["URK","Het eiland in de polder","De bult, de oude haven en de vorm van de kust verraden nog waar het eiland lag. De nieuwere wijken liggen veel verder naar het oosten."])
	add(2020.,"grens",["1 JANUARI 2019","Aan twee kanten van Urk","Urk krijgt 164 hectare land van Noordoostpolder. De grens verandert in het noorden bij het Urkerveld en ten zuiden van het dorp bij het haventerrein."])
	add(2027.,"hele_urk",["HEDEN","Aan weerszijden van de Urkervaart","Ten noorden van de vaart liggen woonwijken en winkels. Aan de zuidkant staan veel bedrijven. Ook daar komen woningen."])
	add(2027.,"zee",["WESTWAL","Vis de veiling in en uit","Koelwagens leveren vis af aan de westkant. Binnen sorteren medewerkers de vis op soort en maat. Na de verkoop gaat de vangst aan de oostkant weer de wagens in."],Vector2(68,80))
	add(2027.,"zee",["DOMINEESWEG","Onderweg met de vangst","Vrachtwagens brengen de verkochte vis naar de verwerkende bedrijven en hun klanten. In de gekoelde laadruimte blijft de vis onderweg koud."],Vector2(80,91))
	add(2027.,"zee",["WESTHAVEN EN OOSTHAVEN","Onder zeil naar Urk","In de zomer liggen er zeiljachten en motorboten in de oude vissershavens. Aan de hoge masten herken je de zeiljachten, ook als de zeilen zijn opgeborgen."],Vector2(91,110),21.)
	add(2027.,"wijken",["URK VANDAAG","Van keileem tot woonwijk","Langs de Urkervaart reikt het dorp ver de polder in. Achter de nieuwe wijken ligt de oude kern nog steeds op de hoogte die het landijs heeft achtergelaten."])

# Play the same scenario as the separate preview. Give each caption its own
# reading time, with the original motion mapped onto that interval.
func _toekomst()->void:
	toekomst_start=duration
	var cuts:=[0.,7.,16.,25.,36.,42.,51.,62.,68.,77.,89.,99.,110.]
	for i in range(cuts.size()-1):
		_board.morgen.seek(cuts[i])
		var copy:Array=_board.morgen.story().duplicate()
		copy[0]="TOEKOMSTBEELD"
		if i==0:
			copy[1]="Urk na 2027"
			copy[2]="Bij het bedrijventerrein Port of Urk kan een haven buiten de dijk komen. Zo zou Urk er in 2040 uit kunnen zien. De plannen en de jaartallen kunnen nog veranderen."
		add(2027.,"toekomst",copy,Vector2(cuts[i],cuts[i+1]))
	_board.morgen.seek(0.)
