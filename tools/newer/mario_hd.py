# Mario de Newer al doble (capa HD): la misma postura, giro y sitio que tiras_mario.py, dibujado otra vez desde el modelo a 2x
# uso (desde la raíz): python tools/newer/mario_hd.py <salida> [filtro]   ->  <salida>/snw_<sprite>/<i>.png  (con las prendas marcadas)
import sys,os,json,re,glob
sys.path[:0]=['tools/newer','tools']
import tiras_mario as tm
from tiras_mario import *
import skin_marcar as sk
def marca(F,M):   # como marcar_ropa de importar.py
    T=np.array(sk.TONOS);A=[q.astype(int).copy() for q in F];ref={};o=[]
    for a in A:a[...,:3]&=~3
    for g in range(1,6):
        v=np.concatenate([a[...,:3].max(-1)[(k==g)&(a[...,3]==255)] for a,k in zip(A,M)]);ref[g]=max(np.percentile(v,60),13) if len(v) else 255
    for a,k in zip(A,M):
        r=np.vectorize(ref.get)(np.where(k==0,1,k));t=np.abs(a[...,:3].max(-1)[...,None]/r[...,None]-T).argmin(-1);c=np.where((k>0)&(a[...,3]==255),k|(t<<3),0)
        for j in range(3):a[...,j]|=(c>>(2*j))&3
        o.append(a.astype(np.uint8))
    return o
def actual(n):   # los cuadros que hay ahora en el proyecto
    d='sprites/snw_'+n;y=open(f'{d}/snw_{n}.yy',encoding='utf8').read();y=y[y.index('"frames"'):];ids=re.findall(r'"%Name":"([0-9a-f-]{36})"',y[:y.index('"gridX"')] if '"gridX"' in y else y);return [np.asarray(Image.open(f'{d}/{i}.png').convert('RGBA')) for i in ids]
def une(a):
    n,sal,R=a
    try:
        k=n.split('_')[3];an,g,u,v,vu=(A_MANO.get(n[16:]) or R['mejores'][0][1:]+[0]);f=fr(n);N=len(f);agu='swim' in n and mojado(f);w,h=f[0].size;q=anim(an).n-1;cm=CAM.get(n[16:]);O=actual(n)
        if len(O)!=N:return n,'cuadros %d/%d'%(len(O),N)
        F=[];M=[];mal=0
        for i in range(N):
            t=(u+(v-u)*i/N)%1 if v>=u+1 else u+(v-u)*i/max(N-1,1)
            ps,gi=(pose(TIPO[k],cm[i][0],cm[i][2]*(anim(cm[i][0]).n-1)),cm[i][1]) if cm else (pose(TIPO[k],an,t*q),g+vu*i/(N if abs(vu)>=360 else max(N-1,1)))
            im,mk=pixel(ps,textura(k=='fire'),192,(0,18),ESC*2,gi,ss=3,marcas=MAR);mk=mk.astype(np.uint8)
            if agu:im=agua(im)
            # se coloca donde está el del proyecto: la mejor coincidencia de siluetas
            B=im[...,3]>100;S=O[i][...,3]>100
            if 'stun' in n:e=O[i].astype(int);S&=~((e[...,2]>=e[...,0])&(e[...,1]>=e[...,0]-8)&(e[...,1]>150))
            S2=np.repeat(np.repeat(S,2,0),2,1);G=np.zeros((2*h,2*w),np.uint8);Gi=np.zeros((2*h,2*w,4),np.uint8)
            if S.any() and B.any():
                H_=2*h+192;W_=2*w+192;c=np.fft.irfft2(np.fft.rfft2(S2*1.,(H_,W_))*np.conj(np.fft.rfft2(B*1.,(H_,W_))),(H_,W_));y,x=np.unravel_index(c.argmax(),c.shape);y=y-H_ if y>=2*h else y;x=x-W_ if x>=2*w else x
                a0,b0,a1,b1=max(y,0),max(x,0),min(y+192,2*h),min(x+192,2*w);Gi[a0:a1,b0:b1]=im[a0-y:a1-y,b0-x:b1-x];G[a0:a1,b0:b1]=mk[a0-y:a1-y,b0-x:b1-x]
                iou=((Gi[...,3]>0)&S2).sum()/max(((Gi[...,3]>0)|S2).sum(),1);mal+=iou<.82
            if 'stun' in n:
                z=np.repeat(np.repeat(np.where(((~S)&(O[i][...,3]>0))[...,None],O[i],0),2,0),2,1).astype(np.uint8);q_=Image.fromarray(z);q_.alpha_composite(Image.fromarray(Gi));Gi=np.asarray(q_)
            F.append(Gi);M.append(G)
        if mal>N*.25:return n,'no casa %d/%d'%(mal,N)
        d=f'{sal}/snw_{n}';os.makedirs(d,exist_ok=True)
        for i,p in enumerate(marca(F,M)):Image.fromarray(p).save(f'{d}/{i}.png')
        return n,''
    except Exception as e:return n,'ERROR '+repr(e)[:150]
if __name__=='__main__':
    sal=sys.argv[1];R=json.load(open('tools/newer/pares.json'));fl=re.compile(sys.argv[2] if len(sys.argv)>2 else '.');L=[(n,sal,r) for n,r in R.items() if fl.search(n) and os.path.isdir('sprites/snw_'+n)];print(len(L),flush=True)
    with Pool(12) as po:
        for j,(n,e) in enumerate(po.imap_unordered(une,sorted(L,key=lambda z:-z[2]['n']))):
            if e:print(n,e,flush=True)
    print('hecho',flush=True)
