# Fondo HD de iniciar sesión: patrón de la foto de la 5.0.0 (baldosa juntando repeticiones) + degradado y marco
from PIL import Image, ImageFilter
import numpy as np
im=Image.open('D:/Temp/claude/b23666a614c6505d/10de28ce-5a56-41be-8526-6fc05ed118dc/images/402.webp').convert('L').filter(ImageFilter.MedianFilter(3))
a=np.asarray(im).astype(float);H,W=a.shape
M=np.ones((H,W),bool)
yy,xx=np.mgrid[0:H,0:W]
M&=(xx>36)&(xx<1118)&(yy<1300)&(yy>400-xx*0.112+2)
def tapa(x0,y0,x1,y1):M[y0:y1,x0:x1]=False
for q in((115,660,1040,820),(115,836,1040,995),(360,895,510,1045),(112,1008,200,1098),(222,1020,815,1100),(165,445,350,680),(362,545,480,680),(485,532,620,680),(690,350,840,540),(862,508,1002,645),(110,1165,400,1290),(770,1220,1050,1290)):tapa(*q)
bad=(a>78);from PIL import ImageFilter as F
b=Image.fromarray((bad*255).astype('uint8')).filter(F.MaxFilter(9));M&=np.asarray(b)==0
def periodo(eje,lo,hi):
    best=None
    for p in np.arange(lo,hi,.5):
        q=int(p)
        if eje==0:A,B=a[:,q:],a[:,:-q];m=M[:,q:]&M[:,:-q]
        else:A,B=a[430:660][None],a[430+q:660+q][None];m=(M[430:660]&M[430+q:660+q])[None]
        A=A[m]-A[m].mean();B=B[m]-B[m].mean();c=(A*B).sum()/np.sqrt((A*A).sum()*(B*B).sum())
        if best is None or c>best[0]:best=(c,q)
    return best
PX,PY=327,490
# quitar degradado: por filas, con percentil bajo de lo no tapado (suavizado)
bs=np.full(H,np.nan)
for y in range(H):
    v=a[y][M[y]]
    if len(v)>25:bs[y]=np.percentile(v,20)
I=np.arange(H);ok=~np.isnan(bs);bs=np.interp(I,I[ok],bs[ok]);k=np.ones(61)/61;bs=np.convolve(np.pad(bs,30,'edge'),k,'valid')
d=a-bs[:,None]
S=np.zeros((PY,PX));N=np.zeros((PY,PX));VV=[[[] for _ in range(PX)] for _ in range(PY)]
top=np.arange(H)<830                       # abajo el dibujo casi no se ve: pesa menos
for y in range(H):
    w=1.0 if top[y] else (.35 if y<1130 else 0)
    if not w:continue
    q=M[y];xs=np.nonzero(q)[0];np.add.at(S[y%PY],xs%PX,d[y,xs]*w);np.add.at(N[y%PY],xs%PX,w)
T=np.where(N>0,S/np.maximum(N,1e-6),0)
# binario nítido por zonas
Z=2;tt=Image.fromarray(np.clip(T*8+60,0,255).astype('uint8'))
tt=tt.resize((PX*Z,PY*Z),Image.BICUBIC);t=np.asarray(tt).astype(float)
big=np.tile(t,(3,3));mx=np.asarray(Image.fromarray(big.astype('uint8')).resize((PX,PY)).filter(F.MaxFilter(15)).resize((big.shape[1],big.shape[0]),Image.BILINEAR)).astype(float)
mn=np.asarray(Image.fromarray(big.astype('uint8')).resize((PX,PY)).filter(F.MinFilter(15)).resize((big.shape[1],big.shape[0]),Image.BILINEAR)).astype(float)
B=((big>(mx+mn)/2)&(mx-mn>34))[PY*Z:2*PY*Z,PX*Z:2*PX*Z]
Image.fromarray((B*255).astype('uint8')).save('v7/tile.png')
Image.fromarray(np.clip(T*8+60,0,255).astype('uint8')).save('v7/tile0.png')
