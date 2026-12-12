# El sprite_assign del runtime HTML5 copia la caja de colisión desde el sprite entero en vez de
# desde su caja (this._nI._4j(_pk) en lugar de _4j(_pk._nI)), así que el sprite asignado se queda
# con bbox undefined: sprite_get_bbox_* devuelve undefined y la física de los enemigos da error
# ("undefined value in expression"). Lo usa el estilo 3D World (scr_estilo_3dw).
import sys, re
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
m = re.search(r'(function sprite_assign\(\w+,\w+\)\{[^}]*?(\w+)\.(\w+)=new \w+\(\);\2\.\3\.(\w+)\()(\w+)(\);)', s)
if m and m.group(5) + '.' + m.group(3) not in m.group(0):
    nuevo = m.group(1) + m.group(5) + '.' + m.group(3) + m.group(6)
    s = s[:m.start()] + nuevo + s[m.end():]
    open(p, 'w', encoding='utf-8').write(s)
    print('sprite_assign: parcheado')
elif re.search(r'function sprite_assign\(\w+,\w+\)\{[^}]*?\.\w+=new \w+\(\);\w+\.(\w+)\.\w+\(\w+\.\1\);', s):
    print('sprite_assign: ya parcheado')
else:
    print('sprite_assign: NO encontrado (revisar el runtime)')
    sys.exit(1)
