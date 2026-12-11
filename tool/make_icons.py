#!/usr/bin/env python3
"""Resizes Snake Arena build/brand renders into the iOS asset catalogs.

The App Store icon must be opaque, so icons are flattened to RGB.
Usage: python3 tool/make_icons.py  (after tool/render_assets_test.dart)
"""
import json
import os

from PIL import Image

ROOT = os.path.join(os.path.dirname(__file__), '..')
BRAND = os.path.join(ROOT, 'build', 'brand')
ICONS = os.path.join(ROOT, 'ios', 'Runner', 'Assets.xcassets', 'AppIcon.appiconset')
LAUNCH = os.path.join(ROOT, 'ios', 'Runner', 'Assets.xcassets', 'LaunchImage.imageset')

master = Image.open(os.path.join(BRAND, 'icon_1024.png')).convert('RGB')
contents = json.load(open(os.path.join(ICONS, 'Contents.json')))
for img in contents['images']:
    name = img.get('filename')
    if not name:
        continue
    pts = float(img['size'].split('x')[0])
    scale = int(img['scale'].replace('x', ''))
    px = int(round(pts * scale))
    master.resize((px, px), Image.LANCZOS).save(os.path.join(ICONS, name))
    print('icon', name, px)

for s, name in [(1, 'LaunchImage.png'), (2, 'LaunchImage@2x.png'), (3, 'LaunchImage@3x.png')]:
    Image.open(os.path.join(BRAND, f'launch_{s}x.png')).save(os.path.join(LAUNCH, name))
    print('launch', name)

os.makedirs(os.path.join(ROOT, 'assets', 'branding'), exist_ok=True)
master.save(os.path.join(ROOT, 'assets', 'branding', 'app_icon_1024.png'))
