# Menú de la goma de borrar en HD: marco, letrero, muñeco con patas, cursor y dibujito. Después de cabecera.py
import sys,os
sys.argv=['x'];exec(open('fondos.py',encoding='utf8').read().split("if __name__=='__main__'")[0])
def guarda(s,L):
    os.makedirs('ui/'+s,exist_ok=True)
    for i,a in enumerate(L):(a if isinstance(a,Image.Image) else Image.fromarray(a)).save('ui/%s/%d.png'%(s,i))
# marco azul, con la esquina de dentro redonda
A=dobla(ours('spr_bg_goma_de_borrar')[0]).astype(np.uint8);c=A[2,2].copy();H,W=A.shape[:2];Y,X=np.mgrid[:H,:W]+.5;b=10;r=8
dx=np.maximum(np.maximum(b+r-X,X-(W-b-r)),0);dy=np.maximum(np.maximum(b+r-Y,Y-(H-b-r)),0);d=(X>b)&(X<W-b)&(Y>b)&(Y<H-b)&(np.hypot(dx,dy)<=r);A[:]=c;A[d]=0;guarda('spr_bg_goma_de_borrar',[A])
# letrero: media cápsula
L=[]
for i,a in enumerate(ours('spr_minitabs_en')):
    E=np.array(epx(a.convert('RGBA')));m=E[...,3]>0
    if i==3:
        ys,xs=np.nonzero(m);x0,x1,y0,y1=xs.min(),xs.max()+1,ys.min(),ys.max()+1;c=E[(y0+y1)//2,(x0+x1)//2].copy();h=y1-y0;Y,X=np.mgrid[:E.shape[0],:E.shape[1]]+.5;rx=h*.82
        dx=np.maximum(np.maximum(x0+rx-X,X-(x1-rx)),0)/rx;dy=np.clip((Y-y0)/h,0,1);k=(X>x0)&(X<x1)&(Y>y0)&(Y<y1)&(dx**2+dy**2<=1.02);E[:]=0;E[k]=c
    L.append(E)
guarda('spr_minitabs_en',L)
# el muñeco
C=np.array(Image.open('ui/spr_clean/0.png').convert('RGBA'));dib=C[12:41,10:32].copy();mb=(dib[...,:3]==255).all(2)
q=np.pad(mb,1,constant_values=False);q[0]=1;fl=q.astype(np.uint8);fl[0,:]=1
# lo blanco de fuera de la figura, transparente (solo a los lados de la cabeza)
az=(dib[...,:3]==(0,132,255)).all(2);yb=np.nonzero(az.any(1))[0].min()
for y in range(yb):
    xs=np.nonzero(~mb[y])[0]
    if len(xs):dib[y,:xs.min()]=0;dib[y,xs.max()+1:]=0
    else:dib[y]=0
B0=C.copy();B0[np.hypot(*(np.mgrid[:52,:42]+.5-np.array([27,21])[:,None,None]))<19]=(255,255,255,255);N=(0,0,0,255)
def patas(L):
    q=np.zeros((len(L),22,4),np.uint8)
    for y,l in enumerate(L):
        for x,c in enumerate(l+l[::-1]):
            if c=='#':q[y,x]=N
    return q
dob=patas(['.....##....','....##.....','...##......','..#####....','....##.....','.....##....','......##...','..#######..','..#######..'])
lar=patas(['......##...']*9+['..######...']*2)
def mu(p,t):
    im=Image.fromarray(B0).copy();f=Image.fromarray(dib);im.alpha_composite(f,(10,t));im.alpha_composite(Image.fromarray(p),(10,t+dib.shape[0]));return im
guarda('spr_clean_selected',[mu(dob,6),mu(lar,0)])
# el cursor: el mismo muñeco tumbado, girado sin suavizar
def gira(p,ang):
    f=np.zeros((60,60,4),np.uint8);h=dib.shape[0]+len(p);y=(60-h)//2;f[y:y+dib.shape[0],19:41]=dib;f[y+dib.shape[0]:y+h,19:41]=p;s=5
    g=np.array(Image.fromarray(f).resize((300,300),0).rotate(ang,0)).reshape(60,s,60,s,4).transpose(0,2,1,3,4).reshape(60,60,25,4);o=np.zeros((60,60,4),np.uint8)
    for y in range(60):
        for x in range(60):
            v=g[y,x];n=(v[:,3]>0)
            if n.sum()<13:continue
            u,c=np.unique(v[n],axis=0,return_counts=True);o[y,x]=u[c.argmax()]
    return o
O=ours('spr_cursor_clean');R=[]
for i,(a,an) in enumerate(zip(O,(45,135))):
    p=gira(dob,an);o=np.asarray(a);z=o[...,3]>200;ys,xs=np.nonzero(z);m=p[...,3]>0;yy,xx=np.nonzero(m);W_,H_=a.width*2,a.height*2
    # los ojos en el mismo sitio (es la punta con la que se borra)
    ty=(ys.min()*2-yy.min()) if i==0 else ((ys.max()+1)*2-yy.max()-1);tx=xs.min()*2-xx.min();im=Image.new('RGBA',(W_,H_));so=np.zeros_like(p);so[m]=(0,0,0,70)
    im.paste(Image.fromarray(so),(tx+4,ty+4));im.alpha_composite(Image.fromarray(p).crop((max(-tx,0),max(-ty,0),60,60)),(max(tx,0),max(ty,0)));R.append(im)
guarda('spr_cursor_clean',R)
# dibujito blanco del letrero
T=['...########.','..##.####.##','..#.##..##.#','..##.####.##','...########.','...######.#.','...########.','############','############','###......###','###......###','###......###','###......###','###......###','############','############']
T=['..###..###..','.#..####..#.','.#.#.##.#.#.','.#..####..#.','..########..','..########..','............','############','############','###......###','###......###','###......###','###......###','###......###','############','############']
q=np.zeros((18,14,4),np.uint8)
for y,l in enumerate(T):
    for x,c in enumerate(l):
        if c=='#':q[y+1,x+1]=255
guarda('spr_goma_icono',[q])
Image.fromarray(q).resize((7,9),0).save('v7/goma1.png')
# botones del carrito: la misma esquina que los demás
for s in('spr_carro_s','spr_carro_g','spr_carro_g_sel','spr_carro_p','spr_carro_p2','spr_carro_p2_sel','spr_carro_capas','spr_carro_zona','spr_carro_flecha','spr_carro_flecha_h','spr_carro_flecha_v','spr_carro_pulgar'):
    for p in sorted(os.listdir('ui/'+s)):
        p='ui/%s/%s'%(s,p);E=np.array(Image.open(p).convert('RGBA')).astype(int)
        if (E[...,3]>0).mean()<.5:continue
        r=5 if 'pulgar' in s else 7;E=redondea(E,E[...,3]>0,r);E=redondea(E,E[...,3]>=150,r);Image.fromarray(E.clip(0,255).astype(np.uint8)).save(p)
if 1:
    o=Image.new('RGB',(1500,700),(150,120,110));x=y=h=0
    for s in('clean_selected','cursor_clean','goma_icono','carro_s','carro_g','carro_p','carro_capas','carro_zona','carro_flecha','carro_pulgar','minitabs_en'):
        for p in sorted(os.listdir('ui/spr_'+s))[:4]:
            q=Image.open('ui/spr_%s/%s'%(s,p)).convert('RGBA');k=5 if q.width<100 else 2;q=q.resize((q.width*k,q.height*k),0)
            if x+q.width>1500:x=0;y+=h+6;h=0
            o.paste(q,(x,y),q);x+=q.width+8;h=max(h,q.height)
    o.save('v7/gm.png')
