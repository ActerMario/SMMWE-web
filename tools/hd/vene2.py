# Cañones, estrella y bola de fuego de vene, con los fotogramas que pide nuestro juego. Después de deriva.py; escribe en dv/
import os,shutil,sys
exec(open('vfalta.py',encoding='utf8').read().split("if __name__=='__main__'")[0])
import numpy as np
src=open('sonidos.py',encoding='utf8').read();exec(src[src.index('def chico'):src.index("O='''")])
def bbx(a):return a.getchannel('A').point(lambda v:255*(v>60)).getbbox()
def pon(s,L):
    shutil.rmtree('dv/'+s,ignore_errors=True);os.makedirs('dv/'+s)
    for i,q in enumerate(L):q.save('dv/%s/%d.png'%(s,i))
def gira(q,g):
    if g%90==0:return q.rotate(g,expand=True)
    return q.resize((q.width*4,q.height*4),0).rotate(g,expand=True,resample=Image.BICUBIC).resize([round(v/4) for v in q.resize((q.width*4,q.height*4),0).rotate(g,expand=True).size],Image.BOX)
for s in('spr_NSMBU_cannon','spr_NSMBU_cannon_red'):
    A=fr(s);v=ve(s);L=[]
    for i,a in enumerate(A):
        b=bbx(a);q=v[0] if i<8 else v[1];q=q.crop(bbx(q));q=gira(q,45*i if i<8 else (90,270,180,0)[i-8]);q=q.crop(bbx(q));o=Image.new('RGBA',(a.width*2,a.height*2))
        x=round(b[0]+b[2]-q.width/2);y=round(b[1]+b[3]-q.height/2)
        if i>=8:   # la base se apoya en el mismo sitio
            if i==8:y=b[3]*2-q.height
            if i==9:y=b[1]*2
            if i==10:x=b[2]*2-q.width
            if i==11:x=b[0]*2
        o.paste(q,(x,y),q);L.append(o)
    pon(s,L)
A=fr('spr_NSMBU_fireball');v=ve('spr_NSMBU_fireball')[0];v=v.crop(bbx(v));L=[]
for i,a in enumerate(A):
    b=bbx(a);n=round((b[2]-b[0]+b[3]-b[1]));q=chico(v,n,n).rotate(-40*i,resample=Image.BICUBIC);o=Image.new('RGBA',(a.width*2,a.height*2));o.paste(q,(round(b[0]+b[2]-n/2),round(b[1]+b[3]-n/2)),q);L.append(o)
pon('spr_NSMBU_fireball',L)
A=fr('spr_NSMBU_star');v=ve('spr_NSMBU_star')[0];v=v.crop(bbx(v));L=[]
for a in A:   # el brillo de color, el nuestro; la estrella, la de vene
    M=np.asarray(a);ys,xs=np.nonzero(M[...,3]>250);x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1;g=a.resize((a.width*2,a.height*2),Image.BILINEAR);q=v
    z=np.array(g).astype(int);z[...,3]=np.minimum(z[...,3],150);g=Image.fromarray(z.astype(np.uint8));g.alpha_composite(q,(max(0,round(x0+x1-q.width/2)),max(0,round(y0+y1-q.height/2))));L.append(g)
pon('spr_NSMBU_star',L)
for s in('spr_NSMBU_boo_ghost_res','spr_NSMBU_shell_buzzy_deads'):shutil.rmtree('dv/'+s,ignore_errors=True)
o=Image.new('RGB',(1500,620),(110,150,110));y=0
for n in('cannon','cannon_red','fireball','star'):
    for k,F in((4,fr('spr_NSMBU_'+n)),(2,[Image.open('dv/spr_NSMBU_%s/%d.png'%(n,i)) for i in range(len(os.listdir('dv/spr_NSMBU_'+n)))])):
        x=0
        for q in F:q=q.resize((q.width*k,q.height*k),0);o.paste(q,(x,y),q);x+=q.width+3
        y+=q.height-14
o.save('v7/v2.png')
