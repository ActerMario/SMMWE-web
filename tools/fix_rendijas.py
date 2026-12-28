# Cierra las rendijas entre bloques pegados: en las páginas de texturas, el borde de cada pieza de suelo, puente o bloque
# que llega al filo de su dibujo se repite un píxel por fuera (a veces la tarjeta gráfica lee ese píxel y salía una línea).
import re,sys,os,glob
from PIL import Image
D=os.path.dirname(os.path.abspath(sys.argv[1]));s=open(sys.argv[1],encoding='utf-8',errors='surrogateescape').read()
tex=re.findall(r'"([^"]+)"',re.search(r'Textures: \[([^\]]*)\]',s)[1]);m=re.search(r'TPageEntries: \[(.*?)\n?\s*\]',s,re.S)[1]
E=[{k:float(v) for k,v in re.findall(r'(\w+): ?(-?[\d.]+)',e)} for e in re.findall(r'\{([^{}]*)\}',m)]
P={};n=0
for a in re.finditer(r'pName: ?"((?:sgl_)?(?:snw_|s3dw_)?spr_\w+)"(?=(?:(?!pName)[^{}])*?TPEntryIndex)',s):
    if not re.search(r'_(ground\d*|mp\d|ssp\d|bridge|pipe|block|brick|castle_tile)(_|$)',a[1]):continue
    for i in re.search(r'TPEntryIndex: \[([^\]]*)\]',s[a.end():a.end()+20000])[1].split(','):
        e=E[int(i)];x,y,w,h=(int(e[k]) for k in 'xywh');t=int(e['tp'])
        if w<2 or h<2 or tex[t].startswith('hd') or '/hd' in tex[t]:continue
        if t not in P:P[t]=Image.open(os.path.join(D,tex[t].split('?')[0])).convert('RGBA')
        g=P[t];W,H=g.size
        if e['XOffset']==0 and x>0:g.paste(g.crop((x,y,x+1,y+h)),(x-1,y))
        if e['XOffset']+e['CropWidth']>=e['ow'] and x+w<W:g.paste(g.crop((x+w-1,y,x+w,y+h)),(x+w,y))
        if e['YOffset']==0 and y>0:g.paste(g.crop((x,y,x+w,y+1)),(x,y-1))
        if e['YOffset']+e['CropHeight']>=e['oh'] and y+h<H:g.paste(g.crop((x,y+h-1,x+w,y+h)),(x,y+h))
        n+=1
for t,g in P.items():g.save(os.path.join(D,tex[t].split('?')[0]),optimize=False,compress_level=9)
print('rendijas: %d piezas en %d páginas'%(n,len(P)))
