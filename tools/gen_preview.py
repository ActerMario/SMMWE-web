# Genera tools/release/preview.png: la imagen que sale al compartir el enlace de la web (Discord, etc.).
# Es el logo del juego ("SUPER MARIO MAKER" + "WORLD ENGINE") en grande y centrado sobre el fondo bg_lg.
# Se genera en cada compilación: si es diciembre, el logo lleva el gorro de Papá Noel.
import os, re
from PIL import Image
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
def frame(n, i=0):
    t = open(os.path.join(proj, 'sprites', n, n + '.yy'), encoding='utf8').read()
    ids = re.findall(r'"\$GMSpriteFrame":"v1","%Name":"([0-9a-f-]+)"', t)
    return Image.open(os.path.join(proj, 'sprites', n, ids[i] + '.png')).convert('RGBA')
import datetime
import sys
# Uso: gen_preview.py [salida normal|navidad ancho alto]  (sin argumentos: tools/release/preview.png según
# la fecha; con ellos, p. ej. el banner de Android TV: gen_preview.py banner.png navidad 320 180)
navidad = datetime.date.today().month == 12
if len(sys.argv) > 2: navidad = sys.argv[2] == 'navidad'
# Logo en una capa aparte para poder centrarlo
logo = Image.new('RGBA', (384, 216), (0, 0, 0, 0))
logo.alpha_composite(frame('spr_letters_super', 1), (96, 36))
for f, x in [(0, 96), (1, 119), (2, 138), (3, 157), (4, 165), (0, 195), (1, 218), (5, 237), (6, 256), (2, 273)]:
    logo.alpha_composite(frame('spr_letters_white', f), (x, 57))
logo.alpha_composite(frame('spr_we', 1), (214, 90))
if navidad:
    # En diciembre, el gorro de Papá Noel sobre la "S", como en el juego
    logo.alpha_composite(frame('spr_gorro_navidad'), (89, 27))
logo = logo.crop(logo.getbbox())
# Fondo al triple (1152x648) y el logo en grande (a x5, píxeles enteros) en el centro
img = frame('bg_lg').resize((384 * 3, 216 * 3), Image.NEAREST)
fondo = Image.new('RGBA', img.size, (21, 21, 21, 255)); fondo.alpha_composite(img); img = fondo
k = 5
logo = logo.resize((logo.width * k, logo.height * k), Image.NEAREST)
img.alpha_composite(logo, ((img.width - logo.width) // 2, (img.height - logo.height) // 2))
img = img.convert('RGB')
dest = os.path.join(proj, 'tools', 'release', 'preview.png')
if len(sys.argv) > 1:
    dest = sys.argv[1]
    if len(sys.argv) > 4: img = img.resize((int(sys.argv[3]), int(sys.argv[4])), Image.LANCZOS)
img.save(dest, optimize=True)
print('preview.png', img.size, 'navidad' if navidad else 'normal')
