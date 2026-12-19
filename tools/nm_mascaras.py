# Máscaras para personalizar al personaje en Niveles Mundiales (pantalla del creador): en blanco,
# para teñirlas con el color elegido. Sobre los sprites grandes de SMB (spr_SMB_*_big_idle, 32x32,
# origen 16,0).
#  - spr_nm_piel: la piel, un fotograma por personaje (Mario, Luigi, Toad, Toadette)
#  - spr_nm_ropa: fotograma prenda * 4 + personaje; prendas: 0 gorra, 1 camiseta, 2 chaleco/peto,
#    3 pantalón, 4 zapatos
import re, os, subprocess, sys
from PIL import Image
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
tmp = os.path.join(proj, 'tools', 'recursos', 'nm_mascaras'); os.makedirs(tmp, exist_ok=True)
PIEL = (255, 183, 98)
ROJO, MARRON, VERDE, BLANCO, AZUL, ROSA = (247, 57, 16), (140, 115, 24), (26, 145, 46), (255, 255, 255), (80, 80, 255), (255, 80, 200)
# por personaje: lista de prendas, cada una [(color, fila0, fila1, x0, x1), ...]
PRENDAS = {
    'mario':    [[(ROJO, 0, 3, 0, 31)], [(MARRON, 11, 19, 0, 31)], [(ROJO, 11, 20, 0, 31)], [(ROJO, 21, 27, 0, 31)], [(MARRON, 28, 31, 0, 31)]],
    'luigi':    [[(BLANCO, 0, 3, 0, 31)], [(VERDE, 11, 19, 0, 31)], [(BLANCO, 11, 20, 0, 31)], [(BLANCO, 21, 27, 0, 31)], [(VERDE, 28, 31, 0, 31)]],
    'toad':     [[(AZUL, 3, 13, 0, 31)], [(BLANCO, 15, 23, 0, 31)], [(AZUL, 15, 23, 0, 31)], [(BLANCO, 24, 28, 0, 31)], [(AZUL, 28, 31, 0, 31)]],
    'toadette': [[(ROSA, 3, 13, 9, 31)], [(BLANCO, 14, 23, 9, 23)], [(ROSA, 14, 26, 9, 23)], [(BLANCO, 27, 28, 0, 31)], [(ROSA, 28, 31, 0, 31)]],
}
PJS = ['mario', 'luigi', 'toad', 'toadette']
base = {}
for pj in PJS:
    s = 'spr_SMB_%s_big_idle' % pj
    t = open(os.path.join(proj, 'sprites', s, s + '.yy'), encoding='utf8').read()
    f = re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]+)"', t)[0]
    base[pj] = Image.open(os.path.join(proj, 'sprites', s, f + '.png')).convert('RGBA')
def mascara(im, reglas):
    m = Image.new('RGBA', im.size, (0, 0, 0, 0)); px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            p = px[x, y]
            if p[3] == 0: continue
            for col, y0, y1, x0, x1 in reglas:
                if p[:3] == col and y0 <= y <= y1 and x0 <= x <= x1: m.putpixel((x, y), (255, 255, 255, 255))
    return m
pieles, ropa = [], []
for pj in PJS:
    p = os.path.join(tmp, 'piel_%s.png' % pj); mascara(base[pj], [(PIEL, 0, 31, 0, 31)]).save(p); pieles.append(p)
for c in range(5):
    for pj in PJS:
        p = os.path.join(tmp, 'ropa_%d_%s.png' % (c, pj)); mascara(base[pj], PRENDAS[pj][c]).save(p); ropa.append(p)
cs = os.path.join(proj, 'tools', 'crear_sprite.py')
subprocess.check_call([sys.executable, cs, 'spr_nm_piel', '16', '0'] + pieles)
subprocess.check_call([sys.executable, cs, 'spr_nm_ropa', '16', '0'] + ropa)
# spr_nm_recorte: todo opaco menos el torso (camiseta y peto de cintura para arriba); se resta encima de
# los accesorios para que lo que se sale de la camiseta no se vea
recs = []
for pj in PJS:
    m = mascara(base[pj], PRENDAS[pj][1] + PRENDAS[pj][2])
    r = Image.new('RGBA', (32, 32), (255, 255, 255, 255))
    for y in range(32):
        for x in range(32):
            if m.getpixel((x, y))[3] > 0: r.putpixel((x, y), (0, 0, 0, 0))
    p = os.path.join(tmp, 'recorte_%s.png' % pj); r.save(p); recs.append(p)
subprocess.check_call([sys.executable, cs, 'spr_nm_recorte', '0', '0'] + recs)
