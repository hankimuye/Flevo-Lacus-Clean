extends Node3D
## One local clock over the same terrain and the existing time slider.
## A direct visit and a backwards seek use exactly the same poses.
const Motion=preload("res://scripts/visserij_06R.gd")
const TIMES:=[
	[0.,1945.34],[3.,1947.85],[5.,1948.90],[8.,1949.8],
	[13.,1953.5],[18.,1956.91],[22.,1959.60],[26.,1961.94],
	[29.,1962.95],[33.,1965.6],[36.,1966.2],[41.,1969.93],
	[46.,1972.84],[50.,1974.93],[55.,1977.33],[59.,1979.93],
	[62.,1981.8],[66.,1984.68],[73.,1989.93],[79.,1993.9],
	[84.,1996.43],[87.,1997.25],[89.,1997.61],[92.,1998.1],
	[98.,2000.92],[101.,2002.32],[105.,2004.72],[110.,2005.96]]
# Camera centres in local east / south metres. Do not substitute a new
# overview map when crossing the old coastline or the year 2000.
const SHOTS:=[
	[0.,190.,520.,106.,15.],[2.,226.,337.,138.,12.],
	[5.,277.,104.,182.,6.],[8.,277.,100.,182.,6.],
	[11.,351.,451.,75.,12.],[14.,495.,610.,-68.,19.],
	[18.,633.,362.,-69.,14.],[21.,555.,681.,-165.,16.],
	[24.,339.,475.,-310.,14.],[26.,311.,387.,-317.,13.],
	[29.,317.,855.,-27.,20.],[31.,336.,521.,213.,10.],
	[33.,318.,184.,345.,7.],[36.,318.,184.,345.,7.],
	[39.,635.,955.,53.,16.],[41.,973.,601.,-83.,12.],
	[44.,790.,898.,-317.,13.],[47.,641.,541.,-565.,10.],
	[50.,678.,461.,-555.,10.],[53.,818.,806.,-471.,12.],
	[56.,1073.,583.,-567.,11.],[58.5,1210.,457.,-571.,10.],
	[59.45,1095.,935.,-451.,15.],[60.3,677.,1060.,-33.,15.],
	[61.,429.,627.,218.,10.],[62.,365.,285.,285.,8.],[64.,365.,285.,285.,8.],
	[66.,399.,156.,288.,7.],[67.16,399.,161.,288.,7.],
	[70.,853.,1470.,-186.,18.],[73.,1569.,874.,-442.,11.],
	[75.,1610.,1316.,-151.,12.],[77.,1489.,1602.,593.,13.],
	[79.,1360.,750.,929.,10.],[81.,1519.,1511.,443.,12.],
	[84.,2044.,878.,-406.,10.],[86.,2032.,1695.,406.,16.],
	[88.,1901.,674.,1124.,10.],[90.,1913.,240.,1252.,10.],
	[92.,1920.,216.,1250.,10.],[94.,2012.,889.,859.,12.],
	[96.,2150.,695.,365.,11.],[98.,2235.,488.,251.,10.],
	[101.,2357.,544.,238.,10.],[104.,2520.,388.,243.,10.],
	[105.,2510.,422.,247.,10.],[107.,2078.,1360.,117.,14.],
	[110.,1300.,2310.,156.,17.]]
# The optional second route follows the fish auction, keeping the same
# ground mesh, date-driven objects and 110-second transport controls.
const HARBOUR_TIMES:=[
	[0.,1949.],[6.,1962.5],[13.,1964.6],[18.,1965.45],[22.,1966.],
	[29.,1971.],[37.,1974.65],[44.,1978.95],[56.,1981.],[63.,1982.6],
	[68.,1986.],[73.,1996.1],[77.,1997.4],[81.,1997.75],[84.,1998.5],
	[90.,1999.3],[96.,2001.68],[101.,2004.75],[106.,2005.65],[110.,2005.96]]
const HARBOUR_SHOTS:=[
	[0.,330.,340.,276.,8.],[3.,276.,157.,192.,7.],[5.,276.,157.,192.,7.],
	# Show the land taking shape before closing in on the two roofs.
	[8.5,330.,275.,282.,8.],[14.,330.,275.,282.,8.],
	[19.,318.,152.,353.,8.],[23.,318.,120.,358.,8.],
	[29.,320.,141.,358.,8.],[34.,370.,118.,355.,8.],[37.,383.,109.,355.,8.],
	# Identical framing through the changes to both sides of the quay.
	[42.,360.,260.,284.,8.],[64.75,360.,260.,284.,8.],
	[68.,416.,134.,292.,8.],[70.,416.,134.,292.,8.],
	[73.,451.,418.,315.,11.],[75.,745.,1250.,501.,15.],
	[76.6,1130.,1980.,757.,20.],[78.,1650.,1170.,1090.,17.],
	[80.,1910.,341.,1245.,11.],[81.,1920.,225.,1250.,10.],
	[84.,1920.,215.,1250.,10.],[86.,1790.,748.,1170.,15.],
	[88.,1130.,1980.,757.,20.],[90.,543.,975.,417.,13.],
	[92.,363.,328.,307.,8.],[96.,331.,148.,355.,8.],
	[100.,331.,148.,355.,8.],[106.,350.,298.,283.,8.],[110.,330.,340.,276.,8.]]
const NAMES:=[
	[1945.,"Urk",156.,-12.,68.],[1953.,"Flatten",653.,-66.,19.],
	[1957.,"Plan Noord",303.,-315.,16.],[1966.,"De Reede",1015.,46.,16.],
	[1971.,"Schelpenhoek",523.,-495.,15.],[1973.,"Waaiershoek",786.,-657.,15.],
	[1977.,"Plan Top",1042.,-664.,14.],[1977.,"Hooiland",1280.,-565.,14.],
	[1983.,"Urkerhard",1580.,-502.,15.],[1992.,"De Staart",2070.,-452.,15.],
	[1998.,"Natuurwijk",2236.,249.,15.],[2002.,"Polderwijk",2580.,237.,15.],
	[1975.,"Zwolse Hoek",1354.,913.,22.],[1997.48,"Westwal",1894.,1248.,21.]]
var lesson:=false
var harbour:=false
var fish:=preload("res://scripts/visgroei_06V.gd").new()

func install(b)->void:
	name="UrkGroeit"
	add_child(fish)
	fish.install(b)
	hide()

func clear()->void:
	lesson=false
	harbour=false
	hide()

func refresh(b)->void:
	var t:float=b.year
	visible=b.in_works and b.mode in ["urk","follow","routes"] and t>=1945.4 and b.precinct.active and b.precinct.town_size>.001
	fish.refresh(b,t,visible)

static func _seconds(t:float,rows:Array)->float:
	for i in range(1,rows.size()):
		var a:Array=rows[i-1]
		var b:Array=rows[i]
		if t<=b[1]:return lerpf(a[0],b[0],clampf(inverse_lerp(a[1],b[1],t),0.,1.))
	return rows[-1][0]

static func clock(t:float)->float:
	return _seconds(t,TIMES)

static func harbour_clock(t:float)->float:
	return _seconds(t,HARBOUR_TIMES)

func framing(t:float)->Vector4:
	var s:=harbour_clock(t) if harbour else clock(t)
	var rows:=HARBOUR_SHOTS if harbour else SHOTS
	return Vector4(Motion.interpolate(rows,s,1),Motion.interpolate(rows,s,2,true),
		Motion.interpolate(rows,s,3),Motion.interpolate(rows,s,4))

func captions(b)->void:
	b.tag_rects.clear()
	if not b.camera.get_cull_mask_value(19):return
	var span:float=b.current.y
	if harbour:
		if span>800.:
			b._tag("Urk",Vector3(156.,68.,-12.),Vector2(0.,-13.),false,false,16)
			b._tag("Zwolse Hoek",Vector3(1354.,22.,913.),Vector2(0.,-13.),false,false,16)
		if b.year>=1996.42:b._tag("Westwal",Vector3(1890.,18.,1213.),Vector2(0.,-18.),false,false,16)
		if b.year<1966.:b._tag("Oosthavenkade",Vector3(273.,14.,154.),Vector2(0.,-19.),false,false,16)
		if b.year>=1965.33:b._tag("Schipperkade",Vector3(327.,16.,354.),Vector2(0.,-19.),false,false,16)
		if span>=250. and span<800.:
			b._tag("Nieuwe Haven",Vector3(268.,0.,286.),Vector2.ZERO,false,false,15)
			b._tag("Werkhaven",Vector3(504.,0.,318.),Vector2.ZERO,false,false,15)
		return
	if span<285.:
		if b.year>=1997.47:b._tag("Westwal",Vector3(1890.,18.,1213.),Vector2(0.,-18.),false,false,16)
		elif b.year>=1965.33:b._tag("Schipperkade",Vector3(327.,16.,354.),Vector2(0.,-19.),false,false,16)
		elif b.year>=1948.8:b._tag("Oosthavenkade",Vector3(273.,14.,154.),Vector2(0.,-19.),false,false,16)
		return
	for row in NAMES:
		if b.year<row[0]:continue
		if span>1250. and row[1] in ["De Reede","Plan Top","Waaiershoek","Flatten"]:continue
		b._tag(row[1],Vector3(row[2],row[4],row[3]),Vector2(0.,-13.),false,false,16)

func _harbour_story(t:float)->Array:
	if t<1962.:return ["OOSTHAVENKADE","Bieden op de vangst","Aan de Oosthavenkade staat sinds 1948 een grotere visafslag. Daar bieden handelaren op de vangst. Uit het IJsselmeer komen onder meer paling en snoekbaars."]
	if t<1963.3:return ["NOORDZEE","Een extra dag op zee","In IJmuiden vervalt de visveiling op zaterdag. Om geen visdag te verliezen, brengen Urker vissers hun schol en tong weer naar Urk. Waar is nog plaats voor al die vis?"]
	if t<1965.33:return ["SCHIPPERKADE","Meer land in de haven","Volg de smalle dam tussen de Nieuwe Haven en de Werkhaven naar het uiteinde. Door een deel van het water te dempen komt er ruimte voor een grotere visafslag."]
	if t<1973.62:return ["SCHIPPERKADE","Twee lange daken","Op 1 mei 1965 opent de nieuwe visafslag. Kijk naar de kisten op de kade. Van de kotters gaan ze zo de hal in, waar de handelaren op de vis bieden."]
	if t<1978.:return ["VISAFSLAG","Meer ruimte voor de veiling","In juni 1974 krijgt de visafslag er 900 vierkante meter bij. De handelaren krijgen boven een kantoor. Toch blijft de ruimte op de kade schaars."]
	if t<1981.:return ["HAVEN VAN URK","Een bredere kade","In 1978 neemt de gemeente de haven over van het Rijk. Kijk naar de smalle verbinding met het dorp. Aan welke kant komt er land bij?"]
	if t<1982.39:return ["SCHIPPERKADE","Aan beide kanten nieuw land","De Nieuwe Haven en de Werkhaven zijn allebei smaller geworden. Op de brede kade sluit de nieuwe hal haaks aan op de oude. Volg de daken om de hoek."]
	if t<1996.42:return ["VISAFSLAG","De vis komt over de weg","Op 22 mei 1982 opent de vernieuwde afslag. Grote kotters lossen steeds vaker in zeehavens als Harlingen en IJmuiden. Koelwagens brengen de vangst naar Urk."]
	if t<1997.46:return ["URKERVAART","Van de haven naar de polder","Aan de overkant van de Urkervaart staan de bedrijven die de vis fileren, koelen en verpakken. Hoe ver moeten de vrachtwagens nu van de afslag naar de bedrijven rijden?"]
	if t<1999.3:return ["WESTWAL","De zeevis verhuist","Op 20 juni 1997 opent de zeevisafslag aan de Westwal. De koelwagens kunnen nu rechtstreeks naar het bedrijventerrein. Waar blijft de veiling van de IJsselmeervis?"]
	if t<2001.42:return ["HAVEN VAN URK","De zoetwatervis blijft","Voor de vangst van de IJsselmeervissers komen de handelaren nog naar de haven. Bij ’t Achterhuis wordt een nieuwe plek voor de veiling ingericht."]
	if t<2005.:return ["SCHIPPERKADE","De IJsselmeerafslag","Op 2 juni 2001 opent de nieuwe IJsselmeerafslag bij ’t Achterhuis. De zeevis en de zoetwatervis worden nu op twee verschillende plekken in Urk verkocht."]
	return ["WERKHAVEN","Wat blijft er van de afslag over?","In 2005 wordt het oude gebouw naast de Werkhaven gesloopt. De brede kade blijft liggen. Vergelijk de ruimte tussen de twee havens met die van 1949."]

func story(t:float)->Array:
	if harbour:return _harbour_story(t)
	if t<1948.7:return ["URK","Een dorp aan de rand van nieuw land","Na de bevrijding wonen de meeste Urkers nog dicht bij de haven. Waar komt ruimte voor nieuwe huizen? Volg de daken vanaf de hoge Bult."]
	if t<1951.:return ["OOSTHAVENKADE","Vis op de veiling","In oktober 1948 opent een grotere visafslag. Handelaren bieden er op de vangst. Uit het zoete IJsselmeer komt onder meer paling en snoekbaars."]
	if t<1958.:return ["FLATTEN","Het dorp groeit naar het oosten","Voorbij de oude dorpskern verschijnen rijen lage huizen met rode daken. De wijk heet de Flatten. Je ziet hier ook veel woningen van één of twee verdiepingen."]
	if t<1962.:return ["PLAN NOORD","Langs de dijk","Aan de noordkant van het oude eiland komen rechte straten met rijtjeshuizen. Kijk hoe de nieuwe straten langs de Westermeerdijk lopen."]
	if t<1965.33:return ["NOORDZEE","De vangst gaat naar Urk","Vanaf 1962 wordt in IJmuiden op zaterdag geen vis meer geveild. Urker vissers brengen meer schol en tong naar hun eigen afslag. Hoe past die extra vangst in de haven?"]
	if t<1967.:return ["SCHIPPERKADE","Een nieuwe hal","In mei 1965 opent aan de Burgemeester J. Schipperkade een grotere afslag. De kotters vangen platvis op de Noordzee. Op de wal komen er banen bij voor sorteerders, fileerders en chauffeurs."]
	if t<1971.:return ["DE REEDE","Verder naar het oosten","Vanaf 1966 breidt het dorp zich verder uit. Volg de nieuwe huizen langs de wegen naar de polder. Hoe verschilt het stratenpatroon van dat bij de vuurtoren?"]
	if t<1976.:return ["SCHELPENHOEK EN WAAIERSHOEK","Wonen op de zeebodem","Tussen de Staartweg en De Noord bouwen de Urkers op de vroegere zeebodem. Veel huizen hebben lichte bakstenen en donkere daken. In 1974 krijgt ook de visafslag meer ruimte."]
	if t<1981.:return ["PLAN TOP EN HOOILAND","Terug naar de Staart","Bij de lage staart van het oude eiland komen woonerven. Zo vullen ook de open plekken op het vroegere eiland zich, terwijl andere straten al in de polder liggen."]
	if t<1986.:return ["VISSERIJ","De vis komt over de weg","Grotere kotters lossen hun vangst steeds vaker in zeehavens zoals IJmuiden en Harlingen. Koelwagens brengen de vis naar Urk. Daardoor kan de visindustrie ook verder van de kade groeien."]
	if t<1991.:return ["URKERHARD","Nieuwe buurten in de polder","De bebouwing schuift verder naar het oosten. Aan de overkant van de Urkervaart staan andere gebouwen. Waaraan herken je een bedrijfshal?"]
	if t<1995.:return ["ZWOLSE HOEK","Van schol tot filet","Aan de zuidkant van de Urkervaart groeit het bedrijventerrein. In visbedrijven wordt de vis gefileerd, verpakt en gekoeld. Vrachtwagens brengen de producten naar klanten in binnen- en buitenland."]
	if t<1997.46:return ["DE STAART","Een langer dorp","Voorbij Urkerhard verrijst De Staart. Volg de woonstraten aan de ene kant van de vaart en de grote bedrijfsdaken aan de andere."]
	if t<1999.:return ["WESTWAL","Twee afslagen","In juni 1997 verhuist de veiling van zeevis naar de Westwal op het bedrijventerrein. Voor de vis uit het IJsselmeer blijft er een afslag bij de haven."]
	if t<2002.:return ["NATUURWIJK","Tussen Toppad en Ransuil","De nieuwe woonstraten krijgen namen van planten en vogels. Aan de rand van de wijk ligt de Meerkoet. Aan de overkant van de vaart ligt de visindustrie."]
	if t<2005.:return ["POLDERWIJK","Aan de andere kant van de Ransuil","Nu verschijnen ook aan de oostkant van de Ransuil nieuwe straten. Namen als Pionier, Rijswerker en Golfoploop herinneren aan de aanleg van de polder."]
	return ["URK","Waar lag het eiland?","Zoek de vuurtoren en de haven terug. De oudste huizen staan nog bij elkaar op de Bult. De woonwijken reiken nu ver de polder in. Aan de andere kant van de vaart liggen de grote bedrijfshallen."]
