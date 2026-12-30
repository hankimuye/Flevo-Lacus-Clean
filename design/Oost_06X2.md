# Urk aan weerszijden van de vaart

Kies **Ga naar periode… → Heden · Oostelijke wijken** en daarna **Boven**. Volg vanaf Urkerhard de straten van de Oranjewijk. Kijk ook aan de overkant van de Urkervaart, waar de eerste straten van de Zeeheldenwijk liggen. Waar zie je nog de rechte lijnen van de vroegere akkers? Kies **Heel Urk** om de afstand tot de oude haven te vergelijken. Met **Schuin** en slepen kun je de bebouwing van opzij bekijken.

## Wat staat er al?

De gewone kaart toont 8.766 gebouwcontouren uit de Basisregistratie Adressen en Gebouwen (BAG) en 2.497 uit OpenStreetMap aan de oostkant. De gebouwen hebben een vereenvoudigde hoogte en dakvorm. In één gebouw kunnen meerdere gezinnen wonen. Ook loodsen en scholen staan erop. Het aantal contouren is dus geen woningtelling.

Druk bij **Heden** op **B** voor een afzonderlijke weergave met de [3DBAG-daken](https://docs.3dbag.nl/en/copyright/) van de dorpskern en omgeving. De kaart schakelt dan de gebouwen uit OpenStreetMap uit. De gedetailleerde opname bestrijkt een kleiner gebied. Druk nogmaals op **B** om ook de oostelijke wijken weer te zien. Je kijkt vanuit dezelfde hoek naar hetzelfde jaar. De straten, fietspaden en groenstroken blijven herkenbaar.

Voor het hele dorp zijn 2.111 delen van wegen en fietspaden en 876 groenvlakken en sportvelden geselecteerd. De lijnen geven het verloop van de straten weer. Op deze schaal zijn de breedte van de weg en de grootte van de berm lastig af te lezen. Het [terrein](../data_terrain_05J/manifest.json) gebruikt de hoogten van AHN6 en de watergrenzen van TOP10NL. Een smalle sloot kan op het hoogteraster wegvallen. De gegevens zijn op verschillende momenten verzameld. **Heden** is het meest recente kaartbeeld in de viewer.

## Wat zou er kunnen veranderen?

Kies **Een blik in de toekomst**. De bestaande bebouwing blijft staan. Dertien wegdelen die als ontwerp of in aanleg op de kaart staan, komen pas in het toekomstbeeld tevoorschijn. De plaats van nieuwe huizen in De Akkers en Urk Oost is een voorbeeld. Bij het plaatsen van de huizen houdt de viewer ruimte vrij rondom de bestaande gebouwen.

Het water dat dwars door de Oranjewijk liep, is uit het toekomstbeeld verdwenen. Het zoekgebied voor waterberging ligt verder naar het oosten. Tussen de mogelijke Spuiweg en het Urkerdwarspad zie je één voorbeeld van hoe zo’n waterpartij eruit kan zien. Ook de ligging van de brug volgt nu de voorkeursvariant van de provincie. De jaartallen in dit hoofdstuk bepalen het tempo van de animatie.

## Kaartgegevens en hergebruik

De algemene gebouwenkaart en de afgeleide OpenStreetMap-gegevens zijn vrij beschikbaar onder de [Open Database License 1.0](https://opendatacommons.org/licenses/odbl/1-0/). © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright). De BAG van [Kadaster via PDOK](https://api.pdok.nl/kadaster/bag/ogc/v2) draagt het [Public Domain Mark](https://creativecommons.org/publicdomain/mark/1.0/). De algemene kaart combineert die openbare contouren met OpenStreetMap. De aparte dakweergave gebruikt © [3DBAG by tudelft3d and 3DGI](https://docs.3dbag.nl/en/copyright/), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Daarvoor zijn modellen geselecteerd, vereenvoudigd, verplaatst naar het lokale assenstelsel en verticaal uitvergroot.

De negen kaartuitsneden van OpenStreetMap dateren van 30 december 2026. De BAG-gegevens zijn op 22 december 2026 opgehaald. Het [manifest](../data_oost_06X2/manifest.json) bevat de bronadressen, tijdstippen, aantallen en controlegetallen. OpenStreetMap levert gebouwcontouren waarvan het westelijkste opgeslagen punt minstens 2.211 meter oostelijk van het lokale nulpunt ligt. De vaste grens ligt één meter voorbij het gebied waar bij de eerdere bewerking een vergelijking met de daken plaatsvond. De gepubliceerde oostelijke selectie valt dus buiten dat vergelijkingsgebied. De centrale selectie gebruikt de BAG en laat gebouwen weg die de oostelijke contouren met meer dan 3,5% van de kleinste oppervlakte overlappen. De 3D-daken spelen bij deze selectie geen rol.

## De databank lezen

De volledige bewerkte databank staat in [data_oost_06X2](../data_oost_06X2/). De Oude Straat is ook opgenomen als een handmatig vereenvoudigde lijn in [het uitlijnbestand](../data_urk_alignment/manifest.json). De vijf bestanden in Base64 bevatten JSON-lijsten die met zlib zijn gecomprimeerd. Elke rij begint met een typecode, gevolgd door het eerste puntenpaar en de opeenvolgende verplaatsingen in tienden van meters. De X-as loopt naar het oosten, de Z-as naar het zuiden. De eenheid is gekozen voor de opslag en zegt niets over de nauwkeurigheid van de bron. Voor de omzetting gebruikt de decoder het [lokale kaartrooster](../data_terrain_05J/manifest.json) in EPSG:3035. De losse straatlijn staat in EPSG:28992.

Vanuit de projectmap kun je met Python 3.10 of hoger zonder netwerk of extra pakketten een map met de ongecomprimeerde gegevens maken. Voor GeoJSON in WGS84 is ook pyproj nodig.

```sh
python3 tools/decode_oost.py ../kaart
python3 tools/decode_oost.py ../kaart --geojson
```

## Een nieuwe opname maken

Maak eerst een werkkopie. Een nieuwe download geeft de actuele stand van de bron weer en kan afwijken van de meegeleverde gegevens. De viewer zelf werkt volledig offline.

Met de Python-bindings van GDAL en pyproj kan de volledige bebouwing opnieuw uit de BAG worden gehaald. Het script vervangt de gebouwbestanden en het manifest. De straten en het groen blijven uit OpenStreetMap komen.

```sh
python3 tools/prepare_kern.py ../nieuwe-bag --fetch --all-bag
```

Voor een nieuwe algemene kaart met beide bronnen heb je daarnaast NumPy en Shapely 2.1 of hoger nodig. Gebruik lege mappen buiten het project. De onbewerkte XML-bestanden kunnen gegevens over kaartbewerkers bevatten. Deel alleen de afgeleide geometrie.

```sh
python3 tools/prepare_kern.py ../bag-kern --fetch
python3 tools/fetch_osm_06X2.py ../nieuwe-osm
python3 tools/osm_06X2.py ../nieuwe-osm ../bag-kern
godot --headless --path . --script res://tests/test_oost_06X2.gd
```

Controleer na een wijziging de zichtbare gebouwen, de aansluiting bij de vaart en de ligging van de toekomstige woningen. Werk ook de aantallen, versiedata en bestandscontroles van het distributiepakket bij.
