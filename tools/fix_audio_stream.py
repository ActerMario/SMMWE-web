# Sonidos "comprimidos en streaming" en HTML5: el motor descarga y descodifica el archivo CADA vez
# que suena (XMLHttpRequest + decodeAudioData), y por eso los efectos suenan un poco tarde.
# Este parche guarda el sonido ya descodificado la primera vez y las siguientes lo reproduce al
# instante. Solo se guardan sonidos cortos (< 20 s) y como mucho ~80 MB, para no llenar la memoria
# con la música.
import re, sys

js = sys.argv[1]
s = open(js, encoding='utf8').read()
if '__sndCache' in s:
    print('audio streaming: ya parcheado'); sys.exit(0)

pat = re.compile(
    r'const (\w+)=new XMLHttpRequest\(\);\1\.open\("GET",(\w+),true\);\1\.responseType="arraybuffer";'
    r'\1\.onload=\(\)=>\{(.*?)g_WebAudioContext\.decodeAudioData\((\w+)\)\.then\(\((\w+)\)=>\{this\.start\(\5\);\}\);\};'
    r'\1\.send\(\);this\.\w+=\1;')
m = pat.search(s)
if not m:
    print('audio streaming: NO se encontró el código (¿cambió el motor?)'); sys.exit(1)
xhr, url, cuerpo, resp, buf = m.group(1), m.group(2), m.group(3), m.group(4), m.group(5)
cache = ("var __c=window.__sndCache||(window.__sndCache={_b:0});"
         "if(__c['u'+%s]){this.start(__c['u'+%s]);}else{" % (url, url))
guarda = ("if(%s.duration<20&&__c._b<80e6){__c['u'+%s]=%s;__c._b+=%s.length*%s.numberOfChannels*4;}this.start(%s);"
          % (buf, url, buf, buf, buf, buf))
nuevo = m.group(0).replace('this.start(%s);' % buf, guarda, 1)
s = s[:m.start()] + cache + nuevo + '}' + s[m.end():]
open(js, 'w', encoding='utf8').write(s)
print('audio streaming: sonidos cortos en caché')
