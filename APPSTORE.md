# Flevo Lacus voor de App Store

De branch `apple-1.0` bevat de broncode voor versie 1.0, build 1. De stappen hieronder zijn een draaiboek. De registratie, ondertekening, goedkeuring en verkoop regel je in je eigen Apple-account.

## 1. Een gedeelde App ID registreren

Open [Identifiers](https://developer.apple.com/account/resources/identifiers/list) in het juiste ontwikkelteam. Kies **+ → App IDs → Continue → App → Continue**. Vul bij **Description** de naam **Flevo Lacus** in en kies **Explicit**. De Bundle ID voor beide exportprofielen is `io.github.hankimuye.flevolacus`. Voor de atlas hoef je geen extra voorzieningen te activeren. Controleer de spelling en kies **Continue → Register**.

Is de ID bezet? Kijk eerst bij de bestaande identifiers van je team. Gebruik bij een wijziging dezelfde nieuwe ID voor beide winkelprofielen, de controle in `tools/apple_check.py` en de registratie. Het profiel **macOS Local** houdt zijn eigen ID met de uitgang `.local`.

## 2. Eén winkelvermelding maken

- Controleer in [App Store Connect](https://appstoreconnect.apple.com/) onder **Business → Agreements** de lopende overeenkomsten. De accounthouder beoordeelt en ondertekent zelf de **Paid Apps Agreement**. Vul de gevraagde bank- en belastinggegevens rechtstreeks bij Apple in. Controleer voor verkoop in de EU ook de [handelaarsstatus en eventuele openbare contactgegevens](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/).
- Kies in [Apps](https://appstoreconnect.apple.com/apps) **+ → New App**. Vink **iOS** en **macOS** aan. iOS omvat zowel iPhone als iPad. Ontbreekt een platform, voeg het toe binnen dezelfde app. Afzonderlijke appvermeldingen kun je later niet samenvoegen.
- Kies onder **Pricing and Availability** Nederland als basisland en stel de eenmalige prijs in. Bekijk per land welke prijs de klant ziet en selecteer de landen waar je de app wilt aanbieden. De aankoop van de app zelf geeft toegang tot beide versies. Je hoeft hiervoor geen product voor aankopen in de app aan te maken.

| Veld | Voorgestelde waarde |
| --- | --- |
| Name | Flevo Lacus |
| Subtitle | Urk door de tijd |
| Primary Language | Nederlands |
| Bundle ID | `io.github.hankimuye.flevolacus` |
| SKU | `FLEVO-LACUS-001` als die interne code vrij is |
| Primary Category | Onderwijs / Education |
| Versie voor beide platforms | 1.0 |
| Privacy Policy URL | https://github.com/hankimuye/Flevo-Lacus-Clean/blob/apple-1.0/PRIVACY.md |
| Support URL | https://github.com/hankimuye/Flevo-Lacus-Clean/blob/apple-1.0/SUPPORT.md |

Houd de twee openbare pagina’s bereikbaar zolang de app naar deze adressen verwijst. Controleer de links ook in een privévenster zonder GitHub-account.

[Apple over één aankoop voor meerdere platforms](https://developer.apple.com/help/app-store-connect/create-an-app-record/add-platforms/) · [App ID](https://developer.apple.com/help/account/identifiers/register-an-app-id/) · [Overeenkomsten](https://developer.apple.com/help/app-store-connect/manage-agreements/sign-and-update-agreements/) · [Prijzen](https://developer.apple.com/help/app-store-connect/manage-app-pricing/set-a-price)

## 3. De Mac controleren

Gebruik de standaardeditie van Godot 4.8 stable met de bijbehorende exporttemplates. Installeer ze zo nodig via **Editor → Manage Export Templates**. Installeer Xcode met de iOS-ondersteuning, open Xcode één keer en selecteer je Apple-account. Controleer [Apples actuele vereisten](https://developer.apple.com/support/upcoming-requirements/) voor de upload. Het controlescript gaat uit van ten minste Xcode 26 en de iOS 26 SDK. De minimale systeemversie op het toestel is een andere instelling.

Voer het volgende uit vanuit de bestaande projectmap in Terminal. Dit maakt een aparte werkmap naast het project en laat wijzigingen in je testversie staan. Gebruik een vrije mapnaam.

```sh
git fetch origin apple-1.0 &&
git worktree add --detach ../Flevo-Lacus-Apple FETCH_HEAD &&
cd ../Flevo-Lacus-Apple &&
python3 tools/apple_check.py
```

De controle leest de exportprofielen, het icoon, verwijzingen en kaartlagen. Daarna controleert hij Godot, Xcode, de SDK’s en beide exporttemplates. Hij leest geen sleutelhanger of Apple-account. Met `--project-only` kun je de broncode ook op een ander systeem controleren. Gebruik Python 3.10 of hoger. Staat Godot op een andere plek, zet dan `GODOT` op het pad naar het uitvoerbare bestand in de app.

Houd certificaten, profielen, sleutels en lokale ondertekeningsinstellingen buiten Git. Godot kan teamnaam en certificaatnamen in `export_presets.cfg` opslaan. Maak daarom vanuit deze losse werkmap geen publieke commit met lokale instellingen.

### Winkelbeelden automatisch maken

Voer deze opdracht uit in de Apple-werkmap op de Mac met Godot 4.8 stable. Het script gebruikt dezelfde instelling `GODOT` als de controle hierboven.

```sh
python3 tools/appstore_screenshots.py
```

Godot opent per schermformaat een voorbeeldvenster en doorloopt de zes gekozen momenten. De beelden komen rechtstreeks uit de draaiende atlas. De afmetingen van het venster op je Mac hebben geen invloed op de PNG’s. Je hoeft geen knoppen te bedienen. Na afloop opent op de Mac een lokaal overzicht. Klik op een afbeelding om de oorspronkelijke PNG te bekijken.

Elke uitvoering krijgt een nieuwe map met datum en tijd in `../Flevo-Lacus-Screenshots/`, naast de werkmap. Deze bevat `index.html`, een map met logbestanden en per schermformaat zes genummerde PNG’s. De volgorde is Urk in 1832, de mammoeten op Doggerland, de Sterkte, de ijsvlet, de drooglegging van de Noordoostpolder en het huidige Urk.

| Map | Liggend formaat | Weergave |
| --- | --- | --- |
| `Mac` | 2880 × 1800 | Desktop met uitleg of kaartvullend |
| `iPhone` | 2868 × 1320 | Groot scherm |
| `iPad` | 2752 × 2064 | 13 inch |
| `iPhone-medium` | 2622 × 1206 | Middelgroot scherm |

De mobiele opnamen gebruiken de aanraakbediening van de app met gesimuleerde schermranden. Als een tekst alleen met scrollen te lezen is, schakelt het script voor die scène over op **Grotere kaart**. Controleer het resultaat naast de uiteindelijke winkelbuilds op de apparaten. Let op de zichtbaarheid van de dieren, de ijsvlet, de volledige polder, de plaatsnamen en de bronvermeldingen. Gebruik alleen beelden die overeenkomen met de app. Vergelijk bij het uploaden de gevraagde formaten in [App Store Connect](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/). Het script uploadt niets.

- Gebruik `python3 tools/appstore_screenshots.py --profile iPad` om één reeks opnieuw te maken. De vier mapnamen zijn de geldige profielnamen.
- Gebruik `--no-open` om het overzicht na afloop gesloten te laten.
- Gebruik `--check` om de scènes, camerastanden en indelingen te controleren zonder afbeeldingen op te slaan. De PNG-controle draait alleen bij echte opnamen.
- Bij een fout blijven eerdere opnamen staan. Kijk in de afgedrukte uitvoermap onder `logs` bij het betreffende schermformaat.

## 4. Bouwen en testen

### iPhone en iPad

Gebruik voor een volledige export een nieuwe, lege map buiten het project. Voer dit uit in de zojuist gemaakte werkmap.

```sh
python3 tools/export_ios.py ../FlevoLacusXcode-1 --check device &&
open ../FlevoLacusXcode-1/FlevoLacus.xcodeproj
```

De opdracht maakt een Xcode-project en controleert een ongetekende Release-build voor beide apparaatfamilies. Open het target **FlevoLacus → Signing & Capabilities**. Kies je eigen team en **Automatically manage signing**. Controleer de Bundle ID, versie en het buildnummer. Kies je aangesloten iPhone of iPad en gebruik **Product → Run** om de app te testen. Zie [testpunten voor iPhone en iPad](IOS.md).

#### Bestaand project bijwerken

Bij wijzigingen aan de kaart, scripts, afbeeldingen of teksten kun je het bestaande Xcode-project met dezelfde Godot-versie behouden. Stop de app in Xcode en voer na het ophalen van de nieuwe broncode in de Godot-werkmap de volgende opdracht uit.

```sh
python3 tools/export_ios.py ../FlevoLacusXcode-1 --refresh-pack
```

Het script test het nieuwe pakket voordat het `FlevoLacus.pck` vervangt. Het werkt ook het iOS-opstartscherm en de strepen in de beeldcatalogus bij. Van de bestanden die het vervangt, bewaart het de vorige versie in `../FlevoLacusXcode-1-build/previous/`. De projectinstellingen, de ondertekening en het buildnummer blijven gelijk. Kies opnieuw **Product → Run**. Maak bij een andere engine, native bibliotheek, app-icoon of gewijzigde Apple-exportinstellingen een volledige export.

#### Naar App Store Connect

Voor de upload kies je een fysieke of generieke iOS-bestemming, vervolgens **Product → Archive**. Controleer het archief in Organizer en kies **Distribute App → App Store Connect**. Volg de validatie en upload. Test de verwerkte versie via TestFlight.

### Mac

1. Test de atlas eerst lokaal met [macOS Local](MACOS.md). De winkelbuild vraagt een aparte ondertekening.
2. Zorg voor een geldige **Apple Distribution**-identiteit en **Mac Installer Distribution**-identiteit met hun privésleutels op deze Mac. Maak in [Profiles](https://developer.apple.com/account/resources/profiles/list) het [Mac App Store Connect-profiel](https://developer.apple.com/help/account/provisioning-profiles/create-an-app-store-provisioning-profile) voor de geregistreerde App ID en het bijpassende distributiecertificaat.
3. Importeer het project uit de aparte werkmap in Godot. Kies **Project → Export → macOS App Store**. Controleer **App Store**, **Universal**, **Xcode codesign** en **App Sandbox**. Vul lokaal de Team ID, de volledige naam van de distributie-identiteit, het profiel en de installer-identiteit in. De installatie-identiteit heet in Sleutelhangertoegang vaak *3rd Party Mac Developer Installer*.
4. Exporteer met **Export With Debug** uit, als `Flevo Lacus.pkg` buiten het project. Controleer de ondertekening met `pkgutil --check-signature "/pad/naar/Flevo Lacus.pkg"`. Gebruik [Transporter](https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds/) om het pakket te valideren en naar dezelfde app te sturen. Controleer de winkelbuild ook op de Mac via TestFlight.

Bij een volgende upload van dezelfde versie verhoog je het buildnummer in **Application → Version** van het betreffende profiel. **Short Version** blijft 1.0. Maak een nieuwe export. Controleer in App Store Connect steeds of je het juiste buildnummer hebt geselecteerd.

## 5. Winkeltekst in het Nederlands

### Promotietekst

Volg een ijsvlet over de bevroren Zuiderzee, bekijk Urk in 1832 en zie hoe de Noordoostpolder het eiland met het vasteland verbond.

### Beschrijving

Waar je nu van Urk naar de polder fietst, voeren ooit vissersschepen. In Flevo Lacus zie je hoe het landschap rond Urk in ruim 200.000 jaar veranderde.

Volg de hele reis of kies zelf een periode. Kijk waar de ijskap het land opstuwde, ontdek hoe Urk een eiland werd en vaar rond 1900 met de post mee richting Kampen. Zie hoe de dijken sluiten, de polder droogvalt en het dorp verder groeit.

Draai de 3D-kaart, zoom in op de haven en sleep de tijdlijn terug om twee momenten te vergelijken. Je kunt op elk moment pauzeren om de uitleg rustig te lezen.

De atlas combineert metingen, historische kaarten en reconstructies. Bij onzekere gebeurtenissen lees je wat we wel en niet weten. De reis eindigt met een mogelijk toekomstbeeld voor 2040.

Alle kaarten en verhalen staan na installatie op je apparaat. Je kunt de atlas zonder internet en zonder account gebruiken. De uitleg is in het Nederlands. De reis gebruikt beeld en tekst, zonder geluid.

### Zoekwoorden

`Urk,geschiedenis,Zuiderzee,Flevoland,Noordoostpolder,atlas,kaart,ijstijd,visserij,onderwijs`

### Toelichting voor App Review

> Flevo Lacus is an interactive Dutch-language historical atlas. No sign-in is required. All map data is included. Select “Afspelen” to start the guided journey. For a short example, use “Ga naar periode” on Mac or “Periodes” on iPhone and iPad and choose “Rond 1900 · Met de ijsvlet naar Kampen”. Use “Atlas” to return to the start. The experience is intentionally silent. External links to sources, privacy and support are under “Bronvermelding” on Mac and “Menu → Bronnen en privacy” on iPhone and iPad.

## 6. Vóór de inzending

- [ ] Start op Mac, iPhone en iPad zonder internet. Controleer de hele reis, de korte route, terugspoelen, het toekomstbeeld en de knop **Atlas**. Controleer op een telefoon en tablet ook draaien, zoomen, pauzeren en terugkeren uit de achtergrond.
- [ ] Open met internet de privacyverklaring en hulp vanuit de app. Controleer of het contactadres werkt.
- [ ] Vergelijk de [winkelbeelden](#winkelbeelden-automatisch-maken) met de echte versies. Controleer de [gevraagde formaten](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/) en plaats de gekozen PNG’s bij het bijbehorende apparaat in App Store Connect.
- [ ] Controleer [App Privacy](https://developer.apple.com/help/app-store-connect/manage-app-information/manage-app-privacy/) aan de hand van de uiteindelijke software inclusief Godot en eventuele bibliotheken. De huidige atlas verstuurt zelf geen gebruiksgegevens. Kies alleen **Data Not Collected** als dat na controle van de winkelbuilds nog klopt. Controleer ook de privacymanifesten en de vereiste redenen voor gebruikte systeemfuncties.
- [ ] Vul de leeftijdsvragen naar waarheid in, inclusief de historische context bij scheepsrampen en oorlog. Controleer de inhoudsrechten, de bronvermeldingen, de vragen over versleuteling en de contactgegevens voor de beoordelaar.
- [ ] Selecteer voor beide platforms de geteste build en vul de eigen platformgegevens in. Kies voor beide versies **handmatige vrijgave**. Dien beide in voor beoordeling. Wacht tot beide zijn goedgekeurd voordat je ze vrijgeeft voor verkoop.
