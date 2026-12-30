"""Read and rebuild the offline map layers. Python 3.10+, no external packages."""
import argparse
from collections import defaultdict
from hashlib import sha256
from pathlib import Path, PurePosixPath
import json
import shutil
import tempfile
import zipfile
import zlib

ROOT = Path(__file__).resolve().parents[1]
PACKS = ROOT / "maps"
INDEX = PACKS / "index.json"
# Split large, contiguous grids into four equal strips of whole rows.
STRIPS = {"data_glacial_05E/ages.rgf", "data_weichsel_05F/climate.rgh"}
TARGET = 7_100_000


def validate(name):
    p = PurePosixPath(name)
    if (not name.startswith("data_") or len(p.parts) < 2 or ".." in p.parts
            or "\\" in name or name != str(p) or ":" in name):
        raise ValueError(f"Invalid map path {name!r}")


def checksum(data):
    return sha256(data).hexdigest()


def inspect(dest=None):
    index = json.loads(INDEX.read_text(encoding="utf8"))
    seen = set()
    pieces = defaultdict(list)
    if dest:
        dest.mkdir(parents=True, exist_ok=False)
    for archive in index["packs"]:
        if archive != Path(archive).name or not archive.endswith(".zip"):
            raise ValueError(archive)
        path = PACKS / archive
        if checksum(path.read_bytes()) != index["packs"][archive]:
            raise ValueError(f"Changed archive: {path}")
        with zipfile.ZipFile(path) as package:
            for member in package.infolist():
                name = member.filename
                validate(name)
                if name in seen:
                    raise ValueError(f"Duplicate: {name}")
                seen.add(name)
                base, sep, number = name.rpartition(".strip")
                if sep and base in STRIPS and number in ("0", "1", "2", "3"):
                    pieces[base].append((int(number), archive, name))
                else:
                    pieces[name].append((0, archive, name))
    if pieces.keys() != index["layers"].keys():
        raise ValueError("Inconsistent map catalogue")
    for name, parts in sorted(pieces.items()):
        if sorted(i for i, _, _ in parts) != (list(range(4)) if name in STRIPS else [0]):
            raise ValueError(f"Missing strip: {name}")
        digest = sha256()
        if dest:
            (dest / name).parent.mkdir(exist_ok=True, parents=True)
        for _, archive, member in sorted(parts):
            with zipfile.ZipFile(PACKS / archive) as pack:
                raw = pack.read(member)
            digest.update(raw)
            if dest:
                with (dest / name).open("ab") as out:
                    out.write(raw)
        if digest.hexdigest() != index["layers"][name]:
            raise ValueError(f"Layer differs: {name}")
    print(f"Verified {len(pieces)} layers in {len(index['packs'])} offline ZIP files.")


def build(source, names):
    groups = defaultdict(list)
    record = {"packs": {}, "layers": {}}
    for name in sorted(names):
        validate(name)
        groups[name.split("/")[0]].append(name)
    with tempfile.TemporaryDirectory() as tmp:
        for group, paths in sorted(groups.items()):
            volumes = [[]]
            used = 0
            for name in paths:
                blob = (source / name).read_bytes()
                record["layers"][name] = checksum(blob)
                count = 4 if name in STRIPS else 1
                if not blob or len(blob) % count:
                    raise ValueError(f"Bad layer length: {name}")
                length = len(blob) // count
                for i in range(count):
                    raw = blob[i*length:(i+1)*length]
                    size = len(zlib.compress(raw, 6)) + 180
                    if used and used + size > TARGET:
                        volumes.append([])
                        used = 0
                    volumes[-1].append((name if count == 1 else name + f".strip{i}", raw))
                    used += size
            for i, volume in enumerate(volumes):
                label = group + (f"-{i+1:02d}" if len(volumes)>1 else "") + ".zip"
                path = Path(tmp) / label
                with zipfile.ZipFile(path,"w") as archive:
                    for name, data in volume:
                        info = zipfile.ZipInfo(name,(2026,1,1,0,0,0))
                        info.external_attr = 0o100644 << 16
                        archive.writestr(info,data,compress_type=zipfile.ZIP_DEFLATED,compresslevel=6)
                record["packs"][label] = checksum(path.read_bytes())
        PACKS.mkdir(exist_ok=True)
        old = json.loads(INDEX.read_text(encoding="utf8"))["packs"] if INDEX.exists() else {}
        for label in record["packs"]:
            shutil.copyfile(Path(tmp) / label, PACKS / label)
        INDEX.write_text(json.dumps(record, indent=2, sort_keys=True)+"\n", encoding="utf8")
        for obsolete in set(old) - set(record["packs"]):
            if Path(obsolete).name == obsolete and obsolete.startswith("data_") and obsolete.endswith(".zip"):
                (PACKS / obsolete).unlink(missing_ok=True)
    inspect()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    tasks = parser.add_subparsers(dest="task", required=True)
    tasks.add_parser("check")
    tasks.add_parser("unpack").add_argument("destination", type=Path, help="New directory outside the checkout")
    tasks.add_parser("repack").add_argument("source", type=Path, help="Directory previously created by unpack")
    args = parser.parse_args()
    if args.task == "repack":
        build(args.source, json.loads(INDEX.read_text(encoding="utf8"))["layers"])
    elif args.task == "unpack":
        if args.destination.resolve().is_relative_to(ROOT):
            parser.error("Choose a new folder outside the project.")
        inspect(args.destination)
    else:
        inspect()
