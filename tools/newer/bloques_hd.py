# Bloques, monedas y tuberías de Newer (Pa0_jyotyu y variantes) con el nombre y los fotogramas de los de NSMBU
# -> D:/Temp/newer_prep/extra/<sprite>_StripN.png (luego: importar.py sprites lista)
import sys,os,zipfile
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image,ImageDraw
import wii
from comp import fr,suelo
def r16(im):   # a 32 px (el doble), con el borde a píxel fino
    a=np.asarray(im.convert('RGBA')).astype(float);a[...,:3]*=a[...,3:]/255
    b=np.stack([np.asarray(Image.fromarray(a[...,i].astype('f4')).resize((32,32),Image.LANCZOS)) for i in range(4)],-1)
    al=np.clip(b[...,3:],0,255);c=np.clip(b[...,:3]*255/np.maximum(al,1),0,255);al=np.where(al>127,255,0)
    return np.concatenate([c,al],-1).astype(np.uint8)
OUT='D:/Temp/hd/nw/';os.makedirs(OUT,exist_ok=True)
z=zipfile.ZipFile('C:/Users/localuser/Downloads/Newer_W_1.30.zip')
pre=next(i for i in z.namelist() if i.endswith('Pa0_jyotyu.arc'))[:-len('Pa0_jyotyu.arc')]
def anim(v,k):
    A=wii.u8(wii.lz(z.read(pre+v+'.arc')));d=A[f'BG_tex/{k}_anime.bin'];n=len(d)//2048
    im=Image.fromarray(wii.dec(d,5,32,32*n)).convert('RGBA');return [Image.fromarray(r16(im.crop((4,j*32+4,28,j*32+28)))) for j in range(n)]
S={k:suelo('Pa0_jyotyu'+k) for k in('','_chika','_setsugen','_yougan')}
t=lambda k,v='':Image.fromarray(r16(S[v][k]))
def tono(im,h=None,s=1,l=1):
    a=im.convert('RGBA');H=np.asarray(a.convert('RGB').convert('HSV')).astype(float).copy();al=a.getchannel('A')
    if h is not None:H[...,0]=h
    H[...,1]*=s;H[...,2]*=l;o=Image.fromarray(np.clip(H,0,255).astype(np.uint8),'HSV').convert('RGB').convert('RGBA');o.putalpha(al);return o
HECHOS=[]
def guarda(n,F):
    o=fr('spr_NSMBU_'+n);n='snw_spr_NSMBU_'+n
    if not os.path.isdir('sprites/'+n):print('no hay',n);return
    assert (o[0].size[0]*2,o[0].size[1]*2)==F[0].size,(n,o[0].size,F[0].size)
    if len(F)==1:F=F*len(o)
    assert len(F)==len(o),(n,len(F),len(o));os.makedirs(OUT+n,exist_ok=True)
    for i,f in enumerate(F):f.save(f'{OUT}{n}/{i}.png')
    HECHOS.append(n)
# el brillo del ladrillo dura 4 fotogramas y luego se queda quieto
lad=lambda v:(lambda a:[a[0]]*4+[a[1],a[2],a[3]]+[a[0]]*9)(anim('Pa0_jyotyu'+v,'block'))
if __name__=='__main__':guarda('block',lad(''));guarda('block_dark',lad('_yougan'));guarda('block_night',lad('_chika'));guarda('block_gold',[tono(f,31,1.05,1.5) for f in lad('')])
if __name__=='__main__':guarda('qblock',anim('Pa0_jyotyu','hatena'));guarda('qblock_dark',anim('Pa0_jyotyu_yougan','hatena'));guarda('qblock_night',anim('Pa0_jyotyu_chika','hatena'))
if __name__=='__main__':guarda('qblock_empty',[t(50),t(50,'_chika'),t(50,'_yougan')])
if __name__=='__main__':guarda('block_rock',[t(51),t(51,'_chika'),t(51,'_yougan'),t(54,'_setsugen'),t(51),t(51,'_setsugen')])
# moneda: la de Newer girando (más estrecha y con canto oscuro)
def moneda(c,n):
    F=[]
    for i in range(n):
        k=abs(np.cos(np.pi*i/n));w=max(2,int(round(28*k)));im=c.resize((w,32),Image.LANCZOS if w>8 else Image.BOX);a=np.asarray(im).astype(float).copy()
        a[...,3]=np.where(a[...,3]>127,255,0)
        if n/2<i:a[...,:3]*=.88
        if w<=8:a[...,:3]=a[...,:3]*.5+np.array([150,110,10])*.5
        o=Image.new('RGBA',(32,32));o.paste(Image.fromarray(np.clip(a,0,255).astype(np.uint8)),((32-w)//2,0));F.append(o)
    return F
c=t(30)
if __name__=='__main__':guarda('coin',moneda(c.crop((2,0,30,32)),16))
# interruptores on/off: el bloque de color de Newer con las letras de siempre; y sus plataformas
def dobla(L):   # letra a píxel fino (EPX)
    P=np.pad(L,1);u,d,l,r_=P[:-2,1:-1],P[2:,1:-1],P[1:-1,:-2],P[1:-1,2:];O=np.repeat(np.repeat(L,2,0),2,1)
    O[::2,::2]=np.where((l==u)&(l!=d)&(u!=r_),u,L);O[::2,1::2]=np.where((u==r_)&(u!=l)&(r_!=d),r_,L);O[1::2,::2]=np.where((d==l)&(d!=r_)&(l!=u),l,L);O[1::2,1::2]=np.where((r_==d)&(r_!=u)&(d!=l),d,L);return O
def letras(n,b):   # ON / OFF con letra gruesa y su sombra
    from PIL import ImageFont
    F=[];w='ON' if b is B['on'] or b is B['verde'] else 'OFF';S=8;f=ImageFont.truetype('C:/Program Files/Android/Android Studio/plugins/design-tools/resources/layoutlib/data/fonts/NotoSansCJK-Regular.ttc',18*S,index=2);f.set_variation_by_axes([900])
    c=f.getbbox(w,anchor='ls');q=Image.new('L',(c[2]-c[0],c[3]-c[1]));ImageDraw.Draw(q).text((-c[0],-c[1]),w,font=f,fill=255,anchor='ls');q=q.resize((24 if w=='ON' else 27,16),Image.BOX);x=(32-q.width)//2
    for i in(0,1):
        g=b.copy();som=Image.new('RGBA',q.size,(0,0,0,150 if i==0 else 0));m=q.point(lambda v:v*150//255)
        if i==0:g.paste((0,0,0,255),(x+1,9),m)
        col=(255,255,255,255) if i==0 else tuple(int(v*.35) for v in np.asarray(b)[16,16,:3])+(255,)
        g.paste(col,(x,8),q);F.append(g)
    return F
B={'on':t(87),'off':t(83),'verde':t(89),'rosa':tono(t(87),232,.62,1.05)}
for n,b in (B.items() if __name__=='__main__' else ()):guarda('onoffblock_'+n,letras('onoffblock_'+n,b))
for n,b,l in () if __name__!='__main__' else (('',t(87),t(88)),('_blue',t(83),t(84)),('_verde',t(89),t(90)),('_rosa',B['rosa'],tono(t(88),232,.62))):guarda('onoffplatform'+n,[l,b])
if __name__=='__main__':guarda('pblock',[t(85),t(86)])
if __name__=='__main__':guarda('shard',[t(66).crop((8,8,24,24)),t(66,'_chika').crop((8,8,24,24)),t(66,'_yougan').crop((8,8,24,24))])
# tuberías: verde, roja, amarilla y azul (la verde con otro tono)
def tub(a,b,h=None):
    o=Image.new('RGBA',(64,64));p=Image.new('RGBA',(64,32))
    o.paste(t(a),(0,0));o.paste(t(a+1),(32,0));o.paste(t(b),(0,32));o.paste(t(b+1),(32,32));p.paste(t(b),(0,0));p.paste(t(b+1),(32,0))
    return (o,p) if h is None else (tono(o,h,1.25),tono(p,h,1.25))
T=[tub(96,112),tub(106,122),tub(101,117),tub(96,112,148)]
if __name__=='__main__':guarda('pipes',[a for a,_ in T]);guarda('pipes_part',[b for _,b in T])
if __name__=='__main__':
    print(HECHOS);o=Image.new('RGB',(1300,1000),(110,130,170));x=y=h=0
    for n in HECHOS:
        a=fr(n)[0];F=[a.resize((a.width*4,a.height*4),0)]+[(lambda q:q.resize((q.width*2,q.height*2),0))(Image.open(f'{OUT}{n}/{i}.png')) for i in range(min(4,len(os.listdir(OUT+n))))]
        if x+sum(q.width+3 for q in F)>1300:x=0;y+=h+4;h=0
        for q in F:o.paste(q,(x,y),q);x+=q.width+3;h=max(h,q.height)
        x+=8
    o.save('D:/Temp/hd/v7/bn.png')
