# Genera spr_nm_tema_cuadrado (36x38): el icono cuadrado de cada tema del editor (spr_card_bgs, 17x17) al doble,
# para las tarjetas de Niveles Mundiales con dos temas. Las esquinas redondeadas y el borde se rellenan con el
# píxel de al lado. Mismo orden de fotogramas que spr_nm_card_image.
import json, os, re, uuid, sys
from PIL import Image
B = 'sprites/'
def yy(n): return open(f'{B}{n}/{n}.yy', encoding='utf-8', newline='').read()
def marcos(n): return [x['name'] for x in json.loads(re.sub(r',(\s*[}\]])', r'\1', yy(n)))['frames']]
def icono(nombre):
    a = Image.open(f'{B}spr_card_bgs/{nombre}.png').convert('RGBA'); w, h = a.size; p = a.load()
    def color(x, y):
        x, y = min(max(x, 0), w - 1), min(max(y, 0), h - 1); x0 = x
        while p[x, y][3] < 255 and 0 < abs(x - x0) + 1 < 5: x += 1 if x0 < w / 2 else -1
        return p[x, y][:3] + (255,)
    o = Image.new('RGBA', (18, 19))
    for x in range(18):
        for y in range(19): o.putpixel((x, y), color(x, y - 1))
    return o.resize((36, 38), Image.NEAREST)
orden = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 12, 14]   # (montaña y volcán van al revés)
src = marcos('spr_card_bgs'); ims = [icono(src[i]) for i in orden]
if len(sys.argv) > 1:
    o = Image.new('RGBA', (40 * 15, 38), (150, 150, 150, 255))
    for i, m in enumerate(ims): o.paste(m, (i * 40, 0))
    o.resize((1800, 114), Image.NEAREST).convert('RGB').save(sys.argv[1]); sys.exit()
N, V = 'spr_nm_tema_cuadrado', 'spr_nm_card_image'; t = yy(V); viejos = marcos(V)
capas = os.listdir(f'{B}{V}/layers/{viejos[0]}'); assert len(capas) == 1
ids = set(re.findall(r'[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}', t))
nuevo = {i: str(uuid.uuid5(uuid.NAMESPACE_URL, N + i)) for i in ids}
for i in ids: t = t.replace(i, nuevo[i])
t = t.replace(V, N).replace('"width":74', '"width":36'); t = re.sub(r'"bbox_right":\d+', '"bbox_right":35', t)
os.makedirs(f'{B}{N}/layers', exist_ok=True); open(f'{B}{N}/{N}.yy', 'w', encoding='utf-8', newline='').write(t)
capa = capas[0][:-4]
for i, f in enumerate(viejos):
    g = nuevo[f]; os.makedirs(f'{B}{N}/layers/{g}', exist_ok=True)
    ims[i].save(f'{B}{N}/{g}.png'); ims[i].save(f'{B}{N}/layers/{g}/{nuevo.get(capa, capa)}.png')
p = 'SMM_WE.yyp'; s = open(p, encoding='utf-8', newline='').read()
if N not in s:
    m = re.search(r'[^\n]*' + V + r'/' + V + r'\.yy[^\n]*\n', s); s = s.replace(m[0], m[0] + m[0].replace(V, N), 1)
    open(p, 'w', encoding='utf-8', newline='').write(s)
print('hecho')
