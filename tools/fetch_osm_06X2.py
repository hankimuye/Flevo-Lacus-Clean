"""Acquire a small local working extract for the Flevo Lacus viewer.

Run once with Python 3.10+ and a new directory, e.g. python3 tools/fetch_osm_06X2.py raw.
The public map endpoint is live. Existing XML and JSON pairs are verified
and reused. A later download may have different geometry and hashes.
Raw XML includes editor details and is not used or published by the viewer.

© OpenStreetMap contributors, https://www.openstreetmap.org/copyright
Data under the Open Database License 1.0, https://opendatacommons.org/licenses/odbl/1-0/
"""

import argparse
from datetime import datetime, timezone
import gzip
import hashlib
import json
from pathlib import Path
import time
from urllib.request import Request, urlopen
from xml.etree import ElementTree as ET

AREAS = {
    "oost": "5.637,52.646,5.657,52.680",
    "midden": "5.625,52.646,5.637,52.680",
    "west_noord": "5.613,52.663,5.625,52.680",
    "west_zuid": "5.613,52.646,5.625,52.663",
    "dorp_noord": "5.590,52.663,5.602,52.680",
    "dorp_zuid": "5.590,52.646,5.602,52.663",
    "kom_noord": "5.602,52.663,5.613,52.680",
    "kom_zuid": "5.602,52.646,5.613,52.663",
    "port": "5.619,52.641,5.639,52.646",
}
HEADERS = {
    "User-Agent": "FlevoLacus/0.99 (history viewer; https://github.com/hankimuye/Flevo-Lacus-Clean)",
    "Accept-Encoding": "gzip",
}


def fetch(folder, name, bounds):
    url = "https://api.openstreetmap.org/api/0.6/map?bbox=" + bounds
    xml = folder / (name + ".osm")
    meta = xml.with_suffix(".json")
    if xml.exists() or meta.exists():
        info = json.loads(meta.read_text(encoding="utf-8"))
        if info["url"] != url or info["sha256"] != hashlib.sha256(xml.read_bytes()).hexdigest():
            raise ValueError(f"Unexpected cached extract {xml}")
        print("Checked", xml.name)
        return
    print("GET", url, flush=True)
    with urlopen(Request(url, headers=HEADERS), timeout=90) as response:
        data = response.read()
        if response.headers.get("Content-Encoding") == "gzip":
            data = gzip.decompress(data)
        stamp = response.headers.get("Date")
    root = ET.fromstring(data)
    extent = root.find("bounds")
    keys = ("minlon", "minlat", "maxlon", "maxlat")
    if (root.tag != "osm" or root.find("error") is not None or extent is None
            or [float(extent.attrib[k]) for k in keys] != list(map(float, bounds.split(",")))):
        raise ValueError(f"Unexpected OSM response for {name}")
    info = {
        "url": url,
        "file": xml.name,
        "http_date": stamp,
        "received_utc": datetime.now(timezone.utc).isoformat(),
        "sha256": hashlib.sha256(data).hexdigest(),
        "encoding": root.attrib,
        "latest_object_timestamp": max(obj.get("timestamp", "") for obj in root),
        "counts": {k: len(root.findall(k)) for k in ("node", "way", "relation")},
    }
    xml.write_bytes(data)
    meta.write_text(json.dumps(info, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    time.sleep(1)


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("directory", nargs="?", type=Path, default=Path("raw"))
    folder = cli.parse_args().directory
    folder.mkdir(parents=True, exist_ok=True)
    for name, bounds in AREAS.items():
        fetch(folder, name, bounds)


if __name__ == "__main__":
    main()
