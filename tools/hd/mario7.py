# Mario de la intro en Navidad: el cuerpo es el arte oficial; el gorro y el regalo, los del sprite del juego
import numpy as np,glob
from PIL import Image,ImageFilter
B='D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-HD/sprites/'
g=lambda n:np.array(Image.open(glob.glob(B+n+'/*.png')[0]).convert('RGBA')).astype(float)
a=np.pad(g('spr_mario_intro2'),((0,0),(0,6),(0,0)));b=g('spr_mario_intro_navidad')
d=np.abs(a-b).sum(-1)>24;Y,X=np.mgrid[:91,:60]
reg=d&(X<15)&(Y<21)
gor=d&~reg&(b[...,3]>90);
s=b[...,:3].min(-1)>150;gor|=(b[...,3]>90)&(X>=20)&(X<=36)&(Y<=11)      # blanco igual al de la M del casco
R,G,Bl=b[...,0],b[...,1],b[...,2]
def limpia(L,m):   # halo amarillo del fondo viejo: color del vecino bueno más cercano
    L=L.copy();mal=m&(R>200)&(G>170)&(G-Bl>45);bu=m&~mal;yb,xb=np.nonzero(bu)
    for y,x in zip(*np.nonzero(mal)):
        i=np.argmin((yb-y)**2+(xb-x)**2);L[y,x,:3]=L[yb[i],xb[i],:3]
    return L
def capa(L,m):L=L.copy();L[~m]=0;return L
W,H=240,364
G4=capa(limpia(b,gor),gor);G4[gor,3]=255
P=np.dstack([G4[...,:3]*G4[...,3:]/255,G4[...,3]])
r=np.dstack([np.array(Image.fromarray(P[...,k].astype('float32')).resize((W,H),Image.BICUBIC)) for k in range(4)])
al=np.clip(r[...,3]/255,0,1);c=np.clip(r[...,:3]/np.maximum(al[...,None],.05),0,255)
al=np.clip((al-.5)*2.6+.5,0,1)
im=Image.fromarray(c.astype('uint8')).filter(ImageFilter.UnsharpMask(3,60,0));c=np.array(im).astype(float)
# pelusa fina en lo blanco (la del sprite es de un píxel entero de juego)
rng=np.random.default_rng(7);n=rng.normal(0,1,(H,W));n=(n+np.roll(n,1,0)+np.roll(n,1,1)+np.roll(n,(1,1),(0,1)));n/=n.std()
bl=(c.max(-1)-c.min(-1))<38;c[bl]=np.clip(c[bl]+n[bl][:,None]*4,0,255)
M=np.array(Image.open('tit/m_normal.png')).astype(float);M=np.pad(M,((0,0),(0,24),(0,0)))
# fuera casco y bloque: donde el sprite navideño ya no los tiene
q=lambda m:np.kron(m,np.ones((4,4)))>0
casco=q(d&(a[...,3]>90)&~reg);M[casco&(al<.5)&(np.kron(b[...,3]<90,np.ones((4,4)))>0),3]=0
bloque=q((a[...,3]>90)&(X<15)&(Y>=8)&(Y<20)&d);M[bloque,3]=0
M[:78,10:58,3]=0
enc=np.cumsum(al>.5,0)==0;enc[:,:64]=False;enc[100:]=False;M[enc,3]=0;yy4,xx4=np.mgrid[:H,:W]
fuera=(yy4<84)&(al<.5)&((xx4<74)|(xx4>192))&(xx4>=64);M[fuera,3]=0
blanc=(R>170)&(G>170)&(Bl>110);reg2=(X<15)&(Y<20)&(b[...,3]>90)&~blanc&(R>120)&(R-Bl>90);E=b
def sobre(D,S):
    A=S[...,3:]/255;ad=D[...,3:]/255;o=A+ad*(1-A);col=(S[...,:3]*A+D[...,:3]*ad*(1-A))/np.maximum(o,1e-6);return np.dstack([col,o*255])
gift=np.repeat(np.repeat(capa(E,reg2),4,0),4,1);gift[...,3]=(gift[...,3]>0)*255.
N=sobre(M,np.dstack([c,al*255]));N=sobre(N,gift)
N=Image.fromarray(N.clip(0,255).round().astype('uint8'));N.save('tit/m_navidad.png')
o=Image.new('RGB',(1500,760),(60,120,200))
for i,(k,z) in enumerate(((Image.fromarray(b.astype('uint8')),8),(N,2),(Image.open('tit/m_normal.png'),2))):j=k.resize((k.width*z,k.height*z),0);o.paste(j,(5+i*495,10),j)
o.save('tit/mj.png')
