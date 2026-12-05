# Genera tools/release/preview.png: la imagen que sale al compartir el enlace de la web (Discord, etc.).
# Es la pantalla de inicio del juego (fondo bg_lg + "SUPER MARIO MAKER" + "WORLD ENGINE") al triple.
import os, re
from PIL import Image
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def frame(n, i=0):
    t = open(os.path.join(proj, 'sprites', n, n + '.yy'), encoding='utf8').read()
    ids = re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]+)"', t)
    return Image.open(os.path.join(proj, 'sprites', n, ids[i] + '.png')).convert('RGBA')
img = Image.new('RGBA', (384, 216), (21, 21, 21, 255))
img.alpha_composite(frame('bg_lg'), (0, 0))
img.alpha_composite(frame('spr_letters_super', 1), (96, 36))
for f, x in [(0, 96), (1, 119), (2, 138), (3, 157), (4, 165), (0, 195), (1, 218), (5, 237), (6, 256), (2, 273)]:
    img.alpha_composite(frame('spr_letters_white', f), (x, 57))
img.alpha_composite(frame('spr_we', 1), (214, 90))
img = img.resize((384 * 3, 216 * 3), Image.NEAREST).convert('RGB')
dest = os.path.join(proj, 'tools', 'release', 'preview.png')
img.save(dest, optimize=True)
print('preview.png', img.size, os.path.getsize(dest) // 1024, 'KB')
