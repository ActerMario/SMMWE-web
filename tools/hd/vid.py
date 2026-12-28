# Iconos del editor sacados del vídeo a 1080p (5 píxeles de pantalla por píxel del juego = 2,5 por píxel HD)
from PIL import Image,ImageDraw
import numpy as np,cv2,glob,os,json
F={int(os.path.basename(p)[:-4]):np.array(Image.open(p).convert('RGB')) for p in glob.glob('v7/f/*.png')}
def caja(f,a,b,c,d,u=236):   # trozo blanco más grande de la zona
    m=(f[b:d,a:c].min(2)>u).astype(np.uint8);n,l,s,_=cv2.connectedComponentsWithStats(m,connectivity=4);k=1+s[1:,4].argmax();x,y,w,h,_=s[k];return a+x,b+y,w,h
def fase(G,x0,y0,w,h):   # desplazamiento con el que las casillas salen más lisas
    best=None
    for fx in np.arange(-1.5,1.51,.25):
        for fy in np.arange(-1.5,1.51,.25):
            e=0
            X=np.round(x0+fx+2.5*np.arange(w)+1.25-.5).astype(int);Y=np.round(y0+fy+2.5*np.arange(h)+1.25-.5).astype(int)
            C=G[Y][:,X].astype(int);e=sum(np.abs(G[Y+a][:,X+b].astype(int)-C).mean() for a,b in((0,1),(1,0),(0,-1),(-1,0)))
            if best is None or e<best[0]:best=(e,fx,fy,C)
    return best
B={'dog':(1790,785,1905,905),'menu':(1790,200,1905,310),'robot':(1790,345,1905,465),'clean':(1790,650,1905,770),'rocket':(1790,935,1905,1045),'auto':(15,425,125,530),'time':(15,535,240,655),'check':(15,658,240,775),'sonido':(15,788,120,893),'trail':(140,788,240,893),'bloque':(15,10,145,140),'lupa':(1780,10,1910,140),'logo3':(15,195,240,310)}
if __name__=='__main__':
    T=[t for t in(453,478,533)];o=[]
    G=np.median(np.stack([F[t] for t in T]),0).astype(np.uint8)
    for n,b in B.items():
        x,y,w,h=caja(G,*b);cw,ch=round(w/2.5),round(h/2.5);e,fx,fy,C=fase(G,x,y,cw+2,ch+3);print(n,(x,y,w,h),cw,ch,round(e,1),fx,fy);o.append((n,C.astype(np.uint8)))
    im=Image.new('RGB',(1900,1300),(80,80,110));D=ImageDraw.Draw(im);x=y=hh=0
    for n,C in o:
        a=Image.fromarray(C).resize((C.shape[1]*8,C.shape[0]*8),0)
        if x+a.width>1900:x=0;y+=hh+3;hh=0
        D.text((x,y),n,fill=(255,255,0));im.paste(a,(x,y+11));x+=a.width+6;hh=max(hh,a.height+11)
    im.save('v7/ic.png')
