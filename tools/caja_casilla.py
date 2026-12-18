# Pone la caja de colisión de un sprite a una casilla (16x16) empezando en su origen, como los
# objetos originales (los s3dw_ hechos con crear_sprite.py tienen la caja de toda la imagen, y en
# HTML5 el sprite de 3D World se lleva su caja al juego: con la caja ancha, el objeto se engancha
# a las paredes de al lado). Opcional: mover el dibujo dx píxeles (para centrarlo en la casilla).
# Uso: python tools/caja_casilla.py <sprite> [dx]
import sys, os, re
from PIL import Image
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
nom = sys.argv[1]; dx = int(sys.argv[2]) if len(sys.argv) > 2 else 0
d = os.path.join(proj, 'sprites', nom); p = os.path.join(d, nom + '.yy')
s = open(p, encoding='utf8').read()
xo = int(re.search(r'"xorigin":(-?\d+)', s).group(1)); yo = int(re.search(r'"yorigin":(-?\d+)', s).group(1))
if dx:
    for raiz, _, fs in os.walk(d):
        for f in fs:
            if f.endswith('.png'):
                q = os.path.join(raiz, f); im = Image.open(q).convert('RGBA')
                c = Image.new('RGBA', im.size, (0, 0, 0, 0)); c.alpha_composite(im, (dx, 0)) if dx > 0 else c.paste(im.crop((-dx, 0, im.width, im.height)), (0, 0))
                c.save(q)
for k, v in (('bboxMode', 2), ('collisionKind', 1), ('bbox_left', xo), ('bbox_top', yo), ('bbox_right', xo + 15), ('bbox_bottom', yo + 15)):
    s = re.sub(r'"%s":-?\d+' % k, '"%s":%d' % (k, v), s, count=1)
open(p, 'w', encoding='utf8').write(s)
print(nom, 'caja', xo, yo, xo + 15, yo + 15, 'dx', dx)
