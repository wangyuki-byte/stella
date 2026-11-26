#!/usr/bin/env python3
"""Independent read-only offline Stella furniture validator. Always run python -I.

 python -I tools/stella_decor/validate_decor.py
 python -I tools/stella_decor/validate_decor.py --sections catalog,lua,hooks
 python -I tools/stella_decor/validate_decor.py --selftest

Reads project inputs and installed DST scripts.zip. Requires Pillow/lupa.lua51.
Never imports generation/build tools, reads keys, extracts archives, invokes
processes, generates images or deletes files. Only writes validation_report.json.
Partial sections and missing inputs never claim complete acceptance. Real Lua
source executes with strict engine mocks on server/client branches, using the
installed MakePlacer, obstacle physics, filter and container-widget functions.
This validates contracts, not native rendering or real multiplayer replication.
"""
from __future__ import annotations
import argparse
from collections import Counter
from datetime import datetime, timezone
import hashlib
import io
import json
import math
from pathlib import Path, PurePosixPath
import re
import struct
import sys
import xml.etree.ElementTree as ET
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[2]
SECTIONS = {'catalog', 'engine', 'art', 'lua', 'hooks', 'assets', 'integration'}
KINDS = {'decor', 'storage', 'light', 'fence', 'gate'}
NAME_RE = re.compile(r'stella_decor_[a-z0-9]+(?:_[a-z0-9]+)*\Z')
CLIPS = {'decor': {'idle'}, 'light': {'idle', 'idle_on', 'idle_off'}, 'fence': {'idle', 'hit'},
         'storage': {'idle', 'closed', 'open', 'opening', 'closing', 'hit'},
         'gate': {'idle', 'closed', 'opened', 'opening', 'closing', 'hit_closed', 'hit_open'}}
HOOKS = ('scripts/core_stella/hooks/stella_decor.lua', 'hooks/stella_decor.lua')
MAX_BINARY = 64 * 1024 * 1024


def demand(ok, message):
    if not ok: raise ValueError(message)


def finite(value):
    return isinstance(value, (int, float)) and not isinstance(value, bool) and math.isfinite(value)


def digest(data): return hashlib.sha256(data).hexdigest()


def json_read(path): return json.loads(path.read_text(encoding='utf-8-sig'))


def safe_relative(name):
    demand(isinstance(name, str) and '\\' not in name, 'expected forward-slash relative path')
    path = PurePosixPath(name)
    demand(not path.is_absolute() and '..' not in path.parts and ':' not in name, f'unsafe path: {name!r}')
    return path


def load_rows(path, expected):
    data = json_read(path)
    rows = data if isinstance(data, list) else data.get('items', data.get('furniture')) if isinstance(data, dict) else None
    demand(isinstance(rows, list), 'catalog must be list / {items: [...]} / {furniture: [...]}')
    demand(len(rows) == expected, f'expected {expected} catalog entries, got {len(rows)}')
    ids, names = set(), set()
    for row in rows:
        demand(isinstance(row, dict), 'catalog entry is not an object')
        name, ident = row.get('prefab'), row.get('id')
        demand(isinstance(name, str) and NAME_RE.fullmatch(name), f'invalid prefab slug: {name!r}')
        demand(name not in names, f'duplicate prefab: {name}'); names.add(name)
        demand(isinstance(ident, str) and ident.strip() and ident not in ids, f'missing/duplicate ID: {ident!r}'); ids.add(ident)
        demand(row.get('kind') in KINDS, f'{name}: invalid kind')
        for field in ('name', 'category', 'description'):
            demand(isinstance(row.get(field), str) and row[field].strip(), f'{name}: missing {field}')
        for field in ('width', 'height'):
            demand(type(row.get(field)) is int and 16 <= row[field] <= 4096, f'{name}: invalid {field}')
        demand(finite(row.get('world_height')) and 0 < row['world_height'] <= 4096, f'{name}: invalid world_height')
        materials = row.get('pickup_materials')
        demand(isinstance(materials, list) and materials, f'{name}: empty crafting costs')
        seen = set()
        for pair in materials:
            demand(isinstance(pair, list) and len(pair) == 2, f'{name}: invalid material pair')
            material, count = pair
            demand(isinstance(material, str) and re.fullmatch(r'[a-z][a-z0-9_]*', material), f'{name}: invalid material ID')
            demand(type(count) is int and 0 < count <= 100, f'{name}: material count must be positive integer <=100')
            demand(material not in seen, f'{name}: duplicate material {material}'); seen.add(material)
        if row['kind'] == 'storage':
            demand(type(row.get('storage_slots')) is int and 0 < row['storage_slots'] <= 80, f'{name}: invalid storage_slots')
        if row['kind'] == 'light':
            demand(finite(row.get('light_radius')) and 0 < row['light_radius'] <= 50, f'{name}: invalid light_radius')
    return rows


class Reader:
    def __init__(self, data):
        demand(len(data) <= MAX_BINARY, 'binary exceeds 64MiB'); self.data, self.pos = data, 0
    def take(self, count):
        demand(0 <= count <= len(self.data) - self.pos, 'truncated binary')
        out = self.data[self.pos:self.pos + count]; self.pos += count; return out
    def unpack(self, fmt): return struct.unpack('<' + fmt, self.take(struct.calcsize('<' + fmt)))
    def count(self, limit=100_000):
        value = self.unpack('I')[0]; demand(value <= limit, f'binary count {value} exceeds {limit}'); return value
    def string(self):
        value = self.take(self.count(4096)).decode('utf-8'); demand('\x00' not in value, 'NUL in binary name'); return value
    def names(self):
        result = {}
        for _ in range(self.count()):
            key, value = self.unpack('I')[0], self.string()
            demand(key not in result, 'duplicate binary string hash')
            demand(hash_name(value) == key, f'incorrect hash for {value!r}'); result[key] = value
        demand(self.pos == len(self.data), 'unexpected binary trailer'); return result


def hash_name(name):
    out = 0
    for char in name.lower(): out = (ord(char) + (out << 6) + (out << 16) - out) & 0xFFFFFFFF
    return out


def parse_build(data):
    r = Reader(data)
    demand(r.take(4) == b'BILD' and r.unpack('I')[0] == 6, 'expected genuine BILD v6')
    ns, nf = r.unpack('II'); demand(0 < ns <= 4096 and 0 < nf <= 100_000, 'invalid BILD counts')
    name, atlases = r.string(), [r.string() for _ in range(r.count(64))]
    demand(atlases and len(atlases) == len(set(atlases)), 'missing/duplicate BILD atlas')
    symbols = {}
    for _ in range(ns):
        key = r.unpack('I')[0]; demand(key not in symbols, 'duplicate BILD symbol')
        frames = []
        for _ in range(r.count()):
            f = dict(zip(('frame', 'duration', 'x', 'y', 'w', 'h', 'start', 'count'), r.unpack('IIffffII')))
            demand(f['duration'] > 0 and f['w'] > 0 and f['h'] > 0, 'invalid BILD size/duration')
            demand(all(math.isfinite(f[k]) for k in ('x', 'y', 'w', 'h')), 'nonfinite BILD bounds'); frames.append(f)
        demand(frames, 'empty BILD symbol')
        demand([f['frame'] for f in frames] == sorted({f['frame'] for f in frames}), 'duplicate/unsorted BILD frame')
        symbols[key] = frames
    vertices = [r.unpack('6f') for _ in range(r.count(1_000_000))]; names = r.names()
    demand(vertices and all(math.isfinite(v) for p in vertices for v in p), 'invalid BILD vertices')
    demand(sum(len(fs) for fs in symbols.values()) == nf, 'BILD header frame count mismatch')
    for key, frames in symbols.items():
        demand(key in names, f'unresolved BILD symbol {key}')
        for f in frames:
            demand(f['count'] > 0 and f['count'] % 3 == 0 and f['start'] + f['count'] <= len(vertices), 'invalid BILD triangles')
            for start in range(f['start'], f['start'] + f['count'], 3):
                a, b, c = vertices[start:start + 3]
                cross = (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
                demand(cross > 1e-6, 'back-facing/degenerate BILD triangle; native mesh ray tests require positive winding')
    for p in vertices:
        demand(-.001 <= p[3] <= 1.001 and -.001 <= p[4] <= 1.001, 'BILD UV outside atlas')
        demand(abs(p[5] - round(p[5])) < .001 and 0 <= round(p[5]) < len(atlases), 'invalid BILD atlas index')
    return {'name': name, 'atlases': atlases, 'symbols': symbols, 'names': names}


def parse_anim(data):
    r = Reader(data)
    demand(r.take(4) == b'ANIM' and r.unpack('I')[0] == 4, 'expected genuine ANIM v4')
    ne, nf, nev, nc = r.unpack('4I')
    demand(0 < nc <= 4096 and nf <= 100_000 and ne <= 1_000_000, 'invalid ANIM counts')
    clips, seen, facing_masks = [], set(), {}
    for _ in range(nc):
        name = r.string(); facing, bank, fps, count = r.unpack('BIfI')
        demand(name and facing and finite(fps) and 0 < fps <= 240 and 0 < count <= 100_000, 'invalid ANIM clip metadata')
        demand((name, facing) not in seen, f'duplicate ANIM clip/facing: {name}/{facing}'); seen.add((name, facing))
        demand(not (facing_masks.get(name, 0) & facing), f'overlapping ANIM facing masks: {name}/{facing}')
        facing_masks[name] = facing_masks.get(name, 0) | facing
        frames = []
        for _ in range(count):
            bounds = r.unpack('4f'); demand(all(math.isfinite(v) for v in bounds) and bounds[2] >= 0 and bounds[3] >= 0, 'invalid ANIM bounds')
            events, elements = [r.unpack('I')[0] for _ in range(r.count(4096))], []
            for _ in range(r.count(4096)):
                symbol, index, layer, *matrix = r.unpack('III7f')
                demand(all(math.isfinite(v) for v in matrix), 'nonfinite ANIM matrix')
                elements.append({'symbol': symbol, 'frame': index, 'layer': layer, 'matrix': matrix})
            frames.append({'bounds': bounds, 'events': events, 'elements': elements})
        clips.append({'name': name, 'bank_hash': bank, 'facing': facing, 'fps': fps, 'frames': frames})
    names = r.names()
    demand(sum(len(c['frames']) for c in clips) == nf, 'ANIM header frame count mismatch')
    demand(sum(len(f['elements']) for c in clips for f in c['frames']) == ne, 'ANIM header element count mismatch')
    demand(sum(len(f['events']) for c in clips for f in c['frames']) == nev, 'ANIM header event count mismatch')
    for c in clips:
        demand(c['bank_hash'] in names, 'unresolved ANIM bank'); c['bank'] = names[c['bank_hash']]
    return {'clips': clips, 'names': names}


def inspect_texture(data):
    demand(data[:4] == b'KTEX' and 18 <= len(data) <= MAX_BINARY, 'expected genuine KTEX, not renamed PNG')
    flags = struct.unpack_from('<I', data, 4)[0]; compression, count = (flags >> 4) & 31, (flags >> 13) & 31
    demand(1 <= count <= 16 and len(data) >= 8 + 10 * count, 'invalid KTEX mip count')
    mips = [dict(zip(('width', 'height', 'pitch', 'size'), struct.unpack_from('<HHHI', data, 8 + i * 10))) for i in range(count)]
    demand(compression in (0, 1, 2, 4), f'unsupported KTEX compression {compression}')
    for i, mip in enumerate(mips):
        w, h = mip['width'], mip['height']; demand(0 < w <= 16384 and 0 < h <= 16384, 'invalid KTEX dimensions')
        expected = ((w + 3) // 4) * ((h + 3) // 4) * (8 if compression == 0 else 16) if compression != 4 else w * h * 4
        demand(mip['size'] == expected, f'KTEX mip payload mismatch: expected {expected}, got {mip["size"]}')
        if i:
            p = mips[i - 1]; demand((w, h) == (max(1, p['width'] // 2), max(1, p['height'] // 2)), 'nonhalving KTEX mip chain')
    header = 8 + 10 * count
    demand(header + sum(m['size'] for m in mips) == len(data), 'KTEX payload/trailer mismatch')
    return {'compression': compression, 'mips': mips, 'header_size': header}


def decode_texture(data):
    from PIL import Image
    info = inspect_texture(data); mip = info['mips'][0]; w, h = mip['width'], mip['height']
    demand(w * h <= 16_777_216, 'texture too large for alpha decode')
    payload = data[info['header_size']:info['header_size'] + mip['size']]
    if info['compression'] == 4: return Image.frombytes('RGBA', (w, h), payload)
    fourcc = (b'DXT1', b'DXT3', b'DXT5')[info['compression']]
    header = struct.pack('<7I', 124, 0x81007, h, w, len(payload), 0, 1)
    header += bytes(44) + struct.pack('<II4s5I', 32, 4, fourcc, 0, 0, 0, 0, 0) + struct.pack('<5I', 0x1000, 0, 0, 0, 0)
    with Image.open(io.BytesIO(b'DDS ' + header + payload)) as im: return im.convert('RGBA')


def check_bundle(path, row):
    demand(path.is_file(), f'missing animation package: {path}'); demand(path.stat().st_size <= MAX_BINARY, 'oversized zip')
    with ZipFile(path) as z:
        names = z.namelist(); demand(len(names) == len(set(names)) and len(names) <= 128, 'duplicate/excessive zip entries')
        for info in z.infolist():
            safe_relative(info.filename)
            demand(not info.is_dir() and info.file_size <= MAX_BINARY and not info.flag_bits & 1, 'invalid/encrypted/oversized zip member')
            demand((info.external_attr >> 16) & 0o170000 != 0o120000, 'symlink zip member')
        demand(sum(i.file_size for i in z.infolist()) <= MAX_BINARY, 'oversized expanded zip')
        demand({'build.bin', 'anim.bin'}.issubset(names), 'zip needs root build.bin and anim.bin'); demand(z.testzip() is None, 'zip CRC failure')
        build, anim = parse_build(z.read('build.bin')), parse_anim(z.read('anim.bin'))
        demand(build['name'] == row['prefab'], f'BILD build mismatch: {build["name"]}')
        demand(set(names) == {'build.bin', 'anim.bin', *build['atlases']}, 'unexpected/missing zip entries')
        textures = {}
        for atlas in build['atlases']:
            safe_relative(atlas); demand(atlas.endswith('.tex'), 'BILD atlas must name .tex')
            payload = z.read(atlas); textures[atlas] = inspect_texture(payload)
            alpha = decode_texture(payload).getchannel('A')
            demand(alpha.getextrema()[0] == 0 and alpha.getextrema()[1] > 0, 'atlas lacks transparent padding/foreground')
    clips = {c['name'] for c in anim['clips']}
    demand(CLIPS[row['kind']].issubset(clips), f'missing kind clips: {sorted(CLIPS[row["kind"]] - clips)}')
    for c in anim['clips']:
        demand(c['bank'] == row['prefab'], f'ANIM bank mismatch: {c["bank"]}')
        for f in c['frames']:
            demand(f['elements'], f'blank ANIM frame: {c["name"]}')
            for e in f['elements']:
                demand(e['symbol'] in build['symbols'], 'ANIM symbol absent in BILD')
                demand(anim['names'].get(e['symbol']) == build['names'][e['symbol']], 'ANIM/BILD symbol names differ')
                demand(any(s['frame'] <= e['frame'] < s['frame'] + s['duration'] for s in build['symbols'][e['symbol']]), 'ANIM references absent BILD frame')
                demand(e['layer'] in anim['names'], 'unresolved ANIM layer')
    rest = next(c for c in anim['clips'] if c['name'] == ('closed' if row['kind'] in {'storage', 'gate'} else 'idle'))
    demand(abs(rest['frames'][0]['bounds'][3] - row['world_height']) <= .1, 'ANIM rest world_height differs from catalog')
    return {'sha256': digest(path.read_bytes()), 'build': build['name'], 'banks': sorted({c['bank'] for c in anim['clips']}),
            'symbols': sorted(build['names'][k] for k in build['symbols']), 'clips': sorted(clips), 'textures': textures,
            'frames': sum(len(c['frames']) for c in anim['clips'])}


def inspect_png(path, size=None, alpha_required=False):
    from PIL import Image
    demand(path.is_file(), f'missing artwork/preview: {path}'); demand(path.stat().st_size <= MAX_BINARY, 'oversized PNG')
    with Image.open(path) as im:
        demand(im.format == 'PNG' and im.width * im.height <= 32_000_000, 'invalid/oversized PNG'); im.load()
        demand(size is None or im.size == size, f'PNG dimensions {im.size}, expected {size}')
        result = {'path': str(path), 'dimensions': list(im.size), 'sha256': digest(path.read_bytes())}
        if alpha_required:
            demand(im.mode == 'RGBA', f'source art must be actual RGBA, got {im.mode}')
            alpha = im.getchannel('A'); lo, hi = alpha.getextrema(); demand(lo == 0 and hi > 16, 'missing transparency/foreground')
            box = alpha.point(lambda a: 255 if a >= 8 else 0).getbbox()
            demand(box and box[2] - box[0] >= 8 and box[3] - box[1] >= 8, 'empty/tiny art')
            margin = min(box[0], box[1], im.width - box[2], im.height - box[3]); demand(margin >= 2, 'silhouette touches edge; possible clipping')
            result.update(alpha_bounds=list(box), edge_margin=margin, transparent_fraction=alpha.histogram()[0] / (im.width * im.height), rgba_sha256=digest(im.tobytes()))
        return result


def without_comments(source):
    pattern = re.compile(r'--\[(=*)\[.*?\]\1\]|--[^\n]*|\[(=*)\[.*?\]\2\]|"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'', re.S)
    return pattern.sub(lambda m: ' ' if m.group().startswith('--') else m.group(), source)


def table_initialization(source, name):
    clean = without_comments(source); m = re.search(r'\b' + re.escape(name) + r'\s*=\s*\{', clean)
    if not m: return ''
    begin, depth, quote, escape = m.end() - 1, 0, None, False
    for i in range(begin, len(clean)):
        c = clean[i]
        if quote:
            if escape: escape = False
            elif c == '\\': escape = True
            elif c == quote: quote = None
        elif c in "\"'": quote = c
        elif c == '{': depth += 1
        elif c == '}':
            depth -= 1
            if depth == 0: return clean[begin:i + 1]
    raise ValueError('unclosed table ' + name)


class Engine:
    def __init__(self, path):
        demand(path.is_file(), f'DST scripts.zip missing: {path}'); self.path, self.cache = path, {}
        with ZipFile(path) as z: self.names = set(z.namelist())
    def source(self, name):
        if name not in self.cache:
            demand(name in self.names, f'missing engine source {name}')
            with ZipFile(self.path) as z: data = z.read(name)
            demand(len(data) <= 8 * 1024 * 1024, 'oversized engine source'); self.cache[name] = data.decode('utf-8-sig').replace('\r', '')
        return self.cache[name]
    def function(self, path, name, env=False):
        text = self.source(path)
        pattern = r'^\tenv\.' + re.escape(name) + r'\s*=\s*function\(' if env else r'^function ' + re.escape(name) + r'\('
        start = re.search(pattern, text, re.M); demand(start, f'cannot locate engine function {name}')
        end = re.search(r'^\tend\s*$' if env else r'^end\s*$', text[start.end():], re.M); demand(end, f'cannot delimit engine function {name}')
        return text[start.start():start.end() + end.end()]
    def component_methods(self):
        out = {}
        for name in ('placer', 'inspectable', 'lootdropper', 'workable', 'inventoryitem', 'stackable', 'container', 'machine', 'activatable', 'burnable', 'fueled', 'hauntable', 'rotatableobject', 'sittable', 'deployable', 'health'):
            path = f'scripts/components/{name}.lua'
            if path in self.names: out[name] = re.findall(r'^function\s+\w+:([A-Za-z_][A-Za-z0-9_]*)\(', self.source(path), re.M)
        return out
    def material_sources(self, materials):
        found, remaining = {}, set(materials)
        for path in sorted(self.names):
            if not remaining: break
            if not path.startswith('scripts/prefabs/') or not path.endswith('.lua'): continue
            text = self.source(path)
            for name in list(remaining):
                if path.endswith('/' + name + '.lua') or re.search(r'[\'"]' + re.escape(name) + r'[\'"]', text):
                    found[name] = path; remaining.remove(name)
        demand(not remaining, f'cost material absent from DST prefab sources: {sorted(remaining)}'); return found

# Explicit API allowlists: unknown globals/native methods fail, not magic no-ops.
BOOTSTRAP = r'''
local pack=function(...) return {n=select('#',...),...} end
local compiler,hook=loadstring,debug.sethook
local function guarded(fn,...)
 local args=pack(...); local remaining=2000
 hook(function() remaining=remaining-1; if remaining<=0 then error("offline Lua instruction budget exceeded") end end,"",10000)
 local result=pack(pcall(function() return fn(unpack(args,1,args.n)) end)); hook()
 if not result[1] then error(result[2]) end; return unpack(result,2,result.n)
end
function _run(source,name) local fn,err=compiler(source,name); if not fn then error(err) end; if ENV then setfenv(fn,ENV) end; return guarded(fn) end
_call=guarded
function _syntax(source,name) local fn,err=compiler(source,name); return fn~=nil,err end
os=nil; io=nil; debug=nil; package=nil; python=nil; dofile=nil; loadfile=nil; loadstring=nil
GLOBAL=_G; env=_G
TRACK={prefabs={},recipes={},recipe_calls={},assets={},entities={},posts={},inventory_atlases={},nets={}}
Assets={}; PrefabFiles={}; STRINGS={NAMES={},RECIPE_DESC={},CHARACTERS={GENERIC={DESCRIBE={}},STELLA={DESCRIBE={}}},UI={CRAFTING_FILTERS={}}}
TUNING={STACK_SIZE_SMALLITEM=40,HAUNT_TINY=1,HAUNT_SMALL=1,HAUNT_MEDIUM=1,HAUNT_LARGE=1,MED_FUEL=90}
TECH={NONE={},SCIENCE_ONE={SCIENCE=1},SCIENCE_TWO={SCIENCE=2}}
ACTIONS={HAMMER={id="HAMMER"},PICK={id="PICK"},ACTIVATE={id="ACTIVATE"}}
COLLISION={OBSTACLES=1,SMALLOBSTACLES=2,ITEMS=4,CHARACTERS=8,GIANTS=16,WORLD=32}
ANIM_ORIENTATION={OnGround=1}; DEGREES=math.pi/180; FRAMES=1/30
FUELTYPE={BURNABLE="BURNABLE",CAVE="CAVE"}; EQUIPSLOTS={HANDS="hands"}
TheWorld={ismastersim=true,state={isday=true,isnight=false,isdusk=false},Map={IsPassableAtPoint=function() return true end},Pathfinder={_walls={}}}
function TheWorld.Pathfinder:AddWall(x,y,z) self._walls[tostring(x)..":"..tostring(z)]=true end
function TheWorld.Pathfinder:RemoveWall(x,y,z) self._walls[tostring(x)..":"..tostring(z)]=nil end
TheNet={IsDedicated=function() return false end,GetIsServer=function() return TheWorld.ismastersim end}
TheSim={FindEntities=function() return {} end}; ThePlayer=nil
function Vector3(x,y,z) return {x=x or 0,y=y or 0,z=z or 0,Get=function(s) return s.x,s.y,s.z end} end
Point=Vector3
function deepcopy(v) if type(v)~="table" then return v end; local o={}; for k,x in pairs(v) do o[k]=deepcopy(x) end; return o end
function resolvefilepath(path) return path end
function Asset(kind,file,param) local a={type=kind,file=file,param=param}; table.insert(TRACK.assets,a); return a end
function Prefab(name,fn,assets,prefabs)
 local base=string.match(name,"([^/]+)$"); assert(type(fn)=="function","Prefab needs fn")
 assert(TRACK.prefabs[base]==nil,"duplicate Prefab: "..base)
 local p={name=base,fn=fn,assets=assets or {},prefabs=prefabs or {}}; TRACK.prefabs[base]=p; return p
end
local function native(inst,label,methods)
 local obj={_calls={},_label=label,_inst=inst}
 for word in string.gmatch(methods,"%S+") do
  local m=word
  obj[m]=function(self,...)
   local a=pack(...); table.insert(self._calls,{method=m,args=a,pristine=inst._pristine or false})
   if m=="SetBank" then self._bank=a[1]
   elseif m=="SetBuild" then self._build=a[1]
   elseif m=="PlayAnimation" or m=="PushAnimation" then self._anim=a[1]
   elseif m=="SetScale" then self._scale={a[1],a[2],a[3]}
   elseif m=="SetPosition" then self._position={a[1],a[2],a[3]}
   elseif m=="GetWorldPosition" then return unpack(rawget(self,"_position") or {0,0,0})
   elseif m=="SetRotation" then self._rotation=a[1]
   elseif m=="GetRotation" then return rawget(self,"_rotation") or 0
   elseif m=="GetCurrentAnimationLength" then return 1
   elseif m=="GetCurrentAnimationNumFrames" then return 30
   elseif m=="IsCurrentAnimation" then return rawget(self,"_anim")==a[1]
   elseif m=="AnimDone" then return true
   elseif m=="SetRadius" then self._radius=a[1]
   elseif m=="Enable" then self._enabled=a[1]
   elseif m=="SetCollisionGroup" then self._group=a[1]
   elseif m=="SetCollisionMask" then self._mask=a
   elseif m=="ClearCollisionMask" then self._mask={n=0}
   elseif m=="CollidesWith" then local mask=rawget(self,"_mask") or {n=0}; self._mask=mask; mask.n=mask.n+1; mask[mask.n]=a[1]
   elseif m=="SetCapsule" or m=="SetSphere" then self._radius=a[1]; self._height=a[2]
   elseif m=="SetActive" then self._active=a[1]
   elseif m=="SetMass" then self._mass=a[1]
   elseif m=="GetRadius" then return rawget(self,"_radius") or .5 end
  end
 end
 setmetatable(obj,{__index=function(_,key) if string.sub(tostring(key),1,1)~="_" then error("unsupported native method "..label..":"..tostring(key)) end end})
 return obj
end
local methods={
 Transform="SetPosition GetWorldPosition SetScale SetRotation GetRotation SetTwoFaced SetFourFaced SetSixFaced SetEightFaced",
 AnimState="SetBank SetBuild PlayAnimation PushAnimation SetFrame SetFinalOffset SetLayer SetSortOrder SetOrientation SetLightOverride SetMultColour SetAddColour SetBloomEffectHandle SetDeltaTimeMultiplier OverrideSymbol ClearOverrideSymbol Hide Show GetCurrentAnimationLength GetCurrentAnimationNumFrames IsCurrentAnimation AnimDone",
 Physics="SetMass SetFriction SetDamping SetRestitution SetCollisionGroup SetCollisionMask ClearCollisionMask CollidesWith SetCapsule SetSphere SetCylinder SetDontRemoveOnSleep SetActive Teleport GetRadius",
 Light="SetRadius SetIntensity SetFalloff SetColour Enable EnableClientModulation",
 SoundEmitter="PlaySound KillSound SetParameter",MiniMapEntity="SetIcon SetPriority SetDrawOverFogOfWar SetCanUseCache",Follower="FollowSymbol",Network="SetClassifiedTarget"}
local guid=100
function CreateEntity()
 guid=guid+1; local inst={GUID=guid,components={},replica={},_tags={},_events={},_tasks={},_pristine=false,persists=true}
 table.insert(TRACK.entities,inst); inst.entity={}
 for kind,allowed in pairs(methods) do local k,m=kind,allowed; inst.entity["Add"..k]=function() local o=native(inst,k,m); inst[k]=o; return o end end
 function inst.entity:SetPristine() assert(inst.Network,"SetPristine without Network"); inst._pristine=true end
 function inst.entity:SetCanSleep() end
 function inst.entity:IsVisible() return true end
 function inst.entity:Hide() inst._hidden=true end
 function inst.entity:Show() inst._hidden=false end
 function inst:AddTag(tag) self._tags[tag]=true end
 function inst:RemoveTag(tag) self._tags[tag]=nil end
 function inst:HasTag(tag) return self._tags[tag]==true end
 function inst:IsValid() return not self._removed end
 function inst:Remove() self:PushEvent("onremove"); if self.OnRemoveEntity then self.OnRemoveEntity(self) end; self._removed=true end
 function inst:GetCurrentPlatform() return nil end
 function inst:SetPhysicsRadiusOverride(radius) self.physicsradiusoverride=radius end
 function inst:GetPosition() return Vector3(self.Transform:GetWorldPosition()) end
 function inst:GetPhysicsRadius() return self.Physics and self.Physics._radius or 0 end
 function inst:SetDeploySmartRadius(radius) self._deployradius=radius end
 function inst:SetPrefabNameOverride(name) self._nameoverride=name end
 function inst:ListenForEvent(event,fn,source) local owner=source or self; owner._events[event]=owner._events[event] or {}; table.insert(owner._events[event],{target=self,fn=fn}) end
 function inst:RemoveEventCallback() end
 function inst:PushEvent(event,data) for _,record in ipairs(self._events[event] or {}) do record.fn(record.target,data) end end
 function inst:DoTaskInTime(delay,fn,...) local t={delay=delay,fn=fn,args=pack(...),cancelled=false,Cancel=function(task) task.cancelled=true end}; table.insert(self._tasks,t); return t end
 function inst:DoPeriodicTask(delay,fn,initial,...) return self:DoTaskInTime(initial or delay,fn,...) end
 function inst:DoStaticTaskInTime(delay,fn,...) return self:DoTaskInTime(delay,fn,...) end
 function inst:AddComponent(name)
  assert(COMPONENT_METHODS[name],"unsupported/nonexistent component: "..tostring(name)); assert(not self.components[name],"duplicate component: "..name)
  local c={inst=self,_calls={},_name=name}; self.components[name]=c
  for _,method in ipairs(COMPONENT_METHODS[name]) do local m=method
   c[m]=function(component,...)
    local a=pack(...); table.insert(component._calls,{method=m,args=a,pristine=self._pristine})
    if m=="SetWorkAction" then component.action=a[1]
    elseif m=="SetWorkLeft" then component.workleft=a[1]
    elseif m=="SetOnWorkCallback" then component.onwork=a[1]
    elseif m=="SetOnFinishCallback" then component.onfinish=a[1]
    elseif m=="SetLoot" then component.loot=a[1]
    elseif m=="SetNumSlots" then component.numslots=a[1]
    elseif m=="WidgetSetup" then
     local data=a[2] or CONTAINERS.params[a[1] or self.prefab]; assert(data and data.widget,"unknown container widget: "..tostring(a[1]))
     CONTAINERS.widgetsetup(component,a[1],a[2]); self.replica.container=self.replica.container or {}; self.replica.container.numslots=component.numslots
    elseif m=="DropEverything" then component._dropped=true
    elseif m=="DropLoot" then component._dropped=true; TRACK.last_loot=component.loot
    elseif m=="GetWorkLeft" then return component.workleft
    elseif m=="GetWorkAction" then return component.action
    elseif m=="SetOnPickupFn" then component.onpickupfn=a[1]
    elseif m=="SetOnDroppedFn" then component.ondroppedfn=a[1]
    elseif m=="SetOnPutInInventoryFn" then component.onputininventoryfn=a[1]
    elseif m=="SetOnDeployFn" then component.ondeploy=a[1]
    elseif m=="IsOpen" then return component._isopen or false
    elseif m=="IsEmpty" then return true
    elseif m=="GetItemInSlot" then return nil
    elseif m=="Open" then component._isopen=true; if component.onopenfn then component.onopenfn(self,a[1]) end
    elseif m=="Close" then component._isopen=false; if component.onclosefn then component.onclosefn(self,a[1]) end
    elseif m=="TurnOn" then component.ison=true; if component.turnonfn then component.turnonfn(self) end
    elseif m=="TurnOff" then component.ison=false; if component.turnofffn then component.turnofffn(self) end
    elseif m=="IsOn" then return component.ison or false
    elseif m=="IsBurning" or m=="IsSmoldering" then return false
    elseif m=="GetPercent" then return 1 end
   end
  end
  return c
 end
 function inst:RemoveComponent(name) self.components[name]=nil end
 return inst
end
function _flush(inst) local tasks=inst._tasks; inst._tasks={}; for _,t in ipairs(tasks) do if not t.cancelled and t.delay==0 then t.fn(inst,unpack(t.args,1,t.args.n)) end end end
local function net(guid,name,event)
 local n={_guid=guid,_name=name,_value=false,_event=event,value=function(s) return s._value end,set=function(s,v) s._value=v end,set_local=function(s,v) s._value=v end}
 table.insert(TRACK.nets,n); return n
end
net_bool=net; net_tinybyte=net; net_byte=net; net_smallbyte=net; net_float=net
net_event=function(guid,name,event) local n=net(guid,name,event); n.push=function() end; return n end
function MakeHauntableWork(inst) inst:AddComponent("hauntable") end
MakeHauntableLaunch=MakeHauntableWork; MakeHauntableLaunchAndDropFirstItem=MakeHauntableWork
function MakeHauntable(inst) if not inst.components.hauntable then inst:AddComponent("hauntable") end end
function MakeSmallBurnable(inst) if not inst.components.burnable then inst:AddComponent("burnable") end end
MakeMediumBurnable=MakeSmallBurnable
function MakeSmallPropagator() end
MakeMediumPropagator=MakeSmallPropagator
function MakeSnowCoveredPristine() end
function MakeSnowCovered() end
function SetLunarHailBuildupAmountSmall() end
function RemovePhysicsColliders(inst) if inst.Physics then inst.Physics:ClearCollisionMask() end end
function SpawnPrefab(name)
 local p=TRACK.prefabs[name]; if p then local inst=p.fn(); inst.prefab=name; return inst end
 if name=="collapse_small" or name=="collapse_big" then local inst=CreateEntity(); inst.entity:AddTransform(); inst.SetMaterial=function() end; return inst end
 error("offline SpawnPrefab forbidden: "..tostring(name))
end
function GetModConfigData() return nil end
function AddPrefabPostInit(name,fn) TRACK.posts[name]=fn end
function AddComponentPostInit(name,fn) TRACK.posts["component:"..name]=fn end
function RegisterInventoryItemAtlas(atlas,image) table.insert(TRACK.inventory_atlases,{atlas=atlas,image=image}) end
function AddMinimapAtlas() end
function Ingredient(name,count,atlas,deconstruct,image) return {type=name,amount=count,atlas=atlas,image=image,deconstruct=deconstruct} end
function Recipe2(name,ingredients,tech,config)
 local r=deepcopy(config or {}); r.name=name; r.ingredients=ingredients; r.level=tech; r.product=r.product or name; r.SetModRPCID=function() end
 table.insert(TRACK.recipe_calls,name); TRACK.recipes[name]=r; AllRecipes[name]=r; return r
end
AllRecipes={}; CRAFTING_FILTER_DEFS={}; CRAFTING_FILTERS={}
function _seed_filters(index)
 CRAFTING_FILTER_DEFS={}; CRAFTING_FILTERS={}
 for i=1,32 do local name=i==index and "STELLA" or i==1 and "MODS" or i==2 and "CRAFTING_STATION" or "BUILTIN_"..i
  local f={name=name,recipes={},default_sort_values={},atlas="builtin.xml",image="builtin.tex"}; table.insert(CRAFTING_FILTER_DEFS,f); CRAFTING_FILTERS[name]=f end
end
function initprint() end
CONTAINERS={params={treasurechest={widget={slotpos={1,2,3,4,5,6,7,8,9},animbank="ui_chest_3x3",animbuild="ui_chest_3x3"},type="chest"}},MAXITEMSLOTS=9}
local modules={containers=CONTAINERS,prefabutil=true,recipe=true,easing={linear=function(t,b,c,d) return c*t/d+b end}}
function require(name) assert(modules[name]~=nil,"unsupported offline require: "..tostring(name)); return modules[name] end
function _strict()
 local nullable={ThePlayer=true,mod_protect_Recipe=true,modname=true,MODROOT=true}
 ENV={}; ENV.GLOBAL=ENV; ENV.env=ENV; ENV._G=ENV
 setmetatable(ENV,{__index=function(_,name) local value=rawget(_G,name); if value==nil and not nullable[name] then error("undeclared/unsupported Lua global: "..tostring(name)) end; return value end})
end
'''


class LuaHarness:
    def __init__(self, engine=None, server=True, filter_index=27):
        from lupa.lua51 import LuaRuntime
        self.lua = LuaRuntime(unpack_returned_tuples=True, register_eval=False, register_builtins=False, max_memory=128 * 1024 * 1024)
        self.lua.execute(BOOTSTRAP); g = self.lua.globals()
        if engine:
            g.COMPONENT_METHODS = self.to_lua(engine.component_methods())
            for name in ('MakeObstaclePhysics', 'MakeSmallObstaclePhysics'):
                self.lua.execute(engine.function('scripts/standardcomponents.lua', name))
            self.lua.execute(engine.function('scripts/prefabutil.lua', 'MakePlacer'))
            text = engine.source('scripts/containers.lua'); start = text.index('function containers.widgetsetup('); end = text.index('\nend', start) + 4
            self.lua.execute('local containers=CONTAINERS\nlocal params=CONTAINERS.params\n' + text[start:end])
            for name in ('AddRecipeFilter', 'AddRecipeToFilter', 'AddRecipe2'):
                self.lua.execute(engine.function('scripts/modutil.lua', name, True))
        else:
            g.COMPONENT_METHODS = self.to_lua({'inspectable': [], 'workable': ['SetWorkAction', 'SetWorkLeft', 'SetOnWorkCallback', 'SetOnFinishCallback'], 'lootdropper': ['SetLoot', 'DropLoot'], 'inventoryitem': [], 'stackable': []})
            self.lua.execute('function MakeObstaclePhysics(i,r,h) i:AddTag("blocker"); local p=i.entity:AddPhysics(); p:SetMass(0); p:SetCapsule(r,h or 2); p:SetCollisionGroup(COLLISION.OBSTACLES); p:SetCollisionMask(COLLISION.CHARACTERS); return p end')
        g.TheWorld.ismastersim = server; g._seed_filters(filter_index); g._strict()
    def to_lua(self, value):
        if isinstance(value, dict): return self.lua.table_from({k: self.to_lua(v) for k, v in value.items()})
        if isinstance(value, (list, tuple)): return self.lua.table_from([self.to_lua(v) for v in value])
        return value
    def run(self, source, name): return self.lua.globals()._run(source, '@' + str(name))
    def syntax(self, source, name):
        result = self.lua.globals()._syntax(source, '@' + str(name))
        if not isinstance(result, tuple): result = (result, None)
        demand(result[0], f'Lua5.1 syntax error: {result[1]}')
    def call(self, fn, *args): return self.lua.globals()._call(fn, *args)
    @property
    def track(self): return self.lua.globals().TRACK
    def instantiate(self, name):
        p = self.track.prefabs[name]; demand(p is not None, 'missing registered Prefab ' + name)
        inst = self.call(p.fn); demand(inst is not None, name + ' constructor returned nil'); inst.prefab = name
        self.call(self.lua.globals()._flush, inst); return inst


def lua_list(table): return [table[i] for i in range(1, len(table) + 1)] if table is not None else []


def calls(obj, *methods):
    return [c for c in lua_list(obj['_calls']) if not methods or c['method'] in methods] if obj is not None else []


def validate_instance(h, inst, row, server):
    name, tags, anim, physics = row['prefab'], inst['_tags'], inst['AnimState'], inst['Physics']
    demand(inst['Network'] is not None and inst['_pristine'] is True, name + ': Network/SetPristine missing')
    demand(tags['structure'] is True, name + ': missing structure tag')
    demand(tags['FX'] is not True and inst['persists'] is not False, name + ': furniture incorrectly transient FX')
    demand(anim is not None and anim['_bank'] == name and anim['_build'] == name, name + ': wrong/missing bank/build')
    demand(calls(anim, 'PlayAnimation'), name + ': no local initial animation (must also play on client)')
    demand(any(x['pristine'] is False for x in calls(anim, 'PlayAnimation')), name + ': initial animation must be in common pre-pristine segment')
    demand(physics is not None and physics['_mass'] == 0 and finite(physics['_radius']) and physics['_radius'] > 0, name + ': missing static obstacle physics')
    demand(h.lua.globals().COLLISION.CHARACTERS in lua_list(physics['_mask']) and tags['blocker'] is True, name + ': obstacle lacks character collision/blocker')
    result = {'bank': anim['_bank'], 'build': anim['_build'], 'animation': anim['_anim'], 'physics_radius': physics['_radius'],
              'tags': sorted(k for k,v in tags.items() if v), 'components': sorted(inst['components'].keys())}
    if row['kind'] == 'light':
        light = inst['Light']; demand(light is not None and finite(light['_radius']) and light['_radius'] > 0, name + ': local Light/radius absent')
        demand(abs(light['_radius'] - row['light_radius']) <= .01, name + ': light_radius differs from catalog')
        for method in ('SetRadius', 'SetIntensity', 'SetFalloff', 'SetColour', 'Enable'):
            demand(any(x['pristine'] is False for x in calls(light, method)), name + ': common pre-pristine ' + method + ' absent')
        result['light'] = {'radius': light['_radius'], 'enabled': light['_enabled']}
    c = inst['components']
    if not server:
        demand(not (set(c.keys()) & {'inspectable', 'inventoryitem', 'stackable', 'workable', 'lootdropper', 'container', 'machine'}), name + ': server components leaked into client')
        if row['kind'] == 'gate':
            nets = [n for n in lua_list(h.track.nets) if n['_guid'] == inst['GUID'] and n['_event'] is not None]
            demand(nets, name + ': no gate dirty-event netvar on client')
            demand(inst['OnEntityReplicated'] is not None, name + ': no late-join initial gate state callback')
            for opened in (True, False):
                for n in nets: h.call(n['set'], n, opened)
                h.call(inst['OnEntityReplicated'], inst)
                demand((physics['_active'] is False or not lua_list(physics['_mask'])) == opened, name + ': late-join snapshot does not update collision without dirty event')
            result['late_join_initial_state'] = True
            for opened in (True, False):
                for n in nets:
                    h.call(n['set'], n, opened); h.call(inst['PushEvent'], inst, n['_event'])
                demand((physics['_active'] is False or not lua_list(physics['_mask'])) == opened, name + ': client dirty event does not update gate collision')
            result['client_dirty_event_open_close'] = True
        result['animations_exercised'] = sorted({x['args'][1] for x in calls(anim, 'PlayAnimation', 'PushAnimation')})
        return result
    demand(c['inspectable'] is not None, name + ': no inspectable')
    work, loot = c['workable'], c['lootdropper']
    demand(work is not None and work['action'] is not None and work['action']['id'] == 'HAMMER', name + ': not hammerable')
    demand(finite(work['workleft']) and work['workleft'] > 0 and work['onfinish'] is not None, name + ': missing work count/finish callback')
    demand(loot is not None and Counter(lua_list(loot['loot'])) == Counter(dict(row['pickup_materials'])), name + ': refunds differ from catalog')
    if c['inventoryitem'] is not None:
        inv = c['inventoryitem']; demand(inv['imagename'] == name, name + ': inventory imagename must be slug without .tex')
        demand(inv['atlasname'] == f'images/inventoryimages/{name}.xml', name + ': inventory atlas mismatch')
    if c['stackable'] is not None: demand(c['stackable']['maxsize'] == h.lua.globals().TUNING.STACK_SIZE_SMALLITEM, name + ': explicit STACK_SIZE_SMALLITEM maxsize missing')
    if row['kind'] == 'storage':
        container = c['container']; demand(container is not None and container['numslots'] == row['storage_slots'], name + ': wrong container slots')
        demand(container['onopenfn'] is not None and container['onclosefn'] is not None, name + ': storage callbacks missing')
        h.call(container['onopenfn'], inst); h.call(container['onclosefn'], inst); result['storage_slots'] = container['numslots']
    h.call(inst['PushEvent'], inst, 'onbuilt', h.to_lua({}))
    if inst['OnSave'] is not None:
        saved = h.lua.table(); h.call(inst['OnSave'], inst, saved)
        if inst['OnLoad'] is not None: h.call(inst['OnLoad'], inst, saved)
    if row['kind'] == 'gate':
        activate, machine = c['activatable'], c['machine']
        if activate is not None and activate['OnActivate'] is not None:
            h.call(activate['OnActivate'], inst, None); h.call(activate['OnActivate'], inst, None)
        elif machine is not None and machine['turnonfn'] is not None and machine['turnofffn'] is not None:
            h.call(machine['turnonfn'], inst); h.call(machine['turnofffn'], inst)
        else: raise ValueError(name + ': no executable gate open/close callbacks')
        toggles = calls(physics, 'SetActive')
        demand(calls(physics, 'ClearCollisionMask') or any(x['args'][1] is False for x in toggles), name + ': opening never disables obstacle collision')
        demand(h.lua.globals().COLLISION.CHARACTERS in lua_list(physics['_mask']) and physics['_active'] is not False, name + ': closing fails to restore collision')
        demand(inst['OnSave'] is not None and inst['OnLoad'] is not None, name + ': gate state not persisted')
    if row['kind'] == 'light' and c['machine'] is not None:
        machine = c['machine']; demand(machine['turnonfn'] is not None and machine['turnofffn'] is not None, name + ': incomplete light callbacks')
        h.call(machine['turnofffn'], inst); h.call(machine['turnonfn'], inst)
    h.call(work['onfinish'], inst, None)
    demand(inst['_removed'] is True and loot['_dropped'] is True, name + ': hammer does not drop loot/remove')
    if row['kind'] == 'storage': demand(c['container']['_dropped'] is True, name + ': hammer deletes stored contents')
    if row['kind'] in {'fence','gate'}:
        demand(not list(h.lua.globals().TheWorld.Pathfinder['_walls'].keys()), name + ': removal leaves pathfinding walls')
        result['removed_pathfinding_walls'] = True
    result['animations_exercised'] = sorted({x['args'][1] for x in calls(anim, 'PlayAnimation', 'PushAnimation')})
    return result

class Validator:
    def __init__(self, root, game, expected, sections, hook=None):
        self.root, self.game, self.expected, self.sections, self.hook = root, game, expected, sections, hook
        self.rows, self.engine, self.checks, self.runtime, self.bundles = [], None, [], {}, {}
    def check(self, section, ident, fn, path=None):
        record = {'section': section, 'id': ident}
        if path is not None: record['path'] = str(path)
        try: record.update(status='pass', details=fn())
        except Exception as exc: record.update(status='fail', error=f'{type(exc).__name__}: {exc}')
        self.checks.append(record); return record['status'] == 'pass'
    def blocked(self, section, reason): self.checks.append({'section': section, 'id': 'prerequisite', 'status': 'blocked', 'reason': reason})
    def catalog(self):
        self.rows = load_rows(self.root / 'art/stella_decor/catalog.json', self.expected)
        return {'count': len(self.rows), 'kinds': dict(Counter(r['kind'] for r in self.rows)),
                'unique_ids': len({r['id'] for r in self.rows}), 'unique_prefabs': len({r['prefab'] for r in self.rows}),
                'sha256': digest((self.root / 'art/stella_decor/catalog.json').read_bytes())}
    def engine_setup(self):
        self.engine = Engine(self.game / 'data/databundles/scripts.zip'); contracts = {}
        for path, name, env in [('scripts/prefabutil.lua', 'MakePlacer', False), ('scripts/standardcomponents.lua', 'MakeObstaclePhysics', False)] + [('scripts/modutil.lua', n, True) for n in ('AddRecipeFilter', 'AddRecipeToFilter', 'AddRecipe2')]:
            source = self.engine.function(path, name, env); contracts[name] = {'source': path, 'sha256': digest(source.encode())}
        contracts['component_methods'] = self.engine.component_methods()
        return {'archive': str(self.engine.path), 'contracts': contracts}
    def find_hook(self):
        paths = [self.hook] if self.hook else [self.root / p for p in HOOKS]
        existing = [p for p in paths if p.is_file()]; demand(len(existing) == 1, f'expected exactly one decor hook, found {existing}')
        self.hook = existing[0]; return self.hook
    def compile_file(self, path):
        demand(path.is_file(), 'missing Lua source ' + str(path)); h = LuaHarness(self.engine)
        source = path.read_text(encoding='utf-8-sig'); h.syntax(source, path)
        return {'lua_version': h.lua.eval('_VERSION'), 'sha256': digest(source.encode())}
    def prepare_hook(self, h):
        source = self.hook.read_text(encoding='utf-8-sig'); h.syntax(source, self.hook); h.run(source, self.hook)
    def art(self):
        for row in self.rows:
            name = row['prefab']; path = self.root / f'art/stella_decor/sprites/{name}.png'
            self.check('art', name + ':source', lambda p=path,r=row: inspect_png(p, (r['width'], r['height']), True), path)
            opened = path.with_name(name + '__open.png')
            if opened.is_file(): self.check('art', name + ':open-source', lambda p=opened,r=row: inspect_png(p, (r['width'], r['height']), True), opened)
            for suffix in ('_world', '_icon') + (('_motions',) if row['kind'] in {'storage', 'gate'} else ()):
                p = self.root / f'art/stella_decor/previews/{name}{suffix}.png'
                expected_size = (64, 64) if suffix == '_icon' else None
                self.check('art', name + suffix, lambda p=p,s=expected_size: inspect_png(p, s), p)
        categories = list(dict.fromkeys(r['category'] for r in self.rows))
        for index, category in enumerate(categories, 1):
            count = sum(r['category'] == category for r in self.rows); path = self.root / f'art/stella_decor/previews/contact-{index:02d}.png'
            size = (5 * 256, 56 + ((count + 4) // 5) * 288)
            self.check('art', f'category-preview:{index}', lambda p=path,s=size: inspect_png(p, s), path)
        path = self.root / 'art/stella_decor/previews/world_contact.png'; self.check('art', 'world-contact', lambda: inspect_png(path), path)
        path = self.root / 'art/stella_decor/normalization_report.json'
        def normalization():
            report = json_read(path)
            demand(report.get('complete_sprites') == len(self.rows) and report.get('catalog_count') == len(self.rows), 'normalization report incomplete')
            demand(len(report.get('previews', [])) == len(categories), 'normalization category previews incomplete')
            return {'complete_sprites': report['complete_sprites'], 'previews': report['previews']}
        self.check('art', 'normalization-report', normalization, path)
    def lua(self):
        try: self.find_hook()
        except Exception as exc: self.blocked('lua', 'container-hook-setup: ' + str(exc))
        for row in self.rows:
            # All furniture definitions share one generated module.
            name = row['prefab']; path = self.root / 'scripts/prefabs/stella_decor_furniture.lua'
            if not self.check('lua', name + ':syntax', lambda p=path: self.compile_file(p), path): continue
            for server in (False, True):
                branch = 'server' if server else 'client'
                def run(r=row,p=path,server=server,branch=branch):
                    h = LuaHarness(self.engine, server)
                    if self.hook and self.hook.is_file(): self.prepare_hook(h)
                    source = p.read_text(encoding='utf-8-sig'); returned = h.run(source, p); name = r['prefab']
                    demand(h.track.prefabs[name] is not None and h.track.prefabs[name + '_placer'] is not None, 'missing prefab/placer registrations')
                    values = returned if isinstance(returned, tuple) else (returned,)
                    demand({name, name + '_placer'}.issubset({v['name'] for v in values if v is not None}), 'prefab and placer must both be returned')
                    inst = h.instantiate(name); result = validate_instance(h, inst, r, server)
                    placer = h.instantiate(name + '_placer')
                    demand(placer['components']['placer'] is not None and placer['Network'] is None and placer['persists'] is False, 'placer must be local/nonnetworked')
                    demand(placer['AnimState']['_bank'] == name and placer['AnimState']['_build'] == name, 'placer bank/build differs')
                    result['placer_animation'] = placer['AnimState']['_anim']
                    result['assets'] = [{'type': a['type'], 'file': a['file']} for a in lua_list(h.track.prefabs[name]['assets'])]
                    result['source_sha256'] = digest(source.encode()); self.runtime.setdefault(name, {})[branch] = result; return result
                self.check('lua', name + ':' + branch, run, path)
    def hooks(self):
        if not self.check('hooks', 'hook-present', lambda: {'path': str(self.find_hook())}): return
        self.check('hooks', 'hook-syntax', lambda: self.compile_file(self.hook), self.hook)
        # Move STELLA away from 27 to reject hardcoded sort positions.
        for index in (27, 5):
            def execute(index=index):
                h = LuaHarness(self.engine, filter_index=index); self.prepare_hook(h); g = h.lua.globals()
                recorded = lua_list(h.track.recipe_calls); expected = {r['prefab'] for r in self.rows}
                demand(len(recorded) == len(self.rows) and set(recorded) == expected, 'hook recipe names/count/uniqueness differ from catalog')
                defs = lua_list(g.CRAFTING_FILTER_DEFS); positions = {f['name']: i for i,f in enumerate(defs)}
                demand(positions.get('STELLA_DECOR') == positions['STELLA'] + 1, 'STELLA_DECOR must immediately follow STELLA in CRAFTING_FILTER_DEFS (CRAFTING_FILTERS is lookup, not array)')
                decor = g.CRAFTING_FILTERS['STELLA_DECOR']
                demand(decor is not None and set(lua_list(decor['recipes'])) == expected and len(decor['recipes']) == len(self.rows), 'decor filter membership incomplete/duplicated')
                demand(g.STRINGS.UI.CRAFTING_FILTERS['STELLA_DECOR'] is not None, 'missing decor filter label')
                # All furniture prefabs now come from one generated module, not one file each.
                demand(lua_list(g.PrefabFiles) == ['stella_decor_furniture'], 'hook must append the single consolidated furniture module')
                registrations = lua_list(h.track.inventory_atlases)
                demand(len(registrations) == len(self.rows), 'inventory atlas registrations incomplete/duplicated')
                demand({(x['atlas'],x['image']) for x in registrations} == {(f'images/inventoryimages/{n}.xml',n + '.tex') for n in expected}, 'inventory atlas registration names differ')
                demand(not (expected & set(lua_list(g.CRAFTING_FILTERS['STELLA']['recipes']))), 'decor recipes leaked into legacy STELLA filter')
                declared = {(a['type'],a['file']) for a in lua_list(h.lua.globals().Assets)}
                demand(len(declared) == 3 * len(self.rows), 'hook asset declarations incomplete/duplicated')
                for name in expected:
                    demand({('ANIM',f'anim/{name}.zip'),('ATLAS',f'images/inventoryimages/{name}.xml'),('IMAGE',f'images/inventoryimages/{name}.tex')}.issubset(declared), name + ': hook missing assets')
                recipes = []
                for row in self.rows:
                    name = row['prefab']; rec = h.track.recipes[name]
                    demand(rec['builder_tag'] == 'stella', name + ': recipe not Stella-exclusive')
                    demand(rec['placer'] == name + '_placer' and rec['product'] == name, name + ': recipe placer/product differs')
                    demand(rec['atlas'] == f'images/inventoryimages/{name}.xml' and rec['image'] == name + '.tex', name + ': recipe atlas/image differs (recipe image needs .tex, inventory imagename does not)')
                    costs = Counter()
                    for item in lua_list(rec['ingredients']): costs[item['type']] += item['amount']
                    demand(costs == Counter(dict(row['pickup_materials'])), name + ': recipe costs differ from catalog')
                    demand(g.STRINGS.NAMES[name.upper()] is not None and g.STRINGS.RECIPE_DESC[name.upper()] is not None, name + ': missing display strings')
                    recipes.append({'prefab': name, 'builder_tag': rec['builder_tag'], 'cost': dict(costs)})
                return {'recipe_count': len(recorded), 'stella_index_1based': positions['STELLA'] + 1, 'decor_index_1based': positions['STELLA_DECOR'] + 1, 'recipes': recipes}
            self.check('hooks', f'recipes-filter-order:{index}', execute, self.hook)
    def assets(self):
        for row in self.rows:
            name = row['prefab']; path = self.root / f'anim/{name}.zip'
            def bundle(p=path,r=row):
                result = check_bundle(p, r); self.bundles[r['prefab']] = result; return result
            self.check('assets', name + ':animation', bundle, path)
            xml_path = self.root / f'images/inventoryimages/{name}.xml'; tex_path = xml_path.with_suffix('.tex')
            def atlas(xml_path=xml_path,tex_path=tex_path,name=name):
                data = xml_path.read_bytes(); demand(len(data) <= 1024 * 1024 and b'<!DOCTYPE' not in data.upper() and b'<!ENTITY' not in data.upper(), 'unsafe/oversized inventory XML')
                tree = ET.fromstring(data); demand(tree.tag == 'Atlas', 'inventory XML root must be Atlas')
                textures, elements = tree.findall('Texture'), tree.findall('Elements/Element')
                demand(len(textures) == 1 and textures[0].get('filename') == name + '.tex', 'inventory Texture filename differs')
                demand(len(elements) == 1 and elements[0].get('name') == name + '.tex', 'inventory atlas Element must be slug.tex')
                uv = [float(elements[0].get(k, 'nan')) for k in ('u1','u2','v1','v2')]
                demand(all(finite(v) and 0 <= v <= 1 for v in uv) and uv[0] < uv[1] and uv[2] < uv[3], 'invalid inventory atlas UV')
                data_tex = tex_path.read_bytes(); info = inspect_texture(data_tex)
                demand((info['mips'][0]['width'], info['mips'][0]['height']) == (64, 64), 'inventory/recipe texture must be actual 64x64')
                alpha = decode_texture(data_tex).getchannel('A')
                demand(alpha.getextrema()[0] == 0 and alpha.getextrema()[1] > 0, 'inventory lacks transparent padding/foreground')
                return {'image': name + '.tex', 'inventory_imagename': name, 'xml_sha256': digest(data), 'tex_sha256': digest(data_tex), 'texture': info}
            self.check('assets', name + ':inventory-atlas', atlas, xml_path)
        path = self.root / 'art/stella_decor/previews/build_report.json'
        def provenance():
            report = json_read(path); entries = report.get('items', [])
            demand(report.get('built') == len(self.rows) and not report.get('missing'), 'build report incomplete')
            demand(len(entries) == len(self.rows) and {r.get('prefab') for r in entries} == {r['prefab'] for r in self.rows}, 'build report IDs incomplete/duplicated')
            for entry in entries:
                metrics = inspect_png(self.root / f'art/stella_decor/sprites/{entry["prefab"]}.png', alpha_required=True)
                demand(entry.get('source_rgba_sha256') == metrics['rgba_sha256'], 'stale build report/source pixels: ' + entry['prefab'])
            return {'built': report['built'], 'source_pixel_hashes_matched': len(entries)}
        self.check('assets', 'build-report-source-provenance', provenance, path)
    def integration(self):
        path = self.root / 'modmain.lua'; self.check('integration', 'modmain-lua51-syntax', lambda: self.compile_file(path), path)
        def hooked():
            hook = self.find_hook(); clean = without_comments(path.read_text(encoding='utf-8-sig')); rel = hook.relative_to(self.root).as_posix()
            direct = re.search(r'\bmodimport\s*\(\s*([\'"])' + re.escape(rel) + r'\1\s*\)', clean)
            listed = 'stella_decor' in re.findall(r'[\'"]([^\'"]+)[\'"]', table_initialization(clean, 'files_hook'))
            demand(direct or (listed and "'/hooks/'" in clean and 'modimport(' in clean), 'decor hook not imported from modmain')
            stella = re.search(r'\bAddRecipeFilter\s*\(\s*filter_samansha_def', clean)
            if direct and stella: demand(direct.start() > stella.start(), 'decor imported before STELLA filter creation')
            return {'hook': rel, 'registration': 'direct modimport' if direct else 'files_hook loop', 'mode': 'static integration; actual hook executes independently'}
        self.check('integration', 'modmain-loads-decor-hook', hooked, path)
        for row in self.rows:
            name = row['prefab']
            def cross(name=name):
                runtime, bundle = self.runtime.get(name, {}), self.bundles.get(name)
                demand({'client','server'}.issubset(runtime), 'cross-check requires passed Lua client and server branches')
                demand(bundle is not None, 'cross-check requires passed animation package')
                for branch, record in runtime.items():
                    demand(record['bank'] in bundle['banks'] and record['build'] == bundle['build'], branch + ': bank/build not supplied by zip')
                    played = set(record.get('animations_exercised', [])) | {record['animation'], record['placer_animation']}
                    demand(played.issubset(bundle['clips']), f'{branch} plays missing clips: {sorted(played - set(bundle["clips"]))}')
                    demand(any(a['type'] == 'ANIM' and a['file'] == f'anim/{name}.zip' for a in record['assets']), 'prefab does not declare own animation zip')
                    for a in record['assets']:
                        if a['type'] in {'ANIM','ATLAS','IMAGE','ATLAS_BUILD'}:
                            safe_relative(a['file']); demand((self.root / a['file']).is_file(), 'missing declared asset ' + a['file'])
                return {'banks_builds_clips_and_assets_match': True}
            self.check('integration', name + ':lua-resources', cross)
    def run(self):
        demand(self.root.is_dir() and (self.root / 'modmain.lua').is_file(), 'invalid mod root ' + str(self.root))
        self.check('catalog', 'catalog-schema-uniqueness-costs', self.catalog, self.root / 'art/stella_decor/catalog.json')
        if not self.rows:
            for section in sorted(self.sections - {'catalog'}): self.blocked(section, 'catalog invalid/missing')
            return self.report()
        engine_ok = self.check('engine', 'installed-DST-contracts', self.engine_setup)
        if engine_ok: self.check('catalog', 'cost-materials-in-DST', lambda: self.engine.material_sources({p[0] for r in self.rows for p in r['pickup_materials']}))
        for section in ('art','lua','hooks','assets','integration'):
            if section not in self.sections: continue
            if section in {'lua','hooks','integration'} and not engine_ok: self.blocked(section, 'installed engine unavailable')
            else: getattr(self, section)()
        return self.report()
    def report(self):
        counts = Counter(c['status'] for c in self.checks); complete = self.sections == SECTIONS; failures = counts['fail'] + counts['blocked']
        return {'schema': 1, 'validator': 'stella_decor independent offline v1', 'created_utc': datetime.now(timezone.utc).isoformat(),
                'root': str(self.root), 'game_root': str(self.game), 'expected_count': self.expected, 'requested_sections': sorted(self.sections),
                'complete_acceptance': complete and failures == 0, 'status': 'fail' if failures else 'pass' if complete else 'partial-pass',
                'summary': {'pass': counts['pass'], 'fail': counts['fail'], 'blocked': counts['blocked'], 'catalog_items': len(self.rows),
                            'client_prefabs_passed': sum('client' in x for x in self.runtime.values()), 'server_prefabs_passed': sum('server' in x for x in self.runtime.values()), 'animation_packages_passed': len(self.bundles)},
                'limitations': ['Engine mocks do not reproduce native rendering/physics/network replication.', 'Alpha borders/nonempty silhouettes detect clipping risk, not artistic/semantic completeness.',
                                'Full legacy modmain is syntax-checked, not executed; real decor hooks/prefabs execute independently.', 'Lua disables filesystem/process/Python bridge access and has instruction/memory bounds, but is not an OS security sandbox.',
                                'Single-sprite states are not proof of independently hinged multipart animation.'], 'checks': self.checks}


def selftest():
    """Memory-only regressions. No generated images, archives, or written files."""
    cases = []
    def rejects(label, fn):
        try: fn()
        except Exception: cases.append(label); return
        raise AssertionError('expected rejection: ' + label)
    rejects('fake BILD', lambda: parse_build(b'PNG!' + bytes(24)))
    rejects('fake ANIM', lambda: parse_anim(b'PK\x03\x04' + bytes(24)))
    rejects('truncated BILD', lambda: parse_build(b'BILD' + struct.pack('<III',6,1,1)))
    rejects('oversized ANIM', lambda: parse_anim(b'ANIM' + struct.pack('<5I',4,0,0,0,4097)))
    rejects('renamed PNG texture', lambda: inspect_texture(b'\x89PNG\r\n\x1a\n' + bytes(32)))
    rejects('archive traversal', lambda: safe_relative('../build.bin'))
    rejects('absolute asset', lambda: safe_relative('C:/secret'))
    demand(hash_name('FURNITURE') == hash_name('furniture'), 'hash lowercase')
    h = LuaHarness(); h.syntax('return 1', 'memory-good')
    rejects('Lua5.2 syntax', lambda: h.syntax('goto bad', 'memory-bad'))
    rejects('unknown Lua global', lambda: h.run('return MissingGlobal', 'memory-strict'))
    rejects('unknown native method', lambda: h.run('local i=CreateEntity(); i.entity:AddTransform(); i.Transform:WrongMethod()', 'memory-native'))
    rejects('runaway Lua budget', lambda: h.run('while true do end', 'memory-loop'))
    demand(h.run('return 7','memory-after-budget') == 7, 'budget resets after error')
    source = '''local function fn()
      local i=CreateEntity(); i.entity:AddTransform(); i.entity:AddAnimState(); i.entity:AddNetwork(); MakeObstaclePhysics(i,.4)
      i.AnimState:SetBank("stella_decor_test"); i.AnimState:SetBuild("stella_decor_test"); i.AnimState:PlayAnimation("idle",true)
      i:AddTag("structure"); i.entity:SetPristine(); if not TheWorld.ismastersim then return i end
      i:AddComponent("inspectable"); i:AddComponent("lootdropper"); i.components.lootdropper:SetLoot({"boards"})
      local w=i:AddComponent("workable"); w:SetWorkAction(ACTIONS.HAMMER); w:SetWorkLeft(2)
      w:SetOnFinishCallback(function(inst) inst.components.lootdropper:DropLoot(); inst:Remove() end); return i end
      return Prefab("stella_decor_test",fn)'''
    row = {'prefab':'stella_decor_test','kind':'decor','pickup_materials':[['boards',1]]}
    for server in (False,True):
        h = LuaHarness(server=server); h.run(source,'memory-prefab'); validate_instance(h,h.instantiate(row['prefab']),row,server)
    h = LuaHarness(server=False); h.run(source.replace('i.AnimState:PlayAnimation("idle",true)',''), 'memory-no-animation')
    rejects('no client animation', lambda: validate_instance(h,h.instantiate(row['prefab']),row,False))
    h = LuaHarness(server=False); h.run(source.replace('i:AddTag("structure")','i:AddTag("structure"); i:AddTag("FX")'), 'memory-fx')
    rejects('ordinary decor tagged FX', lambda: validate_instance(h,h.instantiate(row['prefab']),row,False))
    clean = without_comments('-- PrefabFiles={"fake"}\nPrefabFiles={"real"} -- tail\nlocal s="--not comment"')
    demand('"real"' in table_initialization(clean,'PrefabFiles') and '"fake"' not in clean and '--not comment' in clean,'Lua comments')
    print(json.dumps({'selftest':'pass','negative_cases':cases,'real_source_server_client':'pass','writes':0},indent=2))


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument('--root', type=Path, default=ROOT); p.add_argument('--game-root', type=Path)
    p.add_argument('--expected-count', type=int, default=None,
                   help='defaults to the number of entries actually in the catalog')
    p.add_argument('--sections', default=','.join(sorted(SECTIONS)))
    p.add_argument('--hook', type=Path, help='decor hook path under mod root'); p.add_argument('--report', type=Path, help='existing directory, basename validation_report.json')
    p.add_argument('--no-report', action='store_true'); p.add_argument('--selftest', action='store_true')
    p.add_argument('--max-errors', type=int, default=20, help='console error limit; JSON always contains all checks')
    a = p.parse_args()
    if a.selftest:
        try: selftest()
        except Exception as exc: print(f'SELFTEST FAIL: {type(exc).__name__}: {exc}', file=sys.stderr); return 1
        return 0
    sections = set(a.sections.split(',')) | {'catalog'}
    if not sections.issubset(SECTIONS): p.error('unknown sections: ' + ','.join(sorted(sections - SECTIONS)))
    root = a.root.resolve(); game = a.game_root.resolve() if a.game_root else root.parents[1]
    expected = a.expected_count
    if expected is None:
        # The catalog is the source of truth; an explicit count stays available for audits.
        try:
            catalog = json.loads((root / 'art/stella_decor/catalog.json').read_text(encoding='utf-8-sig'))
            expected = len(catalog['items'] if isinstance(catalog, dict) else catalog)
        except (OSError, ValueError, KeyError):
            expected = 0
    if expected < 1: p.error('--expected-count must be positive')
    hook = (a.hook if a.hook.is_absolute() else root / a.hook).resolve() if a.hook else None
    if hook and not hook.is_relative_to(root): p.error('--hook must be under mod root')
    report_path = a.report.resolve() if a.report else Path(__file__).resolve().with_name('validation_report.json')
    if report_path.name != 'validation_report.json' or not report_path.parent.is_dir(): p.error('--report must be validation_report.json in existing directory')
    try: report = Validator(root,game,expected,sections,hook).run()
    except Exception as exc: report = {'schema':1,'status':'fail','complete_acceptance':False,'fatal_error':f'{type(exc).__name__}: {exc}'}
    if not a.no_report: report_path.write_text(json.dumps(report,ensure_ascii=False,indent=2) + '\n',encoding='utf-8')
    print(json.dumps({'status':report['status'],'complete_acceptance':report['complete_acceptance'],'summary':report.get('summary'),
                      'report':None if a.no_report else str(report_path),'fatal_error':report.get('fatal_error')},indent=2))
    failed = [c for c in report.get('checks',[]) if c['status'] != 'pass']
    for c in failed[:max(0,a.max_errors)]:
        print(f"{c['status'].upper()} [{c['section']}] {c['id']}: {c.get('error',c.get('reason',''))}")
    if len(failed) > max(0,a.max_errors): print(f'{len(failed) - max(0,a.max_errors)} additional failures are in the JSON report.')
    return 1 if report['status'] == 'fail' else 0


if __name__ == '__main__': raise SystemExit(main())
