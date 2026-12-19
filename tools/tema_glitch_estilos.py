# Fondos del tema glitch para SMB1, SMB3, NSMBU y 3D World (el de SMW lo hace tema_glitch.py).
# Cada estilo, 5 capas (0 cielo, 1 y 2 lluvia de código, 3 montañas, 4 colinas), repetibles en horizontal:
#   SMB1: pocos colores de NES, planos, sin degradados ni transparencias; colinas redondas de SMB1
#   SMB3: contornos negros, montañas en columnas redondeadas con rayas, cielo morado
#   NSMBU: degradados suaves, brillo alrededor del neón, lluvia con estela
#   3D World: horizonte synthwave con rejilla en perspectiva y bloques cúbicos flotando
# Uso: python tools/tema_glitch_estilos.py <carpeta_salida>   (escribe bg_glitch_<estilo>_<n>.png)
import sys, os, random
import numpy as np
from PIL import Image, ImageFilter

out = sys.argv[1]
os.makedirs(out, exist_ok=True)
H = 432

DIG = {
    '0': ['111', '101', '101', '101', '111'], '1': ['010', '110', '010', '010', '111'],
    'a': ['111', '001', '011', '010', '100'], 'b': ['101', '101', '001', '010', '100'],
    'c': ['111', '010', '111', '010', '011'], 'd': ['100', '111', '100', '100', '011'],
}


def lienzo(W, opaco=False, col=(0, 0, 0)):
    a = np.zeros((H, W, 4), np.uint8)
    if opaco:
        a[..., :3] = col; a[..., 3] = 255
    return a


def px(a, x, y, c, al=255):
    if 0 <= y < a.shape[0]:
        x %= a.shape[1]
        a[y, x, :3] = c[:3]; a[y, x, 3] = al


def rect(a, x0, y0, w, h, c, al=255):
    for y in range(y0, y0 + h):
        for x in range(x0, x0 + w):
            px(a, x, y, c, al)


def guardar(a, n):
    Image.fromarray(a.astype(np.uint8), 'RGBA').save(os.path.join(out, n + '.png'))


def degradado(a, arriba, abajo, hasta):
    for y in range(H):
        t = min(1, y / hasta)
        a[y, :, :3] = np.array(arriba) * (1 - t) + np.array(abajo) * t


def circuitos(a, R, traza, nodo, n, ymax, paso=1):
    W = a.shape[1]
    for _ in range(n):
        x, y = R.randrange(W), R.randrange(10, ymax)
        d = R.choice([(1, 0), (-1, 0), (0, 1), (0, -1)])
        for _ in range(R.randrange(20, 90)):
            px(a, x, y, traza)
            if R.random() < 0.06:
                d = (0, R.choice([-1, 1])) if d[0] != 0 else (R.choice([-1, 1]), 0)
            x += d[0] * paso; y += d[1] * paso
            if not (0 <= y < ymax + 20):
                break
        rect(a, x - 1, y - 1, 3, 3, nodo)


def lluvia(W, R, paso_x, prob, colores, largo, alfa_fija=None, estela=True, glifo=1):
    """colores: lista de la cabeza a la cola"""
    a = lienzo(W)
    n = H // (6 * glifo + 1)
    for x0 in range(0, W, paso_x):
        if R.random() > prob:
            continue
        x = x0 + R.randrange(0, max(1, paso_x - 3 * glifo))
        for _ in range(R.randrange(1, 3)):
            cab = R.randrange(n); lg = R.randrange(largo // 2, largo)
            for k in range(lg):
                fila = (cab - k) % n
                t = k / lg
                c = colores[min(len(colores) - 1, int(t * len(colores)))]
                al = alfa_fija if alfa_fija is not None else int(255 * (1 - 0.75 * t))
                g = DIG[R.choice(list(DIG))]
                for j in range(5):
                    for i in range(3):
                        if g[j][i] == '1':
                            for gy in range(glifo):
                                for gx in range(glifo):
                                    px(a, x + i * glifo + gx, fila * (6 * glifo + 1) + j * glifo + gy, c, al)
    return a


def resplandor(a, radio, fuerza):
    """brillo suave alrededor de lo opaco (para NSMBU / 3D World)"""
    im = Image.fromarray(a, 'RGBA')
    b = np.asarray(im.filter(ImageFilter.GaussianBlur(radio))).astype(float)
    base = a.astype(float)
    al = base[..., 3:4] / 255
    halo = b[..., 3:4] / 255 * fuerza
    rgb = base[..., :3] * al + b[..., :3] * (1 - al)
    alpha = np.maximum(base[..., 3:4], np.minimum(255, halo * 255))
    return np.concatenate([rgb, alpha], -1).clip(0, 255).astype(np.uint8)


def glitch_cortes(a, R, n, ymin, ymax, c1, c2, dmax=4):
    W = a.shape[1]
    for _ in range(n):
        y0 = R.randrange(ymin, ymax); h = R.randrange(1, 4); d = R.choice([-dmax, -2, 2, dmax])
        a[y0:y0 + h] = np.roll(a[y0:y0 + h].copy(), d, axis=1)
        for yy in range(y0, min(H, y0 + h)):
            for x in range(W):
                if a[yy, x, 3] and not a[yy, (x - 1) % W, 3]:
                    px(a, x, yy, c1 if d > 0 else c2)


# ======================= SMB1 (NES) =======================
def smb1():
    W = 512; R = random.Random(11)
    NEGRO = (0, 0, 0); AZUL_OSC = (0, 0, 168); AZUL = (32, 56, 236); CIAN = (0, 232, 216)
    VERDE = (0, 168, 0); VERDE_OSC = (0, 88, 0); MAGENTA = (228, 0, 88); TRAZA = (0, 64, 88)
    a = lienzo(W, True, NEGRO)
    circuitos(a, R, TRAZA, CIAN, 26, 230, paso=2)
    guardar(a, 'bg_glitch_smb1_0')
    guardar(lluvia(W, R, 16, 0.6, [VERDE, VERDE, VERDE_OSC, VERDE_OSC], 16, alfa_fija=255), 'bg_glitch_smb1_1')
    guardar(lluvia(W, R, 32, 0.45, [(184, 248, 24), VERDE, VERDE_OSC], 10, alfa_fija=255, glifo=2), 'bg_glitch_smb1_2')
    # colinas grandes redondas del SMB1 (en azul) con sus "manchitas"
    m = lienzo(W)
    for cx, r in ((80, 110), (300, 80), (430, 130)):
        for x in range(cx - r, cx + r):
            dx = (x - cx) / r
            top = int(H - 20 - r * 0.9 * np.sqrt(max(0, 1 - dx * dx)))
            for y in range(top, H):
                px(m, x, y, AZUL_OSC)
            px(m, x, top, CIAN); px(m, x, top + 1, CIAN)
        for k in range(5):
            ox, oy = R.randrange(-r // 2, r // 2), R.randrange(int(r * 0.2), int(r * 0.6))
            rect(m, cx + ox, H - 20 - oy, 2, 6, NEGRO); rect(m, cx + ox + 6, H - 20 - oy, 2, 6, NEGRO)
    glitch_cortes(m, R, 8, 250, 420, MAGENTA, CIAN)
    guardar(m, 'bg_glitch_smb1_3')
    c = lienzo(W)
    for x in range(W):
        top = 392 if (x // 48) % 3 else 384
        for y in range(top, H):
            px(c, x, y, NEGRO)
        px(c, x, top, MAGENTA if (x // 4) % 2 else CIAN)
    for _ in range(12):
        x, y = R.randrange(W), R.randrange(200, 360)
        rect(c, x - x % 4, y - y % 4, 4, 4, R.choice([MAGENTA, CIAN, AZUL]))
    guardar(c, 'bg_glitch_smb1_4')


# ======================= SMB3 =======================
def smb3():
    W = 512; R = random.Random(23)
    NEGRO = (0, 0, 0)
    a = lienzo(W, True)
    for y in range(H):
        a[y, :, :3] = (24, 8, 56) if y < 140 else ((40, 16, 88) if y < 280 else (56, 24, 112))
    # tablero de rejilla tenue (como los fondos de cuadros de SMB3)
    for y in range(0, H, 16):
        a[y, :, :3] = np.minimum(255, a[y, :, :3] + 18)
    for x in range(0, W, 16):
        a[:, x, :3] = np.minimum(255, a[:, x, :3] + 18)
    circuitos(a, R, (88, 48, 152), (248, 120, 248), 22, 240, paso=2)
    guardar(a, 'bg_glitch_smb3_0')
    guardar(lluvia(W, R, 12, 0.6, [(0, 216, 120), (0, 168, 88), (0, 104, 56)], 16, alfa_fija=255), 'bg_glitch_smb3_1')
    guardar(lluvia(W, R, 28, 0.5, [(200, 255, 216), (0, 232, 152), (0, 144, 88)], 10, alfa_fija=255, glifo=2), 'bg_glitch_smb3_2')
    # columnas redondeadas con rayas y contorno negro
    m = lienzo(W)
    x = 0
    while x < W:
        w = R.choice([32, 48, 64]); top = R.randrange(230, 330)
        cuerpo = R.choice([(32, 96, 200), (72, 56, 200), (24, 136, 184)])
        claro = tuple(min(255, v + 70) for v in cuerpo)
        for xx in range(x, min(W, x + w)):
            dx = (xx - x - w / 2) / (w / 2)
            t = top + int((1 - np.sqrt(max(0, 1 - dx * dx))) * 14)
            for y in range(t, H):
                col = cuerpo if ((y - t) // 8) % 2 else claro
                px(m, xx, y, col)
            px(m, xx, t, NEGRO); px(m, xx, t + 1, NEGRO)
        for y in range(top + 8, H):
            px(m, x, y, NEGRO); px(m, x + w - 1, y, NEGRO)
        x += w + R.choice([0, 8, 16])
    glitch_cortes(m, R, 10, 240, 420, (248, 56, 152), (0, 232, 216))
    guardar(m, 'bg_glitch_smb3_3')
    c = lienzo(W)
    for x in range(W):
        top = 376 + int(6 * np.sin(x / W * 2 * np.pi * 4))
        for y in range(top, H):
            px(c, x, y, (16, 8, 40) if (x // 8 + y // 8) % 2 else (24, 12, 56))
        px(c, x, top, NEGRO); px(c, x, top + 1, (248, 56, 152))
    guardar(c, 'bg_glitch_smb3_4')


# ======================= NSMBU (detallado) =======================
def nsmbu(nombre='nsmbu', semilla=31, tono=(0, 0, 0)):
    W = 768; R = random.Random(semilla)
    a = lienzo(W, True)
    degradado(a, np.array((4, 6, 20)) + tono, np.array((24, 40, 96)) + tono, 360)
    # estrellas/bokeh
    for _ in range(140):
        x, y = R.randrange(W), R.randrange(0, 300)
        v = R.randrange(60, 160)
        px(a, x, y, (v // 2, v, v + 40))
    c = lienzo(W)
    circuitos(c, R, (30, 90, 130), (90, 220, 255), 60, 280)
    c = resplandor(c, 2, 0.6)
    al = c[..., 3:4].astype(float) / 255
    a[..., :3] = (a[..., :3] * (1 - al * 0.8) + c[..., :3] * al * 0.8).astype(np.uint8)
    guardar(a, 'bg_glitch_%s_0' % nombre)
    l1 = lluvia(W, R, 7, 0.8, [(120, 255, 170), (40, 200, 110), (20, 120, 70), (10, 70, 40)], 26)
    guardar(resplandor(l1, 1.5, 0.35), 'bg_glitch_%s_1' % nombre)
    l2 = lluvia(W, R, 18, 0.6, [(230, 255, 240), (90, 255, 150), (40, 180, 100)], 16, glifo=2)
    guardar(resplandor(l2, 2.5, 0.5), 'bg_glitch_%s_2' % nombre)
    # montañas con degradado vertical y arista de neón con brillo
    m = lienzo(W)
    picos = [(R.randrange(W), R.randrange(220, 320)) for _ in range(9)]
    for x in range(W):
        top = H
        for px_, h in picos:
            dx = min(abs(x - px_), W - abs(x - px_))
            top = min(top, h + dx * 0.9)
        top = int(min(top, 400))
        for y in range(top, H):
            t = (y - top) / 160
            col = np.array((50, 80, 170)) * (1 - t) + np.array((14, 20, 50)) * t
            px(m, x, y, tuple(col.clip(0, 255).astype(int)))
        px(m, x, top, (120, 240, 255))
    glitch_cortes(m, R, 16, 230, 420, (255, 80, 210), (80, 240, 255), dmax=6)
    guardar(resplandor(m, 3, 0.5), 'bg_glitch_%s_3' % nombre)
    co = lienzo(W)
    for x in range(W):
        t = x / W * 2 * np.pi
        top = int(370 + 14 * np.sin(t * 4) + 6 * np.sin(t * 9 + 1))
        for y in range(top, H):
            k = (y - top) / 60
            px(co, x, y, tuple((np.array((20, 26, 60)) * (1 - k) + np.array((6, 8, 20)) * k).clip(0, 255).astype(int)))
        px(co, x, top, (255, 90, 220)); px(co, x, top + 1, (180, 60, 160))
    for _ in range(18):
        x, y = R.randrange(W), R.randrange(180, 340)
        s = R.choice([4, 6, 8])
        rect(co, x, y, s, s, R.choice([(255, 80, 210), (80, 240, 255), (150, 110, 255)]), 210)
    guardar(resplandor(co, 3, 0.55), 'bg_glitch_%s_4' % nombre)


# ======================= 3D World (synthwave) =======================
def mundo3d():
    W = 768; R = random.Random(47)
    a = lienzo(W, True)
    degradado(a, (10, 2, 30), (120, 20, 110), 300)
    # sol a rayas en el horizonte
    cx, cy, r = W // 2, 290, 70
    for y in range(cy - r, cy):
        if ((cy - y) // 6) % 3 == 0 and y > cy - 40:
            continue
        w = int(np.sqrt(max(0, r * r - (y - cy) ** 2)))
        t = (y - (cy - r)) / r
        col = np.array((255, 220, 90)) * (1 - t) + np.array((255, 70, 170)) * t
        for x in range(cx - w, cx + w):
            px(a, x, y, tuple(col.astype(int)))
    for _ in range(90):
        px(a, R.randrange(W), R.randrange(0, 200), (200, 180, 255))
    guardar(a, 'bg_glitch_3dw_0')
    l1 = lluvia(W, R, 8, 0.7, [(150, 255, 230), (60, 220, 200), (30, 130, 140)], 22)
    guardar(resplandor(l1, 1.5, 0.35), 'bg_glitch_3dw_1')
    # bloques cúbicos flotando (cara de arriba clara, lateral oscuro)
    b = lienzo(W)
    for _ in range(14):
        x, y, s = R.randrange(W), R.randrange(60, 250), R.choice([10, 14, 18])
        frente = R.choice([(90, 60, 200), (40, 140, 220), (200, 60, 160)])
        arriba = tuple(min(255, v + 80) for v in frente); lado = tuple(v // 2 for v in frente)
        rect(b, x, y, s, s, frente)
        for k in range(s // 3):
            for i in range(s):
                px(b, x + i + k, y - k - 1, arriba)
            for j in range(s):
                px(b, x + s + k, y + j - k, lado)
        for i in range(s):
            px(b, x + i, y + s - 1, (255, 255, 255))
    guardar(resplandor(b, 2, 0.5), 'bg_glitch_3dw_2')
    # montañas de polígonos (dos tonos) sobre el horizonte
    m = lienzo(W)
    picos = [(R.randrange(W), R.randrange(200, 280)) for _ in range(8)]
    for x in range(W):
        best = None
        for px_, h in picos:
            dx = (x - px_ + W // 2) % W - W // 2
            v = h + abs(dx) * 1.1
            if best is None or v < best[0]:
                best = (v, dx)
        top = int(min(best[0], 300))
        for y in range(top, 300):
            px(m, x, y, (60, 20, 120) if best[1] < 0 else (36, 10, 80))
        px(m, x, top, (255, 120, 230))
    glitch_cortes(m, R, 10, 210, 300, (255, 80, 210), (80, 240, 255), dmax=6)
    guardar(resplandor(m, 3, 0.45), 'bg_glitch_3dw_3')
    # suelo con rejilla en perspectiva
    g = lienzo(W)
    for y in range(300, H):
        t = (y - 300) / (H - 300)
        g[y, :, :3] = (np.array((30, 6, 50)) * (1 - t) + np.array((8, 2, 20)) * t).astype(np.uint8)
        g[y, :, 3] = 255
    yy = 300.0; paso = 3.0
    while yy < H:
        g[int(yy), :, :3] = (255, 60, 200)
        paso *= 1.35; yy += paso
    for k in range(-24, 25):
        x0 = W / 2 + k * 32
        for y in range(300, H):
            t = (y - 300) / (H - 300)
            x = int(W / 2 + (x0 - W / 2) * (0.15 + 2.2 * t))
            px(g, x, y, (255, 60, 200))
    guardar(resplandor(g, 2, 0.4), 'bg_glitch_3dw_4')


smb1()
smb3()
nsmbu()
mundo3d()
print('ok')
