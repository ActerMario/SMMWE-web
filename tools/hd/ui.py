# Interfaz del editor en HD: iconos exactos del vídeo de Héctor (vid.py) sobre nuestros botones, apariencias y entornos de
# SMMWE2 en nuestra forma cuadrada, cursor oficial y el resto a píxel fino. ui/<sprite>/<i>.png
import sys,glob
sys.argv=['x']
exec(open('formas.py',encoding='utf8').read().split("if __name__=='__main__'")[0])
import logos,vid,shutil,json
U='ui/';shutil.rmtree(U,ignore_errors=True)
G=np.median(np.stack([vid.F[t] for t in(453,478,533)]),0).astype(np.uint8)
def saca(n,G=G,b=None,un=40,mn=3):
    x,y,w,h=vid.caja(G,*(b or vid.B[n]));cw,ch=round(w/2.5),round(h/2.5);_,_,_,C=vid.fase(G,x,y,cw,ch);C=C.astype(int)
    C[C.min(2)>232]=255;C[C.max(2)<40]=0
    P=np.pad(C,((1,1),(1,1),(0,0)),mode='edge');n4=sum((np.abs(P[1+a:P.shape[0]-1+a,1+c:P.shape[1]-1+c]-C).max(2)<18).astype(int) for a,c in((0,1),(1,0),(0,-1),(-1,0)))
    pal=[];
    for c in C[n4>=2]:
        for q in pal:
            if np.abs(np.median(q[:40],0)-c).max()<un:q.append(c);break
        else:pal.append([c])
    pal=np.array([np.median(q,0) for q in pal if len(q)>=mn]+[(255,255,255),(0,0,0)]);k=np.abs(C[:,:,None]-pal[None,None]).sum(3).argmin(2)
    return pal[k].astype(np.uint8)
def hueco(C):   # lo blanco de fuera del dibujo, transparente
    w=(C==255).all(2).astype(np.uint8);w=np.pad(w,1,constant_values=1);m=np.zeros((w.shape[0]+2,w.shape[1]+2),np.uint8);cv2.floodFill(w,m,(0,0),2);a=np.where(w[1:-1,1:-1]==2,0,255)
    im=Image.fromarray(np.dstack([C,a]).astype(np.uint8));return im
def limpio(C,mar=3,red=0):   # solo el dibujo de dentro del botón
    C=C.copy();h,w=C.shape[:2];Y,X=np.mgrid[:h,:w];r=mar+5
    if red:C[np.hypot(X-w/2+.5,Y-h/2+.5)>min(w,h)/2-2.2]=255
    d=np.hypot(np.maximum(np.abs(X-w/2+.5)-(w/2-r),0),np.maximum(np.abs(Y-h/2+.5)-(h/2-r),0));C[d>5]=255;return hueco(C)
def epx(a):
    A=np.array(a);A[A[...,3]==0]=0;h,w=A.shape[:2];Uq,L=np.unique(A.reshape(-1,4),axis=0,return_inverse=True);L=L.reshape(h,w)
    P1=np.pad(L,1,mode='edge');a1,b1,c1,d1=P1[:-2,1:-1],P1[1:-1,2:],P1[1:-1,:-2],P1[2:,1:-1];o=np.repeat(np.repeat(L,2,0),2,1)
    o[::2,::2]=np.where((c1==a1)&(c1!=d1)&(a1!=b1),a1,L);o[::2,1::2]=np.where((a1==b1)&(a1!=c1)&(b1!=d1),b1,L);o[1::2,::2]=np.where((d1==c1)&(d1!=b1)&(c1!=a1),c1,L);o[1::2,1::2]=np.where((b1==d1)&(b1!=a1)&(d1!=c1),d1,L)
    return Image.fromarray(np.array(Uq[o],np.uint8))
def g(s,L):
    os.makedirs(U+s,exist_ok=True)
    for i,f in enumerate(L):f.save(U+s+'/%d.png'%i)
def fondo(a,liso=True):   # nuestro botón, redondeado, sin el dibujo
    A=np.array(a)
    if liso:A[(A[...,3]>200)]=(255,255,255,255)
    b=plano(Image.fromarray(A),'',1);return baja(b) if b is not None else Image.fromarray(np.repeat(np.repeat(A,2,0),2,1))
def redondo(w,h,d,x,y):   # botón redondo con su sombra
    X,Y=malla(w,h);O=np.zeros((h*Q,w*Q,4),np.uint8);r=d/2;O[np.hypot(X-x-r,Y-y-r-1)<=r]=(0,0,0,60);O[np.hypot(X-x-r,Y-y-r)<=r]=255;return baja(O)
def con(b,ic,x,y): b=b.copy();b.alpha_composite(ic,(x,y));return b
def ojos(ic,k,dy=0,dx=0):   # mueve las pupilas (lo negro suelto dentro de lo blanco del ojo)
    A=np.array(ic);x0,y0,x1,y1=k;R=A[y0:y1,x0:x1].copy();n=(R[...,:3].max(2)<60)&(R[...,3]>0);N,l,st,_=cv2.connectedComponentsWithStats(n.astype(np.uint8),connectivity=4);O=R.copy();mv=np.zeros_like(n)
    for i in range(1,N):
        if st[i,4]<=16 and st[i,0]>0 and st[i,0]+st[i,2]<R.shape[1] and st[i,1]>0 and st[i,1]+st[i,3]<R.shape[0]:mv|=l==i
    O[mv]=255;ys,xs=np.nonzero(mv)
    for y,x in zip(ys,xs):
        if 0<=y+dy<R.shape[0] and 0<=x+dx<R.shape[1]:O[y+dy,x+dx]=(0,0,0,255)
    A[y0:y1,x0:x1]=O;return Image.fromarray(A)
# --- botones del vídeo
dog=limpio(saca('dog'));F=ours('spr_dog');B0=fondo(F[0]);g('spr_dog',[con(B0,dog,0,0),con(B0,ojos(dog,(10,12,28,23),-3),0,0)])
rob=limpio(saca('robot'));bb=rob.getbbox();rob=rob.crop(bb);F=ours('spr_robot');b1=F[0].getbbox();L=[]
def rfr(ab):
    im=Image.new('RGBA',(40,52));y=b1[3]*2-rob.height;x=round((b1[0]+b1[2])-rob.width/2)
    if not ab:im.paste(rob,(x,y));return im
    A=np.array(rob);roj=[j for j in range(A.shape[0]) if ((A[j,:,0]>140)&(A[j,:,2]<110)&(A[j,:,3]>0)).sum()>15];m=(roj[0]+roj[-1]+1)//2
    im.paste(rob.crop((0,m,rob.width,rob.height)),(x,y+m));im.paste(rob.crop((0,0,rob.width,m)),(x,y-2));az=tuple(int(v) for v in A[roj[-1]+2,A.shape[1]//2]);cx=[i for i in range(A.shape[1]) if A[roj[0],i,3] and A[roj[0],i,0]>140];ImageDraw.Draw(im).rectangle([x+cx[0],y+m-2,x+cx[-1],y+m-1],fill=az);return im
g('spr_robot',[rfr(0),rfr(1)])
cl=limpio(saca('clean'),red=1);B0=redondo(21,26,21,0,3);g('spr_clean',[con(B0,cl,0,6),con(B0,ojos(cl,(12,4,30,16),0,-1),0,6)])
bl=limpio(saca('bloque'),red=1);B0=redondo(25,27,23,1,2);b2=ojos(bl,(16,7,36,19),2,0);g('spr_card_block_blocks',[con(B0,bl,2,4),con(B0,b2,2,4)])
cam=limpio(saca('auto'));F=ours('spr_panel_autoscroll');im=Image.new('RGBA',(38,40));im.alpha_composite(cam.crop((0,0,min(38,cam.width),min(40,cam.height))));g('spr_panel_autoscroll',[im]+[epx(a) for a in F[1:]])
def barra(s,n,b):   # tarjeta larga: 0 con fondo y 1 sin él
    ic=limpio(saca(n));
    if n=='time':ic=ic.crop((0,0,33,ic.height))
    F=ours(s);v=Image.new('RGBA',(84,44));v.alpha_composite(ic.crop((0,0,min(84,ic.width),min(44,ic.height))));g(s,[con(fondo(F[0]),v,0,0),v])
barra('spr_panel_time','time',0);barra('spr_panel_checkpoint','check',0)
so=limpio(saca('sonido'),red=1);A=np.array(so)
# restos sueltos de la compresión del vídeo, fuera; y el botón, redondo como en él
_n,_l,_st,_=cv2.connectedComponentsWithStats((A[...,3]>0).astype(np.uint8),connectivity=8)
for _k in range(1,_n):
    if _st[_k,4]<6:A[_l==_k]=0
_n=(A[...,:3].max(2)<70)&(A[...,3]>0);A[~_n]=0;A[_n,:3]=0   # la nota, en negro puro; las ondas, dibujadas limpias
_w=np.zeros((A.shape[0]*8,A.shape[1]*8),bool);_Y,_X=(np.mgrid[:_w.shape[0],:_w.shape[1]]+.5)/8;_r=np.hypot(_X-17.2,_Y-18);_an=np.abs(np.arctan2(_Y-18,_X-17.2))
_w|=(_r>4.1)&(_r<6.1)&(_an<.85);_w|=(_r>7.9)&(_r<10.2)&(_an<.8);_w=_w.reshape(A.shape[0],8,A.shape[1],8).mean((1,3))>.5;A[_w]=(250,72,84,255)
so=Image.fromarray(A);B0=redondo(19,20,18.5,.25,0);no=A.copy();rj=(A[...,0]>180)&(A[...,1]<200)&(A[...,3]>0);no[rj]=0;m=no[...,3]>0;no[m]=(112,120,128,255)
bs=Image.fromarray(no).getbbox();ng=Image.fromarray(no).crop(bs)
g('spr_card_multiplayer',[con(B0,so,0,0),con(B0,ng,19-ng.width//2,18-ng.height//2)])
tr=limpio(saca('trail'));F=ours('spr_button_trail');B0=fondo(F[0]);t2=epx(F[1]);z=np.array(t2);y0=np.array(B0);z[:3]=y0[:3];z[33:]=y0[33:];z[:,:2]=y0[:,:2];z[:,-1:]=y0[:,-1:];g('spr_button_trail',[con(B0,tr,0,0),Image.fromarray(z)])
co=limpio(saca('rocket'),4);co=co.crop(co.getbbox())
def cohete(a):   # el cohete nuevo donde estaba el viejo, y su llama a píxel fino
    A=np.array(a);p=(np.abs(A[...,:3].astype(int)-(250,87,104)).max(2)<30)&(A[...,3]>0);ys,xs=np.nonzero(p);t=ys.min();e=epx(a);ll=np.array(e);f=(ll[...,0]>200)&(np.abs(ll[...,:3].astype(int)-(250,87,104)).max(2)>30)&(ll[...,3]>0);f[:(t+13)*2]=0;ll[~f]=0
    az=A[...,3]>0;cx=(xs.min()+xs.max()+1);im=Image.fromarray(ll);im.alpha_composite(co,(int(cx-co.width/2),max(0,(t+13)*2-co.height)));return im
for s in('spr_rocket','spr_rocket_go'):g(s,[cohete(a) for a in ours(s)])
# --- apariencias: logos del vídeo (cuadrados) y el de NSMBU de SMMWE2
def logo(t):
    G=vid.F[t];_,_,_,C=min((vid.fase(G,30+0,205+dy,78,37) for dy in(0,)),key=lambda r:r[0]);return C
json.dump({},open('ui_ok.json','w'))
F=ours('spr_carteles');VE2='D:/Neizan/SMMWE2/recursos_vene/sprites/';L=[]
def marco(a):   # nuestro cartel vacío (forma)
    A=np.array(a);return Image.fromarray(np.repeat(np.repeat(np.where(A[...,3:]>0,255,0).astype(np.uint8),2,0),2,1)[...,0])
for i,a in enumerate(F):
    lg={0:0,1:1,2:2,3:3,5:4,6:9}.get(i)
    if lg is not None:
        m=marco(a);m=m.resize((m.width*2,m.height*2),0);im=(logos.newer(*m.size) if lg==9 else logos.logo(lg,*m.size)).convert('RGBA');im.putalpha(m);L.append(im)
    else:e=epx(a);L.append(epx(e))
g('spr_carteles',L)
# --- entornos de SMMWE2: se rellenan las esquinas redondas y se les pone nuestra forma
def cuadra(v,m,col=0):
    A=np.array(v.convert('RGBA'))
    if col:A=A.transpose(1,0,2).copy()
    h,w=A.shape[:2]
    for y in range(h):
        o=np.nonzero(A[y,:,3]>250)[0]
        if len(o):A[y,:o[0]+1]=A[y,min(o[0]+1,w-1)];A[y,o[-1]:]=A[y,o[-1]-1]
    if col:A=A.transpose(1,0,2).copy()
    im=Image.fromarray(A);im.putalpha(m);return im
F=ours('spr_cards_entorno');g('spr_cards_entorno',[cuadra(Image.open(VE2+'spr_ED_theme_button/%d.png'%i),marco(a)) if i<14 and marco(a).size==(74,38) else epx(a) for i,a in enumerate(F)])
OR=[0,1,2,3,4,5,6,7,8,9,10,11,13,12]
F=ours('spr_card_bgs');L=[]
for i,a in enumerate(F):
    if i<14:   # el dibujo redondo de SMMWE2 con las esquinas rellenas: cielo arriba y lo que toque abajo
        v=Image.open(VE2+'spr_ED_theme/%d.png'%OR[i]).convert('RGBA');e=np.array(cuadra(v,marco(a)));A=np.array(v)
        if i in(0,5,9,11):
            t=A[...,3]<=250;t[17:]=0;t2=t.copy();t2[1:]|=t[:-1];t2[:,1:]|=t[:,:-1];t2[:,:-1]|=t[:,1:];t2[17:]=0
            c=[tuple(A[y,x,:3]) for y in range(2,14) for x in range(6,28) if A[y,x,3]>250 and int(A[y,x,2])>200 and int(A[y,x,0])<210];e[t2,:3]=max(set(c),key=c.count)
        L.append(Image.fromarray(e))
    else:L.append(epx(a))
g('spr_card_bgs',L)
# --- cursor
for s,c in(('mario',None),('luigi',1),('toad',1),('toadette',1)):
    F=ours('spr_cursor_'+s);r=[tuple(p[1][:3]) for p in sorted(F[0].getcolors(999),reverse=True) if p[1][3]==255 and max(p[1][:3])-min(p[1][:3])>80][0];L=[]
    for i,a in enumerate(F):
        v=np.array(Image.open(VE2+'spr_cursor_mario/%d.png'%i).convert('RGBA'));A=v.astype(int);sat=A[...,0]-A[...,1:3].max(2);ro=(sat>40)&(A[...,3]>0)
        k=np.clip(sat[ro]/230,0,1)[:,None];v[ro,:3]=np.where(k>.5,r,(0,0,0));al=v[...,3];v[al<110]=0;v[al>=110,3]=255
        gr=(~ro)&(v[...,3]>0);lu=v[gr,:3].mean(1);v[gr,:3]=np.where(lu>215,255,np.where(lu>150,190,np.where(lu>75,110,0)))[:,None]
        u=Image.fromarray(v);so=np.zeros_like(v);so[...,3]=np.where(v[...,3]>0,70,0);so=Image.fromarray(so);W,H=a.width*2,a.height*2;im=Image.new('RGBA',(W,H));im.paste(so.crop((0,0,W-4,H-4)),(4,4));im.alpha_composite(u.crop((0,0,W,H)))
        if i==0:
            e=np.repeat(np.repeat(np.array(a),2,0),2,1);cr=(e[...,3]>0)&(e[...,3]<200);cr[14:]=0;cr[:,20:]=0;q=np.array(im);lib=cr&(q[...,3]<200);q[lib]=e[lib]
            q2=q.copy();im=Image.fromarray(q2)
        L.append(im)
    g('spr_cursor_'+s,L)
# --- a píxel fino, con el botón redondeado
F=ours('spr_card_bout')
for s in 'spr_card_bout spr_card_bout_purple_anim spr_card_bout_water_anim spr_card_bout_lava_anim spr_button_meteoritos_active_1 spr_card_block_sounds spr_cond_iconspanel spr_carro_boton spr_carro_s spr_carro_g spr_carro_g_sel spr_carro_zona spr_carro_flecha spr_carro_flecha_h spr_carro_flecha_v spr_carro_p spr_carro_p2 spr_carro_p2_sel spr_carro_pulgar spr_carro_capas spr_carro_panel spr_carro_panel_v spr_rocket_counter spr_cursor_inv spr_marker_event spr_expand_panels spr_expand_panels_left spr_expand_panels_top spr_expand_panels_big spr_expand_panels_left_big spr_expand_panels_top_big spr_cards_sounds spr_cards_entorno_bg spr_cartels_bg spr_panel_left spr_panel_right spr_smoke spr_numbers_time_white spr_numbers_lives spr_timehud spr_cond_hud spr_load_image spr_cursor_clean'.split():
    try:F=ours(s)
    except Exception as e:print('sin',s);continue
    g(s,[epx(a) for a in F])
# meteoro y barco apagados: la forma del vídeo
im=[];
