"""Generate a Godot 4.8 Xcode project or refresh its game and launch resources."""
import argparse
from copy import deepcopy
import filecmp
import json
import os
from pathlib import Path
import plistlib
import shutil
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET

from apple_check import BUNDLE, MOBILE, check_bundle

ROOT = Path(__file__).resolve().parents[1]
NAME = "FlevoLacus"
PRESET = MOBILE
STRIPES = "FlevoStrepen"
SDKS = {"device": ("iphoneos", "iOS"), "simulator": ("iphonesimulator", "iOS Simulator")}


def run(*args):
    print("+", *args, flush=True)
    subprocess.run(args, cwd=ROOT, check=True)


def launch_storyboard(source):
    """Keep Godot's aspect-fit title. Pin the stripes to the same four edges."""
    doc = ET.parse(source, parser=ET.XMLParser(target=ET.TreeBuilder(insert_comments=True)))
    view = doc.find(".//viewController/view[@key='view']")
    title = doc.find(".//viewController/view/subviews/imageView[@image='SplashImage']")
    if view is None or title is None or title.get("contentMode") != "scaleAspectFit":
        raise SystemExit("Onbekend iOS-opstartscherm. Controleer de Godot 4.8-export.")
    if view.find(f"subviews/imageView[@image='{STRIPES}']") is not None:
        return None
    background = deepcopy(title)
    background.attrib.update(id="Flv-01-Bg0", image=STRIPES, contentMode="scaleToFill")
    view.find("subviews").insert(0, background)
    constraints = view.find("constraints")
    for index, edge in enumerate(("top", "bottom", "leading", "trailing")):
        ET.SubElement(constraints, "constraint", firstItem=background.get("id"), firstAttribute=edge,
                      secondItem=view.get("id"), secondAttribute=edge, id=f"Flv-02-Bg{index}")
    ET.SubElement(doc.find("resources"), "image", name=STRIPES, width="960", height="6")
    ET.indent(doc, space="    ")
    return ET.tostring(doc.getroot(), encoding="utf-8", xml_declaration=True)


def launch_files(editor, project, work):
    """Stage only launch resources. The catalog is already in the Xcode target."""
    folder = project.parent / NAME
    source = folder / "Launch Screen.storyboard"
    catalog = folder / "Images.xcassets"
    if not source.is_file() or source.is_symlink() or not catalog.is_dir() or catalog.is_symlink():
        raise SystemExit("De iOS-export mist het verwachte opstartscherm of de beeldcatalogus.")
    xml = launch_storyboard(source)
    assets = catalog / f"{STRIPES}.imageset"
    if assets.is_symlink() or (assets.exists() and not assets.is_dir()):
        raise SystemExit(f"Ongeldige beeldmap: {assets}")
    if xml is not None and assets.exists() and any(assets.iterdir()):
        raise SystemExit(f"Onverwachte bestaande beeldmap: {assets}")
    strip = work / "strepen@2x.png"
    run(editor, "--headless", "--path", ROOT, "--script", "res://tools/ios_launch.gd", "--", strip)
    if not strip.is_file() or not strip.stat().st_size:
        raise SystemExit("Geen achtergrond voor het iOS-opstartscherm gevonden.")
    shutil.copyfile(strip, work / "strepen@3x.png")
    manifest = {
        "images": [{"idiom": "universal", "scale": f"{s}x", "filename": f"strepen@{s}x.png"}
                   for s in (2, 3)],
        "info": {"version": 1, "author": "xcode"},
    }
    (work / "Contents.json").write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    changes = []
    for name in ("strepen@2x.png", "strepen@3x.png", "Contents.json"):
        dest = assets / name
        if dest.is_symlink():
            raise SystemExit(f"Onverwachte koppeling in de beeldcatalogus: {dest}")
        if not dest.exists() or not filecmp.cmp(work / name, dest, shallow=False):
            changes.append((work / name, dest))
    if xml is not None:
        (work / source.name).write_bytes(xml)
        changes.append((work / source.name, source))
    return changes


def install_resources(changes, backup=None):
    """Save originals first and roll back a partial refresh on a file error."""
    installed = []
    try:
        for staged, destination in changes:
            destination.parent.mkdir(exist_ok=True)
            saved = None
            if backup is not None and destination.exists():
                backup.mkdir(exist_ok=True, parents=True)
                saved = backup / destination.name
                temp = staged.with_suffix(".previous")
                shutil.copy2(destination, temp)
                temp.replace(saved)
            staged.replace(destination)
            installed.append((destination, saved))
    except OSError:
        for destination, saved in reversed(installed):
            if saved:
                shutil.copy2(saved, destination)
            else:
                destination.unlink(missing_ok=True)
        raise


def refresh_pack(editor, project):
    """Deploy script and asset changes without regenerating the signed target."""
    out = project.parent
    pbx = project / "project.pbxproj"
    pack = out / f"{NAME}.pck"
    if not pbx.is_file() or not pack.is_file() or pack.is_symlink():
        raise SystemExit("Kies de bestaande exportmap met FlevoLacus.xcodeproj en FlevoLacus.pck.")
    settings = pbx.read_text(encoding="utf-8")
    if BUNDLE not in settings or pack.name not in settings:
        raise SystemExit("Dit Xcode-project verwijst niet naar het verwachte Flevo Lacus-pakket.")
    version = subprocess.check_output([editor, "--version"], text=True).strip()
    if not version.startswith("4.8.stable"):
        raise SystemExit("Gebruik dezelfde Godot 4.8 stable als bij de oorspronkelijke export.")
    # Stage on the same volume. A failed export or validation must leave the
    # working package in place. Keep the previous copy outside the Xcode tree.
    backup = out.with_name(out.name + "-build") / "previous"
    with tempfile.TemporaryDirectory(dir=out.parent, prefix=".flevo-") as work:
        staged = Path(work) / pack.name
        run(editor, "--headless", "--path", ROOT, "--import")
        run(editor, "--headless", "--path", ROOT, "--export-pack", PRESET, staged)
        if not staged.is_file() or not staged.stat().st_size:
            raise SystemExit("Godot heeft geen nieuw pakket gemaakt.")
        run(editor, "--headless", "--main-pack", staged, "--script", ROOT / "tests/check_export.gd")
        changes = launch_files(editor, project, Path(work))
        install_resources(changes + [(staged, pack)], backup)
    print("Vorige versie:", backup)
    print("Pakket bijgewerkt. Xcode-instellingen behouden.", pack)


def clean_team(project):
    # Godot requires a nonempty Team ID even for a project-only export.
    # Xcode should prompt for a real signing team when building for a device.
    pbx = project / "project.pbxproj"
    text = pbx.read_text(encoding="utf-8")
    for field in ("DevelopmentTeam", "DEVELOPMENT_TEAM"):
        text = text.replace(f"{field} = XXXXXXXXXX;", f'{field} = "";')
    if "XXXXXXXXXX" in text:
        raise SystemExit("Unexpected signing settings in the generated project.")
    pbx.write_text(text, encoding="utf-8")
    opts = project.parent / NAME / "export_options.plist"
    if opts.exists():
        values = plistlib.loads(opts.read_bytes())
        if values.get("teamID") == "XXXXXXXXXX":
            del values["teamID"]
            opts.write_bytes(plistlib.dumps(values))


def remove_empty_usage_strings(project):
    # The stock iOS template emits blank descriptions for three permissions
    # the atlas never requests. Preserve any explicitly supplied descriptions.
    info = project.parent / NAME / f"{NAME}-Info.plist"
    values = plistlib.loads(info.read_bytes())
    for key in ("NSCameraUsageDescription", "NSMicrophoneUsageDescription", "NSPhotoLibraryUsageDescription"):
        if values.get(key) == "":
            del values[key]
    info.write_bytes(plistlib.dumps(values, sort_keys=False))


def simulator_available(project):
    # The 4.8-stable framework Info.plist can claim arm64 even when the
    # simulator archive contains only x86_64. Check the actual binary.
    framework = project.with_suffix(".xcframework")
    binaries = list(framework.glob("*-simulator/libgodot.a"))
    for binary in binaries:
        archs = subprocess.check_output(["xcrun", "lipo", "-archs", binary], text=True).split()
        print("Godot simulator architectures:", *archs, flush=True)
        if "arm64" in archs:
            return True
    return False


def check_build(project, target):
    if target == "simulator" and not simulator_available(project):
        raise SystemExit("No arm64 Godot simulator library. Use --check device or a compatible iOS template. See IOS.md.")

    sdk, platform = SDKS[target]
    out = project.parent
    derived = out.with_name(out.name + "-build") / target
    run("xcodebuild", "-quiet", "-project", project, "-scheme", NAME,
        "-configuration", "Release", "-sdk", sdk, "-destination", f"generic/platform={platform}",
        "-derivedDataPath", derived, "CODE_SIGNING_ALLOWED=NO", "CODE_SIGNING_REQUIRED=NO",
        "CODE_SIGN_IDENTITY=", "DEVELOPMENT_TEAM=", "build")
    app = derived / "Build" / "Products" / f"Release-{sdk}" / f"{NAME}.app"
    plist = plistlib.loads((app / "Info.plist").read_bytes())
    check_bundle(plist, PRESET)
    if set(plist.get("UIDeviceFamily", ())) != {1, 2}:
        raise SystemExit(f"{sdk} did not build for both iPhone and iPad.")
    required = {"UIInterfaceOrientationPortrait", "UIInterfaceOrientationLandscapeLeft",
                "UIInterfaceOrientationLandscapeRight"}
    base = plist.get("UISupportedInterfaceOrientations", [])
    for orientations in [base, plist.get("UISupportedInterfaceOrientations~ipad", base)]:
        if not required.issubset(orientations):
            raise SystemExit(f"Missing iPhone or iPad orientations: {orientations}")
    print("Family", plist["UIDeviceFamily"], "minimum OS", plist.get("MinimumOSVersion"),
          "orientations", plist.get("UISupportedInterfaceOrientations"), flush=True)
    if not (app / plist["CFBundleExecutable"]).is_file():
        raise SystemExit(f"{sdk} executable missing.")
    archs = subprocess.check_output(["xcrun", "lipo", "-archs", app / plist["CFBundleExecutable"]], text=True)
    if "arm64" not in archs.split():
        raise SystemExit(f"Unexpected {sdk} architecture: {archs}")
    print("Executable architectures:", archs.strip(), flush=True)
    if not filecmp.cmp(app / f"{NAME}.pck", out / f"{NAME}.pck", shallow=False):
        raise SystemExit(f"{sdk} changed the bundled Godot data.")
    print("Verified", sdk, plist["CFBundleIdentifier"], app, flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("out", type=Path, help="Xcode export directory outside this checkout")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--check", choices=(*SDKS, "both"), help="Also compile unsigned Release builds")
    mode.add_argument("--refresh-pack", action="store_true", help="Refresh the PCK and launch screen without changing signing")
    args = parser.parse_args()
    out = args.out.expanduser().resolve()
    if sys.platform != "darwin":
        parser.error("Use a Mac with Xcode and the Godot 4.8 iOS export template.")
    if out == ROOT or ROOT in out.parents:
        parser.error("Choose an output directory outside this checkout.")
    editor = os.getenv("GODOT") or shutil.which("godot") or "/Applications/Godot.app/Contents/MacOS/Godot"
    project = out / f"{NAME}.xcodeproj"
    if args.refresh_pack:
        refresh_pack(editor, project)
        return
    out.mkdir(exist_ok=True, parents=True)
    if any(out.iterdir()):
        parser.error("Choose an empty directory to preserve existing Xcode changes.")
    run(editor, "--headless", "--path", ROOT, "--import")
    run(editor, "--headless", "--path", ROOT, "--export-release", PRESET, project)
    clean_team(project)
    remove_empty_usage_strings(project)
    if not (out / f"{NAME}.pck").is_file():
        raise SystemExit("Godot did not generate the offline data package.")
    with tempfile.TemporaryDirectory(dir=out.parent, prefix=".flevo-") as work:
        install_resources(launch_files(editor, project, Path(work)))
    print("Open in Xcode:", project, flush=True)
    if args.check:
        for target in SDKS if args.check == "both" else (args.check,):
            check_build(project, target)


if __name__ == "__main__":
    main()
