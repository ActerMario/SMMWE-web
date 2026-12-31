# Crea un objeto nuevo copiando el .yy de obj_toast. Los eventos salen de los .gml que ya haya en objects/<nombre>/.
# Uso: python tools/nuevo_objeto.py <nombre> <sprite|->
import sys, os, re
nombre, sprite = sys.argv[1], sys.argv[2]
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
dst = os.path.join(proj, 'objects', nombre)
s = open(os.path.join(proj, 'objects', 'obj_toast', 'obj_toast.yy'), encoding='utf8').read()
tipos = {'Create': 0, 'Destroy': 1, 'Alarm': 2, 'Step': 3, 'Mouse': 6, 'Other': 7, 'Draw': 8, 'CleanUp': 12}
ev = []
for f in sorted(os.listdir(dst)):
    m = re.match(r'([A-Za-z]+)_(\d+)\.gml$', f)
    if m:
        ev.append((tipos[m.group(1)], int(m.group(2))))
lineas = ''.join('    {"$GMEvent":"v1","%%Name":"","collisionObjectId":null,"eventNum":%d,"eventType":%d,"isDnD":false,"name":"","resourceType":"GMEvent","resourceVersion":"2.0",},\n' % (n, t) for t, n in sorted(ev))
s = re.sub(r'"eventList":\[\n.*?\n  \],', '"eventList":[\n' + lineas + '  ],', s, flags=re.S)
s = s.replace('obj_toast', nombre)
if sprite == '-':
    s = re.sub(r'"spriteId":\{.*?\},', '"spriteId":null,', s, flags=re.S)
else:
    s = s.replace('spr_notifications_toast', sprite)
open(os.path.join(dst, nombre + '.yy'), 'w', encoding='utf8').write(s)
p = os.path.join(proj, 'SMM_WE.yyp'); y = open(p, encoding='utf8', newline='').read()
nl = '\r\n' if '\r\n' in y else '\n'
linea = '    {"id":{"name":"obj_toast","path":"objects/obj_toast/obj_toast.yy",},},'
nueva = '    {"id":{"name":"%s","path":"objects/%s/%s.yy",},},' % (nombre, nombre, nombre)
if nueva not in y:
    y = y.replace(linea, linea + nl + nueva, 1)
    open(p, 'w', encoding='utf8', newline='').write(y)
print('creado', nombre, ev)
