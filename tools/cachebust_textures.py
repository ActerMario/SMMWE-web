# Añade ?v=<hora de compilación> a las páginas de texturas en SMM_WE.js, para que el navegador
# no use imágenes viejas de la caché con el código nuevo (sprites cortados de sitios equivocados).
import sys, re, time
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
v = str(int(time.time()))
s, n = re.subn(r'"(SMM_WE_texture_\d+\.png)(\?v=\d+)?"', lambda m: '"%s?v=%s"' % (m.group(1), v), s)
# Lo mismo con los .js de las extensiones (tph_*.js), que el juego carga sin versión
s, n2 = re.subn(r'"(tph_[A-Za-z0-9_]+\.js)(\?v=\d+)?"', lambda m: '"%s?v=%s"' % (m.group(1), v), s)
print('extensiones con versión:', n2)
open(p, 'w', encoding='utf-8').write(s)
print('texturas con versión:', n)
