# Estrella, calavera y recargar de Explorar niveles, y las cajas de la ficha con esquinas redondas
exec(open('menus.py',encoding='utf8').read().split("\nif __name__=='__main__'")[0])
import math,os
Z=8
def dom(a):
    A=np.asarray(a);u,n=np.unique(A[A[...,3]>200],axis=0,return_counts=True);return tuple(int(v) for v in u[n.argmax()][:3])
def fin(im):return im.resize((im.width//Z,im.height//Z),Image.LANCZOS)
def bina(im,c):
    a=np.asarray(fin(im));o=np.zeros(a.shape+(4,),'uint8');o[a>127]=tuple(c)+(255,);return Image.fromarray(o)
L=[]
for a in fr('spr_nm_ministar'):
    b=a.getbbox();cx,cy=(b[0]+b[2])/2,(b[1]+b[3])/2+.15;R=(b[2]-b[0])/2+.45;q=Image.new('L',(a.width*4*Z,a.height*4*Z));P=[((cx+(R if j%2==0 else R*.46)*math.sin(j*math.pi/5))*4*Z,(cy+.25-(R if j%2==0 else R*.46)*math.cos(j*math.pi/5))*4*Z) for j in range(10)];ImageDraw.Draw(q).polygon(P,fill=255);L.append(bina(q,dom(a)));print('star',a.size,b)
guarda('spr_nm_ministar',L)
L=[]
for a in fr('spr_nm_minikaizo'):
    b=a.getbbox();print('kz',a.size,b);k=(b[2]-b[0])/9*4*Z;x0,y0=b[0]*4*Z,b[1]*4*Z;q=Image.new('L',(a.width*4*Z,a.height*4*Z));d=ImageDraw.Draw(q);e=lambda x0_,y0_,x1,y1,f=255:d.ellipse([x0+x0_*k,y0+y0_*k,x0+x1*k,y0+y1*k],fill=f)
    e(0,0,9,7.2);d.rounded_rectangle([x0+1.7*k,y0+5*k,x0+7.3*k,y0+9*k],.8*k,fill=255);e(1.5,2.4,4.0,5.3,0);e(5.0,2.4,7.5,5.3,0);d.polygon([(x0+4.5*k,y0+5.2*k),(x0+5.1*k,y0+6.4*k),(x0+3.9*k,y0+6.4*k)],fill=0)
    for x in(3.55,5.0):d.rectangle([x0+x*k,y0+7.4*k,x0+(x+.45)*k,y0+9*k],fill=0)
    L.append(bina(q,dom(a)))
guarda('spr_nm_minikaizo',L)
L=[]
for i,a in enumerate(fr('spr_nm_refresh')):
    f=Image.open(f'fo/spr_nm_refresh/{i}.png').convert('RGBA');A=np.asarray(a).astype(int);ba=np.array(dom(a));m=(np.abs(A[...,:3]-ba).sum(-1)>60)&(A[...,3]>200);m[:3]=0;m[-4:]=0;m[:,26:]=0;ys,xs=np.nonzero(m);col=dom(Image.fromarray(np.where(m[...,None],A,0).astype('uint8')));print('ref',a.size,f.size,xs.min(),xs.max(),ys.min(),ys.max(),col)
    s=f.width/a.width;F=np.asarray(f).copy();y0,y1,x0,x1=[int(v*s) for v in(ys.min()-1,ys.max()+2,xs.min()-1,xs.max()+2)];F[y0:y1,x0:x1,:3]=ba
    f=Image.fromarray(F).resize((a.width*4,a.height*4),0);cx,cy=(xs.min()+xs.max()+1)/2,(ys.min()+ys.max()+1)/2
    q=Image.new('L',(a.width*4*Z,a.height*4*Z));d=ImageDraw.Draw(q);k=4*Z;R=8.0
    for g in(0,180):
        d.arc([(cx-R)*k,(cy-R)*k,(cx+R)*k,(cy+R)*k],g+200,g+322,fill=255,width=round(3.1*k))
        an=math.radians(g+325);r=R-1.55;px,py=cx+r*math.cos(an),cy+r*math.sin(an);t=an+math.pi/2;P=lambda u,v:((px+u*math.cos(t)-v*math.sin(t))*k,(py+u*math.sin(t)+v*math.cos(t))*k);d.polygon([P(-.4,-4.1),P(-.4,4.1),P(4.9,0)],fill=255)
    f.alpha_composite(bina(q,col));L.append(f)
guarda('spr_nm_refresh',L)
# cajas de la ficha
import glob
p=(glob.glob('ui/spr_nm_card_expand/0.png')+glob.glob('fo/spr_nm_card_expand/0.png'))
if p:
    im=Image.open(p[0]).convert('RGBA');A=np.asarray(im).copy();c=np.array((255,243,211));m=np.abs(A[...,:3].astype(int)-c).max(-1)<6;m&=A[...,3]>200;H,W=m.shape;s=W/252;r=round(2.5*s);bg=A[round(8*s),round(20*s)].copy();print('ficha',im.size,bg,m.sum())
    lab=np.zeros((H,W),bool)
    ys=np.nonzero(m.sum(1)>10)[0]
    vis=m.copy()
    while vis.any():
        y,x=np.argwhere(vis)[0];x1=x
        while x1+1<W and m[y,x1+1]:x1+=1
        y1=y
        while y1+1<H and m[y1+1,x]:y1+=1
        print('caja',x/s,y/s,x1/s,y1/s);vis[y:y1+1,x:x1+1]=False
        if x1-x<4*r or y1-y<4*r:continue
        for (cx,sx,ex) in((x,1,x+r),(x1,-1,x1-r)):
            for (cy,sy,ey) in((y,1,y+r),(y1,-1,y1-r)):
                for i in range(r):
                    for j in range(r):
                        if (r-i-.5)**2+(r-j-.5)**2>r*r:A[cy+sy*j,cx+sx*i]=bg
    guarda('spr_nm_card_expand',[Image.fromarray(A)])
o=Image.new('RGB',(1180,760),(0,152,130));x=5
for n in('spr_nm_ministar/0','spr_nm_ministar/1','spr_nm_minikaizo/0','spr_nm_minikaizo/1','spr_nm_refresh/0','spr_nm_refresh/1'):
    a=Image.open(f'ui/{n}.png');a=a.resize((a.width*(3 if a.width<100 else 1),a.height*(3 if a.width<100 else 1)),0);o.paste(a,(x,5),a);x+=a.width+20
if p:a=Image.open('ui/spr_nm_card_expand/0.png');o.paste(a.resize((1008,668)),(5,160),a.resize((1008,668)))
o.save('v7/mini.png')
