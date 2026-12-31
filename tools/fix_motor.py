# El motor HTML5 hace algunas cosas en otro orden que el de PC y Android; en una partida en red entre web y nativo cada
# fotograma tiene que salir igual en los dos.
#  - alarmas: en nativo van primero todas las alarmas 0 (por objeto, en orden), luego todas las 1... En la web iba
#    instancia por instancia, y la que otra ponía a 1 podía saltar un fotograma más tarde.
import sys, re
f = sys.argv[1]
s = open(f, encoding="utf8", errors="surrogateescape", newline="").read()
if "__azn" in s: print("motor: ya parcheado"); sys.exit()
I = r"[A-Za-z_$][\w$]*"
p = re.compile(r"function (%s)\(\)\{var (%s)=([^;]+);var (%s)=(%s\+\+);for\(var (%s)=0;\6<\2\.length;\6\+\+\)\{var (%s)=\2\[\6\];if\(!\7\.marked&&\(\7\.(%s)<=\4\)\)\{for\(var (%s)=0;\9<(%s);\9\+\+\)\{\s*"
               r"var event=(%s)\|\(\9\+1\);var (%s)=\7\.(%s);if\(\12\.(%s)\[event\]\)\{var (%s);\15=~~\(\7\.alarm\[\9\]\);if\(\15>=0\)\{\15--;\7\.alarm\[\9\]=\15;\}if\(\15===0\)\{\7\.(%s)\(\11\|\(\9\+1\),0,\7,\7\);\}\}\}\}\}\}" % ((I,) * 15))
p = re.compile(p.pattern.replace(r"\15", r"\g15").replace(r"\g15", r"(?P=ac)").replace(r"var (%s);(?P=ac)" % I, r"var (?P<ac>%s);(?P=ac)" % I))
m = p.findall(s)
hecho = "/*alarmas*/" in s
if len(m) != 1 and not hecho: print("motor: alarmas NO encontradas", len(m)); sys.exit(1)
if not hecho:
  # object_index no sirve para agrupar: es una referencia (un objeto) y todos caerían en el mismo grupo. Se usa su número
  tipo = re.findall(r"get object_index\(\)\{return [\w$]+\([\w$]+,this\.([\w$]+)\)", s)
  if len(tipo) != 1: print("motor: tipo de objeto NO encontrado", len(tipo)); sys.exit(1)
  tipo = tipo[0]
  m = p.search(s); fn, _, lista, _, cont, _, _, creada, _, n, ev, _, obj, tiene, _, hacer = m.groups()
  s = s[:m.start()] + ("function %(fn)s(){/*alarmas*/var L=%(lista)s,c=%(cont)s,P=[],i,t,k,o,e,a,g;"
    "for(i=0;i<L.length;i++){o=L[i];if(!o.marked&&o.%(creada)s<=c)(P[o.%(tipo)s]||(P[o.%(tipo)s]=[])).push(o);}"
    "var K=Object.keys(P);for(t=0;t<%(n)s;t++){e=%(ev)s|(t+1);for(k=0;k<K.length;k++){g=P[K[k]];if(!g[0].%(obj)s.%(tiene)s[e])continue;"
    "for(i=0;i<g.length;i++){o=g[i];if(o.marked||!o.active||!o.%(obj)s.%(tiene)s[e])continue;a=~~(o.alarm[t]);if(a>=0){a--;o.alarm[t]=a;}"
    "if(a===0)o.%(hacer)s(e,0,o,o);}}}}" % locals()) + s[m.end():]
# collision_rectangle: en nativo el rectángulo tiene que llegar al último píxel (izquierda <= bbox_right); en la web valía
# con quedarse a menos de uno
s, k = re.subn(r"(prototype\.(%s)=function\(\w+,\w+,\w+,\w+,\w+\)\{if\(this\.marked\)return false;this\.\w+\(\);var \w+=false;var (\w+)=this\.\3;var (\w+)=0;if\((\w+)\)\{\4=1\.0;\}var (\w+)=\w+\(\w+,\w+\);if\()\6>=\3\.right\+\4\)"
               r"(.{0,200}?var (\w+)=\w+\(\w+,\w+\);if\()\8>=\3\.bottom\+\4\)" % I,
               lambda m: "%s%s?%s>%s.right:%s>=%s.right)%s%s?%s>%s.bottom:%s>=%s.bottom)" % (m[1], m[5], m[6], m[3], m[6], m[3], m[7], m[5], m[8], m[3], m[8], m[3]), s, flags=re.S)
if k != 1: print("motor: rectángulo NO encontrado", k); sys.exit(1)
# La caja de choque: en nativo cada borde se redondea aparte; en la web el derecho y el de abajo salían del otro ya redondeado
s, k = re.subn(r"(\w+)\.(left|top)=(\w+)\((this\.\w+\+this\.\w+\*\(\w+\.\w+-\w+\.\w+\))\);\1\.(right|bottom)=\3\(\1\.\2\+", r"\1.\2=\3(\4);\1.\5=\3(\4+", s)
if k != 2: print("motor: caja NO encontrada", k); sys.exit(1)
# El azar: el mismo generador (WELL512) que en nativo, con la misma semilla y sacando los números igual
s += """
var __az=new Uint32Array(16),__azi=0,__azs=0;
function __azn(){var a=__az[__azi],c=__az[(__azi+13)&15],b=a^c^(a<<16)^(c<<15),d;c=__az[(__azi+9)&15];c^=c>>>11;a=__az[__azi]=b^c;a>>>=0;d=a^((a<<5)&0xDA442D24);__azi=(__azi+15)&15;a=__az[__azi];__az[__azi]=a^b^d^(a<<2)^(b<<18)^(c<<28);return __az[__azi];}
function __azm(n){var l=__azn(),h=__azn()&0x7fffffff;return n<=1048576?((h%n)*(4294967296%n)+l)%n:Number(((BigInt(h)<<32n)|BigInt(l))%BigInt(n));}
function random_set_seed(v){v=yyGetInt32(v);__azs=v;for(var i=0;i<16;i++){v=(Math.imul(v,214013)+2531011)>>>16;__az[i]=v;}__azi=0;return __azs;}
function random_get_seed(){return __azs;}
function randomize(){return random_set_seed((Date.now()*1000)|0);}
var randomise=randomize;randomize();
function random(v){return __azn()/4294967296*yyGetReal(v);}
function irandom(v){v=yyGetInt32(v);return v<0?-__azm(1-v):__azm(v+1);}
function random_range(a,b){a=yyGetReal(a);b=yyGetReal(b);if(a==b)return a;if(a>b){var t=a;a=b;b=t;}return a+__azn()/4294967296*(b-a);}
function irandom_range(a,b){a=yyGetInt32(a);b=yyGetInt32(b);if(a>b){var t=a;a=b;b=t;}return a+__azm(b-a+1);}
function choose(){return arguments.length?arguments[__azn()%arguments.length]:0;}
"""
open(f, "w", encoding="utf8", errors="surrogateescape", newline="").write(s)
print("motor: parcheado")
