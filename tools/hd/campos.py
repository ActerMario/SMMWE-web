# Recuadros de iniciar sesión calcados de la 5.0.0, con su pixelado (medio píxel de juego) y la trama de puntitos
exec(open('menus.py',encoding='utf8').read().split("\nif __name__=='__main__'")[0])
G=(74,74,76);GO=(86,12,14);AM=(247,201,30)
U='''.......####.......
.....########.....
....##########....
....##########....
...############...
...############...
...############...
...###.####.###...
...###.####.###...
...###.####.###...
....##########....
.....########.....
......######......
.......####.......
.....########.....
...############...
..##############..
.################.
.################.
##################
##################'''
C='''......######......
....##########....
...############...
...############...
..#####....#####..
..####......####..
..####.####.####..
..##############..
..##############..
.################.
.######....######.
#######....#######
######......######
######......######
#######....#######
########..########
#######....#######
#######....#######
.#######..#######.
.################.
..##############..
....##########....
.......####.......'''
def pon(A,m,x,y,c):
    for j,l in enumerate(m.split('\n')):
        for i,q in enumerate(l):
            if q=='#':A[y+j,x+i]=c+(255,)
def caja(A,x0,y0,x1,y1,c1,c2,ins,cor=(1,1,1,1)):   # esquinas: arriba izq, arriba der, abajo izq, abajo der
    for y in range(y0,y1):
        a=min(y-y0,y1-1-y);t=ins[a] if a<len(ins) else 0;up=(y-y0)<(y1-1-y)
        l=t if cor[0 if up else 2] else 0;r=t if cor[1 if up else 3] else 0
        for x in range(x0+l,x1-r):A[y,x]=(c1 if (x+y)%2 else c2)+(255,)
I=[5,3,2,1,1];I2=[4,2,1,1]
B1,B2=(250,250,250),(243,243,243);Y1,Y2=(255,203,24),(251,194,8)
def x2(A):return Image.fromarray(A).resize((A.shape[1]*2,A.shape[0]*2),0)
def campo(a,m,der,am=False):
    W,H=a.width*2,a.height*2;A=np.zeros((H,W,4),'uint8');s=np.asarray(a)[a.height//2,0];am=am or int(s[0])-int(s[2])>90;c=(1,der,1,der)
    if am:caja(A,0,0,W,H,AM,AM,I,c);caja(A,2,2,W-2,H-2,B1,B2,I2,c)
    else:caja(A,0,0,W,H,B1,B2,I,c)
    pon(A,m,13,9,G);return x2(A)
def boton(a,i):
    W,H=a.width*2,a.height*2;A=np.zeros((H,W,4),'uint8');u=tuple(int(v) for v in np.asarray(a)[10,4][:3])
    caja(A,0,0,W,H,Y1 if i==0 else u,Y2 if i==0 else u,I,(0,1,0,1))
    if i==0:
        for j in range(23):
            w=min(j,22-j)+1;A[9+j,22:22+w]=GO+(255,)
            if 8<=j<=14:A[9+j,13:22]=GO+(255,)
    return x2(A)
def casilla(a,i=0):
    b=a.getbbox();W,H=a.width*2,a.height*2;A=np.zeros((H,W,4),'uint8');x0,y0,x1,y1=[v*2 for v in b];S=np.asarray(a);s=S[(b[1]+b[3])//2,b[0]];am=int(s[0])-int(s[2])>90
    if am:caja(A,x0,y0,x1,y1,AM,AM,[3,1,1]);caja(A,x0+2,y0+2,x1-2,y1-2,B1,B2,[2,1])
    else:caja(A,x0,y0,x1,y1,B1,B2,[3,1,1])
    if i:caja(A,x0+4,y0+4,x1-4,y1-4,AM,AM,[2,1])   # marcada
    return x2(A)
if __name__=='__main__':
    ch=fr('spr_login_password_check');print([(c.size,c.getbbox(),len(set(c.getdata()))) for c in ch])
    R=[('spr_lg',[campo(a,U,1) for a in fr('spr_lg')]),('spr_lg2',[campo(a,C,0) for a in fr('spr_lg2')]),('spr_lg3',[campo(a,U,0,True) for a in fr('spr_lg3')]),('spr_bt_lg',[boton(a,i) for i,a in enumerate(fr('spr_bt_lg'))]),('spr_login_password_check',[casilla(a,i) for i,a in enumerate(ch)])]
    o=Image.new('RGB',(1130,960),(30,30,30));y=5
    for s,l in R:
        guarda(s,l);x=5
        for a,h in zip(fr(s)[:2],l):
            b=a.resize((a.width*4,a.height*4),0);o.paste(b,(x,y),b);o.paste(h,(x,y+90),h);x+=b.width+15
        y+=185
    # fondo de la ventana con el mismo pixelado
    import os,shutil
    p='ui/spr_iname_bg/0.png'
    if not os.path.exists('v7/iname_liso.png'):shutil.copy(p,'v7/iname_liso.png')
    f=Image.open('v7/iname_liso.png').convert('RGBA');h=f.resize((f.width//2,f.height//2),Image.BOX);A=np.asarray(h).copy();A[...,3]=np.where(A[...,3]>127,255,0) if (np.asarray(f)[...,3]>250).any() else A[...,3]
    print('fondo',f.size,np.unique(np.asarray(f)[...,3])[:8]);x2(A).save(p)
    o.save('v7/campos.png')
