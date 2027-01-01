extends RefCounted
## De kaart en de atlas delen dit paneel. Zie DATA.md voor de volledige bronvermelding.
const CREDIT_TEXT := """[b]Flevo Lacus · Urk door de tijd[/b]
[url=https://github.com/hankimuye/Flevo-Lacus-Clean/blob/apple-1.0/PRIVACY.md]Privacyverklaring[/url] · [url=https://github.com/hankimuye/Flevo-Lacus-Clean/blob/apple-1.0/SUPPORT.md]Hulp en contact[/url] · klaas@barends.eu
De atlas werkt offline. De app volgt je niet. Een link opent een externe website.

[url=https://github.com/hankimuye/Flevo-Lacus-Clean/blob/apple-1.0/DATA.md]Bronnen, kaartbestanden en hergebruik[/url] · Kaartlagen bewerkt voor de animatie.

[b]Urk van nu[/b]
[url=https://www.openstreetmap.org/copyright]© OpenStreetMap contributors[/url] · [url=https://opendatacommons.org/licenses/odbl/1-0/]ODbL 1.0[/url]
Oude Straat, wegen, groen, gebouwen in het oosten en geplande wegdelen · [url=https://github.com/hankimuye/Flevo-Lacus-Clean/blob/apple-1.0/DATA.md#openstreetmap]Kaartgegevens[/url]
[url=https://docs.3dbag.nl/en/copyright/]© 3DBAG by tudelft3d and 3DGI[/url] · Hoogten en daken · [url=https://creativecommons.org/licenses/by/4.0/]CC BY 4.0[/url]
[url=https://api.pdok.nl/kadaster/brt-top10nl/ogc/v1?f=html]TOP10NL[/url] · CC-BY Kadaster 2026 · [url=https://creativecommons.org/licenses/by/4.0/]CC BY 4.0[/url]
[url=https://api.pdok.nl/kadaster/bag/ogc/v2]BAG, Kadaster en PDOK[/url] · [url=https://creativecommons.org/publicdomain/mark/1.0/]Public Domain Mark 1.0[/url]
[url=https://basisdata.nl/hwh-ahn/AUX/bladwijzer/index.html]Actueel Hoogtebestand Nederland[/url] · Waterschappen, provincies en Rijkswaterstaat
AHN1 en AHN2 · [url=https://creativecommons.org/publicdomain/zero/1.0/]CC0 1.0[/url] · AHN5 en AHN6 · [url=https://creativecommons.org/licenses/by/4.0/]CC BY 4.0[/url]

[b]IJstijden en Noordzee[/b]
Batchelor e.a. (2019) · [url=https://doi.org/10.17605/OSF.IO/7JEN3]IJsgrens van het Saalien[/url] · Bewerking [url=https://creativecommons.org/licenses/by/4.0/]CC BY 4.0[/url]
Krapp e.a. (2021) · [url=https://doi.org/10.17605/OSF.IO/8N43X]Klimaat en begroeiing[/url] · [url=https://creativecommons.org/licenses/by/4.0/]CC BY 4.0[/url]
Hughes e.a. (2015) · [url=https://doi.org/10.1594/PANGAEA.848117]DATED-1[/url] · [url=https://creativecommons.org/licenses/by/3.0/]CC BY 3.0[/url]
[url=https://www.naturalearthdata.com/about/terms-of-use/]Natural Earth[/url] · Kust van nu · publiek domein

[b]Van het veenland naar de Zuiderzee[/b]
Vos, Van der Meulen, Weerts en Bazelmans (2018) · [url=https://www.cultureelerfgoed.nl/onderwerpen/b/bronnen-en-kaarten/overzicht/paleogeografische-kaarten]Atlas van Nederland in het Holoceen[/url]
RCE, TNO en Deltares · GIS 2021 · [url=https://creativecommons.org/licenses/by/4.0/]CC BY 4.0[/url]
[url=https://doi.org/10.33612/diss.135931299]Y.T. van Popta (2020)[/url] · [url=https://doi.org/10.1080/01433768.2020.1835180]Van Popta, Cohen, Vos en Spek (2020)[/url]
Bewerkte kaarten rond 900, 1100, 1400 en 1600 · [url=https://creativecommons.org/licenses/by/4.0/]CC BY 4.0[/url]

[b]Urk en Espelo[/b]
RCE · [url=https://data.europa.eu/data/datasets/d5ffa3b1-ec20-44a9-aa21-e7cea0252591?locale=nl]Het Nederland van Blaeu[/url] · Urk naar Cornelis Koel (1668) · Bewerking [url=https://creativecommons.org/licenses/by/4.0/]CC BY 4.0[/url]
[url=https://beeldbank.cultureelerfgoed.nl/]RCE, minuutplan MIN07117A01[/url] · Dorpskern in 1832 · Digitale overtrek [url=https://creativecommons.org/licenses/by/4.0/]CC BY 4.0[/url]
[url=https://lokaleregelgeving.overheid.nl/CVDR413313/1]Gemeente Urk[/url] · [url=https://www.urkeruitgaven.nl/canon/het-huys-te-urck/]Stichting Urker Uitgaven[/url] · [url=https://dare.uva.nl/id/7e0a1a69-dc9f-4d7f-9d2e-04469e0b0cbb]K. Post en B. van Geel (2024)[/url] · [url=https://dorpshistorie.nl/Sudergo-Urk-Emelweerd-Kuinreomstreeks1100-1200.pdf#page=7]A. Post (2019)[/url]

[b]De gewesten en de heren van Urk[/b]
[url=https://pure.knaw.nl/ws/files/466632/Slag_bij_Staveren_PvH.pdf#page=5]J.A. Mol · Friese gouwen[/url] · [url=https://www.nationaalarchief.nl/onderzoeken/archief/3.19.55/beschrijving/context]Nationaal Archief · Urk en Emmeloord[/url]
[url=https://www.urkeruitgaven.nl/kort-historisch/recht-op-urk/]Stichting Urker Uitgaven · Recht op Urk[/url] · [url=https://github.com/hankimuye/Flevo-Lacus-Clean/blob/poc-07c-chronology/docs/poc-07c/gewesten.md]Toelichting bij de kaarten en verhalen[/url]

[b]Dijken, polders en bruggen[/b]
Rijkswaterstaat · [url=https://open.rijkswaterstaat.nl/publish/pages/172514/1939_kaart_blad_ii_2_.pdf]Dienst der Zuiderzeewerken[/url] · [url=https://open.rijkswaterstaat.nl/@167213/driemaandelijksch-bericht-betreffende-2/]Knardijk (1957)[/url] · [url=https://open.rijkswaterstaat.nl/publish/pages/162634/1970_2_.pdf#page=18]Ketelbrug[/url]
Kadaster via Esri Nederland · [url=https://www.arcgis.com/home/item.html?id=94cd3bb2b3bf45d4b0141563acf9daee]Eilandkust (1924)[/url] · [url=https://www.arcgis.com/home/item.html?id=5e4171bff227457a8e14203eb3004d6f]Ramspol (1955)[/url] · [url=https://tiles.arcgis.com/tiles/nSZVuSZjHpEZZbRo/arcgis/rest/services/Historische_tijdreis_1989/MapServer]Houtribdijk (1989)[/url]

[b]Software[/b]
[url=https://github.com/hankimuye/Flevo-Lacus-Clean/blob/apple-1.0/LICENSE]Broncode · GPL versie 3[/url] · [url=https://godotengine.org/license/]Godot Engine · MIT[/url]"""

## Alleen bekende bronlinks uit de tekst hierboven openen.
static func is_credit_link(target:String)->bool:
	return target.begins_with("https://") and CREDIT_TEXT.contains("[url="+target+"]")
