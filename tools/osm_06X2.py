"""Prepare offline features for the eastern edge of Urk (OpenStreetMap, ODbL 1.0).
Run in the project root with Python 3, numpy, pyproj, GDAL and shapely 2.1+.
Pass raw OSM API tiles with receipts, then the folder of BAG pages. Work on a copy.
Only map shapes and category codes are retained. No editor or address data.
"""
import hashlib
import zipfile
import json
import sys
from pathlib import Path
from xml.etree import ElementTree as ET
import numpy as np
from pyproj import Transformer
from shapely.geometry import Polygon, LineString, box

OUT = Path("data_oost_06X2")
grid = json.loads(Path("data_terrain_05J/manifest.json").read_text())["grid"]
c, s = grid["axes"]
basis = np.array([[c, -s], [-s, -c]])
origin = [grid["origin"][key] for key in ("easting", "northing")]
pr = Transformer.from_crs(4326, 3035, always_xy=True)


def source(folder):
    points, ways, receipts = {}, {}, []
    for raw in sorted(Path(folder).glob("*.osm")):
        meta = json.loads(raw.with_suffix(".json").read_text())
        if hashlib.sha256(raw.read_bytes()).hexdigest() != meta["sha256"]:
            raise ValueError(f"Input hash mismatch for {raw.name}")
        receipts.append({k: meta[k] for k in ("url", "file", "http_date", "sha256")})
        root = ET.parse(raw).getroot()
        for node in root.iterfind("node"):
            points[int(node.get("id"))] = (float(node.get("lon")), float(node.get("lat")))
        for way in root.iterfind("way"):
            tags = {t.get("k"): t.get("v") for t in way.iterfind("tag")}
            if not tags.keys() & {"building", "highway", "landuse", "leisure", "natural", "waterway"}:
                continue
            ways[int(way.get("id"))] = (tags, [int(n.get("ref")) for n in way.iterfind("nd")])
        del root
    ll = np.array(list(points.values()))
    coords = (np.array(pr.transform(*ll.T)).T - origin) @ basis
    local = dict(zip(points, coords))
    return receipts, [(i, t, np.array([local[j] for j in nodes])) for i, (t, nodes) in sorted(ways.items()) if len(nodes)>1]

def extract(receipts, features):
    import shapely
    import collections
    import base64
    import zlib
    batches = collections.defaultdict(list)
    stats = collections.Counter()
    key = "data_terrain_05J/modern.rgf"
    packs = json.loads(Path("maps/index.json").read_text())
    for name in packs["packs"]:
        if not name.startswith("data_terrain_05J"):
            continue
        with zipfile.ZipFile(Path("maps") / name) as z:
            if key not in z.namelist():
                continue
            terrain = z.read(key)
        if hashlib.sha256(terrain).hexdigest() != packs["layers"][key]:
            raise ValueError("Terrain checksum mismatch")
        rg = np.frombuffer(terrain,"<f4").reshape(1025,1025,2)
        break
    else:
        raise ValueError("Missing " + key)
    # The meshes use a projected local distance in metres. Quantize XY
    # independently at 0.1 m for transport. This is not survey accuracy.
    def add(group, k, coords):
        a = np.rint(np.asarray(coords)*10).astype(int)
        a[1:] -= a[:-1].copy()
        batches[group].append([k,*a.flatten().tolist()])
    corridor = box(-85,-1820,4230,1770)
    extent = box(1840,-1540,3930,1725)
    lanes = {"primary":0,"secondary":0,"tertiary":0,"unclassified":1,
             "residential":1,"living_street":1,"service":2,"cycleway":3}
    for way, tags, xy in features:
        if "highway" in tags and tags.get("area")!="yes":
            h = tags["highway"]
            planned = h in ("proposed","construction")
            if planned: h=tags.get(h,"residential")
            if h not in lanes or tags.get("tunnel")=="yes":continue
            if tags.get("service") in ["driveway","parking_aisle","drive-through"]:continue
            if planned and not (xy[:,0].min()>1980 and xy[:,1].min()>205):continue
            if planned and (xy[:,0].max()>3800 or xy[:,1].max()>1700):continue
            # Use the separately modelled bridge instead of a second deck.
            if tags.get("bridge")=="yes" and xy[:,0].mean()<720:continue
            line=LineString(xy).intersection(corridor)
            for part in shapely.get_parts(line):
                if part.geom_type!="LineString" or part.length<1.:continue
                if lanes[h]>=2 and part.length<9.:continue
                add("later" if planned else "wegen",lanes[h]+(4 if tags.get("bridge")=="yes" else 0),part.simplify(.37).coords)
            continue
        if len(xy)<4 or not np.array_equal(xy[0],xy[-1]):continue
        p=Polygon(xy)
        if p.area<16 or not p.is_valid or len(p.interiors):continue
        if "building" in tags:
            if not extent.contains(p):continue
            k=tags["building"]
            if k in ["ruins","greenhouse","roof","no","houseboat","proposed","collapsed","demolished"]:continue
            if k=="construction" or tags.get("construction"):continue
            if p.area<24:continue
            x,z=p.centroid.coords[0]
            if rg[round(z/8)+512,round(x/8)+512,0]<.5:
                stats['shore']+=1
                continue
            if k in ("industrial","commercial","office","retail") or (z>540 and x<2800):kind=2
            elif k in ("school","college","sports_hall","apartments","church") or p.area>247:kind=3
            elif k in ("shed","garage","service","garages") or p.area<41:kind=1
            else:kind=0
            # Never add the extruded placeholder houses to a partially
            # built site. Use only OSM's completed building footprints.
            poly=shapely.set_precision(p.simplify(.29),.1)
            if poly.geom_type!="Polygon" or poly.is_empty:continue
            if poly.bounds[0] < 2211:continue
            poly=shapely.orient_polygons(poly)
            add("panden",kind,poly.exterior.coords[:-1])
            stats['haven' if z>1400 else 'zuid' if z>520 else 'noord']+=1
        elif (tags.get("leisure")=="pitch" or tags.get("landuse") in ("grass","forest")
                or tags.get("natural") in ["scrub","wood"] or tags.get("leisure")=="park"):
            if not box(300,-1130,3550,1460).contains(p) or p.area<195:continue
            k=1 if tags.get("leisure")=="pitch" else (2 if tags.get("natural") or tags.get("landuse")=="forest" else 0)
            poly=shapely.set_precision(p.simplify(1.3),.1)
            if poly.geom_type=="Polygon" and not poly.is_empty:add("groen",k,poly.exterior.coords[:-1])
    # A small, lossless, plain text container for the offline database.
    OUT.mkdir(exist_ok=True)
    files={}
    for name, rows in sorted(batches.items()):
        raw=json.dumps(rows,separators=(',',':')).encode('ascii')
        data=base64.b64encode(zlib.compress(raw,9))
        data=b'\n'.join(data[i:i+112] for i in range(0,len(data),112))+b'\n'
        (OUT/(name+'.b64')).write_bytes(data)
        files[name]=dict(count=len(rows),length=len(raw),sha256=hashlib.sha256(data).hexdigest())
        print(name,len(rows),len(data),collections.Counter(r[0] for r in rows))
    meta=dict(attribution="© OpenStreetMap contributors",url="https://www.openstreetmap.org/copyright",
              license="ODbL 1.0",license_url="https://opendatacommons.org/licenses/odbl/1-0/",
              source=receipts,columns="type, x, z, dx, dz, ... (0.1 m, east/south, terrain 05J)",
              stream="base64 zlib JSON",counts=dict(stats),files=files)
    (OUT/"manifest.json").write_text(json.dumps(meta,indent=2,ensure_ascii=False)+'\n')
    print(stats)

if __name__=="__main__":
    from prepare_kern import build
    if len(sys.argv)!=3 or not list(Path(sys.argv[2]).glob("bag_*.geojson")):
        sys.exit("Usage: python3 tools/osm_06X2.py OSM_FOLDER BAG_FOLDER")
    extract(*source(sys.argv[1]))
    build(Path(sys.argv[2]))
