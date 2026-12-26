# Mario de Newer: modelo + animación -> dibujo pequeño
import zipfile
from modelo import *
from PIL import Image
z=zipfile.ZipFile('C:/Users/localuser/Downloads/Newer_W_1.30.zip')
d,g=cargar(z,'Mario');M={k:Modelo(d,o) for k,o in g['3DModels(NW4R)'].items()}
T={}
def _t():
    r=wii.tex0(d)
    for k,v in (r.items() if hasattr(r,'items') else r): T[k]=np.asarray(v.convert('RGBA') if hasattr(v,'convert') else v)
_t()
da,ga=cargar(z,'P_rcha');A=ga['AnmChr(NW4R)'];_an={}
def anim(n):
    if n not in _an:_an[n]=Anim(da,A[n])
    return _an[n]
REPOSO={}
def pose(tipo,an,t,sin_gorra=False,giro_raiz=None):
    """tipo: SM pequeño, M grande, PLM hélice, PM pingüino. Devuelve mallas (cuerpo + cabeza)"""
    b,h=M[tipo+'B_model'],M[tipo+'H_model'];p=anim(an).en(t) if an else None
    if p and tipo=='SM':     # las animaciones miden como el Mario grande: el pequeño conserva sus propios huesos
        k={x['n']:x for x in b.huesos};q={}
        for n,(S,R,D) in p.items():
            if n=='skl_root':D=[None if v is None else v*ALTO for v in D]
            elif n in k:D=[None]*3
            q[n]=[S,R,D]
        p=q
    W=b.mundo(p);i=[x['n'] for x in b.huesos].index('face_1');o=b.malla(W)
    for m,v,no,uv in h.malla(h.mundo(raiz=W[i])):
        if m[0]=='mat_player_hair' and not sin_gorra:continue
        if m[0]=='mat_player_eye':uv=uv*[2,1]
        o.append((m,v,no,uv))
    return o
def _raiz(t):return [x for x in M[t+'B_model'].huesos if x['n']=='skl_root'][0]['t'][1]
ALTO=_raiz('SM')/_raiz('M')
def marcas():
    """texturas con la prenda de cada punto para sh_skin (código*30): 1 gorra 2 camiseta 3 peto 4 zapatos 5 piel. Se saca
    de la textura normal, que reparte las prendas igual que las demás (así el traje de fuego también sale bien)"""
    q={k:np.zeros_like(v)+np.array([0,0,0,255],v.dtype) for k,v in T.items()}
    for n in('player_head','player_body','player_plhead','player_plface','player_plbody','player_phead','player_pbody'):
        a=T.get(n+'.0',T.get(n)).astype(int);r,g,b=a[...,0],a[...,1],a[...,2];mx=a[...,:3].max(-1);h=a.shape[0];yy,xx=np.mgrid[:h,:a.shape[1]]/h
        rojo=(r>95)&(g<.3*r)&(b<.3*r);azul=(b>90)&(b>1.7*r)&(b>1.5*g);piel=(r>200)&(g>.4*r)&(g<.85*r)&(b>.25*r)&(b<.8*r);m=np.zeros(r.shape,int);m[piel]=5
        if n in('player_head','player_plhead','player_plface'):
            m[rojo]=1
            if n=='player_head':m[(xx>.55)&(yy<.52)&rojo]=1
        elif n=='player_body':m[rojo]=2;m[azul]=3;m[(yy<.2)&(xx<.5)]=4
        elif n=='player_plbody':m[rojo]=2;m[azul]=4
        elif n=='player_phead':m[azul]=3
        else:m[azul]=3;m[rojo]=2
        for k in T:
            if k==n or k.startswith(n+'.'):q[k][...,:3]=(m*30)[...,None]
    return q
def textura(fuego=False):
    if not fuego:return T
    q=dict(T);q['player_head.0']=T['player_head.1'];q['player_body.0']=T['player_body.1'];return q
