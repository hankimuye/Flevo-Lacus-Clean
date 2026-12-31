"""Resample NOAA ETOPO5 into the existing EPSG:3035 continental atlas.

Usage: python tools/hoogte_07C.py path/to/ETOPO5.DAT
Needs numpy, scipy and pyproj only to regenerate the checked-in map.
"""
import base64
import hashlib
import json
from pathlib import Path
import sys
import zlib

import numpy as np
from pyproj import Transformer
from scipy.ndimage import gaussian_filter, map_coordinates

ROOT = Path(__file__).resolve().parents[1]
SOURCE = "https://github.com/NCAR/geocat-datafiles/blob/ad7bedcc2a14a37f08da1a5ce3f0859ad9e51023/binary_files/ETOPO5.DAT"
SHA = "471d3dd534144aa9a6551fe3e76320a06a45dade6fd8d45f7d6ad981d59f93c3"


def build(path):
    raw = Path(path).read_bytes()
    if hashlib.sha256(raw).hexdigest() != SHA:
        raise ValueError("Expected the original big-endian NOAA ETOPO5.DAT")
    heights = np.frombuffer(raw, dtype=">i2").reshape(2160, 4320)
    grid = json.loads((ROOT / "data_glacial_05E/manifest.json").read_text())["grid"]
    offsets = (np.arange(grid["cells"]) + .5) * grid["spacing_m"] - .5 * grid["extent_m"]
    x, y = np.meshgrid(offsets, offsets)
    projection = Transformer.from_crs(grid["projection"], "EPSG:4326", always_xy=True)
    lon, lat = projection.transform(grid["origin_easting"] + x, grid["origin_northing"] - y)
    # Grid starts at 90N, 0E and proceeds eastwards in 5' increments.
    # A periodic longitude avoids a discontinuity at the Greenwich meridian.
    z = map_coordinates(heights, [(90 - lat) * 12, lon * 12],
                        order=1, mode="grid-wrap", output=np.float64)
    # Remove bathymetry and small modern changes. No modern coastline is stored.
    # Soften the 5' source and leave the finer Dutch ridge model alone.
    z = gaussian_filter(np.maximum(0, z - 50), 1.15)
    u = np.clip((np.hypot(x, y) - 115000) / 55000, 0, 1)
    z *= u * u * (3 - 2 * u)
    h = np.clip((z / 1750) ** .72, 0, 1)
    south, east = np.gradient(z)
    # Geographic NW light, independent of the camera's bearing.
    illumination = np.tanh((south + east) / 80)
    bands = np.stack((255 * h, 128 + 127 * illumination), axis=-1)
    pixels = np.rint(bands).astype("u1").tobytes()
    data = {
        "source": "NOAA NGDC ETOPO5, 5 arc minutes, 1993",
        "url": SOURCE,
        "sha256": SHA,
        "grid": grid,
        "bands": ["relative height", "NW hillshade, neutral = 128"],
        "encoding": "base64 zlib u8 interleaved",
        "data": base64.b64encode(zlib.compress(pixels, 9)).decode("ascii"),
    }
    out = ROOT / "data_hoogte_07C/europa.json"
    out.write_text(json.dumps(data, indent=2) + "\n")


if __name__ == "__main__":
    build(sys.argv[1])
