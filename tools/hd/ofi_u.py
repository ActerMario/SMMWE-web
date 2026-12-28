# Piezas oficiales de SMM2 (64 px por casilla) para los dibujos nuestros de NSMBU que no tienen HD. Escribe en of/
import os,re,sys,glob,shutil
import numpy as np
from PIL import Image
from concurrent.futures import ThreadPoolExecutor as TP
R='D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-HD/sprites/'
def pm(a):a=a.astype(np.float32);a[...,:3]*=a[...,3:]/255;return a
def baja(a,k):
    a=pm(a);h,w=a.shape[:2];a=a.reshape(h//k,k,w//k,k,4).mean((1,3));return a
def un(a):
    a=a.copy();al=a[...,3:];a[...,:3]=np.where(al>0,a[...,:3]*255/np.maximum(al,.01),0);al[al<24]=0;return a.round().clip(0,255).astype(np.uint8)
def fr(n):
    s=open(R+n+'/'+n+'.yy',encoding='utf8').read();return [np.array(Image.open(R+n+'/'+f+'.png').convert('RGBA')) for f in re.findall(r'"%Name":"([0-9a-f-]{36})","name":"[0-9a-f-]{36}","resourceType":"GMSpriteFrame"',s)]
V=set();T=[];Q=[]
for f in sorted(glob.glob('D:/Temp/efx/lay/WU_Field_*/WU_Field_*.png')):
    a=np.array(Image.open(f).convert('RGBA'));H,W=a.shape[:2]
    q=baja(a[:H//64*64,:W//64*64],4)
    for y in range(H//64):
        for x in range(W//64):
            t=q[y*16:y*16+16,x*16:x*16+16]
            if t[...,3].mean()<3:continue
            k=t.round().astype(np.uint8).tobytes()
            if k in V:continue
            V.add(k);T.append(t.ravel());Q.append((f,x,y))
T=np.array(T);n2=(T**2).sum(1);print(len(T),'piezas')
CA={}
def pieza(i):
    f,x,y=Q[i]
    if f not in CA:CA[f]=np.array(Image.open(f).convert('RGBA'))
    return baja(CA[f][y*64:y*64+64,x*64:x*64+64],2)
if __name__=='__main__':
    ya=set()
    for d in 'spr vn fo pi nw dv ci'.split():ya|=set(os.listdir(d))
    F=[n for n in sorted(os.listdir(R)) if ('NSMBU' in n or n.startswith('spr_')) and not n.startswith(('sgl_','spr_SMB','s3dw')) and n not in ya and os.path.exists(R+n+'/'+n+'.yy')]
    LIM=float(sys.argv[1]) if len(sys.argv)>1 else 14
    F=[n for n in F if 'NSMBU' in n]
    with TP(16) as e:L=dict(zip(F,e.map(fr,F)))
    C={};D={}   # tamaño útil -> casillas distintas
    def celdas(a):
        h,w=a.shape[:2];ph,pw=-h%16,-w%16;p=pm(np.pad(a,((0,ph),(0,pw),(0,0))))
        for y in range(0,h+ph,16):
            for x in range(0,w+pw,16):
                c=p[y:y+16,x:x+16]
                if c[...,3].mean()>1:yield y,x,(min(16,h-y),min(16,w-x)),c
    L={n:v for n,v in L.items() if v and max(v[0].shape[:2])<=96}
    for v in L.values():
        for a in v:
            for y,x,t,c in celdas(a):C.setdefault(t,{})[c.tobytes()]=c
    print(len(L),'dibujos',sum(map(len,C.values())),'casillas',flush=True)
    for (hh,ww),K in C.items():
        if (hh,ww)!=(16,16) and len(K)<1:continue
        ks=list(K);M=np.array([K[k][:hh,:ww].ravel() for k in ks]);TT=T if (hh,ww)==(16,16) else T.reshape(-1,16,16,4)[:,:hh,:ww].reshape(len(T),-1);nn=(TT**2).sum(1)
        for u in range(0,len(M),400):
            m=M[u:u+400];d=nn[None]-2*m@TT.T+(m**2).sum(1)[:,None];j=d.argmin(1)
            for z in range(len(m)):
                co=max(.12,(m[z].reshape(-1,4)[:,3]>60).mean());D[(hh,ww),ks[u+z]]=(int(j[z]),(max(0,d[z,j[z]])/(hh*ww*4*co))**.5)
    shutil.rmtree('of',ignore_errors=True);os.makedirs('of');B=[];casi=[]
    for n,fs in L.items():
        ok={};pe=[]
        for i,a in enumerate(fs):
            h,w=a.shape[:2];e=[];ps=[]
            for y,x,t,c in celdas(a):
                j,q=D[t,c.tobytes()];e.append(q);ps.append((y,x,j))
            if not e:continue
            pe.append(max(e))
            if max(e)<LIM:
                o=np.zeros((h*2+32,w*2+32,4),np.float32)
                for y,x,j in ps:o[y*2:y*2+32,x*2:x*2+32]=pieza(j)
                ok[i]=un(o[:h*2,:w*2])
        if ok and len(ok)==len(pe):
            os.makedirs('of/'+n);[Image.fromarray(v).save('of/%s/%d.png'%(n,i)) for i,v in ok.items()];B.append((n,round(max(pe),1),len(pe)))
        elif pe and min(pe)<25:casi.append((n,round(min(pe),1),round(max(pe),1),len(pe),len(ok)))
    print(len(B),B);print('casi',len(casi),casi)
