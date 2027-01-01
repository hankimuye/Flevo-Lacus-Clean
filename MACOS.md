# Flevo Lacus op de Mac

Voor verkoop via de App Store gebruik je [de afzonderlijke instructies voor de winkelversie](APPSTORE.md). De stappen hieronder zijn bedoeld voor je eigen Mac.

## Vrij starten en aanpassen

1. Installeer [Godot 4.8 stable](https://godotengine.org/download/archive/) voor macOS. Kies de standaardversie.
2. Kloon de repository of pak de volledige broncode van GitHub uit in een eigen map.
3. Kies **Import** in Godot en open `project.godot`. Wacht tot het inlezen klaar is.
4. Druk op **F5**. Pas de broncode aan, sla op en start opnieuw met **F5**.

De kaarten staan in de projectmap. Laat de zipbestanden in `maps/` ingepakt. Voor het afspelen in de editor zijn geen inloggegevens, exporttemplates of aparte GIS-programma’s nodig.

## Kaart en verhaal

Op de Mac past de kaart zich aan de vorm van het venster aan. Links staat het verhaal en onderaan de tijdlijn. Maak het venster breder of hoger om meer ruimte aan de kaart te geven. Met **M** of **Kaartvullend** gebruik je het hele venster voor de kaart. **Esc** brengt je terug bij het verhaal op hetzelfde punt in de reis.

Je kunt de vensterindeling ook op een ander platform met Godot 4.8 controleren. Deze test gebruikt vijf vensterformaten en schakelt tussen de kaart met tekst en de kaartvullende weergave.

```sh
godot --headless --path . --script res://tests/test_mac_viewer.gd -- --mac-preview
```

## Een zelfstandige app maken

1. Kies **Editor → Manage Export Templates** in Godot en installeer de macOS-templates die bij deze editorversie horen.
2. Kies **Project → Export** en selecteer het meegeleverde profiel **macOS Local**.
3. Kies **Export Project**, schakel **Export With Debug** uit en sla `Flevo Lacus.app` op buiten de projectmap. Open de app in Finder.

Het profiel gebruikt de ingebouwde ad-hocondertekening voor een lokale test. Een officiële winkelversie en verspreiding naar andere Macs vragen eigen ondertekening en controle. Deel nooit persoonlijke sleutels of certificaten via de repository.

## Dezelfde stappen via Terminal

Open Terminal in de map met `project.godot`. Pas het eerste pad aan als Godot elders staat. Deze opdrachten schrijven naar een aparte map naast de broncode.

```sh
GODOT=/Applications/Godot.app/Contents/MacOS/Godot
OUT="$PWD/../Flevo-Lacus-build"
mkdir -p "$OUT"
"$GODOT" --headless --path . --import
"$GODOT" --headless --path . --export-release "macOS Local" "$OUT/Flevo Lacus.app"
open "$OUT/Flevo Lacus.app"
```

## Controleren of alle kaartgegevens zijn ingepakt

Godot kan zonder macOS-templates een los gegevenspakket voor dit profiel maken. Dit werkt ook in een andere omgeving met Godot 4.8. Gebruik dezelfde variabelen als hierboven en vervang zo nodig het pad naar Godot. Voer eerst de import uit.

```sh
"$GODOT" --headless --path . --export-pack "macOS Local" "$OUT/viewer.pck"
"$GODOT" --headless --main-pack "$OUT/viewer.pck" --script "$PWD/tests/check_export.gd"
```

Een geslaagde test meldt `PASS: exported viewer opens and reaches present-day Urk`. Controleer op de Mac zelf ook het kaartbeeld, de tijdlijn, de camera, de bronvermelding en de overgang naar de huidige bebouwing.

Het profiel houdt de GDScript-bronnen leesbaar en neemt de kaartpakketten, invoerbestanden en bronvermeldingen expliciet mee. Sommige kaarten worden pas na het starten geopend. Een export op basis van alleen de startscène kan daardoor onvolledig zijn. Voeg geen `.gdignore` toe aan mappen met benodigde gegevens.

Zie de Godot-handleiding voor [export naar macOS](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_macos.html).
