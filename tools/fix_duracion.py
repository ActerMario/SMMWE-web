# En HTML5, sprite_assign copia los dibujos pero no la duración de la animación: el sprite sigue dando la vuelta donde la
# daba el de antes (los ladrillos de 3D World pasaban 16 de sus 28 fotogramas). Se copia también, como en Windows y Android.
import re,sys
p=sys.argv[1];s=open(p,encoding='utf-8',errors='surrogateescape',newline='').read()
if '/*DURACION*/' in s:print('duracion: ya parcheado');sys.exit()
s,n=re.subn(r'(function sprite_assign\((?:(?!function ).)*?([\w$]+)\.width=([\w$]+)\.width;)',r'\1/*DURACION*/\2.sequence=\3.sequence;',s,count=1,flags=re.S)
if n!=1:print('duracion: NO ENCONTRADO');sys.exit(1)
open(p,'w',encoding='utf-8',errors='surrogateescape',newline='').write(s);print('duracion: parcheado')
