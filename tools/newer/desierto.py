# Fondo del desierto como en la foto de Newer del usuario: cielo azul y pirámide de ladrillos amarilla. El modelo es el del mod
# (que lo trae en naranja) con las texturas originales; la textura de la pirámide grande no está en ningún paquete, así que sale de la
# foto: lo que tiene delante se tapa con trozos de sus propias filas de ladrillos. Uso (desde la raíz): desierto.py <foto> <salida>
import sys,os
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np,fondos_mod as f
from PIL import Image,ImageDraw
def piramide(foto):
    """Filas de ladrillos: donde la foto se ve limpia, la foto; lo tapado, con un tramo liso de la misma fila (en espejo) y las juntas copiadas
    de una junta de verdad. Medidas en px de la foto x4, contando desde la fila 60 (así se midieron)"""
    from PIL import ImageFilter
    E=170;p=np.asarray(Image.open(foto).convert('RGB')).astype(float);H,W=345,560
    c=np.zeros((H,W,3));c[:,E:]=p[:H,:W-E];ok=np.zeros((H,W),bool);ok[:322,E:]=True
    for x0,y0,x1,y1 in((430,190,757,326),(390,430,550,640),(427,620,757,745),(245,725,518,1060),(760,725,1005,1060),(920,690,1330,1060),(740,630,890,740),(740,920,855,1060),(0,830,36,1060),(130,0,520,232)):
        ok[60+y0//4:60+y1//4+1,E+x0//4:E+x1//4+1]=False
    F=[119,152.5,177.5,203.8,232.5,261.3,292.5,326,360];yy,xx=np.mgrid[:H,:W].astype(float);X=xx-E
    izq=108-(yy-119)*1.18;der=112+(yy-119)*1.11;cresta=109+(yy-119)*.19
    # tramo liso de cada fila: (fila de la que sale, x0, x1)
    LI=[(2,180,245),(2,180,245),(2,180,245),(3,165,290),(4,20,180),(5,45,235),(5,45,235),(5,45,235)]
    LD=[(1,505,560),(1,505,560),(5,592,660),(5,592,660),(5,592,660),(5,592,660),(6,612,735),(6,612,735)]
    JI=[[],[340],[280],[120],[215,-115],[375,20],[265,-215],[]];JD=[[],[],[610],[700],[650,900],[680,985],[860,1120],[]]
    def franja(q,x0,x1,k,ys):   # filas de la fila q llevadas a la altura de la k
        yq=np.clip(F[q]+(ys+.5-F[k])/(F[k+1]-F[k])*(F[q+1]-F[q])-.5,0,320);i=np.floor(yq).astype(int);t=(yq-i)[:,None,None]
        a,b=E+x0//4,E+x1//4;return c[i,a:b]*(1-t)+c[np.minimum(i+1,321),a:b]*t
    o=np.zeros((H,W,3))
    for k in range(8):
        ys=np.arange(int(np.ceil(F[k])),min(int(np.ceil(F[k+1])),H));lim=cresta[ys][:,:1]
        for l,(L,J,(jq,j0,j1,jx)) in enumerate(((LI,JI,(4,185,255,215)),(LD,JD,(2,580,650,610)))):
            q,x0,x1=L[k];t=franja(q,x0,x1,k,ys);n=t.shape[1];z=np.abs((np.arange(W)-W//2)%(2*n-2)-(n-1));r=t[:,z]
            # el color, el de la propia fila si se ve
            v=ok[ys]&((X[ys]>lim+5) if l else (X[ys]<lim-5))&(X[ys]>izq[ys]+6)&(X[ys]<der[ys]-6)
            if q!=k and v.sum()>150:r=r+np.median(c[ys][v],0)-np.median(t.reshape(-1,3),0)
            jt=franja(jq,j0,j1,k,ys);w=np.hanning(jt.shape[1]+2)[1:-1]**.35;b0,b1=jt[:,:3].mean(1,keepdims=True),jt[:,-3:].mean(1,keepdims=True);u=np.linspace(0,1,jt.shape[1])[None,:,None]
            de=(jt-(b0*(1-u)+b1*u))*w[None,:,None]
            for jj in J[k]:
                a=E+(jj-(jx-j0))//4
                for i in range(de.shape[1]):
                    if 0<=a+i<W:r[:,a+i]+=de[:,i]
            m=(X[ys]>=lim) if l else (X[ys]<lim);o[ys]=np.where(m[...,None],r,o[ys])
    # la foto por encima, fundida en los bordes de lo tapado
    v=ok&(X>izq+16)&(X<der-9)&(yy>=126)&~((c[...,2]>c[...,0]+10)&(yy<320));w=Image.fromarray((v*255).astype(np.uint8)).filter(ImageFilter.MinFilter(9)).filter(ImageFilter.GaussianBlur(3));w=np.asarray(w).astype(float)[...,None]/255*v[...,None]
    o=o*(1-w)+c*w
    m=Image.new('L',(W*4,H*4),0);d=ImageDraw.Draw(m);g=lambda x,y:((x+E)*4,y*4)
    d.polygon([g(106,120),g(110,118),g(114,120),g(112+(H-119)*1.11,H),g(108-(H-119)*1.18,H)],fill=255);m=np.asarray(m.resize((W,H),Image.BOX).filter(ImageFilter.GaussianBlur(1))).astype(float)
    A=np.dstack([np.clip(o,0,255),m]).astype(np.uint8);A[:119,:,:3]=A[119,:,:3];esc=16/25.9;w,h=round(W*esc),round(H*esc)
    q=A.astype(float);al=q[...,3:]/255;pm=Image.fromarray(np.dstack([q[...,:3]*al,q[...,3]]).astype(np.uint8)).resize((w,h),Image.BOX);q=np.asarray(pm).astype(float);al=q[...,3:]/255;q[...,:3]/=np.maximum(al,1e-3)
    return Image.fromarray(np.clip(q,0,255).astype(np.uint8)),round((110+E)*esc),round(119*esc)
def hacer(foto,out):
    tex=f.dame
    def capa(mod,filt,T2,col):
        ms,T,R=f.abrir(mod);f.COLOR=col;return Image.fromarray(f.pintar([m for m in ms if filt(m)],{**T,**T2},R,f.S))
    wi=f.wii_;blanco=((255,255,255),(255,255,255))
    a=capa('bgB_9991',lambda m:True,{'B_sabaku_pyr1':wi('B_sabaku_pyr1'),'B_sabaku_pyr2':wi('B_sabaku_pyr2_2'),'B_sabaku_suna0':wi('B_sabaku_suna0'),'B_sabaku_sura_back':wi('B_sabaku_sura_back_2')},{'mt_sora':((71,111,254),(196,206,196)),'mt_kumo2':((255,255,255,83),(255,255,255)),'mt_kumo3':((255,255,255,110),(255,255,255))})
    su=wi('B_sabaku_suna0').astype(float);cl=su.copy();cl[...,:3]=cl[...,:3]*.45+np.array([255,236,170])*.55
    TT={'B_sabaku_suna0':wi('B_sabaku_suna0'),'B_sabaku_suna1':cl.astype(np.uint8)}
    n=capa('bgA_9990',lambda m:'kumo' in m[0][0],TT,{'mt_kumo1':blanco});q=np.asarray(n).copy();q[...,3]=q[...,3]*.45;n=Image.fromarray(q)
    d=capa('bgA_9990',lambda m:'suna' in m[0][0],TT,{});p,ax,ay=piramide(foto)
    a.alpha_composite(n);b=Image.new('RGBA',(f.W,f.H));t=Image.new('RGBA',(f.W,f.H));x=f.W//2-62-ax;y=242-ay
    for des in(-f.W,0,f.W):t.paste(p,(x+des,y)) if -p.width<x+des<f.W else None
    b.alpha_composite(t);b.alpha_composite(d);q=np.asarray(b).copy();q[...,3]=np.where(q[...,3]>=128,255,0);b=Image.fromarray(q)   # (el efecto de calor oscurece lo semitransparente)
    os.makedirs(out,exist_ok=True);a.save(out+'/desert_0.png');b.save(out+'/desert_1.png')
    r=a.copy();r.alpha_composite(b);r.convert('RGB').resize((1440,864),0).save('D:/Temp/fotos/p.png');print(p.size,x,y)
if __name__=='__main__':hacer(sys.argv[1],sys.argv[2])
