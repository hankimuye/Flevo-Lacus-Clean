# Flevo Lacus · kaartgegevens en bronnen

De kaart combineert metingen, historische kaarten en reconstructies. Wie de tijd verschuift, ziet ook berekende tussenbeelden. Het tempo waarmee een kust verdwijnt of een eiland ontstaat, is vaak een keuze van de makers. Inzoomen maakt de bron zelf niet nauwkeuriger.

## Gegevens hergebruiken

De software en de gegevens hebben elk hun eigen voorwaarden. De tabel geeft aan welke bronvermelding bij welke laag hoort. Bij een kaart uit verschillende bronnen blijven de voorwaarden van de betrokken lagen gelden. Neem bij hergebruik de bron, maker en licentieverwijzing over en vermeld wat je zelf hebt veranderd.

| Onderdeel | Voorwaarden |
| --- | --- |
| Klimaatmodel van Krapp, digitale kaarten van de RCE uit 2021, AHN5 en AHN6, TOP10NL en 3DBAG | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/deed.nl) met de bronvermeldingen hieronder |
| Bewerkte historische lagen, waaronder de ijsgrens van het Saalien, de middeleeuwse reconstructies en de digitale overtrek van Urk in 1832 | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/deed.nl) voor de hier beschreven bewerkingen, op grond van de door de projecteigenaar bevestigde toestemming |
| IJsgrenzen uit DATED-1 | [CC BY 3.0 Unported](https://creativecommons.org/licenses/by/3.0/) |
| Bewerkte OpenStreetMap-databank | [Open Database License 1.0](https://opendatacommons.org/licenses/odbl/1-0/) |
| AHN1 en AHN2 | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) |
| BAG | [Public Domain Mark 1.0](https://creativecommons.org/publicdomain/mark/1.0/) |
| Natural Earth | [Publiek domein](https://www.naturalearthdata.com/about/terms-of-use/) |

De toestemming voor de historische bewerkingen betreft de gegevens die Flevo Lacus verspreidt. Voor het overnemen van een oorspronkelijke scan, afbeelding, publicatie of volledige brondatabank gelden de voorwaarden van de betreffende maker of aanbieder. De makers van de bronnen zijn niet verantwoordelijk voor de interpretaties in deze viewer.

De viewer leest de grotere kaartlagen automatisch uit de ZIP-bestanden in [maps](maps/). De bijbehorende gegevens over ligging, schaal en herkomst staan in de mappen met dezelfde naam. JSON en Base64-bestanden kun je direct uit die mappen lezen.

## OpenStreetMap

[© OpenStreetMap contributors](https://www.openstreetmap.org/copyright) · [Open Database License 1.0](https://opendatacommons.org/licenses/odbl/1-0/).

De standaardkaart combineert **8.766 gebouwcontouren** uit de BAG voor de dorpskern en omgeving met **2.497 contouren** uit OpenStreetMap voor het oosten. Ook schuren en bedrijfspanden tellen mee. De bewerkte combinatie staat onder de ODbL 1.0. De oorspronkelijke BAG blijft beschikbaar onder haar eigen voorwaarden.

Met **B** schakel je over naar een afzonderlijke kaart met gedetailleerde daken uit 3DBAG. De gebouwcontouren van OpenStreetMap verdwijnen dan. De straten en het groen blijven zichtbaar. De [voorwaarden van 3DBAG](#gebouwen-en-daken) gelden voor het gedetailleerde gebouwenmodel.

De bewerkte gegevens zijn vrij te downloaden via [Flevo Lacus Clean](https://github.com/hankimuye/Flevo-Lacus-Clean). Gebruik voor een bepaalde versie de bestanden uit dezelfde revisie als de viewer. De gegevens zijn ook zonder de app te lezen.

- De gegevens voor de oostelijke wijken, straten, fietspaden, groen, sportvelden en geplande wegdelen staan in [data_oost_06X2](data_oost_06X2/). De OpenStreetMap-selectie van 30 december 2026 bestaat uit negen uitsneden. De contouren voor de kern in `kern.b64` komen uit de BAG-selectie van 22 december 2026. Het [manifest](data_oost_06X2/manifest.json) vermeldt de aanvragen, datums, bestandsindeling en controlegetallen. Geometrieën zijn geselecteerd, naar lokale kaartcoördinaten omgerekend en als opeenvolgende verplaatsingen opgeslagen. De rekenstap van een decimeter zegt niets over de meetnauwkeurigheid.
- De vereenvoudigde lijn van de **Oude Straat** staat onder `modern_road` in [het manifest van de vergelijkingskaart](data_urk_alignment/manifest.json). De lijn is op 27 december 2026 van de kaart afgelezen en afgerond op vijf meter. De overige onderdelen van die vergelijking komen uit BAG en TOP10NL. Zie [de bronvermelding per onderdeel](data_urk_alignment/LICENSE.md).
- Met [de omzetter](tools/decode_oost.py) kun je de kaartgegevens als GeoJSON lezen. De [toelichting bij de oostelijke wijken](design/Oost_06X2.md) beschrijft de selectie en het onderscheid tussen bebouwing, groen en wegen. Het [Urkerdwarspad](https://www.openstreetmap.org/way/6545020) diende ook als vergelijkingspunt voor de mogelijke [Spuiweg](https://www.flevoland.nl/wat-doen-we/flevowegen-vlot-en-veilig-door-flevoland/projecten/spuiweg).

Vermeld bij openbaar gebruik van een kaart op basis van OpenStreetMap de bijdragers en maak de licentie vindbaar. Bij openbaar gebruik van een bewerkte databank of van een kaart daaruit geldt ook de verplichting de bewerkte databank of de vereiste wijzigingen in machineleesbare vorm aan te bieden. Zie [ODbL, artikelen 4.2–4.7](https://opendatacommons.org/licenses/odbl/1-0/) en de [richtlijnen voor bronvermelding](https://osmfoundation.org/wiki/Licence/Attribution_Guidelines).

## Urk van nu

### Gebouwen en daken

[© 3DBAG by tudelft3d and 3DGI](https://docs.3dbag.nl/en/copyright/) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Het [gedetailleerde model](data_urban_05J/manifest.json) gebruikt onder meer dakvlakken uit de [3DBAG-download](https://3dbag.nl/en/download) van versie `v2025.09.03`. De makers van Flevo Lacus selecteerden hoogten en daken, koppelden ze aan gebouwcontouren en vereenvoudigden de geometrie. De opnamen dateren uit verschillende jaren. Zie ook R. Peters, B. Dukai, S. Vitalis, J. van Liempt en J. Stoter (2022), [*Automated 3D reconstruction of LoD2 and LoD1 models for all 10 million buildings of the Netherlands*](https://doi.org/10.14358/PERS.21-00032R2).

De [Basisregistratie Adressen en Gebouwen](https://api.pdok.nl/kadaster/bag/ogc/v2) van het Kadaster via PDOK draagt de [Public Domain Mark 1.0](https://creativecommons.org/publicdomain/mark/1.0/). De selectie van december 2026 levert omtrekken en bouwjaren. De nog bestaande bebouwing helpt de groei van wijken zichtbaar te maken. Een gebouw dat vóór de inventarisatie verdween, kan in zo’n terugblik ontbreken. Voor de oostelijke aanvulling gelden ook de [voorwaarden van de bewerkte kaartdatabank](#openstreetmap).

### Water, wegen, bos en hoogte

**CC-BY Kadaster 2026** · [Basisregistratie Topografie, TOP10NL via PDOK](https://api.pdok.nl/kadaster/brt-top10nl/ogc/v1?f=html) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) · [Bronvermelding volgens het Kadaster](https://www.kadaster.nl/-/wat-zijn-de-gebruiksvoorwaarden-van-de-brt-). De viewer gebruikt de watergrenzen uit de inventarisatie van 4 november 2026 en selecties uit december 2026 voor onder meer de A6 en het Urkerbos. De lijnen en vlakken zijn omgerekend, vereenvoudigd en deels naar een raster overgezet. De historische aanlegjaren volgen uit afzonderlijk bronnenonderzoek.

De waterschappen, provincies en Rijkswaterstaat verzorgen het [Actueel Hoogtebestand Nederland](https://www.ahn.nl/dataroom). Volgens de [voorwaarden per editie](https://basisdata.nl/hwh-ahn/AUX/bladwijzer/index.html) vallen AHN1 en AHN2 onder [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) en AHN5 en AHN6 onder [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). De viewer combineert gefilterde hoogtemetingen met de watergrenzen en vergroot plaatselijk het hoogteverschil om de keileembult zichtbaar te maken.

## IJstijden en Noordzee

- **Reliëf van Noordwest-Europa.** National Geophysical Data Center (1993), [*5-minute Gridded Global Relief Data (ETOPO5)*](https://doi.org/10.7289/V5D798BF), NOAA. Het [bewerkte raster](data_hoogte_07C/europa.json) geeft de ligging van grote heuvel- en berggebieden aan de hand van moderne hoogten. De verticale schaal is overdreven. De hoogten veranderen de gereconstrueerde kusten en ijsgrenzen niet. De [bewerking](tools/hoogte_07C.py) gebruikt het bestaande kaartvlak in EPSG:3035.
- **Saalien.** C.L. Batchelor, M. Margold, M. Krapp, D.K. Murton, A.S. Dalton, P.L. Gibbard, C.R. Stokes, J.B. Murton en A. Manica (2019), [*The configuration of Northern Hemisphere ice sheets through the Quaternary*](https://doi.org/10.1038/s41467-019-11601-2). De ijsgrens uit `MIS6_best_estimate.shp` van de [OSF-verzameling](https://doi.org/10.17605/OSF.IO/7JEN3) is omgerekend en in een raster gezet. De verstrekte bewerking valt volgens de bevestigde toestemming onder [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). De uiterste ijsrand bundelt aanwijzingen uit een lange periode. De verschillende delen van die rand kunnen op verschillende momenten zijn bereikt.
- **Klimaat en begroeiing.** M. Krapp, R.M. Beyer, S.L. Edmundson, P.J. Valdes en A. Manica (2021), [*A statistics-based reconstruction of high-resolution global terrestrial climate for the last 800,000 years*](https://doi.org/10.1038/s41597-021-01009-3). [Modelgegevens, OSF](https://doi.org/10.17605/OSF.IO/8N43X) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). De selectie voor Noordwest-Europa bevat onder meer land, water en vegetatieklassen. Voor de animatie zijn de klassen samengevoegd en de tussenbeelden berekend.
- **Weichselien.** A.L.C. Hughes, R. Gyllencreutz, Ø.S. Lohne, J. Mangerud en J.I. Svendsen (2015), [*DATED-1. Compilation of dates and time-slice reconstruction of the build-up and retreat of the last Eurasian (British-Irish, Scandinavian, Svalbard-Barents-Kara Seas) Ice Sheets 40–10 ka*](https://doi.org/10.1594/PANGAEA.848117). Department of Earth Science, University of Bergen and Bjerknes Centre for Climate Research, PANGAEA · [CC BY 3.0 Unported](https://creativecommons.org/licenses/by/3.0/). Uit de reeks tussen 25.000 en 11.000 jaar voor 1950 zijn de meest waarschijnlijke ijsgrenzen gekozen. De vormen zijn omgerekend en de overgangen berekend.
- **Kustlijn ter vergelijking.** [Natural Earth](https://www.naturalearthdata.com/about/terms-of-use/), publiek domein. De huidige kustlijn van de overzichtskaart komt uit de reeks op schaal 1 op 50 miljoen. Die lijn dient als oriëntatie bij de verschuivende kust van de Noordzee.

## Van het veenland naar de Zuiderzee

**Nederland in het Holoceen.** P. Vos, M. van der Meulen, H. Weerts en J. Bazelmans (2018), *Atlas van Nederland in het Holoceen. Landschap en bewoning vanaf de laatste ijstijd tot nu*, Amsterdam, Prometheus. [Digitale kaarten](https://www.cultureelerfgoed.nl/onderwerpen/b/bronnen-en-kaarten/overzicht/paleogeografische-kaarten) van de Rijksdienst voor het Cultureel Erfgoed (RCE), TNO en Deltares, GIS-versie 2021 · [Nationaal Georegister](https://nationaalgeoregister.nl/geonetwork/srv/dut/catalog.search#/metadata/c63138f8-775a-4ca2-907c-31f44bd2abf4) · [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). Voor de viewer is de uitsnede omgerekend, op een raster geplaatst en voorzien van een vereenvoudigde legenda. De oorspronkelijke kaarten geven de grote lijnen van het landschap op landelijke schaal.

**Middeleeuwse veeneilanden.** De kaarten voor 900, 1100, 1400 en 1600 combineren de landelijke ondergrond met regionale reconstructies. Voor de eerste twee kaarten verwijst het project naar hoofdstuk 2, figuren 2.9 en 2.10, van Y.T. van Popta (2020), [*When the Shore becomes the Sea*](https://doi.org/10.33612/diss.135931299), Rijksuniversiteit Groningen. Voor de reeks als geheel zie ook Y.T. van Popta, K.M. Cohen, P.C. Vos en T. Spek (2020), [*Reconstructing medieval eroded landscapes of the north-eastern Zuyder Zee*](https://doi.org/10.1080/01433768.2020.1835180), *Landscape History* 41(2), 27–56, figuren 7–10. De regionale vlakken zijn passend gemaakt op de ondergrond. Aan de randen lopen de kaarten geleidelijk in elkaar over. De bevestigde toestemming voor [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) betreft de bewerkte kaartlagen.

**De oude kerk en Espelo.** De viewer volgt de richting van de Oude Straat voorbij de huidige kust. Dat is één mogelijke plaats voor de oude kerk. Vergelijk de [Beleidsnota Archeologie Urk](https://lokaleregelgeving.overheid.nl/CVDR413313/1), [A. Post (2019), *Het territorium Urk*, p. 7](https://dorpshistorie.nl/Sudergo-Urk-Emelweerd-Kuinreomstreeks1100-1200.pdf#page=7), [K. Post en B. van Geel (2024)](https://dare.uva.nl/id/7e0a1a69-dc9f-4d7f-9d2e-04469e0b0cbb) en [Stichting Urker Uitgaven](https://www.urkeruitgaven.nl/kort-historisch/keuls-baggerwerk-bij-urk/). Zie ook [Lucia de Vries over Espelo](https://luciadevries.nl/2022/09/16/het-mysterie-espelo/).

## Het eiland, de haven en de dijken

- **Zeventiende eeuw.** RCE, [*Het Nederland van Blaeu*](https://data.europa.eu/data/datasets/d5ffa3b1-ec20-44a9-aa21-e7cea0252591?locale=nl), laag `nl_1650_landschap`. De reeks draagt het kaartjaar 1652. Voor Urk steunt zij vooral op Cornelis Koel (1668), met aanvullingen van Vos (2019) en Dou (1729). De vlakken zijn vereenvoudigd en op een raster van tien meter gezet. De verstrekte bewerking valt volgens de bevestigde toestemming onder [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
- **Het dorp in 1832.** [RCE, Beeldbank](https://beeldbank.cultureelerfgoed.nl/), kadastraal minuutplan Urk, sectie A, blad 01, `MIN07117A01`. Het project Urk 1832 leverde de digitale overtrek, versie 2, met handmatige correcties. Flevo Lacus plaatste de [158 grondvlakken](data_urk_05N/kern.json) in het eigen kaartstelsel met het Kerkje aan de Zee als herkenningspunt. Eén grondvlak kan meer dan één woning omvatten. Voor deze bewerkte overtrek is [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) bevestigd.
- **Kust en dorpsgroei.** Kadaster, historische topografie via Esri Nederland, [1850](https://www.arcgis.com/home/item.html?id=f4ac7960b26e4532b3291180be337c32), [1924](https://www.arcgis.com/home/item.html?id=94cd3bb2b3bf45d4b0141563acf9daee) en [1933](https://www.arcgis.com/home/item.html?id=88e16388c3a949f78f912844cdc108a9). De vereenvoudigde oeverlijnen zijn omgezet in afstanden tot de kust. De lijn van 1924 helpt je het oude eiland in het huidige dorp terug te vinden.
- **Zuiderzeewerken.** Rijkswaterstaat, Dienst der Zuiderzeewerken, [werkkaart](https://open.rijkswaterstaat.nl/publish/pages/172514/1939_kaart_blad_ii_2_.pdf), [Knardijk, 29 juni 1957](https://open.rijkswaterstaat.nl/@167213/driemaandelijksch-bericht-betreffende-2/) en [Ketelbrug](https://open.rijkswaterstaat.nl/publish/pages/162634/1970_2_.pdf#page=18). Kadaster via Esri Nederland, [Ramspol, 1955](https://www.arcgis.com/home/item.html?id=5e4171bff227457a8e14203eb3004d6f) en [Houtribdijk, 1989](https://tiles.arcgis.com/tiles/nSZVuSZjHpEZZbRo/arcgis/rest/services/Historische_tijdreis_1989/MapServer). De viewer tekent de vereenvoudigde tracés en de opeenvolgende bouwfasen. Voor de originele afbeeldingen gelden de [voorwaarden van Rijkswaterstaat](https://open.rijkswaterstaat.nl/copyright/) en de desbetreffende kaartdiensten.

## Verder lezen

De [Canon van Urk](https://www.urkeruitgaven.nl/canon/) van Stichting Urker Uitgaven geeft achtergrond bij de afgebeelde gebeurtenissen. Lees bijvoorbeeld over [de visserij](https://www.urkeruitgaven.nl/canon/vangen-verwerken-en-verkopen/), [de havens](https://www.urkeruitgaven.nl/canon/een-haven-als-rustpunt/) en [gezondheid en voorzieningen](https://www.urkeruitgaven.nl/canon/gezondheid-gerief-en-kennis/). Het toekomstbeeld laat één mogelijke uitwerking van onder meer de [Omgevingsvisie Urk](https://lokaleregelgeving.overheid.nl/CVDR775586/1) zien.

Sommige technische bestanden verwijzen naar de bronbestanden en werknotities waarmee een kaartlaag ooit is berekend. Die verwijzingen beschrijven de herkomst. De viewer gebruikt de verwerkte gegevens uit deze uitgave. De bronvermeldingen en voorwaarden voor deze uitgave staan op deze pagina.
