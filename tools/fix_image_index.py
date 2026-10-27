# El runtime HTML5 recalcula image_index desde la posición de la secuencia y a veces deja 42.99999999
# en vez de 43; al dibujar se redondea hacia abajo y sale otra imagen (p. ej. el suelo del editor con
# esquinas verdes). Este parche ajusta al entero cuando la diferencia es solo error de coma flotante.
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
import re
m = re.search(r'_1J\.prototype\._s4=function\(_kF\)\{\s*this\._e73=_kF;\};', s)
a = m.group(0) if m else '@@'
b = '_1J.prototype._s4=function(_kF){var _r=Math.round(_kF);this._e73=(Math.abs(_kF-_r)<1e-6)?_r:_kF;};'
if b in s:
    print('image_index: ya parcheado')
elif s.count(a) == 1:
    open(p, 'w', encoding='utf-8').write(s.replace(a, b))
    print('image_index: parcheado')
else:
    print('image_index: NO encontrado (revisar el runtime)')
    sys.exit(1)
