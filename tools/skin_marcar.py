# Marca en los sprites del personaje qué es cada píxel (gorra, camiseta, peto, zapatos, piel, pantalón)
# para que el shader sh_skin pinte tu ropa del creador al jugar.
#
# La marca va en los 2 bits más bajos de cada canal (r, g, b) de los píxeles opacos, que no se notan:
#   código = (r & 3) | (g & 3) << 2 | (b & 3) << 4
#   grupo  = código & 7   (0 nada, 1 gorra, 2 camiseta, 3 peto, 4 zapatos, 5 piel, 6 pantalón)
#   tono   = código >> 3  (0-7: cuánto más claro u oscuro es el píxel que el color normal de su grupo, TONOS)
#
# Uso:
#   python tools/skin_marcar.py vista <png>   → hoja de prueba con colores llamativos (no toca nada)
#   python tools/skin_marcar.py aplicar      → marca los PNG del proyecto y escribe scripts/scr_skin_lista
import os, re, sys, colorsys, glob
from collections import Counter, deque
from PIL import Image

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(RAIZ, 'sprites')
TONOS = [0.3, 0.45, 0.6, 0.72, 0.84, 0.94, 1.04, 1.15]
GORRA, CAMI, PETO, ZAPA, PIEL, PANT = 1, 2, 3, 4, 5, 6

def familia(nombre):
    """(estilo, personaje) o None. Estilo: 0 SMB, 1 SMB3, 2 SMW, 3 NSMBU / 3D World"""
    m = re.match(r'^slui_', nombre)
    if m: return (3, 1)
    m = re.match(r'^(s3dw_|snw_)?spr_(SMB_|SMB3_|NSMBU_)?(mario|luigi|toadette|toad)(_|jump_start$)', nombre)
    if not m: return None
    est = {'SMB_': 0, 'SMB3_': 1, None: 2, 'NSMBU_': 3}[m.group(2)]
    if m.group(1): est = 3
    pj = ['mario', 'luigi', 'toad', 'toadette'].index(m.group(3))
    return (est, pj)

def fotogramas(nombre):
    t = open(os.path.join(SPR, nombre, nombre + '.yy'), encoding='utf8').read()
    fr = re.findall(r'"%Name":"([0-9a-f-]{36})","name":"\1","resourceType":"GMSpriteFrame"', t)
    out = []
    for f in fr:
        rutas = [os.path.join(SPR, nombre, f + '.png')] + glob.glob(os.path.join(SPR, nombre, 'layers', f, '*.png'))
        out.append(rutas)
    return out

def hsv(c):
    return colorsys.rgb_to_hsv(c[0] / 255, c[1] / 255, c[2] / 255)

# Papel de cada color: P principal (gorra y camiseta o peto), O peto, S piel, Z marrón (pelo/zapatos/camiseta
# en SMB), W blanco (Toad: gorro / pantalón), N negro de SMB3 (contorno y peto)
PALETAS = {
    (0, 0): {'P': [(247, 57, 16)], 'Z': [(140, 115, 24)], 'S': [(255, 183, 98)]},
    (0, 1): {'P': [(255, 255, 255)], 'Z': [(26, 145, 46)], 'S': [(255, 183, 98)]},
    (0, 2): {'P': [(80, 80, 255)], 'W': [(255, 255, 255)], 'S': [(255, 183, 98)]},
    (0, 3): {'P': [(255, 80, 200)], 'W': [(255, 255, 255)], 'S': [(255, 183, 98)]},
    (1, 0): {'P': [(247, 57, 16)], 'N': [(31, 31, 31)], 'S': [(255, 217, 178)]},
    (1, 1): {'P': [(33, 173, 16)], 'N': [(31, 31, 31)], 'S': [(255, 217, 178), (255, 198, 181)]},
    (1, 2): {'P': [(0, 126, 255)], 'S': [(255, 217, 178)]},
    (1, 3): {'P': [(255, 80, 200)], 'S': [(255, 217, 178)]},
    (2, 0): {'P': [(255, 64, 112), (176, 40, 96), (80, 0, 0), (248, 64, 112)],
             'O': [(32, 48, 136), (64, 128, 152), (128, 216, 200)],
             'S': [(255, 208, 192), (255, 112, 104), (248, 112, 104), (248, 208, 192)], 'Z': [(136, 88, 24)]},
    (2, 1): {'P': [(0, 80, 32), (0, 192, 88), (0, 255, 120), (0, 248, 120)],
             'O': [(56, 0, 120), (152, 104, 255), (112, 40, 255), (112, 40, 248)],
             'S': [(255, 208, 192), (255, 112, 104), (248, 112, 104), (248, 208, 192)], 'Z': [(136, 88, 24)]},
    (2, 2): {'P': [(30, 110, 255), (28, 67, 109), (30, 90, 200), (30, 70, 120), (194, 214, 255)],
             'S': [(255, 208, 192), (255, 112, 104), (248, 112, 104), (248, 208, 192)], 'Z': [(136, 88, 24)]},
    (2, 3): {'P': [(140, 10, 80), (255, 100, 180), (141, 3, 89), (230, 20, 110), (255, 99, 174), (235, 16, 106), (180, 10, 50), (230, 20, 90)],
             'S': [(255, 208, 192), (255, 112, 104), (248, 112, 104), (248, 208, 192)], 'Z': [(136, 88, 24)]},
}
TONO_PJ = [0.0, 0.333, 0.6, 0.92]   # NSMBU: tono del color principal (Toad: azul)

def papel(c, fam):
    est, pj = fam
    rgb = c[:3]
    if est < 3:
        for k, cols in PALETAS[fam].items():
            # (sin los 2 bits de la marca: así se puede volver a marcar un sprite ya marcado)
            if any(all(a >> 2 == b >> 2 for a, b in zip(rgb, q)) for q in cols): return k
        return None
    h, s, v = hsv(rgb)
    d = abs(h - TONO_PJ[pj]); d = min(d, 1 - d)
    # (el rojo de Mario está muy cerca de la piel y del marrón: tiene que ser rojo de verdad)
    if pj == 0 and d < 0.035 and s > 0.7 and v > 0.2: return 'P'
    if pj in (1, 3) and d < 0.07 and s > 0.45 and v > 0.2: return 'P'
    if pj == 2 and d < 0.08 and s > 0.35 and v > 0.2: return 'P'
    if pj != 2 and 0.5 < h < 0.72 and s > 0.3 and v > 0.12: return 'O'
    if 0.015 < h < 0.12 and 0.12 < s < 0.72 and v > 0.45 and not (s > 0.6 and v < 0.6): return 'S'
    if 0.02 < h < 0.13 and s > 0.4 and 0.12 < v <= 0.75: return 'Z'
    return None

def componentes(puntos):
    """Grupos de píxeles conectados (4 vecinos) de un conjunto"""
    res, vistos = [], set()
    for p in puntos:
        if p in vistos: continue
        cola, comp = deque([p]), []
        vistos.add(p)
        while cola:
            x, y = cola.popleft(); comp.append((x, y))
            for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if q in puntos and q not in vistos:
                    vistos.add(q); cola.append(q)
        res.append(comp)
    return res

def clasificar(im, fam, nombre=""):
    """{(x, y): grupo} de un fotograma"""
    est, pj = fam
    w, h = im.size
    px = im.load()
    op = {(x, y): px[x, y] for y in range(h) for x in range(w) if px[x, y][3] == 255}
    if not op: return {}
    pap = {p: papel(c, fam) for p, c in op.items()}
    ys = [p[1] for p in op]
    top, bot = min(ys), max(ys)
    H = bot - top + 1
    # La cara: el trozo de piel más alto
    piel = {p for p, k in pap.items() if k == 'S'}
    comps = sorted(componentes(piel), key=lambda c: min(q[1] for q in c))
    # Botones y emblema de la gorra: trocitos sueltos del color de la piel rodeados de ropa (no son piel)
    no_piel = set()
    for c in comps:
        if len(c) <= 4 and all(q in op and pap.get(q) != 'S' for (x0, y0) in c for q in ((x0 + 1, y0), (x0 - 1, y0), (x0, y0 + 1), (x0, y0 - 1)) if q not in c):
            no_piel |= set(c)
    comps = [c for c in comps if not (set(c) <= no_piel)]
    comps = [c for c in comps if len(c) >= 3] or comps
    # Toad en SMB3: la base del gorro es del color de la piel (el trozo que llega arriba del todo): no es piel
    gorro_piel = set()
    if pj >= 2 and est == 1 and comps and min(q[1] for q in comps[0]) <= top + 1:
        gorro_piel = set(comps[0]); comps = comps[1:]
    # (la cara: el trozo de piel más grande de los de arriba; las manos levantadas pueden estar más altas)
    arriba = [c for c in comps if min(q[1] for q in c) < top + 0.6 * H]
    if arriba:
        cara = max(arriba, key=len)
        cara_arriba = min(q[1] for q in cara); cara_abajo = max(q[1] for q in cara)
    else:
        cara_arriba = top + 0.2 * H; cara_abajo = top + 0.42 * H
    toad = pj >= 2
    g = {}
    # Zapatos marrones (o del color principal en SMB3): trozos que llegan abajo del todo
    def toca_abajo(comp): return max(q[1] for q in comp) >= bot - 1
    zap_z = set()
    for comp in componentes({p for p, k in pap.items() if k == 'Z'}):
        if toca_abajo(comp):
            zap_z |= {q for q in comp if q[1] >= top + 0.72 * H}
    for p, k in pap.items():
        x, y = p
        if k == 'S':
            if p not in gorro_piel and p not in no_piel: g[p] = PIEL
        elif k == 'P':
            if toad:
                if y < cara_arriba + 1: g[p] = GORRA
                elif est == 0 and y >= top + 0.88 * H: g[p] = ZAPA
                else: g[p] = PETO
            else:
                if y <= cara_abajo: g[p] = GORRA
                elif est == 1 and y >= top + 0.86 * H: g[p] = ZAPA
                elif est == 0: g[p] = PETO
                else: g[p] = CAMI
        elif k == 'O':
            g[p] = PETO
        elif k == 'Z':
            if p in zap_z: g[p] = ZAPA
            elif est == 0 and not toad and y > cara_abajo: g[p] = CAMI
        elif k == 'W':
            if y > cara_abajo: g[p] = PANT
        elif k == 'N':
            # SMB3: el negro de dentro (no el contorno) debajo de la cara es el peto
            if cara_abajo < y < top + 0.9 * H and all(q in op for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1))):
                g[p] = PETO
    if est == 0 and not toad and re.search('_(small|big|hen)_', nombre): smb_a_medida(g, op, pap, comps, top, bot, nombre)
    return g

def smb_a_medida(g, op, pap, comps, top, bot, nombre):
    """Mario y Luigi de SMB: el pelo, la camiseta y los zapatos son del mismo color, y también la gorra y el
    peto. La cabeza mide siempre lo mismo, así que se separan por la altura desde la gorra y por trozos"""
    P = [p for p, k in pap.items() if k == 'P']
    if not P: return
    filas = Counter(y for x, y in P)
    gorra = min(y for y, n in filas.items() if n >= 3)
    grande = '_big_' in nombre
    barbilla = gorra + (10 if grande else 6)
    entero = not re.search('drybones|shoe', nombre)   # en la bota y en el esqueleto no se ven los pies
    cuerpo = max(1, bot - barbilla)
    ox0, ox1 = min(q[0] for q in op), max(q[0] for q in op)
    for p in P: g[p] = GORRA if p[1] <= gorra + (5 if grande else 3) else PETO
    Z = {p for p, k in pap.items() if k == 'Z'}
    for q in Z: g.pop(q, None)
    for comp in componentes({p for p in Z if p[1] > barbilla}):
        xs = [q[0] for q in comp]; ys = [q[1] for q in comp]
        cy = sum(ys) / len(ys)
        bajo = cy > barbilla + 0.5 * cuerpo
        for q in comp: g[q] = CAMI
        if not entero: continue
        if bajo and len(comp) >= 4 and (max(ys) >= bot - 1 or max(xs) >= ox1 - 1 or min(xs) <= ox0 + 1):
            for q in comp: g[q] = ZAPA
        elif bajo and len(comp) <= 8:
            for q in comp: g[q] = PETO   # las arrugas del pantalón
        elif 'duck' not in nombre:
            for q in comp:
                if q[1] >= barbilla + 0.55 * cuerpo: g[q] = ZAPA
    # La manga del brazo levantado: lo marrón que hay debajo de la mano, a un lado de la cara
    if 'jump' not in nombre: return
    for c in comps:
        if len(c) < 4 or min(q[1] for q in c) > gorra: continue
        hx0, hx1 = min(q[0] for q in c), max(q[0] for q in c)
        for (x, y) in Z:
            if max(q[1] for q in c) - 1 <= y <= barbilla and hx0 - 1 <= x <= hx1 + 1 and x >= ox1 - (2 if grande else 3): g[(x, y)] = CAMI

def lista_sprites():
    out = []
    for n in sorted(os.listdir(SPR)):
        f = familia(n)
        if f is None or not os.path.exists(os.path.join(SPR, n, n + '.yy')): continue
        if (f[0], f[1]) not in PALETAS and f[0] < 3: continue
        out.append((n, f))
    return out

def referencias(sprites):
    """Brillo normal de cada grupo en cada familia (el más común), para el tono"""
    cnt = {}
    for n, fam in sprites:
        if not re.search(r'_(big|small)?_?(idle|walk)$', n): continue
        for rutas in fotogramas(n)[:2]:
            im = Image.open(rutas[0]).convert('RGBA')
            for p, gr in clasificar(im, fam, n).items():
                v = round(max(im.getpixel(p)[:3]) / 255, 2)
                cnt.setdefault((fam, gr), Counter())[v] += 1
    return {k: c.most_common(1)[0][0] for k, c in cnt.items()}

def tono(v, ref):
    f = v / max(ref, 0.05)
    return min(range(8), key=lambda i: abs(TONOS[i] - f))

def marcar(im, fam, refs, nombre=""):
    g = clasificar(im, fam, nombre)
    px = im.load()
    w, h = im.size
    for y in range(h):
        for x in range(w):
            c = px[x, y]
            if c[3] != 255: continue
            gr = g.get((x, y), 0)
            t = 0
            if gr:
                t = tono(max(c[:3]) / 255, refs.get((fam, gr), max(c[:3]) / 255))
            cod = gr | (t << 3)
            r = (c[0] & ~3) | (cod & 3)
            gg = (c[1] & ~3) | ((cod >> 2) & 3)
            b = (c[2] & ~3) | ((cod >> 4) & 3)
            px[x, y] = (r, gg, b, 255)
    return im

def pintar_prueba(im, fam, refs, nombre=""):
    cols = {GORRA: (0, 200, 0), CAMI: (255, 230, 0), PETO: (40, 80, 255), ZAPA: (160, 0, 200), PIEL: (90, 50, 20), PANT: (0, 230, 230)}
    g = clasificar(im, fam, nombre)
    out = im.copy(); px = out.load()
    for p, gr in g.items():
        c = im.getpixel(p)
        f = TONOS[tono(max(c[:3]) / 255, refs.get((fam, gr), 1))]
        px[p] = tuple(min(255, int(v * f)) for v in cols[gr]) + (255,)
    return out

if __name__ == '__main__':
    sprites = lista_sprites()
    refs = referencias(sprites)
    if sys.argv[1] == 'vista':
        nombres = sys.argv[3].split(',') if len(sys.argv) > 3 else None
        filas = []
        for n, fam in sprites:
            if nombres is not None and not any(re.search(x, n) for x in nombres): continue
            ims = [Image.open(r[0]).convert('RGBA') for r in fotogramas(n)[:3]]
            filas.append([i for im in ims for i in (im, pintar_prueba(im, fam, refs, n))])
        S = 4
        todas = [i for f in filas for i in f]
        CW = max(i.width for i in todas) * S + 4; CH = max(i.height for i in todas) * S + 4
        por = 12
        hoja = Image.new('RGBA', (CW * por, CH * ((len(todas) + por - 1) // por)), (110, 170, 210, 255))
        for k, i in enumerate(todas):
            hoja.alpha_composite(i.resize((i.width * S, i.height * S), Image.NEAREST), ((k % por) * CW, (k // por) * CH))
        hoja.save(sys.argv[2])
        print(len(filas), 'sprites')
    elif sys.argv[1] == 'aplicar':
        # (con un tercer argumento, solo los sprites que coinciden: los demás ya están marcados y marcarlos
        # otra vez los estropearía, porque sus colores ya no son exactos)
        hechos = []
        solo = sys.argv[2] if len(sys.argv) > 2 else None
        for n, fam in sprites:
            hechos.append(n)
            if solo is not None and not re.search(solo, n): continue
            for rutas in fotogramas(n):
                base = Image.open(rutas[0]).convert('RGBA')
                g_im = marcar(base.copy(), fam, refs, n)
                for r in rutas:
                    im = Image.open(r).convert('RGBA')
                    if im.size != base.size: continue
                    g_im.save(r)
        lin = ['// Generado por tools/skin_marcar.py: sprites del personaje marcados para sh_skin', 'function skin_lista()', '{', '\treturn [']
        lin += ['\t\t"%s",' % n for n in hechos]
        lin += ['\t]', '}', '']
        d = os.path.join(RAIZ, 'scripts', 'scr_skin_lista')
        os.makedirs(d, exist_ok=True)
        open(os.path.join(d, 'scr_skin_lista.gml'), 'w', encoding='utf8', newline='\r\n').write('\n'.join(lin))
        print(len(hechos), 'sprites marcados')
