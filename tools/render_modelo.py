"""Renderizador por software de un .dae (Collada) con textura y color de vértice.
uso: python render_dae.py <dir_modelo> <salida.png> yaw pitch roll tam [escala_super]
"""
import sys, math, os
import xml.etree.ElementTree as E
import numpy as np
from PIL import Image

NS = '{http://www.collada.org/2005/11/COLLADASchema}'

def cargar(dirm):
    dae = [f for f in os.listdir(dirm) if f.endswith('.dae')][0]
    r = E.parse(os.path.join(dirm, dae)).getroot()
    tex = np.asarray(Image.open(os.path.join(dirm, [f for f in os.listdir(dirm) if f.endswith('_Alb.png')][0])).convert('RGBA'), dtype=np.float32) / 255
    mallas = []
    for g in r.iter(NS + 'geometry'):
        src = {}
        for s in g.iter(NS + 'source'):
            fa = s.find(NS + 'float_array')
            acc = s.find('.//' + NS + 'accessor')
            st = int(acc.get('stride'))
            src['#' + s.get('id')] = np.array(fa.text.split(), dtype=np.float32).reshape(-1, st)
        verts = g.find('.//' + NS + 'vertices')
        vid = '#' + verts.get('id')
        vpos = verts.find(NS + 'input').get('source')
        for tr in g.iter(NS + 'triangles'):
            ins = tr.findall(NS + 'input')
            n = len(ins)
            p = np.array(tr.find(NS + 'p').text.split(), dtype=np.int64).reshape(-1, n)
            m = {}
            for i in ins:
                s = i.get('source')
                if s == vid: s = vpos
                m[i.get('semantic')] = src[s][p[:, int(i.get('offset'))]]
            mallas.append(m)
    return mallas, tex

ESPEJO = False   # True: la textura se repite reflejada (la campana)
def _rep(k):
    if not ESPEJO: return k % 1
    k = k % 2
    return np.where(k < 1, k, 2 - k)

def rot(yaw, pitch, roll):
    y, p, r = map(math.radians, (yaw, pitch, roll))
    Ry = np.array([[math.cos(y), 0, math.sin(y)], [0, 1, 0], [-math.sin(y), 0, math.cos(y)]])
    Rx = np.array([[1, 0, 0], [0, math.cos(p), -math.sin(p)], [0, math.sin(p), math.cos(p)]])
    Rz = np.array([[math.cos(r), -math.sin(r), 0], [math.sin(r), math.cos(r), 0], [0, 0, 1]])
    return Rz @ Rx @ Ry

def render(mallas, tex, R, tam, sup=8, margen=0.04):
    allp = np.concatenate([m['VERTEX'] for m in mallas]) @ R.T
    lo, hi = allp[:, :2].min(0), allp[:, :2].max(0)
    ext = (hi - lo).max() * (1 + 2 * margen)
    c = (lo + hi) / 2
    S = tam * sup
    img = np.zeros((S, S, 4), np.float32)
    zb = np.full((S, S), -1e9, np.float32)
    L = np.array([-0.4, 0.6, 0.7]); L /= np.linalg.norm(L)
    th, tw = tex.shape[:2]
    for m in mallas:
        P = m['VERTEX'] @ R.T
        N = m['NORMAL'] @ R.T
        sx = (P[:, 0] - c[0]) / ext * S + S / 2
        sy = S / 2 - (P[:, 1] - c[1]) / ext * S
        z = P[:, 2]
        for t in range(0, len(P), 3):
            xs, ys, zs = sx[t:t+3], sy[t:t+3], z[t:t+3]
            x0, x1 = int(max(0, math.floor(xs.min()))), int(min(S - 1, math.ceil(xs.max())))
            y0, y1 = int(max(0, math.floor(ys.min()))), int(min(S - 1, math.ceil(ys.max())))
            if x1 < x0 or y1 < y0: continue
            den = (ys[1] - ys[2]) * (xs[0] - xs[2]) + (xs[2] - xs[1]) * (ys[0] - ys[2])
            if abs(den) < 1e-9: continue
            gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + .5, np.arange(y0, y1 + 1) + .5)
            a = ((ys[1] - ys[2]) * (gx - xs[2]) + (xs[2] - xs[1]) * (gy - ys[2])) / den
            b = ((ys[2] - ys[0]) * (gx - xs[2]) + (xs[0] - xs[2]) * (gy - ys[2])) / den
            cc = 1 - a - b
            ins = (a >= 0) & (b >= 0) & (cc >= 0)
            if not ins.any(): continue
            zz = a * zs[0] + b * zs[1] + cc * zs[2]
            sub = zb[y0:y1+1, x0:x1+1]
            ok = ins & (zz > sub)
            if not ok.any(): continue
            n = a[..., None] * N[t] + b[..., None] * N[t+1] + cc[..., None] * N[t+2]
            n /= np.linalg.norm(n, axis=-1, keepdims=True) + 1e-9
            dif = np.clip(n @ L, 0, 1)
            luz = 0.55 + 0.6 * dif
            if 'TEXCOORD' in m:
                uv = m['TEXCOORD'][t:t+3]
                u = a * uv[0, 0] + b * uv[1, 0] + cc * uv[2, 0]
                v = a * uv[0, 1] + b * uv[1, 1] + cc * uv[2, 1]
                tx = np.clip(_rep(u) * tw, 0, tw - 1).astype(int)
                ty = np.clip(_rep(1 - v) * th, 0, th - 1).astype(int)
                col = tex[ty, tx, :3]
            else:
                cl = m['COLOR'][t:t+3][:, :3]
                col = a[..., None] * cl[0] + b[..., None] * cl[1] + cc[..., None] * cl[2]
            spec = np.clip(n @ (L + np.array([0, 0, 1])) / np.linalg.norm(L + np.array([0, 0, 1])), 0, 1) ** 20 * 0.35
            rgb = np.clip(col * luz[..., None] + spec[..., None], 0, 1)
            sub[ok] = zz[ok]
            blk = img[y0:y1+1, x0:x1+1]
            blk[ok, :3] = rgb[ok]
            blk[ok, 3] = 1
    a = img.reshape(tam, sup, tam, sup, 4)
    alpha = a[..., 3].mean((1, 3))
    rgb = (a[..., :3] * a[..., 3:4]).sum((1, 3)) / np.maximum(a[..., 3].sum((1, 3)), 1e-6)[..., None]
    out = np.dstack([rgb, (alpha > 0.4).astype(np.float32)])
    return Image.fromarray((out * 255).astype(np.uint8), 'RGBA')

def render_pixel(mallas, tex, R, tam, ss=8, margen=0.0, borde=0.84):
    """como render, pero sin suavizado: borde duro y en cada píxel un solo color (el del grupo que más ocupa)"""
    b = np.asarray(render(mallas, tex, R, tam * ss, 1, margen)).astype(float)
    b = b.reshape(tam, ss, tam, ss, 4).transpose(0, 2, 1, 3, 4).reshape(tam, tam, ss * ss, 4)
    m = b[..., 3] > 0; c = m.mean(2) >= .5; o = np.zeros((tam, tam, 4), np.uint8)
    yy, xx = np.mgrid[:ss, :ss]
    w = np.exp(-(((yy - (ss - 1) / 2) ** 2 + (xx - (ss - 1) / 2) ** 2) / (ss * .45) ** 2)).ravel()
    P = np.pad(c, 1); sombra = ~P[2:, 1:-1] | ~P[1:-1, 2:]
    for y, x in np.argwhere(c):
        k = m[y, x]; p = b[y, x][k][:, :3]; q = w[k]
        d = np.abs(p[:, None] - p[None]).sum(-1)
        z = d[(np.exp(-(d / 60) ** 2) * q[None]).sum(1).argmax()] < 70
        o[y, x] = [*((p[z] * q[z][:, None]).sum(0) / q[z].sum() * (borde if sombra[y, x] else 1)), 255]
    return Image.fromarray(o, 'RGBA')

if __name__ == '__main__':
    d, out, yaw, pitch, roll, tam = sys.argv[1:7]
    mallas, tex = cargar(d)
    im = render(mallas, tex, rot(float(yaw), float(pitch), float(roll)), int(tam))
    im.save(out)
    print(out, im.getbbox())
