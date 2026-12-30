"""Generate a native, unprovisioned Xcode project with Godot 4.8 on macOS."""
import argparse
import filecmp
import os
from pathlib import Path
import plistlib
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
NAME = "FlevoLacus"
PRESET = "iOS Native"
SDKS = {"simulator": ("iphonesimulator", "iOS Simulator"), "device": ("iphoneos", "iOS")}


def run(*args):
    print("+", *args, flush=True)
    subprocess.run(args, cwd=ROOT, check=True)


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


def check_build(project, target):
    sdk, platform = SDKS[target]
    out = project.parent
    derived = out.with_name(out.name + "-build") / target
    run("xcodebuild", "-quiet", "-project", project, "-scheme", NAME,
        "-configuration", "Release", "-sdk", sdk, "-destination", f"generic/platform={platform}",
        "-derivedDataPath", derived, "CODE_SIGNING_ALLOWED=NO", "CODE_SIGNING_REQUIRED=NO",
        "CODE_SIGN_IDENTITY=", "DEVELOPMENT_TEAM=", "build")
    app = derived / "Build" / "Products" / f"Release-{sdk}" / f"{NAME}.app"
    plist = plistlib.loads((app / "Info.plist").read_bytes())
    if set(plist.get("UIDeviceFamily", ())) != {1, 2}:
        raise SystemExit(f"{sdk} did not build for both iPhone and iPad.")
    if not (app / plist["CFBundleExecutable"]).is_file():
        raise SystemExit(f"{sdk} executable missing.")
    if not filecmp.cmp(app / f"{NAME}.pck", out / f"{NAME}.pck", shallow=False):
        raise SystemExit(f"{sdk} changed the bundled Godot data.")
    print("Verified", sdk, plist["CFBundleIdentifier"], app, flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("out", type=Path, help="Empty directory outside this checkout")
    parser.add_argument("--check", choices=(*SDKS, "both"), help="Also compile unsigned Release builds")
    args = parser.parse_args()
    out = args.out.expanduser().resolve()
    if sys.platform != "darwin":
        parser.error("Use a Mac with Xcode and the Godot 4.8 iOS export template.")
    if out == ROOT or ROOT in out.parents:
        parser.error("Choose an output directory outside this checkout.")
    out.mkdir(exist_ok=True, parents=True)
    if any(out.iterdir()):
        parser.error("Choose an empty directory to preserve existing Xcode changes.")
    editor = os.getenv("GODOT") or shutil.which("godot") or "/Applications/Godot.app/Contents/MacOS/Godot"
    project = out / f"{NAME}.xcodeproj"
    run(editor, "--headless", "--path", ROOT, "--import")
    run(editor, "--headless", "--path", ROOT, "--export-release", PRESET, project)
    clean_team(project)
    if not (out / f"{NAME}.pck").is_file():
        raise SystemExit("Godot did not generate the offline data package.")
    print("Open in Xcode:", project, flush=True)
    if args.check:
        for target in SDKS if args.check == "both" else (args.check,):
            check_build(project, target)


if __name__ == "__main__":
    main()
