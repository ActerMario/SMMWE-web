# Súper Martillo y Súper Campana de 3D World dibujados desde su modelo 3D, sin suavizado (render_pixel).
# Escribe encima de los fotogramas que ya hay (mismo tamaño y origen): objeto, editor, mano y cartas.
# Uso: python tools/martillo_campana.py <carpeta modelo martillo> <carpeta modelo campana> 184   (184 = carta de la campana)
import sys, os, re
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import render_modelo as R
from render_modelo import cargar, render_pixel, rot
from PIL import Image
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
CARTA = 's3dw_spr_cards_NSMBU'
def ids(s):
    return re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]{36})"', open(f'sprites/{s}/{s}.yy', encoding='utf8').read())
def guarda(s, k, im):
    t = open(f'sprites/{s}/{s}.yy', encoding='utf8').read(); f = ids(s)[k]
    capa = re.search(r'"\$GMImageLayer":"","%Name":"([0-9a-f-]+)"', t).group(1)
    assert Image.open(f'sprites/{s}/{f}.png').size == im.size, (s, im.size)
    for p in (f'sprites/{s}/{f}.png', f'sprites/{s}/layers/{f}/{capa}.png'): im.save(p)
def pon(w, h, im, cx, abajo):      # recortado, centrado en cx y apoyado en la fila abajo
    im = im.crop(im.getbbox()); c = Image.new('RGBA', (w, h)); c.paste(im, (int(cx - im.width / 2), abajo - im.height), im); return c
# ── martillo ──
m, t = cargar(sys.argv[1])
giro = [render_pixel(m, t, rot(i * 20, 8, 0), 20, margen=.02) for i in range(18)]
pie = max(im.getbbox()[3] for im in giro)
for i, im in enumerate(giro):
    c = Image.new('RGBA', (20, 23)); c.paste(im, (0, 23 - pie), im); guarda('s3dw_spr_NSMBU_penguin', i, c)
for i in range(2): guarda('s3dw_spr_NSMBU_penguin_suit_res', i, pon(20, 18, render_pixel(m, t, rot(20, 8, 0), 18, margen=.02), 8, 18))
def ojos_iguales(im, y0, alto):      # a este tamaño los ojos no caen en píxeles iguales: se quitan y se ponen a mano
    b = im.getbbox(); s = b[0] + b[2] - 1
    for y in range(b[3]):
        for x in range(b[0] + 3, b[2] - 3):
            p = im.getpixel((x, y))
            if y > 2 and min(p[:3]) > 120: im.putpixel((x, y), im.getpixel((b[0] + 2, y)))
    for x in ((s - 3) // 2, s - (s - 3) // 2):
        for y in range(alto): im.putpixel((x, y0 + y), (245, 245, 245, 255))
    return im
guarda('spr_NSMBU_martillo_mano', 0, ojos_iguales(render_pixel(m, t, rot(0, 0, 0), 16), 5, 3))
guarda(CARTA, 31, pon(22, 34, render_pixel(m, t, rot(20, 8, 0), 18, margen=.02), 11, 26))
# ── campana (de frente; los ojos, a mano para que queden iguales los dos) ──
R.ESPEJO = True
m, t = cargar(sys.argv[2])
# (colores del modelo tal cual: así es la de SMM2; el usuario probó más naranja y la prefirió así)
ojos = [k for k in m if k['VERTEX'][:, 2].min() > 5]; resto = [k for k in m if k['VERTEX'][:, 2].min() <= 5]
assert len(ojos) == 1
def campana(n):
    im = render_pixel(resto, t, rot(0, 0, 0), n); b = im.getbbox(); a = b[0]; z = b[2] - 1
    y0 = round(n * .37); alto = round(n * .2)
    for x in ((a + z) // 2 - 1, a + z - (a + z) // 2 + 1):
        for y in range(alto): im.putpixel((x, y0 + y), (105, 100, 90, 255) if y == 0 else (12, 10, 10, 255))
    return im
guarda('s3dw_spr_NSMBU_superacorn', 0, pon(24, 22, campana(20), 12, 22))
for i in range(2): guarda('s3dw_spr_NSMBU_superacorn_res', i, pon(24, 22, campana(20), 10, 22))
if len(sys.argv) > 3: guarda(CARTA, int(sys.argv[3]), pon(22, 34, campana(17), 11, 25))
