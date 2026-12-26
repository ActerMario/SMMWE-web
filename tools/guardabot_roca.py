# Roca del Guardabot por encima y por debajo de la sala (pantalla 4:3): sigue las franjas de los lados
# de bg_guardabot con sus mismos colores. Filas 0-107: lo de arriba; 108-215: lo de abajo.
import glob, os, uuid, math
from PIL import Image
B = 'sprites/bg_guardabot/'; N = 'bg_guardabot_ext'
a = Image.open(glob.glob(B + '*.png')[0]).convert('RGB')
W = 384
# claros (columna 0) y oscuros (borde de la cueva), leídos del propio fondo
tan, yel, tau = a.getpixel((0, 5)), a.getpixel((0, 23)), a.getpixel((0, 35))
Tan, Yel, Tau = a.getpixel((100, 1)), a.getpixel((17, 60)), a.getpixel((16, 35)); gris = a.getpixel((100, 214))
OSC = {tan: Tan, yel: Yel, tau: Tau}
def onda(x, f):   # onda simétrica como la de los lados, a escalones
    d = abs(x - 191.5)
    return 2.2 * math.sin(d / 23 + f) + 1.3 * math.sin(d / 9.5 + f * 2.1)
o = Image.new('RGBA', (W, 216)); p = o.load()
def capa(d, x, bordes):   # d = distancia hacia fuera de la sala
    for k, (g, c) in enumerate(bordes):
        if d < g + onda(x, k * 1.7): return c
    return bordes[-1][1]
for x in range(W):
    e = min(x, W - 1 - x)
    for d in range(108):
        # arriba: el arco oscuro nace donde acaba en la fila 0 del fondo y se cierra por encima
        c = capa(d, x, [(9, tan), (17, yel), (28, tau), (39, yel), (50, tan), (59, yel), (71, tau), (82, yel), (93, tan), (150, yel)])
        ini = 26
        arco = 7 * math.sqrt(max(0, 1 - (max(0, ini + 34 - e) / 34) ** 2)) + (onda(x, 4) * .5 if e > ini + 20 else 0) if e >= ini else -1
        p[x, 107 - d] = (OSC[c] if d < arco else c) + (255,)
        # abajo: el suelo gris, el borde oscuro y la roca
        c = capa(d, x, [(8, tan), (16, yel), (27, tau), (39, yel), (50, tan), (60, yel), (71, tau), (83, yel), (94, tan), (150, yel)])
        t = lambda i0, h: h * math.sqrt(max(0, 1 - (max(0, i0 + 30 - e) / 30) ** 2)) if e >= i0 else -1
        w = onda(x, 2.4) * .5 if e > 45 else 0
        f0 = 26; s0 = 15
        p[x, 108 + d] = (gris if d < t(f0, 6) + w else OSC[c] if d < t(s0, 14) + w else c) + (255,)
y = open(B + 'bg_guardabot.yy', encoding='utf8', newline='').read()
fr, la = os.path.basename(glob.glob(B + '*.png')[0])[:-4], os.path.basename(glob.glob(B + 'layers/*/*.png')[0])[:-4]
nf, nl = str(uuid.uuid5(uuid.NAMESPACE_DNS, N + 'f')), str(uuid.uuid5(uuid.NAMESPACE_DNS, N + 'l'))
y = y.replace(fr, nf).replace(la, nl).replace('ef37b28c-b06b-4f50-b2c4-dc66553878c8', str(uuid.uuid5(uuid.NAMESPACE_DNS, N + 'k')))
y = y.replace('bg_guardabot', N)
D = 'sprites/' + N + '/'; os.makedirs(D + 'layers/' + nf, exist_ok=True)
open(D + N + '.yy', 'w', encoding='utf8', newline='').write(y); o.save(D + nf + '.png'); o.save(D + 'layers/' + nf + '/' + nl + '.png')
q = open('SMM_WE.yyp', encoding='utf8', newline='').read(); l = '    {"id":{"name":"bg_guardabot","path":"sprites/bg_guardabot/bg_guardabot.yy",},},'
if N not in q:
    nlc = '\r\n' if '\r\n' in q else '\n'; assert q.count(l) == 1
    open('SMM_WE.yyp', 'w', encoding='utf8', newline='').write(q.replace(l, l + nlc + l.replace('bg_guardabot', N)))
v = Image.new('RGB', (W, 288)); v.paste(o.crop((0, 0, W, 36)), (0, 0)); v.paste(a, (0, 36)); v.paste(o.crop((0, 36, W, 72)), (0, 252))
v.resize((W * 3, 864), 0).save('D:/Temp/fotos/z3.png')
