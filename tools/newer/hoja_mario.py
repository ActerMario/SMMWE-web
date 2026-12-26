# Hoja para comparar: fila de NSMBU encima y la de Newer debajo. uso: hoja_mario.py <tiras> <grupo> <salida>
import sys,glob,os
from comp import fr
from PIL import Image,ImageDraw
d,g,s=sys.argv[1:4];L=sorted(glob.glob(f'{d}/spr_NSMBU_mario_{g}_*.png'));C=4;an=440;o=Image.new('RGB',(C*an,(len(L)+C-1)//C*98),(110,130,170));dr=ImageDraw.Draw(o)
for j,p in enumerate(L):
    n=os.path.basename(p).split('_Strip')[0];f=fr(n);N=len(f);t=Image.open(p);w=t.width//N;x,y=j%C*an,j//C*98;dr.text((x+2,y),n[16+len(g)+1:]+f' {N}',(255,255,255));m=min(N,max(1,an//(w+3)))
    for i in range(m):
        q=i*N//m;dr.rectangle;o.paste(f[q],(x+i*(w+3),y+12),f[q]);b=t.crop((q*w,0,q*w+w,t.height));o.paste(b,(x+i*(w+3),y+54),b)
o.save(s)
