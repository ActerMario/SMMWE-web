# Dibuja el tema "glitch": las 5 capas del fondo (cielo con circuitos, dos capas de lluvia de código,
# montañas y colinas, todo repetible en horizontal) y los iconos del entorno para el editor y Online.
# Uso: python tools/tema_glitch.py <carpeta_salida>
import sys, os, random
import numpy as np
from PIL import Image

out = sys.argv[1]
os.makedirs(out, exist_ok=True)
W, H = 512, 432
R = random.Random(7)

ROSA = (255, 70, 200)
CIAN = (60, 230, 255)
VERDE = (60, 235, 120)


def guardar(a, n):
    Image.fromarray(a.astype(np.uint8), 'RGBA').save(os.path.join(out, n + '.png'))


def lienzo(opaco=False):
    a = np.zeros((H, W, 4), np.uint8)
    if opaco:
        a[..., 3] = 255
    return a


def px(a, x, y, c, al=255):
    if 0 <= y < a.shape[0]:
        x %= a.shape[1]
        a[y, x, :3] = c
        a[y, x, 3] = al


def rect(a, x0, y0, w, h, c, al=255):
    for y in range(y0, y0 + h):
        for x in range(x0, x0 + w):
            px(a, x, y, c, al)


# ---------- 0: cielo con circuitos ----------
def capa_cielo():
    a = lienzo(True)
    for y in range(H):
        t = min(1, y / 330)
        c = np.array([6, 8, 22]) * (1 - t) + np.array([20, 30, 66]) * t
        a[y, :, :3] = c
    # bandas horizontales oscuras muy suaves (como líneas de escaneo)
    for y in range(0, H, 4):
        a[y, :, :3] = (a[y, :, :3] * 0.9).astype(np.uint8)
    traza = (22, 52, 78)
    nodo = (46, 104, 128)
    # pistas del circuito: caminos con giros de 90 y 45 grados
    for _ in range(46):
        x, y = R.randrange(W), R.randrange(10, 250)
        d = R.choice([(1, 0), (-1, 0), (0, 1), (0, -1)])
        for paso in range(R.randrange(20, 90)):
            px(a, x, y, traza)
            if R.random() < 0.05:
                if d[0] != 0:
                    d = (d[0], R.choice([-1, 1]))
                else:
                    d = (R.choice([-1, 1]), d[1])
            elif R.random() < 0.05 and d[0] != 0 and d[1] != 0:
                d = (d[0], 0)
            x += d[0]; y += d[1]
            if not (0 <= y < 270):
                break
        rect(a, x - 1, y - 1, 3, 3, nodo)
    # chips
    for _ in range(7):
        w, h = R.randrange(10, 22), R.randrange(8, 14)
        x, y = R.randrange(W), R.randrange(16, 200)
        rect(a, x, y, w, h, (14, 26, 44))
        for i in range(w):
            px(a, x + i, y, traza); px(a, x + i, y + h - 1, traza)
        for j in range(h):
            px(a, x, y + j, traza); px(a, x + w - 1, y + j, traza)
        for i in range(2, w - 2, 3):
            px(a, x + i, y - 1, nodo); px(a, x + i, y + h, nodo)
    guardar(a, 'bg_glitch_0')


# ---------- 1 y 2: lluvia de código ----------
DIG = {
    '0': ['111', '101', '101', '101', '111'],
    '1': ['010', '110', '010', '010', '111'],
    'a': ['111', '001', '011', '010', '100'],
    'b': ['101', '101', '001', '010', '100'],
    'c': ['111', '010', '111', '010', '011'],
    'd': ['100', '111', '100', '100', '011'],
}


def capa_lluvia(nombre, paso_x, prob, col_fondo, col_cabeza, alfa, largo):
    a = lienzo()
    for x0 in range(0, W, paso_x):
        if R.random() > prob:
            continue
        x = x0 + R.randrange(0, max(1, paso_x - 3))
        n = H // 7
        # varios chorros por columna, con la cabeza (abajo) más brillante; se repite en vertical
        for _ in range(R.randrange(1, 3)):
            cab = R.randrange(n)
            lg = R.randrange(largo // 2, largo)
            for k in range(lg):
                fila = (cab - k) % n
                t = 1 - k / lg
                if k == 0:
                    c, al = col_cabeza, alfa
                else:
                    c = tuple(int(v * (0.35 + 0.65 * t)) for v in col_fondo)
                    al = int(alfa * (0.3 + 0.7 * t))
                g = DIG[R.choice(list(DIG))]
                for j in range(5):
                    for i in range(3):
                        if g[j][i] == '1':
                            px(a, x + i, fila * 7 + j, c, al)
    guardar(a, nombre)


# ---------- 3: montañas ----------
def perfil(base, alto, picos, sem):
    r = random.Random(sem)
    xs = sorted(r.sample(range(W), picos))
    hs = [base - r.randrange(alto // 3, alto) for _ in xs]
    # valles entre picos
    yv = np.zeros(W)
    for x in range(W):
        m = H
        for px_, h in zip(xs, hs):
            dx = min(abs(x - px_), W - abs(x - px_))
            m = min(m, h + dx * 1.0)
        yv[x] = min(m, base)
    return yv, list(zip(xs, hs))


def capa_montanas():
    a = lienzo()
    yv, picos = perfil(400, 150, 7, 3)
    for x in range(W):
        top = int(yv[x])
        # cara iluminada a la izquierda de cada pico, oscura a la derecha
        izq = False
        best = None
        for px_, h in picos:
            dx = (x - px_ + W // 2) % W - W // 2
            v = h + abs(dx)
            if best is None or v < best[0]:
                best = (v, dx)
        izq = best[1] < 0
        for y in range(top, H):
            c = (38, 62, 124) if izq else (24, 38, 84)
            # franjas horizontales de "roca"
            if (y - top) % 18 == 0 and y > top:
                c = tuple(int(v * 0.8) for v in c)
            px(a, x, y, c)
        px(a, x, top, (70, 110, 190) if izq else (44, 66, 130))
    # glitch: rebanadas desplazadas con borde rosa/cian
    for _ in range(14):
        y0 = R.randrange(250, 420); h = R.randrange(1, 4); d = R.choice([-4, -3, 3, 4])
        fila = a[y0:y0 + h].copy()
        a[y0:y0 + h] = np.roll(fila, d, axis=1)
        for yy in range(y0, min(H, y0 + h)):
            for x in range(W):
                if a[yy, x, 3] and not a[yy, (x - 1) % W, 3]:
                    px(a, x, yy, ROSA if d > 0 else CIAN)
    for _ in range(40):
        x, y = R.randrange(W), R.randrange(260, 430)
        if a[y, x, 3]:
            rect(a, x, y, R.randrange(1, 4), 1, R.choice([ROSA, CIAN]))
    guardar(a, 'bg_glitch_3')


# ---------- 4: colinas cercanas con bloques rotos ----------
def capa_colinas():
    a = lienzo()
    fase = R.random() * 6.28
    for x in range(W):
        t = x / W * 2 * np.pi
        top = int(372 + 16 * np.sin(t * 3 + fase) + 8 * np.sin(t * 7 + 1.3))
        for y in range(top, H):
            px(a, x, y, (12, 18, 42))
        px(a, x, top, CIAN, 255)
        if (x // 3) % 5 == 0:
            px(a, x, top + 1, (30, 120, 150))
    # puntitos de neón dentro
    for _ in range(120):
        x, y = R.randrange(W), R.randrange(385, 430)
        if a[y, x, 3]:
            px(a, x, y, R.choice([ROSA, CIAN, (90, 60, 160)]))
    # bloques "rotos" flotando (como píxeles sueltos)
    for _ in range(9):
        x, y = R.randrange(W), R.randrange(200, 340)
        s = R.choice([3, 4, 6])
        for j in range(s):
            for i in range(s):
                if R.random() < 0.7:
                    px(a, x + i, y + j, R.choice([ROSA, CIAN, (120, 90, 220)]), 200)
    guardar(a, 'bg_glitch_4')


# ---------- iconos ----------
def icono(w, h, sem):
    r = random.Random(sem)
    a = np.zeros((h, w, 4), np.uint8); a[..., 3] = 255
    for y in range(h):
        t = y / max(1, h - 1)
        a[y, :, :3] = np.array([8, 10, 28]) * (1 - t) + np.array([22, 32, 72]) * t
    # lluvia
    for x in range(1, w, 3):
        if r.random() < 0.6:
            y0 = r.randrange(h)
            for k in range(r.randrange(2, max(3, h // 2))):
                y = (y0 - k) % h
                v = 1 - k / 6
                if v > 0:
                    a[y, x, :3] = (int(30 + 30 * v), int(120 + 115 * v), int(60 + 60 * v))
    # montaña
    for x in range(w):
        for cx, alto in ((w * 0.3, h * 0.55), (w * 0.75, h * 0.42)):
            top = int(h - alto + abs(x - cx) * (alto / (w * 0.35)))
            for y in range(max(0, top), h):
                a[y, x, :3] = (38, 62, 124) if x < cx else (24, 38, 84)
    # franja glitch
    y0 = int(h * 0.55)
    a[y0:y0 + max(1, h // 10)] = np.roll(a[y0:y0 + max(1, h // 10)], max(1, w // 12), axis=1)
    a[y0, :w // 3, :3] = ROSA
    a[min(h - 1, y0 + max(1, h // 10)), w // 2:, :3] = CIAN
    return a


capa_cielo()
capa_lluvia('bg_glitch_1', 8, 0.75, (20, 110, 55), (60, 170, 90), 150, 22)
capa_lluvia('bg_glitch_2', 20, 0.6, (40, 200, 100), (200, 255, 210), 230, 14)
capa_montanas()
capa_colinas()
for n, (w, h) in {'ico_cards_entorno': (37, 19), 'ico_card_bgs': (17, 17), 'ico_nm_card_image': (74, 38)}.items():
    Image.fromarray(icono(w, h, w), 'RGBA').save(os.path.join(out, n + '.png'))
print('ok')
