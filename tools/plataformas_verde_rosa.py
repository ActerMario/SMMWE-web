# Bloques on/off verde y rosa (los punteados que cambian con el interruptor verde/rosa):
#  - <estilo>onoffplatform_verde / _rosa, sacados del rojo / azul de cada estilo con el color del
#    interruptor verde / rosa de ese estilo (<estilo>onoffblock_verde / _rosa)
#  - cartas 246 (verde) y 247 (rosa) en las hojas de cartas, sacadas de la 13 (rojo) y la 14 (azul)
# Se puede volver a ejecutar: rehace los sprites y sobrescribe las cartas 246/247.
# Uso: python tools/plataformas_verde_rosa.py
import os, re, shutil, colorsys, uuid
from PIL import Image
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SP = os.path.join(proj, 'sprites'); YYP = os.path.join(proj, 'SMM_WE.yyp')
ESTILOS = [('spr_SMB_', 'spr_cards_SMB'), ('spr_SMB3_', 'spr_cards_SMB3'), ('spr_', 'spr_cards_SMW'),
           ('spr_NSMBU_', 'spr_cards_NSMBU'), ('s3dw_spr_NSMBU_', 's3dw_spr_cards_NSMBU')]
CARTA = {'verde': 246, 'rosa': 247}

def yy(nom): return os.path.join(SP, nom, nom + '.yy')
def ids(nom): return re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]{36})"', open(yy(nom), encoding='utf8').read())
def png(nom, i): return os.path.join(SP, nom, i + '.png')
def capas(nom, i):
    d = os.path.join(SP, nom, 'layers', i)
    return [os.path.join(d, f) for f in os.listdir(d)] if os.path.isdir(d) else []
def hls(p): return colorsys.rgb_to_hls(p[0] / 255, p[1] / 255, p[2] / 255)
def media(ims):
    # tono, luz y saturación medianos de lo que tiene color
    v = [hls(p) for im in ims for p in im.get_flattened_data() if p[3] and hls(p)[2] > 0.35 and 0.15 < hls(p)[1] < 0.85]
    m = lambda k: sorted(x[k] for x in v)[len(v) // 2]
    return m(0), m(1), m(2)
def teñir(im, de, a):
    (h0, l0, s0), (h1, l1, s1) = de, a
    im = im.convert('RGBA'); px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            p = px[x, y]
            if p[3] == 0: continue
            h, l, s = hls(p)
            if s < 0.25: continue          # blanco, gris, negro: igual
            d = min(abs(h - h0), 1 - abs(h - h0))
            if d > 0.2: continue           # otro color (p. ej. los ojos): igual
            r, g, b = colorsys.hls_to_rgb(h1, max(0, min(1, l + (l1 - l0))), max(0, min(1, s * s1 / s0)))
            px[x, y] = (round(r * 255), round(g * 255), round(b * 255), p[3])
    return im

Y = open(YYP, encoding='utf8').read(); nl = '\r\n' if '\r\n' in Y else '\n'
def registrar(org, nuevo):
    global Y
    lin = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (nuevo, nuevo, nuevo)
    if lin in Y: return
    ref = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (org, org, org)
    assert ref in Y, org
    Y = Y.replace(ref, ref + nl + lin, 1)

def copiar(org, nuevo, de, a):
    d = os.path.join(SP, nuevo)
    if os.path.isdir(d): shutil.rmtree(d)
    shutil.copytree(os.path.join(SP, org), d)
    os.rename(os.path.join(d, org + '.yy'), os.path.join(d, nuevo + '.yy'))
    s = open(yy(nuevo), encoding='utf8').read()
    s = s.replace('"%s"' % org, '"%s"' % nuevo).replace('sprites/%s/%s.yy' % (org, org), 'sprites/%s/%s.yy' % (nuevo, nuevo))
    open(yy(nuevo), 'w', encoding='utf8').write(s)
    for i in ids(nuevo):
        im = teñir(Image.open(png(nuevo, i)), de, a); im.save(png(nuevo, i))
        for c in capas(nuevo, i): im.save(c)
    registrar(org, nuevo)

def poner_carta(hoja, k, im):
    s = open(yy(hoja), encoding='utf8').read(); fr = ids(hoja)
    capa = re.search(r'"\$GMImageLayer":"","%Name":"([0-9a-f-]{36})"', s).group(1)
    while len(fr) <= k:   # añadir fotograma al final
        f = str(uuid.uuid4()); n = len(fr)
        s = s.replace('  ],\n', '    {"$GMSpriteFrame":"v1","%%Name":"%s","name":"%s","resourceType":"GMSpriteFrame","resourceVersion":"2.0",},\n  ],\n' % (f, f), 1)
        clave = ('            {"$Keyframe<SpriteFrameKeyframe>":"","Channels":{\n'
                 '                "0":{"$SpriteFrameKeyframe":"","Id":{"name":"%s","path":"sprites/%s/%s.yy",},"resourceType":"SpriteFrameKeyframe","resourceVersion":"2.0",},\n'
                 '              },"Disabled":false,"id":"%s","IsCreationKey":false,"Key":%d.0,"Length":1.0,"resourceType":"Keyframe<SpriteFrameKeyframe>","resourceVersion":"2.0","Stretch":false,},\n'
                 % (f, hoja, hoja, str(uuid.uuid4()), n))
        s = s.replace('          ],"resourceType":"KeyframeStore<SpriteFrameKeyframe>"', clave + '          ],"resourceType":"KeyframeStore<SpriteFrameKeyframe>"', 1)
        s = re.sub(r'"length":[0-9.]+', '"length":%d.0' % (n + 1), s, count=1)
        os.makedirs(os.path.join(SP, hoja, 'layers', f), exist_ok=True)
        fr.append(f)
    open(yy(hoja), 'w', encoding='utf8').write(s)
    im.save(png(hoja, fr[k]))
    os.makedirs(os.path.join(SP, hoja, 'layers', fr[k]), exist_ok=True)
    im.save(os.path.join(SP, hoja, 'layers', fr[k], capa + '.png'))

for est, hoja in ESTILOS:
    rojo, azul = est + 'onoffplatform', est + 'onoffplatform_blue'
    for col, org in (('verde', rojo), ('rosa', azul)):
        de = media([Image.open(png(org, i)).convert('RGBA') for i in ids(org)])
        sw = est + 'onoffblock_' + col
        a = media([Image.open(png(sw, i)).convert('RGBA') for i in ids(sw)])
        copiar(org, est + 'onoffplatform_' + col, de, a)
        # carta: la del bloque rojo / azul de la hoja, teñida igual
        fr = ids(hoja); c0 = Image.open(png(hoja, fr[13 if col == 'verde' else 14])).convert('RGBA')
        poner_carta(hoja, CARTA[col], teñir(c0, media([c0]), a))
        print(est + 'onoffplatform_' + col, 'carta', hoja, CARTA[col])
open(YYP, 'w', encoding='utf8', newline='').write(Y)
