import sys,os,json
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
from comp import suelo,fr
def r16(im):
    a=np.asarray(im.convert('RGBA')).astype(float);a[...,:3]*=a[...,3:]/255
    b=np.stack([np.asarray(Image.fromarray(a[...,i].astype('f4')).resize((16,16),Image.LANCZOS)) for i in range(4)],-1)
    al=np.clip(b[...,3:],0,255);c=np.clip(b[...,:3]*255/np.maximum(al,1),0,255);al=np.where(al>127,255,0)
    return np.concatenate([c,al],-1).astype(np.uint8)
# posiciones de la plantilla de Newer
P=dict(ul=0,ur=1,up=2,l=16,r=17,c=18,dl=80,dr=81,d=34,iur=50,iul=51,idr=66,idl=67)
def piezas(n,**k):
    q={**P,**k};S=suelo(n);return {a:r16(S[b]) for a,b in q.items()}
def pon(o,T,k,si,junto,der):
    if not si:return
    q=T[k];d=np.abs(q[...,:3].astype(int)-T['c'][...,:3]).sum(-1)>30;m=np.zeros((16,16),bool);f=0 if k[1]=='u' else 15;m[f]=d[f]
    for _ in range(40):   # solo lo que está unido al borde de fuera, sin motas sueltas de tierra
        e=m.copy();e[1:]|=m[:-1];e[:-1]|=m[1:];e[:,1:]|=m[:,:-1];e[:,:-1]|=m[:,1:];m=e&d
    # con hierba a los dos lados cada una se queda en su mitad: el borde redondo se arrima al centro
    for x in range(16):
        s=x
        if junto:
            if der:
                if x<8:continue
                s=x-6 if x<12 else x
            else:
                if x>7:continue
                s=x+6 if x>3 else x
        c=m[:,s];o[c,x]=q[c,s]
def pieza(T,m):
    u,r,d,l,ul,ur,dl,dr=[m>>i&1 for i in range(8)]
    o=np.zeros((16,16,4),np.uint8)
    # cada pieza oficial va entera: solo se parte por la mitad si le falta suelo por los dos lados opuestos
    F='' if l and r else 'r' if l else 'l' if r else None;V='' if u and d else 'd' if u else 'u' if d else None
    for iy in(0,1):
        for ix in(0,1):
            vn=('d' if iy else 'u') if V is None else V;hn=('r' if ix else 'l') if F is None else F;ys=slice(iy*8,iy*8+8);xs=slice(ix*8,ix*8+8)
            o[ys,xs]=T[('up' if vn=='u' and not hn else vn+hn) or 'c'][ys,xs]
    # una sola fila: la hierba cuelga más de media casilla
    if V is None:
        for ix in(0,1):
            hn=('r' if ix else 'l') if F is None else F;xs=slice(ix*8,ix*8+8);o[:12,xs]=T['u'+hn if hn else 'up'][:12,xs]
    # rincones: solo la hierba (lo que cambia respecto al interior), entera y con su borde redondo
    a=u and r and not ur;b=u and l and not ul;pon(o,T,'iur',a,b,True);pon(o,T,'iul',b,a,False)
    a=d and r and not dr;b=d and l and not dl;pon(o,T,'idr',a,b,True);pon(o,T,'idl',b,a,False)
    return o
MAPA=["............................",
      "...###............#.........",
      "...###....#######.#...####..",
      "..........#######.#..######.",
      "#.........###.###......##...",
      "###..............#.....##...",
      "#####....##.....###....##...",
      "############..######..######",
      "############..##############"]
def muestra(T,k=2):
    H,W=len(MAPA),len(MAPA[0]);o=np.zeros((H*16,W*16,4),np.uint8);o[...]=(110,170,240,255)
    g=lambda x,y:(x<0 or x>=W or y>=H) or (y>=0 and MAPA[y][x]=='#')
    for y in range(H):
        for x in range(W):
            if MAPA[y][x]!='#': continue
            u,r,d,l=g(x,y-1),g(x+1,y),g(x,y+1),g(x-1,y);m=u|r<<1|d<<2|l<<3|(u and l and g(x-1,y-1))<<4|(u and r and g(x+1,y-1))<<5|(d and l and g(x-1,y+1))<<6|(d and r and g(x+1,y+1))<<7
            p=pieza(T,m);s=o[y*16:y*16+16,x*16:x*16+16];M=p[...,3]>0;s[M]=p[M]
    return Image.fromarray(o).resize((W*16*k,H*16*k),0)
if __name__=='__main__':
    L=sys.argv[2:];C=2;ims=[muestra(piezas(n)) for n in L];w,h=ims[0].size
    o=Image.new('RGB',(C*(w+6),-(-len(L)//C)*(h+6)))
    for i,m in enumerate(ims): o.paste(m,(i%C*(w+6),i//C*(h+6)))
    o.save(sys.argv[1])
