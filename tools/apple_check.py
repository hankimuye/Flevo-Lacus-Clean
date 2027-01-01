"""Controleer de broncode en de lokale Apple-bouwomgeving zonder te ondertekenen."""
import argparse
import configparser
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import sys
import zipfile

import map_packs

ROOT = Path(__file__).resolve().parents[1]
BUNDLE = "io.github.hankimuye.flevolacus"
ICON = "res://assets/flevo_lacus_icon.png"
STORE = "macOS App Store"
MOBILE = "iOS Native"


def settings(path):
    cfg = configparser.ConfigParser(interpolation=None)
    # Godot may add a preamble, including config_version, before the first section.
    cfg.read_string("[header]\n" + (ROOT / path).read_text(encoding="utf-8"))
    return {s: {k: v.strip('"') for k, v in cfg[s].items()} for s in cfg.sections()}


def preset(presets, name):
    hits = [s for s, values in presets.items() if values.get("name") == name]
    if len(hits) != 1:
        raise ValueError(f"Verwacht precies één profiel met de naam {name}.")
    return presets[hits[0] + ".options"]


def require(values, expected, label):
    for key, value in expected.items():
        if values.get(key) != value:
            raise ValueError(f"{label} · controleer {key} (verwacht {value}).")


def check_bundle(plist, name):
    options = preset(settings("export_presets.cfg"), name)
    require(plist, {"CFBundleIdentifier": BUNDLE,
                    "CFBundleShortVersionString": options["application/short_version"],
                    "CFBundleVersion": options["application/version"]}, name)


def check_project():
    app = settings("project.godot")["application"]
    require(app, {"config/name": "Flevo Lacus", "config/icon": ICON}, "Godot")
    presets = settings("export_presets.cfg")
    mobile, mac = preset(presets, MOBILE), preset(presets, STORE)
    for name, options in [(MOBILE, mobile), (STORE, mac)]:
        require(options, {"application/bundle_identifier": BUNDLE,
                          "application/short_version": app["config/version"]}, name)
        build = options["application/version"]
        if not re.fullmatch(r"[1-9][0-9]*", build):
            raise ValueError(f"{name} · verwacht een positief geheel buildnummer.")
        print(f"{name} · {BUNDLE} · versie {app['config/version']} · build {build}")
    require(mobile, {"application/targeted_device_family": "2", "architectures/arm64": "true",
                     "application/export_project_only": "true", "application/export_method_release": "0",
                     "icons/app_store_1024x1024": ICON, "icons/icon_1024x1024": ICON}, MOBILE)
    require(mac, {"application/icon": ICON, "binary_format/architecture": "universal",
                  "export/distribution_type": "2", "codesign/codesign": "3",
                  "codesign/entitlements/app_sandbox/enabled": "true"}, STORE)
    if preset(presets, "macOS Local")["application/bundle_identifier"] == BUNDLE:
        raise ValueError("Gebruik voor lokale tests een eigen Bundle ID.")
    png = (ROOT / ICON[6:]).read_bytes()
    if (png[:8] != b"\x89PNG\r\n\x1a\n" or len(png) < 26
            or struct.unpack(">IIBB", png[16:26]) != (1024, 1024, 8, 2) or b"tRNS" in png):
        raise ValueError("Controleer het winkelicoon (1024 × 1024, RGB, zonder transparantie).")
    credits = (ROOT / "scripts/source_credits.gd").read_text(encoding="utf-8")
    for page in ("PRIVACY.md", "SUPPORT.md"):
        url = f"https://github.com/hankimuye/Flevo-Lacus-Clean/blob/apple-1.0/{page}"
        if f"[url={url}]" not in credits or "mailto:" not in (ROOT / page).read_text(encoding="utf-8"):
            raise ValueError(f"Controleer de verwijzing en het contactadres in {page}.")
    print("Icoon, privacy- en hulplinks aanwezig.")
    map_packs.inspect()


def check_mac():
    if sys.platform != "darwin":
        raise ValueError("Voer deze controle uit op de Mac of kies --project-only.")
    godot = os.getenv("GODOT") or shutil.which("godot") or "/Applications/Godot.app/Contents/MacOS/Godot"
    checks = [
        ("Godot 4.8 stable", [godot, "--version"], r"^4\.8\.stable\b"),
        ("Xcode 26 of hoger", ["xcodebuild", "-version"], r"^Xcode (?:2[6-9]|[3-9]\d)\b"),
        ("iOS SDK 26 of hoger", ["xcrun", "--sdk", "iphoneos", "--show-sdk-version"], r"^(?:2[6-9]|[3-9]\d)\b"),
        ("macOS SDK", ["xcrun", "--sdk", "macosx", "--show-sdk-version"], r"^\d+"),
    ]
    failed = []
    for label, command, pattern in checks:
        try:
            response = subprocess.run(command, capture_output=True, text=True, timeout=30, check=True)
            version = response.stdout.strip().splitlines()[0]
            print(f"{label} · {version}")
            if not re.match(pattern, version):
                failed.append(label)
        except (OSError, subprocess.SubprocessError, IndexError):
            failed.append(label)
    templates = Path.home() / "Library/Application Support/Godot/export_templates/4.8.stable"
    for filename in ["ios.zip", "macos.zip"]:
        if not zipfile.is_zipfile(templates / filename):
            failed.append("Godot-exporttemplate " + filename)
        else:
            print("Exporttemplate aanwezig ·", filename)
    if failed:
        raise ValueError("Controleer op je Mac · " + ", ".join(failed))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--project-only", action="store_true", help="Sla de Mac-controles over.")
    try:
        args = parser.parse_args()
        check_project()
        if not args.project_only:
            check_mac()
    except (OSError, ValueError, KeyError, configparser.Error, zipfile.BadZipFile) as exc:
        sys.exit(f"Controle mislukt · {exc}")
    print("Controle geslaagd. Apple-registratie, ondertekening en apparaattests staan hier los van.")
