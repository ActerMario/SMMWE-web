# Rueda de sonidos (modo Sonidos): genera ruedas, porciones, ruedecitas y botones de las 5 secciones
# a partir de la rueda de objetos de la 3.5.1 (spr_panel_circle, spr_header_icons*).
import re, os, sys, math, subprocess
from PIL import Image
T = sys.argv[1]; os.makedirs(T, exist_ok=True)
def f(n):
    t = open(f'sprites/{n}/{n}.yy', encoding='utf8').read()
    return [Image.open(f'sprites/{n}/{x}.png').convert('RGBA') for x in re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([^"]+)"', t)]
#      color fuerte      aro              raya             huecos
SEC = [((255, 194, 1), (250, 230, 171), (226, 184, 60), 6),      # Emociones
       ((247, 87, 45), (255, 212, 197), (214, 140, 118), 5),     # Sobresaltos
       ((143, 204, 0), (222, 242, 178), (150, 188, 90), 4),      # Reacciones
       ((206, 115, 214), (238, 206, 244), (186, 130, 196), 3),   # Animaciones
       ((79, 107, 209), (197, 210, 246), (120, 140, 204), 6)]    # Música
M = (89, 15, 16, 255)
IC = ['''
...#####...
..#.....#..
.#.......#.
#....#.#..#
#.........#
#..######.#
#..#..###.#
#..#...##.#
.#..####.#.
..#.....#..
...#####...''', '''
##...#####.
##..##...##
##.......##
##.......##
##......##.
##.....##..
##....##...
......##...
...........
##....##...
##....##...''', '''
####...####
###.....###
####...####
#.###.###.#
...#####...
....###....
....##.....
....##.....
....##.....
....##.....
....##.....''', '''
...#.......
...#.......
..###......
#######....
..###......
...#....#..
...#....#..
.......###.
......#####
.......###.
........#..''', '''
...#####...
..#######..
.##.#####..
####...####
###..#..###
###.###.###
###..#..###
####...####
.#####.##.#
..#######..
...#####...''']
IC[2] = '''
####...####
###.....###
####...####
#..#...#..#
...##.##...
....###....
....###....
....##.....
....##.....
....##.....
....##.....'''
IC[4] = '''
...#####...
..##.####..
.##.######.
##.#...####
####...####
###..#..###
####...####
####...#.##
.######.##.
..####.##..
...#####...'''
b = f('spr_panel_circle')[0]; W, H = b.size; ARO = b.getpixel((68, 3)); CEN = b.getpixel((45, 60))
teja = [(x, y) for y in range(8, 30) for x in range(57, 79) if b.getpixel((x, y)) == (255, 255, 255, 255)]
tc = [(x, y) for y in range(H) for x in range(W) if math.hypot(x - 67.5, y - 67.5) < 24 and b.getpixel((x, y)) == (255, 255, 255, 255)]
CX = CY = 67.5
def pos(k, n):   # centro del hueco k de n (0 arriba, en el sentido del reloj)
    a = 2 * math.pi * k / n
    return round(CX + 49.5 * math.sin(a) - .5) + .5, round(CY - 49.5 * math.cos(a) - .5) + .5
def tejas(p, k, n):
    x0, y0 = pos(k, n)
    for x, y in teja: p[int(x - 67.5 + x0), int(y - 18.5 + y0)] = (255, 255, 255, 255)
def mini(c, n):
    m = Image.new('RGBA', (70, 70)); q = m.load()
    osc = tuple(v // 2 for v in c)
    for y in range(70):
        for x in range(70):
            d = math.hypot(x - 34.5, y - 34.5)
            if d < 35: q[x, y] = (osc + (110,)) if d >= 34 else c + (100,)
    for i in range(n):
        a = 2 * math.pi * i / n; tx, ty = round(34.5 + 25 * math.sin(a) - 5.5), round(34.5 - 25 * math.cos(a) - 5.5)
        for y in range(12):
            for x in range(12):
                e = min(x, 11 - x) + min(y, 11 - y)
                if e >= 2: q[tx + x, ty + y] = tuple((v + 255 * 2) // 3 for v in c) + (165,)
    return m
ruedas, porc, minis, cab, act = [], [], [], [], []
# páginas: (sección, huecos), como en el vídeo de la versión nueva; Emociones, Sobresaltos y Música tienen dos
PAGS = [(0, 5), (0, 5), (1, 6), (1, 5), (2, 6), (3, 9), (4, 5), (4, 6)]
hi, ha = f('spr_header_icons')[0], f('spr_header_icons_activated')[0]
# El botón mide 22 (par): el disco, de 11, nunca queda centrado; con la fila y la columna
# del medio repetidas mide 12 y sí. La cara
# lleva el borde de 12 y los ojos y la boca sin estirar
IC[0] = '''
...######...
..#......#..
.#........#.
#.....#.#..#
#..........#
#...######.#
#...#..###.#
#...#...##.#
#....####..#
.#........#.
..#......#..
...######...'''
for k in (4,):
    l = [q[:6] + q[5:] for q in IC[k].split()]; IC[k] = '\n'.join(l[:6] + l[5:])
def icono(im, col, k):
    im = im.copy(); p = im.load(); xs = [(x, y) for y in range(im.height) for x in range(im.width) if p[x, y][:3] == M[:3]]
    x0 = min(x for x, _ in xs); y0 = min(y for _, y in xs); x1 = max(x for x, _ in xs); y1 = max(y for _, y in xs)
    for y in range(im.height):
        for x in range(im.width):
            if p[x, y][3] == 255: p[x, y] = col + (255,)
    ox, oy = (x0 + x1 + 1) // 2 - 5, (y0 + y1 + 1) // 2 - 5
    if k in (0, 4):
        oy = (im.height - 12) // 2
        if im.width == im.height: ox = oy
    for j, l in enumerate(IC[k].split()):
        for i, c in enumerate(l):
            if c == '#': p[ox + i, oy + j] = M
    return im
for k, (c, aro, raya, _) in enumerate(SEC): cab.append(icono(hi, c, k)); act.append(icono(ha, c, k))
for k, n in PAGS:
    c, aro, raya, _ = SEC[k]
    o = b.copy(); p = o.load(); r = {}
    for y in range(H):
        for x in range(W):
            if p[x, y][3] == 255:
                d = math.hypot(x - CX, y - CY); r[x, y] = d
                p[x, y] = (c if d < 27 else aro) + (255,)
    cen = [q for q in r if b.getpixel(q) == CEN]
    for i in range(n):
        a = 2 * math.pi * (i + .5) / n; d = 28
        while d < 66:
            if int(d) % 4 < 2:
                q = (int(round(CX + d * math.sin(a))), int(round(CY - d * math.cos(a))))
                if q in r and r[q] >= 27: p[q] = raya + (255,)
            d += .5
    for q in cen: p[q] = c + (255,)
    for q in tc: p[q] = (255, 255, 255, 255)
    for i in range(n): tejas(p, i, n)
    ruedas.append(o)
    for i in range(n):
        s = Image.new('RGBA', (W, H)); q = s.load()
        for (x, y), d in r.items():
            if d < 27 or (x, y) in cen: continue
            a = (math.atan2(x - CX, CY - y) - 2 * math.pi * i / n + math.pi) % (2 * math.pi) - math.pi
            if abs(a) <= math.pi / n: q[x, y] = c + (255,)
        tejas(q, i, n); porc.append(s)
    minis.append(mini(c, n))
def guarda(n, xo, yo, ims):
    if '--solo' in sys.argv and n not in sys.argv: return   # --crear --solo <sprite>...
    ps = []
    for i, im in enumerate(ims): ps.append(f'{T}/{n}_{i}.png'); im.save(ps[-1])
    subprocess.check_call([sys.executable, 'tools/crear_sprite.py', n, str(xo), str(yo)] + ps)
if '--crear' in sys.argv:
    guarda('spr_rueda_sonidos', 68, 69, ruedas); guarda('spr_rueda_sonidos_porcion', 68, 69, porc)
    guarda('spr_rueda_sonidos_mini', 35, 35, minis)
    # circulitos de la rueda de objetos: uno por página, con los huecos y el color de la suya
    cy, mo, ve, am = (18, 212, 237), (217, 80, 226), (110, 250, 32), (242, 239, 8)
    guarda('spr_rueda_mini', 21, 20, [mini(*q) for q in [(cy, 8), (cy, 8), (mo, 10), (ve, 7), (ve, 8), (ve, 8), (ve, 7), (ve, 7), (ve, 7), (am, 7), (am, 8), (am, 7), (am, 7), (am, 7)]])
    guarda('spr_rueda_sonidos_boton', 0, 0, cab); guarda('spr_rueda_sonidos_cabecera', 0, 0, act)
v = Image.new('RGBA', (8 * 150, 230), (160, 176, 170, 255))
for k in range(8): v.alpha_composite(ruedas[k], (k * 150 + 5, 5)); v.alpha_composite(minis[k], (k * 150 + 5, 150))
v.resize((v.width * 3 // 2, v.height * 3 // 2), 0).save(T + '/vista.png')
