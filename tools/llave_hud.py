# Crea spr_keyhud (4 fotogramas, uno por estilo, 22x16 como spr_coinhud): la "x" del marcador de monedas
# con un icono pequeño de llave en lugar de la moneda, con los colores de la llave de cada estilo.
import os, re, shutil, colorsys
from PIL import Image
SP = 'sprites'
def frames(n):
    t = open(f'{SP}/{n}/{n}.yy', encoding='utf8').read()
    return [f'{SP}/{n}/{f}.png' for f in re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]+)"', t)]
# Icono 8x8 (como la moneda del marcador): O contorno, M color, H brillo, . transparente
ICONO = [
    "OOOOOOOO",
    "OHHHHHMO",
    "OMOOOOMO",
    "OMMMMMMO",
    "OOOMMOOO",
    "..OMMO..",
    ".OMMMO..",
    ".OOOOO..",
]
def paleta(png):
    im = Image.open(png).convert('RGBA'); px = [p for p in im.getdata() if p[3] > 200]
    lum = lambda p: 0.3 * p[0] + 0.59 * p[1] + 0.11 * p[2]
    cols = {}
    for p in px: cols[p[:3]] = cols.get(p[:3], 0) + 1
    o = min(cols, key=lum)
    sat = [c for c in cols if colorsys.rgb_to_hls(*[v / 255 for v in c])[2] > 0.25 and c != o]
    m = max(sat, key=lambda c: cols[c])
    h = max(sat, key=lum)
    return {'O': o + (255,), 'M': m + (255,), 'H': h + (255,)}
llaves = ['spr_SMB_key', 'spr_SMB3_key', 'spr_key', 'spr_NSMBU_key']
src = 'spr_coinhud'; dst = 'spr_keyhud'
if os.path.isdir(f'{SP}/{dst}'): shutil.rmtree(f'{SP}/{dst}')
shutil.copytree(f'{SP}/{src}', f'{SP}/{dst}')
os.rename(f'{SP}/{dst}/{src}.yy', f'{SP}/{dst}/{dst}.yy')
p = f'{SP}/{dst}/{dst}.yy'; s = open(p, encoding='utf8').read()
open(p, 'w', encoding='utf8').write(s.replace(f'"{src}"', f'"{dst}"').replace(f'sprites/{src}/{src}.yy', f'sprites/{dst}/{dst}.yy'))
for i, f in enumerate(frames(dst)):
    im = Image.open(f).convert('RGBA'); px = im.load()
    # La moneda ocupa las columnas 0-7 (filas 0-7) en SMB, SMB3 y SMW, y 0-13 en NSMBU; la "x" va detrás
    fin = 14 if i == 3 else 9
    for y in range(im.height):
        for x in range(0, fin): px[x, y] = (0, 0, 0, 0)
    if i == 3:
        k = Image.open(frames('spr_NSMBU_key')[0]).convert('RGBA')
        k = k.crop(k.getbbox())
        k = k.resize((round(k.width * 16 / k.height), 16), 0) if k.height > 16 else k
        cap = Image.new('RGBA', im.size); cap.alpha_composite(k, (max(0, fin - k.width), (16 - k.height) // 2))
        cap.alpha_composite(im); im = cap
    else:
        pal = paleta(frames(llaves[i])[0])
        for yy, fila in enumerate(ICONO):
            for xx, c in enumerate(fila):
                if c != '.': px[xx, yy] = pal[c]
    im.save(f)
Y = open('SMM_WE.yyp', encoding='utf8').read(); nl = '\r\n' if '\r\n' in Y else '\n'
ref = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (src, src, src); lin = ref.replace(src, dst)
if lin not in Y:
    assert ref in Y; Y = Y.replace(ref, ref + nl + lin, 1); open('SMM_WE.yyp', 'w', encoding='utf8', newline='').write(Y)
print('ok')
