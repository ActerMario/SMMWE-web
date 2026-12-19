# Coinbase / Keybase / base vacía en todas las apariencias, a partir de la caja gris de OpenWE
# (spr_pipebase: 0 SMB, 1-4 SMB3 según el fondo, 5 SMW, 6 NSMBU). Mismos fotogramas que spr_pipebase:
#  - base vacía: el fotograma tal cual
#  - Coinbase / Keybase: el fotograma pasado a dorado (con los colores del Coinbase de la 3.5.1) y la
#    ranura o la cerradura de la 3.5.1 (tools/recursos/coinbase) encima
# Qué fotograma toca: base_subimagen() en scr_web (la misma lógica que obj_pipebase).
# Uso: python tools/bases_estilos.py
import os, re, subprocess, sys, tempfile
from PIL import Image
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REC = os.path.join(proj, 'tools', 'recursos', 'coinbase')
def fotogramas(nom):
    s = open(os.path.join(proj, 'sprites', nom, nom + '.yy'), encoding='utf8').read()
    ids = re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]{36})"', s)
    return [Image.open(os.path.join(proj, 'sprites', nom, i + '.png')).convert('RGBA') for i in ids]

def lum(c): return 0.299 * c[0] + 0.587 * c[1] + 0.114 * c[2]
# Dorado del Coinbase de la 3.5.1, por brillo relativo al relleno
RAMPA = [(0.0, (8, 0, 0)), (0.55, (172, 104, 36)), (1.0, (240, 158, 45)), (1.3, (255, 233, 117)), (1.5, (255, 252, 237))]
def dorado(im):
    cols = sorted(((n, c) for n, c in im.getcolors(4096) if c[3] > 0), reverse=True)
    rel = lum(cols[0][1]) or 1
    out = im.copy()
    for y in range(im.height):
        for x in range(im.width):
            c = im.getpixel((x, y))
            if c[3] == 0: continue
            t = lum(c) / rel
            for (t0, c0), (t1, c1) in zip(RAMPA, RAMPA[1:]):
                if t <= t1 or (t1, c1) == RAMPA[-1]:
                    k = max(0.0, min(1.0, (t - t0) / (t1 - t0)))
                    out.putpixel((x, y), tuple(round(a + (b - a) * k) for a, b in zip(c0, c1)) + (c[3],))
                    break
    return out

# Ranura / cerradura: la placa de la 3.5.1 (marco, parte clara, hueco y sombra) retocada para cada estilo
# M marco, C claro, H hueco, S sombra (posiciones de tools/recursos/coinbase)
DIBUJO = {(161, 94, 24, 255): 'M', (248, 248, 248, 255): 'C', (16, 16, 24, 255): 'H', (176, 184, 216, 255): 'S'}
def placa(llave):
    src = Image.open(os.path.join(REC, 'keybase.png' if llave else 'coinbase.png')).convert('RGBA')
    return {(x, y): DIBUJO[src.getpixel((x, y))] for y in range(9, 23) for x in range(9, 23) if src.getpixel((x, y)) in DIBUJO}

def encima(im, llave, k, s3dw=False):
    pl = placa(llave)
    if k == 5:   # SMW: la de la 3.5.1 tal cual
        inv = {v: c for c, v in DIBUJO.items()}
        for p, v in pl.items(): im.putpixel(p, inv[v])
        return im
    if k == 0:
        # SMB (NES, pocos colores): sin la parte clara ni la sombra azulada; toda la cerradura en negro con
        # un marco marrón oscuro y una sombra de un píxel abajo a la derecha
        hueco = {p for p, v in pl.items() if v != 'M'}
        for p, v in pl.items(): im.putpixel(p, (0, 0, 0, 255) if v != 'M' else (136, 72, 12, 255))
        for (x, y), v in pl.items():
            if v == 'M':
                q = (x + 1, y + 1)
                if q not in pl: im.putpixel(q, (172, 104, 36, 255))
        return im
    if 1 <= k <= 4:
        # SMB3: marco negro, parte clara blanca (sin el azulado) y hueco negro; brillo blanco arriba
        col = {'M': (0, 0, 0), 'C': (255, 255, 255), 'H': (0, 0, 0), 'S': (255, 255, 255)}
        for p, v in pl.items(): im.putpixel(p, col[v] + (255,))
        return im
    # NSMBU y 3D World: más detalle (hueco con degradado, sombra cálida y brillo en el marco)
    if s3dw: col = {'M': (96, 56, 20), 'C': (255, 238, 196), 'S': (206, 166, 104)}
    else: col = {'M': (120, 66, 16), 'C': (255, 250, 230), 'S': (220, 188, 136)}
    hueco = [p for p, v in pl.items() if v == 'H']
    ys = [y for _, y in hueco]
    for p, v in pl.items():
        if v == 'H':
            t = (p[1] - min(ys)) / max(1, max(ys) - min(ys))
            im.putpixel(p, tuple(round(a + (b - a) * t) for a, b in zip((18, 8, 2), (70, 38, 10))) + (255,))
        else: im.putpixel(p, col[v] + (255,))
    marco = [p for p, v in pl.items() if v == 'M']
    y0 = min(y for _, y in marco)
    for (x, y) in marco:
        if y == y0: im.putpixel((x, y), (200, 130, 50, 255) if not s3dw else (170, 110, 50, 255))   # brillo arriba
    return im

tmp = tempfile.mkdtemp()
VISTAS = []
# También las de 3D World (s3dw_..., de s3dw_spr_pipebase; scr_estilo_3dw las cambia por las normales)
for pre in ('', 's3dw_'):
  cajas = fotogramas(pre + 'spr_pipebase')
  for nom, png in ((pre + 'spr_base_vacia', None), (pre + 'spr_coinbase', False), (pre + 'spr_keybase', True)):
    frames = []
    for k, caja in enumerate(cajas):
        im = caja.copy() if png is None else encima(dorado(caja), png, k, pre == 's3dw_')
        p = os.path.join(tmp, '%s_%d.png' % (nom, k)); im.save(p); frames.append(p)
    if os.environ.get('VISTA'):   # solo ver cómo quedan (no toca el proyecto)
        VISTAS.append(frames)
    else:
        subprocess.check_call([sys.executable, os.path.join(proj, 'tools', 'crear_sprite.py'), nom, '0', '0'] + frames)
if VISTAS:
    c = Image.new('RGBA', (7 * 36, len(VISTAS) * 36), (90, 160, 200, 255))
    for r, fr in enumerate(VISTAS):
        for k, f in enumerate(fr): c.alpha_composite(Image.open(f), (k * 36 + 2, r * 36 + 2))
    c.resize((c.width * 4, c.height * 4), Image.NEAREST).save(os.environ['VISTA'])
print('ok')
