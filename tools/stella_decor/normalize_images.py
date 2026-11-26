"""Convert genuine API images into clean alpha sprites; never draws replacement artwork.

Cyan backgrounds are removed using a simple chroma matte with edge decontamination.
A non-cyan, nontransparent response is rejected for visual inspection rather than
silently replacing its background with invented artwork.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter


def catalog_items(root):
    data = json.loads((root / 'art/stella_decor/catalog.json').read_text(encoding='utf-8'))
    return data['items'] if isinstance(data, dict) else data


def matte(source, selection=None):
    with Image.open(source) as image:
        image = image.convert('RGBA')
        if selection:
            x0, y0, x1, y1 = selection['crop']
            if not (0 <= x0 < x1 <= image.width and 0 <= y0 < y1 <= image.height):
                raise ValueError('Source selection lies outside the genuine image')
            image = image.crop((x0, y0, x1, y1))
        rgba = np.asarray(image, dtype=np.float32).copy()
    rgb = rgba[:, :, :3]
    alpha = rgba[:, :, 3] / 255
    r, g, b = rgb[:, :, 0], rgb[:, :, 1], rgb[:, :, 2]
    excess = np.minimum(g, b) - r
    cyan = (excess > 45) & (g > 110) & (b > 110) & (np.abs(g - b) < 110)
    coverage = float(np.mean(cyan))
    opaque_coverage = float(np.mean(alpha > .99))
    if coverage < .05 and opaque_coverage > .98:
        raise ValueError('Opaque response without the requested chroma background; inspect original image')
    a = np.ones_like(alpha)
    a[cyan] = np.clip(1 - excess[cyan] / 255, 0, 1)
    # Pure background must be completely transparent, even if compression changes it a little.
    pure = (excess > 150) & (g > 170) & (b > 170)
    a[pure] = 0
    edge = cyan & (a > .03)
    safe = np.maximum(a[edge], .03)
    rgb[edge, 0] = rgb[edge, 0] / safe
    rgb[edge, 1] = (rgb[edge, 1] - 255 * (1 - safe)) / safe
    rgb[edge, 2] = (rgb[edge, 2] - 255 * (1 - safe)) / safe
    alpha *= a
    alpha[alpha < .045] = 0
    # Suppress the last chroma-key tint in the two-pixel silhouette edge,
    # without changing the silhouette or the genuine painted interior.
    visible = (alpha > 0).astype(np.uint8) * 255
    interior = np.asarray(Image.fromarray(visible).filter(ImageFilter.MinFilter(5))) > 0
    boundary = (alpha > 0) & ~interior
    spill = boundary & ((np.minimum(rgb[:, :, 1], rgb[:, :, 2]) - rgb[:, :, 0]) > 14)
    rgb[spill, 1] = np.minimum(rgb[spill, 1], rgb[spill, 0])
    rgb[spill, 2] = np.minimum(rgb[spill, 2], rgb[spill, 0])
    rgba[:, :, :3] = np.clip(rgb, 0, 255)
    rgba[:, :, 3] = np.round(alpha * 255)
    rgba[rgba[:, :, 3] == 0, :3] = 0
    result = Image.fromarray(rgba.astype(np.uint8), 'RGBA')
    bounds = result.getbbox()
    if not bounds:
        raise ValueError('Generated image contains no foreground')
    x0, y0, x1, y1 = bounds
    if x0 < 2 or y0 < 2 or x1 > result.width - 2 or y1 > result.height - 2:
        raise ValueError('Foreground touches source canvas edge; possible clipped object')
    return result.crop(bounds), {'chroma_coverage': round(coverage, 4), 'source_bounds': list(bounds)}


def soften_highlights(image):
    """Bake a gentle highlight shoulder from the original art, without filtering pixels.

    Hue and alpha are preserved. Dark outlines retain 97% of their value, while
    the brightest cream highlights are capped near 84% to leave lighting headroom.
    Always run on the retained API original; repeated builds do not compound it.
    """
    pixels = np.asarray(image.convert('RGBA'), dtype=np.float32).copy()
    rgb = pixels[:, :, :3] / 255
    luminance = rgb[:, :, 0] * .2126 + rgb[:, :, 1] * .7152 + rgb[:, :, 2] * .0722
    t = np.clip((luminance - .25) / .60, 0, 1)
    gain = .97 - .13 * (t * t * (3 - 2 * t))
    pixels[:, :, :3] = np.round(np.clip(rgb * gain[:, :, None] * 255, 0, 255))
    pixels[pixels[:, :, 3] == 0, :3] = 0
    return Image.fromarray(pixels.astype(np.uint8), 'RGBA')


def normalize(root, item, source, overwrite=False):
    target = root / 'art/stella_decor/sprites' / (item['prefab'] + '.png')
    if target.exists() and not overwrite:
        return {'prefab': item['prefab'], 'status': 'existing', 'path': str(target.relative_to(root))}
    selection = None
    selections_path = root / 'art/stella_decor/source_selections.json'
    if selections_path.exists():
        entry = json.loads(selections_path.read_text(encoding='utf-8')).get(item['prefab'])
        if entry and entry.get('source') == source.relative_to(root).as_posix():
            selection = entry
    foreground, metrics = matte(source, selection)
    if selection:
        metrics['source_selection'] = selection
    # World artwork keeps every original foreground pixel. Do not shrink to a
    # 512px staging image and later enlarge it in the game.
    foreground = soften_highlights(foreground)
    padding = 16
    width, height = foreground.width + padding * 2, foreground.height + padding * 2
    if width > 4096 or height > 4096:
        raise ValueError('Native artwork exceeds the 4096px safety limit')
    sprite = Image.new('RGBA', (width, height))
    sprite.alpha_composite(foreground, (padding, padding))
    item['width'], item['height'] = width, height
    item['resolution_policy'] = 'native_original_pixels'
    item['color_profile'] = 'sweet_dst_soft_highlights_v1'
    target.parent.mkdir(parents=True, exist_ok=True)
    sprite.save(target)
    return {'prefab': item['prefab'], 'status': 'normalized', 'path': str(target.relative_to(root)),
            'original': str(source.relative_to(root)), 'dimensions': [width, height],
            'content_dimensions': [foreground.width, foreground.height],
            'resolution_policy': item['resolution_policy'], 'color_profile': item['color_profile'], **metrics}


def contact_sheets(root, items):
    font_path = Path('C:/Windows/Fonts/msyh.ttc')
    font = ImageFont.truetype(str(font_path), 18) if font_path.exists() else ImageFont.load_default()
    tiny = ImageFont.truetype(str(font_path), 13) if font_path.exists() else ImageFont.load_default()
    by_category = {}
    for item in items:
        if (root / 'art/stella_decor/sprites' / (item['prefab'] + '.png')).exists():
            by_category.setdefault(item['category'], []).append(item)
    preview = root / 'art/stella_decor/previews'
    preview.mkdir(parents=True, exist_ok=True)
    result = []
    for category_index, (category, group) in enumerate(by_category.items(), 1):
        columns, cell_w, cell_h = 5, 256, 288
        sheet = Image.new('RGB', (columns * cell_w, 56 + ((len(group) + columns - 1) // columns) * cell_h), '#f3e5e5')
        draw = ImageDraw.Draw(sheet)
        draw.text((18, 15), category, font=font, fill='#573c44')
        for index, item in enumerate(group):
            x, y = (index % columns) * cell_w, 56 + (index // columns) * cell_h
            draw.rounded_rectangle((x + 8, y + 5, x + cell_w - 8, y + cell_h - 8), radius=12, fill='#fff8f2')
            with Image.open(root / 'art/stella_decor/sprites' / (item['prefab'] + '.png')) as image:
                image = image.convert('RGBA')
                image.thumbnail((cell_w - 32, cell_h - 68), Image.Resampling.LANCZOS)
                sheet.paste(image, (x + (cell_w - image.width) // 2, y + 16 + (cell_h - 68 - image.height) // 2), image)
            draw.text((x + 15, y + cell_h - 46), item['id'] + ' ' + item['name'], font=font, fill='#573c44')
            draw.text((x + 15, y + cell_h - 23), item['kind'], font=tiny, fill='#8b7076')
        target = preview / f'contact-{category_index:02d}.png'
        sheet.save(target)
        result.append(str(target.relative_to(root)))
    return result


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--root', type=Path, required=True)
    parser.add_argument('--runs', nargs='*')
    parser.add_argument('--overwrite', action='store_true')
    parser.add_argument('--previews-only', action='store_true')
    args = parser.parse_args()
    root = args.root.resolve()
    if not (root / 'modmain.lua').is_file():
        parser.error('Invalid mod root')
    items = catalog_items(root)
    by_name = {item['prefab']: item for item in items}
    results = []
    if not args.previews_only:
        runfolders = [root / path for path in args.runs] if args.runs else sorted((root / 'art/stella_decor/runs').glob('*'))
        for run in runfolders:
            for metadata_path in sorted(run.glob('*/metadata.json')):
                data = json.loads(metadata_path.read_text(encoding='utf-8'))
                item = by_name.get(data['prefab'])
                if not item or data.get('status') != 'success':
                    continue
                try:
                    result = normalize(root, item, metadata_path.parent / 'generated.png', args.overwrite)
                except Exception as exc:
                    result = {'prefab': item['prefab'], 'status': 'rejected', 'error': str(exc)}
                results.append(result)
                print(json.dumps(result, ensure_ascii=False), flush=True)
    if any(result['status'] == 'normalized' for result in results):
        catalog_path = root / 'art/stella_decor/catalog.json'
        original_catalog = json.loads(catalog_path.read_text(encoding='utf-8'))
        if isinstance(original_catalog, dict):
            original_catalog['items'] = items
        else:
            original_catalog = items
        temporary = catalog_path.with_suffix('.json.tmp')
        temporary.write_text(json.dumps(original_catalog, ensure_ascii=False, indent=2), encoding='utf-8')
        temporary.replace(catalog_path)
    previews = contact_sheets(root, items)
    report = {'sprites': results, 'previews': previews,
              'complete_sprites': sum((root / 'art/stella_decor/sprites' / (item['prefab'] + '.png')).is_file() for item in items),
              'catalog_count': len(items), 'world_bitmap_resample_count': 0,
              'resolution_policy': 'native_original_pixels', 'color_profile': 'sweet_dst_soft_highlights_v1'}
    (root / 'art/stella_decor/normalization_report.json').write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding='utf-8')
    print('NORMALIZED', report['complete_sprites'], '/', len(items), 'PREVIEWS', len(previews), flush=True)
    if any(item['status'] == 'rejected' for item in results):
        raise SystemExit(1)


if __name__ == '__main__':
    main()
