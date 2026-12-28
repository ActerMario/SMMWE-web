import numpy as np
from PIL import Image,ImageDraw
from concurrent.futures import ThreadPoolExecutor
N=480   # 40x40 a 12x
X,Y=np.meshgrid((np.arange(N)+.5)/12-20,(np.arange(N)+.5)/12-20);X=X.ravel();Y=Y.ravel()
def smax(a,b,k):h=np.clip(.5+.5*(a-b)/k,0,1);return b+(a-b)*h+k*h*(1-h)
def cuerpo(p):
    x,y,z=np.abs(p[0]),np.abs(p[1]),p[2];d=np.maximum(x,y)-15.6
    d=smax(d,(x+y)*.7071-18.3,1.6)                       # esquinas cortadas
    d=smax(d,(np.maximum(x,y)+z)*.7071-17.6,1.8)          # biseles hacia delante (cara de 9.3)
    d=smax(d,z-15.6,1.6);return np.maximum(d,-z-15)
c=4.7;P=[]   # base, dirección
for a in(-c,c):
    for b in(-c,c):P.append(((a,b,15.6),(0,0,1)))
    s=.7071
    for t in(-1,1):
        P.append(((a,t*13,12),(0,t*.93,.37)));P.append(((t*13,a,12),(t*.93,0,.37)))
for a in(-1,1):
    for b in(-1,1):P.append(((a*12.4,b*12.4,5),(a*.69,b*.69,.2)))
P=[(np.array(b,float),np.array(d,float)/np.linalg.norm(d)) for b,d in P]
def cono(p,b,d,L,r):
    v=[p[i]-b[i] for i in range(3)];h=v[0]*d[0]+v[1]*d[1]+v[2]*d[2];q=np.sqrt(np.maximum((v[0]-h*d[0])**2+(v[1]-h*d[1])**2+(v[2]-h*d[2])**2,0))
    n=np.hypot(L,r);return np.maximum((q-r*(1-h/L))*L/n,-h-1.5)-.12
def esc(p,L):
    D=[cuerpo(p)]
    if L:D+=[cono(p,b,d,L if k<12 else L*.95,2.15) for k,(b,d) in enumerate(P)]
    D=np.array(D);return D.min(0),D.argmin(0)
def geo(L):
    z=np.full(N*N,24.);viva=np.ones(N*N,bool);hit=np.zeros(N*N,bool)
    for _ in range(70):
        i=np.nonzero(viva)[0]
        if not len(i):break
        d,_m=esc((X[i],Y[i],z[i]),L);z[i]-=d*.85;hit[i[d<.02]]=1;viva[i[(d<.02)|(z[i]<-4)]]=0
    i=np.nonzero(hit)[0];p=np.array([X[i],Y[i],z[i]]);e=.05;g=[]
    for k in range(3):
        o=np.zeros((3,1));o[k]=e;g.append(esc(p+o,L)[0]-esc(p-o,L)[0])
    n=np.array(g);n/=np.linalg.norm(n,axis=0);return i,p,n,esc(p,L)[1]
COL=[(226,30,34),(30,104,232),(34,176,44),(246,84,170),(250,186,8)]
def pinta(G,col,L):
    i,p,n,m=G;l=np.array([-.42,-.66,.62]);l/=np.linalg.norm(l);h=l+np.array([0,0,1]);h/=np.linalg.norm(h)
    df=np.clip((n*l[:,None]).sum(0),0,1);sp=np.clip((n*h[:,None]).sum(0),0,1);b=np.array(col)/255.
    luz=.42+.72*df;c=b[:,None]*luz+(.10*df)*(1-b[:,None])
    cu=m==0;c+=(.55*sp**38)*cu+(.10*np.clip(-n[1],0,1))*cu
    rim=1-n[2]*0;q=np.hypot(np.maximum(np.abs(p[0]),np.abs(p[1])),0);oct_=np.maximum(np.maximum(np.abs(p[0]),np.abs(p[1]))-15.6,(np.abs(p[0])+np.abs(p[1]))*.7071-18.3)
    k=np.clip((oct_+1.7)/1.5,0,1)*cu;c*=1-.55*k                         # filo oscuro
    bis=np.exp(-((np.maximum(np.abs(p[0]),np.abs(p[1]))-9.3)/.55)**2)*cu*(p[2]>13);c+=bis*.13*(p[1]<0)+bis*.05
    for(bb,d) in P[:12]:                                                    # aro metálico y agujero en cada pincho
        v=p-bb[:,None];hh=(v*d[:,None]).sum(0);r=np.sqrt(np.maximum((v*v).sum(0)-hh*hh,0));ce=cu&(np.abs(hh)<3)
        a=np.clip((3.25-r)/.35,0,1)*ce;gr=np.array([.34,.35,.40])[:,None]*(.6+.9*df);c=c*(1-a)+gr*a
        a=np.clip((2.35-r)/.35,0,1)*ce;c=c*(1-a)+np.array([.05,.05,.07])[:,None]*a
        if L==0:
            a=np.clip((1.05-r)/.4,0,1)*ce;c=c*(1-a)+np.array([.62,.64,.70])[:,None]*a
    me=~cu
    if me.any():
        t=np.clip(.30+.85*df,0,1)+.8*sp**22;M=np.array([.80,.82,.88])[:,None]*t;c[:,me]=M[:,me]
    o=np.zeros((N*N,4));o[i,:3]=np.clip(c.T,0,1);o[i,3]=1;return o.reshape(N,N,4)
def red(o,k):
    M=N//k;q=o.copy();q[...,:3]*=q[...,3:];f=N//M;q=q.reshape(M,f,M,f,4).mean((1,3));a=q[...,3:];q[...,:3]=np.where(a>0,q[...,:3]/np.maximum(a,1e-6),0);return Image.fromarray((np.clip(q,0,1)*255+.5).astype(np.uint8))
def uno(j):
    L=(5.6,3.0,0)[j]
    G=geo(L)
    for c in range(5):
        o=pinta(G,COL[c],L);red(o,12).save('D:/Temp/hd/pinw/%d.png'%(j*5+c));red(o,3).save('D:/Temp/hd/pinw/hd_%d.png'%(j*5+c))
with ThreadPoolExecutor(3) as T:list(T.map(uno,range(3)))
S=Image.new('RGB',(1640,820),(110,160,220))
for i in range(15):
    a=Image.open('D:/Temp/hd/pinw/%d.png'%i).resize((200,200),0);S.paste(a,(i%5*205,i//5*205),a)
for i in(0,5,10):
    a=Image.open('D:/Temp/hd/pinw/hd_%d.png'%i).resize((320,320),0).resize((270,270));S.paste(a,(1050+(i%10)*56,(i//10)*280),a)
S.save('D:/Temp/hd/v5/pinw.png')
