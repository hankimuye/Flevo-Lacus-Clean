# Flevo Lacus op iPhone en iPad

Flevo Lacus 1.0 gebruikt de bestaande Godot-scène met dezelfde tijdlijn en alle 48 kaartpakketten. De atlas werkt na installatie zonder internet. Deze branch bevat een ontwikkelversie voor iOS en iPadOS. Het doel is één arm64-app voor beide apparaten, vanaf systeemversie 15.0.

## Eerdere voorbeelden uit Godot 07B

De [telefoon in staande stand](docs/poc-07b/telefoon.png) toont het begin van de reis. [In liggende stand](docs/poc-07b/liggend.png) zie je de Zuiderzee in 1570. Vergelijk ook het huidige Urk op de [tablet met uitleg](docs/poc-07b/tablet.png) en de [grotere kaart](docs/poc-07b/grote-kaart.png).

Op de iPad van 1024 × 768 punten vult de kaart de hele hoogte naast de uitleg. Het kaartvak groeit van ongeveer 703 × 395 naar 728 × 646 punten, ruim 69% meer oppervlak. In het huidige Urk zie je nu meer van het Urkerbos en de dijk ten zuiden van het dorp. Met de uitleg ingeklapt is de kaart 1004 × 646 punten.

![Urk met het Urkerbos en de dijk op de iPad](docs/poc-07b/tablet.png)

Deze voorbeelden komen uit de Godot-scène op Linux, met een gesimuleerde schermindeling en één pixel per punt. Je kunt ze opnieuw maken met `godot --path . --script tests/preview_ios.gd -- --ios-preview`. Gebruik daarvoor een grafische omgeving die groot genoeg is voor de testvensters.

## Uitproberen op een toestel

1. Maak het Xcode-project met de opdrachten hieronder. Gebruik de broncode van de branch `apple-1.0`. Zie ook [de handleiding voor de App Store](APPSTORE.md).
2. Open **FlevoLacus.xcodeproj** in Xcode. Laat de naastgelegen bestanden en mappen bij elkaar.
3. Selecteer het app-target **FlevoLacus** en ga naar **Signing & Capabilities**. Kies het ontwikkelteam dat de Bundle ID `io.github.hankimuye.flevolacus` heeft geregistreerd en automatische ondertekening. Gebruik voor een eigen afgeleide app een eigen ID. Houd certificaten en profielen lokaal.
4. Sluit een iPhone of iPad aan, selecteer dat toestel als bestemming en kies **Product → Run**. Volg zo nodig de instructies van Xcode om het toestel klaar te maken voor ontwikkeling.

## Zelf bouwen vanuit de broncode

Gebruik een Mac met Xcode, de iOS SDK, Python 3.10 of hoger, de standaardeditie van [Godot 4.8 stable](https://godotengine.org/download/archive/) en de bijpassende iOS-exporttemplates. Installeer de templates via **Editor → Manage Export Templates**. Gebruik voor elke export een nieuwe of lege map buiten de broncode.

```sh
git clone --branch apple-1.0 --single-branch https://github.com/hankimuye/Flevo-Lacus-Clean.git Flevo-Lacus-Apple
cd Flevo-Lacus-Apple
python3 tools/apple_check.py --project-only
python3 tools/export_ios.py ../FlevoLacusXcode --check device
open ../FlevoLacusXcode/FlevoLacus.xcodeproj
```

Staat Godot ergens anders, stel dan vooraf `GODOT` in op het uitvoerbare bestand binnen de Mac-app. Het exportscript haalt de tijdelijke Team ID en de lege vermeldingen voor camera, microfoon en fotobibliotheek uit het Xcode-project. De atlas gebruikt die drie functies niet. Het controleert de Bundle ID, het versienummer, het buildnummer, de processorarchitectuur, de twee apparaatfamilies, de schermstanden en of het kaartpakket ongewijzigd in de app terechtkomt.

De officiële Godot 4.8-template heeft een [bekend probleem met de Apple Silicon-simulator](https://github.com/godotengine/godot/issues/126450). Het script controleert de architectuur van de bibliotheek zelf. Met een compatibele simulatorbibliotheek kan `--check both` beide builds maken. De workflow start alleen dan een tijdelijke iPhone en iPad in Simulator. De apparaatbuild is onafhankelijk van die controle.

## Bediening

- **Afspelen** en **Pauze** staan onderaan. Sleep de schuif om direct een tijdstip te kiezen. De tijd staat stil als je de atlas opent.
- Op de iPhone vult de kaart in staande stand de hele breedte. Tijdens de reis staat bij een gebeurtenis met een eigen jaartal dat jaar boven de tekst, ook als het landschap zich verder ontwikkelt. Bij **Intussen** keert het verhaal even terug naar een gebeurtenis die in dezelfde periode plaatsvond. Als je vrij door de atlas bladert, zie je het gekozen kaartjaar.
- Tik op **Periodes** om een hoofdstuk te kiezen. Met **Atlas** keer je terug naar het begin rond 200.000 v.Chr.
- Veeg horizontaal over het landschap om te draaien. Beweeg twee vingers uit elkaar om in te zoomen en naar elkaar toe om uit te zoomen. **Boven** en **Schuin** veranderen de kijkhoek.
- Draai het scherm voor uitleg naast de kaart. Kies in liggende stand **Menu → Grotere kaart** voor meer ruimte. Op de iPhone loopt het landschap dan door achter de afspeelbalk. Via **Menu → Kaart met uitleg** keer je terug.
- **Menu** bevat onder meer de hele reis, het tempo, de kijkrichting, begroeiing, dieren, bewoning en bronnen. Bij de huidige kaart van Urk kun je ook de gebouwen van 3DBAG inschakelen. Veeg omhoog om verder te lezen. Kies na **Kaarten vergelijken** de grote knop **Terug naar 3D** om bij hetzelfde jaar verder te gaan.
- De tijdlijn pauzeert zodra de app de focus verliest.

## Controle en prestaties

Voor iOS is de bovengrens op 60 beelden per seconde ingesteld. De tekst en bediening volgen de schermdichtheid. De plaatsnamen en cameraroutes gebruiken een rekenvlak van 1280 × 720. De 3D-kaart volgt de vorm van het kaartvak. Het aantal pixels blijft vrijwel gelijk. Bij historische kaarten met een beperkt bereik past de camera de uitsnede aan de beschikbare gegevens aan. De drie 3D-weergaven gebruiken een schaalfactor van 0,75 bij een korte zijde onder 600 punten en 0,875 op grotere schermen. MSAA staat daar uit. Dit verlaagt het aantal te tekenen pixels. De werkelijke beeldsnelheid en het geheugengebruik moeten op fysieke apparaten worden gemeten.

Een snelle controle op de computer kan met `godot --path . -- --ios-preview`. Dit toont de mobiele interface. De eerste opdracht hieronder test de indeling en bediening. De tweede controleert per scène of de uitleg past op een iPhone van 402 × 874 punten, staand en liggend.

```sh
godot --headless --path . --script res://tests/test_ios_viewer.gd -- --ios-preview
godot --headless --path . --script res://tests/test_ios_captions.gd -- --ios-preview --full-tour
```

Controleer op beide toestellen ook de eerste start zonder wifi, de leesbaarheid naast de camera-uitsparing, draaien tijdens afspelen, scrollen door de periodes en terugkeren uit de achtergrond. Vergelijk het ijs, de kust van 1570, Urk in 1832 en de huidige woonwijken. Let bij het huidige Urk vooral op geheugen, warmte en haperingen bij zoomen. De kleine vergelijkingskaarten behouden de oorspronkelijke bediening.
