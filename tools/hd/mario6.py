# Mario constructor de la intro a partir del arte oficial que pasó el usuario (420.png): normal y de Navidad
import numpy as np,glob,shutil,os
from PIL import Image,ImageFilter
B='D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-HD/sprites/'
src='mario_oficial.png'
if not os.path.exists(src):shutil.copy('D:/Temp/claude/b23666a614c6505d/10de28ce-5a56-41be-8526-6fc05ed118dc/images/420.png',src)
A=np.array(Image.open(src).convert('RGB')).astype(float)[240:515,540:715]
bg=A[0,0].copy();d=np.sqrt(((A-bg)**2).sum(-1))
fondo=d<14
# solo manchas grandes de fondo (los botones y el casco no llegan a ese amarillo)
lab=np.zeros(fondo.shape,int);n=0
for y,x in zip(*np.nonzero(fondo)):
    if lab[y,x]:continue
    n+=1;st=[(y,x)];lab[y,x]=n;c=[]
    while st:
        a,b=st.pop();c.append((a,b))
        for q,w in((a+1,b),(a-1,b),(a,b+1),(a,b-1)):
            if 0<=q<fondo.shape[0] and 0<=w<fondo.shape[1] and fondo[q,w] and not lab[q,w]:lab[q,w]=n;st.append((q,w))
    if len(c)<12:
        for a,b in c:fondo[a,b]=False
    else:print('fondo',len(c),c[0])
al=np.where(fondo,0,1.);C=A.copy()
# borde: quita el amarillo mezclado usando el color de dentro más cercano
H,W=al.shape
dist=np.full(al.shape,9);dist[fondo]=0
for k in(1,2,3):
    p=np.pad(dist,1,mode='edge');m=np.minimum.reduce([p[:-2,1:-1],p[2:,1:-1],p[1:-1,:-2],p[1:-1,2:]]);dist[(dist==9)&(m==k-1)]=k
for y,x in zip(*np.nonzero((dist==1)|(dist==2))):
    y0,y1,x0,x1=max(0,y-3),y+4,max(0,x-3),x+4
    q=dist[y0:y1,x0:x1]>=3
    if not q.any():continue
    yy,xx=np.nonzero(q);r=(yy+y0-y)**2+(xx+x0-x)**2;i=np.argsort(r)[:3];F=A[y0:y1,x0:x1][q][i].mean(0)
    v=F-bg;t=np.clip(((A[y,x]-bg)@v)/(v@v+1e-6),0,1)
    if t<.92 and (v@v)>900:al[y,x]=t;C[y,x]=F
yy,xx=np.nonzero(al>.4);bx=(xx.min(),yy.min(),xx.max()+1,yy.max()+1);print('caja',bx,bx[2]-bx[0],bx[3]-bx[1])
P=np.dstack([C*al[...,None],al*255])[bx[1]:bx[3],bx[0]:bx[2]]
o1=Image.open(glob.glob(B+'spr_mario_intro2/*.png')[0]).convert('RGBA');bb=o1.getchannel('A').point(lambda v:255*(v>100)).getbbox();print('caja juego',bb)
def esc(M,w,h):
    r=[np.array(Image.fromarray(M[...,k].astype('float32')).resize((w,h),Image.LANCZOS)) for k in range(4)];r=np.dstack(r);a=np.clip(r[...,3:],0,255);c=np.where(a>8,r[...,:3]/np.maximum(a/255,.03),0)
    return Image.fromarray(np.dstack([np.clip(c,0,255),a]).round().astype('uint8'))
w,h=(bb[2]-bb[0])*4,(bb[3]-bb[1])*4;M=esc(P,w,h)
N=Image.new('RGBA',(54*4,91*4));N.paste(M,(bb[0]*4,bb[1]*4));N.save('tit/m_normal.png')
o2=Image.open(glob.glob(B+'spr_mario_intro_navidad/*.png')[0]).convert('RGBA')
o=Image.new('RGB',(1500,760),(60,120,200))
for i,(im,k) in enumerate(((o1,8),(N,2),(o2,8))):j=im.resize((im.width*k,im.height*k),0);o.paste(j,(10+i*480,10),j)
o.save('tit/mi.png')
