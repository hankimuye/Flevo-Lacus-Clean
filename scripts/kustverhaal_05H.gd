extends RefCounted
## Short accounts for the region, the village and the optional map pairs.
## Do not turn a proposed position or date into an archaeological find.
static func region(t:int,area:String)->Array:
	var period:="MIDDELEEUWEN" if t<1100 else "ZUIDERZEE"
	if area=="kuin":
		if t<1050:return [period,"Bij het latere Kuinre","Langs de oostkant van het Almere steken brede stroken veen het water in. Volg de geulen tussen het veen."]
		if t<1300:return [period,"Wonen op het veen","Ten zuidwesten van Kuinre woonden mensen op het veen. Hier lag mogelijk het middeleeuwse Fenehuysen."]
		if t<1600:return [period,"Fenehuysen","Bij het huidige Kuinderbos zijn sloten en aardewerk gevonden. Ze wijzen op bewoning aan deze kant van de Zuiderzee."]
		return [period,"De kust bij Kuinre","Kuinre ligt aan de oostkant van de Zuiderzee. Aan de overkant van het water liggen de eilanden Schokland en Urk."]
	if area=="sch":
		if t<1050:return [period,"Het latere Schokland","Tussen de geulen ligt een uitgestrekt veengebied. Volg het land vanaf Schokland in de richting van Urk."]
		if t<1375:return [period,"Wonen op terpen","Op Schokland liggen de boerderijen verspreid over het veen. De bewoners hogen de grond onder hun huizen op om droge voeten te houden."]
		return [period,"Schokland","Op het smalle eiland wonen mensen dicht bij elkaar op hogere terpen. In het noorden ligt Emmeloord en in het zuiden Ens."]
	if area=="urk":
		if t<1350:return [period,"De hoogte van Urk","Golven slaan stukken veen weg. De stevige keileem van de bult biedt meer weerstand. Waar blijft het land het langst liggen?"]
		return [period,"De westkant van Urk","Aan de westkant slaan de golven tegen de steile rand van de keileembult. Aan de andere kant van de bult loopt het land geleidelijk af."]
	if t<1050:return [period,"Veen rond Urk","Urk en Schokland hoorden mogelijk bij hetzelfde veeneiland. Tussen beide plekken krijgt het water steeds meer ruimte."]
	if t<1300:return [period,"Van meer naar zee","In het noorden wordt de verbinding met de Waddenzee breder. Bij storm kan het water verder het veenland binnendringen. Zo groeit het Almere uit tot de Zuiderzee."]
	if t<1500:return [period,"Eilanden van veen","Ten noorden van Urk liep de Naeghel. Golven slaan veen los langs de oevers. Tussen Urk, Schokland en Kuinre worden de stukken land kleiner."]
	if t<1600:return [period,"De oude kerk van Urk","Het water dringt steeds verder op. Volg op Urk de Oude Straat naar het westen. In die richting kan de oude kerk hebben gestaan."]
	return [period,"Twee eilanden","Vergelijk de vorm van Urk met die van Schokland. Op Urk ligt een stevige bult van keileem. Schokland is lang en smal."]

static func urk(t:int,cliff:bool,line:int)->Array:
	if t>=1668:
		if line!=0:return ["URK","De westkant van Urk","De gele lijn volgt de oever rond %d. Vergelijk de kust aan de zuidwestkant van het eiland met de rand van het water."%line]
		return ["URK","De westkant van Urk","Aan de westkant ligt het hoge land vlak bij de zee. Kies Lijn 1652 of Lijn 1850 om te zien hoe ver het eiland naar het zuidwesten reikte."]
	if cliff:return ["URK","Het keileemklif","Golven slaan grond weg aan de voet van de bult. Stukken van de steile wand storten naar beneden. Zo schuift de kust landinwaarts."]
	if t<1381:return ["URK","De Oude Straat","Boerderijen lagen langs de noordkant van de bult. De Oude Straat volgt een deel van die route. Verder naar het westen lag mogelijk de oude kerk."]
	if t<1450:return ["URK","De Sterkte","Bij het begin van de Oude Straat stond een versterkt huis, het Huze tot Orck. Volg de straat naar het westen, richting de oude kerk."]
	if t<1570:return ["URK","De zee komt dichterbij","Aan de westkant slaat de zee stukken land weg. Tussen de oude kerk en het dorp wordt de strook land steeds smaller."]
	if t<1600:return ["URK","Het kerkeilandje","Rond de stormvloed van 1570 kwam de oude kerk mogelijk op een apart eilandje te staan. Tussen de kerk en het dorp ligt nu water."]
	if t<1663:return ["URK","Een kerk op de bult","Rond 1600 staat er een nieuwe kerk op hogere grond. De zee slaat intussen steeds meer land weg rond de oude kerkplek."]
	return ["URK","Verdronken land","In 1663 ligt de oude kerkplek onder water. De nieuwe kerk staat op de keileembult, dicht bij de rand van het eiland."]

static func maps(key:String)->Array:
	match key:
		"1652":return ["Rond 1652","Langs de kust","Het land strekt zich uit naar het zuidwesten. In het groen liggen de landbouwgronden. Oker geeft kwelders aan en lichtblauw het wad."]
		"1850":return ["Rond 1850","Urk in de Zuiderzee","Volg de grens tussen het groene land en het blauwe water. Aan welke kant van het eiland zie je een lange, vlakke oever?"]
		"pair":return ["1652 en 1850","Dezelfde kust","Kijk naar de zuidwestkant van Urk. Op welke van de twee kaarten steekt het land verder de zee in?"]
		_:return ["1652 en 1850","Land en water","Groen is op beide kaarten land. Oker is vooral land rond 1652 en lichtblauw rond 1850. Donkerblauw is op beide kaarten vooral water. Grijs geeft een menging aan."]
