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
godot --headless --path . --script res://tests/test_viewer_06A.gd
godot --headless --path . --script res://tests/test_landscape_05H.gd
godot --headless --path . --script res://tests/test_oost_06X2.gd
godot --headless --path . --script res://tests/test_leven_06Y.gd
```

De controle van het [exportpakket](MACOS.md) test daarnaast of alle kaartarchieven en vermeldingen de export hebben gehaald. Een visuele proef op het doelapparaat blijft nodig. Controleer met name de oude kerk, het sluiten van de polderdijk, de haven en de oostelijke wijken. Vergelijk bij **Heden** ook de twee standen van **B**.

Het script `tools/engine_notices.gd` schrijft de meegeleverde Godot-vermeldingen opnieuw. Gebruik het alleen bij een bewuste update van de engine. Lees vóór verspreiding [NOTICE.md](NOTICE.md).
