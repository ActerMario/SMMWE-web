# 1) El sonido: el motor abre el audio con el búfer más pequeño posible y, cuando el juego se para un momento
#    (cambiar de apariencia sube varias texturas de golpe), se oía entrecortado. Se le da un poco más de margen.
# 2) sprite_prefetch: descodifica la imagen aparte (createImageBitmap) y la sube después, de una en una, sin parar el juego.
import re, sys

js = sys.argv[1]
s = open(js, encoding='utf8', errors='surrogateescape', newline='').read()
if '__cal' in s:
    print('calienta: ya parcheado')
else:
    a = s.count('g_WebAudioContext=new AudioContext()')
    m = re.search(r'if\((\w+)\.texture\.(\w+)\)\{(\w+)\(\1\.texture\.\2\);return 0;\}', s[s.index('function sprite_prefetch('):][:700])
    f = re.search(r'function ' + re.escape(m.group(3)) + r'\((\w+),\w+\)\{(?:if\(\1\.Image&&\1\.Image\.__pend\)\{[^}]*\})?if\(\1\.(\w+)\)return;', s) if m else None
    y = re.search(r'function (\w+)\((\w+)\)\{if\(!\2\.texture\.' + re.escape(m.group(2)) + r'\)\{', s) if m else None
    if a != 1 or not m or not f or not y:
        print('calienta: NO se encontró el código (¿cambió el motor?)', a, bool(m), bool(f)); sys.exit(1)
    s = s.replace('g_WebAudioContext=new AudioContext()', 'g_WebAudioContext=new AudioContext({latencyHint:0.06})')
    sube, tex = m.group(3), f.group(2)
    i = s.index('function sprite_prefetch(')
    s = s[:i] + ("var __cal=Promise.resolve();function __calienta(z){const g=z.Image;"
        "if(z.%(t)s)return;"
        "if(g&&g.__pend){if(!z.__cw){z.__cw=1;g.__pend();let n=0;const e=()=>{if(!z.%(t)s&&g.__pend&&n++<200)setTimeout(e,50);else{z.__cw=0;__calienta(z);}};if(n<200)setTimeout(e,50);}return;}"
        "if(!window.createImageBitmap||!(g instanceof HTMLImageElement)||!g.complete||!g.naturalWidth){%(s)s(z);return;}"
        "if(z.__cz)return;z.__cz=1;"
        "__cal=__cal.then(()=>z.%(t)s?null:createImageBitmap(g,{premultiplyAlpha:'none',colorSpaceConversion:'none'})).then(b=>{z.__cz=0;"
        "if(!b)return;if(!z.%(t)s&&z.Image===g){z.__bm=b;try{%(s)s(z);}finally{z.__bm=null;}}b.close();"
        "return new Promise(r=>setTimeout(r,40));}).catch(()=>{z.__cz=0;});}") % {'t': tex, 's': sube} + s[i:].replace(
        m.group(0), (y.group(1) + '(' + m.group(1) + ');' + m.group(0).replace(sube + '(', '__calienta(', 1).replace('return 0;', '')), 1)
    if '.__bm||' not in s:   # (Image es de solo lectura: al subirla se usa la ya descodificada si la hay)
        s, k = re.subn(r'(\.texImage2D\(\w+\.TEXTURE_2D,0,\w+\.RGBA,\w+\.RGBA,\w+\.UNSIGNED_BYTE,)(\w+)\.Image\);\}if\(', r'\1\2.__bm||\2.Image);}if(', s)
        if k != 1: print('calienta: NO se encontró la subida', k); sys.exit(1)
    open(js, 'w', encoding='utf8', errors='surrogateescape', newline='').write(s)
    print('calienta: parcheado')
