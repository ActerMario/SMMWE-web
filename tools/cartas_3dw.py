# Iconos de la barra y de la lupa en 3D World (s3dw_spr_cards_NSMBU) hechos con los sprites de 3D World, para
# que se vean igual que el objeto colocado: muchos seguían con el dibujo de NSMBU.
# Uso: python tools/cartas_3dw.py [salida.png para ver el antes y el después sin guardar]
import re, os, sys
from PIL import Image, ImageDraw
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
HOJA = 's3dw_spr_cards_NSMBU'
def fr(sp):
    t = open(f'sprites/{sp}/{sp}.yy', encoding='utf8').read()
    s = []
    for x in re.findall(r'"name":"([0-9a-f-]{36})"', t):
        if x not in s and os.path.exists(f'sprites/{sp}/{x}.png'): s.append(x)
    return s
def img(sp, i):
    f = fr(sp)
    return Image.open(f'sprites/{sp}/{f[i]}.png').convert('RGBA')
def s3(n, i=0): return img('s3dw_spr_' + n, i)
def solido(im):   # sin el brillo de alrededor (semitransparente)
    a = im.getchannel('A').point(lambda v: 255 if v > 200 else 0)
    im = im.copy(); im.putalpha(a); return im
def pega(im, abajo=25, w=18, h=17, dx=0, dy=0):
    im = solido(im); im = im.crop(im.getbbox())
    if im.width > w: im = im.crop((dx, 0, dx + w, im.height))
    if im.height > h: im = im.crop((0, dy, im.width, dy + h))
    c = Image.new('RGBA', (22, 34)); c.alpha_composite(im, (11 - im.width // 2, abajo - im.height)); return c
def rampa(n):   # cuesta con el dibujo del suelo del tema
    t = s3(n, 21); c = Image.new('RGBA', (22, 34))
    for k in range(17):
        for d in range(k + 1):
            c.putpixel((4 + k, 26 - k + d), t.getpixel((k % 16, min(15, d)))[:3] + (255,))
    return c
def seta(n):   # copa (mitad izquierda y mitad derecha) y un trozo de tallo
    c = Image.new('RGBA', (16, 19)); a, b = s3(n, 0), s3(n, 2); a, b = a.crop(a.getbbox()), b.crop(b.getbbox())
    c.alpha_composite(s3(n, 3).crop((0, 0, 16, 5)), (0, 14))
    c.alpha_composite(a.crop((0, 0, 8, a.height)), (0, 16 - a.height)); c.alpha_composite(b.crop((b.width - 8, 0, b.width, b.height)), (8, 16 - b.height)); return c
def junta2(n, m):
    a = s3(n).copy(); a.alpha_composite(s3(n, m)); return a
N = {}
N[23] = pega(s3('blooper_res', 3), 27, h=18)
N[28] = pega(s3('NSMBU_boo_ghost_res'), 26)
for i in (155, 156): N[i] = pega(junta2('NSMBU_cannon', 8))
N[157] = pega(junta2('NSMBU_cannon_red', 8))
for i in (212, 232): N[i] = pega(s3('charginchuck_res', 3), w=20)
N[151] = pega(s3('spike_res', 3), 26)
N[127] = pega(s3('spiny_res', 3))
N[221] = pega(s3('pipebase', 6).resize((16, 16), Image.BOX))
for i in (141, 142): N[i] = pega(s3('chainchomp_res', 3))
N[163] = pega(s3('NSMBU_claw').resize((24, 16), Image.BOX), 24, w=20)
for i, n in ((90, 1), (91, 2), (92, 3)): N[i] = pega(seta(f'NSMBU_mp{n}_overworld'), 28, h=19)
R = {195: 'ground', 196: 'ground2', 197: 'ground3', 198: 'ground3', 199: 'ground4', 201: 'ground5', 202: 'ground6', 203: 'ground6_night', 204: 'ground7', 205: 'ground8', 206: 'ground9', 207: 'ground10'}
for i, n in R.items(): N[i] = rampa('NSMBU_' + n)
if len(sys.argv) > 1:
    Z, C, L = 4, 11, sorted(N); W, H = 190, 105
    sh = Image.new('RGB', (W * C, H * ((len(L) + C - 1) // C)), (235, 235, 235)); dr = ImageDraw.Draw(sh)
    for k, i in enumerate(L):
        x, y = k % C * W, k // C * H; dr.text((x + 3, y), str(i), fill=(0, 0, 0))
        for q, a in enumerate((img(HOJA, i), N[i])):
            a = a.crop((0, 6, 22, 28)).resize((88, 88), 0); sh.paste(a, (x + q * 90, y + 12), a)
    sh.save(sys.argv[1])
else:
    f = fr(HOJA)
    for i, a in N.items():
        a.save(f'sprites/{HOJA}/{f[i]}.png')
        d = f'sprites/{HOJA}/layers/{f[i]}'
        for q in os.listdir(d): a.save(f'{d}/{q}')
    print('iconos de 3D World:', len(N))
