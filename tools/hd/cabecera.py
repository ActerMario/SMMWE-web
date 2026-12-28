# Botones de arriba de la lupa y robot, limpios, con las formas de la 5.0.0 (fotos y vídeo de Héctor). Después de ui.py
import os,numpy as np
from PIL import Image
f=np.array(Image.open('cabecera_hector.png').convert('RGB')).astype(int);s=148/44
def icono(x0,y0,w,h):   # casilla oscura = dibujo
    o=np.zeros((h,w),bool)
    for j in range(h):
        for i in range(w):
            c=f[int(y0+j*s+.8):int(y0+j*s+2.6),int(x0+i*s+.8):int(x0+i*s+2.6)].reshape(-1,3).mean(0);o[j,i]=c[:3].max()<150
    return o
def busca(a,b,c,d):
    z=f[b:d,a:c].max(2)<140;ys,xs=np.nonzero(z);x0,y0=a+xs.min(),b+ys.min();return icono(x0,y0,round((xs.max()-xs.min()+1)/s),round((ys.max()-ys.min()+1)/s))
def ver(m):print('\n'.join(''.join('#' if v else '.' for v in r) for r in m),'\n')
if __name__=='__main__':
    lad=np.zeros((20,20),bool);
    for y0,y1,T in((0,5,((0,9),(11,20))),(6,14,((0,4),(5,15),(16,20))),(15,20,((0,9),(11,20)))):
        for a,b in T:lad[y0:y1,a:b]=1
    Y,X=np.mgrid[:21,:20]+.5;e=lambda cx,rx,ry:((X-cx)/rx)**2+((Y-10.5)/ry)**2<=1
    mon=(e(7.5,7.6,10.7)&~e(7.5,4.6,7.7))|e(7.5,2.7,4.3)|(e(12.5,7.6,10.7)&~e(9.6,7.6,10.9)&(X>9))
    goo=busca(490,65,575,150);goo=goo[:,:goo.shape[1]//2*2]|goo[:,:goo.shape[1]//2*2][:,::-1]&0;lla=busca(720,65,800,150)
    for m in(goo,lla):ver(m)
    np.savez('v7/icab.npz',lad=lad,mon=mon,goo=goo,lla=lla)
    # el goomba y la llave de la foto, con los píxeles sucios puestos a mano (simétricos)
    G='''
.........####.........
........######........
.......########.......
......##########......
.......########.......
....##..######..##....
...####..####..####...
..######......######..
.#####..#.##.#..#####.
.####..###..###..####.
#####..##....##..#####
#######...##...#######
#######..####..#######
######################
.####################.
.....##........##.....
.....##........##.....
.....##........##.....
....####......####....
...######....######...
..########..########..
..########..########..'''
    K='''
...##############...
.##################.
.##################.
.##################.
#######......#######
######........######
######........######
#######......#######
.##################.
.##################.
.##################.
...##############...
........####........
........####........
........#######.....
........########....
........########....
........#######.....
........####........
........####........'''
    P=lambda t:np.array([[c=='#' for c in l] for l in t.strip().split('\n')])
    C=[(20,214,240),(218,80,226),(112,255,32),(244,240,10)];M=(89,15,16)
    def pon(A,m,cx,cy):
        h,w=m.shape;y,x=int(round(cy-h/2)),int(round(cx-w/2));A[y:y+h,x:x+w][m]=(*M,255)
    for s in('spr_header_icons','spr_header_icons_activated'):
        os.makedirs('ui/'+s,exist_ok=True)
        for i,m in enumerate((lad,mon,P(G),P(K))):
            A=np.array(Image.open('fo/%s/%d.png'%(s,i)).convert('RGBA'));c=A[3,A.shape[1]//2].copy();a=A[...,3]>0;A[a]=c;A[~a]=0;ho=np.array(Image.open('fo/%s/%d.png'%(s,i)).convert('RGBA')).astype(int);k=(ho[...,:3].max(2)<130)&(ho[...,3]>0)&(np.arange(A.shape[1])<80);xs=np.nonzero(k.any(0))[0];cx=(xs.min()+xs.max()+1)/2;pon(A,m,cx,22);Image.fromarray(A).save('ui/%s/%d.png'%(s,i))
    YY,XX=np.mgrid[:14,:14]+.5;Image.fromarray(np.dstack([np.full((14,14,3),255),(np.hypot(XX-7,YY-7)<=5.3)*255]).astype(np.uint8)).save((os.makedirs('ui/spr_punto_rueda',exist_ok=True) or 'ui/spr_punto_rueda/')+'0.png')
    # robot: cerrado y con la boca abierta
    R={'.':(0,0,0,0),'w':(255,255,255,255),'#':(0,0,0,255),'b':(124,190,244,255),'B':(28,88,216,255),'r':(250,84,30,255),'d':(180,72,56,255)}
    cara=['..........bbbbbbbbbbbbbbbbbbbb..........','.........bbbbbbbbbbbbbbbbbbbbbb.........','.........bbbbwwwwbbbbbbwwwwbbbb.........','.........bbbwwwwwwbbbbwwwwwwbbb.........']
    ojos=['bbwww##wwwbbwww##wwwbb','bbww####wwbbww####wwbb','bbwww##wwwbbwww##wwwbb','bbbwwwwwwbbbbwwwwwwbbb','bbbbwwwwbbbbbbwwwwbbbb','b'*22,'b'*22,'b'*22]
    ore=['B.....','BB....','BBB...','BBBB..','BBBBBB','BBBBBB','BBBB..','BBB...']
    cer=['BBBB..','BBB...','BB....','B.....']
    lad_=lambda o,c:'...'+o+c+o[::-1]+'...'
    ant=['..................rrrr..................','.................rrrrrr.................','................rrrrrrrr................','................rrrrrrrr................','................drrrrrrd................','.................dddddd.................','..................dddd..................']+['...................BB...................']*3
    cab=cara+[lad_(o,c) for o,c in zip(ore,ojos)]
    abi=ant+cab+[lad_('BB....','d'*22),lad_('B.....','w'*22)]+['.........'+'w'*22+'.........']*2+['.........'+'r'*22+'.........','.........'+'d'*22+'.........']+['.........'+'b'*22+'.........']*2+['..........'+'b'*20+'..........']
    cr=ant+cab+[lad_('BB....','d'*22),lad_('B.....','r'*22),'.........'+'d'*22+'.........']+['.........'+'b'*22+'.........']*2+['..........'+'b'*20+'..........']
    os.makedirs('ui/spr_robot',exist_ok=True)
    for i,L in enumerate((cr,abi)):
        A=np.zeros((52,40,4),np.uint8);q=np.array([[R[c] for c in l] for l in L],np.uint8);A[40-len(L):40]=q;Image.fromarray(A).save('ui/spr_robot/%d.png'%i)
    # los demás del vídeo: fuera las motas y los bordes sucios
    def pule(s,col,quita=()):   # cada píxel, al color bueno más cercano; lo casi blanco pegado al fondo, fuera
        V=np.array(col)
        for f_ in sorted(os.listdir('ui/'+s)):
            p='ui/%s/%s'%(s,f_);A=np.array(Image.open(p).convert('RGBA'));a=A[...,3]>200;c=A[...,:3].astype(int);D=np.abs(c[:,:,None]-V[None,None]).sum(3);A[a]=np.dstack([V[D.argmin(2)],np.full(a.shape,255)])[a]
            for _ in range(2):   # motas de 1 o 2 casillas
                for u in np.unique(A[a].reshape(-1,4),axis=0):
                    import cv2
                    n,l,st,_c=cv2.connectedComponentsWithStats((A==u).all(2).astype(np.uint8),connectivity=4)
                    for k in range(1,n):
                        if st[k,4]>2:continue
                        ys,xs=np.nonzero(l==k);V_=[tuple(A[y+dy,x+dx]) for y,x in zip(ys,xs) for dy,dx in((0,1),(1,0),(0,-1),(-1,0)) if 0<=y+dy<A.shape[0] and 0<=x+dx<A.shape[1] and l[y+dy,x+dx]!=k]
                        if V_ and tuple(u[:3])!=(0,0,0):A[ys,xs]=max(set(V_),key=V_.count)
            Image.fromarray(A).save(p)
    B,N=(255,255,255),(0,0,0)
    pule('spr_dog',[B,N,(250,150,112)])
    pule('spr_panel_time',[B,N]);pule('spr_panel_checkpoint',[B,(228,44,36),(200,150,140),(48,180,146),(140,140,140)]);pule('spr_clean',[B,N,(0,132,255),(60,112,180)])
    pule('spr_rocket',[B,(250,87,104),(50,214,200),(0,132,172),(240,24,8),(255,150,40)]);pule('spr_rocket_go',[B,(250,87,104),(50,214,200),(0,132,172),(240,24,8),(255,150,40)])
    pule('spr_card_block_blocks',[B,N,(184,104,48),(92,200,96),(64,140,76)])
    # el disquete: cuerpo liso, y la segunda mirada hacia abajo
    for f_ in('0','1'):
        p='ui/spr_clean/%s.png'%f_;A=np.array(Image.open('ui/spr_clean/0.png').convert('RGBA'));Z=(A[...,:3]==(60,112,180)).all(2)&(A[...,3]>200);az=(A[...,:3]==(0,132,255)).all(2);y0=np.nonzero(az.any(1))[0].min();k=Z.copy();k[:y0]=0;A[k]=(0,132,255,255)
        xs=np.nonzero(az[y0+4])[0];x0,x1=xs.min(),xs.max();c=(x0+x1)/2
        A[y0:,x0:int(c)+1]=np.where((A[y0:,x0:int(c)+1]==A[y0:,x0:int(c)+1]),A[y0:,x0:int(c)+1],0);L_=A[y0:np.nonzero(az.any(1))[0].max()+1,x0:x1+1];m=L_.shape[1]//2;L_[:,-m:]=L_[:,:m][:,::-1]
        if f_=='1':
            H_=y0;n=(A[:H_,:,:3].max(2)<60)&(A[:H_,:,3]>200);import cv2
            q,l,st,_=cv2.connectedComponentsWithStats(n.astype(np.uint8),connectivity=4);O=A.copy();mv=[k for k in range(1,q) if st[k,4]<=9]
            for k in mv:O[:H_][l==k]=(255,255,255,255)
            for k in mv:
                ys,xs=np.nonzero(l==k)
                for y,x in zip(ys,xs):
                    if tuple(O[y+1,x,:3])!=(0,0,0):O[y+1,x]=(0,0,0,255)
            A=O
        Image.fromarray(A).save(p)
