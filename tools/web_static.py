"""Prepare the Godot HTML5 export for static hosts that limit size per asset."""
import hashlib
import json
from pathlib import Path
import re
import shutil
import sys

src, out = map(Path, sys.argv[1:])
out.mkdir(parents=True, exist_ok=True)
config=json.loads(re.search(r"const GODOT_CONFIG = (.*?);", (src / 'index.html').read_text())[1])
parts={}
for p in src.rglob('*'):
    if not p.is_file() or p.name in ('index.html', 'index.js'):
        continue
    q=out/p.relative_to(src)
    q.parent.mkdir(parents=True, exist_ok=True)
    if p.name not in ('index.wasm', 'index.pck'):
        shutil.copyfile(p,q)
        continue
    assert config['fileSizes'][p.name]==p.stat().st_size
    chunks=parts[p.name]=[]
    with p.open('rb') as stream:
        while data:=stream.read(12*1024**2):
            key=p.name+'-'+hashlib.sha256(data).hexdigest()[:16]+'.bin'
            (out/key).write_bytes(data)
            chunks.append([key,len(data)])
    rebuilt=hashlib.sha256()
    for key,_ in chunks:
        rebuilt.update((out/key).read_bytes())
    assert rebuilt.digest()==hashlib.sha256(p.read_bytes()).digest()
    print('Verified',p.name,p.stat().st_size,'in',len(chunks),'pieces')
# Route only the Godot preloader through the static-file reader.
loader=(src/'index.js').read_text()
needle='return fetch(file).then(function (response) {'
assert loader.count(needle)==1
(out/'index.js').write_text(loader.replace(needle,needle.replace('fetch(file)','window.flevoAsset(file)')))
markup=Path(__file__).with_name('web_07a.html').read_text()
(out/'index.html').write_text(markup.replace('__CONFIG__',json.dumps(config)).replace('__PARTS__',json.dumps(parts)).replace('__COMMIT__',(src/'revision.txt').read_text().strip()))
