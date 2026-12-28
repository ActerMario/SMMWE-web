# aviso de guardado automático de la 5.0.0: círculo blanco, disquete azul y visto verde (2 píxeles finos por píxel) y su versión normal
from PIL import Image,ImageDraw
import numpy as np,os
W=(255,255,255,255);B=(48,56,248,255);N=(28,28,150,255);L=(206,216,255,255);G=(48,184,80,255);G2=(20,120,60,255)
def circ(d,w):
    Y,X=np.mgrid[:w,:w];r=d/2;A=np.zeros((w,w,4),np.uint8);A[np.hypot(X+.5-r,Y+.5-r)<=r]=W;return Image.fromarray(A)
im=circ(33,34);d=ImageDraw.Draw(im);R=lambda x,y,x2,y2,c:d.rectangle([x,y,x2,y2],fill=c)
R(7,7,25,25,B)
for i in range(3):R(23+i,7,25,7+i-0 if i else 7,W)
for y in range(3):R(23+y,7,25,7+y,W)
for x,y in((7,7),(7,25),(25,25)):im.putpixel((x,y),W)
R(8,7,22,7,N);R(7,8,7,24,N);R(8,25,24,25,N);R(25,10,25,24,N)
for x,y in((23,8),(24,9)):im.putpixel((x,y),N)
R(12,8,12,13,L);R(12,13,21,13,L);R(21,8,21,13,L);R(17,9,19,12,W);R(20,8,20,12,N);R(16,9,16,12,N)
R(12,16,21,16,W);R(12,17,12,25,L);R(21,17,21,25,L);R(13,17,20,25,N)
for y in(18,20,22):R(14,y,19,y,W)
R(9,23,9,23,W)
def visto(ds,P,c1,c2,g):
    for a,b in zip(P,P[1:]):ds.line([a,b],fill=c1,width=g)
for dx,dy,c in((0,1,G2),(0,0,G)):
    P=[(18+dx,21+dy),(22+dx,25+dy),(29+dx,18+dy)]
    for o in(0,1,2):d.line([(P[0][0],P[0][1]+o),(P[1][0],P[1][1]+o)],fill=c);d.line([(P[1][0],P[1][1]+o),(P[2][0],P[2][1]+o)],fill=c)
a=np.array(im);fu=np.array(circ(33,34))[...,3]==0;a[fu]=0;im=Image.fromarray(a)
os.makedirs('ui/spr_ag_aviso',exist_ok=True);im.save('ui/spr_ag_aviso/0.png')
M="""
.NNNNNNN..
NBLBWLBBN.
NBLBWLBBBN
NBLLLLBBBN
NBBBBBBBBN
NBWWWWWBBN
NBLNNNLBBN
NBLWWWLBBN
NBLNNNLBBN
.NNNNNNNN.""".split()
p=circ(17,17);q=dict(N=N,B=B,L=L,W=W)
for y,r in enumerate(M):
    for x,c in enumerate(r):
        if c!='.':p.putpixel((3+x,3+y),q[c])
for x,y in((8,10),(9,11),(10,12),(11,11),(12,10),(13,9)):
    p.putpixel((x,y),G);p.putpixel((x,y+1),G)
p.save('ag1.png')
s=Image.new('RGB',(1000,500),(150,140,120));s.paste(im.resize((476,476),0),(5,5),im.resize((476,476),0));s.paste(p.resize((476,476),0),(500,5),p.resize((476,476),0));s.save('v7/dq.png')
