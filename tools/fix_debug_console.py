# La versión web se compila en modo depuración (para que fix_image_index encuentre el código) y en ese
# modo el runtime intenta abrir su consola de depuración en otra ventana al arrancar; el navegador la
# bloquea y avisa de "ventana emergente bloqueada". Este parche no la abre.
import sys
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
a = "window.open('','gamemakerstudio_debugconsole_window'"
b = "null&&" + a
if b in s:
    print('consola de depuración: ya parcheada')
elif s.count(a) == 1:
    open(p, 'w', encoding='utf-8').write(s.replace(a, b))
    print('consola de depuración: desactivada')
elif s.count(a) == 0:
    print('consola de depuración: no aparece (compilación sin depuración)')
else:
    print('consola de depuración: NO encontrada (revisar el runtime)')
    sys.exit(1)
