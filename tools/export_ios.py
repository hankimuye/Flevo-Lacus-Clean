"""Generate a native, unprovisioned Xcode project with Godot 4.8 on macOS."""
import argparse
import filecmp
import os
from pathlib import Path
import plistlib
import shutil
import subprocess
import sys

from apple_check import MOBILE, check_bundle

ROOT = Path(__file__).resolve().parents[1]
NAME = "FlevoLacus"
PRESET = MOBILE
SDKS = {"device": ("iphoneos", "iOS"), "simulator": ("iphonesimulator", "iOS Simulator")}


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
    remove_empty_usage_strings(project)
    if not (out / f"{NAME}.pck").is_file():
        raise SystemExit("Godot did not generate the offline data package.")
    print("Open in Xcode:", project, flush=True)
    if args.check:
        for target in SDKS if args.check == "both" else (args.check,):
            check_build(project, target)


if __name__ == "__main__":
    main()
