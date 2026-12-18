"""Keep Sasuke's original vertex weights and inverse bind matrices with Blender's animated joints."""
import json
import struct
from pathlib import Path

def read(path):
    data = path.read_bytes()
    size = struct.unpack_from('<I', data, 12)[0]
    return json.loads(data[20:20 + size]), data[28 + size:]

folder = Path('assets/characters')
dst = folder / 'sasuke_anim.glb'
src, raw = read(next(folder.glob('*sasuke*.glb')))
anim, frames = read(dst)
nodes = anim['nodes']
indices = {node['name']: i for i, node in enumerate(nodes)}
skin = src['skins'][0]
skin['joints'] = [indices[src['nodes'][i]['name']] for i in skin['joints']]
skin.pop('skeleton', None)
for node in nodes:
    if 'mesh' in node:
        node['mesh'] = next(n['mesh'] for n in src['nodes'] if n.get('name') == node['name'])
for sampler in anim['animations'][0]['samplers']:
    for k in ['input', 'output']:
        sampler[k] += len(src['accessors'])
for acc in anim['accessors']:
    acc['bufferView'] += len(src['bufferViews'])
for v in anim['bufferViews']:
    v['byteOffset'] = v.get('byteOffset', 0) + len(raw)
src['accessors'] += anim['accessors']
src['bufferViews'] += anim['bufferViews']
src.update(nodes=nodes, skins=[skin], animations=anim['animations'], scenes=anim['scenes'], scene=0)
raw += frames
src['buffers'] = [{'byteLength': len(raw)}]
doc = json.dumps(src, separators=(',', ':')).encode()
doc += b' ' * (-len(doc) % 4)
dst.write_bytes(
    struct.pack('<4sIII4s', b'glTF', 2, 28 + len(doc) + len(raw), len(doc), b'JSON')
    + doc
    + struct.pack('<I4s', len(raw), b'BIN\0')
    + raw
)
print("SASUKE_BIND_DONE", dst, dst.stat().st_size)
