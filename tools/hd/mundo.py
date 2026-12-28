# Lo que faltaba en Niveles Mundiales: planetas, robot, fondo, título, pestañas, iconos y carteles. Después de menus.py
exec(open('menus.py',encoding='utf8').read().split("\nif __name__=='__main__'")[0])
import math
S=8   # se dibuja a 8x y se queda a 4 por píxel, con el borde a píxel fino
def lienzo(w,h):q=Image.new('L',(w*4*S,h*4*S));return q,ImageDraw.Draw(q)
def corta(q):return q.resize((q.width//S,q.height//S),Image.BOX).point(lambda v:255 if v>127 else 0)
def pinta(im,m,c):q=Image.new('RGBA',m.size,tuple(c[:3])+(255,));im.paste(q,(0,0),m)
def corazon(d,x,y,w,h,f=255):
    k=4*S;P=[]
    for i in range(80):
        t=i/80*2*math.pi;a=16*math.sin(t)**3;b=13*math.cos(t)-5*math.cos(2*t)-2*math.cos(3*t)-math.cos(4*t);P.append(((x+w*(a+16)/32)*k,(y+h*(12-b)/29)*k))
    d.polygon(P,fill=f)
def E(d,x,y,r,f=255,ry=None):k=4*S;ry=ry or r;d.ellipse([(x-r)*k,(y-ry)*k,(x+r)*k,(y+ry)*k],fill=f)
def Pq(d,P,f=255):d.polygon([(x*4*S,y*4*S) for x,y in P],fill=f)
def Rr(d,x0,y0,x1,y1,r,f=255):k=4*S;d.rounded_rectangle([x0*k,y0*k,x1*k-1,y1*k-1],r*k,fill=f)
def Ln(d,P,w,f=255):d.line([(x*4*S,y*4*S) for x,y in P],fill=f,width=round(w*4*S),joint='curve')
def iconos():
    F=fr('spr_nm_icons');L=[]
    for i,a in enumerate(F):
        A=np.asarray(a);u,n=np.unique(A[A[...,3]>200],axis=0,return_counts=True);col=u[n.argmax()];b=a.getbbox();q,d=lienzo(a.width,a.height);x0,y0,x1,y1=b;w,h=x1-x0,y1-y0;cx,cy=(x0+x1)/2,(y0+y1)/2;o=Image.new('RGBA',(a.width*4,a.height*4));ok=True
        if i in(0,6,9,10):
            corazon(d,x0,y0,w,h)
            if i in(6,10):Ln(d,[(cx+.2,y0),(cx-.8,y0+h*.36),(cx+.9,y0+h*.56),(cx-.1,y1)],.8,0)
        elif i==4:E(d,cx,cy,w/2);E(d,cx,cy,w/2-1.1,0);Ln(d,[(cx,cy-w*.27),(cx,cy+.2),(cx+w*.24,cy+.2)],.95)
        elif i==5:Rr(d,x0+1.4,y0,x0+2.4,y1,.3);Pq(d,[(x0+2.2,y0+.1),(x1,y0+h*.42),(x0+2.2,y0+h*.7)]);Rr(d,x0,y1-1,x0+3.9,y1,.4)
        elif i==8:
            Pq(d,[(cx+(w/2 if j%2==0 else w*.27)*math.sin(j*math.pi/5)*1.04,cy+.25-(h/2 if j%2==0 else h*.27)*math.cos(j*math.pi/5)*1.06) for j in range(10)])
        else:ok=False
        if ok:pinta(o,corta(q),col);L.append(o)
        else:L.append(e4(a))
    guarda('spr_nm_icons',L)
def planeta(s,anillo=False):
    a=fr(s)[0];im=e4(a);A=np.array(im)
    if anillo:guarda(s,[im]);return
    guarda(s,[redondo(im,.86) if False else im])
if __name__=='__main__':
    iconos();he=['spr_nm_icons']
    L=[]
    for a,t in zip(fr('spr_nm_title'),('Niveles Mundiales','Course World','Níveis Mundiais','Livelli dal Mondo','全球关卡','Вселенная Уровней')):
        c=a.getbbox();q=Image.new('RGBA',(a.width*4,a.height*4));col=np.asarray(a)[np.asarray(a)[...,3]>200].max(0)[:3];texto(q,t,(c[0]+c[2])/2,a.height/2,8.6,[int(v) for v in col],c[2]-c[0]+3,700);L.append(q)
    guarda('spr_nm_title',L);he.append('spr_nm_title')
    for s in('spr_nm_planet_1','spr_nm_planet_2','spr_nm_planet_3','spr_nm_robot','bg_super_experto','bg_nivelesmundiales','spr_nm_pest','spr_user_icon','spr_pausa_icons','spr_nm_carita','spr_nm_fantasma','spr_nm_mauricio','spr_pausa_line','spr_nm_card_image_fade'):
        guarda(s,[e4(a) for a in fr(s)]);he.append(s)
    for s in('spr_nm_tabs','spr_nm_tabs_small','spr_expand_bg','spr_lb_card'):guarda(s,[panel(a) for a in fr(s)]);he.append(s)
    guarda('spr_nm_planet_3',[redondo(Image.open('ui/spr_nm_planet_3/0.png'),.9)])
    # botones grandes: el icono blanco va al doble de tamaño en el dibujo; se dibuja fino sobre el fondo ya hecho
    L=[]
    for i,a in enumerate(fr('spr_nm_buttons_big')):
        A=np.asarray(a).copy();f=np.array(Image.open('fo/spr_nm_buttons_big/%d.png'%i).convert('RGBA'));m=(A[...,:3].min(2)>200)&(A[...,3]>200)
        if not m.any():L.append(Image.fromarray(f));continue
        base=A[5,40];k=f.shape[0]//A.shape[0];g=np.repeat(np.repeat(m,k,0),k,1);f[g]=base
        n=int(''.join('1' for _ in ''),2) if False else 2;ys,xs=np.nonzero(m);oy,ox=ys.min()%2,xs.min()%2
        z=np.zeros((A.shape[0]//2,A.shape[1]//2),bool);z2=m[oy:oy+2*z.shape[0]:2,ox:ox+2*z.shape[1]:2];z[:z2.shape[0],:z2.shape[1]]=z2
        q=np.zeros(z.shape+(4,),np.uint8);q[z]=255;q=e4(Image.fromarray(q)).resize((a.width*k*1,a.height*k*1),0) if k!=2 else e4(Image.fromarray(q));o=Image.fromarray(f);o.alpha_composite(q.crop((0,0,o.width-ox*k,o.height-oy*k)),(ox*k,oy*k));
        if i<3:   # castillo, gorra con la M y jugadores en red: dibujados de nuevo
            f[g]=base;B=tuple(int(v) for v in base[:3]);W=(255,255,255);Z=4;h=Image.fromarray(f).resize((o.width*Z,o.height*Z),0);d=ImageDraw.Draw(h);r=lambda x0,y0,x1,y1,c=W,q=0:d.rounded_rectangle([x0*Z,y0*Z,x1*Z-1,y1*Z-1],q*Z,fill=c);e=lambda x,y,a,b,c=W:d.ellipse([(x-a)*Z,(y-b)*Z,(x+a)*Z,(y+b)*Z],fill=c)
            if i==0:
                r(240,28,272,50);[r(x,22,x+8,30) for x in(240,252,264)];r(232,46,280,68);[r(x,40,x+8,48) for x in(232,244,260,272)];r(249,54,263,68,B);e(256,55,7,7,B);[(r(x,34,x+4,42,B)) for x in(247,261)]
            elif i==1:
                d.pieslice([232*Z,30*Z,280*Z,86*Z],180,360,fill=W);r(228,57,284,66,W,4);e(256,47,12,11,B);d.line([(v*Z,w*Z) for v,w in((249.5,53),(251,42),(256,49),(261,42),(262.5,53))],fill=W,width=3*Z,joint='curve')
            else:
                for x in(169,205,307,343):e(x,48,13,13);e(x,48,9.5,9.5,B);r(x-6,59,x+6,68,W,2);r(x-2.5,58,x+2.5,68,B);[e(x+u,47,2,2.6) for u in(-4,4)]
                r(232,24,280,56,W,5);r(236,28,276,52,B,2);r(251,56,261,63);r(240,62,272,68,W,3)
            q=np.array(h.resize(o.size,Image.BOX));b=np.array(base[:3]).astype(int);t=np.abs(q[...,:3].astype(int)-b).sum(-1)>np.abs(255-b).sum()/2;zona=np.zeros(t.shape,bool);zona[18:70,150:362]=1;q[...,:3]=np.where((t&zona)[...,None],255,np.asarray(f)[...,:3]);q[...,3]=f[...,3];o=Image.fromarray(q)
        L.append(o)
    guarda('spr_nm_buttons_big',L);he.append('spr_nm_buttons_big')
    # lupa con ID
    a=fr('spr_nm_lupa_id')[0];A=np.asarray(a);col=A[A[...,3]>200][0];q,d=lienzo(26,15);E(d,6.6,6.5,6.5);E(d,6.6,6.5,5.1,0);Ln(d,[(11,11),(14.2,14.2)],1.7);im=Image.new('RGBA',(104,60));pinta(im,corta(q),col)
    m=(A[...,3]>100);m[:,:17]=0;ys,xs=np.nonzero(m);texto(im,'ID',(xs.min()+xs.max()+1)/2,(ys.min()+ys.max()+1)/2,ys.max()-ys.min()+1,[int(v) for v in col[:3]],xs.max()-xs.min()+2,600);guarda('spr_nm_lupa_id',[im]);he.append('spr_nm_lupa_id')
    guarda('spr_carteles_small',[Image.open('ui/spr_carteles/%d.png'%i).convert('RGBA').resize((100,52),Image.LANCZOS) for i in (0,1,2,3,5,6)]);he.append('spr_carteles_small')
    o=Image.new('RGB',(1900,1700),(60,90,140));x=y=h=0
    for s in he:
        fs=sorted(os.listdir('ui/'+s),key=lambda f:int(f[:-4]))
        for f in fs[:14]:
            q=Image.open('ui/%s/%s'%(s,f)).convert('RGBA');z=2 if q.width<110 else 1
            if q.width>600:q=q.resize((q.width//3,q.height//3),0)
            q=q.resize((q.width*z,q.height*z),0)
            if x+q.width>1900:x=0;y+=h+4;h=0
            o.paste(q,(x,y),q);x+=q.width+5;h=max(h,q.height)
    o.save('v7/nm3.png')
