# Flevo Lacus · Urk door de tijd

Verken het veranderende landschap rond Urk in een interactieve 3D-atlas. Volg de landijskap, de vorming van de Zuiderzee, het verdwijnen van het veen, het eiland en de aanleg van de Noordoostpolder. De reis begint rond 200.000 v.Chr. en eindigt bij het huidige Urk. Daarna kun je een mogelijk toekomstbeeld tot 2040 bekijken.

**Desktopversie 0.99.50 · Openbare test** · Godot 4.8 stable · Nederlandstalig · Werkt offline

## Testen zonder Godot

[Download Flevo Lacus 0.99.50](https://github.com/hankimuye/Flevo-Lacus-Clean/releases/tag/v0.99.50-test.3) of kies je computer hieronder. De kaarten zitten in de download. Je kunt de atlas daarna zonder internet gebruiken.

| Computer | Download | Eerste keer starten |
| --- | --- | --- |
| Mac met Apple Silicon of Intel | [macOS · ZIP](https://github.com/hankimuye/Flevo-Lacus-Clean/releases/download/v0.99.50-test.3/Flevo-Lacus-0.99.50-macOS-universal.zip) | Pak uit, sleep **Flevo Lacus.app** naar Programma’s en open de app. |
| Windows met Intel of AMD, 64-bit | [Windows · ZIP](https://github.com/hankimuye/Flevo-Lacus-Clean/releases/download/v0.99.50-test.3/Flevo-Lacus-0.99.50-Windows-x86_64.zip) | Kies **Alles uitpakken** en dubbelklik op **Flevo-Lacus.exe**. |
| Linux met Intel of AMD, 64-bit | [Linux · tar.gz](https://github.com/hankimuye/Flevo-Lacus-Clean/releases/download/v0.99.50-test.3/Flevo-Lacus-0.99.50-Linux-x86_64.tar.gz) | Pak uit en start `./Flevo-Lacus` vanuit de uitgepakte map. |

Laat op Windows en Linux **Flevo-Lacus.pck** en de andere bestanden bij het programma staan. De Mac-app is lokaal ondertekend en heeft geen Apple-notarisatie. De Windows-versie heeft geen uitgeverscertificaat. Een waarschuwing bij het openen is dus mogelijk. Controleer eerst de herkomst en de [SHA-256-controlesommen](https://github.com/hankimuye/Flevo-Lacus-Clean/releases/download/v0.99.50-test.3/SHA256SUMS.txt). Lees bij twijfel de [uitleg van Apple](https://support.apple.com/nl-nl/102445).

Zie je iets dat niet klopt? [Meld het hier](https://github.com/hankimuye/Flevo-Lacus-Clean/issues/new) met je besturingssysteem, het kaartjaar en wat je deed. Een schermafbeelding helpt bij het terugvinden van de plek.

## Zelf starten in Godot

1. Installeer de standaardversie van [Godot 4.8 stable](https://godotengine.org/download/archive/).
2. [Download de broncode als ZIP](https://github.com/hankimuye/Flevo-Lacus-Clean/archive/refs/tags/v0.99.50-test.3.zip) en pak die één keer uit. Laat de 48 kleinere ZIP-bestanden in `maps/` ingepakt.
3. Kies **Import** in Godot, open [project.godot](project.godot) en wacht tot het inlezen klaar is.
4. Druk op **F5** om de atlas te starten.

Voor deze stappen heb je geen GitHub-account, Python, Git LFS, API-sleutels of aparte downloads van kaartgegevens nodig. Een eigen Mac-app maak je met het meegeleverde [exportprofiel voor macOS](MACOS.md).

## Nieuw in 0.99.50

Kies **Hele reis** voor een rondleiding van ongeveer 81 minuten. Je kunt pauzeren, tien seconden teruggaan en de tijdschuif in beide richtingen slepen. Onder **Ga naar periode** vind je onder meer de reis vanuit Keulen in 1225, de storm van 1883, een Urker dienstmeisje op weg naar Amsterdam rond 1920 en het Vissersmonument in 1968.

[Bekijk het verhaal en de historische bronnen](https://github.com/hankimuye/Flevo-Lacus-Clean/blob/v0.99.50-test.3/docs/poc-07c/verhaal.md) · [Broncode van deze desktopversie](https://github.com/hankimuye/Flevo-Lacus-Clean/tree/v0.99.50-test.3)

## Bediening

De gouden knop **Afspelen** staat links van het jaartal. Tijdens het afspelen verandert de knop in **Pauze**. In de kaartvullende weergave blijven de knoppen zichtbaar zolang de tijd stilstaat. Beweeg tijdens het afspelen de muis om ze weer te zien.

Met **Atlas** keer je terug naar de eerste kaart. Voor historische vergelijkingen kies je nu **Kaarten**. Je kunt op elk moment terug naar het 3D-landschap.

## Probeer dit eens

| Wat wil je zien? | Bediening |
| --- | --- |
| Naar het begin | Klik op **Atlas**. Je ziet de openingskaart rond 200.000 v.Chr. De tijd staat stil. |
| Kaarten vergelijken | Kies **Kaarten**. Met **Terug naar 3D** linksboven ga je verder bij het gekozen jaar. Met **Esc** sluit je eerst een eventuele vergelijking. |
| De tijd laten lopen | Kies **Afspelen**. Vanuit **Kaarten** ga je hiermee direct naar het bewegende 3D-landschap. |
| Een bepaald jaar | Sleep de tijdschuif of kies **Ga naar periode…**. |
| Een andere kijkhoek | Sleep over het landschap. Zoom met het muiswiel. Kies **Boven** voor een kaart van bovenaf. |
| Het verdwijnen van de oude kerk | Vergelijk 1559, 1570 en 1600 vanuit dezelfde richting. |
| Het ontstaan van de polder | Volg de dijken vanaf 1938 en kijk wat er rond 1942 verandert. |
| De huidige bebouwing | Kies **Heden · Heel Urk** of **Heden · Oostelijke wijken**. Druk op **B** voor de gedetailleerde daken in het kleinere 3DBAG-gebied. Druk opnieuw op **B** voor het hele dorp. |
| Een rondleiding | Kies **Hele reis**. Je kunt ook zelf de tijd en camera blijven bedienen. |

Het kaartbeeld combineert meetgegevens met historische reconstructies. De tussenbeelden laten zien hoe het landschap kan zijn veranderd. Het eindbeeld **Heden** gebruikt gegevens uit verschillende meetjaren, bijgewerkt tot 2026. Het toekomstbeeld is een scenario.

## Bouwen en aanpassen

```sh
git clone --branch v0.99.50-test.3 https://github.com/hankimuye/Flevo-Lacus-Clean.git
cd Flevo-Lacus-Clean
godot --headless --path . --import
godot --path .
```

- [Bouwinstructies, kaartbestanden en tests](BUILD.md)
- [Een zelfstandige Mac-app maken](MACOS.md)
- [Bronnen en wetenschappelijke verantwoording](DATA.md)
- [Kaartgegevens van de oostelijke wijken](design/Oost_06X2.md)
- [Bijdragen aan het project](CONTRIBUTING.md)

## Licenties

Je mag de eigen [broncode onder GPL-3.0-only](LICENSE) vrij gebruiken en aanpassen. Voor kaartgegevens en bronnen gelden [afzonderlijke voorwaarden](NOTICE.md). De bewerkte [OpenStreetMap-databank](data_oost_06X2/) is hier vrij beschikbaar onder de [ODbL 1.0](https://opendatacommons.org/licenses/odbl/1-0/).

© [OpenStreetMap contributors](https://www.openstreetmap.org/copyright) · [© 3DBAG by tudelft3d and 3DGI](https://docs.3dbag.nl/en/copyright/) · CC-BY Kadaster 2026 · [Alle bronvermeldingen](DATA.md)
