#!/usr/bin/env python3
"""ziyou-shots.py <shots_dir>
PNG screenshots -> JPEG (smaller, for the ziyou-qa-shots branch) + contact
sheets (12 thumbnails per image, grouped by language/theme) for quick review.
"""
import os
import sys

from PIL import Image, ImageDraw

d = sys.argv[1]
pngs = sorted(f for f in os.listdir(d) if f.endswith('.png'))
os.makedirs(os.path.join(d, 'jpg'), exist_ok=True)
os.makedirs(os.path.join(d, 'sheets'), exist_ok=True)

groups = {}
for f in pngs:
    im = Image.open(os.path.join(d, f)).convert('RGB')
    im.save(os.path.join(d, 'jpg', f[:-4] + '.jpg'), quality=82, optimize=True)
    g = f.split('__')[0] if '__' in f else f.split('_')[0]
    groups.setdefault(g, []).append((f[:-4], im))
    os.remove(os.path.join(d, f))

W, COLS, PER = 300, 4, 12
for g, items in groups.items():
    for k in range(0, len(items), PER):
        chunk = items[k:k + PER]
        thumbs = []
        for name, im in chunk:
            h = int(im.height * W / im.width)
            thumbs.append((name, im.resize((W, h))))
        th = max(t.height for _, t in thumbs) + 22
        rows = (len(thumbs) + COLS - 1) // COLS
        sheet = Image.new('RGB', (COLS * (W + 8) + 8, rows * (th + 8) + 8), (128, 128, 128))
        dr = ImageDraw.Draw(sheet)
        for i, (name, t) in enumerate(thumbs):
            x = 8 + (i % COLS) * (W + 8)
            y = 8 + (i // COLS) * (th + 8)
            dr.rectangle([x, y, x + W, y + 20], fill=(20, 20, 20))
            dr.text((x + 4, y + 4), name.split('__')[-1][:44], fill=(255, 255, 255))
            sheet.paste(t, (x, y + 22))
        sheet.save(os.path.join(d, 'sheets', f'{g}_{k // PER + 1}.jpg'), quality=80, optimize=True)
print('jpg:', len(pngs), 'groups:', {g: len(v) for g, v in groups.items()})
