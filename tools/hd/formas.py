# Formas lisas de los menús (como en el vídeo de la 5.0.0) a 4x, con los colores del juego: fo/<sprite>/<i>.png
import sys,os,re
A=sys.argv[1:];sys.argv=['x']
exec(open('falt.py',encoding='utf8').read().split("if __name__")[0])
import numpy as np,cv2
K,S=2,8;Q=K*S
def baja(C):   # C: H,W,4 en alta -> media con alfa premultiplicado
    C=C.astype(np.float32);al=C[...,3:]/255;P=np.concatenate([C[...,:3]*al,al],2)
    h,w=C.shape[0]//S,C.shape[1]//S;P=P.reshape(h,S,w,S,4).mean((1,3))
    o=np.zeros((h,w,4),np.float32);a=P[...,3:];o[...,:3]=np.where(a>0,P[...,:3]/np.maximum(a,1e-6),0);o[...,3]=P[...,3]*255
    # sin medias tintas: cada píxel fino coge el color que más hay debajo
    v=C.astype(np.uint32);v=v[...,0]<<24|v[...,1]<<16|v[...,2]<<8|v[...,3];h,w=v.shape[0]//S,v.shape[1]//S
    v=v[:h*S,:w*S].reshape(h,S,w,S).transpose(0,2,1,3).reshape(-1,S*S);r=v[:,0].copy();z=np.nonzero((v!=v[:,:1]).any(1))[0]
    if len(z):
        q=np.sort(v[z],1);b=np.zeros(len(z),int);c=np.ones(len(z),int);r2=q[:,0].copy()
        for k in range(1,S*S):
            c=np.where(q[:,k]==q[:,k-1],c+1,1);m=c>b;b=np.where(m,c,b);r2=np.where(m,q[:,k],r2)
        r[z]=r2
    r=r.reshape(h,w);return Image.fromarray(np.dstack([r>>24&255,r>>16&255,r>>8&255,r&255]).astype(np.uint8))
def malla(w,h): return np.meshgrid((np.arange(w*Q)+.5)/Q,(np.arange(h*Q)+.5)/Q)
def rr(X,Y,x0,y0,x1,y1,r):
    dx=np.abs(X-(x0+x1)/2)-((x1-x0)/2-r);dy=np.abs(Y-(y0+y1)/2)-((y1-y0)/2-r)
    return np.hypot(np.maximum(dx,0),np.maximum(dy,0))+np.minimum(np.maximum(dx,dy),0)<=r
def cuadros(m):
    n,l,st,c=cv2.connectedComponentsWithStats(m.astype(np.uint8),connectivity=4)
    return [(x,y,x+w,y+h) for x,y,w,h,a in st[1:] if a>300]
VI='D:/Neizan/SMMWE2/recursos_vene/sprites/spr_SR_icons/'
def cabeza(a,i):
    A=np.array(a);h,w=A.shape[:2];X,Y=malla(w,h);O=np.zeros((h*Q,w*Q,4),np.uint8);O[rr(X,Y,0,0,w,h,11)]=A[2,w//2]
    b=baja(O);c=Image.open(VI+'%d.png'%i).convert('RGBA');bb=c.getbbox();c=c.crop(bb);k=10.5*K/max(c.size);c=c.resize((round(c.width*k),round(c.height*k)),1)
    m=np.array(c);m[...,:3]=(89,15,16);c=Image.fromarray(m);x=11 if w<30 else 17
    b.alpha_composite(c,(int(x*K-c.width/2),int(11*K-c.height/2)));return b
def rueda(a,mini):
    A=np.array(a);h,w=A.shape[:2];X,Y=malla(w,h);O=np.zeros((h*Q,w*Q,4),np.uint8)
    U,N=np.unique(A.reshape(-1,4),axis=0,return_counts=True);col=[tuple(int(v) for v in U[i]) for i in np.argsort(-N)]
    if mini: c=w/2;cy=c;base,sq,bor=[k for k in col if k[3]>0][:3]
    else: c=cy=68;sq=(255,255,255,255);base=[k for k in col if k[3]==255 and k!=sq][0]
    if not mini and tuple(int(v) for v in A[20,68])not in(base,sq) and False: pass
    qs=cuadros((A==np.array(sq)).all(2));d=np.hypot(X-c,Y-cy)
    if mini:
        if bor[3]<=base[3] and N.max(): pass
        O[d<=c]=bor;O[d<=c-1.3]=base
    else:
        O[np.hypot(X-c,Y-cy-1.6)<=68]=(0,0,0,55);O[d<=68]=base
    fu=[q for q in qs if abs((q[0]+q[2])/2-c)+abs((q[1]+q[3])/2-cy)>10]
    if not mini:
        an=sorted(np.arctan2((q[1]+q[3])/2-cy,(q[0]+q[2])/2-c) for q in fu);n=len(an)
        ray=[k for k in col if k[3]==255 and k not in(sq,base) and np.abs(np.array(k[:3],int)-np.array(base[:3])).sum()<330 and np.abs(np.array(k[:3],int)-np.array(base[:3])).sum()>30]
        cen=tuple(int(v) for v in A[44,68]);ray=[k for k in ray if k!=cen][:1]
        for i in range(n):
            t=an[i]+((an[(i+1)%n]-an[i])%(2*np.pi))/2 if n>1 else 0;u=(X-c)*np.cos(t)+(Y-cy)*np.sin(t);v=-(X-c)*np.sin(t)+(Y-cy)*np.cos(t)
            if ray:O[(u>28)&(u<67.4)&(np.abs(v)<.38)&(((u-28)%3.2)<2)]=ray[0]
        if cen!=base:O[d<=27.2]=cen
    for q in qs:O[rr(X,Y,*q,2.6)]=sq
    return baja(O)
def centro(a):
    A=np.array(a);h,w=A.shape[:2];X,Y=malla(w,h);O=np.zeros((h*Q,w*Q,4),np.uint8)
    O[np.hypot(X-68,Y-68)<=27.2]=A[44,68]
    for q in cuadros((A==255).all(2)):O[rr(X,Y,*q,2.6)]=255
    return baja(O)
def porcion(a):
    A=np.array(a);h,w=A.shape[:2]
    if not A[...,3].any(): return None
    X,Y=malla(w,h);O=np.zeros((h*Q,w*Q,4),np.uint8);m=A[...,3]>0
    q=cuadros((A==255).all(2))[0];col=A[m&~(A==255).all(2)][0];t=np.arctan2((q[1]+q[3])/2-68,(q[0]+q[2])/2-68)
    y,x=np.nonzero(m);r=np.hypot(x+.5-68,y+.5-68);g=(np.arctan2(y+.5-68,x+.5-68)-t+np.pi)%(2*np.pi)-np.pi;k=(r>30)&(r<64)
    D=np.hypot(X-68,Y-68);G=(np.arctan2(Y-68,X-68)-t+np.pi)%(2*np.pi)-np.pi
    O[(D>=27.2)&(D<=68)&(G>=np.percentile(g[k],.4)-.005)&(G<=np.percentile(g[k],99.6)+.005)]=col;O[rr(X,Y,*q,2.6)]=255
    return baja(O)
FZ={'spr_st_btn_controls','spr_btn_invite','spr_button_multiplayer_guardabot','spr_nm_button_report2','spr_card_circle_disabled'}
def plano(a,s='',crudo=0):
    A=np.array(a);h,w=A.shape[:2]
    if w*h>420*420: return None
    A[A[...,3]==0]=0;U,L=np.unique(A.reshape(-1,4),axis=0,return_inverse=True);L=L.reshape(h,w)
    if len(U)>40: return None
    am=int(A[...,3].max());op=A[...,3]>am*.5;caja=None
    if op.any():
        if s=='spr_profile':   # el hueco redondo del jugador
            hu=~op;hu[:3]=hu[-5:]=0;hu[:,:3]=hu[:,-3:]=0;yy,xx=np.nonzero(hu);hue=((xx.min()+xx.max()+1)/2,(yy.min()+yy.max()+1)/2,(xx.max()+1-xx.min())/2) if len(xx)>50 else None;op=op|hu;L[hu]=L[h//2,w-10]
        else: hue=None
        ys,xs=np.nonzero(op);x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1;W,H=x1-x0,y1-y0;fa=~op[y0:y1,x0:x1];nf=int(fa.sum())
        r=np.sqrt(nf/4/.2146);rm=min(W,H)/2
        if s in FZ: r=0;caja=(x0,y0,x1,y1,2.4)
        elif min(W,H)>=7 and nf>=4 and ((r<=6 and min(W,H)>=12) or rm*.8<r<=rm*1.08) and 'import' not in s:
            yy,xx=np.nonzero(fa);lim=max(3,r*1.05+1)
            if (np.minimum(xx,W-1-xx)<lim).all() and (np.minimum(yy,H-1-yy)<lim).all():
                r=rm if r>rm*.8 else max(r,min(2.4,rm*.35));caja=(x0,y0,x1,y1,r)
    if caja:
        x0,y0,x1,y1,r=caja;B=L[y0:y1,x0:x1].copy();fa=~op[y0:y1,x0:x1]
        d,lb=cv2.distanceTransformWithLabels(fa.astype(np.uint8),cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL);tb=np.zeros(lb.max()+1,int);tb[lb[~fa]]=B[~fa];B=tb[lb]
        so=0;xm=(x0+x1)//2;cs=None
        while y1+so<h and 0<A[y1+so,xm,3]<=am*.5: cs=A[y1+so,xm].copy();so+=1
    elif crudo: return np.repeat(np.repeat(A,Q,0),Q,1)
    else: return None   # lo que no es una forma lisa se queda con su dibujo
    X,Y=malla(w,h);O=np.zeros((h*Q,w*Q,4),np.uint8)
    if so:O[rr(X,Y,x0,y0+so,x1,y1+so,r)]=cs
    T=np.zeros_like(O);T[y0*Q:y1*Q,x0*Q:x1*Q]=np.repeat(np.repeat(U[B],Q,0),Q,1);m=rr(X,Y,x0,y0,x1,y1,r);O[m]=T[m]
    if hue:O[np.hypot(X-hue[0],Y-hue[1])<=hue[2]]=0
    return O if crudo else baja(O)

from PIL import ImageFont
FT='C:/Program Files/Android/Android Studio/plugins/design-tools/resources/layoutlib/data/fonts/NotoSansCJK-Regular.ttc'
VE='D:/Neizan/SMMWE2/recursos_vene/sprites/'
class Dib:   # dibuja en píxeles del juego sobre la imagen grande
    def __init__(o,O): o.im=Image.fromarray(O);o.d=ImageDraw.Draw(o.im);o.tx=[];o.pg=[]
    def q(o,p): return [(x*Q,y*Q) for x,y in p]
    def c(o,x,y,r,k,ry=None): ry=ry or r;o.d.ellipse([(x-r)*Q,(y-ry)*Q,(x+r)*Q,(y+ry)*Q],fill=k)
    def ar(o,x,y,r,w,k,rin=None,a=0,b=360):
        n=max(8,int(abs(b-a)/3));o.li([(x+(r-w/2)*np.cos(np.radians(a+(b-a)*i/n)),y+((rin or r)-w/2)*np.sin(np.radians(a+(b-a)*i/n))) for i in range(n+1)],w,k)
    def li(o,p,w,k):
        p=o.q(p);o.d.line(p,fill=k,width=int(w*Q),joint='curve')
        for x,y in p:o.d.ellipse([x-w*Q/2,y-w*Q/2,x+w*Q/2,y+w*Q/2],fill=k)
    def lr(o,p,w,k): o.d.line(o.q(p),fill=k,width=int(w*Q))
    def po(o,p,k): o.d.polygon(o.q(p),fill=k)
    def re(o,a,b,c,d,k,r=0): o.d.rounded_rectangle([a*Q,b*Q,c*Q-1,d*Q-1],r*Q,fill=k)
    def t(o,s,x,y,k,e=9): o.tx.append((s,x,y,k,e))
    def p(o,im,x,y): o.pg.append((im,x,y))
    def fin(o):
        f=baja(np.array(o.im))
        for im,x,y in o.pg:f.alpha_composite(im,(max(0,round(x*2-im.width/2)),max(0,round(y*2-im.height/2))))
        if o.tx:
            f=f.resize((f.width*2,f.height*2),0)
            for s,x,y,k,e in o.tx:
                F=ImageFont.truetype(FT,round(e*4),index=2);F.set_variation_by_axes([500]);L=Image.new('RGBA',f.size,tuple(k[:3])+(0,));M=Image.new('L',f.size);ImageDraw.Draw(M).text((x*4,y*4),s,font=F,fill=255,anchor='mm');L.putalpha(M);f.alpha_composite(L)
        return f
def gris(k,f): return tuple(int(v*f) for v in k[:3])+(255,)
def lupa(D,x,y,r,w,hx,hy,hw,k,k2=None):
    D.li([(x+(r-.3)*.72,y+(r-.3)*.72),(hx,hy)],hw,k2 or k);D.ar(x,y,r,w,k)
def estrella(D,x,y,r,k,g=.55):
    D.po([(x+r*(1 if i%2==0 else g)*np.sin(np.pi*i/5),y-r*(1 if i%2==0 else g)*np.cos(np.pi*i/5)) for i in range(10)],k)
def corazon(D,w,h,k):
    c=w*.27;D.c(c,c,c,k);D.c(w-c,c,c,k)
    dx,dy=c-w/2,c-h;d=np.hypot(dx,dy);q=np.arctan2(dy,dx);g=np.arcsin(c/d);L=np.sqrt(d*d-c*c)   # tangentes desde la punta
    tx,ty=w/2+L*np.cos(q-g),h+L*np.sin(q-g);D.po([(tx,ty),(w/2,h),(w-tx,ty),(w-c,c*.9),(w/2,c*.75),(c,c*.9)],k)
def basura(D,x,y,k,b):
    D.re(x-1.6,y-5.4,x+1.6,y-3.6,k,.5);D.re(x-.7,y-4.6,x+.7,y-3.6,b);D.re(x-4.6,y-3.8,x+4.6,y-2.6,k,.4)
    D.po([(x-3.7,y-2),(x+3.7,y-2),(x+3.1,y+5.4),(x-3.1,y+5.4)],k)
    for d in(-1.9,0,1.9):D.re(x+d-.38,y-1.1,x+d+.38,y+4.2,b,.3)
def insignia(D,x,y,menos):
    n=(72,52,52,255);D.re(x-3.6,y-3.3,x+3.6,y+3.9,(72,52,52,255),2);D.re(x-2.5,y-2.4,x+2.5,y+2.6,(255,255,255,255),1.6)
    if menos:D.re(x-1.7,y-.4,x+1.7,y+.5,(240,20,10,255))
    else:D.re(x-1.6,y-.4,x+1.6,y+.5,n);D.re(x-.45,y-1.55,x+.45,y+1.65,n)
def oficial(f): return Image.open(f).convert('RGBA')
def centro_de(a): b=a.getchannel('A').point(lambda v:255*(v>100)).getbbox();return (b[0]+b[2])/2,(b[1]+b[3])/2
def icono(s,a,i):
    A=np.array(a);A[A[...,3]==0]=0;h,w=A.shape[:2];P=lambda x,y:tuple(int(v) for v in A[int(y),int(x)])
    def base(): return Dib(plano(a,s,1))
    def limpia(D,x0,y0,x1,y1,k=None): D.re(x0,y0,x1,y1,k or P(x0,y0))
    B=(255,255,255,255);W=lambda:[tuple(int(v) for v in u) for u in np.unique(A.reshape(-1,4),axis=0)]
    def tinta(x0,y0,x1,y1,bg):   # color que más sale en la zona, quitando el fondo
        Z=A[y0:y1,x0:x1].reshape(-1,4);Z=Z[(abs(Z.astype(int)-np.array(bg)).sum(1)>45)&(Z[:,3]>200)]
        if not len(Z):return None
        U,N=np.unique(Z,axis=0,return_counts=True);return tuple(int(v) for v in U[N.argmax()])
    if s=='spr_settings_button_language':
        D=base();g=P(2,3);limpia(D,3,3,17,15,g);D.c(10,8.8,5.2,B)
        D.ar(10,8.8,2.55,.55,g,5.2);D.re(9.72,3.6,10.28,14,g)
        for y in(6.3,8.8,11.3):D.re(4.4,y-.28,15.6,y+.28,g)
        D.ar(10,8.8,5.5,.8,B);return D.fin()
    if s=='spr_st_btn_controls':
        D=base();g=P(3,2);k=(254,226,140,255);limpia(D,3,2,25,25,g)
        for q,p in(((8,13),(13,8)),((14,19),(19,14))):
            D.li([q,p],8.4,k);D.li([q,p],6.9,g)
        D.re(16.3,6.9,25,7.7,k);D.re(20,19,25,19.8,k)
        for x,y in((13,8),(8,13),(19,14),(14,19)):D.c(x,y,2.35,B)
        return D.fin()
    if s=='spr_st_btn_controls2':
        g=P(3,3);k=tinta(4,8,22,20,g)
        if k is None or h!=26 or i>1 :return None
        D=base();limpia(D,3,5,23,22,g);D.re(6.6,8.4,11,12,k,1);D.re(15,8.4,19.4,12,k,1);D.re(5.6,9.6,20.4,16.4,k,2.6)
        D.li([(6.8,12.5),(5.9,17)],3.4,k);D.li([(19.2,12.5),(20.1,17)],3.4,k);D.re(8.2,12.1,11.4,13.1,g);D.re(9.3,11,10.3,14.2,g)
        for x,y in((16.4,11.1),(16.4,14.1),(14.9,12.6),(17.9,12.6)):D.c(x,y,.55,g)
        return D.fin()
    if s in('spr_settings_button_activate','spr_settings_button_disabled'):
        g=P(2,3);k=tinta(4,4,16,14,g);D=base();limpia(D,3,3,17,15,g)
        if i==0:D.lr([(4.3,7.9),(8,11.6),(15,4.6)],1.9,k);D.po([(7,11.2),(8,12.6),(9.4,11.4),(8,10)],k)
        else:D.ar(10,7.4,3.1,1.1,k);D.re(6,7.6,14,13.4,k,.8);D.re(9.2,9.4,10.8,11.4,g,.4)
        return D.fin()
    if s=='spr_settings_button_api_ip':
        g=P(2,3);D=base();limpia(D,3,2,17,15,g)
        for q in range(8):
            c,z=np.cos(q*np.pi/4),np.sin(q*np.pi/4);D.lr([(10+c*2,8+z*2),(10+c*5,8+z*5)],1.9,B)
        D.c(10,8,3.7,B);D.c(10,8,1.3,g);return D.fin()
    if s in('spr_nm_button_report',):
        g=P(4,2);k=tinta(5,5,16,16,g)
        if k is None:return None
        k=P(3,9);b=P(10,6)
        D=base();limpia(D,2,2,19,18,g);D.c(10.5,10,7.6,k);D.po([(8.6,5.2),(12.4,5.2),(11.7,11.6),(9.3,11.6)],b);D.c(10.5,5.4,1.9,b);D.c(10.5,14.3,1.5,b);return D.fin()
    if s=='spr_nm_button_report2':
        g=P(6,5);D=base();limpia(D,38,1,49,10,g);b=(255,243,200,255);D.c(44.4,5.5,4.6,(8,6,6,255));D.po([(43.2,2.4),(45.6,2.4),(45.1,6.2),(43.7,6.2)],b);D.c(44.4,2.7,1.2,b);D.c(44.4,8,.85,b);return D.fin()
    if s in('spr_nm_btn_kaizo','spr_nm_btn_star'):
        g=P(4,2);D=base()
        if g[3]<255 or i>1:return None
        limpia(D,2,2,19,18,g)
        if 'star' in s:estrella(D,9.4,9.6,6.4,(246,150,50,255))
        else:
            k=(238,96,250,255);n=(120,20,120,255);D.c(9.4,8.2,5.6,k,5);D.re(6.6,11,12.2,15.6,k,.8);D.re(8.1,13.4,8.7,15.8,g);D.re(10.1,13.4,10.7,15.8,g)
            D.po([(5.2,7.4),(8.6,9),(8.2,11),(5.6,10.6)],n);D.po([(13.6,7.4),(10.2,9),(10.6,11),(13.2,10.6)],n)
        insignia(D,14.8,14.2,i==1);return D.fin()
    if s=='spr_nm_btn_delete':
        g=P(10,2) if i!=1 else B;k=tinta(5,5,15,15,g);D=base()
        if k is None:return None
        if i==1:D.re(2.1,2.1,18.9,18.9,B,1.6)
        else:limpia(D,2,2,19,18,g)
        basura(D,10.4,9.7,k,g);return D.fin()
    if s=='spr_nm_btn_download':
        g=P(4,2);D=base();k=P(10,6);b=P(10,14);limpia(D,2,2,19,18,g);D.re(9,4.2,12,8.8,k,.3);D.po([(6.7,8),(14.3,8),(10.5,12.2)],k);D.re(5,13.4,16,15.2,b,.7);return D.fin()
    if s=='spr_lb_difficulty':
        g=P(28,3);k=tinta(4,8,50,62,g);D=base();limpia(D,2,4,54,64,g)
        for x in((27,),(19.7,35.7),(13.7,27.7,41.7),(8.7,21.8,34.8,47.8))[i]:
            estrella(D,x,14.8,6.6,k,.62)
        c=[(41,28)]+[(21-5.9*np.sin(q),33.9-5.9*np.cos(q)) for q in np.linspace(0,np.pi,24)]+[(40+9.2*np.sin(q),49-9.2*np.cos(q)) for q in np.linspace(0,np.pi,30)]+[(9,58.2)]
        D.li(c,1.9,k);D.c(41,28,2.9,k);D.c(9,58.2,3,k);D.re(8.1,41,9.9,58,k);D.c(9,41.2,1.9,k);D.po([(9.5,43),(18.4,47.2),(9.5,51.4)],k);return D.fin()
    if s=='spr_nm_refresh':
        g=P(14,4);k=tinta(6,10,24,24,g);D=base();limpia(D,4,8,26,26,g);x,y=14.5,17.2
        for q in(0,180):
            D.ar(x,y,6.6,2,k,None,q+190,q+318);t=np.radians(q+330);u=lambda r,f:(x+r*np.cos(t+f),y+r*np.sin(t+f))
            D.po([u(2.6,-.05),u(8.9,-.05),u(6.2,.62)],k)
        return D.fin()
    if s=='spr_nm_search_etiq_btn':
        g=P(14,4);k=P(16,16);D=base();limpia(D,4,8,25,24,g);D.po([(6.6,16),(10.4,11.8),(21,11.8),(21,20.2),(10.4,20.2)],k);D.c(10.6,16,1.3,g);return D.fin()
    if s=='spr_nm_search_id_bn':
        g=P(3,16);k=tinta(5,3,24,20,g);D=base();limpia(D,3,3,26,31,g);lupa(D,13.4,11.2,6.4,1.5,21,18.8,1.9,k);D.t('ID',14.5,26,k,9);return D.fin()
    if s=='spr_nm_lupa_id':
        k=W()[-1];D=Dib(np.zeros((h*Q,w*Q,4),np.uint8));lupa(D,6.6,6.6,6.4,1.4,13.6,13.6,1.8,k);D.t('ID',21.5,8,k,9);return D.fin()
    if s=='spr_nm_search_icon':
        k=[u for u in W() if u[3]][-1];D=Dib(np.zeros((h*Q,w*Q,4),np.uint8));lupa(D,6,6,4.4,1.6,12,12,2.1,k);return D.fin()
    if s=='spr_nm_search_button':
        g=P(3,3);k=tinta(5,3,24,20,g);D=base();limpia(D,1.5,3,27.5,18,g);limpia(D,1,18,28,25.5,g);lupa(D,13.6,9,6,1.5,20.8,16.2,1.9,k);D.t('Buscar',14.5,21,k,7.6);return D.fin()
    if s=='spr_card_expand':
        D=base();limpia(D,3,8,20,26,B);lupa(D,10.4,15.6,6.1,2.1,17.4,22.6,2.9,(158,158,158,255),(245,184,24,255));return D.fin()
    if s=='spr_sett_icon':
        D=Dib(np.zeros((h*Q,w*Q,4),np.uint8));D.c(7,7,7,B);m=np.array(oficial('spr/spr_settings_button_about/2.png'));m=m[4:32,4:34];f=(m[...,:3].min(2)>225)|(m[...,3]<255);m[f]=0;im=Image.fromarray(m);im=im.crop(im.getbbox())
        if max(im.size)>21:im=im.resize((round(im.width*21/max(im.size)),round(im.height*21/max(im.size))),0)
        D.p(im,7,7);return D.fin()
    if s.startswith('spr_aj_flecha'):
        g=P(3,6);D=base();limpia(D,5,1.5,16,10.5,g);e=1 if s.endswith('der') else -1;D.po([(10.5-2.3*e,2),(10.5-2.3*e,10),(10.5+2.7*e,6)],B);return D.fin()
    if s=='spr_bt_aceptar_autoscroll':
        D=base();n=P(4,7);limpia(D,3,1.5,15,15,B);D.c(8.4,7.9,5.7,n);D.re(6.6,5,7.8,10.8,B);[D.re(6.6,y,10.3,y+1.1,B) for y in(5,7.35,9.7)];return D.fin()
    if s=='spr_DSM_level_icon':
        D=Dib(np.zeros((h*Q,w*Q,4),np.uint8));D.c(14,14,14,B);D.c(14,14,11.2,P(14,14));return D.fin()
    if s=='spr_nm_profile':
        D=base();D.re(1.1,1.1,w-1.1,h-1.1,P(w//2,h//2),1.8);return D.fin()
    if s.startswith('spr_button_change'):
        cx,cy=centro_de(a);f={'spr_button_change':('circle/0',2),'spr_button_change_skewer':('circle/1',0),'spr_button_change_32x32':('circle_2/0',0),'spr_button_change_firebar':('round/%d'%i,0),'spr_button_change_thwomp':('square/0',3),'spr_button_change_thwomp_todas':('square/0',0),'spr_button_change_torpedo':('square/0',2 if i==0 else 0)}[s]
        im=oficial(VE+'spr_indicator_'+f[0]+'.png').rotate(90*f[1])
        if s.endswith('todas') or (s.endswith('torpedo') and i==2):
            m=np.array(im);H,V=m.shape[:2];am=tuple(int(v) for v in m[H//2-9,V//2]);yy,xx=np.mgrid[:H,:V];z=(abs(xx-V/2+.5)<=10)&(abs(yy-H/2+.5)<=9);m[z]=am;m[abs(xx-V/2+.5)+abs(yy-H/2+.5)<=9]=(89,15,16,255);im=Image.fromarray(m)
        f=Image.new('RGBA',(w*2,h*2));f.alpha_composite(im,(max(0,round(cx*2-im.width/2)),max(0,round(cy*2-im.height/2))));return f
    if s=='spr_nm_button_download':
        g=P(3,10);D=base();limpia(D,3,2,20,18,g);m=np.array(oficial('spr/spr_buttons_plays/3.png'));m=m[4:54,4:58];yy,xx=np.mgrid[:m.shape[0],:m.shape[1]]
        am=(abs(m[...,:3].astype(int)-np.array([254,203,0])).sum(2)<40);n,l,st,c=cv2.connectedComponentsWithStats((~am).astype(np.uint8),connectivity=8);j=[q for q in range(1,n) if 60<st[q][4]<900 and 10<st[q][0]];
        z=np.isin(l,j);m[~z]=0;im=Image.fromarray(m);im=im.crop(im.getbbox());D.p(im,11.6,9.6);return D.fin()
    if s=='spr_nm_button_play':
        g=P(2,3);D=base();limpia(D,2,2.4,23,19,g);n=(46,46,72,255);D.re(4,6,20,18.2,n,1.4);D.re(5,8,19,17.2,(92,92,118,255),1);D.re(6,9,18,16.2,n,.7);D.po([(10.8,10),(10.8,15.2),(14.4,12.6)],B);D.re(3,4,21,7,n,.4)
        for x in(4.4,9.4,14.4):D.po([(x,4),(x+2.8,4),(x+4.2,7),(x+1.4,7)],B)
        return D.fin()
    if s=='spr_nm_pages':
        D=Dib(np.repeat(np.repeat(A,Q,0),Q,1));g=P(3,3)
        for x in(3,24.5,67):limpia(D,x,1.5,x+15,10.5,g)
        D.re(6.8,2,8.6,10,B,.4)
        for x,e in((14.6,-1),(34.8,-1),(73,1)):D.po([(x,1.9),(x,10.1),(x+5.2*e,6)],B)
        return D.fin()
    if s in('spr_nm_likes_heart','spr_nm_likes_brokenheart'):
        k=max(((A==np.array(u)).all(2).sum(),u) for u in W() if u[3])[1];D=Dib(np.zeros((h*Q,w*Q,4),np.uint8));corazon(D,20,14,k)
        if 'broken' in s:D.lr([(10,1.5),(8.7,4.6),(11,6.8),(8.9,9.4),(10.4,11.6),(10,14)],1.1,(0,0,0,0))
        return D.fin()
    if s=='spr_nm_icon_dead':
        ys=np.nonzero(A[...,3])[0]
        if not len(ys):return None
        y0,y1=ys.min(),ys.max()+1;k=max(((A==np.array(u)).all(2).sum(),u) for u in W() if u[3])[1];D=Dib(np.zeros((h*Q,w*Q,4),np.uint8));D.po([(3.6,y0+13),(11.4,y0+13),(7.5,y1)],k);D.c(7.5,y0+7.5,7.5,k)
        x=[u for u in W() if u[3] and u[0]>u[1]+40]
        if x:x=max(x,key=lambda u:u[0]-u[1]);D.li([(4.9,y0+4.4),(10.1,y0+9.6)],1.3,x);D.li([(10.1,y0+4.4),(4.9,y0+9.6)],1.3,x)
        return D.fin()
    if s=='spr_button_scroll' and w==64:
        g=P(8,30);k=(89,15,16,255);D=base();e=P(0,20);D=Dib(np.zeros((h*Q,w*Q,4),np.uint8));D.re(0,0,64,40,e,3);D.re(2,2,62,38,g,2);D.li([(16.3,10.8),(17.2,9.2),(20,8.8),(22,9.6),(23.2,12),(23.4,29)],1.9,k);D.re(24,28.6,46,30.6,k)
        for x in(24,46):D.c(x,30,4,k);D.c(x,30,2,g)
        D.re(28,10,42,26,k,1);D.po([(32.6,14.4),(35,12.4),(36.4,12.4),(36.4,23.6),(34.2,23.6),(34.2,15.6),(32.6,16)],g);return D.fin()
    if s=='spr_gb_button_import':
        D=Dib(np.repeat(np.repeat(A,Q,0),Q,1))
        for y in range(3,18):D.re(2,y,18,y+1,P(2,y))
        D.re(8.2,3.8,11.8,9,B,.3);D.po([(5.8,8.4),(14.2,8.4),(10,13)],B);D.re(4,14.6,16,16.6,B,.6);D.re(4,12,6,16,B,.4);D.re(14,12,16,16,B,.4);return D.fin()
    if s=='spr_window_button_add':
        k=[u for u in W() if u[3]==255][0];D=Dib(np.zeros((h*Q,w*Q,4),np.uint8));D.re(1,1,23,23,k,2.6);D.re(2,2,22,22,(0,0,0,0),1.7)
        if i==0:D.re(4.7,13.8,6.3,17.2,k,.3);D.po([(3,16.4),(8,16.4),(5.5,20)],k)
        else:D.li([(3.8,15.4),(7.4,19)],1.3,k);D.li([(7.4,15.4),(3.8,19)],1.3,k)
        return D.fin()
    if s=='spr_button_ok':
        g=P(5,5);D=base();limpia(D,30,3,100,18,g);D.t('Aceptar',w/2,9,(89,15,16),9);return D.fin()
    if s=='spr_nm_report_options':
        D=base();limpia(D,4,2,w-4,h-4,B);D.t('Insultos, discriminación y/o contenido sexual',w/2,h/2-1,(89,15,16),8);return D.fin()
    if s in EP or 'title' in s and 'nm_' in s:
        b=plano(a,s,1);U,L=np.unique(A.reshape(-1,4),axis=0,return_inverse=True);L=L.reshape(h,w);P1=np.pad(L,1,mode='edge');a1,b1,c1,d1=P1[:-2,1:-1],P1[1:-1,2:],P1[1:-1,:-2],P1[2:,1:-1];o=np.repeat(np.repeat(L,2,0),2,1)
        o[::2,::2]=np.where((c1==a1)&(c1!=d1)&(a1!=b1),a1,L);o[::2,1::2]=np.where((a1==b1)&(a1!=c1)&(b1!=d1),b1,L);o[1::2,::2]=np.where((d1==c1)&(d1!=b1)&(c1!=a1),c1,L);o[1::2,1::2]=np.where((b1==d1)&(b1!=a1)&(d1!=c1),d1,L)
        e=np.array(U[o],np.uint8);z=np.array(baja(b));m=3 if s=='spr_settings_button_credito' else 0
        if m:z[8:-10,10:-10]=e[8:-10,10:-10];e=z
        return Image.fromarray(e)
    return None
EP={'spr_settings_display','spr_settings_fps','spr_settings_vsync','spr_settings_button_credito','spr_menu_editor','spr_btn_online','spr_nm_icons','spr_nm_ministar','spr_nm_minikaizo','spr_etiquetas_guardabot','spr_etiquetas_pausa','spr_social','spr_social_hover','spr_settings_players'}
NO=re.compile(r'guardabot_ext|cloud_icon|autoscroll_(dis|fast|med|slow)|meteoritos|paloma|_cards_|block_sounds|card_bout|cond_icon|cursor|dashpanel|door_|gb_anniv|gb_cover|guardabot_head|carita|card_image|fantasma|mauricio|noentiendo|planet|nm_player|ropa|piel|recorte|nm_robot|nm_pest|nswitch|pswitch|_robot|sfx_icon|social|timeup|torpedoglove|timehud|checkpoint_res|save_changes|nm_bg|btn_star|tema_cuadrado|trail|speed_water|window_water|settings_players|numbers|nm_mode|header_icons$x|bg_condi$x|guardabot_level|icono_infinito|icon_hidden|pausa_icons|pausaicons|_sombras_icono$x|rename$|users?_icon|minikaizo|ministar')
RU={'spr_panel_circle','spr_panel_circle_7','spr_panel_circle_sin','spr_panel_circle_7_sin','spr_rueda_sonidos','spr_rueda_sonidos_sin'}
if __name__=='__main__':
    import shutil
    T=[s for s in sorted(os.listdir(OU)) if s.startswith('spr_') and not no.search(s) and not os.path.isdir('spr/'+s) and (s.startswith('spr_rueda') or P.search(s)) and (s in EP or not NO.search(s) or 'btn_star' in s) and not s.endswith('masc')]
    if A[0]!='-':T=[s for s in T if hash_(s)==0] if False else [s for i,s in enumerate(T) if i%int(A[1])==int(A[0])]
    n=0
    for s in T:
        try:o=ours(s)
        except Exception:continue
        d='fo/'+s;os.makedirs(d,exist_ok=True)
        for i,a in enumerate(o):
            f=rueda(a,0) if s in RU else rueda(a,1) if s.endswith('_mini') else centro(a) if s.endswith('_centro') else porcion(a) if re.search('circle_(art|ene|obj|sup)|porcion',s) else cabeza(a,i) if s.startswith('spr_header_icons') else (icono(s,a,i) or plano(a,s))
            if f is None:break
            f.save('%s/%d.png'%(d,i));n+=1
        else: continue
        shutil.rmtree(d)
    print(len(T),n)
