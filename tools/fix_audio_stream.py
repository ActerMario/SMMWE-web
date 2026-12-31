# Sonidos "comprimidos en streaming" en HTML5: el motor descarga y descodifica el archivo CADA vez
# que suena (XMLHttpRequest + decodeAudioData), y por eso los efectos suenan un poco tarde.
# Este parche guarda el sonido ya descodificado la primera vez y las siguientes lo reproduce al
# instante. Solo se guardan sonidos cortos (< 20 s) y como mucho ~80 MB, para no llenar la memoria
# con la música.
import re, sys

js = sys.argv[1]
def sonando_m(t): return re.search(r'prototype\.play=function\(\)\{if\(g_WebAudioContext===null\)return;(?:this\.__pide=0;)?this\.(\w+)=true;', t).group(1)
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
# La primera vez tampoco se espera: al abrir el juego se van bajando de fondo los efectos cortos (archivos de
# hasta 60 KB, unos 7 MB en total; la música no). Se guardan sin descodificar, que ocupa poco, y al sonar
# solo falta descodificarlos (unos milisegundos).
import os
if '__sndRaw' in s:
    print('audio: descarga previa ya puesta')
else:
    m3 = re.search(r'const (\w+)=(\w+)\([^;]*\);var __c=window\.__sndCache.*?\}else\{(?=const \w+=new XMLHttpRequest)', s, re.S)
    m4 = re.compile(r'decodeAudioData\(\w+\)\.then\((\((\w+)\)=>\{.*?this\.start\(\2\);\})\);\};', re.S).search(s, m3.end()) if m3 else None
    if not m4:
        print('audio: NO se pudo poner la descarga previa'); sys.exit(1)
    url, fn = m3.group(1), m3.group(2)
    carpeta = os.path.dirname(os.path.abspath(js))
    cortos = sorted(f[:-4] for f in os.listdir(carpeta) if f.endswith('.ogg') and os.path.getsize(os.path.join(carpeta, f)) <= 60000)
    rama = ("const __r=window.__sndRaw&&window.__sndRaw[%s];if(__r){g_WebAudioContext.decodeAudioData(__r.slice(0)).then(%s);}else{" % (url, m4.group(1)))
    fin = s.index('.send();', m4.end())
    fin = s.index(';', fin + 8) + 1
    s = s[:m3.end()] + rama + s[m3.end():fin] + '}' + s[fin:]
    s += ('\n(function(){var L=new Set(%s);window.__sndRaw={};var t=setInterval(function(){'
          'if(document.readyState!=="complete"||typeof audio_sampledata==="undefined"||!audio_sampledata.length||!g_WebAudioContext)return;'
          'clearInterval(t);var U=[];for(var j=0;j<audio_sampledata.length;j++){try{var d=audio_sampledata[j];if(!d||d.kind!==1)continue;'
          'var u=%s(j);if(typeof u==="string"&&L.has(u.split("?")[0].split("/").pop().replace(/\\.\\w+$/,"")))U.push(u);}catch(e){}}'
          'var i=0,sig=function(){if(i>=U.length)return;var u=U[i++];if(window.__sndCache&&window.__sndCache["u"+u])return sig();'
          'fetch(u).then(function(r){return r.ok?r.arrayBuffer():null;}).then(function(b){if(b)window.__sndRaw[u]=b;}).catch(function(){}).then(sig);};'
          'for(var k=0;k<4;k++)sig();},1000);})();\n') % (__import__('json').dumps(cortos, separators=(',', ':')), fn)
    print('audio: descarga previa de %d efectos' % len(cortos))
# Si la descarga de una canción falla (un corte de un momento), el motor no la volvía a pedir y se quedaba muda
if '__sndOtra' in s:
    print('audio: reintentos ya puestos')
else:
    m5 = re.search(r'(const (\w+)=new XMLHttpRequest\(\);\2\.open\("GET",\w+,true\);\2\.responseType="arraybuffer";\2\.onload=\(\)=>\{const \w+=\2\.response;if\(\2\.status<200\|\|\2\.status>=300\)\{)(.*?)\2\.send\(\);', s, re.S)
    if not m5 or '__tk' not in m5.group(3) or m5.group(3).count('this.start(') != 1:
        print('audio: NO se pudieron poner los reintentos'); sys.exit(1)
    x = m5.group(2)
    cu, k = re.subn(r'(this\.start\(\w+\);\})\);', r'\1).catch(__sndOtra);', m5.group(3), count=1)
    if k != 1: print('audio: NO se pudieron poner los reintentos (2)'); sys.exit(1)
    s = (s[:m5.start()] + 'const __sndOtra=()=>{if(this.__tk!==__tk||this.%s!==true)return false;this.__re=(this.__re||0)+1;if(this.__re>8){this.__re=0;return false;}'
         'setTimeout(()=>{if(this.__tk===__tk&&this.%s===true)this.play();},250*this.__re);return true;};' % (sonando_m(s), sonando_m(s))
         + m5.group(1) + 'if(__sndOtra())return;' + cu + x + '.onerror=__sndOtra;' + x + '.send();' + s[m5.end():])
    print('audio: reintentos puestos')
open(js, 'w', encoding='utf8').write(s)
