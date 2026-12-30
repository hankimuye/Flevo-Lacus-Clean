# Flevo Lacus · Urk door de tijd

Verken het veranderende landschap rond Urk in een interactieve 3D-atlas. Volg de landijskap, de vorming van de Zuiderzee, het verdwijnen van het veen, het eiland en de aanleg van de Noordoostpolder. De reis begint rond 200.000 v.Chr. en eindigt bij het huidige Urk. Daarna kun je een mogelijk toekomstbeeld tot 2040 bekijken.

**Vrije uitgave 0.99.48** · Godot 4.8 stable · Nederlandstalig · Werkt offline

## Zelf starten

1. Installeer de standaardversie van [Godot 4.8 stable](https://godotengine.org/download/archive/).
2. [Download de broncode als ZIP](https://github.com/hankimuye/Flevo-Lacus-Clean/archive/refs/heads/main.zip) en pak die één keer uit. Laat de 48 kleinere ZIP-bestanden in `maps/` ingepakt.
3. Kies **Import** in Godot, open [project.godot](project.godot) en wacht tot het inlezen klaar is.
4. Druk op **F5** om de atlas te starten.

Voor deze stappen heb je geen GitHub-account, Python, Git LFS, API-sleutels of aparte downloads van kaartgegevens nodig. Een eigen Mac-app maak je met het meegeleverde [exportprofiel voor macOS](MACOS.md).

## Probeer dit eens

| Wat wil je zien? | Bediening |
| --- | --- |
| Een bepaald jaar | Sleep de tijdschuif of kies **Ga naar periode…**. |
| Een andere kijkhoek | Sleep over het landschap. Zoom met het muiswiel. Kies **Boven** voor een kaart van bovenaf. |
| Het verdwijnen van de oude kerk | Vergelijk 1559, 1570 en 1600 vanuit dezelfde richting. |
| Het ontstaan van de polder | Volg de dijken vanaf 1938 en kijk wat er rond 1942 verandert. |
| De huidige bebouwing | Kies **Heden · Heel Urk** of **Heden · Oostelijke wijken**. Druk op **B** voor de gedetailleerde daken in het kleinere 3DBAG-gebied. Druk opnieuw op **B** voor het hele dorp. |
| Een rondleiding | Kies **Hele reis**. Je kunt ook zelf de tijd en camera blijven bedienen. |

Het kaartbeeld combineert meetgegevens met historische reconstructies. De tussenbeelden laten zien hoe het landschap kan zijn veranderd. Het eindbeeld **Heden** gebruikt gegevens uit verschillende meetjaren, bijgewerkt tot 2026. Het toekomstbeeld is een scenario.

## Bouwen en aanpassen

```sh
git clone https://github.com/hankimuye/Flevo-Lacus-Clean.git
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
