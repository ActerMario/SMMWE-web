# Fondos de Newer: por tema, capas (lejos -> cerca) de W x 432 que se repiten en horizontal. Uso: fondos.py <salida>
import sys,os,glob
import numpy as np
from PIL import Image,ImageDraw,ImageFilter
R='D:/Temp/newer_mod/';H=432
def M(n):  # del mod
    return Image.open(glob.glob(f'{R}BGs/{n}.png')[0]).convert('RGBA')
def O(n):  # del original
    return Image.open(f'{R}wii_bgs/Backgrounds_B_{n}.png').convert('RGBA')
def esc(a,k): return a.resize((round(a.width*k),round(a.height*k)),Image.LANCZOS)
def capa(W): return Image.new('RGBA',(W,H))
def grad(W,*c):  # (y,color)...
    y=np.arange(H);a=np.stack([np.interp(y,[p for p,_ in c],[q[i] for _,q in c]) for i in range(3)],-1)
    return Image.fromarray(np.repeat(a[:,None],W,1).astype(np.uint8)).convert('RGBA')
def pon(L,a,x,y):
    for d in(-L.width,0,L.width): 
        t=Image.new('RGBA',L.size);t.paste(a,(int(x+d),int(y)));L.alpha_composite(t)
def llenar(L,a,y0=0,y1=H):
    t=Image.new('RGBA',L.size)
    for y in range(y0,y1,a.height):
        for x in range(0,L.width,a.width): t.paste(a,(x,y))
    m=Image.new('L',L.size);ImageDraw.Draw(m).rectangle((0,y0,L.width,y1-1),fill=255);L.paste(t,(0,0),Image.composite(t.split()[3],Image.new('L',L.size),m));return L
def fila(L,a,y): 
    for x in range(0,L.width,a.width): pon(L,a,x,y)
def tinte(a,c,f):
    r,g,b,al=a.split();q=Image.blend(Image.merge('RGB',(r,g,b)),Image.new('RGB',a.size,c),f);q.putalpha(al);return q
def oscuro(a,f): return tinte(a,(0,0,0),f)
def sombra(a,x):  # luminancia -> blanco con transparencia (nubes y niebla en gris)
    g=a.convert('L').point(lambda v:int(v*x));return Image.merge('RGBA',(Image.new('L',a.size,255),)*3+(g,))
def ancho(a,W): return a.resize((W,round(a.height*W/a.width)),Image.LANCZOS)
def pilar(a,k,alto):  # columna con cabeza: alarga el cuerpo repitiendo la mitad de abajo
    b=esc(a,k);bb=b.getbbox();b=b.crop(bb);b=b.crop((0,0,b.width,b.height-4));o=Image.new('RGBA',(b.width,alto));h=b.height;ini=h//2;o.paste(b,(0,0));y=h
    while y<alto: o.paste(b.crop((0,ini,b.width,h)),(0,y));y+=h-ini
    return o
def nubes(W,a,y,k=.5): L=capa(W);fila(L,ancho(a,W//2) if k is None else a,y);return L
def dibujo(n):    # dibujo completo 1024x640 -> alto 432
    a=M(n);return a.resize((691,H),Image.LANCZOS)
def colinas(W,cs,ps,cap=None):
    L=capa(W)
    for i,(x,y,k) in enumerate(ps): pon(L,pilar(cs[i%len(cs)],k,H-y+4),x,y)
    return L
def pradera():
    W=512;c=[O('nohara_yama_G_boke'),O('nohara_yama_R_boke'),O('nohara_yama_Y_boke')]
    a=grad(W,(0,(70,150,240)),(260,(150,215,255)),(432,(225,245,255)))
    n=capa(W);fila(n,esc(O('nohara_kumo_oku'),1),250);llenar(n,Image.new('RGBA',(8,8),(232,250,255,255)),312)
    l=colinas(W,[tinte(x,(170,220,250),.45) for x in c],[(10,265,.45),(95,235,.5),(190,275,.42),(275,245,.5),(370,262,.45),(450,240,.48)])
    p=colinas(W,c,[(50,310,.62),(165,285,.7),(300,320,.6),(410,295,.68)]);h=O('nohara_heigen_128X64').crop((0,64,64,128));llenar(p,h,392)
    return [a,n,l,p]
def cueva():
    W=512;a=llenar(capa(W),oscuro(O('chika_iwa2'),.35));b=capa(W)
    for x,k in((40,1),(300,.8)): 
        t=esc(O('chika_hashira1'),k)
        for y in range(0,H,t.height-2): pon(b,t,x,y)
    c=capa(W);fila(c,O('chika_Cap').transpose(1),-10);fila(c,O('chika_Cap'),330);return [a,b,c]
def castillo():
    W=512;a=llenar(capa(W),O('shiro_kabe'));b=capa(W);p=O('shiro_chika_hashira').crop((0,0,48,256));s=np.asarray(p).astype(float)
    s[...,:3]*=(.25+.5*np.sin(np.linspace(0,np.pi,48)))[None,:,None];p=Image.fromarray(s.astype(np.uint8))
    for x in(60,316):
        for y in(0,256): pon(b,p,x,y)
    return [a,b]
def agua():
    W=512;t=O('suicyu_haikei');a=t.resize((512,H),Image.LANCZOS);b=capa(W);fila(b,ancho(O('suicyu_cp'),512),190);return [a,b]
def casa():
    W=512;t=O('haikei');a=t.resize((432,H),Image.LANCZOS);a=O('obake_haikei').resize((W,H));b=capa(W);fila(b,O('obake_ki_cap'),190);llenar(b,Image.new('RGBA',(8,8),O('obake_ki_cap').getpixel((256,250))[:3]+(255,)),430)
    c=capa(W);k=esc(O('ki'),1);pon(c,k,20,190);pon(c,esc(O('ki'),.8),290,230);return [a,b,c]
def barco():
    W=512;a=grad(W,(0,(60,90,150)),(250,(150,170,205)),(432,(235,215,200)));n=capa(W);fila(n,tinte(O('kaigan_kumoA'),(120,140,180),.45),215);c=capa(W);fila(c,tinte(ancho(O('kaigan_kumoA'),512),(200,205,225),.35),225);return [a,n,c]
def bosque():
    W=512;t=O('daishizen_back');a=grad(W,(0,(28,120,100)),(432,(16,80,70)));llenar(a,t.resize((256,216)),216);fr=t.crop((0,0,128,4)).resize((512,220));a.paste(fr,(0,0))
    b=capa(W)
    for x,w in((30,44),(150,30),(262,50),(400,36)): pon(b,Image.new('RGBA',(w,H),(12,70,58,255)),x,0)
    c=capa(W);tr=O('daishizen_miki_1')
    for x in(90,346): 
        s=np.asarray(llenar(Image.new('RGBA',(128,H)),tr).crop((0,0,72,H))).astype(float);s[...,:3]*=(.35+.65*np.sin(np.linspace(.2,np.pi-.2,72)))[None,:,None];pon(c,Image.fromarray(s.astype(np.uint8)),x,0)
    fila(c,O('bg_tree2'),-30);fila(c,O('bg_tree2').transpose(1),350);llenar(c,Image.new('RGBA',(8,8),(10,82,50,255)),428);return [a,b,c]
def cielo():
    W=512;a=grad(W,(0,(20,110,235)),(300,(120,200,255)),(432,(215,240,255)));n=capa(W);fila(n,tinte(O('daishizen_sora_kumo0'),(150,205,255),.45),200);c=capa(W);fila(c,ancho(O('daishizen_sora_kumo0'),512).crop((0,0,512,330)),170);m=M('bgB_9987__Mi_sora2');return [a,n,c]
def desierto():
    W=512;a=grad(W,(0,(70,170,235)),(260,(190,232,240)),(432,(255,240,200)));n=capa(W);fila(n,sombra(O('sabaku_kumo1'),.8),110);p=capa(W);pon(p,esc(O('sabaku_pyr1'),.7),40,303);pon(p,esc(O('sabaku_pyr2'),.45),290,326)
    t=O('sabaku_sura_back');fila(p,t,335);d=capa(W);fila(d,O('sabaku_sura_back_2'),372);llenar(d,Image.new('RGBA',(8,8),(205,115,50,255)),428);return [a,n,p,d]
def nieve():
    W=512;a=grad(W,(0,(105,160,225)),(300,(190,220,245)),(432,(240,248,255)));n=capa(W);fila(n,tinte(O('nohara_kumo_oku'),(225,238,252),.5),262);llenar(n,Image.new('RGBA',(8,8),(232,242,253,255)),324)
    l=colinas(W,[tinte(O('yuki_yamaleft'),(190,215,245),.5)],[(20,262,.42),(120,240,.48),(215,270,.4),(330,248,.46),(435,265,.42)]);p=colinas(W,[O('yuki_yamacenter'),O('yuki_yamaright')],[(60,300,.7),(240,325,.6),(385,290,.72)]);llenar(p,Image.new('RGBA',(8,8),(240,248,255,255)),405);return [a,n,l,p]
def otono():
    W=512;t=M('bgB_B602__B_daishizen_back');a=capa(W);a.paste(t.crop((0,0,t.width,4)).resize((W,220)),(0,0));llenar(a,t.resize((256,216)),216)
    c=capa(W);tr=M('bgB_B602__B_daishizen_miki_1');b=capa(W)
    for x,w in((20,40),(170,30),(290,46),(440,30)): pon(b,Image.new('RGBA',(w,H),(92,72,16,255)),x,0)
    for x in(96,352):
        s=np.asarray(llenar(Image.new('RGBA',(128,H)),tr.resize((128,128))).crop((0,0,72,H))).astype(float);s[...,:3]*=(.35+.65*np.sin(np.linspace(.2,np.pi-.2,72)))[None,:,None];pon(c,Image.fromarray(s.astype(np.uint8)),x,0)
    g=M('bgB_B602__B_bg_tree2');fila(c,g,-30);fila(c,g.transpose(1),350);llenar(c,Image.new('RGBA',(8,8),(92,72,10,255)),428);return [a,b,c]
def playa():
    W=512;t=O('kaigan_haikei');a=Image.new('RGBA',(W,H),t.getpixel((5,5)));llenar(a,t,130,386);llenar(a,Image.new('RGBA',(8,8),t.getpixel((20,250))),386)
    s=Image.new('RGBA',(W,H));q=grad(W,(0,(20,150,220)),(330,(30,165,225)),(432,(120,225,235)));s.paste(q.crop((0,335,W,H)),(0,335));b=s;c=capa(W);fila(c,O('kishi_cap'),268);return [a,b,c]
def montana():
    W=512;a=grad(W,(0,(95,165,225)),(260,(185,220,240)),(432,(240,240,225)));n=capa(W);fila(n,O('nohara_kumo_oku'),235);llenar(n,Image.new('RGBA',(8,8),(232,250,255,255)),297);l=llenar(capa(W),tinte(O('iwaba_yama3'),(170,200,225),.5),275)
    p=capa(W);t=O('iwaba_yama1')
    for x,y,w in((0,330,150),(190,300,130),(370,345,110)): pon(p,llenar(Image.new('RGBA',(256,H)),t).crop((0,0,w,H-y+0)),x,y)
    return [a,n,l,p]
def volcan():
    W=512;a=grad(W,(0,(40,8,8)),(250,(120,25,10)),(432,(255,130,30)));t=O('koopa_out_enkei')
    def monte(ms,f):   # montes con cráter: (x del centro, y de la cima, media anchura arriba, pendiente)
        m=Image.new('L',(W*3,H*3));d=ImageDraw.Draw(m)
        for x,y,w,k in ms:
            for q in(-W,0,W): d.polygon([(3*(x+q-w),3*y),(3*(x+q-w*.4),3*(y+4)),(3*(x+q+w*.4),3*(y+3)),(3*(x+q+w),3*y),(3*(x+q+w+(H-y)*k),3*H),(3*(x+q-w-(H-y)*k),3*H)],fill=255)
        l=llenar(capa(W),oscuro(t,f));l.putalpha(m.resize((W,H),Image.LANCZOS));return l
    e=monte([(110,240,26,.75),(360,275,20,.8)],.5);l=monte([(20,320,18,1.1),(230,300,24,.9),(430,330,16,1.2)],.2);llenar(l,oscuro(t,.2),400);return [a,e,l]
FONDOS=dict(ground=pradera,underground=cueva,castle=castillo,underwater=agua,ghost=casa,airship=barco,forest=bosque,sky=cielo,desert=desierto,snow=nieve,fall=otono,beach=playa,mountain=montana,volcano=volcan)
if __name__=='__main__':
    out=sys.argv[1];os.makedirs(out,exist_ok=True);o=Image.new('RGB',(5*390,3*(330+6)));d=ImageDraw.Draw(o)
    for i,(n,f) in enumerate(FONDOS.items()):
        L=f();r=L[0].copy()
        for k,c in enumerate(L):
            c.save(f'{out}/{n}_{k}.png')
            if k: r.alpha_composite(c)
        o.paste(r.crop((0,60,384,390)).convert('RGB'),(i%5*390,i//5*336));d.text((i%5*390+4,i//5*336+4),n,fill='white')
    o.save('D:/Temp/fotos/f1.png')
