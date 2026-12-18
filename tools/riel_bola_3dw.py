# Bolas de las barreras de los raíles en 3D World: s3dw_spr_riel_bola, copia de spr_riel_bola con
# los dibujos de NSMBU (fotogramas 24-31) en los colores de los on/off de 3D World (sacados de
# s3dw_spr_NSMBU_onoffblock_on/off/verde/rosa). Uso: python tools/riel_bola_3dw.py
import os, re, shutil, colorsys
from PIL import Image
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SP = os.path.join(proj, 'sprites'); YYP = os.path.join(proj, 'SMM_WE.yyp')
def frames(nom):
    s = open(os.path.join(SP, nom, nom + '.yy'), encoding='utf8').read()
    return [os.path.join(SP, nom, i + '.png') for i in re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]{36})"', s)]
def tono_de(nom):
    # tono, saturación y luz medios de lo saturado del bloque
    im = Image.open(frames(nom)[0]).convert('RGBA'); hs = []
    for p in im.get_flattened_data():
        if p[3] == 0: continue
        h, l, s = colorsys.rgb_to_hls(*(c / 255 for c in p[:3]))
        if s > 0.4 and 0.2 < l < 0.8: hs.append((h, l, s))
    hs.sort(); h, l, s = hs[len(hs) // 2]
    return (h, min(l, 0.45), s)   # (sin pasar de media luz: el brillo de los bloques sube la media)
COLS = [tono_de('s3dw_spr_NSMBU_onoffblock_' + c) for c in ('on', 'off', 'verde', 'rosa')]
org, nuevo = 'spr_riel_bola', 's3dw_spr_riel_bola'
d = os.path.join(SP, nuevo)
if os.path.isdir(d): shutil.rmtree(d)
shutil.copytree(os.path.join(SP, org), d)
os.rename(os.path.join(d, org + '.yy'), os.path.join(d, nuevo + '.yy'))
p = os.path.join(d, nuevo + '.yy'); s = open(p, encoding='utf8').read()
s = s.replace('"%s"' % org, '"%s"' % nuevo).replace('sprites/%s/%s.yy' % (org, org), 'sprites/%s/%s.yy' % (nuevo, nuevo))
open(p, 'w', encoding='utf8').write(s)
fr = frames(nuevo)
for k in range(24, 32):
    h0, l0, s0 = COLS[(k - 24) // 2]
    im = Image.open(fr[k]).convert('RGBA'); px = im.load()
    # luz media de lo coloreado de este dibujo, para mover la luz hacia la del bloque de 3D World
    ls = [colorsys.rgb_to_hls(*(c / 255 for c in px[x, y][:3]))[1] for y in range(im.height) for x in range(im.width)
          if px[x, y][3] and colorsys.rgb_to_hls(*(c / 255 for c in px[x, y][:3]))[2] > 0.3]
    lm = sum(ls) / len(ls) if ls else 0.5
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a == 0: continue
            h, l, sa = colorsys.rgb_to_hls(r / 255, g / 255, b / 255)
            if sa < 0.3: continue
            rr, gg, bb = colorsys.hls_to_rgb(h0, max(0, min(1, l + (l0 - lm))), s0)
            px[x, y] = (round(rr * 255), round(gg * 255), round(bb * 255), a)
    im.save(fr[k])
    c = os.path.join(d, 'layers', os.path.basename(fr[k])[:-4])
    for f in os.listdir(c): im.save(os.path.join(c, f))
Y = open(YYP, encoding='utf8').read(); nl = '\r\n' if '\r\n' in Y else '\n'
lin = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (nuevo, nuevo, nuevo)
if lin not in Y:
    ref = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (org, org, org)
    assert ref in Y
    Y = Y.replace(ref, ref + nl + lin, 1); open(YYP, 'w', encoding='utf8', newline='').write(Y)
print(nuevo, [tuple(round(v, 2) for v in c) for c in COLS])
