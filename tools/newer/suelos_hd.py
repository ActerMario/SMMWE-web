# Los 14 suelos de Newer a 32 px por casilla (y sus noches, con los colores del sprite de noche) -> D:/Temp/hd/nw. Mismo montaje que suelos.py y tiras.py
import sys,os,glob
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
from comp import fr,suelo
from bloques_hd import r16 as r32
from tiras import TEMAS,MASC
from suelos import P
OUT='D:/Temp/hd/nw/'
def piezas(n,**k):
    S=suelo(n);return {a:r32(S[b]) for a,b in {**P,**k}.items()}
def pon(o,T,k,si,junto,der):
    if not si:return
    q=T[k];d=np.abs(q[...,:3].astype(int)-T['c'][...,:3]).sum(-1)>30;m=np.zeros((32,32),bool);f=0 if k[1]=='u' else 31;m[f]=d[f]
    for _ in range(80):
        e=m.copy();e[1:]|=m[:-1];e[:-1]|=m[1:];e[:,1:]|=m[:,:-1];e[:,:-1]|=m[:,1:];m=e&d
    for x in range(32):
        s=x
        if junto:
            if der:
                if x<16:continue
                s=x-12 if x<24 else x
            else:
                if x>15:continue
                s=x+12 if x>7 else x
        c=m[:,s];o[c,x]=q[c,s]
def pieza(T,m):
    u,r,d,l,ul,ur,dl,dr=[m>>i&1 for i in range(8)];o=np.zeros((32,32,4),np.uint8)
    # cada pieza oficial va entera: solo se parte por la mitad si le falta suelo por los dos lados opuestos
    F='' if l and r else 'r' if l else 'l' if r else None;V='' if u and d else 'd' if u else 'u' if d else None
    for iy in(0,1):
        for ix in(0,1):
            vn=('d' if iy else 'u') if V is None else V;hn=('r' if ix else 'l') if F is None else F;ys=slice(iy*16,iy*16+16);xs=slice(ix*16,ix*16+16)
            o[ys,xs]=T[('up' if vn=='u' and not hn else vn+hn) or 'c'][ys,xs]
    # una sola fila: la hierba cuelga más de media casilla
    if V is None:
        for ix in(0,1):
            hn=('r' if ix else 'l') if F is None else F;xs=slice(ix*16,ix*16+16);o[:24,xs]=T['u'+hn if hn else 'up'][:24,xs]
    a=u and r and not ur;b=u and l and not ul;pon(o,T,'iur',a,b,True);pon(o,T,'iul',b,a,False)
    a=d and r and not dr;b=d and l and not dl;pon(o,T,'idr',a,b,True);pon(o,T,'idl',b,a,False)
    return o
def cargar(n,k):
    if k:
        T=piezas(n,**{**k,'iur':k['up'],'iul':k['up'],'idr':k['d'],'idl':k['d']})
        for q,xs in(('iur',slice(0,16)),('iul',slice(16,32))):T[q]=T[q].copy();T[q][:,xs]=T['c'][:,xs];T[q][20:]=T['c'][20:]
        return T
    return piezas(n)
def cuesta(T):
    c,u,d=T['c'],T['up'],T['d'];a=np.zeros((32,32,4),np.uint8);sup=next(y for y in range(32) if u[y,16,3])
    for x in range(32):
        for y in range(31-x,32):
            k=y-31+x+sup;a[y,x]=u[k,x] if k<22 and u[k,x,3] else c[y,x];a[y,x,3]=255
    e=np.zeros_like(a)
    for x in range(32):
        for y in range(32):
            k=y+x+1+sup
            if k<22:e[y,x]=u[k,x];e[y,x,3]=255
            elif y<26:e[y,x]=c[y,x]
    t=np.zeros_like(a)
    for x in range(32):
        for y in range(32-x):k=x+y;t[y,x]=d[k,x] if k>23 and d[k,x,3] else c[y,x];t[y,x,3]=255
    return a,e,t,np.zeros_like(a)
def tira(T,orig):
    F=[np.asarray(f) for f in orig];o=[];dist=lambda i,j:np.abs(F[i].astype(int)-F[j]).sum()
    for i in range(len(F)-12):
        m=MASC.get(i);m=MASC[min(range(50),key=lambda j:dist(i,j))] if m is None else m;o.append(pieza(T,m))
    a,e,t,v=cuesta(T);h=lambda q:q[:,::-1];return o+[a,h(a),e,h(e),a,h(a),t,h(t),v,v,t,h(t)]
def baja(a):
    b=a.astype(float);b[...,:3]*=b[...,3:]/255;b=b.reshape(16,2,16,2,4).mean((1,3));b[...,:3]=b[...,:3]*255/np.maximum(b[...,3:],1);return b
def tono(L,dia,noc):   # cada color del día pasa al que tiene de noche
    A=np.concatenate([d[(d[...,3]>200)&(n[...,3]>200)][:,:3] for d,n in zip(dia,noc)]);B=np.concatenate([n[(d[...,3]>200)&(n[...,3]>200)][:,:3] for d,n in zip(dia,noc)]);r=np.random.default_rng(1).permutation(len(A))[:1500];A=A[r].astype(float);B=B[r].astype(float)
    X=np.concatenate([l[l[...,3]>0][:,:3] for l in L]);q,inv=np.unique(X//4,axis=0,return_inverse=True);Q=q*4.+2;D=((Q[:,None]-A[None])**2).sum(2);ix=np.argpartition(D,8,1)[:,:8];w=1/(np.take_along_axis(D,ix,1)+20);w/=w.sum(1,keepdims=True);R=((B[ix]-A[ix])*w[...,None]).sum(1)
    Y=(X+R[inv.ravel()]).clip(0,255).astype(np.uint8);O=[];p=0
    for l in L:
        m=l[...,3]>0;o=l.copy();n=m.sum();o[m,:3]=Y[p:p+n];p+=n;O.append(o)
    return O
if __name__=='__main__':
    hoja=Image.new('RGB',(1950,1900),(110,170,240));y=0
    for s,(n,k) in TEMAS.items():
        nom='snw_spr_NSMBU_ground'+s;low=[np.asarray(f) for f in fr(nom)];L=tira(cargar(n,k),fr('spr_NSMBU_ground'+s));assert len(L)==len(low),(nom,len(L),len(low))
        def pinta(nom,L,low):
            global y
            e=[np.abs(baja(a)*[1,1,1,1]-b.astype(float))[b[...,3]>200][:,:3].mean() if (b[...,3]>200).any() else 0 for a,b in zip(L,low)]
            ig=np.array(e);print(nom,len(L),'dif media %.1f peor %.1f (%d)'%(ig.mean(),ig.max(),ig.argmax()))
            os.makedirs(OUT+nom,exist_ok=True)
            for i,a in enumerate(L):Image.fromarray(a).save(OUT+nom+'/%d.png'%i)
            x=0
            for i in(0,1,2,5,9,14,20,26,33,40,len(L)-12,len(L)-10,len(L)-6):
                for q in(Image.fromarray(low[i]).resize((64,64),0),Image.fromarray(L[i]).resize((64,64),0)):hoja.paste(q,(x,y),q);x+=66
                x+=10
            y+=68
        pinta(nom,L,low)
        if os.path.isdir('sprites/'+nom+'_night'):
            nl=[np.asarray(f) for f in fr(nom+'_night')]
            if len(nl)==len(low):pinta(nom+'_night',tono(L,low,nl),nl)
    hoja.crop((0,0,1950,y)).save('D:/Temp/hd/v7/su.png')
