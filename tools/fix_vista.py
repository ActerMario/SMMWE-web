# Opciones de Pantalla (scr_suave): al dibujar la cámara 0 se abre por los lados, pero para el código del juego
# sigue midiendo 384x216; y el ratón cuenta el lienzo entero.
import sys,re
p=sys.argv[1];s=open(p,encoding='utf-8').read()
RATON='if(window.__vistar){%s*=window.__vistar[0]*__vistak(0);%s*=window.__vistar[1]*__vistak(1);}'
VISTAK="""
function __vistak(i){var v=window.__vista;if(!v||!v[i])return 1;var c=g_pBuiltIn.view_camera[0],b=i?camera_get_view_height(c):camera_get_view_width(c);return b>0?b/(b+2*v[i]):1;}
"""
if '__vistar' in s and '__vistak' not in s:   # con el parche de antes
    s,k=re.subn(r'if\(window\.__vistar\)\{(\w+)\*=window\.__vistar\[0\];(\w+)\*=window\.__vistar\[1\];\}',lambda m:RATON%(m.group(1),m.group(2)),s)
    if k!=2: print('vista: raton NO encontrado',k);sys.exit(1)
    open(p,'w',encoding='utf-8').write(s+VISTAK);print('vista: raton parcheado');sys.exit()
if '__vistar' in s and 'window.__vistar[0]' in s: print('vista: ya parcheado');sys.exit()
def uno(pat,rep,n=1):
    global s
    s,k=re.subn(pat,rep,s)
    if k!=n: print('vista: NO encontrado',k,pat);sys.exit(1)
for f,op in(('x','+window.__vista[0]'),('y','+window.__vista[1]'),('width','-2*window.__vista[0]'),('height','-2*window.__vista[1]')):
    uno(r'(function camera_get_view_%s\((\w+)\)\{\s*var (\w+)=[^;]*;\s*if\(\3!=null\)\{\s*return )(\3\.\w+\(\));'%f,lambda m:m.group(1)+m.group(4)+'+((window.__vista&&yyGetInt32('+m.group(2)+')==yyGetInt32(g_pBuiltIn.view_camera[0]))?0'+op+':0);')
# (__vistak: al dibujar, la cámara ya está abierta y ese ensanche no se puede contar otra vez; si no, lo que se
# resalta al pasar el ratón por los menús se corría hacia los bordes)
uno(r'(\w+)=\1\*2\.0-1\.0;(\s*)(\w+)=\3\*2\.0-1\.0;',lambda m:m.group(0)+RATON%(m.group(1),m.group(3)),2)
s+=VISTAK
# La interfaz cubre siempre el lienzo entero (el motor la encajaba en la proporción de la imagen y en los menús, con
# franjas, salía aplastada)
uno(r'if\((\w+)&&(\w+)\)(\{\s*var w=(\w+);\s*var h=(\w+);\s*var (\w+),(\w+),(\w+);\s*\6=w/h;)',lambda m:'if('+m.group(1)+'&&'+m.group(2)+'&&!window.__vistar)'+m.group(3))
# En los portátiles con dos gráficas se pide al navegador la potente
uno(r'antialias:false,premultipliedAlpha:false',lambda m:'powerPreference:"high-performance",'+m.group(0))
open(p,'w',encoding='utf-8').write(s);print('vista: parcheado')
