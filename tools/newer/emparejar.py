# Busca para cada sprite de Mario de NSMBU la animación de Newer que más se parece -> pares.json
import sys,os,glob,json,re
from multiprocessing import Pool
from mario_px import *
from comp import fr
L=40;ESC=.93;GI=(-60,0,35,65,90,180);K=16
TIPO={'big':'M','fire':'M','small':'SM','helice':'PLM','penguin':'PM'}
OM=('ending','wait_select','boss_key','dm_')
def reduce_(a):      # RGBA -> rejilla suave centrada: centro de masa en x, pies en y
    al=a[...,3]/255.;ys,xs=np.nonzero(al>.4)
    if len(ys)==0:return np.zeros((L,L,4),np.float32),0,0
    cx=int(round((al.sum(0)*np.arange(al.shape[1])).sum()/al.sum()));by=ys.max()+1;o=np.zeros((L+20,L+20,4))
    p=np.concatenate([a[...,:3]/255.*al[...,None],al[...,None]*1.3],-1)
    y0,x0=L+10-by,(L+20)//2-cx
    Y,X=np.nonzero(al>0);k=(Y+y0>=0)&(Y+y0<L+20)&(X+x0>=0)&(X+x0<L+20);o[Y[k]+y0,X[k]+x0]=p[Y[k],X[k]]
    o=o[10:-10,10:-10];b=o.copy()
    for ax in(0,1):b=(np.roll(b,1,ax)+2*b+np.roll(b,-1,ax))/4
    return b[::2,::2].astype(np.float32),cx,by
_m={}
def puntos(ms,tx,gi,n=26):
    """dibujo rápido a base de puntos"""
    if 'b' not in _m:
        r=np.random.RandomState(1).rand(n,2);f=r.sum(1)>1;r[f]=1-r[f];_m['b']=np.c_[r,1-r.sum(1)]
    B=_m['b'];g=math.radians(gi);c,s=math.cos(g),math.sin(g);PX=[];PY=[];PZ=[];C=[]
    for (nm,ly,cu),v,no,uv in ms:
        P=np.einsum('nk,tkc->tnc',B,v).reshape(-1,3);Q=np.einsum('nk,tkc->tnc',B,uv).reshape(-1,2);N=np.einsum('nk,tkc->tnc',B,no).reshape(-1,3);t=tx[ly[0][0]];h,w=t.shape[:2]
        def wr(k,q,m):
            k=np.floor(k*q).astype(int)
            if m==0:return np.clip(k,0,q-1)
            if m==1:return k%q
            k%=2*q;return np.where(k<q,k,2*q-1-k)
        co=t[wr(Q[:,1],h,ly[0][1][1]),wr(Q[:,0],w,ly[0][1][0])].astype(np.float32)
        N/=np.maximum(np.linalg.norm(N,axis=1,keepdims=True),1e-6);z=-P[:,0]*s+P[:,2]*c;l=.62+.5*np.clip(-.35*(N[:,0]*c+N[:,2]*s)+.65*N[:,1]+.68*(-N[:,0]*s+N[:,2]*c),0,1)
        PX.append(P[:,0]*c+P[:,2]*s);PY.append(P[:,1]);PZ.append(z);C.append(np.clip(co[:,:3]*l[:,None],0,255))
    x,y,z,co=map(np.concatenate,(PX,PY,PZ,C));T_=64;ix=np.floor(x*ESC+T_/2).astype(int);iy=np.floor(T_/2-(y-18)*ESC).astype(int);k=(ix>=0)&(ix<T_)&(iy>=0)&(iy<T_);ix,iy,z,co=ix[k],iy[k],z[k],co[k]
    od=np.argsort(z);im=np.zeros((T_,T_,4),np.float32);im[iy[od],ix[od],:3]=co[od];im[iy[od],ix[od],3]=255;return im
def banco(a):
    t,fu,an=a;A_=anim(an);r=[]
    for k in range(K):
        ms=pose(t,an,(A_.n-1)*k/(K-1));r.append([reduce_(puntos(ms,textura(fu),g))[0] for g in GI])
    return np.array(r).transpose(1,0,2,3,4).reshape(len(GI),K,-1)
def elegir(D,n):
    """D[frame,muestra] -> mejor (coste, a, b): del instante a al b (0..1; b>1 = da la vuelta)"""
    best=(9e9,0,0)
    if n==1:
        k=int(D[0].argmin());return(float(D[0,k]),k/(K-1),k/(K-1))
    i=np.arange(n)
    for a in range(K):
        for b in list(range(K))+[a+K,a+2*K]:
            if b>=K:q=np.round(a+(b-a)*i/n).astype(int)%K     # bucle completo
            else:q=np.round(a+(b-a)*i/(n-1)).astype(int)
            c=float(D[i,q].mean())+(.0 if b!=a else 1.2)+(0 if b>=K or a==0 or b==K-1 else .4)
            if c<best[0]:best=(c,a/(K-1) if b<K else a/K,b/(K-1) if b<K else b/K)
    return best
def caso(a):
    n,k=a;d=np.load(f'D:/Temp/newer_prep/banco_{k}.npz');B=d['b'];an=list(d['a']);na,ng=B.shape[:2];Bf=B.reshape(-1,B.shape[-1]).astype(np.float32)
    F=np.array([reduce_(np.asarray(f))[0].ravel() for f in fr(n)],np.float32);D=((F**2).sum(1)[:,None]+(Bf**2).sum(1)[None]-2*F@Bf.T).reshape(len(F),na,ng,K).transpose(1,2,0,3)
    cota=D.min(3).mean(2);C=[]
    for q in np.argsort(cota,axis=None)[:45]:
        x,g=divmod(int(q),ng);c,u,v=elegir(D[x,g],len(F));C.append((round(c,2),str(an[x]),GI[g],round(u,3),round(v,3)))
    C.sort();return n,dict(n=len(F),mejores=C[:8])
if __name__=='__main__':
    S=[]
    for p in sorted(glob.glob('sprites/spr_NSMBU_mario_*')):
        n=os.path.basename(p);k=n.split('_')[3]
        if k in TIPO:S.append((n,k))
    An=[a for a in A if not a.startswith(OM)]
    with Pool(14) as po:
        for k in TIPO:
            if os.path.exists(f'D:/Temp/newer_prep/banco_{k}.npz'):continue
            t=TIPO[k];an=[a for a in An if (t=='PLM' or not a.startswith('PL_')) and (t=='PM' or not a.startswith('P_'))]
            b=np.array(po.map(banco,[(t,k=='fire',a) for a in an],chunksize=3)).astype(np.float16);np.savez(f'D:/Temp/newer_prep/banco_{k}.npz',b=b,a=np.array(an));print(k,b.shape,flush=True)
        R=json.load(open('tools/newer/pares.json')) if os.path.exists('tools/newer/pares.json') else {}
        R.update(po.map(caso,[x for x in S if len(sys.argv)<2 or x[1] in sys.argv[1:]],chunksize=4))
    json.dump(R,open('tools/newer/pares.json','w'),indent=0)
    for n,r in R.items():print(n[16:],r['n'],r['mejores'][0],r['mejores'][1][:3])
