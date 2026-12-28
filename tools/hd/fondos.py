# fondos, tarjetas y paneles del editor con las medidas de la 5.0.0: esquinas redondas de verdad y bordes de un píxel fino
import sys,glob,os
sys.argv=['x'];exec(open('falt.py',encoding='utf8').read().split("if __name__")[0])
import numpy as np,cv2
def cerca(S):   # para cada píxel, el más próximo de fuera de S
    P=np.pad(S,1);_,l=cv2.distanceTransformWithLabels(P.astype(np.uint8),cv2.DIST_L2,5,labelType=cv2.DIST_LABEL_PIXEL);z=np.argwhere(~P);T=np.zeros(l.max()+1,int);T[l[~P]]=np.arange(len(z));q=z[T[l]][1:-1,1:-1]-1;return q
def dobla(a):return np.repeat(np.repeat(np.asarray(a),2,0),2,1).astype(int)
def dif(A,c,t=10):return np.abs(A-np.array(c)).max(2)<=t
def afina(a,E):   # rayas de 1 píxel entre dos zonas: se queda la mitad de fuera
    A=np.pad(np.asarray(a).astype(int),((1,1),(1,1),(0,0)));O=np.pad(E,((2,2),(2,2),(0,0)))
    ig=lambda p,q:np.abs(p-q).max(-1)<=10
    for ej in(0,1):
        B=A if ej==0 else A.transpose(1,0,2);R=O if ej==0 else O.transpose(1,0,2);H,W=B.shape[:2]
        for x in range(1,W-1):
            c=B[:,x];l=B[:,x-1];r=B[:,x+1];m=~ig(c,l)&~ig(c,r)&(c[:,3]>0)
            # solo tramos largos (rayas, no letras ni esquinas)
            n,lb,st,_=cv2.connectedComponentsWithStats(m.astype(np.uint8)[:,None],connectivity=8)
            for k in range(1,n):
                if st[k,3]<14:continue
                y0,y1=st[k,1],st[k,1]+st[k,3];La,Ra=l[y0:y1,3].mean(),r[y0:y1,3].mean();fuera_izq=La<Ra-8 if abs(La-Ra)>8 else x<W/2
                fx=2*x+1 if fuera_izq else 2*x;v=B[y0:y1,x+1] if fuera_izq else B[y0:y1,x-1]
                R[2*y0:2*y1,fx]=np.repeat(v,2,0)
    return O[2:-2,2:-2]
def redondea(E,S,rm=7.,mn=14):   # S: máscara fina de una pieza maciza; cada esquina con escalón pasa a arco
    n,l,st,_=cv2.connectedComponentsWithStats(S.astype(np.uint8),connectivity=4);O=E.copy();quita=np.zeros_like(S)
    for k in range(1,n):
        x,y,w,h,ar=st[k]
        if w<mn or h<mn or ar<.8*w*h:continue
        C=l[y:y+h,x:x+w]==k
        for fy in(0,1):
            for fx in(0,1):
                Q=C[::-1] if fy else C;Q=Q[:,::-1] if fx else Q;t=min(24,w//2,h//2);Q=Q[:t,:t]
                if Q[0,0]:continue
                Y,X=np.mgrid[:t,:t]+.5
                f=int(np.argmax(Q[0])) if Q[0].any() else t;f=max(f,int(np.argmax(Q[:,0])) if Q[:,0].any() else t)
                if f>9:continue
                r=max(rm,f+2.5);arc=(X<r)&(Y<r)&(np.hypot(X-r,Y-r)>r+.05)
                M=np.zeros((h,w),bool);V=M[::-1] if fy else M;V=V[:,::-1] if fx else V;V[:t,:t]=arc;quita[y:y+h,x:x+w]|=M&C
    if quita.any():
        q=cerca(S)[quita];d=(q[:,0]<0)|(q[:,1]<0)|(q[:,0]>=S.shape[0])|(q[:,1]>=S.shape[1]);v=E[q[:,0].clip(0,S.shape[0]-1),q[:,1].clip(0,S.shape[1]-1)];v[d]=0;O[quita]=v
    return O
def epx(a):
    A=np.array(a);A[A[...,3]==0]=0;h,w=A.shape[:2];Uq,L=np.unique(A.reshape(-1,4),axis=0,return_inverse=True);L=L.reshape(h,w)
    P1=np.pad(L,1,mode='edge');a1,b1,c1,d1=P1[:-2,1:-1],P1[1:-1,2:],P1[1:-1,:-2],P1[2:,1:-1];o=np.repeat(np.repeat(L,2,0),2,1)
    o[::2,::2]=np.where((c1==a1)&(c1!=d1)&(a1!=b1),a1,L);o[::2,1::2]=np.where((a1==b1)&(a1!=c1)&(b1!=d1),b1,L);o[1::2,::2]=np.where((d1==c1)&(d1!=b1)&(c1!=a1),c1,L);o[1::2,1::2]=np.where((b1==d1)&(b1!=a1)&(d1!=c1),d1,L)
    return Image.fromarray(np.array(Uq[o],np.uint8))
AM=(255,204,0,255)
def panel(a,rm=7.,fino=True,rn=None):
    A=np.asarray(a).astype(int);E=np.array(epx(a.convert('RGBA'))).astype(int);E=afina(a,E) if fino else E
    al=E[...,3];som=(al>0)&(al<150)&(E[...,:3].max(2)<70);tab=dif(E,AM,40);rojo=(np.abs(E[...,:3]-(90,14,16)).max(2)<24)&(al>200)
    capas=[tab,rojo&(al>200)]
    base=(al>0)&~som&~tab&~rojo
    for S in(al>0,base,tab,rojo):E=redondea(E,S,rm)
    # zonas lisas de dentro (el relleno separado de su borde)
    U,c=np.unique(E[(E[...,3]>0)].reshape(-1,4),axis=0,return_counts=True)
    for u in U[np.argsort(-c)[:5]]:
        S=dif(E,u,4)
        if S.sum()<200:continue
        S=cv2.morphologyEx(S.astype(np.uint8),cv2.MORPH_CLOSE,np.ones((3,3),np.uint8))>0 if 0 else S
        cn,_=cv2.findContours(S.astype(np.uint8),cv2.RETR_EXTERNAL,cv2.CHAIN_APPROX_NONE);F=np.zeros(S.shape,np.uint8);cv2.drawContours(F,cn,-1,1,-1);E=redondea(E,F>0,max(2.5,rm-2))
    return Image.fromarray(E.clip(0,255).astype(np.uint8))
L='spr_card_background spr_card_bg spr_card_item spr_card_top spr_cards_entorno_bg spr_cartels_bg spr_button_autoavance_bg spr_cronometro spr_panel_apariencia_anim spr_panel_autoavance_anim spr_panel_condiciones spr_panel_entorno_anim spr_panel_left spr_panel_right spr_banner spr_rocket_draw spr_tabs_bg_condiciones spr_carro_panel spr_carro_panel_v'.split()
if __name__=='__main__':
    import shutil
    for q in('spr_card_expand','spr_creator_part','spr_menu'):shutil.rmtree('ui/'+q,ignore_errors=True)
    for s in L:
        os.makedirs('ui/'+s,exist_ok=True)
        for i,a in enumerate(ours(s)):panel(a).save('ui/%s/%d.png'%(s,i))
    # la claqueta: marco de dentro a un píxel fino
    os.makedirs('ui/spr_creator_play',exist_ok=True)
    for i,a in enumerate(ours('spr_creator_play')):
        p='spr/spr_creator_play/%d.png'%i;E=np.array(Image.open(p).convert('RGBA') if i==0 and os.path.exists(p) else epx(a.convert('RGBA')));H,W=E.shape[:2]
        fo=E[int(H*.55),W//5].copy();M=np.zeros((H,W),bool);U,c=np.unique(E[int(H*.4):int(H*.8),:].reshape(-1,4),axis=0,return_counts=True)
        for u in U[np.argsort(-c)]:
            if u[3]==255 and 60<int(u[0])<130 and abs(int(u[2])-int(u[0]))<50:M=(E==u).all(2);break
        M[:int(H*.24)]=False;X=np.zeros_like(M);l=np.roll(M,1,1);r=np.roll(M,-1,1);u=np.roll(M,1,0);d=np.roll(M,-1,0)
        w=np.arange(W)<W*.45;h=(np.arange(H)<H*.6)[:,None];X=M&((w&l&~r)|(~w&r&~l)|(h&u&~d)|(~h&d&~u));E[X]=fo;Image.fromarray(E).save('ui/spr_creator_play/%d.png'%i)
    # los demás botones y las tarjetas, con la misma esquina
    for q,r in(('spr_dog',7),('spr_panel_time',7),('spr_panel_checkpoint',7),('spr_button_trail',7),('spr_cards_entorno',5),('spr_card_bgs',5),('spr_carteles',10)):
        for p in glob.glob('ui/'+q+'/*.png'):
            E=np.array(Image.open(p).convert('RGBA')).astype(int)
            if (E[...,3]>0).mean()<.6:continue
            so=(E[...,3]>0)&(E[...,3]<150);E=redondea(E,E[...,3]>0,r);E=redondea(E,(E[...,3]>=150),r);Image.fromarray(E.clip(0,255).astype(np.uint8)).save(p)
    for q in 'spr_change_night spr_btn_autoscroll_disabled spr_btn_autoscroll_slow spr_btn_autoscroll_medium spr_btn_autoscroll_fast spr_cond_icons spr_conditions_clear spr_cronometro_jump spr_move_ground3 spr_nm_player'.split():
        os.makedirs('ui/'+q,exist_ok=True)
        for i,a in enumerate(ours(q)):epx(a).save('ui/%s/%d.png'%(q,i))
    # la lengüeta de color de las tarjetas, redonda como en el vídeo
    for p in glob.glob('ui/spr_card_top/*.png'):
        E=np.array(Image.open(p));al=E[...,3]>0;ys,xs=np.nonzero(al);y0,x0,x1=ys.min(),xs.min(),xs.max();c=E[ys.max(),(x0+x1)//2].copy()
        for k,q in enumerate((5,3,2,1)):
            if y0+k<=ys.max():E[y0+k,x0:x1+1]=c;E[y0+k,x0:x0+q]=0;E[y0+k,x1+1-q:x1+1]=0
        Image.fromarray(E).save(p)
    im=Image.new('RGB',(1500,1500),(90,130,110));x=y=h=0
    for s,i in(('card_background',0),('card_bg',0),('card_item',0),('card_item',1),('card_top',0),('card_top',1),('card_top',2),('card_top',3),('rocket_draw',0),('cards_entorno_bg',1),('cartels_bg',0),('button_autoavance_bg',1),('cronometro',4),('panel_entorno_anim',4),('panel_condiciones',3),('panel_left',0),('panel_right',0),('tabs_bg_condiciones',0),('carro_panel',0),('carro_panel_v',0),('creator_play',0),('creator_play',1)):
        q=Image.open('ui/spr_%s/%d.png'%(s,i));q=q.crop(q.getbbox());q=q.crop((max(0,q.width-120),0,q.width,min(80,q.height)));q=q.resize((q.width*4,q.height*4),0)
        if x+q.width>1500:x=0;y+=h+8;h=0
        im.paste(q,(x,y),q);x+=q.width+8;h=max(h,q.height)
    im.crop((0,0,1500,min(1500,y+h+8))).save('v7/fon.png')
