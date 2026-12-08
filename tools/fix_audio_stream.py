# Sonidos "comprimidos en streaming" en HTML5: el motor descarga y descodifica el archivo CADA vez
# que suena (XMLHttpRequest + decodeAudioData), y por eso los efectos suenan un poco tarde.
# Este parche guarda el sonido ya descodificado la primera vez y las siguientes lo reproduce al
# instante. Solo se guardan sonidos cortos (< 20 s) y como mucho ~80 MB, para no llenar la memoria
# con la música.
import re, sys

js = sys.argv[1]
s = open(js, encoding='utf8').read()
if '__sndCache' in s:
    print('audio streaming: ya parcheado')
else:
    pat = re.compile(
        r'const (\w+)=new XMLHttpRequest\(\);\1\.open\("GET",(\w+),true\);\1\.responseType="arraybuffer";'
        r'\1\.onload=\(\)=>\{(.*?)g_WebAudioContext\.decodeAudioData\((\w+)\)\.then\(\((\w+)\)=>\{this\.start\(\5\);\}\);\};'
        r'\1\.send\(\);this\.\w+=\1;')
    m = pat.search(s)
    if not m:
        print('audio streaming: NO se encontró el código (¿cambió el motor?)'); sys.exit(1)
    xhr, url, cuerpo, resp, buf = m.group(1), m.group(2), m.group(3), m.group(4), m.group(5)
    mf = re.search(r'prototype\.play=function\(\)\{if\(g_WebAudioContext===null\)return;this\.(\w+)=true;', s)
    if not mf:
        print('audio streaming: NO se encontró la marca de sonando (¿cambió el motor?)'); sys.exit(1)
    sonando = mf.group(1)
    # __tk: cada vez que la voz empieza un sonido nuevo cambia; si el sonido anterior termina de
    # descargarse/descodificarse después, ya no se mete en la voz (antes se colaba y al acabar cortaba
    # el sonido nuevo, porque los dos compartían el nodo de volumen).
    cache = ("var __c=window.__sndCache||(window.__sndCache={_b:0});const __tk=this.__tk=(this.__tk||0)+1;"
             "if(__c['u'+%s]){this.start(__c['u'+%s]);}else{" % (url, url))
    guarda = ("if(%s.duration<20&&__c._b<80e6){__c['u'+%s]=%s;__c._b+=%s.length*%s.numberOfChannels*4;}if(this.__tk===__tk&&this.%s===true)this.start(%s);"
              % (buf, url, buf, buf, buf, sonando, buf))
    nuevo = m.group(0).replace('this.start(%s);' % buf, guarda, 1)
    s = s[:m.start()] + cache + nuevo + '}' + s[m.end():]
    print('audio streaming: sonidos cortos en caché')
# Además: el final de una fuente vieja no debe desconectar la voz si ya suena otra fuente en ella
m2 = None if '__src' in s else re.search(r'this\.(\w+)\.onended=\((\w+)\)=>\{\s*this\.(\w+)=false;this\.\1=null;', s)
if m2:
    h = m2.group(1)
    s = s[:m2.start()] + ('const __src=this.%s;this.%s.onended=(%s)=>{if(this.%s!==__src)return;this.%s=false;this.%s=null;'
                         % (h, h, m2.group(2), h, m2.group(3), h)) + s[m2.end():]
    print('audio: fin de fuente protegido')
else:
    print('audio: fin de fuente ya protegido' if '__src' in s else 'audio: NO se encontró onended (¿cambió el motor?)')
open(js, 'w', encoding='utf8').write(s)
