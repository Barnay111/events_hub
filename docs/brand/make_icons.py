import sys
from PIL import Image, ImageDraw, ImageFilter
from PIL import ImageMath, ImageChops

src = Image.open('sym.png').convert('RGB')
UP = 4
big = src.resize((src.width*UP, src.height*UP), Image.LANCZOS)
R, G, B = [c.convert('F') for c in big.split()]
# main purple: R-G≈73, B-G≈165; stripe lavender: R-G≈20, B-G≈92; background ≈ neutral
E = ImageMath.lambda_eval
bmg = E(lambda a: a['max'](a['B'] - a['G'] - 2, 0), B=B, G=G)
rmg = E(lambda a: a['max'](a['R'] - a['G'], 0), R=R, G=G)
ratio = E(lambda a: a['rmg'] / a['max'](a['bmg'], 1), rmg=rmg, bmg=bmg)
stripe_w = E(lambda a: a['min'](a['max']((0.40 - a['ratio']) / 0.14, 0), 1), ratio=ratio)
alpha = E(lambda a: a['min'](a['bmg'] / (a['s'] * 92 + (1 - a['s']) * 165), 1), bmg=bmg, s=stripe_w)
alpha_L = alpha.point(lambda v: v * 255).convert('L').point(lambda v: max(0, min(255, round((v - 128) * 1.6 + 128))))
stripe_L = stripe_w.point(lambda v: v * 255).convert('L')
bbox = alpha_L.point(lambda v: 255 if v > 12 else 0).getbbox()
alpha_L = alpha_L.crop(bbox); stripe_L = stripe_L.crop(bbox)
W, H = alpha_L.size

def layer(main_rgb, stripe_rgb):
    m = Image.new('RGB', (W, H), main_rgb); s = Image.new('RGB', (W, H), stripe_rgb)
    rgb = Image.composite(s, m, stripe_L).convert('RGBA'); rgb.putalpha(alpha_L); return rgb

def gradient(size):
    top, bot = (0x98, 0x45, 0xEE), (0x7C, 0x36, 0xE6)
    col = Image.new('RGB', (1, size))
    for y in range(size):
        t = y / max(size - 1, 1)
        col.putpixel((0, y), tuple(round(top[i] * (1 - t) + bot[i] * t) for i in range(3)))
    return col.resize((size, size)).convert('RGBA')

def place(canvas, sym, frac, dy=0.0):
    S = canvas.width
    scale = frac * S / max(W, H)
    s = sym.resize((max(1, round(W*scale)), max(1, round(H*scale))), Image.LANCZOS)
    canvas.alpha_composite(s, ((S - s.width)//2, (S - s.height)//2 + round(dy*S)))
    return canvas

white = layer((255,255,255), (214,198,255))
purple = layer((0x86,0x3C,0xE1), (0xA8,0x94,0xF0))
mono = layer((255,255,255), (255,255,255))

def app_icon(S, frac=0.60):
    return place(gradient(S), white, frac).convert('RGB')

def rounded(img, radius_frac=0.225):
    S = img.width
    m = Image.new('L', (S*4, S*4), 0)
    ImageDraw.Draw(m).rounded_rectangle((0,0,S*4-1,S*4-1), radius=round(radius_frac*S*4), fill=255)
    m = m.resize((S,S), Image.LANCZOS)
    out = img.convert('RGBA'); out.putalpha(m); return out

def fg(S, frac=0.50, sym=white):
    return place(Image.new('RGBA', (S,S), (0,0,0,0)), sym, frac)

import os
out = sys.argv[1]
os.makedirs(out, exist_ok=True)
app_icon(1024).save(f'{out}/icon-1024.png')
rounded(app_icon(1024)).save(f'{out}/icon-rounded-1024.png')
fg(432).save(f'{out}/fg-432.png')
fg(432, sym=mono).save(f'{out}/mono-432.png')
place(Image.new('RGBA', (1024,1024), (0,0,0,0)), purple, 0.96).save(f'{out}/symbol-purple.png')
place(Image.new('RGBA', (1024,1024), (0,0,0,0)), white, 0.96).save(f'{out}/symbol-white.png')

M = sys.argv[2]   # mobile dir
W_ = sys.argv[3]  # web public dir
master = app_icon(1024)
# iOS: square, opaque, no rounding
import json
iconset = f'{M}/ios/Runner/Assets.xcassets/AppIcon.appiconset'
for img in json.load(open(f'{iconset}/Contents.json'))['images']:
    px = round(float(img['size'].split('x')[0]) * int(img['scale'][0]))
    master.resize((px, px), Image.LANCZOS).save(f"{iconset}/{img['filename']}")
# Android legacy + adaptive layers
dens = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
res = f'{M}/android/app/src/main/res'
for d, k in dens.items():
    rounded(app_icon(1024)).resize((round(48*k),)*2, Image.LANCZOS).save(f'{res}/mipmap-{d}/ic_launcher.png')
    n = round(108*k)
    gradient(n).convert('RGB').save(f'{res}/mipmap-{d}/ic_launcher_background.png')
    fg(n).save(f'{res}/mipmap-{d}/ic_launcher_foreground.png')
    fg(n, sym=mono).save(f'{res}/mipmap-{d}/ic_launcher_monochrome.png')
# in-app logo and site
master.resize((512, 512), Image.LANCZOS).save(f'{M}/assets/images/tolqyn_logo.png')
rounded(app_icon(1024)).resize((256, 256), Image.LANCZOS).save(f'{W_}/logo.png')
rounded(app_icon(1024)).resize((512, 512), Image.LANCZOS).save(f'{W_}/logo-512.png')
master.resize((180, 180), Image.LANCZOS).save(f'{W_}/apple-touch-icon.png')
rounded(app_icon(1024)).resize((32, 32), Image.LANCZOS).save(f'{W_}/favicon-32.png')
print('ok', W//UP, H//UP)
