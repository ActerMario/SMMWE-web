# Importa el pack de 3D World (zip con PNG "nombre_StripN.png" de sprites NSMBU) como sprites
# s3dw_<nombre> del proyecto, para el estilo 3D World (scripts/scr_estilo_3dw).
# Cada sprite nuevo conserva el origen y la caja de colisión del original (desplazados si el dibujo
# del pack mide distinto, para que quede centrado igual); así la física no cambia.
# Fotogramas: si el pack trae menos que el original, con el mismo tamaño se completan con los del
# original (suelos, decoraciones, cartas: cada fotograma es una pieza distinta); si no, se repiten.
# Uso: python tools/importar_3dw.py <zip> <lista_salida.txt>
#      python tools/importar_3dw.py <zip> - <sprite>[,<sprite>...]   (solo rehace esos s3dw_)
import sys, os, re, io, uuid, zipfile, shutil
from PIL import Image

proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
z = zipfile.ZipFile(sys.argv[1])

# Nombres del pack que no coinciden con el sprite del juego
ALIAS = {
    'bg_NSMBU_overworld_2_Strip1': 'bg_NSMBU_overworld_2',
    'bg_NSMBU_night_0': 'bg_NSMBU_night',
}
# Estos no se sustituyen: el logo de 3D World va como fotograma nuevo (lo añade este script aparte)
NO = {'spr_carteles', 'spr_carteles_small'}

def frames_de(nom):
    s = open(os.path.join(proj, 'sprites', nom, nom + '.yy'), encoding='utf8').read()
    ids = re.findall(r'\{"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]+)"', s)
    return s, [Image.open(os.path.join(proj, 'sprites', nom, i + '.png')).convert('RGBA') for i in ids]

def num(s, campo):
    return int(re.search(r'"%s":(-?\d+)' % campo, s).group(1))

def poner(s, campo, v):
    return re.sub(r'"%s":-?[0-9.]+' % campo, '"%s":%s' % (campo, v), s, count=1)

def crear(orig, imgs):
    nuevo = 's3dw_' + orig
    dst = os.path.join(proj, 'sprites', nuevo)
    s, ofr = frames_de(orig)
    w, h = num(s, 'width'), num(s, 'height')
    pw, ph = imgs[0].size
    n_o = len(ofr)
    if len(imgs) < n_o:
        if (pw, ph) == (w, h) and 'ground' in orig:
            # Suelos: las piezas que añadió 3.5.1 (rampas, uniones) no están en el pack; se usa la
            # del pack de la pieza del juego que más se le parece, para no mezclar estilos
            n = len(imgs)
            dif = lambda a, b: sum(abs(x - y) for x, y in zip(a.tobytes(), b.tobytes()))
            imgs = imgs + [imgs[min(range(n), key=lambda j: dif(ofr[i], ofr[j]))] for i in range(n, n_o)]
        elif (pw, ph) == (w, h) and 'mario' not in orig:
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

def anadir_frame(nom, im):
    # Añade un fotograma al final de un sprite existente
    p = os.path.join(proj, 'sprites', nom, nom + '.yy')
    s = open(p, encoding='utf8', newline='').read()
    nl = '\r\n' if '\r\n' in s else '\n'
    capa = re.search(r'"\$GMImageLayer":"","%Name":"([0-9a-f-]+)"', s).group(1)
    n = len(re.findall(r'"\$GMSpriteFrame"', s))
    f = str(uuid.uuid4())
    d = os.path.join(proj, 'sprites', nom)
    os.makedirs(os.path.join(d, 'layers', f), exist_ok=True)
    im.save(os.path.join(d, f + '.png')); im.save(os.path.join(d, 'layers', f, capa + '.png'))
    s = s.replace('  ],' + nl + '  "gridX"', '    {"$GMSpriteFrame":"v1","%%Name":"%s","name":"%s","resourceType":"GMSpriteFrame","resourceVersion":"2.0",},%s  ],%s  "gridX"' % (f, f, nl, nl), 1)
    clave = ('            {"$Keyframe<SpriteFrameKeyframe>":"","Channels":{' + nl +
             '                "0":{"$SpriteFrameKeyframe":"","Id":{"name":"%s","path":"sprites/%s/%s.yy",},"resourceType":"SpriteFrameKeyframe","resourceVersion":"2.0",},' + nl +
             '              },"Disabled":false,"id":"%s","IsCreationKey":false,"Key":%d.0,"Length":1.0,"resourceType":"Keyframe<SpriteFrameKeyframe>","resourceVersion":"2.0","Stretch":false,},' + nl) % (f, nom, nom, str(uuid.uuid4()), n)
    s = s.replace('          ],"resourceType":"KeyframeStore<SpriteFrameKeyframe>"', clave + '          ],"resourceType":"KeyframeStore<SpriteFrameKeyframe>"', 1)
    s = re.sub(r'"length":[0-9.]+', '"length":%d.0' % (n + 1), s, count=1)
    open(p, 'w', encoding='utf8', newline='').write(s)
    return n

solo = set(sys.argv[3].split(',')) if len(sys.argv) > 3 else None
creados = []
logos = {}
for info in z.infolist():
    m = re.match(r'(.+)_Strip(\d+)\.png$', info.filename)
    if m:
        nom, n = m.group(1), int(m.group(2))
    else:
        nom, n = re.sub(r'_0\.png$', '', info.filename), 1
    nom = ALIAS.get(nom, nom)
    im = Image.open(io.BytesIO(z.read(info))).convert('RGBA')
    fw = im.width // n
    imgs = [im.crop((k * fw, 0, (k + 1) * fw, im.height)) for k in range(n)]
    if solo is not None:
        if nom in solo:
            shutil.rmtree(os.path.join(proj, 'sprites', 's3dw_' + nom), ignore_errors=True)
            creados.append((nom, crear(nom, imgs)))
            print('rehecho', creados[-1][1])
        continue
    if nom in NO:
        logos[nom] = imgs[3]
        continue
    if not os.path.exists(os.path.join(proj, 'sprites', nom, nom + '.yy')):
        print('sin sprite en el juego:', info.filename)
        continue
    creados.append((nom, crear(nom, imgs)))

if solo is not None:
    logos = {}

# Logo de 3D World como fotograma nuevo (el del NSMBU del pack)
for nom, im in sorted(logos.items()):
    print('logo', nom, 'fotograma', anadir_frame(nom, im))

# Registrar en el proyecto
p = os.path.join(proj, 'SMM_WE.yyp'); y = open(p, encoding='utf8', newline='').read()
nl = '\r\n' if '\r\n' in y else '\n'
for orig, nuevo in creados:
    if '"name":"%s"' % nuevo in y:
        continue
    linea = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (orig, orig, orig)
    assert linea in y, orig
    y = y.replace(linea, linea + nl + '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (nuevo, nuevo, nuevo), 1)
open(p, 'w', encoding='utf8', newline='').write(y)

# Lista para el script del estilo
if sys.argv[2] != '-':
    open(sys.argv[2], 'w', encoding='utf8').write('\n'.join(o for o, _ in creados))
print('creados', len(creados))
