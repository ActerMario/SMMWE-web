# Sprites de NSMBU sin versión HD que son otro nuestro volteado, girado o de otro color: salen de la versión HD de ese otro. Escribe en rs/
import os,sys,json,shutil
exec(open('hojainv.py',encoding='utf8').read().split("L=[a for a")[0])
import numpy as np
from concurrent.futures import ThreadPoolExecutor as TP
P=R2;K=2
HD={}
for f in("spr","vn","nw"):
    for d in os.listdir(f):
        if 'NSMBU' in d or f=='nw':HD[d]=f+'/'+d+'/'
def lee(s):
    try:return s,[np.array(a) for a in fr(s)]
    except Exception:return s,[]
def bb(a):
    y,x=np.nonzero(a[...,3]>60);return (x.min(),y.min(),x.max()+1,y.max()+1) if len(y) else None
T=[lambda a:a,lambda a:a[::-1],lambda a:a[:,::-1],lambda a:a[::-1,::-1],lambda a:np.rot90(a),lambda a:np.rot90(a,3),lambda a:np.rot90(a)[::-1],lambda a:np.rot90(a,3)[::-1]]
def hdfull(s,j,W,H):   # fotograma HD puesto en el lienzo a x2, con 4 px de margen
    d=HD[s];p=d+'%d.png'%j
    if not os.path.exists(p):return None
    a=Image.open(p).convert('RGBA');J=json.load(open(d+'o.json')) if os.path.exists(d+'o.json') else None
    k=J['k'] if J else a.width/W;dx,dy=(J['xo']-J['x2']/k,J['yo']-J['y2']/k) if J else (0,0)
    if abs(k-2)>.01:return None
    c=Image.new('RGBA',(W*2+80,H*2+80));c.paste(a,(round(dx*2)+40,round(dy*2)+40));return np.array(c)
def color(h,sl,tl):   # cambia los colores como cambian en los dibujos pequeños
    m=(sl[...,3]>200)&(tl[...,3]>200);a=sl[m][:,:3].astype(float);b=tl[m][:,:3].astype(float)
    if len(a)<8:return h
    v=h[...,3]>0;q,inv=np.unique(h[v][:,:3],axis=0,return_inverse=True);D=((q[:,None].astype(float)-a[None])**2).sum(2);n=min(6,len(a));ix=np.argsort(D,1)[:,:n];w=1/(np.take_along_axis(D,ix,1)+30);w/=w.sum(1,keepdims=True)
    y=(q+((b-a)[ix]*w[...,None]).sum(1)).clip(0,255);O=h.copy();O[v,:3]=y[inv.ravel()].astype(np.uint8);return O
if __name__=='__main__':
    ya=set()
    for d in('vn','spr','fo','pi','ui','nw'):ya|=set(os.listdir(d))
    F=[s for s in os.listdir(P) if s.endswith('_res') and not s.startswith(('sgl_','s3dw','spr_SMB')) and s not in ya]
    with TP(16) as e:SL=dict(e.map(lee,sorted(HD)));TL=dict(e.map(lee,F))
    G={}
    for s,L in SL.items():
        for j,a in enumerate(L):
            b=bb(a)
            if b is None:continue
            c=a[b[1]:b[3],b[0]:b[2]]
            for t in range(8):
                q=T[t](c);G.setdefault(q.shape[:2],[]).append((s,j,t,b,q))
    shutil.rmtree('rs',ignore_errors=True);os.makedirs('rs');R=[];no=[]
    for s,L in sorted(TL.items()):
        out={};pr={}
        for i,a in enumerate(L):
            b=bb(a)
            if b is None:continue
            c=a[b[1]:b[3],b[0]:b[2]];h,w=c.shape[:2]
            if h*w<30:continue
            B=(9e9,)
            for s2,j,t,b2,q in G.get((h,w),()):
                A1,A2=c[...,3]>60,q[...,3]>60;iou=(A1&A2).sum()/max(1,(A1|A2).sum())
                if iou<.94:continue
                g=(A1&A2);d=np.abs(c[g][:,:3].astype(int)-q[g][:,:3]).mean();lu=np.abs(np.diff(c[g][:,:3].astype(int).sum(1))-np.diff(q[g][:,:3].astype(int).sum(1))).mean()
                e=(1-iou)*200+d*.3+lu*.25+t*.05+(0 if s2==pr.get('s') else .5)
                if e<B[0]:B=(e,s2,j,t,b2,q,d,lu)
            if B[0]<45:
                e,s2,j,t,b2,q,d,lu=B;pr['s']=s2;h2=hdfull(s2,j,SL[s2][j].shape[1],SL[s2][j].shape[0])
                if h2 is None:continue
                m=4;c2=h2[b2[1]*2+40-m:b2[3]*2+40+m,b2[0]*2+40-m:b2[2]*2+40+m];c2=T[t](c2)
                if d>9:c2=color(c2,q,c)
                O=Image.new('RGBA',(a.shape[1]*2,a.shape[0]*2));O.paste(Image.fromarray(c2.copy()),(b[0]*2-m,b[1]*2-m));out[i]=(O,s2,round(e,1))
        n=sum(bb(a) is not None for a in L)
        out={i:v for i,v in out.items() if v[2]<20}
        if out and (len(out)==n or set(out)=={3}):
            os.makedirs('rs/'+s)
            for i,(O,_,_) in out.items():O.save('rs/%s/%d.png'%(s,i))
            R.append((s,n,out[min(out)][1],max(v[2] for v in out.values())))
        else:no.append((s,len(out),n))
    print(len(F),'faltaban; hechos',len(R));print([(a[0],a[1],a[2],a[3]) for a in R]);print('NO',[(a[0],a[1],a[2]) for a in no])
    o=Image.new('RGB',(1900,1900),(110,150,110));x=y=h=0
    for s,n,s2,e in R:
        for q in(Image.fromarray(TL[s][max(int(z[:-4]) for z in os.listdir('rs/'+s))]).resize([v*2 for v in (TL[s][0].shape[1],TL[s][0].shape[0])],0),Image.open('rs/%s/%s'%(s,'%d.png'%max(int(z[:-4]) for z in os.listdir('rs/'+s))))):
            b=q.getbbox();q=q.crop(b) if b else q
            if x+q.width>1900:x=0;y+=h+4;h=0
            o.paste(q,(x,y),q);x+=q.width+2;h=max(h,q.height)
        x+=10
    print(y);o.save('v7/dv.png')
