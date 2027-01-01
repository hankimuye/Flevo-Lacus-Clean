"""Build the public test archives on Linux or smoke-test them on their target OS."""
import argparse
import hashlib
import os
from pathlib import Path
import platform
import plistlib
import re
import shutil
import subprocess
import sys
import tempfile
import zipfile

ROOT = Path(__file__).resolve().parents[1]
VERSION = re.search(r'config/version="([0-9.]+)"', (ROOT / "project.godot").read_text(encoding="utf-8"))[1]
REPO = "https://github.com/hankimuye/Flevo-Lacus-Clean"
TARGETS = {
    "Darwin": ("macOS Local", "macOS-universal.zip", "Flevo Lacus.app"),
    "Windows": ("Windows x86_64", "Windows-x86_64.zip", "Flevo-Lacus.exe"),
    "Linux": ("Linux x86_64", "Linux-x86_64.tar.gz", "Flevo-Lacus"),
}
NOTICES = ("LICENSE", "NOTICE.md", "DATA.md", "notices/Godot.txt",
           "data_oost_06X2/LICENSE.md", "data_urk_alignment/LICENSE.md")


def name(system):
    return f"Flevo-Lacus-{VERSION}-{TARGETS[system][1]}"


def sha(path):
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for data in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(data)
    return digest.hexdigest()


def verify(log):
    errors = [line for line in log.splitlines() if "ERROR:" in line or "SCRIPT ERROR" in line]
    if errors:
        raise RuntimeError("\n".join(errors[:20]))


def run(args, cwd=ROOT, timeout=600):
    print("+", *args, flush=True)
    result = subprocess.run(args, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                            timeout=timeout, encoding="utf-8", errors="replace")
    print(result.stdout[-1600:], flush=True)
    result.check_returncode()
    verify(result.stdout)
    return result.stdout


def description(commit):
    return f"""# Flevo Lacus {VERSION} · Urk door de tijd

Kies één download voor je computer. Je hebt geen Godot of internetverbinding nodig om de atlas te gebruiken.

| Computer | Bestand | Starten |
| --- | --- | --- |
| Mac met Apple Silicon of Intel | `{name("Darwin")}` | Pak uit, verplaats **Flevo Lacus.app** naar Programma’s en open de app. |
| Windows op Intel of AMD (64-bit) | `{name("Windows")}` | Kies **Alles uitpakken** en start **Flevo-Lacus.exe** in de uitgepakte map. |
| Linux op Intel of AMD (64-bit) | `{name("Linux")}` | Pak uit met `tar -xzf {name("Linux")}`. Open de map Flevo-Lacus en start `./Flevo-Lacus`. |

Bewaar de bestanden bij elkaar. De Windows- en Linux-versies hebben het bestand **Flevo-Lacus.pck** naast het programma nodig.

Dit is een openbare testversie. De Mac-app is lokaal ondertekend zonder Apple-notarisatie. De Windows-versie heeft geen uitgeverscertificaat. Het systeem kan daarom bij de eerste start een waarschuwing geven. Controleer de herkomst en de SHA-256-controlesom voordat je de app vertrouwt. Zie ook [Apple Support](https://support.apple.com/102445).

## Nieuw in de desktopversie 0.99.50

- **Hele reis** vertelt de geschiedenis van Urk in 304 passages, van de ijstijden tot vandaag. De rondleiding duurt ongeveer 81 minuten. Je kunt pauzeren, tien seconden teruggaan en de tijdschuif in beide richtingen slepen.
- Via **Ga naar periode** kun je ook losse verhalen bekijken. Volg de reis vanuit Keulen in 1225, de storm van 1883, een Urker dienstmeisje op weg naar Amsterdam rond 1920 en de herdenking bij het Vissersmonument in 1968.
- Kies **1×** om rustig te lezen. Met **4×** kun je tijdens het testen sneller door de tijdlijn gaan.

## Bediening

- **Atlas** brengt je terug naar de openingskaart rond 200.000 v.Chr. De tijd staat stil. Met **Hele reis** start je de rondleiding.
- Kies **Kaarten** om historische kaarten te vergelijken. Met **Terug naar 3D** linksboven ga je terug naar het 3D-landschap bij het gekozen jaar. Met **Esc** sluit je eerst een eventuele vergelijking.
- De gouden knop **Afspelen** staat links van het jaartal. Vanuit **Kaarten** start je hiermee meteen het bewegende 3D-landschap. Klik op **Pauze** om de tijd stil te zetten.
- In de kaartvullende weergave blijven de knoppen zichtbaar als de tijd stilstaat. Beweeg tijdens het afspelen de muis om ze weer te zien.

## Probeer dit eens

Sleep de tijdschuif, draai de camera en zoom in op Urk. Vergelijk 1570, 1832, 1942 en het heden. Druk bij het huidige Urk op **B** voor de andere weergave van de gebouwen. Meld fouten [op GitHub]({REPO}/issues) met je besturingssysteem, kaartjaar en de stappen om de fout te herhalen.

[Volledige bijbehorende broncode en kaartgegevens]({REPO}/archive/{commit}.zip) · [Gebruiksvoorwaarden]({REPO}/blob/{commit}/NOTICE.md) · [Bronnen]({REPO}/blob/{commit}/DATA.md)

© OpenStreetMap contributors · © 3DBAG by tudelft3d and 3DGI · CC-BY Kadaster 2026. Zie de bijgevoegde bestanden in de map Bronnen voor alle vermeldingen.
"""


def build(out):
    if platform.system() != "Linux":
        raise SystemExit("Build on Linux with Godot 4.8 stable and its matching export templates.")
    commit = run(["git", "rev-parse", "HEAD"]).strip()
    if not re.fullmatch("[a-f0-9]{40}", commit) or commit != os.environ.get("GITHUB_SHA", commit):
        raise RuntimeError("Unexpected source revision")
    if run(["git", "status", "--porcelain"]).strip():
        raise RuntimeError("Use a clean checkout for a public build.")
    if not run(["godot", "--version"]).startswith("4.8.stable."):
        raise RuntimeError("Expected Godot 4.8 stable")
    if out.is_relative_to(ROOT):
        raise RuntimeError("Choose an output directory outside the project.")
    out.mkdir(exist_ok=False, parents=True)
    run([sys.executable, "tools/map_packs.py", "check"])
    run(["godot", "--headless", "--path", ".", "--import"])
    notes = description(commit)
    checks = []
    for system, (preset, _, filename) in TARGETS.items():
        with tempfile.TemporaryDirectory() as work:
            folder = Path(work) / "Flevo-Lacus"
            folder.mkdir()
            app = folder / filename
            run(["godot", "--headless", "--path", ".", "--export-release", preset, app])
            if not app.exists():
                raise RuntimeError(f"Missing {app}")
            pack, = folder.rglob("*.pck")
            log = run(["godot", "--headless", "--main-pack", pack, "--script", ROOT / "tests/check_export.gd"])
            if "PASS: exported viewer opens and reaches present-day Urk" not in log:
                raise RuntimeError("Export check did not complete")
            for doc in NOTICES:
                dest = folder / "Bronnen" / doc
                dest.parent.mkdir(exist_ok=True, parents=True)
                shutil.copyfile(ROOT / doc, dest)
            (folder / "LEESMIJ.txt").write_text(notes, encoding="utf-8")
            archive = out / name(system)
            if system == "Linux":
                app.chmod(0o755)
                run(["tar", "-czf", archive, folder.name], cwd=work)
            else:
                run(["zip", "-qry", archive, folder.name], cwd=work)
            checks.append(f"{sha(archive)}  {archive.name}\n")
    (out / "SHA256SUMS.txt").write_text("".join(checks), encoding="utf-8")
    (out / "version.txt").write_text(VERSION + "\n", encoding="utf-8")
    (out / "release.md").write_text(notes, encoding="utf-8")


def launch(out):
    system = platform.system()
    archive = out / name(system)
    if f"{sha(archive)}  {archive.name}" not in (out / "SHA256SUMS.txt").read_text().splitlines():
        raise RuntimeError("Checksum mismatch")
    with tempfile.TemporaryDirectory() as work:
        if system == "Darwin":
            run(["ditto", "-x", "-k", archive, work])
        elif system == "Linux":
            run(["tar", "-xzf", archive, "-C", work])
        else:
            with zipfile.ZipFile(archive) as z:
                z.extractall(work)
        folder = Path(work) / "Flevo-Lacus"
        for doc in NOTICES:
            if (ROOT / doc).read_bytes() != (folder / "Bronnen" / doc).read_bytes():
                raise RuntimeError(f"Missing or changed notice: {doc}")
        exe = folder / TARGETS[system][2]
        if system == "Darwin":
            contents = exe / "Contents"
            with (contents / "Info.plist").open("rb") as stream:
                binary = plistlib.load(stream)["CFBundleExecutable"]
            run(["codesign", "--verify", "--deep", exe])
            exe = contents / "MacOS" / binary
            run(["lipo", exe, "-verify_arch", "arm64", "x86_64"])
        elif not exe.with_suffix(".pck").is_file():
            raise RuntimeError("Data missing alongside executable")
        log = Path(work) / "launch.log"
        output = run([exe, "--headless", "--verbose", "--log-file", log, "--quit-after", "8"],
                     cwd=work, timeout=240)
        recorded = log.read_text(encoding="utf-8", errors="replace") if log.is_file() else ""
        verify(recorded)
        if "Godot Engine v4.8" not in output + recorded:
            raise RuntimeError("Engine start not confirmed")
        print(f"PASS: {system} standalone started and exited cleanly.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=("build", "launch"))
    parser.add_argument("directory", type=Path)
    args = parser.parse_args()
    (build if args.command == "build" else launch)(args.directory.resolve())
