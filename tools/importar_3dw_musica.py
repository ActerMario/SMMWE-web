# Importa el pack de música de 3D World (zip con "Musicas (PC)/snd_NSMBU_*.ogg") como sonidos
# s3dw_<nombre> del proyecto, con los mismos ajustes que el sonido NSMBU original. En el juego, con el
# estilo 3D World activo, el runtime reproduce s3dw_<nombre> en lugar de <nombre> (fix_audio_3dw.py).
# Uso: python tools/importar_3dw_musica.py <zip>
import sys, os, re, zipfile

proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
z = zipfile.ZipFile(sys.argv[1])
p = os.path.join(proj, 'SMM_WE.yyp'); y = open(p, encoding='utf8', newline='').read()
nl = '\r\n' if '\r\n' in y else '\n'
n = 0
for f in sorted(z.namelist()):
    m = re.match(r'Musicas \(PC\)/(snd_\w+)\.ogg$', f)
    if not m:
        continue
    orig = m.group(1); nuevo = 's3dw_' + orig
    yy = os.path.join(proj, 'sounds', orig, orig + '.yy')
    if not os.path.exists(yy):
        print('sin sonido en el juego:', orig)
        continue
    s = open(yy, encoding='utf8').read()
    s = s.replace('"%Name":"' + orig + '"', '"%Name":"' + nuevo + '"').replace('"name":"' + orig + '"', '"name":"' + nuevo + '"')
    s = re.sub(r'"soundFile":"[^"]*"', '"soundFile":"' + nuevo + '"', s, count=1)   # algunos llevan extensión (.wav)
    d = os.path.join(proj, 'sounds', nuevo)
    os.makedirs(d, exist_ok=True)
    open(os.path.join(d, nuevo + '.yy'), 'w', encoding='utf8').write(s)
    open(os.path.join(d, nuevo), 'wb').write(z.read(f))
    if '"name":"%s"' % nuevo not in y:
        linea = '    {"id":{"name":"%s","path":"sounds/%s/%s.yy",},},' % (orig, orig, orig)
        assert linea in y, orig
        y = y.replace(linea, linea + nl + '    {"id":{"name":"%s","path":"sounds/%s/%s.yy",},},' % (nuevo, nuevo, nuevo), 1)
    n += 1
open(p, 'w', encoding='utf8', newline='').write(y)
print('sonidos', n)
