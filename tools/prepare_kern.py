"""Refresh the public-domain BAG cut. Standard GDAL Python bindings and pyproj.
Use a new PDOK request with --fetch or a folder containing bag_NNN.geojson pages.
The offline map uses OSM footprints in the eastern extension by default.
Use --all-bag with a full PDOK download to replace those footprints.
"""
import argparse
import base64
from collections import defaultdict
from hashlib import sha256
import json
from pathlib import Path
from urllib.parse import urlencode, urlparse
from urllib.request import Request, urlopen
import zlib

from osgeo import ogr
from pyproj import Transformer

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / 'data_oost_06X2'
BASE = 'https://api.pdok.nl/kadaster/bag/ogc/v2/collections/pand/items'
CRS = 'http://www.opengis.net/def/crs/EPSG/0/28992'
CORE = (166613, 517111, 171287, 521781)
FULL = (166613, 517111, 173100, 521781)


def fetch(folder, bbox):
    url = BASE + '?' + urlencode(dict(bbox=','.join(map(str, bbox)), crs=CRS,
                                     f='json', limit=1000, **{'bbox-crs': CRS}))
    folder.mkdir(parents=True, exist_ok=True)
    if list(folder.glob('bag_*.geojson')):
        raise ValueError("Choose a new directory for each snapshot")
    count = 0
    while url:
        if urlparse(url).netloc != 'api.pdok.nl' or urlparse(url).scheme != 'https' or count >= 200:
            raise ValueError("Unexpected pagination link")
        with urlopen(Request(url, headers={'User-Agent':'FlevoLacusClean/1.0'}), timeout=90) as reply:
            data = reply.read()
        obj = json.loads(data)
        if not obj.get('features'):
            raise ValueError('Empty page from PDOK')
        (folder / f'bag_{count:03d}.geojson').write_bytes(data)
        count += 1
        url = next((l['href'] for l in obj['links'] if l['rel']=='next'), None)


def polygon(points):
    ring = ogr.Geometry(ogr.wkbLinearRing)
    for x, z in points:
        ring.AddPoint_2D(x, z)
    ring.CloseRings()
    p = ogr.Geometry(ogr.wkbPolygon)
    p.AddGeometry(ring)
    return p


def cells(p):
    a,b,c,d = p.GetEnvelope()
    for i in range(int(a//50), int(b//50)+1):
        for j in range(int(c//50), int(d//50)+1):
            yield i,j


def index_east():
    index = defaultdict(list)
    rows = json.loads(zlib.decompress(base64.b64decode((DATA/'panden.b64').read_bytes())))
    for row in rows:
        points = []
        x = z = 0
        for dx,dz in zip(row[1::2],row[2::2]):
            x += dx
            z += dz
            points.append((x/10,z/10))
        p = polygon(points)
        if p.GetEnvelope()[0] < 2390:
            for cell in cells(p):
                index[cell].append(p)
    return index


def encode(rows):
    raw = json.dumps(rows, separators=(',',':')).encode('ascii')
    b = base64.b64encode(zlib.compress(raw,9))
    packed = b'\n'.join(b[i:i+112] for i in range(0,len(b),112))+b'\n'
    return packed, dict(length=len(raw),count=len(rows),sha256=sha256(packed).hexdigest())


def build(folder, all_bag=False):
    grid = json.loads((ROOT/'data_terrain_05J/manifest.json').read_text())['grid']
    c,s = grid['axes']
    origin = grid['origin']
    project = Transformer.from_crs(28992,3035,always_xy=True)

    def local(pt):
        e,n = project.transform(*pt[:2])
        a,b = e-origin['easting'], n-origin['northing']
        return c*a-s*b, -s*a-c*b

    existing = {} if all_bag else index_east()
    results = {'kern':{}}
    if all_bag:
        results['panden'] = {}
    receipts = []
    for source in sorted(folder.glob('bag_*.geojson')):
        raw = source.read_bytes()
        doc = json.loads(raw)
        receipts.append(dict(page=source.name,sha256=sha256(raw).hexdigest(),time=doc['timeStamp']))
        for f in doc['features']:
            a = f['properties']
            if a['status'] not in ('Pand in gebruik','Verbouwing pand','Pand in gebruik (niet ingemeten)','Sloopvergunning verleend'):
                continue
            if f['geometry']['type'] != 'Polygon':
                continue
            p = polygon([local(pt) for pt in f['geometry']['coordinates'][0]])
            if not p.IsValid() or p.GetArea()<4:
                continue
            x,z = p.Centroid().GetPoint()[:2]
            if not -200<x<3930 or not -2140<z<1730:
                continue
            if not all_bag and any(p.Intersection(q).GetArea()>.035*min(p.GetArea(),q.GetArea())
                                   for cell in cells(p) for q in existing.get(cell,())):
                continue
            layer = 'panden' if all_bag and x>2048 else 'kern'
            use = a.get('gebruiksdoel') or ''
            if 'industriefunctie' in use or 'winkelfunctie' in use or (z>540 and x<2800):
                kind = 2
            elif p.GetArea()>247 or 'onderwijsfunctie' in use or 'bijeenkomstfunctie' in use:
                kind = 3
            elif p.GetArea()<41:
                kind = 1
            else:
                kind = 0
            simple = p.SimplifyPreserveTopology(.18)
            ring = simple.GetGeometryRef(0)
            points = [(round(10*xx),round(10*zz)) for xx,zz in (q[:2] for q in ring.GetPoints()[:-1])]
            if len(set(points)) < 3:
                continue
            area = sum(u*t-v*w for (u,v),(w,t) in zip(points,points[1:]+points[:1]))
            if area<0:
                points.reverse()
            row = [kind]
            x0 = z0 = 0
            for x1,z1 in points:
                row.extend([x1-x0,z1-z0])
                x0,z0 = x1,z1
            results[layer][a['identificatie']] = row
    if len(results['kern'])<6000 or (all_bag and len(results['panden'])<1500):
        raise ValueError('Incomplete BAG coverage. No files were changed.')
    manifest = json.loads((DATA/'manifest.json').read_text())
    if not all_bag and manifest.get('bag',{}).get('east'):
        raise ValueError('Restore the OSM layer before refreshing the centre alone.')
    manifest['bag'] = dict(source=BASE,credit="Kadaster / PDOK, BAG", license='Public Domain Mark 1.0',
                           url='https://creativecommons.org/publicdomain/mark/1.0/',east=all_bag,
                           bbox_rd=FULL if all_bag else CORE,pages=receipts)
    for key,by_id in results.items():
        payload, entry = encode([by_id[k] for k in sorted(by_id)])
        (DATA/(key+'.b64')).write_bytes(payload)
        manifest['files'][key] = entry
        print(key, entry)
    if all_bag:
        manifest.pop('counts',None)
    (DATA/'manifest.json').write_text(json.dumps(manifest,indent=2,ensure_ascii=False)+'\n')


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('pages', type=Path)
    parser.add_argument('--fetch', action='store_true')
    parser.add_argument('--all-bag', action='store_true')
    args = parser.parse_args()
    if args.fetch:
        fetch(args.pages,FULL if args.all_bag else CORE)
    build(args.pages,args.all_bag)
