# Interruptor on/off verde/rosa de 3D World: s3dw_spr_NSMBU_onoffblock_verde/rosa, sacados del
# rojo (ON) y el azul (OFF) de 3D World cambiando el tono (lo blanco no cambia).
# Uso: python tools/onoff_3dw.py
import os, re, shutil, colorsys
import numpy as np
from PIL import Image
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SP = os.path.join(proj, 'sprites'); YYP = os.path.join(proj, 'SMM_WE.yyp')
def tono(im, h_nuevo, sat=1.0):
    a = np.asarray(im.convert('RGBA')).astype(np.float32) / 255
    o = a.copy()
    for y in range(a.shape[0]):
        for x in range(a.shape[1]):
            r, g, b, al = a[y, x]
            if al == 0: continue
            h, l, s = colorsys.rgb_to_hls(r, g, b)
            if s < 0.15: continue
            o[y, x, :3] = colorsys.hls_to_rgb(h_nuevo, l, min(1, s * sat))
    return Image.fromarray((o * 255).round().astype(np.uint8), 'RGBA')
Y = open(YYP, encoding='utf8').read(); nl = '\r\n' if '\r\n' in Y else '\n'
for org, nuevo, h, sat in (('s3dw_spr_NSMBU_onoffblock_on', 's3dw_spr_NSMBU_onoffblock_verde', 120 / 360, 1.0),
                            ('s3dw_spr_NSMBU_onoffblock_off', 's3dw_spr_NSMBU_onoffblock_rosa', 325 / 360, 0.85)):
    d = os.path.join(SP, nuevo)
    if os.path.isdir(d): shutil.rmtree(d)
    shutil.copytree(os.path.join(SP, org), d)
    os.rename(os.path.join(d, org + '.yy'), os.path.join(d, nuevo + '.yy'))
    p = os.path.join(d, nuevo + '.yy'); s = open(p, encoding='utf8').read()
    s = s.replace('"%s"' % org, '"%s"' % nuevo).replace('sprites/%s/%s.yy' % (org, org), 'sprites/%s/%s.yy' % (nuevo, nuevo))
    open(p, 'w', encoding='utf8').write(s)
    for raiz, _, fs in os.walk(d):
        for f in fs:
            if f.endswith('.png'):
                q = os.path.join(raiz, f); tono(Image.open(q), h, sat).save(q)
    lin = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (nuevo, nuevo, nuevo)
    if lin not in Y:
        ref = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (org, org, org)
        assert ref in Y, org
        Y = Y.replace(ref, ref + nl + lin, 1)
    print(nuevo)
open(YYP, 'w', encoding='utf8', newline='').write(Y)
