# El motor HTML5 repite en cada fotograma trabajo que no hace falta: mira los ~2000 tipos de objeto por si alguno usa
# el ratón o choca (aunque no estén en el nivel) y el volumen de los ~1500 sonidos (aunque no suenen). En móviles era la
# cuarta parte del tiempo. Aquí se hace lo mismo, pero solo con lo que existe. No cambia nada del juego.
# Los nombres del motor cambian en cada compilación: se buscan por la forma del código.
import re,sys
p=sys.argv[1];s=open(p,encoding='utf-8',errors='surrogateescape',newline='').read()
if '__rapColis' in s:print('rapido: ya parcheado');sys.exit()
N=r'([\w$]+)';mal=[]
def cambia(que,patron,por):
    global s
    s,n=re.subn(patron,por,s,flags=re.S if que.startswith('variable') else 0)
    if n!=1:mal.append('%s (%d)'%(que,n))
# choques: la lista de parejas se prepara una vez, y las parejas sin nadie en el nivel se saltan
cambia('choques',r'for\(var '+N+r' in '+N+r'\)\{if\(!\2\.hasOwnProperty\(\1\)\)continue;var '+N+r'='+N+r'\.'+N+r'\(\1\);var '+N+r'=\3\.'+N+r'\(\);var '+N+r'='+N+r'\+\+;',
 r'var __rL=__rapColis(\2,\4,"\5");for(var __ri=0;__ri<__rL.length;__ri++){var \1=__rL[__ri][0];var \3=__rL[__ri][1];var \6=\3.\7();if(\6.length===0)continue;var \8=\9++;')
m=re.search(r'__rapColis\((?!t,)([\w$]+),',s)
if m:
    T=re.escape(m[1])
    cambia('choques 2',r'var '+N+r'='+T+r'\[([\w$]+)\];(\s*)for\(var '+N+r' in \1\)\{if\(!\1\.hasOwnProperty\(\4\)\)continue;var '+N+r'=\1\[\4\];var '+N+r'=[\w$]+\.[\w$]+\(\5\);var '+N+r'=\6\.',
     r'var \1=__rL[__ri][2];\3for(var \4=0;\4<\1.length;\4++){var \6=\1[\4];var \7=\6.')
s+='\nvar __rapC=null,__rapT=null;function __rapColis(t,o,f){if(__rapC&&__rapT===t)return __rapC;var r=[];for(var a in t){if(!t.hasOwnProperty(a))continue;var h=[];for(var b in t[a])if(t[a].hasOwnProperty(b))h.push(o[f](t[a][b]));r.push([a,o[f](a),h]);}if(r.length){__rapC=r;__rapT=t;}return r;}\n'
# ratón: solo los tipos de objeto con algún evento de ratón
m=re.search(r'var '+N+r'=([\w$]+\.[\w$]+\(\));for\(var '+N+r'=0;\3<\1\.length;\3\+\+\)\{var '+N+r'=\1\[\3\];if\(\4==undefined\)continue;var '+N+r'=\4\.'+N+r';if\((\5\[[\w$]+\](?:\|\|\5\[[\w$]+\]){9,})\)',s)
if m:
    ev=','.join(re.findall(r'\[([\w$]+)\]',m[7]));a='var %s=%s;'%(m[1],m[2])
    s=s[:m.start()]+'var %s=__rapRaton(%s,"%s",[%s]);'%(m[1],m[2],m[6],ev)+s[m.start()+len(a):]
    s+='\nvar __rapR=null,__rapN=-1;function __rapRaton(l,k,e){if(__rapR&&__rapN===l.length)return __rapR;var r=[];for(var i=0;i<l.length;i++){var o=l[i];if(o==undefined)continue;var t=o[k];if(e.some(function(x){return t[x]}))r.push(o);}__rapR=r;__rapN=l.length;return r;}\n'
else:mal.append('raton')
if m:s=s.replace('if('+m[7]+')','if(true)',1)   # (la lista ya viene filtrada)
# ¿existe esta variable en este objeto? Con un objeto concreto no hace falta montar una lista
g=re.search(r'function GetWithArray\(([\w$]+)\)\{.*?var ([\w$]+)=([\w$]+)\.([\w$]+)\(\1\);if\(\2!=null\)\{[^}]*\}else \{var ([\w$]+)=([\w$]+)\.([\w$]+)\(\1\);',s,re.S)
if g:cambia('variable_instance_exists',r'(function variable_instance_exists\([^{]*\{.{0,420}?else \{)([\w$]+)=GetWithArray\(([\w$]+)\);\}',lambda m:'%svar __ro=%s>=100000?%s.%s(%s):null;%s=__ro?[__ro]:GetWithArray(%s);}'%(m[1],m[3],g[6],g[7],m[3],m[2],m[3]))
else:mal.append('GetWithArray')
# volumen de los sonidos: el que ya llegó a su valor no se vuelve a calcular
m=re.search(r'([\w$]+)\.prototype\.set ?=function\(([\w$]+),([\w$]+)=0\)\{',s)
if m:
    s=s[:m.end()]+'this.__rq=false;'+s[m.end():]
    cambia('volumen',re.escape(m[1])+r'\.prototype\.([\w$]+)=function\(\)\{const currentTime=performance\.now\(\);if\(currentTime>=this\.([\w$]+)\)\{',m[1]+r'.prototype.\1=function(){if(this.__rq)return this.'+re.search(r'this\.([\w$]+)=',s[m.end()+16:m.end()+200].split('{',1)[1])[1]+r';const currentTime=performance.now();if(currentTime>=this.\2){this.__rq=true;')
else:mal.append('volumen set')
# animaciones: lo que está parado (image_speed 0) y no ha cambiado desde el fotograma anterior no se recalcula
m=re.search(r'var '+N+r'='+N+r'\.'+N+r'\(([\w$]+)\.sprite_index\);if\(\1\?\.sequence!=null\)\{',s)
if m:
    o,u=m[4],m[1];z=s[m.end():m.end()+2500];h=re.search(r'([\w$]+)\('+re.escape(o)+','+re.escape(u)+r',\('+re.escape(o)+r'\.([\w$]+)\+\([^;]*?\)\),false\);',z)
    if h:
        q=m.end()+h.end();s=s[:m.end()]+'if(%s.image_speed===0&&%s.__rU===%s&&%s.__rH===%s.%s&&%s.__rI===%s.image_index)continue;'%(o,o,u,o,o,h[2],o,o)+s[m.end():q]+'if(%s.image_speed===0){%s.__rU=%s;%s.__rH=%s.%s;%s.__rI=%s.image_index;}'%(o,o,u,o,o,h[2],o,o)+s[q:]
    else:mal.append('animacion 2')
else:mal.append('animacion')
# fotograma de un sprite: casi siempre es el que toca por su número
cambia('fotograma',r'(\.prototype\.[\w$]+=function\(([\w$]+)\)\{var ([\w$]+)=\{\};if\(this\.([\w$]+)==0\)return;)(\s*var start=0,end=this\.\4;var index=\(start\+end\)>>1;var length;while\(index!=start\)\{length=this\.([\w$]+)\[index\]\.([\w$]+)\?\(index\+1<this\.\4\?this\.\6\[index\+1\]\.([\w$]+):Number\.MAX_SAFE_INTEGER\):this\.\6\[index\]\.([\w$]+);if\([^{]*\{\3\.([\w$]+)=this\.\6\[index\];if\(index<this\.\4-1\)\3\.post=)',
 r'\1var __rg=\2|0;if(__rg>=0&&__rg<this.\4){var __rk=this.\6[__rg];if(!__rk.\7&&__rk.\8<=\2&&__rk.\8+__rk.\9>\2){\3.\g<10>=__rk;if(__rg<this.\4-1)\3.post=this.\6[__rg+1];return \3;}}\5')
# operaciones con números normales, sin dar rodeos
def pon(f,args,cod):
    cambia(f,r'function '+f+r'\(([\w$]+)'+(r',\s*([\w$]+)' if args==2 else '')+r'\)\{',lambda m:m[0]+cod.replace('A',m[1]).replace('B',m[2] if args==2 else ''))
D='if(typeof A==="number"&&typeof B==="number")return '
pon('yyfequal',2,D+'A===B||Math.abs(A-B)<=g_GMLMathEpsilon;');pon('yyfless',2,D+'A-B<-g_GMLMathEpsilon;');pon('yyfgreater',2,D+'A-B>g_GMLMathEpsilon;')
pon('yyflessequal',2,D+'A===B||A-B<=g_GMLMathEpsilon;');pon('yyfgreaterequal',2,D+'A===B||A-B>=-g_GMLMathEpsilon;')
pon('yyfplus',2,D+'A+B;');pon('yyfminus',2,D+'A-B;');pon('yyftime',2,D+'A*B;')
pon('yyGetReal',1,'if(typeof A==="number")return A;');pon('yyGetInt32',1,'if(typeof A==="number")return ~~A;');pon('yyGetBool',1,'if(typeof A==="boolean")return A;')
open(p,'w',encoding='utf-8',errors='surrogateescape',newline='').write(s)
print('rapido: parcheado'+(' SIN: '+', '.join(mal) if mal else ''))

import os,subprocess
sys.stdout.flush()
subprocess.run([sys.executable,os.path.join(os.path.dirname(os.path.abspath(__file__)),"fix_choques.py"),p])
