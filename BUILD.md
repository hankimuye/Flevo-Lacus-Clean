# Zelf bouwen en aanpassen

## Starten zonder extra software

Open [project.godot](project.godot) met Godot 4.8 stable, standaardversie, en druk op **F5**. De viewer gebruikt de Compatibility-renderer. Alle benodigde kaartgegevens staan in deze repository. Voor de Mac is er [een aparte handleiding](MACOS.md) met een lokaal exportprofiel.

Met Godot op je zoekpad kan dit ook vanuit de projectmap.

```sh
godot --headless --path . --import
godot --path .
```

## Een eerste wijziging

Open [het bronnenpaneel](scripts/source_credits.gd) in Godot. Wijzig de kop van de tekst in `CREDIT_TEXT`, bewaar het bestand en druk op **F5**. Kijk bij **Bronvermelding** of je nieuwe kop verschijnt. Laat de makers en licenties staan. Gewone wijzigingen aan GDScript vereisen geen herbouw van de kaartlagen.

| Onderdeel | Begin hier |
| --- | --- |
| Icoon en opstartscherm | [Projectinstellingen](project.godot), [vierkant icoon](assets/flevo_lacus_icon.png), [titelbeeld](assets/flevo_lacus_splash.png) en [weergave tijdens het laden](scripts/startscherm_07C.gd) |
| Opstarten en kaartbestanden | [project.godot](project.godot) en [map_packs.gd](scripts/map_packs.gd) |
| Hoofdscène en menu | [landschap_05Z.tscn](landschap_05Z.tscn) en [landschap_05Z.gd](scripts/landschap_05Z.gd) |
| Camera en tijd | [camera_orbit.gd](scripts/camera_orbit.gd) en [presentatie_05Z.gd](scripts/presentatie_05Z.gd) |
| Regionaal landschap | [flight_05Z.gd](scripts/flight_05Z.gd) en [shaders](shaders/) |
| Het dorp, de haven en de wijken | [board_05Z.gd](scripts/board_05Z.gd) en [oost_06X2.gd](scripts/oost_06X2.gd) |
| Bewoning, planten en dieren | [lagen_06E.gd](scripts/lagen_06E.gd) |
| Uitstapjes op de tijdlijn | [leven_06Y.gd](scripts/leven_06Y.gd) |
| Controles van de bediening | [test_viewer_06A.gd](tests/test_viewer_06A.gd) |

De nummers in de bestandsnamen verwijzen naar ontwikkelfasen. Meerdere scripts bouwen via `extends` voort op een oudere fase. Volg bij een methode ook de aanroep van `super` naar het bovenliggende script.

## Gegevens bewerken

De invoer van de viewer bestaat uit bewerkte hoogten, maskers, driehoeken, kaartlijnen en tijdstappen. De oorspronkelijke onderzoeksscans en volledige landelijke archieven zijn geen invoer voor deze build. In [DATA.md](DATA.md) staat waar de informatie vandaan komt.

De kleine tekstbestanden in `data_*/` staan direct in de bronboom. De 466 grotere binaire lagen zitten verliesvrij in [maps](maps/). Bij het opstarten koppelt Godot die archieven aan de bestaande paden in `res://`. De twee grootste rasters zijn verdeeld in stroken. Bij het samenvoegen worden de oorspronkelijke bytes gecontroleerd. De viewer maakt hiervoor geen uitgepakte kopie op schijf.

Voor inspectie of wijziging van deze lagen kun je Python 3.10 of hoger gebruiken. Kies een nieuwe map buiten de repository met ongeveer 750 MB vrije ruimte.

```sh
python3 tools/map_packs.py check
python3 tools/map_packs.py unpack ../flevo-kaartlagen
```

Het resultaat bevat de oorspronkelijke binaire invoer in de bijbehorende mappen. Lees voor de vorm, eenheden, legenda en bestandsvolgorde het betreffende manifest in de projectmap. De kaart van het huidige Urk is apart [als JSON of GeoJSON uit te lezen](design/Oost_06X2.md).

Werk voor een eigen kaartvariant op een aparte branch. Pas de bronvermelding aan en controleer de technische metadata. Voer daarna deze opdracht uit om de bestaande lagen opnieuw in te pakken.

```sh
python3 tools/map_packs.py repack ../flevo-kaartlagen
```

De opdracht vervangt de bijbehorende archieven en [index](maps/index.json) en controleert alle uitgepakte bytes. De wetenschappelijke controles in de afzonderlijke laagmanifesten en scripts blijven bestaan. Bij gewijzigde data moet je ook de maten, tijdstappen, controlesommen en verwijzingen van de betrokken lagen bijwerken. Zoek daarbij in het project naar de oude SHA-256-waarde. Herhaal dit voor manifesten waar andere lagen van afhangen. Een geheel nieuwe laag vereist ook aanpassingen aan de inleescode en aan de bestandslijst. Behoud de bronvoorwaarden en leg je wijzigingen vast.

## Testen

Voer na de import vanuit de projectmap de belangrijkste controles uit.

```sh
godot --headless --path . --script res://tests/test_startscherm_07C.gd res://landschap_05Z.tscn
godot --headless --path . --script res://tests/test_viewer_06A.gd
godot --headless --path . --script res://tests/test_landscape_05H.gd
godot --headless --path . --script res://tests/test_oost_06X2.gd
godot --headless --path . --script res://tests/test_leven_06Y.gd
godot --headless --path . --script res://tests/test_chronology_07C.gd
godot --headless --path . --script res://tests/test_play_07A.gd
godot --headless --path . --script res://tests/test_zoom_reis_07C.gd
godot --headless --path . --script res://tests/test_leestijd_07C.gd
godot --headless --path . --script res://tests/test_montage_07C.gd
godot --headless --path . --script res://tests/test_toekomst_reis_07C.gd
godot --headless --path . --script res://tests/test_gebouwen_07C.gd
godot --headless --path . --script res://tests/test_strandpaviljoen_07C.gd
godot --headless --path . --script res://tests/test_landscape_05W.gd
godot --headless --path . --script res://tests/test_fauna_06F.gd
godot --headless --path . --script res://tests/test_ios_viewer.gd -- --ios-preview
```

De leestijdtest doorloopt **Kort overzicht** via het periodemenu en start de volledige reis met **Afspelen**. De test vergelijkt alle scènes na de ijstijd met het draaiboek. De richttijd bij 1× is vier seconden om je te oriënteren plus de leestijd bij 150 woorden per minuut, met een minimum van tien seconden. Bij een nieuwe titel of alinea begint de meting opnieuw. De test controleert ook of de vier mammoeten en drie rendieren minstens twintig seconden samen goed in beeld zijn. Voer de test opnieuw uit na aanpassingen aan teksten, camerabewegingen of de tijdlijn.

De opstarttest volgt de hoofdscène vanaf het eerste venster. Controleer ook met **F5** op de Mac of het titelbeeld tot de eerste kaart zichtbaar blijft en of de ondertitel bij een andere venstergrootte helemaal in beeld past. De laadtijd telt mee voor de minimale weergavetijd van twee seconden.

De controle van het [exportpakket](MACOS.md) test daarnaast of alle kaartarchieven en vermeldingen de export hebben gehaald. Een visuele proef op het doelapparaat blijft nodig. Controleer met name de oude kerk, het sluiten van de polderdijk, de haven en de oostelijke wijken. Vergelijk bij **Heden** ook de twee standen van **B**.

Het script `tools/engine_notices.gd` schrijft de meegeleverde Godot-vermeldingen opnieuw. Gebruik het alleen bij een bewuste update van de engine. Lees vóór verspreiding [NOTICE.md](NOTICE.md).

## Zelf een zelfstandige versie maken

Installeer bij **Editor → Manage Export Templates** de exporttemplates voor Godot 4.8 stable. Open **Project → Export** en kies het profiel dat bij je computer past. Exporteer met **Export With Debug** uitgeschakeld naar een nieuwe, lege map buiten de projectmap.

| Profiel | Bestandsnaam |
| --- | --- |
| macOS Local | `Flevo Lacus.app` |
| Windows x86_64 | `Flevo-Lacus.exe` |
| Linux x86_64 | `Flevo-Lacus` |

Kopieer bij Windows en Linux de hele uitvoermap wanneer je de viewer verplaatst. In het bijbehorende bestand `Flevo-Lacus.pck` staan de kaarten en scripts.

De [testversies op GitHub](https://github.com/hankimuye/Flevo-Lacus-Clean/releases) worden gemaakt met [desktop_release.py](tools/desktop_release.py) en de [GitHub Actions-workflow](.github/workflows/desktop-test.yml). Vanuit een schone Git-kopie op Linux met Godot, de templates, Python 3.10 of hoger, zip en tar kun je de drie archieven zelf maken. Geef een nieuwe uitvoermap op en zorg dat `godot` op het zoekpad staat.

```sh
python3 tools/desktop_release.py build ../flevo-test
python3 tools/desktop_release.py launch ../flevo-test
```

De tweede opdracht test alleen het pakket voor de computer waarop je werkt. Ze controleert de SHA-256-waarde, pakt het archief uit en start de viewer kort zonder venster. De grafische weergave, bediening en eventuele waarschuwingen bij de eerste start controleer je op de computer zelf.
