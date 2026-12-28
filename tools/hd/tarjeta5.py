# Tarjetas de la barra de arriba como en la 5.0.0 (línea gris de un punto fino, más adentro) y marco de los logos más estrecho
exec(open('panel5.py',encoding='utf8').read().split("\nif __name__=='__main__'")[0])
def busca(n,k=0):
    for r in('ui','rs','of','ci','dv','nw','pi','fo','vn','spr'):
        F=sorted(glob.glob(f'{r}/{n}/*.png'),key=lambda f:int(os.path.basename(f)[:-4]))
        if F:return F
def base(n):                          # la primera copia, para poder repetirlo
    os.makedirs(f'v7/{n}',exist_ok=True);G=sorted(glob.glob(f'v7/{n}/*.png'),key=lambda f:int(os.path.basename(f)[:-4]))
    if not G:
        for f in busca(n):Image.open(f).convert('RGBA').save(f'v7/{n}/'+os.path.basename(f))
        G=sorted(glob.glob(f'v7/{n}/*.png'),key=lambda f:int(os.path.basename(f)[:-4]))
    return [Image.open(f) for f in G]
def tarjeta(a,arr,abj,x0,x1,arriba=False,dent=None):   # caja de arr a abj (sin incluir) y de x0 a x1
    A=np.array(a);h,w=A.shape[:2];O=np.zeros_like(A);m=(arr+abj)//2;fu=tuple(A[m,x0]);li=next((tuple(A[m,x0+q]) for q in range(1,6) if tuple(A[m,x0+q])!=fu),fu);de=tuple(A[arr+6,(x0+x1)//2]) if dent is None else dent
    W,H=x1-x0,abj-arr;g=forma(W,H+20,RD)[20:] if not arriba else forma(W,H,RD)
    s=A[(A[...,3]>0)&(A[...,3]<255)];so=tuple(Counter(map(tuple,s)).most_common(1)[0][0]) if len(s) else (0,0,0,55)
    T=O[arr+3:abj+3,x0:x1];T[g]=so
    T=O[arr:abj,x0:x1];T[g]=fu
    y0=2 if arriba else 0
    i=forma(W-4,H-2-y0+(0 if arriba else 20),[4,3,2,1])[0 if arriba else 20:];T=O[arr+y0:abj-2,x0+2:x1-2];T[i]=li
    y0+=1 if arriba else 0
    i=forma(W-6,H-3-y0+(0 if arriba else 20),[4,2,1,1])[0 if arriba else 20:];T=O[arr+y0:abj-3,x0+3:x1-3];T[i]=de
    return O
if __name__=='__main__':
    a=base('spr_card_item');guarda('spr_card_item',[Image.fromarray(tarjeta(i,14,56,0,44)) for i in a])
    a=base('spr_card_item_selected');guarda('spr_card_item_selected',[Image.fromarray(tarjeta(i,14,56,0,44)) for i in a])
    a=base('spr_card_disabled')[0];A=np.array(a);A[14:56]=0;c=np.array(a)[30,20];A[14:56][forma(44,62,RD)[20:]]=c;guarda('spr_card_disabled',[Image.fromarray(A)])
    # logos: 82x40 de color y un punto fino de marco
    L=[]
    for i in range(7):
        B=np.array(Image.open(f'ui/spr_carteles/{i}.png').convert('RGBA'))[::2,::2];f=B[5,20].copy();O=np.zeros((44,84,4),'uint8');T=O[1:41,1:83]
        C=B[1:41,1:83].copy();v=C[...,3]<255
        if i<4 or i==5:
            C[v]=f;C[39]=f
            if i==5:C[37:]=f
        else:
            C[:,0]=C[:,1];C[:,81]=C[:,80];C[39]=C[38]
            for y in range(40):
                for x in range(82):
                    if C[y,x,3]<255:                # las rayas siguen en diagonal
                        for d in range(1,12):
                            q=(y+d,x-d) if (x>40)==(y<20) and y<20 else (y-d,x+d) if (x<40) and y>20 else (y,x+d) if x<40 else (y,x-d)
                            if 0<=q[0]<40 and 0<=q[1]<82 and C[q][3]==255:C[y,x]=C[q];break
                        else:C[y,x]=f
        C[...,3]=255;C[~forma(82,40,[5,3,2,1,1])]=0;O[1:41,1:83]=C;L.append(X(O))
    os.makedirs('v7/fin',exist_ok=True);guarda('spr_carteles',L)
    F=busca('spr_rocket_draw');print(F,Image.open(F[0]).size)
    r=base('spr_rocket_draw')[0];A=np.array(r);print(r.getbbox(),[tuple(A[A.shape[0]//2,x]) for x in range(6)]);op=A[...,3]==255;ys,xs=np.nonzero(op);print(xs.min(),xs.max()+1,ys.min(),ys.max()+1)
    O=tarjeta(r,ys.min(),ys.max()+1,xs.min(),xs.max()+1,True,dent=(255,255,255,255));guarda('spr_rocket_draw',[Image.fromarray(O)])
    o=Image.new('RGB',(1500,900),(110,110,190));x=y=5
    for f,z in(('ui/spr_card_item/0.png',7),('ui/spr_card_item/1.png',5),('ui/spr_card_item_selected/0.png',5),('ui/spr_card_disabled/0.png',5),('v7/spr_rocket_draw/0.png',5),('ui/spr_rocket_draw/0.png',5)):
        i=Image.open(f).convert('RGBA');i=i.resize((i.width*z,i.height*z),0);o.paste(i,(x,y),i);x+=i.width+8
    b=Image.open('ui/spr_cartels_bg/0.png').convert('RGBA')
    x=5;y=490
    for i in range(7):
        c=b.copy();c.alpha_composite(Image.open(f'ui/spr_carteles/{i}.png').convert('RGBA'));c=c.resize((336,176),0);o.paste(c,(x,y),c);x+=350
        if x>1200:x=5;y+=190
    o.save('tit/t5.png')
