# Bloques, monedas y tuberías de Newer (Pa0_jyotyu y variantes) con el nombre y los fotogramas de los de NSMBU
# -> D:/Temp/newer_prep/extra/<sprite>_StripN.png (luego: importar.py sprites lista)
import sys,os,zipfile
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
import wii
from comp import fr,suelo
from suelos import r16
OUT='D:/Temp/newer_prep/extra/';os.makedirs(OUT,exist_ok=True)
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
def guarda(n,F):
    n='spr_NSMBU_'+n;o=fr(n);assert o[0].size==F[0].size,(n,o[0].size,F[0].size)
    if len(F)==1:F=F*len(o)
    assert len(F)==len(o),(n,len(F),len(o));w,h=F[0].size;q=Image.new('RGBA',(w*len(F),h))
    for i,f in enumerate(F):q.paste(f,(i*w,0))
    q.save(f'{OUT}{n}_Strip{len(F)}.png')
# el brillo del ladrillo dura 4 fotogramas y luego se queda quieto
lad=lambda v:(lambda a:[a[0]]*4+[a[1],a[2],a[3]]+[a[0]]*9)(anim('Pa0_jyotyu'+v,'block'))
guarda('block',lad(''));guarda('block_dark',lad('_yougan'));guarda('block_night',lad('_chika'));guarda('block_gold',[tono(f,31,1.05,1.5) for f in lad('')])
guarda('qblock',anim('Pa0_jyotyu','hatena'));guarda('qblock_dark',anim('Pa0_jyotyu_yougan','hatena'));guarda('qblock_night',anim('Pa0_jyotyu_chika','hatena'))
guarda('qblock_empty',[t(50),t(50,'_chika'),t(50,'_yougan')])
guarda('block_rock',[t(51),t(51,'_chika'),t(51,'_yougan'),t(54,'_setsugen'),t(51),t(51,'_setsugen')])
# moneda: la de Newer girando (más estrecha y con canto oscuro)
def moneda(c,n):
    F=[]
    for i in range(n):
        k=abs(np.cos(np.pi*i/n));w=max(2,int(round(14*k)));im=c.resize((w,16),Image.LANCZOS if w>5 else Image.BOX);a=np.asarray(im).astype(float).copy()
        a[...,3]=np.where(a[...,3]>127,255,0)
        if n/2<i:a[...,:3]*=.88
        if w<=4:a[...,:3]=a[...,:3]*.5+np.array([150,110,10])*.5
        o=Image.new('RGBA',(16,16));o.paste(Image.fromarray(np.clip(a,0,255).astype(np.uint8)),((16-w)//2,0));F.append(o)
    return F
c=t(30);guarda('coin',moneda(c.crop((1,0,15,16)),16))
# interruptores on/off: el bloque de color de Newer con las letras de siempre; y sus plataformas
def letras(n,b):
    F=[]
    for i,f in enumerate(fr('spr_NSMBU_'+n)):
        a=np.asarray(f).astype(float);g=np.asarray(b).copy()
        L=a[...,:3].min(-1)>200 if i==0 else a[...,:3].max(-1)<np.percentile(a[2:14,2:14,:3].max(-1),45)
        L[:2]=L[14:]=False;L[:,:1]=L[:,15:]=False
        for dy,dx in((0,1),(1,0)):                        # sombra de la letra
            q=np.roll(np.roll(L,dy,0),dx,1)&~L;g[q,:3]=(g[q,:3]*.45).astype(np.uint8)
        g[L,:3]=(255,255,255) if i==0 else (g[L,:3]*.35).astype(np.uint8)
        F.append(Image.fromarray(g))
    return F
B={'on':t(87),'off':t(83),'verde':t(89),'rosa':tono(t(87),232,.62,1.05)}
for n,b in B.items():guarda('onoffblock_'+n,letras('onoffblock_'+n,b))
for n,b,l in(('',t(87),t(88)),('_blue',t(83),t(84)),('_verde',t(89),t(90)),('_rosa',B['rosa'],tono(t(88),232,.62))):guarda('onoffplatform'+n,[l,b])
guarda('pblock',[t(85),t(86)])
guarda('shard',[t(66).crop((4,4,12,12)),t(66,'_chika').crop((4,4,12,12)),t(66,'_yougan').crop((4,4,12,12))])
# tuberías: verde, roja, amarilla y azul (la verde con otro tono)
def tub(a,b,h=None):
    o=Image.new('RGBA',(32,32));p=Image.new('RGBA',(32,16))
    o.paste(t(a),(0,0));o.paste(t(a+1),(16,0));o.paste(t(b),(0,16));o.paste(t(b+1),(16,16));p.paste(t(b),(0,0));p.paste(t(b+1),(16,0))
    return (o,p) if h is None else (tono(o,h,1.25),tono(p,h,1.25))
T=[tub(96,112),tub(106,122),tub(101,117),tub(96,112,148)]
guarda('pipes',[a for a,_ in T]);guarda('pipes_part',[b for _,b in T])
if __name__=='__main__':
    import glob
    o=Image.new('RGB',(1300,1100),(110,130,170));y=0
    for p in sorted(glob.glob(OUT+'*.png')):
        if not any(k in p for k in('block','coin','plat','shard','pipes')):continue
        q=Image.open(p);q=q.resize((q.width*2,q.height*2),0);o.paste(q,(0,y),q);y+=q.height+3
    o.crop((0,0,900,y)).save('D:/Temp/fotos/bn.png')
