# Súper Martillo de 3D World (hueco del pingüino): crea sus sprites s3dw_.
#  - s3dw_spr_NSMBU_penguin            el objeto girando (16 fotogramas, render del modelo)
#  - s3dw_spr_NSMBU_penguin_suit_res   el del editor
#  - s3dw_spr_cards_NSMBU 31 y 231     su carta (paleta y lupa)
#  - s3dw_spr_NSMBU_mario_penguin_*    Mario obrero: Mario grande de 3D World con casco amarillo y peto rojo
#  - spr_NSMBU_martillo_mano           el martillo en la mano (se dibuja girado al dar el martillazo)
# Uso: python -I tools/crear_martillo.py <carpeta del modelo (hammer_model.dae + Hammer_Alb.png)> <tmp>
import sys, os, re, shutil, subprocess, uuid
import numpy as np
from PIL import Image
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from render_modelo import cargar, render, rot
modelo, tmp = sys.argv[1], sys.argv[2]
os.makedirs(tmp, exist_ok=True)
SP = os.path.join(proj, 'sprites')
mallas, tex = cargar(modelo)

def crea(nom, xo, yo, ims):
    pngs = []
    for i, im in enumerate(ims):
        p = os.path.join(tmp, '%s_%d.png' % (nom, i)); im.save(p); pngs.append(p)
    subprocess.run([sys.executable, '-I', os.path.join(proj, 'tools', 'crear_sprite.py'), nom, str(xo), str(yo)] + pngs, check=True)

# ── el objeto: quieto, girando sobre sí mismo ───────────────────────────────────────────────────
# (18 fotogramas como el traje de pingüino: en HTML5 el sprite de 3D World mantiene los del original)
giro = [render(mallas, tex, rot(i * 20, 8, 0), 20, margen=0.02) for i in range(18)]
def lienzo(w, h, im, x, y):
    c = Image.new('RGBA', (w, h), (0, 0, 0, 0)); c.paste(im, (x, y), im); return c
# objeto: original 20x23 con origen (2,6): el martillo (20x20) centrado en la casilla y apoyado en el suelo
# (el dibujo es más ancho que alto: se apoya por abajo, con el pie del mango en el suelo)
pie = max(im.getbbox()[3] for im in giro)
crea('s3dw_spr_NSMBU_penguin', 2, 6, [lienzo(20, 23, im, 0, 23 - pie) for im in giro])
# editor: original 20x18 con origen (0,2)
res = render(mallas, tex, rot(40, 8, 0), 18, margen=0.02)
# (centrado en la casilla: el dibujo de x -1..17 se pasa a 0..16)
crea('s3dw_spr_NSMBU_penguin_suit_res', 0, 2, [lienzo(20, 18, res, -1, 18 - res.getbbox()[3])] * 2)
# cajas de colisión de una casilla, como las del original (ver tools/caja_casilla.py)
for _n in ('s3dw_spr_NSMBU_penguin', 's3dw_spr_NSMBU_penguin_suit_res'):
    subprocess.run([sys.executable, '-I', os.path.join(proj, 'tools', 'caja_casilla.py'), _n], check=True)
# en la mano: de frente, la cabeza arriba y el mango abajo (origen: el final del mango)
mano = render(mallas, tex, rot(0, 0, 0), 16, margen=0.0)
bb = mano.getbbox()
crea('spr_NSMBU_martillo_mano', (bb[0] + bb[2]) // 2, bb[3] - 1, [mano])

# ── la carta (22x34: el dibujo centrado y con la base en la fila 27, como la campana) ─────────────
def carta(ruta_frame):
    # (las cartas solo llevan el dibujo: centrado en (11,16) y de unos 16 px, como la campana o la flor)
    icono = render(mallas, tex, rot(20, 15, 0), 16, margen=0.0)
    icono = icono.crop(icono.getbbox())
    im = Image.new('RGBA', Image.open(ruta_frame).size, (0, 0, 0, 0))
    im.alpha_composite(icono, (11 - icono.width // 2, 17 - icono.height // 2))
    return im
s = 's3dw_spr_cards_NSMBU'
t = open(os.path.join(SP, s, s + '.yy'), encoding='utf8').read()
ids = re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]{36})"', t)
capa = re.search(r'"\$GMImageLayer":"","%Name":"([0-9a-f-]+)"', t).group(1)
for k in (31,):   # (la 231 es el Cooligan, un enemigo)
    p = os.path.join(SP, s, ids[k] + '.png')
    im = carta(p)
    im.save(p); im.save(os.path.join(SP, s, 'layers', ids[k], capa + '.png'))

# ── Mario obrero ────────────────────────────────────────────────────────────────────────────────
# (Mario: gorra roja y peto azul; Luigi: gorra verde y peto azul grisáceo; LUIGI lo cambia)
LUIGI = False
def es_rojo(p):
    if LUIGI: return p[3] > 0 and p[1] > 55 and p[1] > p[0] * 1.3 and p[1] > p[2] * 1.3
    return p[3] > 0 and p[0] > 55 and p[0] > p[1] * 1.6 and p[0] > p[2] * 1.5
def es_azul(p):
    if LUIGI: return p[3] > 0 and p[2] > 40 and p[2] > p[0] + 18 and p[2] > p[1] + 14
    return p[3] > 0 and p[2] > 70 and p[2] > p[0] + 25 and p[2] > p[1] + 10
def obrero(im):
    a = np.asarray(im.convert('RGBA')).astype(np.float32)
    h, w = a.shape[:2]
    rojo = np.zeros((h, w), bool); azul = np.zeros((h, w), bool)
    for y in range(h):
        for x in range(w):
            rojo[y, x] = es_rojo(a[y, x]); azul[y, x] = es_azul(a[y, x])
    # la gorra: el grupo de rojo más alto (y solo sus 9 filas de arriba, por si toca la camiseta)
    vis = np.zeros((h, w), bool); gorra = np.zeros((h, w), bool)
    grupos = []
    for y in range(h):
        for x in range(w):
            if rojo[y, x] and not vis[y, x]:
                pila = [(y, x)]; vis[y, x] = True; g = []
                while pila:
                    cy, cx = pila.pop(); g.append((cy, cx))
                    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        ny, nx = cy + dy, cx + dx
                        if 0 <= ny < h and 0 <= nx < w and rojo[ny, nx] and not vis[ny, nx]:
                            vis[ny, nx] = True; pila.append((ny, nx))
                grupos.append(g)
    def tipo(p):
        r, g, b, al = p
        if al == 0: return None
        if es_azul(p): return 'azul'
        if r > 200 and g > 200 and b > 200: return 'blanco'
        if r > 190 and g > 120 and b > 70 and r > b: return 'piel'
        if 40 < r < 170 and 20 < g < 110 and b < 70 and r > g: return 'pelo'
        return None
    # cada píxel rojo: ¿está más cerca (yendo por dentro del rojo) del pelo/cara o del peto/guantes?
    from collections import deque
    def dist(clases):
        d = np.full((h, w), 999, np.int32); q = deque()
        for y in range(h):
            for x in range(w):
                if rojo[y, x]:
                    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        ny, nx = y + dy, x + dx
                        if 0 <= ny < h and 0 <= nx < w and not rojo[ny, nx] and tipo2(ny, nx) in clases:
                            d[y, x] = 0; q.append((y, x)); break
        while q:
            y, x = q.popleft()
            for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                ny, nx = y + dy, x + dx
                if 0 <= ny < h and 0 <= nx < w and rojo[ny, nx] and d[ny, nx] > d[y, x] + 1:
                    d[ny, nx] = d[y, x] + 1; q.append((ny, nx))
        return d
    # lo blanco por dentro de la silueta (el emblema de la M) es de la gorra; lo que da al borde, los guantes
    blanco = np.zeros((h, w), bool)
    for y in range(h):
        for x in range(w):
            blanco[y, x] = tipo(a[y, x]) == 'blanco'
    emblema = np.zeros((h, w), bool); vis2 = np.zeros((h, w), bool)
    for y in range(h):
        for x in range(w):
            if blanco[y, x] and not vis2[y, x]:
                pila = [(y, x)]; vis2[y, x] = True; g = []; borde = False
                while pila:
                    cy, cx = pila.pop(); g.append((cy, cx))
                    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        ny, nx = cy + dy, cx + dx
                        if not (0 <= ny < h and 0 <= nx < w) or a[ny, nx, 3] == 0: borde = True; continue
                        if blanco[ny, nx] and not vis2[ny, nx]: vis2[ny, nx] = True; pila.append((ny, nx))
                if not borde:
                    for (cy, cx) in g: emblema[cy, cx] = True
    def tipo2(y, x):
        if emblema[y, x]: return 'pelo'
        return tipo(a[y, x])
    dc = dist(('piel', 'pelo')); dcu = dist(('azul', 'blanco'))
    gorra |= rojo & (dc < dcu)
    # y el rojo de arriba del todo (de pie, la parte de atrás de la gorra queda lejos de la cara)
    if grupos:
        tops = [min(p[0] for p in g) for g in grupos]
        grandes = [t for g, t in zip(grupos, tops) if len(g) >= 4]
        arriba = min(grandes) if grandes else min(tops)
        for g, t in zip(grupos, tops):
            if t <= arriba + 6:
                for (y, x) in g:
                    if y <= arriba + 8 and dc[y, x] <= dcu[y, x] + 9 and (not LUIGI or dc[y, x] <= 10): gorra[y, x] = True
    gorra |= rojo & (dc == 999) & (dcu == 999)
    # los ojos también son azules: solo se tiñen los trozos azules grandes (el peto)
    vis3 = np.zeros((h, w), bool)
    for y in range(h):
        for x in range(w):
            if azul[y, x] and not vis3[y, x]:
                pila = [(y, x)]; vis3[y, x] = True; g = []; cara = 0
                while pila:
                    cy, cx = pila.pop(); g.append((cy, cx))
                    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        ny, nx = cy + dy, cx + dx
                        if 0 <= ny < h and 0 <= nx < w:
                            if azul[ny, nx] and not vis3[ny, nx]: vis3[ny, nx] = True; pila.append((ny, nx))
                            elif tipo(a[ny, nx]) == 'piel': cara += 1
                if len(g) <= 14 and cara >= 1:
                    for (cy, cx) in g: azul[cy, cx] = False
    o = a.copy()
    v = a[..., 1 if LUIGI else 0] / 255
    if LUIGI and gorra.any(): v = np.clip(v / max(0.3, np.percentile(v[gorra], 90)), 0, 1)
    o[gorra, 0] = np.clip(270 * v[gorra], 0, 255)
    o[gorra, 1] = np.clip(195 * v[gorra], 0, 255)
    o[gorra, 2] = np.clip(25 * v[gorra], 0, 255)
    vb = a[..., 2] / 255
    if LUIGI and azul.any(): vb = np.clip(vb / max(0.2, np.percentile(vb[azul], 90)), 0, 1)
    o[azul, 0] = np.clip(185 * vb[azul], 0, 255)
    o[azul, 1] = np.clip(40 * vb[azul], 0, 255)
    o[azul, 2] = np.clip(45 * vb[azul], 0, 255)
    return Image.fromarray(o.astype(np.uint8), 'RGBA')

DE = {'groundpount': 'groundpound', 'airspin': 'airspin1', 'hurt': 'stun', 'shoot': 'kick',
      'slide': 'crouch', 'slide_start': 'crouch', 'slide_airspin': 'airspin1', 'slide_jump': 'jump1',
      'swim_shoot': 'swim'}
YYP = os.path.join(proj, 'SMM_WE.yyp'); Y = open(YYP, encoding='utf8').read()
nl = '\r\n' if '\r\n' in Y else '\n'
hechos = []
for ORG, NUEVO, LUIGI in (('s3dw_', 's3dw_', False), ('slui_', 's3dl_', True)):
    sufijos = sorted(d[len('spr_NSMBU_mario_penguin_'):] for d in os.listdir(SP) if d.startswith('spr_NSMBU_mario_penguin_'))
    for suf in sufijos:
        org = ORG + 'spr_NSMBU_mario_big_' + DE.get(suf, suf)
        if not os.path.isdir(os.path.join(SP, org)):
            print('sin origen', suf); continue
        nuevo = NUEVO + 'spr_NSMBU_mario_penguin_' + suf
        d = os.path.join(SP, nuevo)
        if os.path.isdir(d): shutil.rmtree(d)
        shutil.copytree(os.path.join(SP, org), d)
        os.rename(os.path.join(d, org + '.yy'), os.path.join(d, nuevo + '.yy'))
        p = os.path.join(d, nuevo + '.yy'); s2 = open(p, encoding='utf8').read()
        s2 = s2.replace('"%s"' % org, '"%s"' % nuevo).replace('sprites/%s/%s.yy' % (org, org), 'sprites/%s/%s.yy' % (nuevo, nuevo))
        open(p, 'w', encoding='utf8').write(s2)
        for raiz, _, fs in os.walk(d):
            for f in fs:
                if f.endswith('.png'):
                    q = os.path.join(raiz, f); obrero(Image.open(q)).save(q)
        # mismos fotogramas que el original del pingüino (si no, en HTML5 sobran o faltan al final)
        orig = 'spr_NSMBU_mario_penguin_' + suf
        na = len(re.findall(r'"\$GMSpriteFrame"', open(os.path.join(SP, orig, orig + '.yy'), encoding='utf8').read()))
        t2 = open(p, encoding='utf8').read()
        fids = re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]{36})"', t2)
        nb = len(fids)
        # y con el origen del original (en HTML5 el sprite de 3D World se queda con el origen del original)
        xo = int(re.search(r'"xorigin":(-?\d+)', t2).group(1)); yo = int(re.search(r'"yorigin":(-?\d+)', t2).group(1))
        to = open(os.path.join(SP, orig, orig + '.yy'), encoding='utf8').read()
        xoo = int(re.search(r'"xorigin":(-?\d+)', to).group(1)); yoo = int(re.search(r'"yorigin":(-?\d+)', to).group(1))
        if na != nb or (xo, yo) != (xoo, yoo):
            if na > nb and na - nb <= 2: sel = list(range(nb)) + [nb - 1] * (na - nb)
            else: sel = [min(nb - 1, (i * nb) // na) for i in range(na)]
            ims = [Image.open(os.path.join(d, fids[k] + '.png')).convert('RGBA') for k in sel]
            dx, dy = xoo - xo, yoo - yo
            w0, h0 = ims[0].size
            ims = [lienzo(max(1, w0 + dx), max(1, h0 + dy), im, dx, dy) if (dx >= 0 and dy >= 0) else
                   lienzo(max(1, w0 + dx), max(1, h0 + dy), im.crop((max(0, -dx), max(0, -dy), w0, h0)), max(0, dx), max(0, dy)) for im in ims]
            crea(nuevo, xoo, yoo, ims)
            Y = open(YYP, encoding='utf8').read()
        lin = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (nuevo, nuevo, nuevo)
        if lin not in Y:
            ref = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (org, org, org)
            assert ref in Y, org
            Y = Y.replace(ref, ref + nl + lin, 1)
        hechos.append('spr_NSMBU_mario_penguin_' + suf)

open(YYP, 'w', encoding='utf8', newline='').write(Y)
open(os.path.join(tmp, 'lista_obrero.txt'), 'w').write('\n'.join(hechos))
print(len(hechos), 'sprites de Mario y Luigi obreros')
