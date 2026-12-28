# Música y sonidos del estilo 3D World: cuando está activo (global.e3dw_activo, scr_estilo_3dw), al
# reproducir un sonido que tiene versión s3dw_<nombre> (tools/importar_3dw_musica.py) el runtime carga
# el audio de esa versión. Solo se cambia de dónde sale el audio dentro de play(): la voz conserva el
# número del sonido original, así que audio_is_playing, audio_stop_sound, etc. siguen funcionando
# con el original (la música del nivel, por ejemplo) sin tocar el código GML.
import sys, re
p = sys.argv[1]
s = open(p, encoding='utf-8').read()
if '__s3dwJ' in s:
    print('audio 3dw: ya parcheado')
    sys.exit(0)
m = re.search(r'(\w+)\.prototype\.play=function\(\)\{if\(g_WebAudioContext===null\)return;(?:this\.\w+=0;)?this\.\w+=true;const \w+=\w+\(this\.(\w+)\);', s)
if not m:
    print('audio 3dw: NO encontrado (revisar el runtime)')
    sys.exit(1)
clase, campo = m.group(1), m.group(2)
ini = m.start()
fin = s.index(clase + '.prototype.', ini + 10)
cuerpo = s[ini:fin]
nuevo, n = re.subn(r'\(this\.' + campo + r'\)', '(__s3dwJ(this.' + campo + '))', cuerpo)
if n < 3:
    print('audio 3dw: esperaba 3 llamadas y hay', n)
    sys.exit(1)
ayuda = ('function __s3dwJ(j){if(typeof global==="undefined")return j;'
         'var q=global.gmle3dw_activo===true?"s3dw_":(global.gmlapariencia==3&&global.gmlestilo_3dw==2)?"snw_":"";'
         # voz de Luigi, Toad y Toadette: vl_, vt_, ve_ + el nombre del sonido que toca
         'var u=["","vl_","vt_","ve_"][Number(global.gmljugador)]||"";if(!q&&!u)return j;'
         'var M=window.__s3dwM||(window.__s3dwM={});var m=M[q+u]||(M[q+u]={});if(m[j]===undefined){var k=-1,r=j;'
         'try{var nm=audio_get_name(j),n0=nm;if(typeof nm==="string"){if(q)k=asset_get_index(q+nm);if(k>=0){r=k;nm=q+nm;}'
         'if(u){k=asset_get_index(u+nm);if(k<0)k=asset_get_index(u+n0);if(k>=0)r=k;}}}catch(e){}'
         'm[j]=r;}return m[j];}')
s = s[:ini] + ayuda + nuevo + s[fin:]
open(p, 'w', encoding='utf-8').write(s)
print('audio 3dw: parcheado (%d llamadas)' % n)
