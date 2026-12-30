# Flevo Lacus in de browser · POC-07A

Kan een leerling de volledige 3D-atlas in een browser verkennen? **De atlas start in Chrome en reageert op de camera en de tijdschuif. Op onze testcomputer gaat dat te langzaam voor gebruik in de klas.** Deze computer tekende elk beeld met de processor. Voor een oordeel over een schoollaptop of een Mac moeten we dezelfde proef met grafische versnelling herhalen.

![De kaart op een liggend telefoonscherm met Afspelen, het jaar en Atlas onder de kaart](10-liggend.png)

[Staand telefoonscherm](09-telefoon.png) · [Eerdere openingskaart in Chrome](06-home.png)

## Wat zit er in de proef?

De webversie gebruikt dezelfde Godot-scène als de [desktopversie](../../README.md). Alle 466 kaartlagen uit 48 archieven zijn gecontroleerd. Begroeiing, dieren en bewoning staan aan. De viewer leest 8.766 gebouwcontouren uit de BAG en 2.497 uit OpenStreetMap in. Welke gebouwen je ziet, hangt af van het kaartjaar en de kijkafstand.

De bestanden voor de website zijn samen 154,2 MB vóór eventuele compressie door de webserver. De atlas neemt daarvan 121,7 MB in en de WebAssembly-code 32,0 MB. De webversie haalt beide bestanden in stukken van maximaal 12 MiB op. De bouwstap controleert met SHA-256 of de stukken in de juiste volgorde precies de oorspronkelijke bestanden opleveren.

## Wat hebben we gemeten?

Chrome 158 draaide zonder venster op een Linux-testcomputer van GitHub Actions. Het tekenvlak was 1280 × 720 pixels. Godot 4.8 draaide met de Compatibility-renderer, WebAssembly en WebGL 2 op één thread. Chrome gebruikte SwiftShader voor de grafische berekeningen. We maten via een lokale webserver, zonder reistijd over het internet.

| Handeling | [Proef 3](meting-3.json) | [Proef 4](meting-4.json) |
| --- | ---: | ---: |
| Van openen tot de eerste bruikbare kaart | 36,1 s | 46,1 s |
| Laatste lokaal opgehaalde kaartbestand binnen | 1,6 s | 2,1 s |
| Openingskaart zonder bediening | 4,43 fps | 2,97 fps |
| Draaien van de regiokaart | 0,33 fps | 0,26 fps |
| Slepen over de tijdlijn | 0,29 fps | 0,23 fps |
| Langste pauze tijdens slepen over de tijdlijn | 11,6 s | 16,9 s |

Bij 0,23 beelden per seconde (fps) zie je gemiddeld pas na ruim vier seconden een nieuw beeld. De meeste opstarttijd ging voorbij nadat de bestanden al binnen waren. Alleen de download verkleinen zou het probleem op deze computer dus niet oplossen.

De [meting met de standaardexport](meting-2.json) liep tijdens het slepen over de tijdlijn tegen de tijdslimiet aan. In [proef 3](https://github.com/hankimuye/Flevo-Lacus-Clean/actions/runs/52728721976) en [proef 4](https://github.com/hankimuye/Flevo-Lacus-Clean/actions/runs/52729563881) stuurde het script respectievelijk twaalf en zes muisbewegingen per sleepactie. Daarom zijn verschillen tussen de proeven geen bewijs voor een snelheidswinst. Na de aanpassing van twee noordlabels verdwenen vier foutmeldingen bij het laden van het lettertype.

Beide keren bereikte de viewer het jaar 2027. De opname van dat beeld duurde langer dan de ingestelde grens van 45 en 65 seconden. Daardoor zijn in die proeven het draaien bij het huidige Urk en het wisselen van dakweergave in de browser niet gemeten.

[Proef 6](meting-6.json) controleerde de nieuwe bediening. Na 33,1 seconden stond de eerste kaart klaar. Chrome koos 1570 en klikte op **Atlas**. De kaart ging terug naar het begin, met dezelfde camera als bij de start en de tijdschuif op nul. De route via **Kaarten** en **Terug naar 3D** werkte ook. Daarna kreeg de tijdschuif geen toetsinvoer omdat hij de focus niet had. De test wachtte daardoor tevergeefs op het eindjaar.

In [proef 7](https://github.com/hankimuye/Flevo-Lacus-Clean/actions/runs/52733416399) kozen we het eindjaar via de jaarkeuze van de viewer. De code en de kaarten van de viewer bleven gelijk. Het openingsbeeld was identiek aan dat van proef 6. De opstarttijd verschilde wel en liep in deze twee proeven uiteen van 33,1 tot 56,9 seconden. De controle van **Atlas**, **Kaarten** en **Terug naar 3D** slaagde opnieuw.

De [meting van het huidige Urk](meting-7.json) leverde drie opeenvolgende intervallen van 16,715, 16,791 en 16,763 seconden op. De camera stond stil. Dat komt neer op **één nieuw beeld per 16,8 seconden** (0,06 fps). De opname volgde pas na de meting. Dit is een korte steekproef op de softwarematige renderer. De volgende proef hoort op een computer met grafische versnelling, met dezelfde kaarten en bediening.

Het startmoment is de derde keer dat Godot een beeld heeft getekend nadat de kaart klaarstaat. De beeldsnelheid komt uit de tijd tussen de eerste en laatste melding van Godot in elke meetperiode. Bij het slepen tellen ook de wachttijden tussen muisbewegingen en drie beelden na het loslaten mee. De cijfers geven aan hoeveel beelden Godot tijdens de handeling aflevert.

## Wat zagen we in Chrome?

De [eerdere openingskaart](01-ice.png) en de vier opnamen hieronder komen rechtstreeks uit Chrome tijdens proef 4, vóór de aanpassing van de knoppen. De overeenkomstige vijf beelden van proef 3 zijn byte voor byte gelijk.

| 5.770 v.Chr. · Vroeg Holoceen | 1570 · Zuiderzee |
| --- | --- |
| ![Rivierdalen en veen](02-holocene.png) | ![Urk en Schokland in 1570](03-kerk.png) |
| **1832 · Twee eilanden** | **1942 · De polder valt droog** |
| ![De eilanden in 1832](04-island.png) | ![Dijken en de haven van Urk](05-polder.png) |

In de regiobeelden staat het noorden links doordat de camera tijdens de test gedraaid is. Het kaartjaar 2027 heet in de atlas **Heden**. De meetgegevens lopen tot 2026. Lees ook de [kaartverantwoording en bronvermelding](../../DATA.md). De gebouwgegevens voor het oosten van Urk zijn mede afkomstig van [© OpenStreetMap-bijdragers](https://www.openstreetmap.org/copyright).

### Heden in de browser

![Urk aan het IJsselmeer met de oude kern, haven en uitbreidingswijken in Chrome](08-urk.png)

Kaartgegevens © [OpenStreetMap-bijdragers](https://www.openstreetmap.org/copyright) en BAG. In deze eerdere opname vallen de lokale schuif en het kompas deels over de bronvermelding. In 0.99.49 staat de bronvermelding in de gewone kaartweergave 58 pixels hoger.

## Bediening in 0.99.49

- **Afspelen** staat links van het jaartal. Tijdens het afspelen verandert de knop in **Pauze**. Op een vergelijkingskaart start je met **Afspelen** de 3D-weergave bij het gekozen jaar.
- Op een telefoon staat er een extra balk onder de kaart, met een grote afspeelknop, het jaartal en **Atlas**. Bij een vergelijkingskaart verandert **Atlas** in **Terug naar 3D**. Draai je telefoon voor een grotere kaart.
- In de kaartvullende weergave blijven de knoppen zichtbaar zolang de tijd stilstaat. Tik tijdens het afspelen op de kaart of beweeg de muis om de knoppen terug te halen.
- **Atlas** brengt je terug naar de openingskaart rond 200.000 v.Chr. De kaart staat stil en je kijkt weer in de oorspronkelijke richting.
- **Hele reis** start de rondleiding. Tijdens de reis kun je op **Atlas** klikken om te stoppen en naar het begin te gaan.
- **Kaarten** opent de vergelijkingskaarten. Kies **Terug naar 3D** of druk op **Esc** om bij het gekozen jaar verder te gaan. Staat er een vergelijking open, dan sluit de eerste druk op Esc die vergelijking.

De [navigatietest](../../tests/test_atlas_return_07A.gd) stuurt muisklikken en toetsaanslagen naar de huidige Godot-scène. Alle 48 controles slaagden, waaronder teruggaan vanuit 1570, de haven in 1832, de polder in 1942 en het huidige Urk.

![1570 met Terug naar 3D linksboven en Afspelen bij het jaar](11-terug-1570.png)

Bij een kaartvullend hoofdstuk ga je eerst met **Terug** of **Esc** naar de gewone bediening. De [17 controles van de hoofdstukken en tijdschuif](../../tests/test_atlas_chapters_07A.gd) slaagden op 1024 × 768 pixels. We controleerden onder meer de loodsdienst, de groei van de vloot, de woonwijken en het toekomstbeeld.

In [de desktoptest van 0.99.49](https://github.com/hankimuye/Flevo-Lacus-Clean/actions/runs/52736742139) slaagden ook de 57 controles op [afspelen en pauzeren](../../tests/test_play_07A.gd) en de 23 controles op [kaartvullende weergave](../../tests/test_presentatie_05Z.gd). Daarna is het programma op macOS, Windows en Linux zonder venster gestart.

### Afspelen op een telefoon

De [balk onder de kaart](../../tools/web_07a.html) heeft knoppen van 48 CSS-pixels hoog. De [verbinding met Godot](../../scripts/browser_controls.gd) gebruikt de bestaande tijdlijn. Daardoor houden de kaart en de telefoon dezelfde jaartelling aan, ook tijdens een fase zonder precies jaartal.

De afbeeldingen van de telefoon komen uit Chrome met gesimuleerde aanraakinvoer, bij 390 × 844 en 844 × 390 CSS-pixels. Ze tonen de volledige webexport. De kaarttekst is in portretstand klein. Liggend krijgt de kaart meer ruimte. De opnamen zeggen niets over de prestaties van Safari op een iPhone.

Bij de eerste proef las de telefoonbalk de datum uit voordat de kaart naar het volgende beeld ging. De balk liep daardoor één beeld achter. De [test in Godot](../../tests/test_browser_controls_07A.gd) liet dat verschil zien. Nadat we de volgorde hebben aangepast, slaagden alle 43 controles. De test vergelijkt onder meer twaalf opeenvolgende beelden en controleert of **Terug naar 3D** het gekozen jaar behoudt.

In [de afsluitende browserproef](https://github.com/hankimuye/Flevo-Lacus-Clean/actions/runs/52738894318) werkte **Afspelen** in beide schermstanden. In [de telefoonmeting](meting-10-telefoon.json) kwam het jaartal op de balk in alle elf gecontroleerde beelden overeen met dat in Godot. Bij [de muisbediening](meting-10.json) keerde **Terug naar 3D** vanuit de vergelijkingskaart van 1570 terug naar hetzelfde jaar. Beide proeven eindigden bij de stilstaande openingskaart.

## De proef herhalen

Installeer Godot 4.8 stable met bijbehorende exporttemplates, Git en Python 3.10 of hoger. Voer dit uit in een lege werkmap. De laatste opdracht start een lokale webserver.

```sh
git clone --branch poc-07a-web https://github.com/hankimuye/Flevo-Lacus-Clean.git
cd Flevo-Lacus-Clean
python3 tools/map_packs.py check
godot --headless --path . --import
mkdir -p ../web
godot --headless --path . --export-release "Web 07A" ../web/index.html
git rev-parse HEAD > ../web/revision.txt
for f in LICENSE NOTICE.md DATA.md notices/Godot.txt data_oost_06X2/LICENSE.md data_urk_alignment/LICENSE.md
do
  mkdir -p "../web/$(dirname "$f")"
  cp "$f" "../web/$f"
done
python3 tools/web_static.py ../web ../preview
python3 tools/web_meter.py ../preview
python3 -m http.server 8080 --bind 127.0.0.1 --directory ../preview
```

Open [de lokale atlas](http://127.0.0.1:8080/) of [de atlas met prestatiemeter](http://127.0.0.1:8080/meten.html). De meter toont de opstarttijd, de gemiddelde beeldsnelheid sinds de start van de meting en de langste pauze tussen twee beelden. Kies **Meet opnieuw** vóór elke handeling. De meting begint opnieuw zodra je naar een ander tabblad en weer teruggaat. De meter verstuurt geen meetgegevens.

Draai de kaart met de muis en sleep de tijdschuif. Kies **Heden · Heel Urk** en probeer met **B** de gedetailleerde daken. Klik op **Atlas** om terug te keren naar het begin. De toetsen **Home** en **End** werken als de tijdschuif de focus heeft. Noteer browser, schermgrootte en grafische chip. Let vooral op de tijd tussen een muisbeweging en de reactie van de kaart.

De [automatische proef](../../.github/workflows/web-07a.yml) gebruikt [Playwright](../../tools/benchmark_web.cjs) met softwarematige weergave om deze testomgeving te reproduceren. De [meetfunctie](../../scripts/browser_probe.gd) is alleen actief met `?probe=1`. De prestatiemeter bewaart de metingen alleen in de geopende pagina. De automatische test schrijft de resultaten naar bestanden voor GitHub Actions. Het script leest de camera en de schuif na elk getekend beeld uit. Voor de vier historische opnamen kiest het script rechtstreeks een jaar in Godot. Bij de brede proef bedient het de camera en de tijdschuif met de muis en gebruikt het de toets **End** om het heden te kiezen.

Op de branch `poc-07a-web` draait de workflow bij relevante wijzigingen standaard de brede proef. Met `[atlas]` in het commitbericht kiest de workflow de kortere navigatieproef. Met `[play]` test de workflow eerst de aanraakknoppen in Chrome en daarna de muisbediening. De opties voor het browserprogramma zijn respectievelijk `--phone` en `--play`. Lokaal kun je de navigatie in Godot testen met `godot --headless --path . --script tests/test_atlas_return_07A.gd`.
