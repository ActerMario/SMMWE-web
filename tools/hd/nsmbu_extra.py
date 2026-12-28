# castillo, banderín, meta… de NSMBU en HD a partir de SMMWE2; cada entorno se tiñe con el cambio de color que tienen los nuestros
import sys,glob,os;sys.argv=['x']
exec(open('falt.py',encoding='utf8').read().split("if __name__")[0])
import numpy as np
V='D:/Neizan/SMMWE2/recursos_vene/sprites/'
vv=lambda s:[Image.open(V+s+'/%d.png'%i).convert('RGBA') for i in range(len(glob.glob(V+s+'/*.png')))]
pm=lambda a:(lambda q:np.dstack([q[...,:3]*q[...,3:]/255,q[...,3]]))(np.asarray(a).astype(float))
def lienzo(b,a):   # b (HD) sobre el lienzo doble de a, con el mejor encaje
    W,H=a.width*2,a.height*2;ba=a.getbbox();bb=b.getbbox();b=b.crop(bb);x0,y0=ba[0]+ba[2]-b.width/2,ba[3]*2-b.height;best=None;A=pm(a)
    for dx in range(-3,4):
        for dy in range(-4,5):
            im=Image.new('RGBA',(W,H));im.paste(b,(round(x0)+dx,round(y0)+dy));e=np.abs(pm(im.resize(a.size,Image.BOX))-A).mean()
            if best is None or e<best[0]:best=(e,im)
    return best
def tinte(h,a0,a1):   # polinomio por color: cómo pasa a0 a a1
    A=np.asarray(a0).astype(float);B=np.asarray(a1).astype(float);m=(A[...,3]>200)&(B[...,3]>200);X=A[m][:,:3]/255;Y=B[m][:,:3]/255
    F=lambda q:np.column_stack([q,q**2,q[:,:1]*q[:,1:2],q[:,1:2]*q[:,2:],q[:,:1]*q[:,2:],np.ones(len(q))])
    M=np.linalg.solve(F(X).T@F(X)+np.eye(10)*.02,F(X).T@Y);H=np.array(h).astype(float);v=H[...,3]>0;H[v,:3]=(F(H[v][:,:3]/255)@M).clip(0,1)*255;return Image.fromarray(H.astype(np.uint8))
def iguala(h,a):   # mismos tonos que el nuestro: reparto de cada color igualado
    H=np.array(h).astype(float);v=H[...,3]>0;A=np.asarray(a);w=A[...,3]>200;t=np.linspace(0,1,64)
    for c in range(3):
        x=H[...,c][v];q=np.quantile(x,t);q=np.maximum.accumulate(q+np.arange(64)*1e-6);H[...,c][v]=np.interp(x,q,np.quantile(A[...,c][w],t))
    return Image.fromarray(H.clip(0,255).astype(np.uint8))
def sal(s,L):
    os.makedirs('ui/'+s,exist_ok=True)
    for i,a in L.items():a.save('ui/%s/%d.png'%(s,i))
S=[]
for s in('spr_NSMBU_castle','spr_NSMBU_flagpole','spr_NSMBU_meta_res'):
    A=ours(s);H=vv(s);E=[lienzo(H[0],a) for a in A[:10 if 'castle' in s else 11]];b=min(range(len(E)),key=lambda i:E[i][0]);print(s,'base',b,[round(e[0],1) for e in E]);h=E[b][1]
    L={i:(h if i==b else tinte(h,A[b],a)) for i,a in enumerate(A) if a.size==A[b].size}
    if 'meta' in s:   # la bandera no se tiñe, solo el palo
        for i in L:L[i].paste(h.crop((0,0,56,h.height)),(0,0))
    if 'castle' in s:
        L={i:iguala(h,A[i]) for i in range(10)}
        L[10]=lienzo(H[1],A[10])[1];f=ours('spr_NSMBU_castle_front');w=f[0].width*2;W=A[0].width*2;fr={}
        # el frente es la parte derecha del castillo
        best=min(((np.abs(pm(A[2].crop((x,0,x+f[0].width,f[0].height)))-pm(f[2])).mean(),x) for x in range(0,A[0].width-f[0].width+1)));print('frente en',best)
        fr={i:a.crop((best[1]*2,0,best[1]*2+w,f[0].height*2)) for i,a in L.items()}
        for i,a in fr.items():   # con el mismo recorte que el nuestro
            q=np.array(a);k=np.repeat(np.repeat(np.asarray(f[2])[...,3],2,0),2,1)>0;q[~k]=0;fr[i]=Image.fromarray(q)
        sal('spr_NSMBU_castle_front',fr);S.append(('spr_NSMBU_castle_front',fr))
    sal(s,L);S.append((s,L))
for s in('spr_door_symbols','spr_condicion_obtenida','spr_paracaidas','spr_NSMBU_wings_dead'):
    A=ours(s);H=vv(s);L={i:lienzo(H[i],a) for i,a in enumerate(A) if i<len(H) and H[i].getbbox() and (H[i].getbbox()[2]-H[i].getbbox()[0])>1.5*(a.getbbox()[2]-a.getbbox()[0])};print(s,{i:round(e[0],1) for i,e in L.items()});L={i:e[1] for i,e in L.items()};sal(s,L);S.append((s,L))
im=Image.new('RGB',(1900,1250),(110,110,140));y=0
for s,L in S:
    x=h=0;A=ours(s)
    for i,a in L.items():
        a=a.crop((0,0,a.width,min(a.height,180)));im.paste(a,(x,y),a);x+=a.width+3;h=max(h,a.height)
    y+=h+6
im.crop((0,0,1900,min(y,1250))).save('v7/ns.png')
