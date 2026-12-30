"""Decode the independently downloadable eastern map and the Oude Straat trace.

Python 3.10+. No external packages for lossless JSON export. Optional --geojson
uses pyproj to transform the display coordinates into WGS84 longitude/latitude.
Data credit: © OpenStreetMap contributors, ODbL 1.0, and Kadaster / PDOK, BAG.
"""
import argparse
import base64
from hashlib import sha256
import json
from pathlib import Path
import zlib

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / 'data_oost_06X2'
KEYS = ('groen', 'wegen', 'later', 'panden', 'kern')


def read_rows(key, entry):
    raw = (DATA/(key+'.b64')).read_bytes()
    if sha256(raw).hexdigest() != entry['sha256']:
        raise ValueError(f'{key} checksum mismatch')
    decoded = zlib.decompress(base64.b64decode(b''.join(raw.split()),validate=True))
    rows = json.loads(decoded)
    if len(decoded) != entry['length'] or len(rows) != entry['count']:
        raise ValueError(f'{key} size mismatch')
    for row in rows:
        if len(row) < (5 if key in ('wegen','later') else 7) or len(row)%2 != 1 or any(type(v) is not int for v in row):
            raise ValueError(f'{key} invalid record')
    return rows


def features(rows, key, transform, source):
    items = []
    for row in rows:
        line = []
        x = z = 0
        for dx,dz in zip(row[1::2],row[2::2]):
            x += dx
            z += dz
            line.append(transform(x/10,z/10))
        if key in ('wegen','later'):
            shape = dict(type='LineString',coordinates=line)
        else:
            # The input Z axis points south. Reverse clockwise WGS84 exteriors.
            area = sum(x*v-u*y for (x,y),(u,v) in zip(line,line[1:]+line[:1]))
            if area < 0:
                line.reverse()
            shape = dict(type='Polygon',coordinates=[line+line[:1]])
        items.append(dict(type='Feature',properties=dict(kind=row[0],layer=key,source=source),geometry=shape))
    return items


def dump(path, data):
    path.write_text(json.dumps(data,ensure_ascii=False,separators=(',',':'))+'\n',encoding='utf-8')


def export(out,geojson=False):
    manifest = json.loads((DATA/'manifest.json').read_text(encoding='utf-8'))
    grid = json.loads((ROOT/'data_terrain_05J/manifest.json').read_text(encoding='utf-8'))['grid']
    road = json.loads((ROOT/'data_urk_alignment/manifest.json').read_text(encoding='utf-8'))['modern_road']
    if geojson:
        from pyproj import Transformer
        ll = Transformer.from_crs(3035,4326,always_xy=True)
        rd = Transformer.from_crs(28992,4326,always_xy=True)
        c,s = grid['axes']
        e,n = grid['origin']['easting'],grid['origin']['northing']
        def transform(x,z):
            return ll.transform(e+c*x-s*z,n-s*x-c*z)
    out.mkdir(parents=True,exist_ok=True)
    dump(out/'manifest.json',manifest)
    dump(out/'grid.json',grid)
    dump(out/'Oude_Straat.json',road)
    for key in KEYS:
        rows=read_rows(key,manifest['files'][key])
        dump(out/(key+'.json'),rows)
        if geojson:
            source=manifest['bag']['credit'] if key=='kern' or (key=='panden' and manifest['bag']['east']) else manifest['attribution']
            dump(out/(key+'.geojson'),dict(type='FeatureCollection',
                 features=features(rows,key,transform,source)))
        print(key,len(rows))
    if geojson:
        line=[rd.transform(x,y) for x,y in road['rd_trace_m']]
        dump(out/'Oude_Straat.geojson',dict(type='FeatureCollection',features=[
            dict(type='Feature',properties=dict(source=manifest['attribution'],name='Oude Straat'),
                 geometry=dict(type='LineString',coordinates=line))]))
    print('© OpenStreetMap contributors · https://www.openstreetmap.org/copyright')
    print('ODbL 1.0 · https://opendatacommons.org/licenses/odbl/1-0/')
    print('BAG · Kadaster / PDOK · Public Domain Mark 1.0')


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('out',type=Path)
    parser.add_argument('--geojson',action='store_true')
    args=parser.parse_args()
    export(args.out,args.geojson)
