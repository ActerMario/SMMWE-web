# Rayo del Thwomp con estrellas (1 estrella naranja, 2 azul), 4 fotogramas con un brillo que baja.
# Copia la estructura de spr_boltspark (4 fotogramas) y cambia el tamaño y las imágenes.
# Uso: python tools/thwomp_rayo.py
import os, re, glob, shutil
from PIL import Image, ImageDraw
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SP = os.path.join(proj, 'sprites'); YYP = os.path.join(proj, 'SMM_WE.yyp')
W, H = 16, 18
POL = [(9, 0), (15, 0), (11, 6), (15, 6), (3, 17), (6, 9), (2, 9)]
COL = {'naranja': ((255, 196, 32), (255, 244, 160), (214, 96, 0)),
       'azul': ((56, 164, 255), (176, 232, 255), (16, 72, 200))}
def frame(c, k):
    relleno, brillo, borde = c
    m = Image.new('L', (W, H), 0); ImageDraw.Draw(m).polygon(POL, fill=255)
    im = Image.new('RGBA', (W, H), (0, 0, 0, 0)); px = im.load(); mk = m.load()
    for y in range(H):
        for x in range(W):
            if not mk[x, y]: continue
            borde_px = any(not (0 <= x + dx < W and 0 <= y + dy < H and mk[x + dx, y + dy]) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            if borde_px: px[x, y] = borde + (255,)
            elif abs((y - x // 2) - (k * 5 - 4)) <= 1: px[x, y] = brillo + (255,)
            else: px[x, y] = relleno + (255,)
    return im
Y = open(YYP, encoding='utf8').read(); nl = '\r\n' if '\r\n' in Y else '\n'
org = 'spr_boltspark'
for col in COL:
    nuevo = 'spr_thwomp_rayo_' + col
    d = os.path.join(SP, nuevo)
    if os.path.isdir(d): shutil.rmtree(d)
    shutil.copytree(os.path.join(SP, org), d)
    os.rename(os.path.join(d, org + '.yy'), os.path.join(d, nuevo + '.yy'))
    p = os.path.join(d, nuevo + '.yy'); s = open(p, encoding='utf8').read()
    s = s.replace('"%s"' % org, '"%s"' % nuevo).replace('sprites/%s/%s.yy' % (org, org), 'sprites/%s/%s.yy' % (nuevo, nuevo))
    s = re.sub(r'"width":\d+', '"width":%d' % W, s); s = re.sub(r'"height":\d+', '"height":%d' % H, s)
    s = re.sub(r'"bbox_right":\d+', '"bbox_right":%d' % (W - 1), s); s = re.sub(r'"bbox_bottom":\d+', '"bbox_bottom":%d' % (H - 1), s)
    s = re.sub(r'"bbox_left":\d+', '"bbox_left":0', s); s = re.sub(r'"bbox_top":\d+', '"bbox_top":0', s)
    s = re.sub(r'"xorigin":\d+', '"xorigin":0', s); s = re.sub(r'"yorigin":\d+', '"yorigin":0', s)
    s = re.sub(r'"origin":\d+', '"origin":0', s)
    open(p, 'w', encoding='utf8').write(s)
    fr = re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]+)"', s)
    for k, f in enumerate(fr):
        im = frame(COL[col], k)
        im.save(os.path.join(d, f + '.png'))
        for q in glob.glob(os.path.join(d, 'layers', f, '*.png')): im.save(q)
    lin = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (nuevo, nuevo, nuevo)
    if lin not in Y:
        ref = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (org, org, org)
        Y = Y.replace(ref, ref + nl + lin, 1)
    print(nuevo, len(fr))
open(YYP, 'w', encoding='utf8', newline='').write(Y)
