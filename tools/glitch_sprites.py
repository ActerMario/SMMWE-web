# Tema glitch: crea la versión glitch (sgl_<sprite>) de cada sprite de nivel (terreno, bloques, enemigos,
# objetos...; no los jugadores, la interfaz, las máscaras ni los de otros entornos), y escribe
# scripts/scr_glitch_lista con la lista. En el juego, glitch_sync cambia cada sprite por su versión
# glitch con sprite_assign al entrar en un nivel glitch (como hace 3D World con s3dw_).
#
# El aspecto: colores oscuros y saturados, el borde de cada gráfico en neón del color de al lado,
# blancos fríos y, en algunos sprites, una franja de píxeles desplazada con borde rosa/cian y algún
# píxel suelto (igual en todos los fotogramas del sprite).
#
# Uso: python tools/glitch_sprites.py            (solo los que faltan)
#      python tools/glitch_sprites.py --rehacer  (todos otra vez)
#      python tools/glitch_sprites.py --vista <png> <regex>  (hoja de prueba: original y glitch)
import sys, os, re, uuid, random, shutil, colorsys
import numpy as np
from PIL import Image

proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPR = os.path.join(proj, 'sprites')
ROSA = np.array([255, 70, 200], float) / 255
CIAN = np.array([60, 230, 255], float) / 255

OTROS = re.compile(r'underground|underwater|castle|ghost|airship|desert|snow|forest|autumn|_fall|beach|'
                   r'mountain|volcan|night|noche|lava|bosque|nieve|playa|desierto|fantasma|castillo|subterr|agua', re.I)
# Lo que no se toca: fondos, los propios glitch, la intro/logo y las letras (para que se pueda leer)
UI = re.compile(r'^(bg_|s3dw_bg|s3dl_|sgl_|spr_font|fnt|spr_logo|spr_title|spr_intro|spr_letra|spr_txt|Sprite\d)', re.I)
PJ = re.compile(r'mario|luigi|toad|link_|_link|cappy|mask', re.I)
# prefijos de interfaz (después de spr_ y del estilo)
UI_PREF = set('letter letters'.split())


def prefijo(s):
    s = re.sub(r'^(s3dw|snw)_', '', s)
    s = re.sub(r'^spr_(SMB3?_|SMB2_|NSMBU_)?', '', s)
    return s.split('_')[0]


def lista():
    sk = set(re.findall(r'"([^"]+)"', open(os.path.join(proj, 'scripts/scr_skin_lista/scr_skin_lista.gml'), encoding='utf8').read()))
    out = []
    for s in sorted(os.listdir(SPR)):
        base = re.sub(r'^(s3dw|snw)_', '', s)
        if s in sk or base in sk or OTROS.search(s) or UI.search(s) or PJ.search(s) or prefijo(s) in UI_PREF:
            continue
        if not os.path.exists(os.path.join(SPR, s, s + '.yy')):
            continue
        out.append(s)
    return out


def a_hsv(rgb):
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    mx = rgb.max(-1); mn = rgb.min(-1); d = mx - mn
    h = np.zeros_like(mx)
    m = d > 1e-6
    rr = m & (mx == r); gg = m & (mx == g) & ~rr; bb = m & ~rr & ~gg
    h[rr] = ((g - b)[rr] / d[rr]) % 6
    h[gg] = (b - r)[gg] / d[gg] + 2
    h[bb] = (r - g)[bb] / d[bb] + 4
    h = h / 6
    s = np.where(mx > 1e-6, d / np.maximum(mx, 1e-6), 0)
    return h, s, mx


def a_rgb(h, s, v):
    i = np.floor(h * 6).astype(int) % 6
    f = h * 6 - np.floor(h * 6)
    p = v * (1 - s); q = v * (1 - f * s); t = v * (1 - (1 - f) * s)
    r = np.choose(i, [v, q, p, p, t, v]); g = np.choose(i, [t, v, v, q, p, p]); b = np.choose(i, [p, p, t, v, v, q])
    return np.stack([r, g, b], -1)


def glitchear(im, rng_params):
    a = np.asarray(im.convert('RGBA')).astype(float) / 255
    rgb, al = a[..., :3], a[..., 3]
    H, W = al.shape
    op = al > 0
    h, s, v = a_hsv(rgb)
    color = s > 0.12
    # tonos hacia la paleta neón: rojos a magenta, verdes a verde neón
    hn = h.copy()
    hn = np.where((h < 0.04) | (h > 0.93), 0.93, hn)
    hn = np.where((h > 0.2) & (h < 0.47), 0.38, hn)
    # interior: bastante más oscuro y saturado; grises a azulado; blancos fríos
    h2 = np.where(color, hn, 0.63)
    s2 = np.where(color, np.minimum(1, s * 1.25 + 0.1), 0.45 * np.minimum(1, v * 2))
    v2 = 0.07 + 0.52 * v ** 1.35
    blanco = (v > 0.86) & (s < 0.16)
    h2 = np.where(blanco, 0.52, h2); s2 = np.where(blanco, 0.25, s2); v2 = np.where(blanco, 0.85, v2)
    # borde (todo lo que toca lo transparente): neón del color de al lado
    pad = np.pad(op, 1)
    toca = ~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:])
    borde = op & toca
    hh = np.where(op & color, hn, np.nan)
    for _ in range(4):
        p = np.pad(hh, 1, constant_values=np.nan)
        vec = np.stack([p[:-2, 1:-1], p[2:, 1:-1], p[1:-1, :-2], p[1:-1, 2:]])
        cand = np.nanmax(np.where(np.isnan(vec), -1, vec), 0)
        hh = np.where(np.isnan(hh) & (cand >= 0), cand, hh)
    hb = np.where(np.isnan(hh), 0.53, hh)
    h2 = np.where(borde, hb, h2); s2 = np.where(borde, 0.9, s2); v2 = np.where(borde, 1.0, v2)
    out = a_rgb(np.mod(h2, 1), np.clip(s2, 0, 1), np.clip(v2, 0, 1))
    # colores separados: el rojo un píxel a la izquierda y el azul uno a la derecha (dentro del gráfico)
    if W >= 8:
        rr = np.roll(out[..., 0], -1, axis=1); bb = np.roll(out[..., 2], 1, axis=1)
        okr = op & np.roll(op, -1, axis=1); okb = op & np.roll(op, 1, axis=1)
        out[..., 0] = np.where(okr, rr, out[..., 0]); out[..., 2] = np.where(okb, bb, out[..., 2])
    # líneas de escaneo
    out[1::2] *= 0.8
    # franjas desplazadas y píxeles sueltos (mismos en todos los fotogramas del sprite)
    if W >= 12 and H >= 12:
        for (fy, alto, d) in rng_params['franjas']:
            y0 = int(fy * H)
            for y in range(y0, min(H, y0 + alto)):
                fila = out[y].copy()
                mov = np.roll(fila, d, axis=0)
                ok = op[y] & np.roll(op[y], d)
                out[y][ok] = mov[ok]
                # borde de color en el lado hacia el que se mueve
                xs = np.where(op[y])[0]
                if len(xs):
                    x = xs[-1] if d > 0 else xs[0]
                    out[y, x] = ROSA if d > 0 else CIAN
        for (fx, fy, c) in rng_params['puntos']:
            x, y = int(fx * W), int(fy * H)
            if op[y, x]:
                out[y, x] = ROSA if c else CIAN
    res = np.concatenate([out, al[..., None]], -1)
    return Image.fromarray((np.clip(res, 0, 1) * 255 + 0.5).astype(np.uint8), 'RGBA')


def params(nombre):
    r = random.Random(nombre)
    n = r.choice([0, 1, 1, 2])
    return {'franjas': [(r.random(), r.choice([1, 1, 2]), r.choice([-3, -2, 2, 3])) for _ in range(n)],
            'puntos': [(r.random(), r.random(), r.random() < 0.5) for _ in range(r.randrange(0, 3))]}


def crear(s, rehacer):
    nuevo = 'sgl_' + s
    src = os.path.join(SPR, s); dst = os.path.join(SPR, nuevo)
    if os.path.exists(dst):
        if not rehacer:
            return False
        shutil.rmtree(dst)
    yy = open(os.path.join(src, s + '.yy'), encoding='utf8').read()
    ids = sorted(set(re.findall(r'[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}', yy)))
    m = {i: str(uuid.uuid4()) for i in ids}
    for i, n in m.items():
        yy = yy.replace(i, n)
    yy = yy.replace('"sprites/%s/%s.yy"' % (s, s), '"sprites/%s/%s.yy"' % (nuevo, nuevo)).replace('"%s"' % s, '"%s"' % nuevo)
    os.makedirs(dst)
    open(os.path.join(dst, nuevo + '.yy'), 'w', encoding='utf8').write(yy)
    pr = params(s)
    for raiz, _, fs in os.walk(src):
        rel = os.path.relpath(raiz, src)
        for f in fs:
            if not f.endswith('.png'):
                continue
            nrel = rel
            for i, n in m.items():
                nrel = nrel.replace(i, n)
            nf = f
            for i, n in m.items():
                nf = nf.replace(i, n)
            d = os.path.join(dst, nrel) if nrel != '.' else dst
            os.makedirs(d, exist_ok=True)
            glitchear(Image.open(os.path.join(raiz, f)), pr).save(os.path.join(d, nf), optimize=False)
    return True


def registrar(nombres):
    p = os.path.join(proj, 'SMM_WE.yyp')
    y = open(p, encoding='utf8', newline='').read()
    nl = '\r\n' if '\r\n' in y else '\n'
    for s in nombres:
        n = 'sgl_' + s
        if '"name":"%s"' % n in y:
            continue
        l = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (s, s, s)
        assert l in y, s
        y = y.replace(l, l + nl + '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (n, n, n), 1)
    open(p, 'w', encoding='utf8', newline='').write(y)


def escribir_lista(nombres):
    bases = [s for s in nombres if not s.startswith(('s3dw_', 'snw_'))]
    d = os.path.join(proj, 'scripts', 'scr_glitch_lista')
    os.makedirs(d, exist_ok=True)
    cuerpo = ',\n'.join('\t\t"%s"' % s for s in bases)
    open(os.path.join(d, 'scr_glitch_lista.gml'), 'w', encoding='utf8').write(
        '// Generado por tools/glitch_sprites.py: sprites con versión glitch (sgl_<nombre>; con 3D World,\n'
        '// sgl_s3dw_<nombre> si existe, y con Newer, sgl_snw_<nombre>)\nfunction glitch_lista() {\n\treturn [\n' + cuerpo + '\n\t]\n}\n')
    yy = os.path.join(d, 'scr_glitch_lista.yy')
    if not os.path.exists(yy):
        m = open(os.path.join(proj, 'scripts/scr_skin_lista/scr_skin_lista.yy'), encoding='utf8').read()
        open(yy, 'w', encoding='utf8').write(m.replace('scr_skin_lista', 'scr_glitch_lista'))
        p = os.path.join(proj, 'SMM_WE.yyp')
        y = open(p, encoding='utf8', newline='').read(); nl = '\r\n' if '\r\n' in y else '\n'
        l = '    {"id":{"name":"scr_skin_lista","path":"scripts/scr_skin_lista/scr_skin_lista.yy",},},'
        assert l in y
        y = y.replace(l, l + nl + '    {"id":{"name":"scr_glitch_lista","path":"scripts/scr_glitch_lista/scr_glitch_lista.yy",},},', 1)
        open(p, 'w', encoding='utf8', newline='').write(y)


if __name__ == '__main__':
    if '--vista' in sys.argv:
        i = sys.argv.index('--vista'); png, rx = sys.argv[i + 1], re.compile(sys.argv[i + 2])
        sel = [s for s in lista() if rx.search(s)][:60]
        celdas = []
        for s in sel:
            yy = open(os.path.join(SPR, s, s + '.yy'), encoding='utf8').read()
            f = re.search(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]{36})"', yy).group(1)
            im = Image.open(os.path.join(SPR, s, f + '.png')).convert('RGBA')
            k = max(1, min(4, 96 // max(im.size)))
            im = im.resize((im.width * k, im.height * k), Image.NEAREST)
            im.thumbnail((96, 96), Image.NEAREST)
            celdas.append((im, glitchear(im, params(s))))
        cw = 2 * 96 + 12; cols = 6
        hoja = Image.new('RGBA', (cw * cols, 100 * ((len(celdas) + cols - 1) // cols)), (200, 200, 200, 255))
        for k, (a, b) in enumerate(celdas):
            x, y = (k % cols) * cw, (k // cols) * 100
            hoja.alpha_composite(a, (x, y)); hoja.alpha_composite(b, (x + 98, y))
        hoja.resize((hoja.width * 2, hoja.height * 2), Image.NEAREST).save(png)
        print(len(celdas))
        sys.exit()
    rehacer = '--rehacer' in sys.argv
    l = lista()
    n = 0
    for k, s in enumerate(l):
        if crear(s, rehacer):
            n += 1
        if k % 200 == 0:
            print(k, '/', len(l), flush=True)
    registrar(l)
    escribir_lista(l)
    print('hechos', n, 'de', len(l))
