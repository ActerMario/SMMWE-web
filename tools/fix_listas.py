# Las listas del motor buscan cada objeto recorriéndolas entera con ==: al empezar un nivel se borran
# miles de objetos y el juego se paraba medio segundo. Con objetos se busca con indexOf (nativo).
import re,sys
p=sys.argv[1];s=open(p,encoding='utf-8').read()
if '__listaPos' in s:print('listas: ya parcheado');sys.exit()
s,n=re.subn(r'for\(var (\w+)=0;\1<this\.(\w+)\.length;\1\+\+\)\{if\(this\.\2\[\1\]==(\w+)\)',r'for(var \1=__listaPos(this.\2,\3);\1<this.\2.length;\1++){if(this.\2[\1]==\3)',s)
s+='\nfunction __listaPos(l,o){if(typeof o!=="object"||o===null)return 0;var i=l.indexOf(o);return i<0?l.length:i;}\n'
open(p,'w',encoding='utf-8').write(s);print('listas: parcheado (%d)'%n)
