# Importa el pack "Luigi in NSMBU" (zip con PNG "spr_NSMBU_mario_*_StripN.png" dibujados como
# Luigi) como sprites slui_<nombre> del proyecto (scripts/scr_luigi_nsmbu los pone al elegir a Luigi
# en NSMBU o 3D World). Mismo método que tools/importar_3dw.py: se conserva el origen y la caja de
# colisión del original (desplazados si el dibujo mide distinto). Si el pack trae otro número de
# fotogramas se reparten sobre los del original, para que las animaciones duren lo mismo.
# Los sprites de Mario que el pack no trae (casi todo Luigi de fuego, nadar, triple salto...) se
# sacan del de Mario pasando el rojo a verde, para que nunca salga Mario siendo Luigi.
# Uso: python -I tools/importar_luigi.py <zip>
import sys, os, re, io, uuid, zipfile, colorsys
from PIL import Image

proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PRE = 'slui_'

def frames_de(nom):
    s = open(os.path.join(proj, 'sprites', nom, nom + '.yy'), encoding='utf8').read()
    ids = re.findall(r'\{"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]+)"', s)
    return s, [Image.open(os.path.join(proj, 'sprites', nom, i + '.png')).convert('RGBA') for i in ids]

def num(s, campo):
    return int(re.search(r'"%s":(-?\d+)' % campo, s).group(1))

def poner(s, campo, v):
    return re.sub(r'"%s":-?[0-9.]+' % campo, '"%s":%s' % (campo, v), s, count=1)

def crear(orig, imgs):
    nuevo = PRE + orig
    dst = os.path.join(proj, 'sprites', nuevo)
    s, ofr = frames_de(orig)
    w, h = num(s, 'width'), num(s, 'height')
    pw, ph = imgs[0].size
    n_o = len(ofr)
    if len(imgs) != n_o:
        imgs = [imgs[k * len(imgs) // n_o] for k in range(n_o)]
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


def verde(im):
    # Rojo de la ropa de Mario -> verde de Luigi (la piel, más anaranjada y clara, no se toca)
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            h, l, s = colorsys.rgb_to_hls(r / 255, g / 255, b / 255)
            if s > 0.45 and (h > 0.94 or h < 0.035) and r > g * 1.6:
                h = 0.33 + (h - 1 if h > 0.5 else h) * 0.5
                rr, gg, bb = colorsys.hls_to_rgb(h, l * 0.95, s)
                px[x, y] = (int(rr * 255), int(gg * 255), int(bb * 255), a)
    return im

z = zipfile.ZipFile(sys.argv[1])
creados = []
del_pack = set()
for info in z.infolist():
    m = re.match(r'(.+)_Strip(\d+)\.png$', info.filename)
    if not m:
        continue
    nom, n = m.group(1), int(m.group(2))
    if not os.path.exists(os.path.join(proj, 'sprites', nom, nom + '.yy')):
        print('sin sprite en el juego:', info.filename)
        continue
    im = Image.open(io.BytesIO(z.read(info))).convert('RGBA')
    fw = im.width // n
    imgs = [im.crop((k * fw, 0, (k + 1) * fw, im.height)) for k in range(n)]
    creados.append((nom, crear(nom, imgs)))
    del_pack.add(nom)

# Los que faltan: Mario en verde
faltan = sorted(d for d in os.listdir(os.path.join(proj, 'sprites')) if d.startswith('spr_NSMBU_mario') and d not in del_pack)
for nom in faltan:
    _, ofr = frames_de(nom)
    creados.append((nom, crear(nom, [verde(f.copy()) for f in ofr])))
print('del pack', len(del_pack), 'en verde', len(faltan))

p = os.path.join(proj, 'SMM_WE.yyp'); y = open(p, encoding='utf8', newline='').read()
nl = '\r\n' if '\r\n' in y else '\n'
for orig, nuevo in creados:
    if '"name":"%s"' % nuevo in y:
        continue
    linea = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (orig, orig, orig)
    assert linea in y, orig
    y = y.replace(linea, linea + nl + '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (nuevo, nuevo, nuevo), 1)
open(p, 'w', encoding='utf8', newline='').write(y)
open(os.path.join(proj, 'tools', 'luigi_lista.txt'), 'w', encoding='utf8').write('\n'.join(o for o, _ in creados))
print('creados', len(creados))
