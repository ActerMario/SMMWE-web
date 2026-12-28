# Niveles Mundiales como la 5.0.0 (fotos del usuario) con el arte original de SMM2. Después de mundo.py
from PIL import Image,ImageDraw,ImageFont
import numpy as np,os,math,random,glob
N='D:/Temp/efx/lay/Nwk_Title_00/';SP='D:/Neizan/SMM_WE 3.5.1 Portable/SMM-WE-HD/sprites/'
def L(n):return Image.open(N+n+'.png').convert('RGBA')
def g(s,l):
    os.makedirs('ui/'+s,exist_ok=True)
    for i,a in enumerate(l):a.save(f'ui/{s}/{i}.png')
def fino(im,w,h,dens=2):   # w,h en px de juego -> x4 con el pixelado pequeño (medio píxel)
    a=im.convert('RGBa').resize((round(w*dens),round(h*dens)),Image.LANCZOS).convert('RGBA');A=np.asarray(a).copy();A[...,3]=np.where(A[...,3]>110,255,0) if dens==2 else A[...,3]
    return Image.fromarray(A).resize((round(w*dens)*(4//dens),round(h*dens)*(4//dens)),0)
def tinte(im,osc,cla):     # gris -> degradado de dos colores
    A=np.asarray(im.convert('RGBA')).astype(float);l=A[...,:3].mean(-1,keepdims=True)/255;o=A.copy();o[...,:3]=np.array(osc)*(1-l)+np.array(cla)*l;return Image.fromarray(o.astype('uint8'))
# título oficial por idioma (es, en, pt, it, zh, ru); el portugués no existe en SMM2: se queda el de antes
T=[]
for i,n in enumerate(('EU_EUes_Title~s','US_USen_Title~s',None,'EU_EUit_Title~s','CN_CNzh_Title~s','EU_EUru_Title~s')):
    if n is None:T.append(Image.open('ui/spr_nm_title/2.png').convert('RGBA'));continue
    a=L(n);a=a.crop(a.getchannel('A').getbbox());k=min(12/47,146/a.width);w,h=a.width*k,a.height*k;o=Image.new('RGBA',(588,48));z=a.resize((round(w*4),round(h*4)),Image.LANCZOS)
    A=np.asarray(z).copy();A[...,:3]=255;A[...,3]=np.where(A[...,3]>127,255,0);z=Image.fromarray(A);o.paste(z,((588-z.width)//2,(48-z.height)//2));T.append(o)
g('spr_nm_title',T)
# robot: cuerpo, brazos y piernas originales, azul como en la foto
R=Image.new('RGBA',(400,400));b=L('Robot_Body~u');ha=L('Robot_RHand~t');le=L('Robot_RLeg~t');cx,cy=200,185
def pega(im,x,y,r=0,esp=False,pv=(0,0)):
    if esp:im=im.transpose(0);pv=(im.width-pv[0],pv[1])
    q=Image.new('RGBA',(400,400));q.paste(im,(round(x-pv[0]),round(y-pv[1])));q=q.rotate(r,Image.BICUBIC,center=(x,y));R.alpha_composite(q)
def azul(im,k=1):
    A=np.asarray(im).astype(float).copy();A[...,:3]=A[...,:3]*np.array([.30,.52,.80])*k+np.array([6,16,34]);return Image.fromarray(np.clip(A,0,255).astype('uint8'))
pega(azul(ha),cx-17,cy+12,0,False,(47,62));pega(azul(ha),cx+17,cy+12,0,True,(47,62))
def pierna(im):
    A=np.asarray(im).copy();m=(A[...,:3].max(-1)>40)&(A[...,3]>100);A[m,:3]=(96,40,100);return Image.fromarray(A)
pega(pierna(le),cx-13,cy+46,-14,False,(14,5));pega(pierna(le),cx+13,cy+46,14,True,(14,5))
R.alpha_composite(azul(b),(cx-32,cy-55))
R=R.crop((cx-88,cy-88+20,cx+88,cy+88+20));g('spr_nm_robot',[fino(R,32,32)]);
# planetas
def esfera(d,tapa_im,c0,c1,rayas,al):
    n=d*8;y,x=np.mgrid[0:n,0:n];r=np.hypot(x-n/2+.5,y-n/2+.5)/(n/2);t=np.clip((x+y)/(2*n),0,1)[...,None];C=np.array(c0)*(1-t)+np.array(c1)*t
    m=np.asarray(tapa_im.resize((n,n),Image.LANCZOS)).astype(float);osc=(m[...,:3].mean(-1)<26)&(m[...,3]>128);C=np.where(osc[...,None],C*(1-al)+np.array(rayas)*al,C);A=np.dstack([C,np.where(r<=1,255,0)]).astype('uint8');return Image.fromarray(A)
p=Image.new('RGBA',(344,344));y,x=np.mgrid[0:344,0:344]
r=np.hypot(x-171.5,y-171.5)/4
H=np.zeros((344,344,4),'uint8');H[r<=42.8]=(60,120,170,34);p=Image.fromarray(H);e=fino(esfera(72,L('Planet_00~t'),(2,106,146),(0,92,130),(0,84,122),.8),72,72);p.alpha_composite(e,(28,28));g('spr_nm_planet_1',[p])
q=Image.new('RGBA',(308,168));an=L('Planet_01Ring_00~s');A=np.asarray(an).copy();A[...,:3]=(14,104,150);an=Image.fromarray(A);an=an.crop(an.getchannel('A').getbbox());an=an.resize((304,86),Image.LANCZOS)
e=fino(esfera(42,L('Planet_01~t'),(2,88,160),(0,70,138),(0,64,128),.8),42,42);q.alpha_composite(e,(70,0));Z=np.asarray(an).copy();Z[...,3]=np.where(Z[...,3]>100,230,0);q.alpha_composite(Image.fromarray(Z),(2,40));g('spr_nm_planet_2',[q])
q=Image.new('RGBA',(100,96));e=fino(esfera(24,L('Planet_02~t'),(62,66,190),(44,50,160),(40,46,150),.8),24,24);q.paste(e,(2,0));g('spr_nm_planet_3',[q])
# botones con los colores de la 5.0.0
CO=[(25,202,163),(142,63,252),(222,140,26),(230,35,115),(230,35,115)];B=[]
for i in range(5):
    a=Image.open(f'ui/spr_nm_buttons_big/{i}.png').convert('RGBA');A=np.asarray(a).astype(float).copy();h,w=A.shape[:2];ba=A[h//10,w//4,:3].copy();ba=np.array(ba);n=np.array(CO[i],float)
    V=A[...,:3];t=((V-ba)@(255-ba))/((255-ba)@(255-ba));ok=(np.abs(V-(ba+(255-ba)*t[...,None])).max(-1)<14)&(t>-.02);V[ok]=(n+(255-n)*np.clip(t,0,1)[...,None])[ok];A[...,:3]=V;B.append(Image.fromarray(A.astype('uint8')))
g('spr_nm_buttons_big',B)
# cabecera morada con estrellas
W,H=1536,192;v=np.linspace(0,1,H)[:,None];C=np.array([40,40,136])*(1-v)+np.array([24,36,104])*v;im=Image.fromarray(np.dstack([np.repeat(C[:,None],W,1),np.full((H,W),255)]).astype('uint8'));d=ImageDraw.Draw(im);random.seed(5)
d.ellipse([60,40,800,420],fill=(44,46,132))
def est(d,x,y,s,c):d.rectangle([x-s+2,y-s,x+s-3,y+s-1],fill=c);d.rectangle([x-s,y-s+2,x+s-1,y+s-3],fill=c)
for i in range(34):
    x,y=random.randrange(8,W-8),random.randrange(8,118);a=random.random();est(d,x,y,4 if a<.3 else 3,(250,242,170) if i%4==0 else (46,130,180))
e=Image.open('ui/spr_nm_planet_3/0.png');im.alpha_composite(e,(436,72));g('spr_nm_bg',[im])
# mosaico de ovnis: dos por baldosa de 50x40, sacados del ovni original en verde
u=L('TitleUFO_00~u');A=np.asarray(u).astype(float);l=A[...,:3].mean(-1);O=np.zeros(A.shape);G1,G2,G3=(84,196,174),(58,178,156),(30,158,136)
O[...,:3]=np.where((l>195)[...,None],G1,np.where((l>158)[...,None],G2,G2));O[...,3]=A[...,3];yy,xx=np.mgrid[0:110,0:146];rr=np.hypot(xx-73,yy-36);ven=rr<22;O[ven,:3]=G3;pu=ven&(((xx//5)+(yy//5))%2==0);O[pu,:3]=G1
u=Image.fromarray(O.astype('uint8'));u=u.crop((2,2,144,108));A=np.asarray(u.convert('RGBa').resize((72,56),Image.LANCZOS).convert('RGBA')).copy();A[...,3]=np.where(A[...,3]>127,255,0);u=Image.fromarray(A)
t=Image.new('RGBA',(200,160));bg=Image.open('ui/bg_nivelesmundiales/0.png').convert('RGBA');px=np.asarray(bg)[0:4,0:4].reshape(-1,4)[0];print('fondo mosaico',px,bg.size)
al=200
for x,y in((14,10),(114,90)):t.paste(u,(x,y),u)
A=np.asarray(t).copy();A[...,3]=np.where(A[...,3]>0,al,0);g('bg_nivelesmundiales',[Image.fromarray(A)])
if __name__=='__main__':
    # sprites nuevos a tamaño de juego (la versión normal) y su HD: ovni, estrellas y volver con planeta
    os.makedirs('v7/nat',exist_ok=True)
    U=[]
    for i in range(4):
        a=L(f'TitleUFO_0{i}~u').crop((2,2,144,108));A=np.asarray(a).astype(float).copy();A[...,:3]=A[...,:3]*np.array([.74,.66,.80])+np.array([0,8,18]);U.append(Image.fromarray(np.clip(A,0,255).astype('uint8')))
    g('spr_nm_ovni',[fino(a,18,14) for a in U]);[fino(a,18,14).resize((18,14),0).save(f'v7/nat/spr_nm_ovni_{i}.png') for i,a in enumerate(U)]
    E=[]
    for i,(s,c) in enumerate(((4,(28,128,168)),(2,(24,110,152)),(4,(250,244,168)),(3,(170,190,210)))):
        a=Image.new('RGBA',(12,12));d=ImageDraw.Draw(a)
        if s==2:d.rectangle([4,4,7,7],fill=c)
        else:est(d,6,6,s,c)
        E.append(a);a.resize((3,3),0).save(f'v7/nat/spr_nm_estrella_{i}.png')
    g('spr_nm_estrella',E)
    f=glob.glob(SP+'spr_back_button_white/*.png')[0];print(np.asarray(Image.open(f).convert('RGBA'))[3,11])
    im=Image.new('RGBA',(92*2,92*2));d=ImageDraw.Draw(im);k=2
    def rr_(x0,y0,x1,y1,r,c):d.rounded_rectangle([x0*k,y0*k,x1*k-1,y1*k-1],r*k,fill=c)
    rr_(0,0,92,92,12,(255,255,255,255));rr_(4,4,88,88,8,(88,16,22,255));w=(255,255,255,255)
    P=lambda pts,c=w:d.polygon([(x*k,y*k) for x,y in pts],fill=c)
    P([(42,30),(60,12),(60,48)]);d.arc([44*k,24*k,82*k,60*k],-90,92,fill=w,width=9*k);d.rectangle([58*k,24*k,64*k,33*k-1],fill=w);d.rectangle([54*k,51*k,64*k,60*k-1],fill=w)
    d.ellipse([20*k,48*k,48*k,76*k],fill=w);z=Image.new('RGBA',im.size);dz=ImageDraw.Draw(z);dz.ellipse([10*k,53*k,58*k,71*k],outline=(88,16,22,255),width=6*k);dz.ellipse([12*k,55*k,56*k,69*k],outline=w,width=3*k);z=z.rotate(18,center=(34*k,62*k));im.alpha_composite(z);dd=Image.new('L',im.size,0);ImageDraw.Draw(dd).pieslice([20*k,48*k,48*k,76*k],180,360,fill=255);im.paste(w,(0,0),dd)
    o=fino(im,23,23);g('spr_nm_volver',[o]);o.resize((23,23),0).save('v7/nat/spr_nm_volver_0.png')
    # hoja
    s=Image.new('RGBA',(1560,1120),(20,34,90,255));s.paste((0,152,130,255),(0,620,1560,1120))
    y=10;x=10
    for n in('spr_nm_title/0','spr_nm_title/1','spr_nm_title/3','spr_nm_title/4','spr_nm_title/5'):
        a=Image.open(f'ui/{n}.png');s.alpha_composite(a,(x,y));x+=600
        if x>1000:x=10;y+=60
    s.alpha_composite(Image.open('ui/spr_nm_bg/0.png'),(12,200));x=10
    for n in('spr_nm_robot/0','spr_nm_ovni/0','spr_nm_ovni/1','spr_nm_estrella/0','spr_nm_estrella/1','spr_nm_estrella/2','spr_nm_estrella/3','spr_nm_volver/0','spr_nm_planet_3/0','spr_nm_planet_2/0'):
        a=Image.open(f'ui/{n}.png').convert('RGBA');a=a.resize((a.width*2,a.height*2),0) if a.width<130 else a;s.alpha_composite(a,(x,390));x+=a.width+12
    s.alpha_composite(Image.open('ui/spr_nm_planet_1/0.png'),(1200,300));m=Image.open('ui/bg_nivelesmundiales/0.png')
    for i in range(4):
        for j in range(3):s.alpha_composite(m,(i*200,630+j*160))
    for i in range(4):
        a=Image.open(f'ui/spr_nm_buttons_big/{i}.png').convert('RGBA');a=a.resize((360,107));s.alpha_composite(a,(820,630+i*115))
    s.convert('RGB').save('v7/mundo2.png')
