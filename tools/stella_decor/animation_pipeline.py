#!/usr/bin/env python3
"""Extract actual DST references and compile genuine BILD v6 / ANIM v4 bundles.

Commands (always python -I): references, build, check, preview, selftest.
A production build refuses missing/opaque art; selftest geometry only lives under
work/tests_* and is never installed into mod anim/ or inventoryimages/.
Registered closed/open artwork keeps its canvas registration. Production gates
and covered storage refuse missing state artwork; eight genuinely distinct state
frames are compiled without moving the fixed frame/posts. Optional segmented
frame/left/right PNGs use independent, positive-determinant hinge transforms.
Native pixels are never reduced; large state sets use multiple KTEX atlas pages.
"""
from __future__ import annotations
import argparse
import copy
from datetime import datetime, timezone
import hashlib
import importlib.util
import io
import json
import math
from pathlib import Path
import struct
import sys
import tempfile
import uuid
from zipfile import ZipFile, ZIP_DEFLATED
from PIL import Image, ImageDraw, ImageFont, ImageChops

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
GAME = ROOT.parents[1]
MANIFEST = HERE / "reference_manifest.json"
# Explicit trusted sibling loading works in -I without adding cwd to sys.path.
_spec = importlib.util.spec_from_file_location("_stella_texture_pipeline", HERE / "texture_pipeline.py")
texture = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(texture)

REFERENCES = {
    "fence": "fence", "fence_gate": "fence_gate", "treasurechest": "treasure_chest",
    "wardrobe": "wardrobe", "lantern": "lantern", "statue": "statue_small",
    "homesign": "sign_home", "nightlight": "nightmare_torch", "pighouse": "pig_house",
    "pottedfern": "cave_ferns_potted", "redlantern": "redlantern", "siestahut": "siesta_canopy",
    "tent": "tent", "wall_stone": "wall", "waterpump": "boat_waterpump",
    "decor_chair_classic": "wood_chair", "decor_chair_rocking": "hermit_chair_rocking",
    "decor_table_round": "wood_table", "chesspiece_bishop": "chesspiece",
}
EXTRA_BUILDS = {"chesspiece_bishop": "swap_chesspiece_bishop_stone", "wall_stone": "wall_stone",
                "decor_chair_classic": "stone_chair", "decor_table_round": "stone_table_round"}
REQUIRED = {
    "decor": {"idle"}, "light": {"idle", "idle_on", "idle_off"},
    "fence": {"idle", "hit"},
    "storage": {"idle", "closed", "open", "opening", "closing", "hit"},
    "gate": {"idle", "closed", "opened", "opening", "closing", "hit_closed", "hit_open"},
}


def sha(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def write_json(path: Path, value) -> None:
    path = texture.safe_output(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def hash_name(name: str) -> int:
    out = 0
    for char in name.lower():
        out = (ord(char) + (out << 6) + (out << 16) - out) & 0xFFFFFFFF
    return out


class Reader:
    def __init__(self, data: bytes):
        self.data, self.pos = data, 0

    def take(self, count: int) -> bytes:
        if count < 0 or self.pos + count > len(self.data):
            raise ValueError("truncated binary")
        out = self.data[self.pos:self.pos + count]
        self.pos += count
        return out

    def unpack(self, fmt: str):
        return struct.unpack("<" + fmt, self.take(struct.calcsize("<" + fmt)))

    def count(self, limit=1_000_000) -> int:
        n, = self.unpack("I")
        if n > limit:
            raise ValueError("binary count exceeds safe limit")
        return n

    def string(self) -> str:
        return self.take(self.count(4096)).decode("utf-8")

    def names(self) -> dict:
        result = {}
        for _ in range(self.count(100_000)):
            key, = self.unpack("I")
            result[key] = self.string()
        if self.pos != len(self.data):
            raise ValueError("unexpected binary trailer")
        return result


def parse_build(data: bytes) -> dict:
    rd = Reader(data)
    if rd.take(4) != b"BILD" or rd.unpack("I")[0] != 6:
        raise ValueError("expected BILD v6")
    ns, nf = rd.unpack("II")
    if ns > 4096 or nf > 100_000:
        raise ValueError("oversized build")
    out = {"name": rd.string(), "atlases": [rd.string() for _ in range(rd.count(64))], "symbols": []}
    for _ in range(ns):
        key, = rd.unpack("I")
        symbol = {"hash": key, "frames": []}
        for _ in range(rd.count(100_000)):
            f = rd.unpack("IIffffII")
            symbol["frames"].append(dict(zip(("frame", "duration", "x", "y", "w", "h", "start", "count"), f)))
        out["symbols"].append(symbol)
    out["vertices"] = [list(rd.unpack("6f")) for _ in range(rd.count(5_000_000))]
    names = rd.names()
    out["strings"] = {str(k): v for k, v in names.items()}
    if sum(len(s["frames"]) for s in out["symbols"]) != nf:
        raise ValueError("build frame count mismatch")
    for symbol in out["symbols"]:
        symbol["name"] = names.get(symbol["hash"], str(symbol["hash"]))
        for f in symbol["frames"]:
            if f["count"] % 3 or f["start"] + f["count"] > len(out["vertices"]):
                raise ValueError("invalid build triangle range")
    return out


def parse_anim(data: bytes) -> dict:
    rd = Reader(data)
    if rd.take(4) != b"ANIM" or rd.unpack("I")[0] != 4:
        raise ValueError("expected ANIM v4")
    ne, nf, nev, nc = rd.unpack("4I")
    if nc > 4096:
        raise ValueError("oversized clip count")
    clips = []
    for _ in range(nc):
        name = rd.string()
        facing, bank, fps, frames = rd.unpack("BIfI")
        if not facing or not 0 < fps <= 240 or not 0 < frames <= 100_000:
            raise ValueError("invalid animation metadata")
        clip = {"name": name, "facing": facing, "bank_hash": bank, "fps": fps, "frames": []}
        for _ in range(frames):
            f = {"bounds": list(rd.unpack("4f")), "events": [rd.unpack("I")[0] for _ in range(rd.count(4096))], "elements": []}
            for _ in range(rd.count(4096)):
                s, idx, layer, *matrix = rd.unpack("III7f")
                if not all(math.isfinite(v) for v in matrix):
                    raise ValueError("non-finite matrix")
                f["elements"].append({"symbol": s, "frame": idx, "layer": layer, "matrix": matrix})
            clip["frames"].append(f)
        clips.append(clip)
    names = rd.names()
    if sum(len(c["frames"]) for c in clips) != nf or sum(len(f["elements"]) for c in clips for f in c["frames"]) != ne or sum(len(f["events"]) for c in clips for f in c["frames"]) != nev:
        raise ValueError("ANIM header totals mismatch")
    for c in clips:
        c["bank"] = names.get(c["bank_hash"], str(c["bank_hash"]))
    return {"clips": clips, "strings": {str(k): v for k, v in names.items()}}


def put_string(out: io.BytesIO, text: str) -> None:
    data = text.encode("utf-8")
    out.write(struct.pack("<I", len(data)) + data)


def put_names(out: io.BytesIO, names: dict) -> None:
    out.write(struct.pack("<I", len(names)))
    for key, text in sorted(names.items()):
        out.write(struct.pack("<I", key)); put_string(out, text)


def encode_build(name: str, symbols: dict[str, list[dict]], vertices: list, atlas_count: int) -> bytes:
    """Shared BILD encoder: sprite quads and real interior triangle meshes."""
    out = io.BytesIO()
    out.write(b"BILD" + struct.pack("<III", 6, len(symbols), sum(map(len, symbols.values()))))
    put_string(out, name)
    out.write(struct.pack("<I", atlas_count))
    for i in range(atlas_count):
        put_string(out, f"atlas-{i}.tex")
    names = {}
    for symbol, frames in symbols.items():
        key = hash_name(symbol); names[key] = symbol
        out.write(struct.pack("<II", key, len(frames)))
        for f in frames:
            out.write(struct.pack("<IIffffII", *(f[k] for k in ("frame", "duration", "x", "y", "w", "h", "start", "count"))))
    out.write(struct.pack("<I", len(vertices)))
    for v in vertices:
        out.write(struct.pack("<6f", *v))
    put_names(out, names)
    return out.getvalue()


def atlas_pages(sprites: list[Image.Image]) -> tuple[list[Image.Image], list[tuple]]:
    """Shelf pack without resampling. Pages <=4096, or 8192 for 4096+padding."""
    if not sprites or any(max(im.size) > 4096 for im in sprites):
        raise ValueError("atlas source must contain native images <=4096 per axis")
    limit = max(4096, 1 << (max(max(im.size) for im in sprites) + 3).bit_length())
    layouts, places = [[]], []
    x = y = shelf = 0
    for sprite in sprites:
        w, h = sprite.width + 4, sprite.height + 4
        if x + w > limit:
            x = 0; y += shelf; shelf = 0
        if y + h > limit:
            layouts.append([]); x = y = shelf = 0
        page = len(layouts) - 1
        layouts[page].append((sprite, x + 2, y + 2))
        places.append((page, x + 2, y + 2))
        x += w; shelf = max(shelf, h)
    atlases = []
    for entries in layouts:
        aw = 1 << (max(px + im.width + 2 for im, px, py in entries) - 1).bit_length()
        ah = 1 << (max(py + im.height + 2 for im, px, py in entries) - 1).bit_length()
        atlas = Image.new("RGBA", (aw, ah))
        for im, px, py in entries:
            atlas.alpha_composite(im, (px, py))
        atlases.append(atlas)
    return atlases, places


def registered_states(image: Image.Image, opened: Image.Image, count: int = 8) -> list[Image.Image]:
    """Fallback: registered local cross-dissolve, NOT a claimed hinge rig.

    Unchanged frame pixels remain byte-identical. Changed door/lid pixels alone
    transition; the explicit closed/open endpoints are never distorted.
    """
    if opened.size != image.size or not opened.getchannel("A").getbbox():
        raise ValueError("open state must be nonempty and registered to the closed canvas")
    if not 6 <= count <= 16:
        raise ValueError("state animation must have 6..16 effective frames")
    delta = ImageChops.difference(image, opened)
    if not any(delta.getchannel(c).getbbox() for c in "RGBA"):
        raise ValueError("closed/open art is identical; real state artwork is required")
    states = []
    # Premultiplied interpolation avoids dark transparent-edge halos.
    a, b = image.convert("RGBa"), opened.convert("RGBa")
    for i in range(count):
        t = i / (count - 1); t = t * t * (3 - 2 * t)
        states.append(image.copy() if i == 0 else opened.copy() if i == count-1 else Image.blend(a, b, t).convert("RGBA"))
    if len({sha(im.tobytes()) for im in states}) != count:
        raise ValueError("open art differs too little to produce distinct effective frames")
    return states


def compile_build(prefab: str, image: Image.Image, open_image: Image.Image | None = None,
                  *, state_images: list[Image.Image] | None = None,
                  layers: dict[str, Image.Image] | None = None) -> tuple[bytes, list[Image.Image], dict]:
    box = image.getchannel("A").getbbox()
    if box is None:
        raise ValueError("empty art")
    w, h = box[2] - box[0], box[3] - box[1]
    # Anchor/scale always come from CLOSED art; open art may extend outwards.
    anchor = ((box[0] + box[2]) / 2, box[3])
    states = state_images or ([image, open_image] if open_image is not None else [image])
    entries = [("furniture", i, im) for i, im in enumerate(states)]
    entries += [(name, 0, im) for name, im in (layers or {}).items()]
    crops, bounds = [], []
    for name, index, im in entries:
        if im.size != image.size:
            raise ValueError(f"{name}: state/layer canvas differs from registered closed art")
        crop = im.getchannel("A").getbbox()
        if crop is None:
            raise ValueError(f"{name}: empty state/layer")
        bounds.append(crop); crops.append(im.crop(crop))
    atlases, places = atlas_pages(crops)
    vertices, symbols = [], {}
    for (name, index, im), crop, sprite, (page, px, py) in zip(entries, bounds, crops, places):
        aw, ah = atlases[page].size
        u1, u2 = px / aw, (px + sprite.width) / aw
        vt, vb = 1 - py / ah, 1 - (py + sprite.height) / ah
        x1, x2 = crop[0]-anchor[0], crop[2]-anchor[0]
        y1, y2 = crop[1]-anchor[1], crop[3]-anchor[1]
        start = len(vertices)
        vertices += [[x1,y1,0,u1,vt,page], [x2,y2,0,u2,vb,page], [x1,y2,0,u1,vb,page],
                     [x1,y1,0,u1,vt,page], [x2,y1,0,u2,vt,page], [x2,y2,0,u2,vb,page]]
        symbols.setdefault(name, []).append({"frame":index,"duration":1,"x":(x1+x2)/2,"y":(y1+y2)/2,
                                            "w":x2-x1,"h":y2-y1,"start":start,"count":6})
    return encode_build(prefab, symbols, vertices, len(atlases)), atlases, {
        "crop":list(box),"width":w,"height":h,"anchor":list(anchor),"states":len(states),
        "symbol":hash_name("furniture"),"atlas_pages":len(atlases),"layered":bool(layers),
        "state_bounds":[list(b) for b in bounds[:len(states)]],
        "symbol_bounds":{n:[f["x"]-f["w"]/2,f["y"]-f["h"]/2,f["x"]+f["w"]/2,f["y"]+f["h"]/2] for n,fs in symbols.items() for f in fs[:1]}}


def compile_anim(prefab: str, clips: list[dict]) -> bytes:
    out = io.BytesIO()
    total = sum(len(c["frames"]) for c in clips)
    ne = sum(len(f.get("elements", [None])) for c in clips for f in c["frames"])
    nev = sum(len(f.get("events", [])) for c in clips for f in c["frames"])
    out.write(b"ANIM" + struct.pack("<5I", 4, ne, total, nev, len(clips)))
    bank, symbol = hash_name(prefab), hash_name("furniture")
    names = {bank:prefab, symbol:"furniture"}
    for c in clips:
        put_string(out, c["name"])
        out.write(struct.pack("<BIfI", c["facing"], bank, c["fps"], len(c["frames"])))
        for f in c["frames"]:
            events = f.get("events", [])
            elements = f.get("elements", [{"symbol":symbol,"frame":f.get("state",0),"layer":symbol,"matrix":f.get("matrix",[1,0,0,1,0,0,-5])}])
            out.write(struct.pack("<4fI", *f["bounds"], len(events)))
            for event in events:
                out.write(struct.pack("<I", event))
            out.write(struct.pack("<I", len(elements)))
            for e in elements:
                key = e["symbol"]
                if isinstance(key, str):
                    names[hash_name(key)] = key; key = hash_name(key)
                layer = e.get("layer", key)
                if isinstance(layer, str):
                    names[hash_name(layer)] = layer; layer = hash_name(layer)
                out.write(struct.pack("<III7f", key, e.get("frame",0), layer, *e["matrix"]))
    put_names(out, names)
    return out.getvalue()


def symbol_frame(build: dict, key: int | str, index: int) -> dict | None:
    if isinstance(key,str):
        key = hash_name(key)
    for symbol in build["symbols"]:
        if symbol["hash"] == key:
            for f in symbol["frames"]:
                if f["frame"] <= index < f["frame"] + f["duration"]:
                    return f
    return None


def triangles(build: dict, frame: dict) -> list:
    result = []
    for element in sorted(frame["elements"], key=lambda e: e["matrix"][6]):
        f = symbol_frame(build, element["symbol"], element["frame"])
        if f is None:
            continue
        a,b,c,d,tx,ty,z = element["matrix"]
        vertices = build["vertices"][f["start"]:f["start"] + f["count"]]
        for start in range(0, len(vertices), 3):
            tri = []
            for x,y,_,u,v,atlas in vertices[start:start+3]:
                tri.append((a*x+c*y+tx, b*x+d*y+ty, u, v, int(round(atlas))))
            if len(tri) == 3:
                result.append(tri)
    return result


def affine_triangle(dest: list, source: list) -> tuple | None:
    x0,y0 = dest[0]; x1,y1 = dest[1]; x2,y2 = dest[2]
    det = (x1-x0)*(y2-y0) - (x2-x0)*(y1-y0)
    if abs(det) < 1e-8:
        return None
    def coeff(values):
        v0,v1,v2 = values
        a = ((v1-v0)*(y2-y0) - (v2-v0)*(y1-y0)) / det
        b = ((x1-x0)*(v2-v0) - (x2-x0)*(v1-v0)) / det
        return a,b,v0-a*x0-b*y0
    return coeff([p[0] for p in source]) + coeff([p[1] for p in source])


def triangle_mask(points: list, size: tuple) -> Image.Image:
    """Pixel-center, half-open coverage: shared edges must not blend twice.

    Pillow polygon includes both sides of a common diagonal, unlike the GPU's
    top-left fill convention. That drew an invented seam across translucent
    registered door states. Scanline spans own left/top, not right/bottom edges.
    """
    mask = Image.new("L",size); draw = ImageDraw.Draw(mask)
    for row in range(size[1]):
        y = row+.5; crosses = []
        for i in range(3):
            x1,y1 = points[i]; x2,y2 = points[(i+1)%3]
            if min(y1,y2) <= y < max(y1,y2):
                crosses.append(x1+(x2-x1)*(y-y1)/(y2-y1))
        if len(crosses) < 2:
            continue
        left = max(0,math.ceil(min(crosses)-.5-1e-9))
        right = min(size[0],math.ceil(max(crosses)-.5-1e-9))
        if right > left:
            draw.line((left,row,right-1,row),fill=255)
    return mask


def render_frame(build: dict, frame: dict, atlases: list[Image.Image], size=(400,400), scale: float | None = None, center=None, background=(238,231,224,255)) -> Image.Image:
    tris = triangles(build, frame)
    result = Image.new("RGBA", size, background)
    if not tris:
        return result
    points = [v for t in tris for v in t]
    xmin,ymin = min(p[0] for p in points), min(p[1] for p in points)
    xmax,ymax = max(p[0] for p in points), max(p[1] for p in points)
    if scale is None:
        scale = min((size[0]-32)/max(1,xmax-xmin), (size[1]-40)/max(1,ymax-ymin))
    cx,cy = center or ((xmin+xmax)/2, (ymin+ymax)/2)
    ox,oy = size[0]/2-cx*scale, size[1]/2-cy*scale
    draw = ImageDraw.Draw(result)
    ground = oy
    if 0 <= ground < size[1]:
        draw.line((0,ground,size[0],ground), fill=(160,149,139,255), width=1)
    for tri in tris:
        index = tri[0][4]
        if not 0 <= index < len(atlases):
            raise ValueError("missing referenced atlas")
        atlas = atlases[index]
        dst = [(v[0]*scale+ox,v[1]*scale+oy) for v in tri]
        # Use the real BC3 mip level for minified offline views. This changes only
        # preview sampling, not world bitmaps, UVs, geometry or the packed assets.
        source_pixels = [(v[2]*atlas.width,(1-v[3])*atlas.height) for v in tri]
        ratio = max(math.hypot(source_pixels[(j+1)%3][0]-source_pixels[j][0], source_pixels[(j+1)%3][1]-source_pixels[j][1]) /
                    max(.001, math.hypot(dst[(j+1)%3][0]-dst[j][0], dst[(j+1)%3][1]-dst[j][1])) for j in range(3))
        mips = atlas.info.get('ktex_mip_images')
        if mips and ratio >= 2:
            level = min(len(mips)-1, max(0, int(math.log2(ratio))))
            if level:
                atlas = mips[level]
        src = [(v[2]*atlas.width,(1-v[3])*atlas.height) for v in tri]
        # Rasterize only the triangle's clipped bounding rectangle. Interior
        # shells have thousands of sub-triangles; full-page warps per triangle
        # would turn a small preview into billions of unnecessary pixel samples.
        left = max(0,math.floor(min(p[0] for p in dst))-1)
        top = max(0,math.floor(min(p[1] for p in dst))-1)
        right = min(size[0],math.ceil(max(p[0] for p in dst))+1)
        bottom = min(size[1],math.ceil(max(p[1] for p in dst))+1)
        if right <= left or bottom <= top:
            continue
        local_dst = [(x-left,y-top) for x,y in dst]
        affine = affine_triangle(local_dst, src)
        if affine is None:
            continue
        patch_size = (right-left,bottom-top)
        warped = atlas.transform(patch_size, Image.Transform.AFFINE, affine, Image.Resampling.BILINEAR)
        mask = triangle_mask(local_dst,patch_size)
        layer = Image.new("RGBA", patch_size)
        layer.paste(warped, (0,0), mask)
        result.alpha_composite(layer,(left,top))
    return result


def world_view(build: dict, anim: dict) -> tuple:
    points = [v for c in anim["clips"] for f in c["frames"] for t in triangles(build,f) for v in t]
    xmin,xmax = min(p[0] for p in points),max(p[0] for p in points)
    ymin,ymax = min(p[1] for p in points),max(p[1] for p in points)
    size = (max(768,math.ceil((xmax-xmin)*.30)+40),max(384,math.ceil((ymax-ymin)*.30)+48))
    return size, ((xmin+xmax)/2,(ymin+ymax)/2)


def render_world(build: dict, frame: dict, atlases: list, viewport: tuple) -> Image.Image:
    size, center = viewport
    return render_frame(build,frame,atlases,size,scale=.30,center=center)


def motion_view(build: dict, anim: dict) -> tuple:
    points = [v for c in anim["clips"] for f in c["frames"] for t in triangles(build,f) for v in t]
    xmin,xmax = min(p[0] for p in points),max(p[0] for p in points)
    ymin,ymax = min(p[1] for p in points),max(p[1] for p in points)
    return min(228/max(1,xmax-xmin),220/max(1,ymax-ymin)),((xmin+xmax)/2,(ymin+ymax)/2)


def render_motion(build: dict, frame: dict, atlases: list, viewport: tuple) -> Image.Image:
    scale,center = viewport
    return render_frame(build,frame,atlases,(256,244),scale=scale,center=center)


def font(size=16):
    for candidate in (Path("C:/Windows/Fonts/msyh.ttc"), Path("C:/Windows/Fonts/arial.ttf")):
        if candidate.is_file():
            return ImageFont.truetype(str(candidate), size)
    return ImageFont.load_default()


def contact_sheet(tiles: list[tuple[str, Image.Image]], path: Path, columns=5, title="STELLA DECOR") -> None:
    path = texture.safe_output(path)
    width, height, gutter, top = 256, 286, 12, 54
    rows = max(1, math.ceil(len(tiles)/columns))
    sheet = Image.new("RGB", (gutter+(width+gutter)*columns, top+gutter+(height+gutter)*rows), (237,232,226))
    d = ImageDraw.Draw(sheet)
    d.text((gutter,14), title, fill=(65,56,48), font=font(23))
    for i,(label,image) in enumerate(tiles):
        x,y = gutter+(i%columns)*(width+gutter), top+gutter+(i//columns)*(height+gutter)
        d.rounded_rectangle((x,y,x+width,y+height), radius=8, fill=(250,247,242))
        tile = image.convert("RGBA")
        tile.thumbnail((width-12, height-38), Image.Resampling.LANCZOS)
        sheet.paste(tile, (x+(width-tile.width)//2, y+4+(height-38-tile.height)//2), tile)
        d.text((x+8,y+height-28), label[:34], font=font(13), fill=(67,58,49))
    path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(path)


def clip_summary(anim: dict) -> list:
    return [{"name": c["name"], "facing": c["facing"], "fps": c["fps"], "frames": len(c["frames"]), "seconds": len(c["frames"])/c["fps"], "first_bounds": c["frames"][0]["bounds"]} for c in anim["clips"]]


def references(args) -> None:
    game = args.game_root.resolve()
    work = args.output.resolve() if args.output else HERE / "work" / ("references_" + datetime.now().strftime("%Y%m%d_%H%M%S") + "_" + uuid.uuid4().hex[:6])
    work = texture.safe_output(work, game)
    if work.exists():
        raise ValueError(f"reference extraction root must be NEW and empty: {work}")
    work.mkdir(parents=True)
    manifest = {"schema": 1, "created_utc": datetime.now(timezone.utc).isoformat(), "game_root": str(game), "extraction_root": str(work), "binary_formats": {"build": "BILD v6", "anim": "ANIM v4", "texture": "KTEX BC3/DXT5"}, "converter": str(texture.DEFAULT_CONVERTER), "references": {}, "required_clips": {k:sorted(v) for k,v in REQUIRED.items()}, "limitations": ["Single input PNG is one registered sprite, not independently hinged/layered artwork.", "Gate opening/closing are synthesized between original poses because fence_gate has no transition clips.", "Catalog conceptual chair/table references are mapped to actual stone/hermit chair/table packages."]}
    overview = []
    for prefab, package in REFERENCES.items():
        source = game / "data/anim" / (package + ".zip")
        if not source.is_file():
            raise FileNotFoundError(f"missing actual reference package: {source}")
        directory = work / prefab
        directory.mkdir()  # Each archive gets its own newly empty extraction directory.
        extras = [EXTRA_BUILDS[prefab]] if prefab in EXTRA_BUILDS else []
        members, builds = {}, []
        with ZipFile(source) as z:
            for info in z.infolist():
                name = info.filename
                if name not in {"anim.bin", "build.bin"} and not (name.startswith("atlas-") and name.endswith(".tex") and "/" not in name and "\\" not in name):
                    raise ValueError(f"unexpected member in reference: {name}")
                if info.file_size > 64*1024*1024:
                    raise ValueError("oversized archive member")
                data = z.read(info)
                (directory / name).write_bytes(data)
                members[name] = {"bytes": len(data), "sha256": sha(data)}
        anim = parse_anim((directory / "anim.bin").read_bytes())
        build = parse_build((directory / "build.bin").read_bytes()) if (directory / "build.bin").is_file() else None
        if extras:
            # Separate additional build archives; never mingle archive contents.
            for extra in extras:
                extra_dir = directory / (extra + "_build")
                extra_dir.mkdir()
                with ZipFile(game / "data/anim" / (extra+".zip")) as z:
                    for info in z.infolist():
                        if info.filename == "build.bin" or (info.filename.startswith("atlas-") and info.filename.endswith(".tex") and "/" not in info.filename):
                            (extra_dir/info.filename).write_bytes(z.read(info))
                build = parse_build((extra_dir/"build.bin").read_bytes())
                builds.append({"source": str(game/"data/anim"/(extra+".zip")), "directory": str(extra_dir)})
                atlas_dir = extra_dir
        else:
            atlas_dir = directory
        atlases = []
        if build:
            write_json(directory / "build.json", build)
            for atlas in build["atlases"]:
                data = (atlas_dir/atlas).read_bytes()
                image = texture.decode_ktex(data)
                image.save(atlas_dir/(Path(atlas).stem+".png"))
                atlases.append(image)
            # Actual symbol-frame images, reconstructed from atlas alpha triangles.
            symbol_dir = directory / "symbols"
            symbol_dir.mkdir()
            for symbol in build["symbols"]:
                safe_name = "".join(c if c.isalnum() or c in "_-" else "_" for c in symbol["name"])
                for f in symbol["frames"]:
                    synthetic = {"elements": [{"symbol":symbol["hash"], "frame":f["frame"], "matrix":[1,0,0,1,0,0,0]}]}
                    size = (max(1,math.ceil(f["w"])+4),max(1,math.ceil(f["h"])+4))
                    render_frame(build, synthetic, atlases, size, scale=1, center=(f["x"],f["y"]), background=(0,0,0,0)).save(symbol_dir/(f"{safe_name}_{f['frame']:03d}.png"))
        write_json(directory / "anim.json", anim)
        preview_tiles = []
        seen = set()
        for clip in anim["clips"]:
            if clip["name"] in seen:
                continue
            seen.add(clip["name"])
            if not build or len(preview_tiles) >= 20:
                continue
            for frame_index in sorted({0, len(clip["frames"])-1}):
                tile = render_frame(build, clip["frames"][frame_index], atlases, (244,244))
                preview_tiles.append((f"{clip['name']} f{frame_index} / {clip['fps']:g}fps",tile))
        if preview_tiles:
            contact_sheet(preview_tiles, directory/"contact.png", columns=4, title=f"ORIGINAL {package}")
            overview.append((prefab+" / "+package, preview_tiles[0][1]))
        record = {"source_prefab": prefab, "package": source.name, "source_path": str(source), "source_sha256":sha(source.read_bytes()), "directory":str(directory), "bank":anim["clips"][0]["bank"], "build":build["name"] if build else None, "members":members, "clips":clip_summary(anim), "symbols": [{"name":s["name"], "frames":len(s["frames"])} for s in build["symbols"]] if build else [], "extra_builds":builds}
        manifest["references"][prefab] = record
        print(f"reference {prefab}: {source.name}, {len(anim['clips'])} clips", flush=True)
    contact_sheet(overview, work/"original_overview.png", columns=5, title="ORIGINAL DST REFERENCE CONTACT")
    write_json(MANIFEST, manifest)
    print(f"Reference manifest: {MANIFEST}\nContact: {work/'original_overview.png'}")


def load_references() -> dict:
    manifest = json.loads(MANIFEST.read_text(encoding="utf-8"))
    result = {}
    for key, record in manifest["references"].items():
        directory = Path(record["directory"])
        data = (directory/"anim.bin").read_bytes()
        if sha(data) != record["members"]["anim.bin"]["sha256"]:
            raise ValueError(f"extracted original changed: {key}")
        result[key] = parse_anim(data)
    return result


def choose(clips: list, names: list[str], facing=255) -> dict:
    for name in names:
        candidates = [c for c in clips if c["name"] == name]
        if candidates:
            return next((c for c in candidates if c["facing"] == facing), candidates[0])
    return clips[0]


def pose_matrix(frame: dict, symbol_names: dict, target: str | None = None) -> list:
    if not frame["elements"]:
        return [1,0,0,1,0,0,0]
    candidates = [e for e in frame["elements"] if target and symbol_names.get(str(e["symbol"])) == target]
    if not candidates:
        candidates = [e for e in frame["elements"] if not any(s in symbol_names.get(str(e["symbol"]), "").lower() for s in ["shadow", "sparkle", "grnd", "halo", "portal"])]
    return (candidates[0] if candidates else frame["elements"][0])["matrix"]


def normalize_motion(current: list, base: list) -> tuple:
    a,b,c,d = base[:4]
    det = a*d-b*c
    if abs(det) < 1e-7:
        return 1,0,0,1
    ia,ib,ic,id_ = d/det,-b/det,-c/det,a/det
    a,b,c,d = current[:4]
    # Current linear transform * inverse(base), with extreme single-sprite warps clamped.
    values = (a*ia+c*ib,b*ia+d*ib,a*ic+c*id_,b*ic+d*id_)
    if abs(values[0]) < .05 or abs(values[3]) < .05 or any(abs(v)>2 for v in values) or values[0]*values[3]-values[1]*values[2] <= 0:
        # Original multi-symbol rigs sometimes flip a lid or opposite-direction
        # post. A registered full sprite must not inherit that back-facing flip.
        return 1,0,0,1
    return values


def frame_for(motion: tuple, geometry: dict, world_height: float, state=0, ground=True) -> dict:
    a,b,c,d = motion
    scale = world_height/geometry["height"]
    a,b,c,d = a*scale,b*scale,c*scale,d*scale
    if geometry.get("state_bounds"):
        ax, ay = geometry["anchor"]
        x1,y1,x2,y2 = geometry["state_bounds"][state]
        corners = [(x1-ax,y1-ay),(x2-ax,y1-ay),(x2-ax,y2-ay),(x1-ax,y2-ay)]
    else:
        w,h = geometry["width"],geometry["height"]
        corners = [(-w/2,-h),(w/2,-h),(w/2,0),(-w/2,0)]
    points = [(a*x+c*y,b*x+d*y) for x,y in corners]
    # Preserve shared registration: do not shift an open door's swinging leaves.
    tx = 0
    ty = -max(p[1] for p in points) if ground and state == 0 else 0
    xs,ys = [p[0]+tx for p in points],[p[1]+ty for p in points]
    return {"bounds": [(min(xs)+max(xs))/2,(min(ys)+max(ys))/2,max(xs)-min(xs),max(ys)-min(ys)], "matrix":[a,b,c,d,tx,ty,-5], "state":state}


def hinge_frame(row: dict, geometry: dict, t: float) -> dict:
    config = row["door_animation"]
    scale = row["world_height"] / geometry["height"]
    anchor = geometry["anchor"]
    elements, points = [], []
    for i, name in enumerate(("door_frame", "door_left", "door_right")):
        a,b,c,d,tx,ty = 1,0,0,1,0,0
        if i:
            px, py = config["hinges"][i-1]
            px -= anchor[0]; py -= anchor[1]
            angle = math.radians(config.get("open_angle", 82)) * t
            a = math.cos(angle)
            # Only leaves turn around their hinges. Posts/frame never flatten.
            b = (1 if i == 1 else -1) * math.sin(angle) * config.get("depth_shear", .18)
            tx = px * (1-a); ty = -b * px
        matrix = [a*scale,b*scale,c*scale,d*scale,tx*scale,ty*scale,-5+i*.1]
        x1,y1,x2,y2 = geometry["symbol_bounds"][name]
        points += [(matrix[0]*x+matrix[2]*y+matrix[4],matrix[1]*x+matrix[3]*y+matrix[5]) for x,y in ((x1,y1),(x2,y1),(x2,y2),(x1,y2))]
        elements.append({"symbol":name,"frame":0,"layer":name,"matrix":matrix})
    xs,ys = [p[0] for p in points],[p[1] for p in points]
    return {"bounds":[(min(xs)+max(xs))/2,(min(ys)+max(ys))/2,max(xs)-min(xs),max(ys)-min(ys)],"elements":elements}


def retarget(row: dict, refs: dict, geometry: dict) -> tuple[list, list]:
    kind = row["kind"]
    key = row.get("reference_prefab")
    if key not in refs:
        key = {"decor":"statue", "storage":"treasurechest", "light":"lantern", "fence":"fence", "gate":"fence_gate"}[kind]
    original = refs[key]
    # Storage contract uses original chest timings regardless of conceptual furniture type.
    if kind == "storage":
        key, original = "treasurechest", refs["treasurechest"]
    if kind == "gate":
        key, original = "fence_gate", refs["fence_gate"]
    native = original["clips"]
    strings = original["strings"]
    out, provenance = [], []
    rest = choose(native,["closed","idle","idle_off","full","med"])
    target = {"treasurechest":"chest01","fence_gate":"gate","fence":"fence_posts"}.get(key)
    base = pose_matrix(rest["frames"][0],strings,target)
    has_open = geometry["states"] > 1
    open_state = geometry["states"] - 1
    def transition(name, source):
        count = row.get("door_animation", {}).get("frames", 8)
        frames = []
        for i in range(count):
            t = i / (count-1) if name in ("opening", "close_open") else 1-i/(count-1)
            if geometry.get("layered") and 0 < t < 1:
                frames.append(hinge_frame(row, geometry, t))
            else:
                state = round(t*open_state) if has_open else 0
                frames.append(frame_for((1,0,0,1),geometry,row["world_height"],state,ground=False))
        out.append({"name":name,"facing":255,"fps":source["fps"],"frames":frames})
        mode = "independent_hinged_leaves" if geometry.get("layered") else "registered_local_cross_dissolve" if has_open else "always_open_passage_no_moving_door"
        provenance.append({"clip":name,"source_package":REFERENCES[key]+".zip","source_clip":source["name"],"mode":mode,"effective_frames":count if has_open else 1})
    def add(name, source, state=0, last_only=False, facing=None, neutral=False):
        frames = source["frames"][-1:] if last_only else source["frames"]
        converted = []
        for i,f in enumerate(frames):
            if state in {"opening", "closing"}:
                opened = i >= len(frames)/2 if state == "opening" else i < len(frames)/2
                state_index = open_state if opened else 0
            else:
                state_index = open_state if state else 0
            converted.append(frame_for((1,0,0,1) if neutral else normalize_motion(pose_matrix(f,strings,target),base), geometry,row["world_height"],state_index if has_open else 0))
        out.append({"name":name,"facing":source["facing"] if facing is None else facing,"fps":source["fps"],"frames":converted})
        provenance.append({"clip":name,"source_package":REFERENCES[key]+".zip","source_clip":source["name"],"source_facing":source["facing"],"mode":"last_frame" if last_only else "single_sprite_affine_retarget"})
    if kind == "storage":
        opened,closing,hit = choose(native,["open"]),choose(native,["close"]),choose(native,["hit"])
        add("idle",rest,neutral=True); add("closed",rest,neutral=True)
        transition("opening",opened); add("open",opened,state=1,last_only=True,neutral=True)
        transition("closing",closing); add("hit",hit)
        transition("close",closing); add("place",choose(native,["place","closed"]))
    elif kind == "gate":
        # Keep all actual original directional names for interoperability. Closed pose is
        # neutral to preserve the designed single-image art, rather than duplicate posts.
        for source in native:
            if source["name"] == "inventory":
                continue
            is_open = source["name"].endswith("_open")
            add(source["name"],source,state=int(is_open),neutral=True)
        closed = choose(native,["idle"],8)
        opened = choose(native,["idle_open"],8)
        hit_closed, hit_open = choose(native,["hit"],8),choose(native,["hit_open"],8)
        add("closed",closed,facing=255,neutral=True)
        add("opened",opened,state=1,facing=255,neutral=True)
        add("open",opened,state=1,facing=255,neutral=True)
        add("hit_closed",hit_closed,facing=255)
        # Existing hit_open is directional; preserve it and make no overlapping 255 clip.
        # The native clip covers every facing collectively; compatibility parser checks all.
        transition("opening",closed)
        transition("closing",closed)
    else:
        idle_names = ["idle_off","idle","closed","full","med"]
        rest = choose(native,idle_names)
        add("idle",rest,neutral=True,facing=255)
        if kind == "light":
            add("idle_off",choose(native,["idle_off","idle","closed"]),neutral=True,facing=255)
            add("idle_on",choose(native,["idle_on","idle","closed"]),neutral=True,facing=255)
        hit = choose(native,["hit","idle","closed","full"])
        add("hit",hit,facing=255)
        if kind == "fence" and any(c["name"] == "idle" for c in native):
            # Original facing masks retained, without forcing one 3/4 PNG into thin-side art.
            out = [c for c in out if c["name"] not in {"idle", "hit"}]
            for source in native:
                if source["name"] in {"idle", "hit"}:
                    add(source["name"],source,neutral=source["name"] == "idle")
            if not any(c["name"] == "hit" for c in out):
                add("hit",hit,facing=255)
    names = {c["name"] for c in out}
    if not REQUIRED[kind] <= names:
        raise ValueError(f"missing contract clips: {REQUIRED[kind]-names}")
    return out, provenance


def validate_bundle(path: Path, prefab: str | None = None, kind: str | None = None) -> dict:
    with ZipFile(path) as z:
        names = z.namelist()
        if len(names) != len(set(names)) or "build.bin" not in names or "anim.bin" not in names:
            raise ValueError(f"not a genuine compiled bundle: {names}")
        build, anim = parse_build(z.read("build.bin")), parse_anim(z.read("anim.bin"))
        if set(names) != {"build.bin","anim.bin",*build["atlases"]}:
            raise ValueError("unexpected/missing atlas members")
        textures = []
        for i, atlas in enumerate(build["atlases"]):
            if atlas != f"atlas-{i}.tex":
                raise ValueError("atlas filename mismatch")
            textures.append(texture.inspect_ktex(z.read(atlas)))
        tex = textures[0]

    expected = prefab or build["name"]
    if build["name"] != expected or any(c["bank"] != expected for c in anim["clips"]):
        raise ValueError("bank/build mismatch")
    for i in range(0, len(build["vertices"]), 3):
        v0,v1,v2 = build["vertices"][i:i+3]
        cross = (v1[0]-v0[0])*(v2[1]-v0[1])-(v2[0]-v0[0])*(v1[1]-v0[1])
        if not math.isfinite(cross) or cross <= 0:
            raise ValueError("non-positive BILD winding: front-face mesh picking would fail")
        for vertex in (v0,v1,v2):
            if not all(math.isfinite(v) for v in vertex) or not 0 <= vertex[5] < len(textures) or vertex[5] != round(vertex[5]):
                raise ValueError("invalid atlas vertex")
    clip_names = {c["name"] for c in anim["clips"]}
    if kind and not REQUIRED[kind] <= clip_names:
        raise ValueError("required animation missing")
    masks = {}
    for c in anim["clips"]:
        if masks.get(c["name"],0) & c["facing"]:
            raise ValueError(f"overlapping facing masks: {c['name']}")
        masks[c["name"]] = masks.get(c["name"],0) | c["facing"]
        for f in c["frames"]:
            for e in f["elements"]:
                if symbol_frame(build,e["symbol"],e["frame"]) is None:
                    raise ValueError("animation references missing symbol/frame")
                a,b,c_,d = e["matrix"][:4]
                if a*d-b*c_ <= 0:
                    raise ValueError("non-positive transform winding: directional front-face picking would fail")
    if kind and any(masks.get(n,0) != 255 for n in REQUIRED[kind]):
        raise ValueError("required clip does not cover all facings")
    return {"prefab":expected,"bytes":path.stat().st_size,"build_version":6,"anim_version":4,"texture":tex,
            "textures":textures,"atlas_pages":len(textures),"positive_winding":True,"clips":clip_summary(anim)}


def requires_state(row: dict) -> bool:
    if row["kind"] == "gate":
        return row.get("gate_visual", row.get("semantic") != "open_archway")
    return row["kind"] == "storage" and row.get("state_visual", True)


# Registered pixel masks traced from the TWO existing real gate PNGs. A SHA
# guard makes these fail closed if either artwork is regenerated/repositioned.
# New doors can provide leaf_polygons + hinges; no guessed universal rectangle.
GATE_RIGS = {
    "stella_decor_twin_fish_gate": {
        "sha256":"56a74f0c23fd56b5ff4161c91ec4ba60866409d8f65b83b62c111872820709b8",
        "hinges":[[194,942],[783,1009]],
        "leaf_polygons":[
            [[196,353],[223,347],[224,317],[247,314],[253,277],[300,243],[357,219],[414,207],[467,204],[493,211],[493,997],[205,959],[196,705]],
            [[494,211],[541,221],[597,239],[651,269],[704,314],[712,349],[749,380],[776,398],[784,704],[781,1024],[494,997]]]},
    "stella_decor_peach_lattice_gate": {
        "sha256":"47ef64ef03e435c0c6a9b717847aa5dc7412f3ee90039b06def0b1094d60e6f0",
        "hinges":[[270,993],[713,1036]],
        "leaf_polygons":[
            [[356,477],[493,477],[493,1017],[274,996],[270,904],[270,515],[312,511],[326,496],[347,489]],
            [[494,477],[588,493],[611,506],[657,520],[679,542],[703,555],[713,560],[713,1038],[494,1017]]]},
}


def cropped_gate_layers(row: dict, image: Image.Image) -> tuple:
    config = dict(row.get("door_animation",{}))
    polygons = config.get("leaf_polygons")
    if polygons is None and config.get("prefer_hinged",True):
        template = GATE_RIGS.get(row["prefab"])
        if template and sha(image.tobytes()) == template["sha256"]:
            config.update({k:v for k,v in template.items() if k!="sha256"})
            config["rig_source"] = "SHA-guarded manual mask of original closed gate"
            polygons = config["leaf_polygons"]
    if polygons is None:
        return None,config
    if len(polygons)!=2 or any(len(p)<3 or any(len(v)!=2 or not 0<=v[0]<=image.width or not 0<=v[1]<=image.height for v in p) for p in polygons):
        raise ValueError("leaf_polygons must be two accurate source-pixel outlines")
    masks=[]
    for polygon in polygons:
        mask=Image.new("L",image.size);ImageDraw.Draw(mask).polygon([tuple(p) for p in polygon],fill=255);masks.append(mask)
    # Assign any shared boundary once, so reconstructed closed pixels are exact.
    masks[1]=ImageChops.subtract(masks[1],masks[0])
    union=ImageChops.lighter(*masks)
    layers={}
    for name,mask in zip(("door_frame","door_left","door_right"),(ImageChops.invert(union),*masks)):
        layer=image.copy();layer.putalpha(ImageChops.multiply(image.getchannel("A"),mask));layers[name]=layer
    config["mode"]="hinged";config["rig_source"]=config.get("rig_source","explicit source-pixel leaf polygons")
    return layers,config


def state_art(row: dict, image: Image.Image, sprites: Path) -> tuple:
    config = row.get("door_animation", {})
    filename = config.get("open_sprite", row["prefab"] + "__open.png")
    if Path(filename).name != filename or not filename.endswith(".png"):
        raise ValueError("state sprite must be a plain PNG basename")
    path = sprites / filename
    opened = texture.read_sprite(path,row) if path.is_file() else None
    if requires_state(row) and opened is None:
        raise ValueError(f"{row['prefab']}: real registered open artwork missing: {filename}")
    if opened is None:
        return None, None, None
    count = config.get("frames", 8)
    states = registered_states(image, opened, count)
    if row["kind"] == "gate" and requires_state(row):
        box = config.get("passage_box")
        if box is None:
            x1,y1,x2,y2 = image.getchannel("A").getbbox()
            box = [round(x1+(x2-x1)*.35),round(y1+(y2-y1)*.35),round(x1+(x2-x1)*.65),round(y1+(y2-y1)*.85)]
        if len(box) != 4 or not (0 <= box[0] < box[2] <= image.width and 0 <= box[1] < box[3] <= image.height):
            raise ValueError("invalid gate passage_box in source canvas pixels")
        ca,oa = image.getchannel("A").crop(box), opened.getchannel("A").crop(box)
        cleared = sum(c >= 128 and o < 64 for c,o in zip(ca.tobytes(),oa.tobytes())) / (ca.width*ca.height)
        if row.get("semantic")=="interior_room_door" or config.get("passage_style")=="dark_recess":
            # Upright room doors overlay COMPLETE walls. Their real open art
            # contains an opaque dark interior, not an alpha hole into map void.
            # Outdoor gates still require transparent/passable opening pixels.
            before=image.crop(box).convert("RGBA");after=opened.crop(box).convert("RGBA")
            channels=[c.tobytes() for c in (*before.split(),*after.split())]
            recessed=0
            for cr,cg,cb,ca_,r,g,b,a_ in zip(*channels):
                old_luma=(77*cr+150*cg+29*cb)/256
                new_luma=(77*r+150*g+29*b)/256
                if ca_>=128 and a_>=128 and old_luma>=100 and new_luma<=85 and old_luma-new_luma>=35:
                    recessed+=1
            cleared=max(cleared,recessed/(ca.width*ca.height))
        if cleared < config.get("minimum_cleared_fraction", .12):
            raise ValueError(f"{row['prefab']}: open gate lacks a clear passable visual ({cleared:.1%} open/recessed); supply accurate passage_box/open art")
    layers, config = cropped_gate_layers(row,image) if row["kind"]=="gate" else (None,config)
    if layers:
        row["door_animation"] = config
    if config.get("mode", "registered") == "hinged":
        hinges = config.get("hinges")
        if not isinstance(hinges, list) or len(hinges) != 2 or any(not isinstance(p,list) or len(p)!=2 or not 0<=p[0]<=image.width or not 0<=p[1]<=image.height for p in hinges):
            raise ValueError("hinged door needs two registered [x,y] source-pixel pivots")
        if not 5 <= config.get("open_angle",82) <= 85 or not 0 <= config.get("depth_shear",.18) <= .5:
            raise ValueError("unsafe hinge angle/depth_shear")
        if layers is None:
            layers = {}
            for name, suffix in (("door_frame","frame"),("door_left","left"),("door_right","right")):
                layers[name] = texture.read_sprite(sprites/(row["prefab"]+"__"+suffix+".png"),row)
        combined = layers["door_frame"].copy()
        combined.alpha_composite(layers["door_left"]); combined.alpha_composite(layers["door_right"])
        difference = ImageChops.difference(image.convert("RGBa"),combined.convert("RGBa"))
        if max(channel.getextrema()[1] for channel in difference.split()) > 4:
            raise ValueError("hinge layers do not reconstruct the registered closed art")
        states = [image, opened]
    elif config.get("mode", "registered") != "registered":
        raise ValueError("door_animation.mode must be registered or hinged")
    return opened, states, layers


def pack_one(row: dict, image: Image.Image, refs: dict, anim_dir: Path, inventory_dir: Path, preview_dir: Path, converter: Path, open_image=None, *, states=None, layers=None) -> dict:
    anim_dir = texture.safe_output(anim_dir)
    inventory_dir = texture.safe_output(inventory_dir)
    preview_dir = texture.safe_output(preview_dir)
    name = row["prefab"]
    if requires_state(row) and open_image is None:
        raise ValueError(f"{name}: refuse static aliases for a real opening door/lid")
    states = states or (registered_states(image,open_image,row.get("door_animation",{}).get("frames",8)) if open_image is not None else None)
    bild, atlases, geometry = compile_build(name,image,open_image,state_images=states,layers=layers)
    clips, provenance = retarget(row,refs,geometry)
    anim = compile_anim(name,clips)
    preview_dir.mkdir(parents=True,exist_ok=True)
    # Compile in trusted temp directories, validate before atomic install.
    with tempfile.TemporaryDirectory(prefix="stella_anim_") as tmp:
        tmp = Path(tmp)
        for i, atlas in enumerate(atlases):
            texture.convert_texture(atlas,tmp/f"atlas-{i}.tex",converter)
        bundle = tmp/(name+".zip")
        with ZipFile(bundle,"w",compression=ZIP_DEFLATED,compresslevel=6) as z:
            z.writestr("build.bin",bild); z.writestr("anim.bin",anim)
            for i in range(len(atlases)):
                z.write(tmp/f"atlas-{i}.tex",f"atlas-{i}.tex")
        report = validate_bundle(bundle,name,row["kind"])
        # Inventory conversion must also succeed before the new animation is installed.
        texture.write_inventory(image,name,inventory_dir,converter,preview_dir/(name+"_icon.png"))
        anim_dir.mkdir(parents=True,exist_ok=True)
        staged = anim_dir/(name+".zip.tmp")
        staged.write_bytes(bundle.read_bytes()); staged.replace(anim_dir/(name+".zip"))
    report.update({"kind":row["kind"],"world_height":row["world_height"],"geometry":geometry,"source_rgba_sha256":sha(image.tobytes()),
                   "open_rgba_sha256":sha(open_image.tobytes()) if open_image else None,"provenance":provenance,
                   "single_sprite_retarget":not bool(layers),"state_visual":requires_state(row),
                   "state_mode":"hinged" if layers else "registered_local_cross_dissolve" if open_image else "static",
                   "rig_source":row.get("door_animation",{}).get("rig_source"),
                   "limitations":["Independent leaf symbols use a 2D affine hinge approximation between the exact registered endpoint sprites, not a full 3D door model."] if layers else ["Registered-state transitions are local cross-dissolves, not independently hinged leaves."] if open_image else []})
    write_json(preview_dir/(name+".json"),report)
    with ZipFile(anim_dir/(name+".zip")) as z:
        build,anim_data = parse_build(z.read("build.bin")),parse_anim(z.read("anim.bin"))
        decoded = [texture.decode_ktex(z.read(a)) for a in build["atlases"]]
    rest = choose(anim_data["clips"],["closed","idle"])
    # Keep one common world scale but a wide enough viewport for long fences,
    # benches and low shopfronts. The viewport must not crop valid sprite art.
    viewport = world_view(build,anim_data)
    render_world(build,rest["frames"][0],decoded,viewport).save(preview_dir/(name+"_world.png"))
    if row["kind"] in ("storage","gate"):
        tiles=[]
        motion_viewport = motion_view(build,anim_data)
        for clip_name in sorted(REQUIRED[row["kind"]]):
            c=choose(anim_data["clips"],[clip_name],8)
            for i in (range(len(c["frames"])) if clip_name in ("opening","closing") else sorted({0,len(c["frames"])-1})):
                tiles.append((f"{clip_name} {i}/{len(c['frames'])}",render_motion(build,c["frames"][i],decoded,motion_viewport)))
        contact_sheet(tiles,preview_dir/(name+"_motions.png"),columns=4,title=name)
    return report


def selected(args) -> list:
    rows = texture.load_catalog(args.catalog)
    if getattr(args,"only",None):
        requested=set(args.only.split(","))
        rows=[r for r in rows if r["prefab"] in requested or r.get("id") in requested]
        if len(rows)!=len(requested):
            raise ValueError("--only contains unknown/duplicate selection")
    return rows


def build_catalog(args) -> None:
    rows=selected(args)
    missing=[r["prefab"] for r in rows if not (args.sprites/(r["prefab"]+".png")).is_file()]
    if missing and not args.allow_missing:
        raise ValueError(f"{len(missing)} real source PNGs missing. No production placeholders created: "+", ".join(missing))
    rows=[r for r in rows if r["prefab"] not in missing]
    if not rows:
        raise ValueError("no real artwork to build")
    # Preflight every PNG before any production output changes.
    for row in rows:
        image = texture.read_sprite(args.sprites/(row["prefab"]+".png"),row)
        state_art(row,image,args.sprites)
    refs=load_references()
    reports=[]
    for row in rows:
        image=texture.read_sprite(args.sprites/(row["prefab"]+".png"),row)
        opened, states, layers = state_art(row,image,args.sprites)
        reports.append(pack_one(row,image,refs,args.anim_output,args.inventory_output,args.preview_output,args.converter,opened,states=states,layers=layers))
        print(f"compiled {row['prefab']}",flush=True)
    refresh_report(args)
    print(f"Built {len(reports)} real packages. Contact: {args.preview_output/'world_contact.png'}")


def refresh_report(args) -> None:
    rows=texture.load_catalog(args.catalog);reports=[];missing=[];tiles=[]
    for row in rows:
        name=row['prefab'];path=args.preview_output/(name+'.json')
        if not path.is_file():missing.append(name);continue
        report=json.loads(path.read_text(encoding='utf-8'))
        image=texture.read_sprite(args.sprites/(name+'.png'),row)
        if report.get('source_rgba_sha256')!=sha(image.tobytes()):
            raise ValueError('stale source provenance: '+name)
        actual=validate_bundle(args.anim_output/(name+'.zip'),name,row['kind'])
        idle=next(c for c in actual['clips'] if c['name'] in ('idle','closed'))
        if abs(idle['first_bounds'][3]-row['world_height'])>.01:
            raise ValueError('stale compiled size: '+name)
        report.update(actual);reports.append(report)
        world=args.preview_output/(name+'_world.png')
        if world.is_file():tiles.append((row.get('id','')+' '+row.get('name',name),Image.open(world)))
    write_json(args.preview_output/'build_report.json',{'built':len(reports),'missing':missing,'items':reports})
    contact_sheet(tiles,args.preview_output/'world_contact.png',columns=5,title='STELLA DECOR / SAME WORLD SCALE')
    print(f'Validated provenance for {len(reports)} packages; no animation or texture was rebuilt.')


def check_catalog(args) -> None:
    rows=selected(args)
    reports=[]
    import xml.etree.ElementTree as ET
    for row in rows:
        name=row["prefab"]
        report=validate_bundle(args.anim_output/(name+".zip"),name,row["kind"])
        icon=args.inventory_output/(name+".tex")
        icon_info = texture.inspect_ktex(icon.read_bytes())
        if (icon_info["mips"][0]["width"],icon_info["mips"][0]["height"]) != (64,64):
            raise ValueError(f"inventory must remain 64x64: {name}")
        if requires_state(row):
            with ZipFile(args.anim_output/(name+".zip")) as z:
                build = parse_build(z.read("build.bin")); anim = parse_anim(z.read("anim.bin"))
                decoded = [texture.decode_ktex(z.read(a)) for a in build["atlases"]]
            opening,closing = choose(anim["clips"],["opening"]),choose(anim["clips"],["closing"])
            signatures = lambda c: [json.dumps(f["elements"],sort_keys=True) for f in c["frames"]]
            if not 6 <= len(set(signatures(opening))) <= 16 or signatures(opening) != list(reversed(signatures(closing))):
                raise ValueError(f"{name}: missing effective/reversible opening states")
            vp = world_view(build,anim); size,center = vp
            scale = .30 * min(112/size[0],112/size[1])
            hashes = {sha(render_frame(build,f,decoded,(128,128),scale=scale,center=center,background=(0,0,0,0)).tobytes()) for f in opening["frames"]}
            if len(hashes) < 6:
                raise ValueError(f"{name}: fewer than six visually distinct decoded opening frames")
        xml=ET.parse(args.inventory_output/(name+".xml")).getroot()
        if xml.find("Texture").get("filename")!=name+".tex" or xml.find("Elements/Element").get("name")!=name+".tex":
            raise ValueError(f"inventory xml mismatch: {name}")
        idle=next(c for c in report["clips"] if c["name"] in ("closed","idle"))
        if abs(idle["first_bounds"][3]-row["world_height"])>.01:
            raise ValueError(f"world_height mismatch: {name}")
        reports.append(report)
    print(json.dumps({"checked":len(reports),"packages":[r["prefab"] for r in reports]},ensure_ascii=False,indent=2))


def preview_catalog(args) -> None:
    rows=selected(args)
    tiles=[]
    world_tiles=[]
    missing=[]
    args.preview_output=texture.safe_output(args.preview_output)
    args.preview_output.mkdir(parents=True,exist_ok=True)
    for row in rows:
        name=row["prefab"]
        path=args.sprites/(name+".png")
        if not path.is_file():
            missing.append(name); continue
        im=texture.read_sprite(path,row)
        crop=im.crop(im.getchannel("A").getbbox())
        ratio=.30*row["world_height"]/crop.height
        crop=crop.resize((max(1,round(crop.width*ratio)),max(1,round(crop.height*ratio))),Image.Resampling.LANCZOS)
        pw,ph = max(768,crop.width+40),max(384,crop.height+48)
        canvas=Image.new("RGBA",(pw,ph),(238,231,224,255))
        ImageDraw.Draw(canvas).line((0,ph-24,pw,ph-24),fill=(157,145,134,255))
        canvas.alpha_composite(crop,((pw-crop.width)//2,ph-24-crop.height))
        label=row.get("id","")+" "+row.get("name",name)
        tiles.append((label,canvas))
        # Redraw previews from existing real bundles. No compiler, image API,
        # inventory texture or animation ZIP is changed by this command.
        bundle=args.anim_output/(name+".zip")
        if not bundle.is_file():
            continue
        with ZipFile(bundle) as z:
            build=parse_build(z.read("build.bin"))
            anim=parse_anim(z.read("anim.bin"))
            decoded=[texture.decode_ktex(z.read(a)) for a in build["atlases"]]
        rest=choose(anim["clips"],["closed","idle"])
        viewport = world_view(build,anim)
        world=render_world(build,rest["frames"][0],decoded,viewport)
        world.save(args.preview_output/(name+"_world.png"))
        world_tiles.append((label,world))
        if row["kind"] in ("storage","gate"):
            motions=[]
            motion_viewport = motion_view(build,anim)
            for clip_name in sorted(REQUIRED[row["kind"]]):
                clip=choose(anim["clips"],[clip_name],8)
                for i in (range(len(clip["frames"])) if clip_name in ("opening","closing") else sorted({0,len(clip["frames"])-1})):
                    motions.append((f"{clip_name} {i}/{len(clip['frames'])}",render_motion(build,clip["frames"][i],decoded,motion_viewport)))
            contact_sheet(motions,args.preview_output/(name+"_motions.png"),columns=4,title=name)
    if not tiles:
        raise ValueError("no real sprites available for contact sheet")
    contact_sheet(tiles,args.preview_output/"source_contact.png",columns=5,title="SOURCE ART / SAME WORLD SCALE")
    if world_tiles:
        contact_sheet(world_tiles,args.preview_output/"world_contact.png",columns=5,title="STELLA DECOR / SAME WORLD SCALE")
    print(f"Previewed {len(tiles)} sources and {len(world_tiles)} real bundles, missing {len(missing)}. {args.preview_output/'world_contact.png'}")


def selftest(args) -> None:
    work=HERE/"work"/("tests_"+datetime.now().strftime("%Y%m%d_%H%M%S")+"_"+uuid.uuid4().hex[:6])
    work.mkdir(parents=True)
    refs=load_references()
    reports=[]
    for kind in REQUIRED:
        row={"prefab":"stella_decor_TEST_"+kind,"kind":kind,"width":512,"height":512,"world_height":180}
        # Names are lower-case; image watermark makes temporary geometry unmistakable.
        row["prefab"]=row["prefab"].lower()
        im=Image.new("RGBA",(512,512))
        d=ImageDraw.Draw(im)
        d.rectangle((116,90,396,470),fill=(205,88,130,255),outline=(55,45,63,255),width=6)
        d.rectangle((156,145,356,285),fill=(77,166,204,255))
        d.text((143,327),"TEMP GEOMETRY",font=font(22),fill=(255,255,255,255))
        d.text((167,360),"NOT ART",font=font(25),fill=(255,255,255,255))
        src=work/"sprites";src.mkdir(exist_ok=True)
        im.save(src/(row["prefab"]+".png"))
        opened = im.copy()
        ImageDraw.Draw(opened).rectangle((156,145,356,405),fill=(0,0,0,0))
        reports.append(pack_one(row,im,refs,work/"anim",work/"inventoryimages",work/"preview",args.converter,opened if kind in ("storage","gate") else None))
    # Optional registered open-state build exercises symbol frame 1, not a static alias.
    row={"prefab":"stella_decor_test_openstate","kind":"storage","width":512,"height":512,"world_height":210}
    opened=im.copy();ImageDraw.Draw(opened).rectangle((156,145,356,285),fill=(255,220,30,255))
    reports.append(pack_one(row,im,refs,work/"anim",work/"inventoryimages",work/"preview",args.converter,opened))
    # Independently segmented leaves: closed layers reconstruct the original,
    # fixed frame stays rigid, eight poses retain front-facing determinants.
    row={"prefab":"stella_decor_test_hinged","kind":"gate","width":512,"height":512,"world_height":210,
         "door_animation":{"mode":"hinged","frames":8,"hinges":[[156,405],[357,405]]}}
    frame=im.copy();ImageDraw.Draw(frame).rectangle((156,145,356,405),fill=(0,0,0,0))
    left=Image.new("RGBA",im.size);left.paste(im.crop((156,145,256,406)),(156,145))
    right=Image.new("RGBA",im.size);right.paste(im.crop((256,145,357,406)),(256,145))
    layers={"door_frame":frame,"door_left":left,"door_right":right}
    hinged_open=frame.copy()
    reports.append(pack_one(row,im,refs,work/"anim",work/"inventoryimages",work/"preview",args.converter,hinged_open,states=[im,hinged_open],layers=layers))
    # Native canvas dimensions above 2048 are accepted without a thumbnail pass.
    big=Image.new("RGBA",(4096,2304));ImageDraw.Draw(big).rectangle((0,40,4095,2263),fill=(185,83,105,255))
    bild,pages,g=compile_build("stella_decor_test_native4096",big)
    parsed=parse_build(bild)
    if g["width"] != 4096 or g["height"] != 2224 or max(v[0] for v in parsed["vertices"])-min(v[0] for v in parsed["vertices"]) != 4096:
        raise AssertionError("native large source was reduced")
    if pages[0].size != (8192,4096):
        raise AssertionError("4096 source plus texel padding must fit a valid larger page")
    del big,pages
    # Real multi-page TEX roundtrip (wide source, eight registered images).
    row={"prefab":"stella_decor_test_multipage","kind":"storage","width":4096,"height":512,"world_height":120}
    wide=Image.new("RGBA",(4096,512));ImageDraw.Draw(wide).rectangle((2,1,4093,510),fill=(195,85,100,255))
    wide_open=wide.copy();ImageDraw.Draw(wide_open).rectangle((100,80,3995,430),fill=(0,0,0,0))
    report=pack_one(row,wide,refs,work/"anim",work/"inventoryimages",work/"preview",args.converter,wide_open)
    if report["atlas_pages"] < 2:
        raise AssertionError("large state images failed to exercise multiple atlas pages")
    reports.append(report)
    # Verify engine-coordinate UV orientation with the blue top half and pink lower half.
    with ZipFile(work/"anim/stella_decor_test_decor.zip") as z:
        build=parse_build(z.read("build.bin"));anim=parse_anim(z.read("anim.bin"));atlas=texture.decode_ktex(z.read("atlas-0.tex"))
        rendered=render_frame(build,anim["clips"][0]["frames"][0],[atlas],(200,220),scale=1,center=(0,-90),background=(0,0,0,0))
        if rendered.getpixel((100,80))[2] <= rendered.getpixel((100,80))[0]:
            raise AssertionError("TEX UV orientation/color roundtrip failed")
    m1=triangle_mask([(0,0),(20,20),(0,20)],(20,20))
    m2=triangle_mask([(0,0),(20,0),(20,20)],(20,20))
    if any(a+b != 255 for a,b in zip(m1.tobytes(),m2.tobytes())):
        raise AssertionError("GPU-style triangle coverage has gaps/double-blended seams")
    # Each required directional mask is covered by a positive-winding sprite and
    # positive-determinant transform; this is an offline front-face geometry
    # check, not a claim that a live client's native mesh ray test was executed.
    with ZipFile(work/"anim/stella_decor_test_hinged.zip") as z:
        build=parse_build(z.read("build.bin")); animation=parse_anim(z.read("anim.bin"))
        for bit in (1,2,4,8,16,32,64,128):
            for required in REQUIRED["gate"]:
                if not any(c["name"]==required and c["facing"]&bit for c in animation["clips"]):
                    raise AssertionError("directional front-face clip missing")
    guarded_rigs=[]
    for name,template in GATE_RIGS.items():
        source=ROOT/"art/stella_decor/sprites"/(name+".png")
        if not source.is_file():
            continue
        original=texture.read_sprite(source)
        if sha(original.tobytes()) != template["sha256"]:
            continue
        row={"prefab":name,"kind":"gate","width":original.width,"height":original.height,"world_height":650,
             "door_animation":{"mode":"registered","frames":8}}
        cut,config=cropped_gate_layers(row,original)
        # Temporary cutout tests registration/preflight, never becomes a game ZIP.
        with tempfile.TemporaryDirectory(prefix="stella_rig_geometry_") as tmp:
            cut["door_frame"].save(Path(tmp)/(name+"__open.png"))
            endpoint,states,rig=state_art(row,original,Path(tmp))
            if not rig or len(states)!=2 or row["door_animation"]["mode"]!="hinged":
                raise AssertionError("known real gate did not prioritize independent leaf crops")
        reconstruction=rig["door_frame"].copy();reconstruction.alpha_composite(rig["door_left"]);reconstruction.alpha_composite(rig["door_right"])
        if reconstruction.convert("RGBa").tobytes()!=original.convert("RGBa").tobytes():
            raise AssertionError("real gate leaf segmentation changed closed pixels")
        altered=original.copy();altered.putpixel((0,0),(1,0,0,0))
        if cropped_gate_layers({"prefab":name,"door_animation":{}},altered)[0] is not None:
            raise AssertionError("stale leaf polygon bypassed its original-image SHA guard")
        guarded_rigs.append(name)
    write_json(work/"selftest.json",{"passed":True,"production_outputs_written":False,"cases":reports,
               "guarded_existing_gate_rigs":guarded_rigs,
               "native_canvas_test":[4096,2304],"native_crop_test":[4096,2224],
               "frontface_facing_bits":[1,2,4,8,16,32,64,128],"gpu_runtime_tested":False,
               "triangle_edge_coverage":"no gaps or translucent double-blend seams"})
    print(f"PASS: {len(reports)} genuine BILD/ANIM/KTEX bundles, isolated temporary geometry only.\n{work}")


def main() -> None:
    if not sys.flags.isolated:
        raise SystemExit("Use python -I animation_pipeline.py ...; extracted inputs must never influence imports.")
    parser=argparse.ArgumentParser(description=__doc__)
    sub=parser.add_subparsers(dest="command",required=True)
    r=sub.add_parser("references")
    r.add_argument("--game-root",type=Path,default=GAME);r.add_argument("--output",type=Path)
    for command in ["build","check","preview","report"]:
        p=sub.add_parser(command)
        p.add_argument("--catalog",type=Path,default=ROOT/"art/stella_decor/catalog.json")
        p.add_argument("--sprites",type=Path,default=ROOT/"art/stella_decor/sprites")
        p.add_argument("--anim-output",type=Path,default=ROOT/"anim")
        p.add_argument("--inventory-output",type=Path,default=ROOT/"images/inventoryimages")
        p.add_argument("--preview-output",type=Path,default=ROOT/"art/stella_decor/previews")
        p.add_argument("--only",help="comma-separated prefab names or catalog IDs")
        if command=="build":
            p.add_argument("--converter",type=Path,default=texture.DEFAULT_CONVERTER)
            p.add_argument("--allow-missing",action="store_true",help="explicit partial build; never creates placeholders")
    t=sub.add_parser("selftest");t.add_argument("--converter",type=Path,default=texture.DEFAULT_CONVERTER)
    args=parser.parse_args()
    functions={"references":references,"build":build_catalog,"check":check_catalog,"preview":preview_catalog,"report":refresh_report,"selftest":selftest}
    try:
        functions[args.command](args)
    except (ValueError,FileNotFoundError,RuntimeError,AssertionError) as exc:
        raise SystemExit(f"ERROR: {exc}") from exc

if __name__=="__main__":
    main()
