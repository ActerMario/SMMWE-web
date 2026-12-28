# Fondos de Newer sacados de sus modelos (bgA = delante, bgB = detrás), con las texturas del juego original donde el mod no
# trae el tema. Vista recta, 1 unidad = 1 píxel, 720 de ancho (se repiten solos). Uso (desde la raíz): fondos_mod.py <salida>
import sys,os,glob,zipfile
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from modelo import *
from PIL import Image,ImageDraw
from multiprocessing import Pool
z=zipfile.ZipFile('C:/Users/localuser/Downloads/Newer_W_1.30.zip');I={i.filename.split('/')[-1].split('.')[0]:i.filename for i in z.infolist()}
WII='D:/Temp/newer_mod/wii_bgs/Backgrounds_';H=432;W=720;SS=4   # (sale al doble: 1440x864)
def wii_(n):return np.asarray(Image.open(WII+n+'.png').convert('RGBA'))
def abrir(n):
    b=[v for k,v in wii.u8(wii.lz(z.read(I[n]))).items() if k.endswith('.brres')][0];b=wii.lz(b) if b[:4]!=b'bres' else b;g=grupos(b);t=wii.tex0(b)
    o=list(g['3DModels(NW4R)'].values())[0];m=Modelo(b,o);return m.malla(m.mundo()),{k:np.asarray(v) for k,v in dict(t).items()},regs(b[o:])
def regs(d):   # colores que el material mezcla con las texturas grises (registros TEV): nombre -> [c0,c1]
    R={};v=U(d,'I',8)[0]
    for nm,p in grupo(d,U(d,'14I',16)[8 if v>=10 else 6]):
        t=U(d,'I',p)[0];q=p+U(d,'I',p+(0x3c if v>=10 else 0x38))[0];r=[[0,0,0,0] for _ in range(4)];f=lambda n:n-2048 if n>1023 else n
        while q<p+t:
            c=d[q]
            if c==0x61:
                x=U(d,'I',q+1)[0];a=(x>>24)-0xe0
                if 0<=a<8 and not x>>23&1:
                    if a&1:r[a//2][2],r[a//2][1]=f(x&0x7ff),f(x>>12&0x7ff)
                    else:r[a//2][0],r[a//2][3]=f(x&0x7ff),f(x>>12&0x7ff)
                q+=5
            elif c==0x10:q+=5+4*(U(d,'H',q+1)[0]+1)
            elif c==8:q+=6
            else:q+=1
        R[nm]=(r[1],r[2])
    return R
def pintar(ms,T,R,y1,lado=None):
    """ms: mallas; y1: altura del mundo que cae en la fila 0. Lo que tapa por los lados se repite"""
    C=np.zeros((H*SS,W*SS,4));L=[]
    for mi,m in enumerate(ms):
        for i in range(len(m[1])):L.append((round(m[1][i,:,2].mean())+(8 if 'nuki' in m[0][0]+str(m[0][1]) else 0),mi,i))   # el borde de hierba, por delante de su roca
    L.sort()
    for _,mi,i in L:
        (nm,ly,cu),v,no,uv=ms[mi]
        if not ly or ly[0][0] not in T:continue
        t=T[ly[0][0]];wr=ly[0][1];Y=(y1-v[i,:,1])*SS;c0,c1=R.get(nm,([0]*4,[0]*4))
        if Y.max()<0 or Y.min()>H*SS:continue
        for des in(-W,0,W):
            X=(v[i,:,0]+W/2+des)*SS;A=(X[1]-X[0])*(Y[2]-Y[0])-(X[2]-X[0])*(Y[1]-Y[0])
            if abs(A)<1e-6 or (cu==2 and A<0) or (cu==1 and A>0):continue
            a0,a1=max(int(X.min()),0),min(int(X.max())+2,W*SS);b0,b1=max(int(Y.min()),0),min(int(Y.max())+2,H*SS)
            if a0>=a1 or b0>=b1:continue
            yy,xx=np.mgrid[b0:b1,a0:a1]+.5
            a=((X[1]-xx)*(Y[2]-yy)-(X[2]-xx)*(Y[1]-yy))/A;b=((X[2]-xx)*(Y[0]-yy)-(X[0]-xx)*(Y[2]-yy))/A;w=1-a-b;m=(a>=0)&(b>=0)&(w>=0)
            if not m.any():continue
            p=np.stack([a[m],b[m],w[m]],1)@uv[i];h,ww=t.shape[:2]
            def env(k,n,mo):
                k=np.floor(k*n).astype(int)
                if mo==0:return np.clip(k,0,n-1)
                if mo==1:return k%n
                k=k%(2*n);return np.where(k<n,k,2*n-1-k)
            c=t[env(p[:,1],h,wr[1]),env(p[:,0],ww,wr[0])].astype(float)
            if nm in COLOR or (GRIS(t) and (sum(c0[:3])+sum(c1[:3])>0 or 'sora' in nm)):
                k0,k1=COLOR.get(nm,(c0,c1));c0=k0 if len(k0)>3 else c0;k=c[:,:1]/255;q=np.clip(np.array(k1[:3])+(np.array(k0[:3])-np.array(k1[:3]))*k,0,255)
                al=np.full(len(c),255.) if 'sora' in nm else np.minimum(c[:,3],c[:,0]) if 'kumo' in nm or 'fog' in nm or 'inei' in nm or 'light' in nm else c[:,3]
                if 'sora' not in nm and 0<c0[3]<255:al=al*c0[3]/255
                c=np.concatenate([q,al[:,None]],1)
            s=C[b0:b1,a0:a1];o=s[m];al=c[:,3:]/255;oa=o[:,3:]/255;na=al+oa*(1-al)
            s[m]=np.concatenate([(c[:,:3]*al+o[:,:3]*oa*(1-al))/np.maximum(na,1e-6),na*255],1)
    al=C[...,3:]/255;C[...,:3]*=al;q=C.reshape(H*2,SS//2,W*2,SS//2,4).mean((1,3));al=q[...,3:]/255;q[...,:3]/=np.maximum(al,1e-6);return np.clip(q,0,255).astype(np.uint8)
def GRIS(t):return np.abs(t[...,0].astype(int)-t[...,2]).max()<4
COLOR={}
# tema: capas de lejos a cerca; cada una (modelo, altura de la fila 0, filtro por z (de,a) o nombres, texturas cambiadas, colores)
def tema(a):
    global COLOR
    n=a;capas=TEMAS[n];o=[]
    for mod,y1,filt,tex,col in capas:
        ms,T,R=abrir(mod);COLOR=col;T={**T,**({k:dame(tex['*']) for k in T} if '*' in tex else {k:dame(v) for k,v in tex.items()})}
        ms=[m for m in ms if filt(m)];o.append(Image.fromarray(pintar(ms,T,R,y1)))
    if n=='sky':   # el dibujo del cielo con setas se funde con el azul de arriba
        a=np.asarray(o[0]).astype(float);f=np.clip((np.arange(H*2)/2-(S-58))/40,0,1)[:,None,None];a=a*f+np.array([58,152,238,255])*(1-f);o[0]=Image.fromarray(a.astype(np.uint8))
    if n=='mountain':   # por debajo de la niebla, niebla
        a=np.asarray(o[1]).copy();a[736:]=(236,245,250,255);o[1]=Image.fromarray(a)
    return n,o
def zz(m):return m[1][...,2].mean()
def Z(a=-1e9,b=1e9):return lambda m:a<=zz(m)<b
def N(*p):return lambda m:any(q in m[0][0] for q in p)
def no(*p):return lambda m:not any(q in m[0][0] for q in p)
CIELO=lambda m:'sora' in m[0][0] or 'back' in m[0][0]
S=310
PRA={k:'bgB_ABCD:'+k for k in('B_nohara_heigen_128X64','B_nohara_heigen_nuki_128X64_comp','B_nohara_tuti')}
YAMA={'B_nohara_yama_'+k:'bgA_EFEF:B_nohara_yama_'+k.replace('blue2','blue').replace('blue','blue2') for k in('blue','blue2','green','pink','yellow')}
DIA={'mt_sora':((100,200,255),(238,248,255)),'mt_fog':((255,255,255),(255,255,255))}
NIEVE={'B_nohara_yama_G_boke':'B_yuki_yamacenter','B_nohara_yama_R_boke':'B_yuki_yamaleft','B_nohara_yama_Y_boke':'B_yuki_yamaright','B_nohara_kumo2':'B_yuki_kumo2','B_nohara_heigen_128X64':'nieve:B_nohara_heigen_128X64','B_nohara_heigen_nuki_128X64_comp':'nieve:B_nohara_heigen_nuki_128X64_comp','B_nohara_tuti':'nieve:B_nohara_tuti'}
CUEVA={'B_sabaku_chika_iwa2':'claro:B_chika_iwa2','B_sabaku_chika_iwa3':'B_chika_iwa2'}
CERCA=lambda m:not CIELO(m) and 'kumo' not in m[0][0]
TEMAS=dict(
 ground=[('bgB_ABCD',S,N('sora','mt_kumo'),{},DIA),('bgB_ABCD',S,N('kumo_oku','fog','yama','heigen','tuti'),{},DIA),('bgA_CCC1',S,lambda m:True,{**PRA,**YAMA},{})],
 underground=[('bgB_6000',216,lambda m:True,{'*':'oscuro:B_chika_iwa2'},{}),('bgA_9995',216,lambda m:True,CUEVA,{})],
 castle=[('bgB_9999',216,lambda m:True,{},{}),('bgA_9986',216,lambda m:True,{},{})],
 ghost=[('bgB_3FE2',S,lambda m:True,{},{}),('bgA_3FE2',S,lambda m:True,{},{})],
 airship=[('bgB_52AA',S,lambda m:True,{},{}),('bgA_0B02',216,lambda m:True,{},{})],
 forest=[('bgB_B6B2',S,N('sora','kumo','mt_back'),{},{'mt_sora':((255,255,255),(3,156,255))}),('bgB_B6B2',S+27,no('sora','kumo','mt_back'),{},{})],
 sky=[('bgB_9987',S,N('sora','yama'),{},{'mt_sora_gr':((58,152,238),(58,152,238))}),('bgB_9987',S,N('temae'),{},{})],
 desert=[('bgB_9991',S,lambda m:True,{},{}),('bgA_9990',S,lambda m:True,{},{})],
 snow=[('bgB_ABCD',S,N('sora','mt_kumo'),NIEVE,{**DIA,'mt_sora':((120,175,235),(225,238,252))}),('bgB_ABCD',S,N('kumo_oku','yama','heigen','tuti'),NIEVE,DIA)],
 fall=[('bgB_B602',S,lambda m:True,{},{'mt_sora':((255,255,255),(240,170,90))}),('bgA_B602',S,lambda m:True,{},{})],
 beach=[('bgB_9997',S,lambda m:True,{'B_kishi_cap':'B_kishi_cap'},{}),('bgA_1003',S,lambda m:True,{},{})],
 mountain=[('bgB_C02E',S,N('sora','kumo1','kumo2'),{},{'mt_sora':((215,236,246),(80,155,225))}),('bgB_C02E',S,no('sora','kumo1','kumo2'),{},{'mt_fog':((236,245,250),(236,245,250))})],
 volcano=[('bgB_AA02',S,lambda m:True,{},{}),('bgA_EFEF',S,lambda m:True,{},{})])
def dame(v):   # textura de otro sitio: "modelo:textura", o con un retoque ("nieve:", "oscuro:", "claro:") sobre las del juego
    if ':' not in v:return wii_(v)
    a,b=v.split(':')
    if a in I:return abrir(a)[1][b]
    if a=='nieve':
        q=abrir('bgB_ABCD')[1][b].astype(float);l=q[...,:3]@[.3,.59,.11];l=np.clip((l-l[q[...,3]>0].mean())/60,-1,1)[...,None]
        q[...,:3]=np.array([120,150,205])+l*30 if 'tuti' in b else np.array([226,238,252])+l*8
    else:
        q=wii_(b).astype(float);q[...,:3]*=.5 if a=='oscuro' else 1.35
    return np.clip(q,0,255).astype(np.uint8)
if __name__=='__main__':
    from comp import fr
    L=[t for t in TEMAS if t!='desert'];o=Image.new('RGB',(1900,1900),(255,0,255));n=0
    with Pool(8) as po:R=dict(po.map(tema,L,1))
    for t,F in R.items():
        for k,c in enumerate(F):
            s='bg_newer_%s_%d'%(t,k)
            if not os.path.isdir('sprites/'+s):continue
            b=fr(s)[0];c=c.convert('RGBA');q=c.resize((720,432),Image.BOX);A,B=np.asarray(q).astype(int),np.asarray(b).astype(int);w=b.width
            if w!=720:print('ancho',s,w);continue
            m=(A[...,3]>200)&(B[...,3]>200);e=np.abs(A-B)[m][:,:3].mean();al=((A[...,3]>127)!=(B[...,3]>127)).mean();print(s,round(e,2),round(al*100,2))
            if e<6 and al<.02:
                os.makedirs('D:/Temp/hd/nw/'+s,exist_ok=True);c.save('D:/Temp/hd/nw/'+s+'/0.png')
                if n<24:
                    x,y=n%4*474,n//4*300;o.paste(b.crop((300,250,417,398)).resize((234,296),0).convert('RGB'),(x,y));o.paste(c.crop((600,500,834,796)).convert('RGB'),(x+236,y));n+=1
    o.save('D:/Temp/hd/v7/fn.png')
