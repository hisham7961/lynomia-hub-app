#!/usr/bin/env python3
"""يولّد أيقونات Android وiOS وشاشة البدء من علامة التطبيق نفسها.

العلامة هي `LynMark` في lib/design/art.dart: خيط على هيئة L وعقدة «الآن». الهندسة هنا
نسخة منها يحرسها test/governance_test.dart، واللون يُقرأ من lib/design/tokens.g.dart.

    python3 tool/generate_brand_assets.py        (يتطلب Pillow)
"""
import json
import os
import re

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RES = os.path.join(ROOT, 'android', 'app', 'src', 'main', 'res')
IOS = os.path.join(ROOT, 'ios', 'Runner', 'Assets.xcassets')

# لوحة 48×48 كما في _MarkPainter
STEM = [(14, 8), (14, 28)]
CURVE = [(14, 28), (14, 36), (18, 40), (26, 40)]
FOOT = [(26, 40), (36, 40)]
STROKE = 6
NODE = (36, 24, 5.5)

GROUND = (0, 0, 0)  # أرض شاشة الإقلاع (launch_gate_screen) وcolors.xml
LINE = (255, 255, 255)
SS = 4  # إفراط العينة ثم تصغير


def signal():
    src = open(os.path.join(ROOT, 'lib', 'design', 'tokens.g.dart'), encoding='utf-8').read()
    h = re.search(r'signal = Color\(0xFF([0-9A-F]{6})\)', src).group(1)
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


HOT = signal()


def points():
    def cubic(t):
        k = [(1 - t) ** 3, 3 * t * (1 - t) ** 2, 3 * t * t * (1 - t), t ** 3]
        return tuple(sum(w * p[i] for w, p in zip(k, CURVE)) for i in (0, 1))

    def seg(a, b, n=80):
        return [(a[0] + (b[0] - a[0]) * i / n, a[1] + (b[1] - a[1]) * i / n) for i in range(n + 1)]

    return seg(*STEM) + [cubic(i / 200) for i in range(201)] + seg(*FOOT)


# حدود العلامة المرسومة، لتتوسط بصرياً لا بلوحتها
_R = STROKE / 2
BOX = (14 - _R, 8 - _R, NODE[0] + NODE[2], 40 + _R)


def draw_mark(img, height):
    """يرسم العلامة بارتفاع `height` بكسل في وسط `img`."""
    d = ImageDraw.Draw(img)
    x0, y0, x1, y1 = BOX
    k = height / (y1 - y0)
    ox = (img.width - (x1 - x0) * k) / 2 - x0 * k
    oy = (img.height - height) / 2 - y0 * k

    def dot(x, y, r, colour):
        cx, cy = ox + x * k, oy + y * k
        d.ellipse([cx - r * k, cy - r * k, cx + r * k, cy + r * k], fill=colour)

    for x, y in points():
        dot(x, y, _R, LINE)
    dot(*NODE, HOT)


def render(size, ratio, ground=None, circle=False):
    big = size * SS
    img = Image.new('RGBA', (big, big), (*GROUND, 255) if ground else (0, 0, 0, 0))
    draw_mark(img, big * ratio)
    if circle:
        mask = Image.new('L', (big, big), 0)
        ImageDraw.Draw(mask).ellipse([0, 0, big - 1, big - 1], fill=255)
        img.putalpha(mask)
    return img.resize((size, size), Image.LANCZOS)


def save(img, path, opaque=False):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    if opaque:
        img = img.convert('RGB')  # App Store يرفض قناة ألفا
    img.save(path, optimize=True)


def android():
    for name, f in {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}.items():
        d = os.path.join(RES, f'mipmap-{name}')
        save(render(round(48 * f), .56, ground=True), os.path.join(d, 'ic_launcher.png'))
        save(render(round(48 * f), .5, ground=True, circle=True), os.path.join(d, 'ic_launcher_round.png'))
        # التكيّفية 108dp ومنطقتها الآمنة دائرة 66dp: قُطر العلامة داخلها
        save(render(round(108 * f), .38), os.path.join(d, 'ic_launcher_foreground.png'))
        save(render(round(96 * f), .8), os.path.join(RES, f'drawable-{name}', 'splash_logo.png'))


def ios():
    icons = os.path.join(IOS, 'AppIcon.appiconset')
    with open(os.path.join(icons, 'Contents.json'), encoding='utf-8') as fh:
        images = json.load(fh)['images']
    for img in images:
        if img.get('filename'):
            px = round(float(img['size'].split('x')[0]) * int(img['scale'].rstrip('x')))
            save(render(px, .56, ground=True), os.path.join(icons, img['filename']), opaque=True)
    for suffix, s in (('', 1), ('@2x', 2), ('@3x', 3)):
        save(render(96 * s, .8), os.path.join(IOS, 'LaunchImage.imageset', f'LaunchImage{suffix}.png'))


if __name__ == '__main__':
    android()
    ios()
