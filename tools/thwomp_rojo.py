# Thwomp rojo (fuego + Thwomp en el editor): copia los sprites del Thwomp de cada estilo con lo gris
# teñido de rojo (lo blanco y lo que ya tiene color no cambia) y los registra en el .yyp.
# Uso: python tools/thwomp_rojo.py            (rojo, _rojo)
#      python tools/thwomp_rojo.py hielo      (azul hielo, _hielo)
#      python tools/thwomp_rojo.py morado     (fuego + hielo, _morado)
import sys
MODO = sys.argv[1] if len(sys.argv) > 1 else 'rojo'   # rojo, hielo o morado (fuego + hielo)
HIELO = MODO == 'hielo'
SUF = '_' + MODO
import os, shutil, colorsys
import numpy as np
from PIL import Image
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SP = os.path.join(proj, 'sprites'); YYP = os.path.join(proj, 'SMM_WE.yyp')
ORG = ['spr_SMB_thwomp', 'spr_SMB_thwomp_h', 'spr_SMB3_thwomp', 'spr_SMB3_thwomp_h', 'spr_thwomp', 'spr_thwomp_h',
       'spr_NSMBU_thwomp', 'spr_NSMBU_thwomp_h', 's3dw_spr_NSMBU_thwomp', 's3dw_spr_NSMBU_thwomp_h',
       'spr_SMW_thwomp_res', 's3dw_spr_SMW_thwomp_res']
def rojo(im):
    a = np.asarray(im.convert('RGBA')).astype(np.float32) / 255
    o = a.copy()
    for y in range(a.shape[0]):
        for x in range(a.shape[1]):
            r, g, b, al = a[y, x]
            if al == 0: continue
            h, l, s = colorsys.rgb_to_hls(r, g, b)
            if s > 0.3 or l < 0.1: continue   # lo que ya tiene color y el contorno negro no cambian
            o[y, x, :3] = colorsys.hls_to_rgb(0.49, 0.15 + 0.46 * l, 0.75) if HIELO else (colorsys.hls_to_rgb(0.78, 0.16 + 0.46 * l, 0.7) if MODO == 'morado' else colorsys.hls_to_rgb(0.0, 0.16 + 0.46 * l, 0.95))
    return Image.fromarray((o * 255).round().astype(np.uint8), 'RGBA')
Y = open(YYP, encoding='utf8').read(); nl = '\r\n' if '\r\n' in Y else '\n'
for org in ORG:
    nuevo = org + SUF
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
                q = os.path.join(raiz, f); rojo(Image.open(q)).save(q)
    lin = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (nuevo, nuevo, nuevo)
    if lin not in Y:
        ref = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (org, org, org)
        assert ref in Y, org
        Y = Y.replace(ref, ref + nl + lin, 1)
    print(nuevo)
open(YYP, 'w', encoding='utf8', newline='').write(Y)
