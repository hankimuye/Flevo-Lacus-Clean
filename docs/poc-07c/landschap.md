# Het landschap tijdens de reis

## Wat op de kaart te zien is

Op de overzichtskaart zijn de heuvels van Wales, het Schotse Hoogland, Zuid-Noorwegen, de Ardennen en de Harz herkenbaar aan hun hoogte en schaduw. De kaart laat het verschil met het lage Noordzeebekken zien. De ligging van die grote hoogten is gebaseerd op het huidige landschap. Hoe hoog elke helling in de ijstijd precies was, weten we hier niet.

Waar de landijskap eindigde, kon de bodem nog altijd bevroren zijn. In de koudste tijd leken delen van de vlakte op een poolwoestijn. Op gunstiger plekken konden lage planten groeien. Toen het warmer werd, breidde de begroeiing zich uit. De tekens voor gras en andere lage planten worden dan talrijker en in warmere fasen zie je weer bomen. De schaarse plukjes op de kaart zijn een illustratie. Hun aantal zegt niets over het werkelijke aantal planten per vierkante kilometer.

| Bij benadering | Wat de kijker ziet |
| --- | --- |
| 41.000 v.Chr. | De camera volgt vier mammoeten en drie rendieren op het drooggevallen land tussen Engeland en Nederland. |
| 32.000 v.Chr. | Rendieren verschijnen opnieuw op de Noordzeevlakte. De eerdere scène was één moment uit een veel langere geschiedenis. |
| 20.000 v.Chr. | Veel kale bodem en plaatselijk lage begroeiing. De koudste kaart toont geen grote kuddes. |
| 12.500 en 10.250 v.Chr. | Twee voorbeelden van rendieren in het open laagland van Noordoost-Nederland en omgeving. Tussendoor breidt het bos zich uit. |
| 7.000 v.Chr. | Drie jagers en verzamelaars bij een vuur. Er ligt vuursteen op de grond en iemand draagt een mand. De plek dient als voorbeeld van een tijdelijke halte. |
| 5.900 v.Chr. | De bestaande aparte scène op het rivierduin bij het latere Urk. |

Een dier dat uit beeld verdwijnt, is daarmee niet uitgestorven. De dieren zijn op de kaart uitvergroot. De getoonde groepen en hun onderlinge afstanden zijn gekozen om ze te kunnen herkennen. Vindplaatsen en trekroutes zijn niet uit deze posities af te leiden. Dat geldt ook voor de plek van het vroege kamp. Vondsten bij de Hoge Vaart en Swifterbant laten zien hoe jagers en verzamelaars in deze streek leefden. De scène rond 7.000 v.Chr. is een voorbeeld uit de middensteentijd. De klokbekers bij Schokland horen duizenden jaren later in de reis.

## Bronnen en grenzen

- Het [hoogtemodel ETOPO5 van NOAA](https://doi.org/10.7289/V5D798BF) van het Amerikaanse National Geophysical Data Center (1993) geeft globale hoogteverschillen. Het is een oudere uitgave met rasterstappen van vijf boogminuten. De [catalogus van NOAA](https://www.ncei.noaa.gov/products/etopo-global-relief-model) beschrijft de verschillende edities. De kleine terreinverschillen van Urk zijn met andere gegevens uitgewerkt.
- [Busschers e.a. (2025), *Quaternary*](https://publications.tno.nl/publication/34644136/bRnOfbxb/busschers-2025-quaternary.pdf), hoofdstuk 10, bespreekt de mammoetsteppe, de overgang naar poolwoestijn en de terugkeer van toendra en bos. De ruimtelijke verdeling gebruikt de [bestaande klimaatgegevens van Krapp e.a.](https://doi.org/10.1038/s41597-021-01009-3). De symbolen geven typen begroeiing weer. Voor onbekende cellen worden geen planten verzonnen.
- [Glimmerveen, Mol en Van der Plicht (2006)](https://doi.org/10.1016/j.quaint.2005.03.021) vonden rendierbotten van uiteenlopende ouderdom op de Noordzeebodem. Hun tabel 1 geeft ongekalibreerde koolstofdateringen. De speeldata zijn afgeronde illustratiemomenten, geen omrekening van één bot naar een kalenderjaar.
- [Peeters en Momber (2014)](https://doi.org/10.1017/njg.2014.3) beschrijven het laagland na het laatste ijsmaximum. Voor Noordzeevondsten van rendieren uit het laatglaciaal is het bewijs beperkt. Daarom staan de dieren in de jongste scènes verder oostelijk. [Sommer e.a. (2014)](https://doi.org/10.1111/jbi.12193) geven de bredere Europese context.
- De [Canon van Almere](https://canonvanalmere.nl/prehistorie) beschrijft haarden en vuursteenbewerking bij de Hoge Vaart vanaf ongeveer 6.700 v.Chr. [Swifterbantcultuur](https://www.swifterbantcultuur.nl/maatschappelijke-relaties-intern/) bespreekt sporen van jagers en verzamelaars vanaf circa 6.600 v.Chr. bij Swifterbant. Geen van beide bronnen bewijst dat op de getekende plek in 7.000 v.Chr. mensen kampeerden.

## Verwerking en controle

Het meegeleverde [raster](../../data_hoogte_07C/europa.json) en het [verwerkingsscript](../../tools/hoogte_07C.py) gebruiken het bestaande kaartvlak in EPSG:3035. Het script controleert het [bronbestand bij NCAR](https://github.com/NCAR/geocat-datafiles/blob/ad7bedcc2a14a37f08da1a5ce3f0859ad9e51023/binary_files/ETOPO5.DAT) op zijn SHA-256-waarde. Wie het raster opnieuw wil maken, heeft Python met NumPy, SciPy en pyproj nodig.

```sh
python3 tools/hoogte_07C.py /pad/naar/ETOPO5.DAT
```

De omzetting laat hoogten onder 50 meter weg en verzacht de hogere vormen. Rond Urk blijft het eigen reliëf leidend. Het nieuwe raster bevat relatieve hoogte en schaduw uit het noordwesten. Hoogten zijn verticaal overdreven voor de overzichtskaart. De twee kanalen delen een bestaande textuur met de begroeiing en de stuwwallen. Het hoogtemodel verandert geen kust, ijsgrens of waterstand. Bodem en planten gebruiken dezelfde hoogteberekening. Ook met Begroeiing uit blijven de heuvels zichtbaar.

De [controle voor 07C](../../tests/test_prehistorie_07C.gd) vergelijkt onder meer de ligging van hoogten en laagland, de stand van de ijsrand, de afstand tot water en de projectie van de jagers. De controle van de textuur op de grafische kaart draait alleen met een beeldscherm.

```sh
godot --headless --path . --script tests/test_prehistorie_07C.gd
```
