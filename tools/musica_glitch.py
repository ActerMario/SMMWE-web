# Música del tema glitch: dos copias (la segunda empieza más tarde) de la de Cielo de cada estilo (y la de su editor) reproducida a 0,6 de velocidad,
# como un disco a menos revoluciones (baja el tono ~8,8 semitonos y el tempo a 0,6), que es lo que se
# mide en la versión glitch de la atlética de SMW que trajo el usuario. El cambio se hace con la FFT de la
# canción entera (interpolación circular), así que el bucle sigue empalmando perfecto.
# Uso: python tools/musica_glitch.py <carpeta con los .wav de Cielo>
#   (wav sacados de build/html5/html5game/*.mp3: snd_SMB_music_sky, snd_SMB_editor_sky, ...)
import sys, os, re, wave, shutil
import numpy as np

VEL = 0.6
RETRASO = 10.84 / 90.76
proj = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
src = sys.argv[1]
# sonido nuevo <- wav de origen
TABLA = {
    'snd_music_glitch_smb1': 'snd_SMB_music_sky', 'snd_music_glitch_smb1_editor': 'snd_SMB_editor_sky',
    'snd_music_glitch_smb3': 'snd_SMB3_music_sky', 'snd_music_glitch_smb3_editor': 'snd_SMB3_editor_sky',
    'snd_music_glitch_editor': 'snd_editor_sky',   # SMW: la música es la del usuario (snd_music_glitch)
    'snd_music_glitch_nsmbu': 'snd_NSMBU_music_sky', 'snd_music_glitch_nsmbu_editor': 'snd_NSMBU_editor_sky',
    'snd_music_glitch_newer': 'snw_snd_NSMBU_music_sky', 'snd_music_glitch_newer_editor': 'snw_snd_NSMBU_editor_sky',
    'snd_music_glitch_3dw': 's3dw_snd_NSMBU_music_sky', 'snd_music_glitch_3dw_editor': 's3dw_snd_NSMBU_editor_sky',
}


def lento(x):
    n = len(x); m = int(round(n / VEL))
    X = np.fft.rfft(x, axis=0)
    Y = np.zeros((m // 2 + 1, x.shape[1]), complex)
    k = min(len(X), len(Y))
    Y[:k] = X[:k]
    return np.fft.irfft(Y, n=m, axis=0) * (m / n)


yp = os.path.join(proj, 'SMM_WE.yyp')
y = open(yp, encoding='utf8', newline='').read()
nl = '\r\n' if '\r\n' in y else '\n'
modelo = 'snd_music_glitch'
for nuevo, orig in TABLA.items():
    if len(sys.argv) > 2 and not re.search(sys.argv[2], nuevo): continue
    w = wave.open(os.path.join(src, orig + '.wav'))
    sr, ch = w.getframerate(), w.getnchannels()
    x = np.frombuffer(w.readframes(w.getnframes()), dtype=np.int16).reshape(-1, ch).astype(np.float64)
    z = lento(x)
    # "doble": una segunda copia que empieza más tarde, como en la del usuario (allí la copia va 10,84 s
    # detrás en una vuelta de 90,76 s: el mismo trozo de vuelta aquí). Circular, así el bucle sigue empalmando
    z = z + np.roll(z, int(len(z) * RETRASO), axis=0)
    z = z / np.abs(z).max() * 30000
    d = os.path.join(proj, 'sounds', nuevo)
    os.makedirs(d, exist_ok=True)
    o = wave.open(os.path.join(d, nuevo), 'wb'); o.setnchannels(ch); o.setsampwidth(2); o.setframerate(sr)
    o.writeframes(np.clip(z, -32768, 32767).astype(np.int16).tobytes()); o.close()
    s = open(os.path.join(proj, 'sounds', modelo, modelo + '.yy'), encoding='utf8').read().replace('"%s"' % modelo, '"%s"' % nuevo)
    s = re.sub(r'"sampleRate":\d+', '"sampleRate":%d' % sr, s)
    open(os.path.join(d, nuevo + '.yy'), 'w', encoding='utf8').write(s)
    if '"name":"%s"' % nuevo not in y:
        l = '    {"id":{"name":"%s","path":"sounds/%s/%s.yy",},},' % (modelo, modelo, modelo)
        y = y.replace(l, l + nl + '    {"id":{"name":"%s","path":"sounds/%s/%s.yy",},},' % (nuevo, nuevo, nuevo), 1)
    print(nuevo, '%.1f s -> %.1f s' % (len(x) / sr, len(z) / sr))
open(yp, 'w', encoding='utf8', newline='').write(y)
