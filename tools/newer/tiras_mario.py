# Dibuja a Mario de Newer con las parejas de pares.json (y A_MANO) en el mismo lienzo que cada sprite de NSMBU
# uso: tiras_mario.py <salida> [filtro]
import sys,os,json,glob,re
from multiprocessing import Pool
from mario_px import *
from comp import fr
from emparejar import TIPO,ESC
from PIL import Image
A_MANO={}
if os.path.exists('tools/newer/a_mano.json'):A_MANO=json.load(open('tools/newer/a_mano.json',encoding='utf-8'))
CAM=json.load(open('tools/newer/caminos.json')) if os.path.exists('tools/newer/caminos.json') else {}      # movimientos encadenados, cuadro a cuadro
def mojado(f):      # ¿el sprite de NSMBU lleva puesto el tono del agua? (guantes celestes)
    a=np.concatenate([np.asarray(q).reshape(-1,4) for q in f]).astype(int);a=a[a[:,3]>0];c=(a[:,2]>a[:,0]+60)&(a[:,1]>150)&(a[:,2]>190);return c.mean()>.012
def agua(b):        # el tono del agua de NSMBU, medido comparando sus sprites de nadar con los de andar
    c=b[...,:3].astype(float);R,G,B=c[...,0],c[...,1],c[...,2];bl=(c.min(-1)>105)&(c.max(-1)-c.min(-1)<45)
    r=np.where(bl,(R/255)**2.4*216,.88*R);g=np.where(bl,(G/255)**.8*246,1.2*G-.15*B);z=np.where(bl,(B/255)**.35*250,1.2*B+.2*G)
    pi=~bl&(R>135)&(G>.5*R)&(B>.35*R);r=np.where(pi,.78*R,r);g=np.where(pi,1.06*G,g);z=np.where(pi,.92*B,z)      # la piel, verdosa
    az=~bl&(B>1.6*R)&(B>1.3*G);z=np.where(az,.9*B+.2*G,z)
    o=b.copy();o[...,:3]=np.clip(np.stack([r,g,z],-1),0,255);return o
MAR=marcas()
def tira(a):
    n,sal,R=a;k=n.split('_')[3];an,g,u,v,vu=(A_MANO.get(n[16:]) or R['mejores'][0][1:]+[0]);f=fr(n);N=len(f);agu='swim' in n and mojado(f);w,h=f[0].size;q=anim(an).n-1;im=[];mk=[];d=[];cm=CAM.get(n[16:])
    for i in range(N):
        if v>=u+1:t=(u+(v-u)*i/N)%1
        else:t=u+(v-u)*i/max(N-1,1)
        if cm:p_=(pixel(pose(TIPO[k],cm[i][0],cm[i][2]*(anim(cm[i][0]).n-1)),textura(k=='fire'),96,(0,18),ESC,cm[i][1],marcas=MAR))
        else:p_=(pixel(pose(TIPO[k],an,t*q),textura(k=='fire'),96,(0,18),ESC,g+vu*i/(N if abs(vu)>=360 else max(N-1,1)),marcas=MAR))
        im.append(p_[0]);mk.append(p_[1].astype(np.uint8))
        if agu:im[-1]=agua(im[-1])
        A=np.asarray(f[i])[...,3]>100;B=im[-1][...,3]>100
        if A.any() and B.any():
            ya,xa=np.nonzero(A);yb,xb=np.nonzero(B);d.append((xa.mean()-xb.mean(),ya.max()-yb.max()))
        else:d.append((0,0))
    if cm:      # cada tramo se coloca por su cuenta sobre el dibujo de NSMBU
        de=np.array(d,float);ini=sorted({c[3] for c in cm});base=np.median(de,0)
        for a_,b_ in zip(ini,ini[1:]+[N]):
            m=np.median(de[a_:b_],0)-base;sx,sy=(int(round(v_)) for v_ in m)
            for i in range(a_,b_):im[i]=np.asarray(Image.fromarray(im[i]).transform((96,96),Image.AFFINE,(1,0,-sx,0,1,-sy)));mk[i]=np.asarray(Image.fromarray(mk[i]).transform((96,96),Image.AFFINE,(1,0,-sx,0,1,-sy)));d[i]=(d[i][0]-sx,d[i][1]-sy)
    dx,dy=np.round(np.median(np.array(d),0)).astype(int) if d else (0,0);o=Image.new('RGBA',(w*N,h));om=Image.new('L',(w*N,h));fuera=0
    corta=lambda x,y:sum(int((b[...,3]>100).sum()-(b[max(-y,0):max(h-y,0),max(-x,0):max(w-x,0),3]>100).sum()) for b in im)
    _,dx,dy=min((corta(dx+x,dy+y)+(abs(x)+2*abs(y))*N,int(dx+x),int(dy+y)) for x in(-3,-2,-1,0,1,2,3) for y in(-1,0,1))
    for i,b in enumerate(im):
        p=Image.new('RGBA',(w,h));p.paste(Image.fromarray(b),(int(dx),int(dy)));pm=Image.new('L',(w,h));pm.paste(Image.fromarray(mk[i]),(int(dx),int(dy)));om.paste(pm,(i*w,0))
        if n.endswith('_stun'):      # los rayos se quedan los del juego
            e=np.asarray(f[i]).copy();e=e.astype(int);k_=(e[...,3]>0)&(e[...,2]>=e[...,0])&(e[...,1]>=e[...,0]-8)&(e[...,1]>150);z=np.where(k_[...,None],e,0).astype(np.uint8);q_=Image.fromarray(z);q_.alpha_composite(p);p=q_
        fuera=max(fuera,int((b[...,3]>100).sum()-(np.asarray(p)[...,3]>100).sum()));o.paste(p,(i*w,0))
    os.makedirs(sal+'_marcas',exist_ok=True);om.save(f'{sal}_marcas/{n}.png');o.save(f'{sal}/{n}_Strip{N}.png');return n,an,g,fuera
if __name__=='__main__':
    sal=sys.argv[1];os.makedirs(sal,exist_ok=True);R=json.load(open('tools/newer/pares.json'));fl=re.compile(sys.argv[2] if len(sys.argv)>2 else '.')
    with Pool(14) as po:
        for n,an,g,x in po.imap_unordered(tira,sorted([(n,sal,r) for n,r in R.items() if fl.search(n) and not re.search('small_(caught|slide|groundpound_stop)$|remolino|transform',n)],key=lambda z:-z[2]['n'])):
            if x>6:print('se sale',n[16:],an,x)
