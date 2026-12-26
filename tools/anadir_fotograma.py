# Añade un fotograma al final de un sprite del proyecto (el .png tiene que tener el mismo tamaño).
# Con --mascara, los píxeles transparentes del fotograma 0 también lo son en el nuevo (esquinas redondeadas).
# Uso: python tools/anadir_fotograma.py <sprite> <png> [--mascara]
import sys, os, re, uuid
from PIL import Image

spr, png = sys.argv[1], sys.argv[2]
mascara = '--mascara' in sys.argv
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
d = os.path.join(proj, 'sprites', spr)
p = os.path.join(d, spr + '.yy')
s = open(p, encoding='utf8', newline='').read()
nl = '\r\n' if '\r\n' in s else '\n'
frames = re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]{36})"', s)
capa = re.search(r'"\$GMImageLayer":"","%Name":"([0-9a-f-]{36})"', s).group(1)
im = Image.open(png).convert('RGBA')
f0 = Image.open(os.path.join(d, frames[0] + '.png')).convert('RGBA')
assert im.size == f0.size, (im.size, f0.size)
if mascara:
    a0 = f0.getchannel('A')
    r, g, b, a = im.split()
    a = Image.fromarray(__import__('numpy').minimum(__import__('numpy').array(a), __import__('numpy').array(a0)))
    im = Image.merge('RGBA', (r, g, b, a))
fid = str(uuid.uuid4())
n = len(frames)
# el recuadro automático tiene que abarcar el dibujo nuevo, o Igor se cae en MergeMask sin decir el sprite
caja = im.getchannel('A').getbbox()
if caja and '"bboxMode":0' in s:
    for k, v, f in (('left', caja[0], min), ('top', caja[1], min), ('right', caja[2] - 1, max), ('bottom', caja[3] - 1, max)):
        s = re.sub(r'("bbox_%s":)(-?\d+)' % k, lambda m: m[1] + str(f(int(m[2]), v)), s, count=1)
# entrada en "frames"
ult = '{"$GMSpriteFrame":"v1","%Name":"' + frames[-1] + '","name":"' + frames[-1] + '","resourceType":"GMSpriteFrame","resourceVersion":"2.0",},'
i = s.index(ult) + len(ult)
s = s[:i] + nl + '    {"$GMSpriteFrame":"v1","%Name":"' + fid + '","name":"' + fid + '","resourceType":"GMSpriteFrame","resourceVersion":"2.0",},' + s[i:]
# fotograma clave en la pista de la secuencia
m = list(re.finditer(r'\{"\$Keyframe<SpriteFrameKeyframe>":"".*?"Stretch":false,\},', s, re.S))[-1]
k = m.group(0)
k2 = k.replace(frames[-1], fid)
k2 = re.sub(r'"id":"[0-9a-f-]{36}"', '"id":"%s"' % uuid.uuid4(), k2)
k2 = re.sub(r'"Key":[0-9.]+', '"Key":%d.0' % n, k2)
s = s[:m.end()] + nl + '            ' + k2 + s[m.end():]
s = re.sub(r'"length":[0-9.]+,', '"length":%d.0,' % (n + 1), s, count=1)
open(p, 'w', encoding='utf8', newline='').write(s)
os.makedirs(os.path.join(d, 'layers', fid), exist_ok=True)
im.save(os.path.join(d, fid + '.png'))
im.save(os.path.join(d, 'layers', fid, capa + '.png'))
print(spr, 'fotograma', n)
