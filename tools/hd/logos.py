# logos oficiales de SMM2 (imagen del usuario) al tamaño de los del vídeo: colores planos, sin mezclas ni suavizado
from PIL import Image
import numpy as np,functools
C=[(2,2,242,129),(245,2,485,129),(488,2,726,129),(2,132,242,259),(245,132,485,259)]
# paleta de cada logo: el fondo primero; el número es cuánto se favorece ese color (las letras, para que se lean)
P=[[((224,90,24),1),((255,226,190),1),((122,62,30),1),((176,84,30),.6)],
   [((255,216,168),1),((24,150,216),1.05),((8,62,108),1),((34,26,24),1),((248,152,40),1),((196,104,24),.9)],
   [((144,255,255),1),((0,0,0),1),((234,78,60),1.05),((76,180,224),1.05),((255,240,0),1.05),((46,172,86),1.05)],
   [((255,217,0),1),((255,255,255),1.05),((0,148,208),1),((24,24,30),1),((92,96,108),.9),((150,154,164),.8),((56,58,68),.8)],
   [((20,144,255),1),((40,36,36),1),((255,255,255),1.05),((232,24,16),1),((160,12,12),.9),((24,190,32),1),((12,128,24),.9),((255,204,16),1),((236,140,8),.9),((84,176,240),1),((248,128,196),1),((206,72,150),.9),((214,206,190),.9)]]
@functools.lru_cache(None)
def chico(i,ancho):
    A=np.array(Image.open('logos_smm2.png').convert('RGB').crop(C[i])).astype(int);pal=np.array([p[0] for p in P[i]]);w=np.array([p[1] for p in P[i]])
    f=np.median(A[4:10,20:-20].reshape(-1,3),0);d=np.abs(A-f).max(2)>40;d[:3]=d[-3:]=0;d[:,:3]=d[:,-3:]=0;ys,xs=np.nonzero(d);x0,y0,x1,y1=xs.min(),ys.min(),xs.max()+1,ys.max()+1
    k=ancho/(x1-x0);M=8;B=Image.fromarray(A.astype(np.uint8));s=1/k;n0=int(np.ceil((y1-y0)*k))+1;best=None
    for fx in np.arange(0,1,.2):
        for fy in np.arange(0,1,.2):
            W,H=ancho+1,n0;bx=(x0-fx*s,y0-fy*s,x0-fx*s+W*s,y0-fy*s+H*s);bx=(max(0,bx[0]),max(0,bx[1]),bx[2],bx[3])
            X=np.array(B.transform((W*M,H*M),Image.AFFINE,((bx[2]-bx[0])/(W*M),0,bx[0],0,(bx[3]-bx[1])/(H*M),bx[1]),Image.BILINEAR)).astype(int);I=np.abs(X[:,:,None]-pal[None,None]).sum(3).argmin(2)
            n=np.stack([(I==j).reshape(H,M,W,M).sum((1,3)) for j in range(len(pal))],2)/M/M*w;q=np.sort(n,2)[...,-1];m=q[n[...,0]<.98].mean()
            if best is None or m>best[0]:best=(m,n.argmax(2))
    I=best[1]
    for _ in range(2):   # motas de un píxel
        Q=np.pad(I,1);N=np.stack([Q[1+a:Q.shape[0]-1+a,1+b:Q.shape[1]-1+b] for a,b in((0,1),(1,0),(0,-1),(-1,0),(1,1),(1,-1),(-1,1),(-1,-1))],2);so=(N==I[...,None]).sum(2)==0
        ct=np.stack([(N==j).sum(2) for j in range(len(pal))],2);I=np.where(so,ct.argmax(2),I)
    # restos de mezcla en el contorno: manchas pequeñas de un color de letra
    import cv2
    for j,lim in {1:{4:14,5:14},2:{2:14,3:26,4:14,5:14},4:{9:26,10:26,11:26,12:8,5:6,6:6}}.get(i,{}).items():
        for _ in range(3):
            n,l,st,_c=cv2.connectedComponentsWithStats((I==j).astype(np.uint8),connectivity=4);mal=np.isin(l,[k for k in range(1,n) if st[k,4]<lim])
            if not mal.any():break
            Q=np.where(mal,-1,I);Q=np.pad(Q,1);ct=np.stack([sum((Q[1+a:Q.shape[0]-1+a,1+b:Q.shape[1]-1+b]==t).astype(int) for a in(-1,0,1) for b in(-1,0,1)) for t in range(len(pal))],2);ct[...,j]=0;I=np.where(mal,ct.argmax(2),I)
    y,x=np.nonzero(I);return I[y.min():y.max()+1,x.min():x.max()+1]
def logo(i,W=168,H=88,ancho=None):
    # los colores oficiales tal cual: solo se reduce, y el fondo queda liso
    a=Image.open('logos_smm2.png').convert('RGB').crop(C[i]);A=np.array(a).astype(int);f=np.median(A[4:10,20:-20].reshape(-1,3),0);d=np.abs(A-f).max(2)>40;d[:3]=d[-3:]=0;d[:,:3]=d[:,-3:]=0;ys,xs=np.nonzero(d);b=(xs.min()-1,ys.min()-1,xs.max()+2,ys.max()+2)
    L=a.crop(b);w=ancho or (124,146,144,140,110)[i];h=round(L.height*w/L.width);X=np.array(L.resize((w,h),Image.LANCZOS)).astype(int);X[np.abs(X-f).max(2)<16]=f
    im=Image.new('RGB',(W,H),tuple(int(v) for v in f));im.paste(Image.fromarray(X.clip(0,255).astype(np.uint8)),((W-w)//2+(3 if i==3 else 0),(H-h)//2-2));return im
def newer(W=168,H=88,k=.208):   # Newer SMB Wii: el logo recortado sobre rayas azules como las suyas
    A=np.array(Image.open('logo_newer.jpg').convert('RGB')).astype(int)[60:420];c1,c2=[np.median(q,0) for q in (lambda B:(B[B[:,2]>np.median(B[:,2])],B[B[:,2]<=np.median(B[:,2])]))(A[4:24].reshape(-1,3))]
    d=np.minimum(np.abs(A-c1).max(2),np.abs(A-c2).max(2));e=c1-c2;t=((A-c2)@e/(e@e)).clip(0,1);d=np.minimum(d,np.abs(A-(c2+t[...,None]*e)).max(2));m=(d>26).astype(np.uint8)
    import cv2
    m=cv2.morphologyEx(m,cv2.MORPH_OPEN,np.ones((3,3),np.uint8));n,l,st,_=cv2.connectedComponentsWithStats(m);m=np.isin(l,[j for j in range(1,n) if st[j,4]>400]).astype(np.uint8);x,y,w,h=cv2.boundingRect(m)
    L=Image.fromarray(np.dstack([A.astype(np.uint8),m*255])).crop((x,y,x+w,y+h));P=np.array(L).astype(float);P[...,:3]*=P[...,3:]/255;n=(round(w*k),round(h*k));Z=np.dstack([np.array(Image.fromarray(P[...,j].astype(np.float32)).resize(n,Image.LANCZOS)) for j in range(4)]);al=(Z[...,3:]/255).clip(0,1)
    Y,X=np.mgrid[:H,:W];r=((X+Y)//6%2)[...,None];B=np.where(r==0,c1,c2);ox,oy=(W-n[0])//2,(H-n[1])//2;B[oy:oy+n[1],ox:ox+n[0]]=B[oy:oy+n[1],ox:ox+n[0]]*(1-al)+Z[...,:3];return Image.fromarray(B.clip(0,255).astype(np.uint8))
if __name__=='__main__':
    im=Image.new('RGB',(1540,810),(110,110,140))
    for i in range(6):a=logo(i) if i<5 else newer();im.paste(a.resize((504,264),0),(i%3*512,i//3*270));im.paste(a.resize((210,110),0),(i*220,560))
    im.save('v7/lg7.png')
