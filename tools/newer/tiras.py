# Tiras de suelo de Newer (spr_NSMBU_groundX_StripN.png) para los 14 temas, con rampas. Uso: tiras.py <salida>
import sys,os,json
sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import numpy as np
from PIL import Image
from comp import fr
from suelos import piezas,pieza,MAPA
A=os.path.dirname(os.path.abspath(__file__))
MASC={}
for t,m in json.load(open(A+'/masc.json')).items(): MASC[int(t)]=m[0]
for t in(47,48,49): MASC[t]=255
BARCO=dict(ul=226,ur=226,up=226,l=211,r=211,c=214,dl=242,dr=242,d=242)
CASA=dict(ul=164,ur=165,up=164,l=177,r=178,c=180,dl=193,dr=194,d=196)
TEMAS={'':('Pa1_nohara',{}),'2':('Pa1_chika',{}),'3':('Pa1_shiro',{}),'4':('Pa1_suichu',{}),'5':('Pa1_obake',CASA),'6':('Pa1_hikousen',BARCO),
 '7':('Pa1_daishizen',{}),'8':('Pa1_nohara2',{}),'9':('Pa1_dessert',{}),'10':('Pa1_setsugen',{}),'11':('Pa1_autumnmega',{}),'12':('Pa1_kaiganplus',{}),
 '13':('Pa1_gake',{}),'14':('Pa1_koopa_out',{})}
def cargar(n,k):
    if k:
        T=piezas(n,**{**k,'iur':k['up'],'iul':k['up'],'idr':k['d'],'idl':k['d']})
        for q,xs in(('iur',slice(0,8)),('iul',slice(8,16))): T[q]=T[q].copy();T[q][:,xs]=T['c'][:,xs];T[q][10:]=T['c'][10:]
        return T
    return piezas(n)
def cuesta(T):
    # la capa de arriba (hierba) sigue la diagonal: cada columna es la del suelo bajada hasta la rampa
    c,u=T['c'],T['up'];a=np.zeros((16,16,4),np.uint8);sup=next(y for y in range(16) if u[y,8,3])
    for x in range(16):
        y0=15-x
        for y in range(y0,16):
            k=y-y0+sup;a[y,x]=u[k,x] if k<11 else c[y,x]
        a[y0:,x,3]=255
    e=np.zeros_like(a)                       # esquina de la casilla de debajo
    for x in range(16):
        for y in range(16):
            k=16-x-1+y+sup+1 if False else y+x+1+sup
            if k<11: e[y,x]=u[k,x];e[y,x,3]=255
            elif y<13: e[y,x]=c[y,x]   # tapa la mata del rincón de la casilla de debajo: la hierba de la rampa ya llega hasta aquí
    # techo: el borde de abajo sigue la diagonal (suelo arriba a la izquierda)
    d=T['d'];t=np.zeros_like(a)
    for x in range(16):
        for y in range(16-x):
            k=15-(15-x-y);t[y,x]=d[k,x] if k>11 else c[y,x];t[y,x,3]=255
    v=np.zeros_like(a)
    return a,e,t,v
def tira(T,orig):
    F=[np.asarray(f) for f in orig];n=len(F);b=n-12;o=[]
    dist=lambda i,j:np.abs(F[i].astype(int)-F[j]).sum()
    for i in range(b):
        m=MASC.get(i)
        if m is None: m=MASC[min(range(50),key=lambda j:dist(i,j))]
        o.append(pieza(T,m))
    a,e,t,v=cuesta(T);h=lambda q:q[:,::-1]
    return o+[a,h(a),e,h(e),a,h(a),t,h(t),v,v,t,h(t)]
def dibujar(L,k=2):
    b=len(L)-12;inv={m:t for t,m in MASC.items() if t<47};H,W=len(MAPA),len(MAPA[0]);o=np.zeros((H*16,W*16,4),np.uint8);o[...]=(110,170,240,255)
    g=lambda x,y:(x<0 or x>=W or y>=H) or (y>=0 and MAPA[y][x]=='#')
    def pon(x,y,p): s=o[y*16:y*16+16,x*16:x*16+16];M=p[...,3]>0;s[M]=p[M]
    for y in range(H):
        for x in range(W):
            if MAPA[y][x]!='#': continue
            u,r,d,l=g(x,y-1),g(x+1,y),g(x,y+1),g(x-1,y);m=u|r<<1|d<<2|l<<3|(u and l and g(x-1,y-1))<<4|(u and r and g(x+1,y-1))<<5|(d and l and g(x-1,y+1))<<6|(d and r and g(x+1,y+1))<<7
            if x<6 and not u and d and l and not r and g(x+1,y+1): pon(x,y,L[b+1]);continue
            if m not in inv: m=m
            pon(x,y,L[inv.get(m,43)])
            if x<6 and y>4 and u and not g(x,y-2) and g(x-1,y-1) and not g(x+1,y-1): pon(x,y,L[b+3])
    return Image.fromarray(o).resize((W*16*k,H*16*k),0)
if __name__=='__main__':
    out=sys.argv[1];os.makedirs(out,exist_ok=True);im=[]
    for s,(n,k) in TEMAS.items():
        sp='spr_NSMBU_ground'+s;L=tira(cargar(n,k),fr(sp));Image.fromarray(np.concatenate(L,1)).save(f'{out}/{sp}_Strip{len(L)}.png');im.append(dibujar(L,2));print(sp,len(L),n)
    w,h=im[0].size;o=Image.new('RGB',(2*(w+6),7*(h+6)))
    for i,m in enumerate(im): o.paste(m,(i%2*(w+6),i//2*(h+6)))
    o.save('D:/Temp/fotos/m2.png')
