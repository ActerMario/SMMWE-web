import json,os,sys,shutil
import numpy as np
from PIL import Image
from concurrent.futures import ProcessPoolExecutor
A='D:/Neizan/SMMWE2/proyecto/sprites/';S='D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-HD/sprites/';D='D:/Temp/hd/vn/'
R=json.load(open('D:/Temp/hd/vene.json'))
ES=json.load(open('D:/Neizan/SMMWE2/herramientas/gm/sprites_hd_escala.json'))
def caja(L):
    B=[b for b in (Image.open(p).convert('RGBA').getchannel('A').point(lambda v:255*(v>40)).getbbox() for p in L) if b]
    return min(b[0] for b in B),min(b[1] for b in B),max(b[2] for b in B),max(b[3] for b in B)
def una(s):
    (w2,h2,x2,y2,f2),(w,h,xo,yo,f)=R[s];k0=1/ES.get(s,.5)
    if k0!=2:
        bo=caja([S+s+'/'+i+'.png' for i in f]);bn=caja([A+s+'/'+i+'.png' for i in f2])
        x2=(bn[0]+bn[2])/2-k0*((bo[0]+bo[2])/2-xo);y2=bn[3]-k0*(bo[3]-yo)
        g=2/k0;w2=round(w2*g);h2=round(h2*g);xx,yy=round(x2*g),round(y2*g)
    else: xx,yy=x2,y2
    O2=(x2,y2);x2,y2=xx,yy
    # lienzo común en píxeles del juego, con el origen en el mismo punto
    l=max(xo,(x2+1)//2);t=max(yo,(y2+1)//2);W=l+max(w-xo,(w2-x2+1)//2)+1;H=t+max(h-yo,(h2-y2+1)//2)+1
    def pm(a):a=np.asarray(a).astype(np.float32);a[...,:3]*=a[...,3:]/255;return a
    a=[]
    for i in f:
        c=Image.new('RGBA',(W,H));c.paste(Image.open(S+s+'/'+i+'.png').convert('RGBA'),(l-xo,t-yo));a.append(pm(c))
    b=[]
    for i in f2:
        c=Image.new('RGBA',(W*2,H*2));c.paste(Image.open(A+s+'/'+i+'.png').convert('RGBA').resize((w2,h2)),(2*l-x2,2*t-y2));b.append(pm(c.resize((W,H),Image.BOX)))
    b=np.stack(b);os.makedirs(D+s,exist_ok=True);r=[];n,m=len(f),len(f2)
    for i,q in enumerate(a):
        u=max(1,(q[...,3]>40).sum());d=np.abs(b-q).mean(3).sum((1,2))/np.maximum(u,(b[...,3]>40).sum((1,2)))
        # a igualdad, el que toca por su sitio en la animación
        e=i*m/n;pen=np.abs(np.arange(m)-e)/m*6 if m!=n else (np.arange(m)!=i)*8.
        k=int(np.argmin(d+pen));r.append((k,round(float(d[k]),1)));shutil.copy(A+s+'/'+f2[k]+'.png',D+s+'/%d.png'%i)
    json.dump({'xo':xo,'yo':yo,'x2':O2[0],'y2':O2[1],'k':k0},open(D+s+'/o.json','w'))
    return s,n,m,r
if __name__=='__main__':
    shutil.rmtree(D,ignore_errors=True)
    with ProcessPoolExecutor(8) as p:o=list(p.map(una,R,chunksize=8))
    json.dump(o,open('D:/Temp/hd/casado.json','w'))
    v=sorted(((np.mean([x[1] for x in r]),s,n,m) for s,n,m,r in o),reverse=True)
    print(len(v),np.percentile([x[0] for x in v],[10,50,75,90,95]));json.dump([x[1] for x in v[:75]],open('D:/Temp/hd/peor.json','w'))
