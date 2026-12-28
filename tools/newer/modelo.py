# Lector de modelos (MDL0) y animaciones (CHR0) de Wii, y dibujante por software (numpy)
import struct,math
import numpy as np
from brres import grupos
import wii
def U(d,f,o): return struct.unpack_from('>'+f,d,o)
def cad(d,o): return d[o:d.index(b'\0',o)].decode('latin1')
def grupo(d,o):
    n=U(d,'I',o+4)[0];return [(cad(d,o+U(d,'I',o+8+16*i+8)[0]),o+U(d,'I',o+8+16*i+12)[0]) for i in range(1,n+1)]
def srt(s,r,t):
    x,y,z=[math.radians(v) for v in r];cx,sx,cy,sy,cz,sz=math.cos(x),math.sin(x),math.cos(y),math.sin(y),math.cos(z),math.sin(z)
    R=np.array([[cy*cz,sx*sy*cz-cx*sz,cx*sy*cz+sx*sz],[cy*sz,sx*sy*sz+cx*cz,cx*sy*sz-sx*cz],[-sy,sx*cy,cx*cy]])
    M=np.eye(4);M[:3,:3]=R*np.array(s);M[:3,3]=t;return M
def matriz(d,o): return np.vstack([np.array(U(d,'12f',o)).reshape(3,4),[0,0,0,1]])
FMT={0:('u1',1),1:('i1',1),2:('>u2',2),3:('>i2',2),4:('>f4',4)}
class Modelo:
    def __init__(s,d,o):
        d=d[o:];s.v=U(d,'I',8)[0];ns=14 if s.v>=11 else 13 if s.v==10 else 11
        se=U(d,f'{ns}I',16);K=['def','hue','ver','nor','col','uv']+(['pv','pl'] if s.v>=10 else [])+['mat','sha','obj','tex','plt','usr'];g={k:(grupo(d,x) if x else []) for k,x in zip(K,se)}
        h=16+4*ns+4;to=h+U(d,'I',h+0x24)[0]
        # tabla nodo -> hueso
        n=U(d,'I',to)[0];s.nodo=list(U(d,f'{n}i',to+4)) if n<4096 else []
        s.huesos=[];por={}
        for nm,b in g['hue']:
            pa=U(d,'i',b+0x5c)[0];por[b]=len(s.huesos);s.huesos.append(dict(n=nm,p=por.get(b+pa) if pa else None,mid=U(d,'I',b+16)[0],s=U(d,'3f',b+0x20),r=U(d,'3f',b+0x2c),t=U(d,'3f',b+0x38),inv=matriz(d,b+0xa0),fl=U(d,'I',b+0x14)[0]))
        s.mix={};s.dib=[]
        for nm,p in g['def']:
            while True:
                c=d[p]
                if c==1 or c>6: break
                if c==2: p+=5
                elif c==3:
                    i,k=U(d,'HB',p+1);s.mix[i]=[U(d,'Hf',p+4+6*j) for j in range(k)];p+=4+6*k
                elif c==4: s.dib.append(U(d,'HHH',p+1)+(nm,));p+=8
                else: p+=5
        def arr(p,comp):
            do=p+U(d,'I',p+8)[0];cc,f=U(d,'II',p+0x14);dv,st,ct=U(d,'BBH',p+0x1c);t,z=FMT[f]
            a=np.frombuffer(d,np.uint8,ct*st,do).reshape(ct,st);nc=comp(cc);return np.frombuffer(a[:,:nc*z].tobytes(),t).reshape(ct,nc).astype(float)/(1<<dv)
        V=[arr(p,lambda c:2+c) for _,p in g['ver']];N=[arr(p,lambda c:3) for _,p in g['nor']];T=[arr(p,lambda c:1+c) for _,p in g['uv']]
        s.mats=[]
        for nm,p in g['mat']:
            k,ro=U(d,'II',p+0x2c);L=[]
            for i in range(k):
                q=p+ro+0x34*i;L.append((cad(d,q+U(d,'I',q)[0]),U(d,'II',q+0x18)))
            s.mats.append((nm,L,U(d,'i',p+0x18)[0]))
        s.partes=[]
        for nm,p in g['obj']:
            b1,lo,hi=U(d,'iII',p+8);pr=p+0x24+U(d,'I',p+0x2c)[0];tam=U(d,'I',p+0x28)[0] or U(d,'I',p+0x24)[0];ids=U(d,'hhhh8h',p+0x48)
            F=[]
            if lo&1:F.append(('pm',1))
            for i in range(8):
                if lo>>(1+i)&1:F.append(('tm',1))
            for k,q in(('v',lo>>9&3),('n',lo>>11&3),('c0',lo>>13&3),('c1',lo>>15&3)):
                if q>1:F.append((k,q-1))
            for i in range(8):
                q=hi>>(2*i)&3
                if q>1:F.append((f't{i}',q-1))
            sz=sum(z for _,z in F);slot={};tri=[];q=pr;fin=pr+tam
            while q<fin:
                c=d[q]
                if c==0:q+=1;continue
                if c in(0x20,0x28,0x30,0x38):
                    nd,ad=U(d,'HH',q+1)
                    if c==0x20:slot[(ad&0xfff)//12]=nd
                    q+=5;continue
                if c<0x80:break
                k=U(d,'H',q+1)[0];q+=3;vs=[]
                for i in range(k):
                    r={};w=q+i*sz
                    for a,z in F:r[a]=d[w] if z==1 else U(d,'H',w)[0];w+=z
                    vs.append((r['v'],r.get('n',0),r.get('t0',0),slot.get(r['pm']//3,b1) if 'pm' in r else b1))
                q+=k*sz;t=c&0xf8
                if t==0x90:tri+=[vs[i:i+3] for i in range(0,k-2,3)]
                elif t==0x98:tri+=[(vs[i],vs[i+1],vs[i+2]) if i%2==0 else (vs[i+1],vs[i],vs[i+2]) for i in range(k-2)]
                elif t==0xa0:tri+=[(vs[0],vs[i],vs[i+1]) for i in range(1,k-1)]
                elif t==0x80:
                    for i in range(0,k-3,4):tri+=[(vs[i],vs[i+1],vs[i+2]),(vs[i],vs[i+2],vs[i+3])]
            if not tri:s.partes.append(None);continue
            a=np.array(tri).reshape(-1,4);vv=V[ids[0]][a[:,0]];nn=N[ids[1]][a[:,1]] if ids[1]>=0 and N else np.zeros((len(a),3));uv=T[ids[4]][a[:,2]] if ids[4]>=0 and T else np.zeros((len(a),2))
            s.partes.append((vv if vv.shape[1]==3 else np.pad(vv,((0,0),(0,1))),nn,uv,a[:,3]))
        s.pares=[(m,o) for m,o,b,n in ((x[0],x[1],x[2],x[3]) for x in s.dib)]
    def mundo(s,pose=None,raiz=None):
        W=[];esc=[]
        for h in s.huesos:
            L=pose.get(h['n']) if pose else None
            S,R,T=h['s'],h['r'],h['t']
            if L: S=[a if b is None else b for a,b in zip(S,L[0])];R=[a if b is None else b for a,b in zip(R,L[1])];T=[a if b is None else b for a,b in zip(T,L[2])]
            M=srt(S,R,T);esc.append(S)
            if h['p'] is not None and h['fl']&0x20:   # lo que se estira un hueso no se lo pasa a los que cuelgan de él
                e=esc[h['p']];M=np.diag([1/v if abs(v)>1e-4 else 1. for v in e]+[1.])@np.vstack([M[:3],[[0,0,0,1]]]);M[:3,3]=T
            W.append((W[h['p']] if h['p'] is not None else (raiz if raiz is not None else np.eye(4)))@M)
        return W
    def malla(s,W):
        # matriz por nodo
        mats={}
        def nodo(i):
            if i in mats:return mats[i]
            if i in s.mix and len(s.mix[i])>0:
                M=sum(w*(W[s.nodo[t]]@s.huesos[s.nodo[t]]['inv']) for t,w in s.mix[i])
            else:
                b=s.nodo[i] if i<len(s.nodo) and s.nodo[i]>=0 else 0;M=W[b]
            mats[i]=M;return M
        o=[]
        for m,k in s.pares:
            P=s.partes[k]
            if P is None:continue
            v,n,uv,nd=P;vo=np.empty_like(v);no=np.empty_like(n)
            for i in np.unique(nd):
                M=nodo(int(i));q=nd==i;vo[q]=v[q]@M[:3,:3].T+M[:3,3];no[q]=n[q]@M[:3,:3].T
            o.append((s.mats[m],vo.reshape(-1,3,3),no.reshape(-1,3,3),uv.reshape(-1,3,2)))
        return o
class Anim:
    def __init__(s,d,o):
        d=d[o:];v=U(d,'I',8)[0];da=U(d,'I',16)[0];b=0x20 if v>=5 else 0x1c;s.n,_,s.bucle=U(d,'HHI',b);s.h={}
        for nm,p in grupo(d,da):
            c=U(d,'I',p+4)[0];q=p+8;r=[[None]*3 for _ in range(3)]
            if c>>1&1:s.h[nm]=[[1.]*3,[0.]*3,[0.]*3];continue
            fm=(c>>25&3,c>>27&7,c>>30&3)
            for k in range(3):
                if not c>>(22+k)&1:
                    if not c>>(7+k)&1:r[k]=[1. if k==0 else 0.]*3
                    continue
                iso=c>>(4+k)&1;vals=[]
                for e in range(1 if iso else 3):
                    if c>>(13+3*k+e)&1:vals.append(U(d,'f',q)[0])
                    else:vals.append(s.pista(d,p+U(d,'I',q)[0],fm[k]))
                    q+=4
                r[k]=vals*3 if iso else vals
            s.h[nm]=r
    def pista(s,d,o,f):
        if f in(1,2,3):
            n=U(d,'H',o)[0]
            if f==3:return('k',[U(d,'3f',o+8+12*i) for i in range(n)])
            st,ba=U(d,'ff',o+8);K=[]
            for i in range(n):
                if f==1:
                    w=U(d,'I',o+16+4*i)[0];t=w&0xfff;t=t-4096 if t&0x800 else t;K.append((w>>24,(w>>12&0xfff)*st+ba,t/32))
                else:
                    a,b,t=U(d,'hHh',o+16+6*i);K.append((a/32,b*st+ba,t/256))
            return('k',K)
        if f==6:return('l',U(d,f'{s.n+1}f',o))
        st,ba=U(d,'ff',o);return('l',[x*st+ba for x in U(d,f'{s.n+1}'+('B' if f==4 else 'H'),o+8)])
    def en(s,t):
        def ev(p):
            if p is None or isinstance(p,float):return p
            if p[0]=='l':
                i=min(int(t),len(p[1])-1);j=min(i+1,len(p[1])-1);f=t-int(t);return p[1][i]*(1-f)+p[1][j]*f
            K=p[1]
            if t<=K[0][0]:return K[0][1]
            for a,b in zip(K,K[1:]):
                if t<=b[0]:
                    L=b[0]-a[0];x=(t-a[0])/L if L else 0;return (2*x**3-3*x*x+1)*a[1]+(x**3-2*x*x+x)*L*a[2]+(-2*x**3+3*x*x)*b[1]+(x**3-x*x)*L*b[2]
            return K[-1][1]
        return {n:[[ev(p) for p in e] for e in r] for n,r in s.h.items()}
def dibujar(mallas,tex,tam,centro,esc,giro=0,cab=0,ss=4,luz=(-.35,.65,.68),amb=.62,tope=1.12,brillo=0):
    """mallas -> imagen tam x tam. centro=(x,y) del mundo en el centro; esc=px por unidad; giro en grados"""
    n=tam*ss;Z=np.full((n,n),-1e9);C=np.zeros((n,n,4));g=math.radians(giro);c=math.radians(cab)
    R=np.array([[1,0,0],[0,math.cos(c),-math.sin(c)],[0,math.sin(c),math.cos(c)]])@np.array([[math.cos(g),0,math.sin(g)],[0,1,0],[-math.sin(g),0,math.cos(g)]]);l=np.array(luz)/np.linalg.norm(luz)
    for (nm,ly,cull),v,no,uv in mallas:
        T=tex.get(ly[0][0]) if ly else None;wr=ly[0][1] if ly else(0,0);v=v@R.T;no=no@R.T
        X=(v[...,0]-centro[0])*esc*ss+n/2;Y=n/2-(v[...,1]-centro[1])*esc*ss
        ar=(X[:,1]-X[:,0])*(Y[:,2]-Y[:,0])-(X[:,2]-X[:,0])*(Y[:,1]-Y[:,0])
        for i in range(len(v)):
            A=ar[i]
            if abs(A)<1e-6 or (cull==2 and A<0) or (cull==1 and A>0):continue
            x0,x1=max(int(X[i].min()),0),min(int(X[i].max())+2,n);y0,y1=max(int(Y[i].min()),0),min(int(Y[i].max())+2,n)
            if x0>=x1 or y0>=y1:continue
            yy,xx=np.mgrid[y0:y1,x0:x1]+.5
            a=((X[i,1]-xx)*(Y[i,2]-yy)-(X[i,2]-xx)*(Y[i,1]-yy))/A;b=((X[i,2]-xx)*(Y[i,0]-yy)-(X[i,0]-xx)*(Y[i,2]-yy))/A;w=1-a-b
            m=(a>=0)&(b>=0)&(w>=0)
            if not m.any():continue
            z=a*v[i,0,2]+b*v[i,1,2]+w*v[i,2,2];m&=z>Z[y0:y1,x0:x1]
            if not m.any():continue
            B=np.stack([a[m],b[m],w[m]],1);q=B@no[i];q/=np.maximum(np.linalg.norm(q,axis=1,keepdims=True),1e-6);di=np.clip(q@l,0,1);s=amb+(tope-amb)*di+brillo*di**12 if np.abs(no[i]).sum()>0 else np.ones(len(B))
            if T is not None:
                t=B@uv[i];h,W=T.shape[:2]
                def wrap(k,L,mo):
                    k=np.floor(k*L).astype(int)
                    if mo==0:return np.clip(k,0,L-1)
                    if mo==1:return k%L
                    k=k%(2*L);return np.where(k<L,k,2*L-1-k)
                co=T[wrap(t[:,1],h,wr[1]),wrap(t[:,0],W,wr[0])].astype(float)
            else:co=np.full((len(B),4),200.)
            op=co[:,3]>100;ii=np.argwhere(m)[op];co=co[op];Z[y0+ii[:,0],x0+ii[:,1]]=z[m][op];C[y0+ii[:,0],x0+ii[:,1]]=np.concatenate([np.clip(co[:,:3]*s[op][:,None],0,255),np.full((len(co),1),255)],1)
    a=C.copy();a[...,:3]*=a[...,3:]/255;a=a.reshape(tam,ss,tam,ss,4).mean((1,3));al=a[...,3:];return np.concatenate([np.clip(a[...,:3]*255/np.maximum(al,1),0,255),al],-1).astype(np.uint8)
def pixel(mallas,tex,tam,centro,esc,giro=0,ss=6,borde=.84,marcas=None):
    """como dibujar, pero sin suavizado: borde duro y en cada píxel un solo color (el del grupo que más ocupa)"""
    h=dibujar(mallas,tex,tam*ss,centro,esc*ss,giro,ss=1,amb=.56,tope=1.2,brillo=.35);b=h.reshape(tam,ss,tam,ss,4).transpose(0,2,1,3,4).reshape(tam,tam,ss*ss,4).astype(float);m=b[...,3]>0;c=m.mean(2)>=.5;o=np.zeros((tam,tam,4),np.uint8)
    yy,xx=np.mgrid[:ss,:ss];w=np.exp(-(((yy-(ss-1)/2)**2+(xx-(ss-1)/2)**2)/(ss*.45)**2)).ravel();P=np.pad(c,1);sombra=~P[2:,1:-1]|~P[1:-1,2:]
    if marcas is not None:      # lo mismo con texturas que dicen qué prenda es (código*30, sin luz)
        G=np.zeros((tam,tam),int);e=dibujar(mallas,marcas,tam*ss,centro,esc*ss,giro,ss=1,amb=1,tope=1)[...,0].reshape(tam,ss,tam,ss).transpose(0,2,1,3).reshape(tam,tam,ss*ss);e=np.round(e/30).astype(int)
    for y,x in np.argwhere(c):
        k=m[y,x];p=b[y,x][k][:,:3];q=w[k];d=np.abs(p[:,None]-p[None]).sum(-1);i=(np.exp(-(d/60)**2)*q[None]).sum(1).argmax();z=d[i]<70
        o[y,x]=[*((p[z]*q[z][:,None]).sum(0)/q[z].sum()*(borde if sombra[y,x] else 1)),255]
        if marcas is not None:G[y,x]=np.bincount(e[y,x][k][z],weights=q[z],minlength=8).argmax()
    return o if marcas is None else (o,G)
def cargar(z,n):
    d=wii.lz(wii.u8(wii.lz(z.read(f'NewerSMBW/SpriteTex/{n}.arc.LZ')))['g3d/model.brres']);return d,grupos(d)
