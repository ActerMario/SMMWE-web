# Quita las manchitas de color de las letras del on/off verde/rosa: las letras (lo claro y poco
# saturado del rojo/azul del que salen) se copian del original en gris, con el mismo brillo.
# Uso: python tools/letras_onoff.py   (NSMBU y 3D World)
import os, re, colorsys
from PIL import Image
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def frames(nom):
    s = open(os.path.join(proj, 'sprites', nom, nom + '.yy'), encoding='utf8').read()
    return [os.path.join(proj, 'sprites', nom, i + '.png') for i in re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]{36})"', s)]
def capa(ruta):
    d, f = os.path.split(ruta); i = f[:-4]; c = os.path.join(d, 'layers', i)
    return [os.path.join(c, x) for x in os.listdir(c)] if os.path.isdir(c) else []
for org, nuevo in (('spr_NSMBU_onoffblock_on', 'spr_NSMBU_onoffblock_verde'), ('spr_NSMBU_onoffblock_off', 'spr_NSMBU_onoffblock_rosa'),
                   ('s3dw_spr_NSMBU_onoffblock_on', 's3dw_spr_NSMBU_onoffblock_verde'), ('s3dw_spr_NSMBU_onoffblock_off', 's3dw_spr_NSMBU_onoffblock_rosa')):
    n = 0
    for fo, fn in zip(frames(org), frames(nuevo)):
        o = Image.open(fo).convert('RGBA').load()
        im = Image.open(fn).convert('RGBA'); px = im.load()
        # (solo la zona de las letras: el borde y la franja clara de arriba no)
        for y in range(3, im.height - 3):
            for x in range(2, im.width - 2):
                r, g, b, a = o[x, y]
                if a == 0: continue
                mx, mn = max(r, g, b), min(r, g, b)
                if mx > 150 and (mx - mn) / mx < 0.45:   # letra (clara y poco saturada)
                    v = round(0.3 * r + 0.59 * g + 0.11 * b); v = min(255, round(v * 1.08))
                    px[x, y] = (v, v, v, a); n += 1
        im.save(fn)
        for c in capa(fn): im.save(c)
    print(nuevo, n)
