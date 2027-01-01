"""Maak en controleer de winkelbeelden van Flevo Lacus met Godot 4.8 stable."""
import argparse
from datetime import datetime
import hashlib
from html import escape
import json
import os
from pathlib import Path
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import zlib

ROOT = Path(__file__).resolve().parents[1]
SCRIPT = "res://tools/appstore_screenshots.gd"
SIZES = {"Mac": (2880, 1800), "iPhone": (2868, 1320), "iPad": (2752, 2064),
         "iPhone-medium": (2622, 1206)}
MARKER = "FLEVO_SHOT "


def run(editor, *arguments, log=None):
    command = [editor, *arguments]
    result = subprocess.run(command, cwd=ROOT, stdout=subprocess.PIPE,
                            stderr=subprocess.STDOUT, text=True, errors="replace", timeout=600)
    output = result.stdout
    if log is not None:
        log.write_text(output, encoding="utf-8")
    if result.returncode or "SCRIPT ERROR:" in output or "ERROR:" in output:
        errors = [line for line in output.splitlines() if "ERROR:" in line]
        raise ValueError("Godot stopte tijdens de controle of opname.\n" +
                         "\n".join(errors[:5] or output.splitlines()[-10:]))
    return output


def check_png(path, size):
    """Check the file actually written, including PNG chunk boundaries and CRCs."""
    data = path.read_bytes()
    if data[:8] != b"\x89PNG\r\n\x1a\n" or data[12:16] != b"IHDR":
        raise ValueError(f"{path.name} is geen PNG.")
    header = struct.unpack(">IIBB", data[16:26])
    if header != (*size, 8, 2):
        raise ValueError(f"{path.name} moet een RGB-afbeelding zijn van {size[0]} × {size[1]}.")
    pos = 8
    has_pixels = False
    while pos + 12 <= len(data):
        length, tag = struct.unpack_from(">I4s", data, pos)
        end = pos + 8 + length
        if end + 4 > len(data) or tag == b"tRNS":
            break
        if zlib.crc32(data[pos + 4:end]) != struct.unpack_from(">I", data, end)[0]:
            break
        if tag == b"IDAT" and length:
            has_pixels = True
        pos = end + 4
        if tag == b"IEND":
            if has_pixels and not length and pos == len(data):
                return hashlib.sha256(data).hexdigest()
            break
    raise ValueError(f"{path.name} is onvolledig, beschadigd of bevat transparantie.")


def capture(editor, profile, folder):
    checking = folder is None
    flags = ["--headless"] if checking else ["--windowed", "--audio-driver", "Dummy"]
    options = [profile, "-" if checking else str(folder / profile)]
    if not checking:
        (folder / profile).mkdir()
    if profile != "Mac":
        options.append("--ios-preview")
    if checking:
        options.append("--check")
    print(f"{profile} · {SIZES[profile][0]} × {SIZES[profile][1]} · atlas laden…", flush=True)
    output = run(editor, *flags, "--path", str(ROOT), "--resolution", "960x540",
                 "--fixed-fps", "30", "--quit-after", "600", "--script", SCRIPT, "--", *options,
                 log=None if checking else folder / "logs" / (profile + ".log"))
    shots = [json.loads(line[len(MARKER):]) for line in output.splitlines() if line.startswith(MARKER)]
    if len(shots) != 6:
        raise ValueError(f"{profile} · {len(shots)} van de 6 opnamen voltooid.")
    seen = set()
    for number, shot in enumerate(shots, 1):
        name = shot["file"]
        if (not re.fullmatch(f"{number:02d}-[A-Za-z0-9-]+[.]png", name)
                or (shot["width"], shot["height"]) != SIZES[profile]):
            raise ValueError(f"{profile} · controleer bestandsnaam of formaat van {name}.")
        if not checking:
            digest = check_png(folder / profile / name, SIZES[profile])
            if digest in seen:
                raise ValueError(f"{profile} · {name} is een dubbele opname.")
            seen.add(digest)
        print(f"  {number}  {shot['year']} · {shot['title']}", flush=True)
    return shots


def gallery(folder, groups):
    """Self-contained local index. The adjacent PNGs stay unmodified."""
    links, sections = [], []
    for profile, shots in groups.items():
        w, h = SIZES[profile]
        links.append(f'<a href="#{profile}">{profile}</a>')
        cards = []
        for shot in shots:
            url = f"{profile}/{shot['file']}"
            caption = escape(shot["title"])
            mode = "Grote kaart" if shot["wide"] else "Met uitleg"
            cards.append(f'<a class="shot" href="{url}"><img width="{w}" height="{h}" '
                         f'src="{url}" alt="{caption}"><div><strong>{caption}</strong>'
                         f'<span>{escape(shot["year"])} · {mode}</span></div></a>')
        sections.append(f'<section id="{profile}"><h2>{profile} <small>{w} × {h} px</small></h2>'
                        f'<article>{"".join(cards)}</article></section>')
    page = """<!doctype html><html lang="nl"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Flevo Lacus · Winkelbeelden</title>
<style>
*{box-sizing:border-box}body{margin:0 auto;padding:4vw;max-width:1640px;background:#f8f6ef;color:#102b36;
font:16px/1.5 system-ui,sans-serif}header{border-top:6px solid #ca0026}h1{font-size:clamp(36px,5vw,68px);
letter-spacing:-.05em;line-height:1.04;margin:.48em 0 .25em}p{max-width:74ch}nav{display:flex;flex-wrap:wrap;
gap:10px}a{color:inherit;text-decoration:none}nav a{padding:7px 16px;background:#123846;color:white;border-radius:6px}
section{padding-top:16px}article{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:22px}
small,span{font-size:14px;font-weight:450;color:#41616a}small{padding-left:12px}
.shot{background:white;border:1px solid #d5dad8;border-radius:8px;overflow:hidden}img{display:block;width:100%;height:auto}
.shot div{padding:12px 16px;display:flex;justify-content:space-between;gap:6px;flex-wrap:wrap}
a:hover,a:focus-visible{outline:3px solid #ca0026;outline-offset:2px}
@media(max-width:850px){article{grid-template-columns:1fr}}
</style><header><h1>Flevo Lacus</h1><p>Bekijk de zes momenten per schermformaat.
Klik op een beeld voor de originele PNG. Controleer de tekst, de kaart en de bediening.
Vergelijk de gesimuleerde mobiele indelingen vóór gebruik met de app op iPhone en iPad.</p></header>"""
    index = folder / "index.html"
    index.write_text(page + "<nav>" + "".join(links) + "</nav><main>" + "".join(sections)
                     + "</main></html>", encoding="utf-8")
    return index


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--profile", choices=SIZES, help="Maak alleen deze reeks.")
    parser.add_argument("--check", action="store_true", help="Test de scènes en indeling zonder PNG's.")
    parser.add_argument("--no-open", action="store_true", help="Open het overzicht niet automatisch.")
    args = parser.parse_args()
    editor = os.getenv("GODOT") or shutil.which("godot") or "/Applications/Godot.app/Contents/MacOS/Godot"
    if not re.search(r"^4\.8\.stable\b", run(editor, "--version"), re.M):
        raise ValueError("Kies Godot 4.8 stable via de omgevingsvariabele GODOT.")
    profiles = [args.profile] if args.profile else list(SIZES)
    folder = None
    if not args.check:
        base = ROOT.parent / "Flevo-Lacus-Screenshots"
        base.mkdir(exist_ok=True)
        folder = Path(tempfile.mkdtemp(prefix=datetime.now().strftime("%Y-%m-%d_%H-%M-%S_"), dir=base))
        (folder / "logs").mkdir()
        print(f"Uitvoermap · {folder}", flush=True)
    print("Godot leest de projectbestanden in…", flush=True)
    run(editor, "--headless", "--path", str(ROOT), "--import",
        log=folder / "logs/import.log" if folder else None)
    groups = {name: capture(editor, name, folder) for name in profiles}
    total = sum(len(items) for items in groups.values())
    if args.check:
        print(f"{total} scènes en indelingen gecontroleerd. Er zijn geen PNG’s gemaakt.")
        return
    index = gallery(folder, groups)
    print(f"{total} PNG’s gecontroleerd. Overzicht · {index}", flush=True)
    if sys.platform == "darwin" and not args.no_open:
        subprocess.run(["open", str(index)], check=False)


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, KeyError, struct.error, subprocess.TimeoutExpired) as exc:
        sys.exit(f"Opnamen gestopt · {exc}")
