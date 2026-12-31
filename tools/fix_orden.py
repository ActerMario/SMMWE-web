# Orden de los pasos (Begin Step, Step, End Step). En PC y Android van por tipo de objeto (y, dentro de cada tipo, por
# antigüedad); el motor web va del más nuevo al más viejo. En una partida en red entre web y nativo eso las separaba (la
# barrera de la cuenta atrás paraba a Mario antes de que calculase su animación en un sitio, y después en el otro).
# Solo se cambia mientras hay partida en red: jugando solo queda como siempre. Va después de fix_motor.py.
import sys, re
f = sys.argv[1]
s = open(f, encoding="utf8", errors="surrogateescape", newline="").read()
# Zonas que se duermen y despiertan (instance_activate_region / deactivate_region): en PC y Android entra lo que toca x+ancho;
# la web restaba un píxel, y lo que caía justo en el borde quedaba dormido en un sitio y despierto en el otro
if "/*zona*/" not in s:
    s, k = re.subn(r"(function instance_(?:de)?activate_region\([^{]*\{.{0,400}?;)([\w$]+)=([\w$]+)\+([\w$]+)-1;([\w$]+)=([\w$]+)\+([\w$]+)-1;", r"\1/*zona*/\2=\3+\4;\5=\6+\7;", s, flags=re.S)
    if k != 2: print("orden: zonas NO encontradas", k); sys.exit(1)
    open(f, "w", encoding="utf8", errors="surrogateescape", newline="").write(s); print("zonas: parcheadas")
# Caja de choque: en nativo la suma se guarda con precisión simple antes de redondear (259,50002 pasa a ser 259,5)
if "/*caja32*/" not in s:
    e = r"this\.[\w$]+\+this\.[\w$]+\*\([\w$]+\.[\w$]+-[\w$]+\.[\w$]+\)"
    s, k = re.subn(r"([\w$]+)\.(left|top)=([\w$]+)\((%s)\);\1\.(right|bottom)=\3\((%s)\+\((this\.[\w$]+\*\w+)\)\);" % (e, e), r"/*caja32*/\1.\2=\3(Math.fround(\4));\1.\5=\3(Math.fround(\6+(\7)));", s)
    if k != 2: print("orden: caja NO encontrada", k); sys.exit(1)
    open(f, "w", encoding="utf8", errors="surrogateescape", newline="").write(s); print("caja: precisión simple")
# with (objeto): PC y Android lo recorren del último al primero cuando hay tres o más (con uno o dos, del primero al último);
# la web, siempre del primero al último. También decide en qué orden se crean los objetos del nivel al empezar
if "function __conArray(" not in s:
    s, k = re.subn(r"(__yy__v\d+\s*=\s*)GetWithArray\(", r"\1__conArray(", s)
    if k < 1000: print("orden: with NO encontrado", k); sys.exit(1)
    s += ("\nfunction __conArray(o){var a=GetWithArray(o);if(a.length>2&&typeof global!='undefined'&&global.gmlmp_red&&yyGetBool(global.gmlmp_red))a.reverse();return a;}\n")
    open(f, "w", encoding="utf8", errors="surrogateescape", newline="").write(s); print("with:", k)
# Cuando varios objetos tocan a la vez, collision_rectangle y compañía devuelven uno cualquiera, distinto en cada motor: en una
# partida en red se elige siempre el más antiguo (igual que en nativo_mario.py). Solo donde se usa el objeto devuelto
if "function __toca(" not in s:
    s, k = re.subn(r"((?<![=!<>])=[ \t]*|\breturn[ \t]+)(collision_rectangle|collision_line|collision_point|instance_place|instance_position)\(\s*", r"\1__toca(\2, ", s)
    m = re.search(r"function ([\w$]+)\((?:[\w$]+,){3}[\w$]+\)\{var [^;]*;var [\w$]+=arguments;var [\w$]+=arguments\.length;.{0,1500}?return [\w$]+;\}(?=function)", s, re.S)
    if k < 600 or not m: print("orden: toca NO encontrado", k); sys.exit(1)
    t, q = re.subn(r"if\(([\w$]+)>0\)return \1;", r"if(\1>0){if(!__tocaS)return \1;if(!__tocaM||\1<__tocaM)__tocaM=\1;}", m[0])
    i = t.rindex("return "); t = t[:i] + "if(__tocaS&&__tocaM)return __tocaM;" + t[i:]
    if q != 2: print("orden: toca 2 NO encontrado", q); sys.exit(1)
    s = s[:m.start()] + t + s[m.end():]
    s += ("\nvar __tocaS=false,__tocaM=0;function __toca(f){var a=Array.prototype.slice.call(arguments,1);if(!(typeof global!='undefined'&&global.gmlmp_red&&yyGetBool(global.gmlmp_red)))return f.apply(this,a);"
          "__tocaS=true;__tocaM=0;try{return f.apply(this,a);}finally{__tocaS=false;__tocaM=0;}}\n")
    open(f, "w", encoding="utf8", errors="surrogateescape", newline="").write(s); print("toca:", k)
# Dormir y despertar: PC y Android lo hacen al acabar el evento, así que lo que se duerme y se despierta en el mismo evento no
# pierde su sitio; la web lo sacaba de la lista y lo ponía al final. Durante los pasos de una partida en red se hace igual (y ahorra trabajo)
if "function __suelta(" not in s:
    I = r"[\w$]+"
    def uno(q, a, b):
        global s
        s, k = re.subn(a, b, s, flags=re.S)
        if k != 1: print("orden: dormir NO encontrado:", q, k); sys.exit(1)
    m = re.search(r"function instance_deactivate_all\(%s,%s\)\{var %s=\[\];%s=(%s)\.(%s)\.%s;" % ((I,) * 7), s)
    n = re.search(r"function instance_activate_all\(%s\)\{var %s=\[\];%s=(%s)\.(%s)\.(%s);" % ((I,) * 6), s)
    if not m or not n: print("orden: dormir NO encontrado"); sys.exit(1)
    sala, act, dor, lis = m[1], m[2], n[2], n[3]
    R = re.escape
    uno("todo", r"(function instance_deactivate_all\([^{]*\{[^;]*;[^;]*;)(%s\.%s\.%s\(\);)(.{0,200}?\}else )(\{%s\.%s\.)" % (R(sala), R(act), I, R(sala), R(act)), r"\1if(!__dif)\2\3if(!__dif)\4")
    uno("todo 2", r"(function instance_activate_all\([^{]*\{[^;]*;%s=)(%s\.%s)\.(%s);" % (I, R(sala), R(dor), R(lis)), r'\1__dor(\2,"\3").\3;')
    for q in ("object", "region"):
        uno("activar " + q, r"(function instance_activate_%s\(.{0,400}?var %s=)(%s\.%s);" % (q, I, R(sala), R(dor)), r'\1__dor(\2,"%s");' % lis)
    uno("duerme", r"(\.prototype\.(%s)=function\((%s)\)\{)(if\(\3\.active\)\{this\.%s\.)" % (I, I, R(act)), r'\1if(__dif){if(\3.active){\3.active=false;\3.__pd=true;__pend.push([this,\3,"\2"]);}return;}\4')
    uno("despierta", r"(\.prototype\.%s=function\((%s)\)\{)(if\(!\2\.active\)\{this\.%s\.)" % (I, I, R(dor)), r"\1if(\2.__pd){\2.__pd=false;\2.active=true;return;}\3")
    s += ("\nvar __dif=false,__pend=[];function __dor(l,k){var a=l[k];if(!__pend.length)return l;var r={};r[k]=a.concat(__pend.filter(function(p){return p[1].__pd}).map(function(p){return p[1]}));return r;}"
          "\nfunction __suelta(){var l=__pend;__pend=[];for(var i=0;i<l.length;i++){var o=l[i][1];if(!o.__pd)continue;o.__pd=false;if(o.marked)continue;o.active=true;l[i][0][l[i][2]](o);}}\n")
    s = re.sub(r"if\(!__o\.marked&&__o\.active\)(%s=__o\.%s\(%s,%s,__o,__o\);)\}\}return" % ((I,) * 4), r"if(!__o.marked&&__o.active){__dif=true;\1__dif=false;if(__pend.length)__suelta();}}}return", s)
    open(f, "w", encoding="utf8", errors="surrogateescape", newline="").write(s); print("dormir: parcheado")
# Animación: en nativo la imagen y su velocidad van con 32 bits (9 x 0,3 pasa de 2,7; con 64 se queda en 2,6999999)
if "/*imagen32*/" not in s:
    s, k = re.subn(r"(function [\w$]+\(([\w$]+),[\w$]+,([\w$]+),[\w$]+\)\{var fps=.{0,260}?\2\.([\w$]+)=\2\.([\w$]+);\2\.\5=)\3;(.{0,160}?\2\.\5=)([\w$]+\.headPosition);", r"\1/*imagen32*/Math.fround(\3);\6Math.fround(\7);", s, flags=re.S)
    s, q = re.subn(r"(set image_speed\(([\w$]+)\)\{\2=)yyGetReal\(\2\);", r"\1Math.fround(yyGetReal(\2));", s)
    if k != 1 or q != 1: print("orden: imagen NO encontrada", k, q); sys.exit(1)
    open(f, "w", encoding="utf8", errors="surrogateescape", newline="").write(s); print("imagen: 32 bits")
# Choques: la web hace dos veces el choque de una misma pareja cuando el evento está también en un tipo superior; PC y Android, una
if "/*__choq*/" not in s: print("choques: en la segunda pasada (tras fix_choques)")
elif "function __yaChoco(" not in s:
    s, k = re.subn(r"(/\*__choq\*/.{0,420}?)(if\(([\w$]+)\.[\w$]+\(([\w$]+),true\)\)\{)(?=if\(\(\3\.solid\)\|\|\(\4\.solid\)\))", r"\1if(__chS&&__chS.has(__chC(\3,\4)))continue;\2if(__chS)__chS.add(__chC(\3,\4));", s, count=1, flags=re.S)
    s, q = re.subn(r"(function [\w$]+\(\)\{)(var __rL=__rapColis\()", r"\1__yaChoco();\2", s)
    if k != 1 or q != 1: print("orden: choques NO encontrados", k, q); sys.exit(1)
    s += ("\nvar __chS=null;function __chC(a,b){return a.id<b.id?a.id*4194304+b.id:b.id*4194304+a.id;}function __yaChoco(){__chS=(typeof global!='undefined'&&global.gmlmp_red&&yyGetBool(global.gmlmp_red))?new Set():null;}\n")
    open(f, "w", encoding="utf8", errors="surrogateescape", newline="").write(s); print("choques: una vez por pareja")
# Bordes: medidos en el motor nativo (8.000 casos). Preguntar por un TIPO de objeto recorta la línea por la derecha un píxel antes
# que preguntar por uno concreto; y el rectángulo sin precisión contra uno concreto cuenta el píxel entero del borde.
if "/*bordes*/" not in s:
    n = 0
    s, k = re.subn(r"(function collision_line(?:_list)?\(([\w$]+)(?:,[\w$]+){4},([\w$]+),[^)]*\)\{)", r"\1__tipo=__esTipo(\3);", s); n += k
    s, k = re.subn(r"(function collision_rectangle(?:_list)?\(([\w$]+)(?:,[\w$]+){4},([\w$]+),[^)]*\)\{)", r"\1__tipo=__esTipo(\3);", s); n += k
    q = re.search(r"\.prototype\.[\w$]+=function\(([\w$]+),([\w$]+),([\w$]+),([\w$]+),([\w$]+)\)\{if\(this\.marked\)return false;this\.[\w$]+\(\);var ([\w$]+)=this\.[\w$]+;var [\w$]+=false;var ([\w$]+)=-0\.00001;", s)
    if n != 4 or not q: print("orden: bordes NO encontrados", n, bool(q)); sys.exit(1)
    x1, y1, x2, y2, pr, caja, qt = q.groups(); z = s.index("};", q.end()); t = s[q.end():z]
    t, k1 = re.subn(r"if\(%s>\(%s\.right\+%s\)\)\{" % tuple(map(re.escape, (x2, caja, qt))), lambda m: "/*bordes*/var __d=(__tipo===1)?0:%s;if(%s>(%s.right+__d)){if(__tipo===1&&%s==%s){if(!(%s>=%s.top&&%s<%s.bottom+1))return false;%s=%s+1;}" % (qt, x2, caja, x1, x2, y2, caja, y2, caja, x1, x2), t)
    t, k2 = re.subn(r"\(%s\.right\+%s-%s\)" % tuple(map(re.escape, (caja, qt, x2))), lambda m: "(%s.right+__d-%s)" % (caja, x2), t)
    t, k3 = re.subn(r"%s=%s\.right\+%s;" % tuple(map(re.escape, (x2, caja, qt))), lambda m: "%s=%s.right+__d;" % (x2, caja), t)
    if (k1, k2, k3) != (1, 1, 1): print("orden: línea NO encontrada", k1, k2, k3); sys.exit(1)
    s = s[:q.end()] + t + s[z:]
    # rectángulo
    q = re.search(r"\.prototype\.[\w$]+=function\(([\w$]+),([\w$]+),([\w$]+),([\w$]+),([\w$]+)\)\{if\(this\.marked\)return false;this\.[\w$]+\(\);var [\w$]+=false;var ([\w$]+)=this\.[\w$]+;var [\w$]+=0;if\([\w$]+\)\{[\w$]+=1\.0;\}", s)
    if not q: print("orden: rectángulo NO encontrado"); sys.exit(1)
    pr, caja = q[5], q[6]; t = s[q.end():q.end() + 500]
    t, k = re.subn(r"\?([\w$]+)>%s\.(right|bottom):" % re.escape(caja), lambda m: "?(__tipo===2&&!%s?%s>=%s.%s+1:%s>%s.%s):" % (pr, m[1], caja, m[2], m[1], caja, m[2]), t)
    if k != 2: print("orden: rectángulo NO encontrado", k); sys.exit(1)
    s = s[:q.end()] + t + s[q.end() + 500:]
    s += ("\nvar __tipo=0;function __esTipo(o){if(!(typeof global!='undefined'&&global.gmlmp_red&&yyGetBool(global.gmlmp_red))||o instanceof Array)return 0;"
          "var n=yyGetInt32(o);return n>=100000?2:1;}\n")
    open(f, "w", encoding="utf8", errors="surrogateescape", newline="").write(s); print("bordes: como en nativo")
# Las posiciones que se dan a las funciones de choque también son de 32 bits en nativo (397+2,9999998 llega a 400 y toca el suelo)
if "/*f32*/" not in s:
    m = re.search(r"function place_meeting\([^)]*\)\{var [\w$]+=([\w$]+)\(", s)
    if not m: print("orden: place_meeting NO encontrado"); sys.exit(1)
    L = {m[1]: 2, "place_free": 2, "position_meeting": 2}
    for w in ("", "_list"):
        L.update({"collision_point" + w: 2, "collision_line" + w: 4, "collision_rectangle" + w: 4, "collision_ellipse" + w: 4, "collision_circle" + w: 3, "instance_position" + w: 2})
    L["instance_place_list"] = 2
    for fn, c in L.items():
        q = re.search(r"function %s\(([^)]*)\)\{" % re.escape(fn), s)
        if not q: print("orden: NO encontrada", fn); sys.exit(1)
        v = [z.strip() for z in q[1].split(",")][1:1 + c]
        s = s[:q.end()] + "/*f32*/" + "".join("%s=Math.fround(yyGetReal(%s));" % (z, z) for z in v) + s[q.end():]
    open(f, "w", encoding="utf8", errors="surrogateescape", newline="").write(s); print("choques: posiciones de 32 bits")
if "/*orden*/" in s: print("orden: ya parcheado"); sys.exit()
I = r"[A-Za-z_$][\w$]*"
tipo = re.findall(r"get object_index\(\)\{return [\w$]+\([\w$]+,this\.([\w$]+)\)", s)
if len(tipo) != 1: print("orden: tipo de objeto NO encontrado", len(tipo)); sys.exit(1)
tipo = tipo[0]
p = re.compile(r"(\.prototype\.(?P<hacer>%s)=function\((?P<a>%s),(?P<b>%s)\)\{\s*var (?P<r>%s)=true;if\((?P<sala>%s)\)\{var (?P<ev>%s)=(?P=a);if\((?P=ev)!=(?P<col>%s)\)(?P=ev)\|=(?P=b);var (?P<c>%s)=(?P<cont>%s)\+\+;var (?P<L>%s)=(?P<lista>[^;]+);)"
               r"(?=for\(var (?P<i>%s)=(?P=L)\.length-1;(?P=i)>=0;(?P=i)--\)\{var (?P<o>%s)=(?P=L)\[(?P=i)\];if\((?P=o)!==undefined&&!(?P=o)\.marked&&\((?P=o)\.(?P<creada>%s)<=(?P=c)\)\)\{var (?P<t>%s)=(?P=o)\.(?P<obj>%s);if\((?P=t)\.(?P<tiene>%s)\[(?P=ev)\]\))" % ((I,) * 16))
m = p.findall(s)
if len(m) != 1: print("orden: bucle NO encontrado", len(m)); sys.exit(1)
m = p.search(s); d = m.groupdict(); d["tipo"] = tipo
s = s[:m.end()] + ("/*orden*/if((%(a)s&0xf00)==0x300&&typeof global!='undefined'&&global.gmlmp_red&&yyGetBool(global.gmlmp_red)){"
    "var __P=[],__o,__g,__k,__i;for(__i=0;__i<%(L)s.length;__i++){__o=%(L)s[__i];"
    "if(__o!==undefined&&!__o.marked&&__o.%(creada)s<=%(c)s&&__o.%(obj)s.%(tiene)s[%(ev)s])(__P[__o.%(tipo)s]||(__P[__o.%(tipo)s]=[])).push(__o);}"
    "for(__k of Object.keys(__P)){__g=__P[__k];for(__i=0;__i<__g.length;__i++){__o=__g[__i];"
    "if(!__o.marked&&__o.active){__dif=true;%(r)s=__o.%(hacer)s(%(a)s,%(b)s,__o,__o);__dif=false;if(__pend.length)__suelta();}}}return %(r)s;}") % d + s[m.end():]
open(f, "w", encoding="utf8", errors="surrogateescape", newline="").write(s)
print("orden: parcheado")
