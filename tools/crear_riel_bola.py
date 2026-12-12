# Genera spr_riel_bola: la bola de las barreras de los raíles, pixelada, 9x9, una por estilo.
# Fotograma = estilo * 8 + (color - 1) * 2 + activa   (estilo 0 SMB, 1 SMB3, 2 SMW, 3 NSMBU;
# color 1 roja, 2 azul, 3 verde, 4 rosa; activa 0/1). Uso: python tools/crear_riel_bola.py
import os, re, uuid
from PIL import Image
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def frames_de(nom):
    s = open(os.path.join(proj, 'sprites', nom, nom + '.yy'), encoding='utf8').read()
    ids = re.findall(r'\{"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]+)"', s)
    return s, [Image.open(os.path.join(proj, 'sprites', nom, i + '.png')).convert('RGBA') for i in ids]

def num(s, campo):
    return int(re.search(r'"%s":(-?\d+)' % campo, s).group(1))

def poner(s, campo, v):
    return re.sub(r'"%s":-?[0-9.]+' % campo, '"%s":%s' % (campo, v), s, count=1)

def crear(orig, imgs, nuevo):
    dst = os.path.join(proj, 'sprites', nuevo)
    s, ofr = frames_de(orig)
    w, h = num(s, 'width'), num(s, 'height')
    pw, ph = imgs[0].size
    n_o = len(ofr)
    if False:
        if (pw, ph) == (w, h) and 'ground' in orig:
            # Suelos: las piezas que añadió 3.5.1 (rampas, uniones) no están en el pack; se usa la
            # del pack de la pieza del juego que más se le parece, para no mezclar estilos
            n = len(imgs)
            dif = lambda a, b: sum(abs(x - y) for x, y in zip(a.tobytes(), b.tobytes()))
            imgs = imgs + [imgs[min(range(n), key=lambda j: dif(ofr[i], ofr[j]))] for i in range(n, n_o)]
        elif (pw, ph) == (w, h):
            imgs = imgs + ofr[len(imgs):]
        else:
            imgs = [imgs[k % len(imgs)] for k in range(n_o)]
    dx, dy = (pw - w) // 2, (ph - h) // 2
    xo, yo = num(s, 'xorigin') + dx, num(s, 'yorigin') + dy
    bl, bt, br, bb = num(s, 'bbox_left') + dx, num(s, 'bbox_top') + dy, num(s, 'bbox_right') + dx, num(s, 'bbox_bottom') + dy
    capa = str(uuid.uuid4())
    fids = [str(uuid.uuid4()) for _ in imgs]
    os.makedirs(dst, exist_ok=True)
    for f, im in zip(fids, imgs):
        os.makedirs(os.path.join(dst, 'layers', f), exist_ok=True)
        im.save(os.path.join(dst, f + '.png'))
        im.save(os.path.join(dst, 'layers', f, capa + '.png'))
    marco = ''.join('    {"$GMSpriteFrame":"v1","%%Name":"%s","name":"%s","resourceType":"GMSpriteFrame","resourceVersion":"2.0",},\n' % (f, f) for f in fids)
    claves = ''.join(
        '            {"$Keyframe<SpriteFrameKeyframe>":"","Channels":{\n'
        '                "0":{"$SpriteFrameKeyframe":"","Id":{"name":"%s","path":"sprites/%s/%s.yy",},"resourceType":"SpriteFrameKeyframe","resourceVersion":"2.0",},\n'
        '              },"Disabled":false,"id":"%s","IsCreationKey":false,"Key":%d.0,"Length":1.0,"resourceType":"Keyframe<SpriteFrameKeyframe>","resourceVersion":"2.0","Stretch":false,},\n'
        % (f, nuevo, nuevo, str(uuid.uuid4()), k) for k, f in enumerate(fids))
    s = re.sub(r'("frames":\[\n).*?(  \],)', lambda m: m.group(1) + marco + m.group(2), s, count=1, flags=re.S)
    s = re.sub(r'("Keyframes":\[\n).*?(          \],"resourceType":"KeyframeStore<SpriteFrameKeyframe>")', lambda m: m.group(1) + claves + m.group(2), s, count=1, flags=re.S)
    s = re.sub(r'"\$GMImageLayer":"","%Name":"[0-9a-f-]+"(.*?)"name":"[0-9a-f-]+"', lambda m: '"$GMImageLayer":"","%%Name":"%s"%s"name":"%s"' % (capa, m.group(1), capa), s, count=1, flags=re.S)
    s = s.replace('"%Name":"' + orig + '"', '"%Name":"' + nuevo + '"').replace('"name":"' + orig + '"', '"name":"' + nuevo + '"')
    s = s.replace('sprites/' + orig + '/' + orig + '.yy', 'sprites/' + nuevo + '/' + nuevo + '.yy')
    s = re.sub(r'"length":[0-9.]+', '"length":%d.0' % len(fids), s, count=1)
    for c, v in (('width', pw), ('height', ph), ('xorigin', xo), ('yorigin', yo), ('bbox_left', bl), ('bbox_top', bt), ('bbox_right', br), ('bbox_bottom', bb)):
        s = poner(s, c, v)
    s = re.sub(r'"bboxMode":\d+', '"bboxMode":2', s, count=1)
    s = re.sub(r'"origin":\d+', '"origin":9', s, count=1)
    open(os.path.join(dst, nuevo + '.yy'), 'w', encoding='utf8').write(s)
    return nuevo


COL = [(232, 40, 32), (48, 88, 232), (40, 184, 64), (248, 120, 192)]
# k contorno, w blanco, c color, d color oscuro, h brillo
ACT = ["..kkkkk..",
       ".kwwwwwk.",
       "kwwcccwwk",
       "kwchccdwk",
       "kwcccddwk",
       "kwccdddwk",
       "kwwdddwwk",
       ".kwwwwwk.",
       "..kkkkk.."]
INA = ["..kkkkk..",
       ".kccccck.",
       "kcwwwwwck",
       "kcwcccwck",
       "kcwcccwdk",
       "kcwcccwdk",
       "kcwwwwwdk",
       ".kdddddk.",
       "..kkkkk.."]
def pinta(pat, col, estilo):
    c = col
    d = tuple(int(v * 0.6) for v in col)
    k = (0, 0, 0)
    h = (255, 255, 255)
    if estilo == 0:      # SMB: plano, sin sombra ni brillo
        d = c; h = c
    elif estilo == 1:    # SMB3: sin sombra, con brillo
        d = c
    elif estilo == 3:    # NSMBU: contorno del color oscuro, brillo suave
        k = tuple(int(v * 0.35) for v in col); h = (255, 230, 230)
    m = {'k': k, 'w': (255, 255, 255), 'c': c, 'd': d, 'h': h}
    im = Image.new("RGBA", (9, 9), (0, 0, 0, 0))
    for y, fila in enumerate(pat):
        for x, ch in enumerate(fila):
            if ch in m:
                im.putpixel((x, y), m[ch] + (255,))
    return im

imgs = []
for estilo in range(4):
    for col in COL:
        imgs.append(pinta(INA, col, estilo))
        imgs.append(pinta(ACT, col, estilo))
nombre = 'spr_riel_bola'
import shutil
if os.path.exists(os.path.join(proj, 'sprites', nombre)):
    shutil.rmtree(os.path.join(proj, 'sprites', nombre))
crear('spr_cont_lives', imgs, nombre)
p = os.path.join(proj, 'sprites', nombre, nombre + '.yy'); t = open(p, encoding='utf8').read()
for cmp, v in (('xorigin', 4), ('yorigin', 4), ('bbox_left', 0), ('bbox_top', 0), ('bbox_right', 8), ('bbox_bottom', 8)):
    t = poner(t, cmp, v)
t = re.sub(r'"origin":\d+', '"origin":4', t, count=1)
open(p, 'w', encoding='utf8').write(t)
y = open(os.path.join(proj, 'SMM_WE.yyp'), encoding='utf8', newline='').read()
nl = '\r\n' if '\r\n' in y else '\n'
if '"name":"%s"' % nombre not in y:
    linea = '    {"id":{"name":"spr_cont_lives","path":"sprites/spr_cont_lives/spr_cont_lives.yy",},},'
    y = y.replace(linea, linea + nl + linea.replace('spr_cont_lives', nombre), 1)
    open(os.path.join(proj, 'SMM_WE.yyp'), 'w', encoding='utf8', newline='').write(y)
print('ok', len(imgs))

# Ventana de barreras del raíl con 5 casillas justas (spr_windows_5 tiene sitio para 6): la de 4
# con una casilla más copiada de su parte de en medio
import glob
y4 = open(os.path.join(proj, 'sprites', 'spr_windows_4', 'spr_windows_4.yy'), encoding='utf8').read()
f4 = re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]+)"', y4)[0]
v4 = Image.open(os.path.join(proj, 'sprites', 'spr_windows_4', f4 + '.png')).convert('RGBA')
v5 = Image.new('RGBA', (v4.width + 25, v4.height), (0, 0, 0, 0))
v5.paste(v4.crop((0, 0, 40, v4.height)), (0, 0))
v5.paste(v4.crop((40, 0, 65, v4.height)), (40, 0))
v5.paste(v4.crop((40, 0, v4.width, v4.height)), (65, 0))
nombre = 'spr_riel_ventana'
if os.path.exists(os.path.join(proj, 'sprites', nombre)):
    shutil.rmtree(os.path.join(proj, 'sprites', nombre))
crear('spr_windows_4', [v5], nombre)
p = os.path.join(proj, 'sprites', nombre, nombre + '.yy'); t = open(p, encoding='utf8').read()
for cmp, v in (('xorigin', num(y4, 'xorigin') + 25), ('yorigin', num(y4, 'yorigin')), ('bbox_left', 0), ('bbox_top', 0), ('bbox_right', v5.width - 1), ('bbox_bottom', v5.height - 1)):
    t = poner(t, cmp, v)
open(p, 'w', encoding='utf8').write(t)
y = open(os.path.join(proj, 'SMM_WE.yyp'), encoding='utf8', newline='').read()
nl = '\r\n' if '\r\n' in y else '\n'
if '"name":"%s"' % nombre not in y:
    linea = '    {"id":{"name":"spr_cont_lives","path":"sprites/spr_cont_lives/spr_cont_lives.yy",},},'
    y = y.replace(linea, linea + nl + linea.replace('spr_cont_lives', nombre), 1)
    open(os.path.join(proj, 'SMM_WE.yyp'), 'w', encoding='utf8', newline='').write(y)
print('ventana', v5.size)

# spr_riel_aro: solo el circulito del extremo oficial de cada raíl (fotograma = estilo 0 SMB, 1 SMB3,
# 2 SMW, 3 NSMBU), sacado de la pieza de extremo 8; para el botón
# de extremo abierto de la ventana. 16x16 con el aro en el centro.
aros = []
for st in ('spr_riel_SMB', 'spr_riel_SMB3', 'spr_riel_SMW', 'spr_riel_NSMBU'):
    ys = open(os.path.join(proj, 'sprites', st, st + '.yy'), encoding='utf8').read()
    fr = re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]+)"', ys)
    p8 = Image.open(os.path.join(proj, 'sprites', st, fr[8] + '.png')).convert('RGBA')
    # Pieza 8: circulito en el centro de la casilla y raíl hacia la derecha: la mitad izquierda,
    # y la derecha reflejada de ella
    a = Image.new('RGBA', p8.size, (0, 0, 0, 0))
    for yy in range(p8.height):
        for xx in range(p8.width):
            a.putpixel((xx, yy), p8.getpixel((xx if xx < p8.width // 2 else p8.width - 1 - xx, yy)))
    aros.append(a)
nombre = 'spr_riel_aro'
if os.path.exists(os.path.join(proj, 'sprites', nombre)):
    shutil.rmtree(os.path.join(proj, 'sprites', nombre))
crear('spr_riel_SMW', aros, nombre)
y = open(os.path.join(proj, 'SMM_WE.yyp'), encoding='utf8', newline='').read()
nl = '\r\n' if '\r\n' in y else '\n'
if '"name":"%s"' % nombre not in y:
    linea = '    {"id":{"name":"spr_cont_lives","path":"sprites/spr_cont_lives/spr_cont_lives.yy",},},'
    y = y.replace(linea, linea + nl + linea.replace('spr_cont_lives', nombre), 1)
    open(os.path.join(proj, 'SMM_WE.yyp'), 'w', encoding='utf8', newline='').write(y)
o = Image.new('RGBA', (4 * 20, 20), (120, 170, 160, 255))
for i, a in enumerate(aros): o.alpha_composite(a, (i * 20 + 2, 2))
o.resize((o.width * 8, o.height * 8), Image.NEAREST).save(os.path.join(os.environ.get('VISTA', '.'), 'aros.png'))
print('aros', len(aros))
