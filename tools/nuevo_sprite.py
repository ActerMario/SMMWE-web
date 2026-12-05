# Crea un sprite nuevo de un solo fotograma a partir de un PNG, copiando la estructura de otro sprite
# del proyecto. Uso: python tools/nuevo_sprite.py <sprite_modelo> <nombre_nuevo> <png> <xorigin> <yorigin>
import sys, os, re, uuid, shutil
from PIL import Image
modelo, nuevo, png, xo, yo = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4]), int(sys.argv[5])
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src = os.path.join(proj, 'sprites', modelo); dst = os.path.join(proj, 'sprites', nuevo)
assert not os.path.exists(dst), 'ya existe ' + nuevo
s = open(os.path.join(src, modelo + '.yy'), encoding='utf8').read()
w, h = Image.open(png).size
bb = Image.open(png).convert('RGBA').getbbox() or (0, 0, w, h)
frames = re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]+)"', s)
assert len(frames) == 1, 'el modelo tiene que tener un solo fotograma'
capa = re.search(r'"\$GMImageLayer":"","%Name":"([0-9a-f-]+)"', s).group(1)
fid, cid = str(uuid.uuid4()), str(uuid.uuid4())
s = s.replace(frames[0], fid).replace(capa, cid).replace(modelo, nuevo)
for k in re.findall(r'"id":"([0-9a-f-]{36})"', s):
    s = s.replace(k, str(uuid.uuid4()))
def campo(n, v):
    global s
    s = re.sub(r'"%s":-?[0-9.]+' % n, '"%s":%s' % (n, v), s, count=1)
campo('width', w); campo('height', h); campo('xorigin', xo); campo('yorigin', yo)
campo('bbox_left', bb[0]); campo('bbox_top', bb[1]); campo('bbox_right', bb[2] - 1); campo('bbox_bottom', bb[3] - 1)
s = re.sub(r'"origin":[0-9]+', '"origin":9', s, count=1)
os.makedirs(os.path.join(dst, 'layers', fid))
open(os.path.join(dst, nuevo + '.yy'), 'w', encoding='utf8').write(s)
shutil.copy(png, os.path.join(dst, fid + '.png'))
shutil.copy(png, os.path.join(dst, 'layers', fid, cid + '.png'))
p = os.path.join(proj, 'SMM_WE.yyp'); y = open(p, encoding='utf8', newline='').read()
nl = '\r\n' if '\r\n' in y else '\n'
linea = '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (modelo, modelo, modelo)
assert linea in y
y = y.replace(linea, linea + nl + '    {"id":{"name":"%s","path":"sprites/%s/%s.yy",},},' % (nuevo, nuevo, nuevo), 1)
open(p, 'w', encoding='utf8', newline='').write(y)
print('creado', nuevo, w, h)
