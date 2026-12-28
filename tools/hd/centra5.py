# iconos de los botones redondos de la rueda, centrados
import numpy as np
from PIL import Image
for n,N,q in(('spr_header_icons',4,1),('spr_rueda_sonidos_boton',5,2)):
    for i in range(N):
        p=f'ui/{n}/{i}.png';A=np.array(Image.open(p).convert('RGBA'));L=A.shape[0]
        o=(A[...,3]>200)&(A[...,:3].astype(int).sum(-1)<330);xs=np.nonzero(o.any(0))[0];ys=np.nonzero(o.any(1))[0]
        # caja del dibujo entero (también sus partes claras)
        x0,x1,y0,y1=xs[0]-q,xs[-1]+q,ys[0]-q,ys[-1]+q
        dx=int(round((L-1-xs[0]-xs[-1])/2/q))*q;dy=int(round((L-1-ys[0]-ys[-1])/2/q))*q
        if n=='spr_header_icons' and i==2:dx=1
        if not dx and not dy:continue
        c=A[y0:y1+1,x0:x1+1].copy();f=A[L//2,3*q].copy();A[y0:y1+1,x0:x1+1]=f;A[y0+dy:y1+1+dy,x0+dx:x1+1+dx]=c
        Image.fromarray(A).save(p);print(n,i,dx,dy)
o=Image.new('RGB',(1500,220),(130,130,130))
for i in range(4):a=Image.open(f'ui/spr_header_icons/{i}.png').convert('RGBA').resize((176,176),0);o.paste(a,(5+i*185,10),a)
for i in range(4):a=Image.open(f'ui/spr_rueda_sonidos_boton/{i}.png').convert('RGBA').resize((176,176),0);o.paste(a,(750+i*185,10),a)
o.save('tit/ce.png')
