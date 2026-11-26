"""Bounded image generation using only the providers explicitly listed in 生图key.md.

Run with Python -I. Credentials stay in memory and are used only for the selected
provider's HTTPS API. API image responses are saved in a new per-request folder,
never executed. This script does not alter the mod's runtime or global settings.
"""
from __future__ import annotations

import argparse
import base64
from concurrent.futures import ThreadPoolExecutor, as_completed
from datetime import datetime, timezone
import hashlib
from io import BytesIO
import json
from pathlib import Path
import re
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid

from PIL import Image

MAX_IMAGE_BYTES = 30 * 1024 * 1024
CONFIG_PATTERN = re.compile(r'name:\s*(https?://[^\s,}]+)\s+key:\s*([^\s,}]+)\s+model:\s*([^\r\n,}]+)')


def load_provider(root: Path, index: int):
    entries = CONFIG_PATTERN.findall((root / '生图key.md').read_text(encoding='utf-8-sig'))
    if len(entries) != 2 or not 1 <= index <= len(entries):
        raise ValueError('Select one of the two configured providers')
    base, key, model = entries[index - 1]
    base = base.rstrip('/')
    if urllib.parse.urlparse(base).scheme != 'https':
        raise ValueError('Provider API must use HTTPS')
    return base, key, model.strip()


def clean_error(value, key):
    return str(value).replace(key, '[REDACTED]')[:1500]


def decode_image(value: str):
    if value.startswith('data:image/'):
        return base64.b64decode(value.split(',', 1)[1], validate=False)
    if value.startswith('https://'):
        parsed = urllib.parse.urlparse(value)
        if parsed.hostname in {'localhost', '127.0.0.1', '::1'}:
            raise ValueError('Refusing local image URL')
        request = urllib.request.Request(value, headers={'User-Agent': 'StellaDecorAssetPipeline/1.0'})
        # Do not forward the API bearer credential to image URLs.
        with urllib.request.urlopen(request, timeout=120) as response:
            data = response.read(MAX_IMAGE_BYTES + 1)
        if len(data) > MAX_IMAGE_BYTES:
            raise ValueError('Image response exceeds size limit')
        return data
    return base64.b64decode(value, validate=False)


def extract_images(body):
    result = []
    for item in body.get('data', []):
        if isinstance(item, dict):
            value = item.get('b64_json') or item.get('url')
            if value:
                result.append(decode_image(value))
    for choice in body.get('choices', []):
        message = choice.get('message', {})
        content = message.get('content', '')
        if isinstance(content, list):
            for part in content:
                value = part.get('image_url', {})
                if isinstance(value, dict):
                    value = value.get('url')
                if value:
                    result.append(decode_image(value))
        elif isinstance(content, str):
            matches = re.findall(r'data:image/[^;]+;base64,[A-Za-z0-9+/=\s]+', content)
            if not matches:
                matches = re.findall(r'!\[[^\]]*\]\((https://[^\s)]+)\)', content)
            for value in matches:
                result.append(decode_image(value))
        for item in message.get('images', []):
            value = item.get('image_url', {})
            if isinstance(value, dict):
                value = value.get('url')
            if value:
                result.append(decode_image(value))
    if not result:
        if body.get('error'):
            raise ValueError('Provider error: ' + json.dumps(body['error'], ensure_ascii=False))
        summary = str(body.get('choices', [{}])[0].get('message', {}).get('content', ''))[:500]
        raise ValueError('Provider returned no image. Text: ' + summary)
    return result


class Generator:
    def __init__(self, root, provider, transport, concurrency, max_attempts):
        self.root = root
        self.base, self.key, self.model = load_provider(root, provider)
        self.provider, self.transport = provider, transport
        self.concurrency = concurrency
        self.max_attempts = max_attempts
        self.lock = threading.Lock()
        self.attempts = 0
        self.failed = 0
        self.successes = []
        self.errors = []
        runs_root = root / 'art/stella_decor/runs'
        runs_root.mkdir(parents=True, exist_ok=True)
        for report_path in runs_root.glob('*/report.json'):
            previous = json.loads(report_path.read_text(encoding='utf-8'))
            if (previous.get('provider') == provider and previous.get('model') == self.model
                    and previous.get('transport') == transport and len(previous.get('errors', [])) >= 5):
                raise RuntimeError('This provider has a retained five-error circuit break. Do not reset it with a new run directory; use the other explicitly authorized provider or obtain author approval.')
        self.run = runs_root / (datetime.now().strftime('%Y%m%d-%H%M%S') + '-' + uuid.uuid4().hex[:6])
        self.run.mkdir()

    def request(self, item):
        with self.lock:
            if self.attempts >= self.max_attempts:
                raise RuntimeError('Bounded request budget exhausted')
            if self.failed >= 5:
                raise RuntimeError('Stopped after five failed image requests; inspect provider errors')
            # Count every retained request folder across runs. Starting a new output
            # directory must not reset this furniture project's total call budget.
            prior_attempts = sum(1 for run in (self.root / 'art/stella_decor/runs').iterdir()
                                 if run.is_dir() for folder in run.iterdir()
                                 if folder.is_dir() and re.match(r'^\d{3}-', folder.name))
            if prior_attempts >= 80:
                raise RuntimeError('Project image budget of 80 calls reached; ask the author before any extension')
            self.attempts += 1
            attempt = self.attempts
            folder = self.run / (f'{attempt:03d}-' + item['prefab'])
            folder.mkdir()
        prompt = item['prompt']
        prompt += ('\nProduction sprite requirement: exactly ONE complete isolated object, generous blank margin on all sides. '
                   'No ground plane, no cast shadow outside the object, no scenery, no characters, no lettering. '
                   'Clean pure solid bright cyan #00FFFF chroma-key background, not a checkerboard; '
                   'do not use cyan or teal anywhere on the furniture itself. The furniture has a dark brown crisp outline. '
                   'Use flat hand-painted game sprite shading, not a 3D render. Full silhouette entirely inside canvas.')
        if self.transport == 'images':
            endpoint = '/v1/images/generations'
            payload = {'model': self.model, 'prompt': prompt, 'n': 1, 'size': '1024x1024', 'response_format': 'b64_json'}
        else:
            endpoint = '/v1/chat/completions'
            payload = {'model': self.model, 'messages': [{'role': 'user', 'content': prompt}], 'stream': False}
        request = urllib.request.Request(self.base + endpoint, data=json.dumps(payload).encode('utf-8'), method='POST',
            headers={'Authorization': 'Bearer ' + self.key, 'Content-Type': 'application/json', 'Accept': 'application/json', 'User-Agent': 'StellaDecorAssetPipeline/1.0'})
        started = time.monotonic()
        metadata = {'prefab': item['prefab'], 'name': item.get('name'), 'prompt': prompt, 'provider': self.provider,
                    'model': self.model, 'endpoint': endpoint, 'created': datetime.now(timezone.utc).isoformat()}
        try:
            with urllib.request.urlopen(request, timeout=300) as response:
                body = response.read(80 * 1024 * 1024 + 1)
            if len(body) > 80 * 1024 * 1024:
                raise ValueError('API response too large')
            images = extract_images(json.loads(body))
            if len(images) != 1:
                raise ValueError(f'Expected one generated image, received {len(images)}')
            raw = images[0]
            if len(raw) > MAX_IMAGE_BYTES:
                raise ValueError('Generated image exceeds size limit')
            with Image.open(BytesIO(raw)) as image:
                image.load()
                if image.width < 256 or image.height < 256:
                    raise ValueError('Image dimensions too small')
                image.convert('RGBA').save(folder / 'generated.png')
                metadata['dimensions'] = [image.width, image.height]
            metadata.update({'status': 'success', 'seconds': round(time.monotonic() - started, 2), 'image_sha256': hashlib.sha256(raw).hexdigest()})
            with self.lock:
                self.successes.append({'prefab': item['prefab'], 'folder': str(folder.relative_to(self.root)), 'metadata': metadata})
            print(f"SUCCESS {item['prefab']} {metadata['dimensions']} {metadata['seconds']}s", flush=True)
        except Exception as exc:
            if isinstance(exc, urllib.error.HTTPError):
                message = f'HTTP {exc.code}: ' + exc.read(2000).decode('utf-8', errors='replace')
            else:
                message = type(exc).__name__ + ': ' + str(exc)
            metadata.update({'status': 'failed', 'error': clean_error(message, self.key), 'seconds': round(time.monotonic() - started, 2)})
            with self.lock:
                self.failed += 1
                self.errors.append({'prefab': item['prefab'], 'error': metadata['error']})
            print('FAILED', item['prefab'], metadata['error'], flush=True)
        finally:
            (folder / 'metadata.json').write_text(json.dumps(metadata, ensure_ascii=False, indent=2), encoding='utf-8')
            self.save_report()

    def save_report(self):
        with self.lock:
            report = {'provider': self.provider, 'model': self.model, 'transport': self.transport,
                      'attempts': self.attempts, 'successes': self.successes, 'errors': self.errors}
            temporary = self.run / 'report.tmp'
            temporary.write_text(json.dumps(report, ensure_ascii=False, indent=2), encoding='utf-8')
            temporary.replace(self.run / 'report.json')

    def generate(self, items):
        print('RUN', self.run, 'MODEL', self.model, 'ITEMS', len(items), 'MAX_ATTEMPTS', self.max_attempts, flush=True)
        with ThreadPoolExecutor(max_workers=self.concurrency) as pool:
            futures = [pool.submit(self.request, item) for item in items]
            for future in as_completed(futures):
                try:
                    future.result()
                except RuntimeError as exc:
                    print('STOP', exc, flush=True)
        self.save_report()
        print('FINISHED', len(self.successes), 'successful images;', len(self.errors), 'errors;', self.attempts, 'requests.', flush=True)
        return len(self.successes) == len(items)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--root', type=Path, required=True)
    parser.add_argument('--provider', type=int, choices=[1, 2], default=1)
    parser.add_argument('--transport', choices=['images', 'chat'], default='images')
    parser.add_argument('--probe', action='store_true')
    parser.add_argument('--concurrency', type=int, choices=[1, 2, 3, 4], default=2)
    parser.add_argument('--max-attempts', type=int, default=60)
    parser.add_argument('--only', nargs='*')
    parser.add_argument('--skip-existing', action='store_true')
    args = parser.parse_args()
    root = args.root.resolve()
    if not (root / 'modmain.lua').is_file():
        parser.error('root must point to the stella mod')
    if not 1 <= args.max_attempts <= 80:
        parser.error('max-attempts must remain bounded at 1..80')
    if args.probe:
        items = [{'prefab': 'probe_sweet_lantern', 'name': '甜美灯笼试图', 'prompt':
            'Create a single sweet pastel Chinese hanging lantern as a 2D hand-painted survival game sprite in the style of Don\'t Starve Together. '
            'A round pink silk lantern with cream scalloped frame, tiny gold star filigree, pale rose tassels and a little peony knot, '
            'suspended from a short pale wooden freestanding curved stand. Dark brown fine irregular outlines, simple flat shading, '
            'coherent three-quarter view slightly from above. The full lantern and the stand are entirely visible, balanced silhouette, game-ready illustration.'}]
    else:
        items = json.loads((root / 'art/stella_decor/catalog.json').read_text(encoding='utf-8'))
        if isinstance(items, dict):
            items = items['items']
        if args.only:
            wanted = set(args.only)
            items = [item for item in items if item['id'] in wanted or item['prefab'] in wanted]
            if not items:
                parser.error('No catalog IDs matched')
        if args.skip_existing:
            items = [item for item in items if not (root / 'art/stella_decor/sprites' / (item['prefab'] + '.png')).exists()]
        if not items:
            print('No missing images to generate.')
            return
    generator = Generator(root, args.provider, args.transport, args.concurrency, args.max_attempts)
    if not generator.generate(items):
        raise SystemExit(1)


if __name__ == '__main__':
    main()
