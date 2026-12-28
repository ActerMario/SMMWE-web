# Piezas del editor y Explorar sacadas de las fotos de la 5.0.0, a medio píxel del juego y sin suavizar
exec(open('tit/q5.py',encoding='utf8').read().split("\nif __name__=='__main__'")[0])
import glob
from collections import Counter
PF=[4,3,2,1]                        # esquinas de siempre a medio píxel
def forma(w,h,p=PF):
    m=np.ones((h,w),bool)
    for i,n in enumerate(p):
        m[i,:n]=0;m[i,w-n:]=0;m[h-1-i,:n]=0;m[h-1-i,w-n:]=0
    return m
def X(A):return Image.fromarray(A).resize((A.shape[1]*2,A.shape[0]*2),0)
azul=lambda x,y:~(((y<27)&(x<34)&(x>25))|((x>33)&(x<38)&(y<18))|((x>42)&(x<48)&(y<18))|((x>16)&(x<24)&(y>17))|((x>50)&(x<58)&(y>17)))
ZZ={2:([(136,255,255),NG,(226,66,54),(82,182,220),(250,236,20),(50,166,88)],.9,{3:azul}),
 3:([(255,218,0),(250,250,252),(26,26,32),(92,92,104),(30,146,206),(170,212,236),(196,198,208)],.55,{5:lambda x,y:~((x<31)&(y<18)|(x>60)),4:lambda x,y:~((x<31)&(y<18)|(x>60)),6:lambda x,y:(x<31)&(y<18)|(x>60),3:lambda x,y:(x<31)&(y<18)},{1:2,6:2,5:2})}
PA={5:[(24,144,255),(232,44,34),(20,170,60),(255,200,20),(120,196,240),(236,120,150),(255,240,190),(44,34,36),(28,60,140)],
 6:[(28,62,176),(20,48,150),(250,250,252),(168,172,184),(18,20,34),(222,40,40),(70,170,50),(40,110,40)]}
def km2(m,Sx,w,no,borde=None,cierra=True):                    # como km pero con colores prohibidos por zonas
    p=np.pad(m,((1,1),(1,1),(0,0)),'edge');b=(p[:-2,1:-1]+p[2:,1:-1]+p[1:-1,:-2]+p[1:-1,2:])/4;q=(m+w*(m-b)).clip(0,255)
    C=np.array(Sx,float);W=np.array([.35,.5,.25])**.5;D=(((q[:,:,None]-C)*W)**2).sum(-1);yy,xx=np.mgrid[:m.shape[0],:m.shape[1]]
    for c,f in no.items():D[f(xx,yy),c]=1e9
    D[:4,:,0]=D[40:,:,0]=-1;D[:,:4,0]=D[:,80:,0]=-1;I=D.argmin(-1)
    if cierra and (I==0).sum()>800:               # el fondo solo por fuera: nada de fondo dentro de una letra clara
        F=I==0;V=np.zeros_like(F);V[0]=F[0];V[-1]=F[-1];V[:,0]=F[:,0];V[:,-1]=F[:,-1]
        for _ in range(140):
            N=V.copy();N[1:]|=V[:-1];N[:-1]|=V[1:];N[:,1:]|=V[:,:-1];N[:,:-1]|=V[:,1:];N&=F
            if (N==V).all():break
            V=N
        E=D.copy();E[...,0]=1e9;J=E.argmin(-1);I=np.where(F&~V,J,I)
        if borde:                      # el contorno del logo es oscuro
            T=np.zeros_like(F);T[1:]|=V[:-1];T[:-1]|=V[1:];T[:,1:]|=V[:,:-1];T[:,:-1]|=V[:,1:]
            for c in borde:I[T&(I==c)]=borde[c]
    return limpia(I,C)
def limpia(I,C,mn=3):                  # motas sueltas de 1 o 2 puntos: al color que más las rodea
    for _ in range(2):
        h,w=I.shape;v=np.zeros((h,w),bool);J=I.copy()
        for y in range(h):
            for x in range(w):
                if v[y,x]:continue
                c=I[y,x];P=[(y,x)];v[y,x]=1;R=[]
                for a,b in P:
                    for d,e in((0,1),(1,0),(0,-1),(-1,0),(1,1),(1,-1),(-1,1),(-1,-1)):
                        n,k=a+d,b+e
                        if 0<=n<h and 0<=k<w:
                            if I[n,k]==c:
                                if not v[n,k]:v[n,k]=1;P.append((n,k))
                            else:R.append(I[n,k])
                if len(P)<mn and R and C[c].max()>110:
                    o=Counter(R).most_common(1)[0][0]
                    for a,b in P:J[a,b]=o
        I=J
    return C[I]
RD=[6,4,3,2,1,1]                    # las de la 5.0.0, más redondas
def logo(k,fondo):                   # recuadro 80x40 en el lienzo de 84x44
    A=np.zeros((44,84,4),'uint8');m=forma(80,39,[5,3,2,1,1]);A[1:40,2:82,:3]=k[1:40,2:82];A[1:40,2:82,3]=m*255
    # lo que toca el borde es el marco de la foto, no el logo
    f=np.array(fondo,'uint8')
    for y in list(range(1,5))+list(range(37,40)):A[y,2:82,:3]=f
    A[1:40,2:6,:3]=f;A[1:40,78:82,:3]=f
    return A
def caja_blanca(w,h,al,col=(255,255,255),sm=55):   # con su sombra curva debajo
    A=np.zeros((h,w,4),'uint8');m=forma(w,al,RD);s=np.zeros((h,w),bool);s[h-al:h]=m;A[s]=(0,0,0,sm);A[:al][m]=(*col,255);return A
def redondea(a,alto,sm=55):           # le cambia solo las esquinas y la sombra a un botón blanco
    A=np.array(a.convert('RGBA'));h,w=A.shape[:2];B=caja_blanca(w,alto+2,alto,sm=sm);m=forma(w,alto,RD);O=np.zeros_like(A);O[:alto+2]=B
    D=A[:alto];v=(D[...,3]==255)&m;O[:alto][v]=D[v];return O
def X5():
    m=np.load('tit/l_x.npy')[1:31,1:31].mean(2);b=forma(30,30,RD);w=(m>120)
    w[:4]=0;w[-4:]=0;w[:,:4]=0;w[:,-4:]=0
    s=(w.astype(int)+w[::-1]+w[:,::-1]+w[::-1,::-1])>=2;A=np.zeros((30,30,4),'uint8');A[b]=(0,0,0,255);A[s]=(255,255,255,255);return A
def moda(a,ox=0,oy=0):               # de cuarto de píxel a medio
    A=np.array(a.convert('RGBA'));A[A[...,3]==0]=0;h,w=A.shape[0]//2,A.shape[1]//2;O=np.zeros((h,w,4),'uint8')
    for y in range(h):
        for x in range(w):O[y,x]=Counter(map(tuple,A[y*2:y*2+2,x*2:x*2+2].reshape(-1,4))).most_common(1)[0][0]
    return O
def ovni():
    L='''..............######..............
...........############...........
..........##############..........
.........################.........
........#######o.o.#######........
........#####o.o.o.o#####.........'''
    a=Image.open('v7/bg_ovni_antes.png').convert('RGBA');A=np.array(a);c1=c2=None
    cs=[c for c,_ in Counter(map(tuple,A[A[...,3]>0])).most_common()]
    O=moda(a);ys,xs=np.nonzero(O[...,3]);return O,cs
if __name__=='__main__':
    os.makedirs('v7',exist_ok=True)
    for n in('bg_nivelesmundiales','bg_leaderboards'):
        q=f'v7/{n}_antes.png'
        if not os.path.exists(q):Image.open(f'ui/{n}/0.png').convert('RGBA').save(q)
    L=[];VE='D:/Neizan/SMMWE2/recursos_vene/sprites/spr_ED_style/';M=forma(80,39,[5,3,2,1,1])
    for i in range(7):                 # los cuatro de siempre, los de SMMWE2 tal cual (80x38); 3D World y Newer, reducidos sin tocar colores
        A=np.zeros((44,84,4),'uint8')
        if i<4:
            v=np.array(Image.open(VE+f'{i}.png').convert('RGBA'));assert v.shape==(38,80,4),v.shape
            f=v[3,40,:3].copy();v[v[...,3]<255]=(*f,255);Z=np.zeros((39,80,3),'uint8')+f;Z[:38]=v[...,:3];A[1:40,2:82,:3]=Z
        else:
            q=f'v7/cartel{i}_antes.png'
            if not os.path.exists(q):Image.open(f'ui/spr_carteles/{i}.png').convert('RGBA').save(q)
            d=Image.open(q).convert('RGB');d=np.array(d.resize((84,44),0 if i==4 else Image.BOX));d[1]=d[2];A[1:40,2:82,:3]=d[1:40,2:82]
        A[1:40,2:82,3]=M*255;L.append(X(A))
    # miniaturas de los niveles
    T=[]
    for i in range(15):
        q=f'v7/mini{i}_antes.png'
        if not os.path.exists(q):Image.open(f'ui/spr_nm_card_image/{i}.png').convert('RGBA').save(q)
        A=moda(Image.open(q))
        if i==1:                       # la cueva: cristales de cuatro puntas, como los de SMMWE2
            A[17:58]=A[36,4]
            for cx,cy in((53,37),(109,43)):
                yy,xx=np.mgrid[:A.shape[0],:A.shape[1]];u=np.abs(xx-cx+yy-cy)/1.414;w=np.abs(xx-cx-yy+cy)/1.414;r=np.sqrt(u)+np.sqrt(w)
                A[r<3.25]=(93,146,146,255);A[r<2.75]=(118,180,180,255)
        T.append(X(A))
    guarda('spr_nm_card_image',T)
    guarda('spr_carteles',L)
    guarda('spr_cartels_bg',[X(caja_blanca(84,44,42)),X(caja_blanca(84,44,42,(89,15,16)))])
    x=X5();guarda('spr_button_close',[Image.fromarray(x)])
    # la X dentro de cada panel, del tamaño nuevo y con su sombra
    for n in('spr_panel_apariencia_anim','spr_cronometro','spr_panel_entorno_anim','spr_panel_autoavance_anim','spr_panel_condiciones'):
        os.makedirs(f'v7/{n}',exist_ok=True);F=sorted(glob.glob(f'ui/{n}/*.png'))
        for f in F:
            q=f'v7/{n}/'+os.path.basename(f)
            if not os.path.exists(q):Image.open(f).save(q)
        A=np.array(Image.open(f'v7/{n}/'+os.path.basename(F[-1])).convert('RGBA'));k=(A[:80,150:,:3].max(2)<25)&(A[:80,150:,3]>200);ys,xs=np.nonzero(k);x0=xs.min()+150-2;y0=ys.min()-2
        for f in F[-2:]:
            A=np.array(Image.open(f'v7/{n}/'+os.path.basename(f)).convert('RGBA'));z=A[y0:y0+34,x0-2:x0+32]
            if len(np.unique(z.reshape(-1,4),axis=0))<8:continue
            fo=A[y0+8,x0-6].copy();al=1 if f==F[-1] else .6
            z=A[y0:y0+30,x0:x0+30];A[y0+2:y0+31,x0+1:x0+31]=fo
            sm=forma(30,30,RD);T=A[y0+2:y0+32,x0:x0+30];T[sm]=np.concatenate([(T[sm][:,:3]*.8).astype('uint8'),T[sm][:,3:]],1)
            T=A[y0:y0+30,x0:x0+30];g=x[...,3]>0;T[g,:3]=(x[g][:,:3]*al+fo[:3]*(1-al)).astype('uint8');T[g,3]=255 if al==1 else fo[3]
            Image.fromarray(A).save(f)
    # botones blancos de la izquierda
    for n,al in(('spr_panel_time',42),('spr_panel_checkpoint',42),('spr_button_trail',36),('spr_card_background',None)):
        for f in sorted(glob.glob(f'ui/{n}/*.png')):
            q=f'v7/{n}_{os.path.basename(f)}'
            if not os.path.exists(q):Image.open(f).save(q)
            a=Image.open(q).convert('RGBA');A=np.asarray(a);
            if A[...,3].max()<255 or (A[A.shape[0]//3,3,3]<255):print('sin caja',n,f);continue
            if al is None:al=38
            print(n,a.size,al);Image.fromarray(redondea(a,al)).save(f)
    # escenario: colores más vivos y colina recta, de la foto
    e,a,b,m=fit(A0:=np.asarray(Image.open('tit/ed5.png').convert('RGB')).astype(float),25.4,331.5,34,34,1940/768);print('esc',a,b)
    k=km(m,[(88,112,250),(72,222,20)],0);C=np.zeros((34,34,4),'uint8');C[...,:3]=k;C[...,3]=forma(34,34,[5,3,2,1,1])*255
    for z in(0,33):C[z,:,:3]=C[1 if z==0 else 32,:,:3]
    C[:,0,:3]=C[:,2,:3];C[:,1,:3]=C[:,2,:3];C[:,33,:3]=C[:,31,:3];C[:,32,:3]=C[:,31,:3]
    for y in(0,1,2):C[y,:,:3]=np.where((C[3,:,:3]==(72,222,20)).all(-1)[:,None]&False,C[3,:,:3],(88,112,250))
    C[31:,:,:3]=(72,222,20);Image.fromarray(C).save('tit/esc.png')
    for f in glob.glob('ui/spr_card_bgs/*.png'):
        q='v7/bgs_'+os.path.basename(f)
        if not os.path.exists(q):Image.open(f).save(q)
        B=np.array(Image.open(q).convert('RGBA'))
        if os.path.basename(f)=='0.png':B=C
        else:B[~forma(34,34,[5,3,2,1,1])]=0
        Image.fromarray(B).save(f)
    # fondos que se mueven, a medio píxel
    for n in('bg_nivelesmundiales','bg_leaderboards'):guarda(n,[X(moda(Image.open(f'v7/{n}_antes.png')))])
    # casilla con el tic negro
    c=np.load('tit/l_c.npy');lu=c.mean(2);sat=c.max(2)-c.min(2);B=Image.open('ui/spr_login_password_check/0.png').convert('RGBA');print(B.size)
    def cas(t):
        O=np.zeros((32,32,4),'uint8');f=forma(20,20,[3,1,1]);i=forma(16,16,[2,1]);T=O[6:26,6:26];T[f]=(255,204,0,255) if t else (255,255,255,255);I=T[2:18,2:18];yy,xx=np.mgrid[:16,:16]
        pt=((yy%2==0)&(xx%4==0))|((yy%2==1)&(xx%4==2));I[i]=(255,255,255,255);I[i&pt]=(244,244,246,255)
        if t:
            g=(lu<95)&(sat<130);g[:1]=0;g[19:]=0;g=g[:20,:21];g[:3]=0;g[:,20]=0;g[14:,:4]=0;g[12:,16:]=0
            for y in range(20):
                for x in range(21):
                    if g[y,x] and not(y<4 and x<14):O[6+y,6+x]=(0,0,0,255)
        return O
    guarda('spr_login_password_check',[X(cas(0)),X(cas(1))])
    # volver a Niveles Mundiales: dos colores
    q='v7/volver_antes.png'
    if not os.path.exists(q):Image.open('ui/spr_nm_volver/0.png').convert('RGBA').save(q)
    a=np.asarray(Image.open(q).convert('RGBA').resize((46,46),0));lu=a[...,:3].astype(int).mean(2)
    V=np.zeros((46,46,4),'uint8');V[forma(46,46,PF)]=(255,255,255,255);I=V[2:44,2:44];g=forma(42,42,[3,1,1]);I[g]=(89,15,16,255);w=lu[2:44,2:44]>150;w[20:,:26]=lu[22:44,2:28]>212;w[:3]=0;w[-3:]=0;w[:,:3]=0;w[:,-3:]=0;w[21:38,:27]=0
    for y,l in enumerate('''........######.........
......##########.......
.....############......
....##############.###.
....###############..##
...################..##
...#################.#.
.#.###############..##.
##.#############..###..
#..#########....####...
##.......#######...#...
.###########....####...
............######.....
.......##########......
........######.........'''.split()):
        for x,c in enumerate(l):w[22+y,4+x]=c=='#'
    I[w]=(255,255,255,255)
    Image.fromarray(V).save('tit/volver.png');guarda('spr_nm_volver',[X(V)])
    o=Image.new('RGB',(1500,1700),(150,215,205));px=py=6;h=0
    for f,z in [(f'ui/spr_carteles/{i}.png',4) for i in range(7)]+[('ui/spr_nm_card_image/1.png',2),('ui/spr_nm_volver/0.png',3),('ui/spr_button_close/0.png',6),('ui/spr_panel_time/0.png',4),('ui/spr_panel_checkpoint/0.png',4),('ui/spr_button_trail/0.png',4),('ui/spr_card_background/0.png',4),('ui/spr_card_bgs/0.png',6),('ui/bg_nivelesmundiales/0.png',3),('ui/spr_login_password_check/0.png',5),('ui/spr_login_password_check/1.png',5),('ui/spr_nm_volver/0.png',5)]+[(sorted(glob.glob('ui/spr_panel_apariencia_anim/*.png'))[-1],1)]:
        i=Image.open(f).convert('RGBA');i=i.resize((i.width*z,i.height*z),0)
        if px+i.width>1490:px=6;py+=h+8;h=0
        o.paste(i,(px,py),i);px+=i.width+8;h=max(h,i.height)
    o.save('tit/p5.png')
