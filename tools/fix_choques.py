# Eventos de colisión: el motor compara cada objeto con todos los demás llamando a una función pesada. Con todo
# el nivel despierto (al jugar, al volver a editar y al guardar) son un millón de parejas por fotograma: antes se
# mira si sus cajas están separadas, que es una cuenta. Lo llama fix_rapido.py.
import re,sys
p=sys.argv[1];s=open(p,encoding='utf-8',errors='surrogateescape',newline='').read()
if '/*__choq*/' in s:print('choques: ya parcheado');sys.exit()
N=r'([\w$]+)'
f=re.search(r'\.prototype\.'+N+r'=function\('+N+','+N+r'\)\{if\(this!=\2&&!this\.marked&&!\2\.marked\)\{.{0,200}?if\(this\.'+N+r'\)this\.'+N+r'\(\);if\(\2\.\4\)\2\.\5\(\);.{0,120}?var [\w$]+=\2\.'+N+r';var [\w$]+=this\.\6;',s,re.S)
if not f:print('choques: SIN función');sys.exit(1)
mu,ei,fi,bb=f[1],f[4],f[5],f[6]
pat=re.compile(r'(for\(var '+N+r'=0;\2<'+N+r'\.length;\2\+\+\)\{var '+N+r'=\3\[\2\];if\(!\4\.marked&&\4\.active&&\(\4\.[\w$]+<=[\w$]+\)\)\{if\(\('+N+r'\.[\w$]+==\4\.[\w$]+\)&&\(\2<[\w$]+\)\)continue;)(if\(\5\.'+re.escape(mu)+r'\(\4,true\)\)\{)')
def por(m):
    t='/*__choq*/if(A.E||!A.B)A.F();if(Z.E||!Z.B)Z.F();var __ca=A.B,__cb=Z.B;if(__ca&&__cb&&(__cb.left>__ca.right+1||__cb.right+1<__ca.left||__cb.top>__ca.bottom+1||__cb.bottom+1<__ca.top))continue;'
    v={'A':m[5],'Z':m[4],'E':ei,'F':fi,'B':bb}
    return m[1]+re.sub(r'\b[AZEFB]\b',lambda k:v[k[0]],t)+m[6]
s,n=pat.subn(por,s)
if n!=1:print('choques: SIN bucle (%d)'%n);sys.exit(1)
open(p,'w',encoding='utf-8',errors='surrogateescape',newline='').write(s);print('choques: parcheado')
