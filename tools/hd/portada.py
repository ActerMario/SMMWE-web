# Portada de la 5.0.0 (vídeo 1 de Héctor, 1080p) pasada a su rejilla de medio píxel: fondo, logo y botones
exec(open('menus.py',encoding='utf8').read().split("\nif __name__=='__main__'")[0])
M=np.asarray(Image.open('tit/med.png').convert('RGB')).astype(float);K=16/3
def mues(x,y,w,h,A=M,k=K,ox=12,oy=6.75):   # zona del juego -> medios píxeles (media de los 4 puntos centrales de cada uno)
    X=((np.arange(w*2)+.5)/2+x-ox)*k-.5;Y=((np.arange(h*2)+.5)/2+y-oy)*k-.5
    def s(X,Y):
        X0=np.clip(np.floor(X).astype(int),0,A.shape[1]-2);Y0=np.clip(np.floor(Y).astype(int),0,A.shape[0]-2);fx=np.clip(X-X0,0,1)[None,:,None];fy=np.clip(Y-Y0,0,1)[:,None,None]
        return (A[Y0][:,X0]*(1-fx)+A[Y0][:,X0+1]*fx)*(1-fy)+(A[Y0+1][:,X0]*(1-fx)+A[Y0+1][:,X0+1]*fx)*fy
    return s(X,Y)
def baldosa():
    T=np.nan_to_num(np.load('tit/T.npy'));h,w=T.shape;b=None
    for fy in range(8):
        for fx in range(8):
            Y=(np.arange(138)*(h/138)+fy).astype(int)%h;X=(np.arange(95)*(w/95)+fx).astype(int)%w;t=T[Y][:,X];q=np.minimum(np.abs(t),np.abs(t-1)).clip(0,.5).mean()
            if b is None or q<b[0]:b=(q,fx,fy,t)
    return b
def x2(A):return Image.fromarray(A.astype('uint8')).resize((A.shape[1]*2,A.shape[0]*2),0)
def cerca(a,icono,forma):   # colores del dibujo viejo: fondo del botón + color del icono más cercano
    A=np.asarray(a);op=A[...,3]>0;bl=op&(A[...,:3].min(2)>225)&(A[...,3]>200)
    u,n=np.unique(A[op],axis=0,return_counts=True);f=u[n.argmax()] if len(u)>1 else u[0]
    if (~bl&op).any() and f[:3].min()>225 and f[3]>200 and len(u)>1:   # botón blanco (ajustes al pasar)
        ic=op&(A[...,:3].min(2)<200)
    else:
        v,n=np.unique(A[op&~bl],axis=0,return_counts=True)
        if len(v):f=v[n.argmax()]
        ic=bl
    o=np.zeros(icono.shape+(4,),int);o[forma]=f;P=np.argwhere(ic)
    for y,x in np.argwhere(icono):
        q=P[((P-((y-.5)/2,(x-.5)/2))**2).sum(1).argmin()];o[y,x]=A[q[0],q[1]]
    return o
def esquinas(w,h,cor):   # rectángulo de medio píxel con las esquinas del vídeo; cor=(si,sd,ii,id)
    m=np.ones((h,w),bool);E=(5,3,2,1,1)
    for j,n in enumerate(E):
        if cor[0]:m[j,:n]=0
        if cor[1]:m[j,w-n:]=0
        if cor[2]:m[h-1-j,:n]=0
        if cor[3]:m[h-1-j,w-n:]=0
    return m
def disco(n=32):
    y,x=np.mgrid[:n,:n]+.5;return np.hypot(x-n/2,y-n/2)<n/2-.2
if __name__=='__main__':
    # letras
    L=dict(M=(96,57,19,23),A=(119,57,15,23),R=(138,57,15,23),I=(157,57,4,23),O=(165,57,21,23),K=(237,57,15,23),E=(256,57,13,23))
    for sp in('spr_letters','spr_letters_white'):
        r=[]
        for a,k in zip(fr(sp),'MARIOKE'):
            x,y,w,h=L[k];m=mues(x,y,w,h).max(-1)>140;A=np.asarray(a);c=A[A[...,3]>127][0];o=np.zeros((a.height*2,a.width*2,4),int);o[:h*2,:w*2][m]=c;r.append(x2(o))
        guarda(sp,r)
    m=mues(96,36,66,17).max(-1)>140;r=[]
    for a in fr('spr_letters_super'):A=np.asarray(a);o=np.zeros((34,132,4),int);o[m]=A[A[...,3]>127][0];r.append(x2(o))
    guarda('spr_letters_super',r)
    # WORLD ENGINE
    s=mues(214,90-.3,74,14);r=[]
    bl=s.min(-1)>150;ro=(s[...,0]-s[...,1]>95);
    for a in fr('spr_we'):
        A=np.asarray(a);op=A[A[...,3]>0];cl,n=np.unique(op,axis=0,return_counts=True);print('we',cl.tolist(),n.tolist())
        o=np.zeros((28,148,4),int);W=[c for c in cl if int(c[0])-int(c[1])<90 and c[3]>200];Rj=[c for c in cl if int(c[0])-int(c[1])>90 and c[3]>200];F=[c for c in cl if c[3]<200]
        ys,xs=np.nonzero(bl);dentro=np.zeros_like(bl);dentro[ys.min()+1:ys.max(),xs.min()+1:xs.max()]=1
        if F:o[dentro]=F[0]
        if W:o[bl]=W[0]
        if Rj:o[ro]=Rj[0]
        r.append(x2(o))
    guarda('spr_we',r)
    # botones
    g=mues(123,135.25,24,24).min(-1)>150;g[:4]=0;g[-3:]=0;g[:,:3]=0;g[:,-3:]=0
    guarda('spr_btn_online',[x2(cerca(a,g,esquinas(48,48,(1,0,1,0)))) for a in fr('spr_btn_online')])
    guarda('spr_btn_invite',[x2(cerca(a,np.zeros((48,224),bool),esquinas(224,48,(0,1,0,1)))) for a in fr('spr_btn_invite')])
    ic={}
    for i,x in((0,308),(1,330),(2,352),(5,264)):ic[i]=mues(x+.1,180.8,16,16).min(-1)>150
    # Twitter y GitHub no salen en el vídeo: su símbolo de siempre, pasado a la misma rejilla
    S=Image.open('tit/svg/i.png').convert('L').point(lambda v:255-v)
    def sim(k,n):q=S.crop((480*k,0,480*k+480,480)).resize((n,n),Image.BOX);m=np.zeros((32,32),bool);d=(32-n)//2;m[d:d+n,d:d+n]=np.asarray(q)>127;return m
    ic[3]=sim(0,22);ic[4]=sim(1,24)
    c=np.zeros((32,32),bool);c[5,13:19]=1;c[6,12:20]=1;c[7,7:25]=1;c[8:10,6:26]=1;c[11:26,8:24]=1;c[25,8]=c[25,23]=0
    for x in(11,15,19):c[13:23,x:x+2]=0
    ic[6]=c
    for sp in('spr_social','spr_social_hover'):guarda(sp,[x2(cerca(a,ic[i],esquinas(32,32,(1,1,1,1)) if i==5 else disco())) for i,a in enumerate(fr(sp))])
    # fondo
    z=np.load('tit/d.npz');D,bg=z['D'],z['bg'];t=np.load('tit/bald.npy')>.5;amp=np.zeros(1080)
    for y in range(1080):
        v=D[y][~np.isnan(D[y])];amp[y]=np.percentile(v,92)
    def sua(v,n):p=np.pad(v,3*n,'edge');k=np.exp(-(np.arange(-3*n,3*n+1)/n)**2/2);return np.convolve(p,k/k.sum(),'valid')
    amp=sua(np.array([np.median(amp[max(0,y-30):y+31]) for y in range(1080)]),12);bg=sua(bg,8)
    yy=np.clip(((np.arange(432)+.5)/2-6.75)*K,0,1079).astype(int);Y,X=np.mgrid[:432,:768];mt=t[(Y-13)%138,(X-24)%95]
    v=bg[yy][:,None]+mt*amp[yy][:,None];o=np.dstack([v]*3+[np.full_like(v,255)]).round();guarda('bg_lg',[x2(o)])
    # ventana (iniciar sesión, nombre de usuario): el mismo dibujo, colocado como en el vídeo
    V=np.asarray(Image.open('rb/nu1.png').convert('RGB')).astype(float);e=1024/160 if 0 else 6.4;G=V[230:1070,460:1465].max(-1);
    G=np.where((G<75),G,np.nan);H=G-np.nanpercentile(G,25,axis=1)[:,None];b=None
    ys=np.arange(230,1070,3);xs=np.arange(460,1465,3);H=H[::3,::3];H=H[:len(ys),:len(xs)];ok=np.isfinite(H)
    for e in(6.40,6.42,6.44):
        for py in range(138):
            for px in range(95):
                q=t[(np.floor((ys-10)/e*2).astype(int)+py)%138][:,(np.floor((xs-445)/e*2).astype(int)+px)%95];c=np.corrcoef(q[ok],H[ok])[0,1]
                if b is None or c>b[0]:b=(c,e,px,py)
    print('ventana',b);_,_,px,py=b
    a=np.asarray(Image.open('v7/iname_liso.png').convert('RGBA').resize((768,432),0)).astype(float).copy();den=(a[...,3]>200)&(a[...,:3].max(-1)<80);ys,xs=np.nonzero(den);y0,x0,x1=ys.min(),xs.min(),xs.max();print('caja',y0,ys.max(),x0,x1)
    gr=np.zeros(432);am=np.zeros(432)
    for y in range(y0,ys.max()+1):v=a[y,x0:x1+1,0][den[y,x0:x1+1]];gr[y]=np.percentile(v,20);am[y]=np.percentile(v,97)-gr[y]
    am2=sua(np.array([am[max(0,y-20):y+21].max() for y in range(432)]),10);Y,X=np.mgrid[:432,:768];mv=t[(Y-y0+py)%138,(X-x0+px)%95]
    v=gr[:,None]+mv*am2[:,None]
    for c in range(3):a[...,c]=np.where(den,v,a[...,c])
    guarda('spr_iname_bg',[x2(a.round())])
    # vista previa
    p=Image.open('ui/bg_lg/0.png').convert('RGBA')
    def pg(s,i,x,y):q=Image.open(f'ui/{s}/{i}.png').convert('RGBA');p.alpha_composite(q,(int(x*4),int(y*4)))
    pg('spr_letters_super',0,96,36)
    for i,x in((0,96),(1,119),(2,138),(3,157),(4,165),(0,195),(1,218),(5,237),(6,256),(2,273)):pg('spr_letters',i,x,57)
    pg('spr_we',0,214,90);pg('spr_btn_online',0,123,138);pg('spr_btn_invite',0,149,138);pg('spr_social',5,352,15);pg('spr_social',6,16,185)
    for i,x in((4,264),(3,286),(0,308),(1,330),(2,352)):pg('spr_social',i,x,185)
    for i in range(7):pg('spr_social_hover',i,130+i*18,170)
    pg('spr_btn_online',1,60,138);pg('spr_letters_super',1,20,8);pg('spr_we',1,20,30);[pg('spr_letters_white',i,100+i*24,8) for i in range(7)];p.save('tit/previa.png')
