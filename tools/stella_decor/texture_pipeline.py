#!/usr/bin/env python3
"""Real Klei TEX conversion, decoding, and inventory atlases. Run with python -I.

Uses the installed official Klei TextureConverter, never a renamed PNG. Only Pillow
is required. No game files are written. This module is loaded by explicit filename
by animation_pipeline so isolated mode never needs an untrusted sys.path entry.
"""
from __future__ import annotations
import argparse
import io
import json
from pathlib import Path
import re
import struct
import subprocess
import sys
import tempfile
from PIL import Image

MOD_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_CONVERTER = MOD_ROOT.parents[1].parent / "Don't Starve Mod Tools/mod_tools/tools/bin/TextureConverter.exe"
NAME_RE = re.compile(r"stella_(?:decor|town)_[a-z0-9_]+\Z")


def safe_output(path: Path, game_root: Path | None = None) -> Path:
    """Reject output anywhere in the actual game installation except mods/."""
    path = path.resolve()
    game = (game_root or MOD_ROOT.parents[1]).resolve()
    if path.is_relative_to(game) and not path.is_relative_to(game / "mods"):
        raise ValueError(f"refusing to modify game installation files: {path}")
    return path


def load_catalog(path: Path, expected_count: int | None = None) -> list[dict]:
    data = json.loads(path.read_text(encoding="utf-8-sig"))
    items = data if isinstance(data, list) else data.get("items", data.get("furniture"))
    if not isinstance(items, list) or not items or (expected_count is not None and len(items) != expected_count):
        raise ValueError(f"catalog must contain {expected_count or 'one or more'} items; got {len(items) if isinstance(items, list) else 'non-list'}")
    seen = set()
    for row in items:
        name = row.get("prefab", "")
        if not NAME_RE.fullmatch(name) or name in seen:
            raise ValueError(f"invalid/duplicate prefab: {name!r}")
        seen.add(name)
        if row.get("kind") not in {"decor", "storage", "light", "fence", "gate"}:
            raise ValueError(f"{name}: invalid kind")
        if any(not isinstance(row.get(field), int) or not 32 <= row[field] <= 4096 for field in ('width', 'height')):
            raise ValueError(f"{name}: invalid native source pixel dimensions")
        if not isinstance(row.get("world_height"), (int, float)) or not 40 <= row["world_height"] <= 4096:
            raise ValueError(f"{name}: world_height must be 40..4096")
    return items


def read_sprite(path: Path, row: dict | None = None) -> Image.Image:
    with Image.open(path) as source:
        if source.format != "PNG":
            raise ValueError(f"not a PNG: {path}")
        if source.width > 4096 or source.height > 4096:
            raise ValueError(f"oversized source image: {path}")
        im = source.convert("RGBA")
    if row and im.size != (row["width"], row["height"]):
        raise ValueError(f"{path.name}: expected {(row['width'], row['height'])}, got {im.size}")
    alpha = im.getchannel("A")
    if alpha.getextrema()[0] == 255:
        raise ValueError(f"opaque background; normalize to transparent RGBA first: {path}")
    box = alpha.point(lambda a: 255 if a >= 8 else 0).getbbox()
    if not box or (box[2] - box[0]) < 8 or (box[3] - box[1]) < 8:
        raise ValueError(f"empty/tiny sprite: {path}")
    return im


def inspect_ktex(data: bytes) -> dict:
    if data[:4] != b"KTEX" or len(data) < 18:
        raise ValueError("not a real KTEX texture")
    flags, = struct.unpack_from("<I", data, 4)
    count = (flags >> 13) & 31
    comp = (flags >> 4) & 31
    if not 1 <= count <= 16 or len(data) < 8 + 10 * count:
        raise ValueError("invalid KTEX mip header")
    mips = [dict(zip(("width", "height", "pitch", "size"), struct.unpack_from("<HHHI", data, 8 + i * 10))) for i in range(count)]
    if any(not m["width"] or not m["height"] or m["width"] > 16384 or m["height"] > 16384 for m in mips):
        raise ValueError("invalid KTEX dimensions")
    if 8 + 10 * count + sum(m["size"] for m in mips) != len(data):
        raise ValueError("KTEX payload size mismatch")
    for i,m in enumerate(mips):
        if i and (m["width"],m["height"]) != (max(1,mips[i-1]["width"]//2),max(1,mips[i-1]["height"]//2)):
            raise ValueError("KTEX mip dimensions are not a real halving chain")
        if comp in (0,1,2):
            block_bytes = 8 if comp == 0 else 16
            pitch = ((m["width"]+3)//4)*block_bytes
            if m["pitch"] != pitch or m["size"] != pitch*((m["height"]+3)//4):
                raise ValueError("KTEX block-compression pitch/payload mismatch")
    return {"compression": comp, "mips": mips, "header_size": 8 + 10 * count}


def decode_ktex(data: bytes, unpremultiply: bool = True, *, mip_level: int = 0) -> Image.Image:
    info = inspect_ktex(data)
    if not 0 <= mip_level < len(info['mips']):
        raise ValueError('KTEX mip level is outside the texture')
    mip = info["mips"][mip_level]
    w, h = mip["width"], mip["height"]
    start = info["header_size"] + sum(m['size'] for m in info['mips'][:mip_level])
    payload = data[start:start + mip["size"]]
    comp = info["compression"]
    if comp in (0, 1, 2):
        fourcc = (b"DXT1", b"DXT3", b"DXT5")[comp]
        hdr = struct.pack("<7I", 124, 0x81007, h, w, len(payload), 0, 1)
        hdr += bytes(44) + struct.pack("<II4s5I", 32, 4, fourcc, 0, 0, 0, 0, 0)
        hdr += struct.pack("<5I", 0x1000, 0, 0, 0, 0)
        with Image.open(io.BytesIO(b"DDS " + hdr + payload)) as source:
            im = source.convert("RGBA")
    elif comp == 4 and len(payload) == w * h * 4:
        im = Image.frombytes("RGBA", (w, h), payload)
    else:
        raise ValueError(f"unsupported KTEX compression {comp}")
    im = im.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    if unpremultiply:
        im = Image.frombytes("RGBa", im.size, im.tobytes()).convert("RGBA")
    if mip_level == 0:
        # Preview rendering can sample the actual encoded mip chain like the GPU,
        # rather than sparsely sampling the full-size atlas and showing aliases.
        im.info['ktex_mip_images'] = [None] + [decode_ktex(data, unpremultiply, mip_level=i) for i in range(1, len(info['mips']))]
    return im


def convert_texture(image: Image.Image, output: Path, converter: Path = DEFAULT_CONVERTER, mipmaps: bool = True) -> dict:
    output = safe_output(output)
    converter = converter.resolve()
    if not converter.is_file():
        raise FileNotFoundError(f"official TextureConverter not found: {converter}; supply --converter")
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="stella_tex_") as tmp:
        png = Path(tmp) / "input.png"
        tex = Path(tmp) / "output.tex"
        image.save(png)
        cmd = [str(converter), "--swizzle", "--format", "bc3", "--platform", "opengl", "--premultiply", "-i", str(png), "-o", str(tex)]
        if mipmaps:
            cmd.append("--mipmap")
        result = subprocess.run(cmd, cwd=converter.parent, capture_output=True, text=True, errors="replace", timeout=120)
        if result.returncode or not tex.is_file():
            raise RuntimeError(f"TextureConverter failed ({result.returncode}): {result.stdout}\n{result.stderr}")
        data = tex.read_bytes()
        info = inspect_ktex(data)
        if info["compression"] != 2:
            raise ValueError("converter did not produce BC3/DXT5")
        if (info["mips"][0]["width"],info["mips"][0]["height"]) != image.size:
            raise ValueError("TextureConverter resized the native atlas; refusing the output")
        if mipmaps and len(info["mips"]) != max(image.size).bit_length():
            raise ValueError("TextureConverter did not produce the complete real mip chain")
        staged = output.with_name(output.name + ".tmp")
        staged.write_bytes(data)
        staged.replace(output)
    return info


def inventory_image(image: Image.Image, size: int = 64) -> Image.Image:
    box = image.getchannel("A").getbbox()
    if box is None:
        raise ValueError("empty inventory image")
    content = image.crop(box)
    # One thumbnail pass from the native-resolution master, never enlarge a
    # previously reduced icon. Four-pixel padding is retained at 64x64.
    content.thumbnail((size - 8, size - 8), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (size, size))
    canvas.alpha_composite(content, ((size - content.width) // 2, (size - content.height) // 2))
    return canvas


def write_inventory(image: Image.Image, prefab: str, directory: Path, converter: Path = DEFAULT_CONVERTER, preview: Path | None = None) -> dict:
    if not NAME_RE.fullmatch(prefab):
        raise ValueError("unsafe prefab name")
    icon = inventory_image(image)
    info = convert_texture(icon, directory / f"{prefab}.tex", converter)
    inset = 0.5 / icon.width
    xml = (f'<Atlas>\n  <Texture filename="{prefab}.tex" />\n  <Elements>\n'
           f'    <Element name="{prefab}.tex" u1="{inset:.8f}" u2="{1-inset:.8f}" v1="{inset:.8f}" v2="{1-inset:.8f}" />\n'
           '  </Elements>\n</Atlas>\n')
    (directory / f"{prefab}.xml").write_text(xml, encoding="utf-8")
    if preview:
        preview = safe_output(preview)
        preview.parent.mkdir(parents=True, exist_ok=True)
        icon.save(preview)
    return info


def main() -> None:
    if not sys.flags.isolated:
        raise SystemExit("Run with python -I to avoid importing code from asset directories.")
    parser = argparse.ArgumentParser(description=__doc__)
    sub = parser.add_subparsers(dest="command", required=True)
    c = sub.add_parser("convert")
    c.add_argument("input", type=Path); c.add_argument("output", type=Path)
    c.add_argument("--converter", type=Path, default=DEFAULT_CONVERTER)
    c.add_argument("--no-mips", action="store_true")
    d = sub.add_parser("decode")
    d.add_argument("input", type=Path); d.add_argument("output", type=Path)
    i = sub.add_parser("inventory")
    i.add_argument("--catalog", type=Path, default=MOD_ROOT / "art/stella_decor/catalog.json")
    i.add_argument("--sprites", type=Path, default=MOD_ROOT / "art/stella_decor/sprites")
    i.add_argument("--output", type=Path, default=MOD_ROOT / "images/inventoryimages")
    i.add_argument("--converter", type=Path, default=DEFAULT_CONVERTER)
    args = parser.parse_args()
    if args.command == "convert":
        with Image.open(args.input) as im:
            print(json.dumps(convert_texture(im.convert("RGBA"), args.output, args.converter, not args.no_mips), indent=2))
    elif args.command == "decode":
        args.output = safe_output(args.output)
        args.output.parent.mkdir(parents=True, exist_ok=True)
        decode_ktex(args.input.read_bytes()).save(args.output)
    else:
        items = load_catalog(args.catalog)
        missing = [str(args.sprites / (r["prefab"] + ".png")) for r in items if not (args.sprites / (r["prefab"] + ".png")).is_file()]
        if missing:
            raise SystemExit(f"Missing {len(missing)} real sprites; no placeholders generated.\n" + "\n".join(missing))
        for row in items:
            write_inventory(read_sprite(args.sprites / (row["prefab"] + ".png"), row), row["prefab"], args.output, args.converter)
            print(row["prefab"])

if __name__ == "__main__":
    main()
