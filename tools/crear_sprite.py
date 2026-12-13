# Crea (o rehace) un sprite del proyecto a partir de PNG (un fotograma por PNG), copiando la
# estructura de spr_square. Caja de colisión = toda la imagen.
# Uso: python tools/crear_sprite.py <nombre> <xorigin> <yorigin> <png> [<png>...]
import sys, os, re, uuid, shutil
from PIL import Image
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
nom, xo, yo, pngs = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4:]
imgs = [Image.open(p).convert('RGBA') for p in pngs]
w, h = imgs[0].size
s = open(os.path.join(proj, 'sprites', 'spr_square', 'spr_square.yy'), encoding='utf8').read()
dst = os.path.join(proj, 'sprites', nom)
if os.path.isdir(dst): shutil.rmtree(dst)
capa = str(uuid.uuid4()); fids = [str(uuid.uuid4()) for _ in imgs]
for f, im in zip(fids, imgs):
    os.makedirs(os.path.join(dst, 'layers', f), exist_ok=True)
    im.save(os.path.join(dst, f + '.png')); im.save(os.path.join(dst, 'layers', f, capa + '.png'))
marco = ''.join('    {"$GMSpriteFrame":"v1","%%Name":"%s","name":"%s","resourceType":"GMSpriteFrame","resourceVersion":"2.0",},\n' % (f, f) for f in fids)
claves = ''.join(
    '            {"$Keyframe<SpriteFrameKeyframe>":"","Channels":{\n'
    '                "0":{"$SpriteFrameKeyframe":"","Id":{"name":"%s","path":"sprites/%s/%s.yy",},"resourceType":"SpriteFrameKeyframe","resourceVersion":"2.0",},\n'
    '              },"Disabled":false,"id":"%s","IsCreationKey":false,"Key":%d.0,"Length":1.0,"resourceType":"Keyframe<SpriteFrameKeyframe>","resourceVersion":"2.0","Stretch":false,},\n'
    % (f, nom, nom, str(uuid.uuid4()), k) for k, f in enumerate(fids))
s = re.sub(r'("frames":\[\n).*?(  \],)', lambda m: m.group(1) + marco + m.group(2), s, count=1, flags=re.S)
s = re.sub(r'("Keyframes":\[\n).*?(          \],"resourceType":"KeyframeStore<SpriteFrameKeyframe>")', lambda m: m.group(1) + claves + m.group(2), s, count=1, flags=re.S)
s = re.sub(r'"\$GMImageLayer":"","%Name":"[0-9a-f-]+"(.*?)"name":"[0-9a-f-]+"', lambda m: '"$GMImageLayer":"","%%Name":"%s"%s"name":"%s"' % (capa, m.group(1), capa), s, count=1, flags=re.S)
s = s.replace('"%Name":"spr_square"', '"%Name":"' + nom + '"').replace('"name":"spr_square"', '"name":"' + nom + '"')
s = s.replace('sprites/spr_square/spr_square.yy', 'sprites/%s/%s.yy' % (nom, nom))
s = re.sub(r'"length":[0-9.]+', '"length":%d.0' % len(fids), s, count=1)
for c, v in (('width', w), ('height', h), ('xorigin', xo), ('yorigin', yo), ('bbox_left', 0), ('bbox_top', 0), ('bbox_right', w - 1), ('bbox_bottom', h - 1)):
    s = re.sub(r'"%s":-?[0-9.]+' % c, '"%s":%s' % (c, v), s, count=1)
s = re.sub(r'"origin":\d+', '"origin":9', s, count=1)
open(os.path.join(dst, nom + '.yy'), 'w', encoding='utf8').write(s)
p = os.path.join(proj, 'SMM_WE.yyp'); y = open(p, encoding='utf8').read()
lin = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},\n' % (nom, nom, nom)
if lin not in y:
    a = '    {"id":{"name":"spr_square","path":"sprites/spr_square/spr_square.yy",},},\n'
    y = y.replace(a, a + lin, 1); open(p, 'w', encoding='utf8').write(y)
print(nom, w, h, len(fids))
