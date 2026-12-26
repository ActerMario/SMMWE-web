# Logo de Newer hecho sobre el de NSMBU (spr_carteles 3): mismas letras de SUPER MARIO BROS, fondo azul a rayas,
# el estallido rojo de "Newer" donde la estrella, "Wii" donde la U y la base de hierba y hierro
import sys;sys.path[:0]=['tools/newer','tools']
from comp import fr
from PIL import Image
import numpy as np
AZ,AZ2=(24,64,176),(34,82,204);NE=(28,28,34);GR=(58,58,66);RO=(222,20,30);RO2=(150,8,20);BL=(255,255,255);VE,VE2=(120,200,40),(84,160,28)
def grande():
    a=np.asarray(fr('spr_carteles')[3]).copy();H,W=a.shape[:2];am=(a[...,:3]==(253,217,1)).all(-1)
    for y in range(H):
        for x in range(W):
            if a[y,x,3] and am[y,x]:a[y,x,:3]=AZ2 if (x+y)%6<3 else AZ
    P=lambda x,y,c:a.__setitem__((y,x),(*c,255))
    F=lambda x,y:P(x,y,AZ2 if (x+y)%6<3 else AZ)
    # fuera la estrella y la U; SUPER un píxel a la izquierda para que quepa "Wii"
    sup=a[3:10,13:30].copy();est=a[4:11,4:12].copy()
    for y in range(3,10):
        for x in range(1,40):F(x,y)
    for x in range(1,3):F(x,9);F(x,8)
    a[3:10,12:29]=sup
    N=(0,0,0);T=[(255,)*3,(255,)*3,(232,)*3,(210,)*3,(190,)*3]
    for y in range(4,10):P(11,y,N);P(29,y,N)
    for x in range(29,40):
        for y in range(4,10):P(x,y,N)
    for j,l in enumerate(["#...#.#.#","#...#....","#.#.#.#.#","#.#.#.#.#",".#.#..#.#"]):
        for i,c in enumerate(l):
            if c=='#':P(30+i,5+j,T[j])
    # estallido rojo de "Newer"
    # la estrellita de NSMBU (allí es el "New"), de azul a rojo
    for j in range(est.shape[0]):
        for i in range(est.shape[1]):
            r,g,b=(int(v) for v in est[j,i,:3])
            if (r,g,b)==(253,217,1) or (AZ==(r,g,b)) or (AZ2==(r,g,b)) or 4+j>9:continue
            if b>r+20:                                   # azules -> rojos con la misma luz
                k=(g+b)/2;c=(min(255,int(110+k*.62)),int(max(0,k-150)*.35),int(max(0,k-150)*.35))
            else:c=(r,g,b)
            P(3+i,4+j,c)
    for x in range(4,12):P(x,4,N) if a[4,x,2]>150 else None
    for y in range(4,10):P(3,y,N) if y>7 else None
    for x in range(2,40):P(x,10,N)
    for x,y in((4,4),(11,4),(3,8)):F(x,y)   # esquinas recortadas, como en el de NSMBU
    # base: hierba a la izquierda y hierro a la derecha (la raya naranja del de NSMBU)
    for x in range(3,40):
        c=(VE if (x//2)%2 else VE2) if x<22 else NE
        if a[17,x,3]:P(x,17,c)
        if 3<x<39:P(x,18,(tuple(int(v*.75) for v in c) if x<22 else NE))
    # debajo de la O, una pieza aparte: redonda y lisa
    for y in(17,18):
        P(18,y,NE)
        for x,c in((19,(108,186,36)),(20,(150,222,70)),(21,(62,122,20))):P(x,y,c if y==17 else tuple(int(v*.8) for v in c))
    # cuatro tornillos debajo de la R y otros cuatro debajo de la "ii"
    for x0 in(29,36):
        for x,y in((x0,17),(x0+2,17),(x0-1,18),(x0+1,18)):P(x,y,(104,104,116) if y==17 else (78,78,88))
    return a

def chico():
    a=np.asarray(fr('spr_carteles_small')[3]).copy();H,W=a.shape[:2]
    for y in range(H):
        for x in range(W):a[y,x]=(*(AZ2 if (x+y)%6<3 else AZ),255)
    L=dict(N=["#..#","##.#","##.#","#.##","#.##","#..#","#..#"],E=["###","#..","#..","##.","#..","#..","###"],W=["#...#","#...#","#...#","#.#.#","#.#.#","#.#.#",".#.#."],R=["##.","#.#","#.#","##.","#.#","#.#","#.#"])
    x=1
    for c in "NEWER":
        for j,l in enumerate(L[c]):
            for i,q in enumerate(l):
                if q=='#':a[3+j,x+i,:3]=(255-j*8,)*3
        x+=len(L[c][0])+1
    b=a.copy();bl=np.zeros((H,W),bool);x=1
    for c in "NEWER":
        for j,l in enumerate(L[c]):
            for i,q in enumerate(l):
                if q=='#':bl[3+j,x+i]=1
        x+=len(L[c][0])+1
    a[2:11,0:24,:3]=RO;a[7:11,0:24,:3]=RO2
    a[1,1:23,:3]=0;a[11,1:23,:3]=0;a[2:11,24,:3]=0;a[2:11,0,:3]=0
    a[bl]=b[bl];return a
if __name__=='__main__':
    o=Image.new('RGB',(1140,460),(90,90,90))
    for q,k in((grande(),0),(chico(),860)):
        q=Image.fromarray(q);z=20 if k==0 else 11;q=q.resize((q.width*z,q.height*z),0);o.paste(q,(k,0),q)
    o.save('D:/Temp/fotos/lg.png')
