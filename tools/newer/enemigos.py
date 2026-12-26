# Enemigos y objetos de Newer: modelo del mod + animación -> tira con las medidas del sprite de NSMBU
# python tools/newer/enemigos.py [parte del nombre]    (deja las tiras en newer_prep/extra y una comparación en fotos/ene.png)
import sys,os,glob,zipfile
from concurrent.futures import ProcessPoolExecutor
sys.path[:0]=['tools/newer','tools']
import wii
from modelo import *
from comp import fr
from PIL import Image,ImageDraw
SAL='D:/Temp/newer_prep/extra/'
_z=None;_c={}
def abrir(arc,f):
    global _z
    if _z is None:_z=zipfile.ZipFile('C:/Users/localuser/Downloads/Newer_W_1.30.zip')
    if (arc,f) not in _c:
        A=wii.u8(wii.lz(_z.read(f'NewerSMBW/SpriteTex/{arc}.arc.LZ')));d=A['g3d/'+f+'.brres']
        d=wii.lz(d) if d[:4]!=b'bres' else d
        g=grupos(d);r=wii.tex0(d);T={k:np.asarray(v.convert('RGBA') if hasattr(v,'convert') else v) for k,v in(r.items() if hasattr(r,'items') else r)}
        _c[arc,f]=d,g,T
    return _c[arc,f]
# nombre: (arc, brres, modelo, animación, giro)
G=62
D={
 'goomba':('kuribo','t00','kuribo','walk',42),'goomba_b':('kuribo','t00','kuribo','walk',42),'goomba_deads':('kuribo','t00','kuribo','walk',42),
 'koopa':('nokonokoA','t00','nokonokoA','walkA',G),'koopa_b':('nokonokoA','t00','nokonokoA','walkA',G),
 'koopa_red':('nokonokoA','t00','nokonokoA','walkA',G,2),'koopa_red_b':('nokonokoA','t00','nokonokoA','walkA',G,2),
 'shell':('nokonokoA','t00','nokonoko_shell',None,0),'shell_red':('nokonokoA','t00','nokonoko_shell',None,0,2),
 'spiny':('togezo','t00','togezo','walk',G),'buzzybeetle':('met','t00','met','walk',G),'buzzybeetle_b':('met','t00','met','walk',G),
 'boo_overworld':('teresa','teresa','teresaA','wait',38),'thwomp':('dossun','t00','dossun',None,0),'thwomp_b':('dossun','t00','big_dossun',None,0),
 'cheepcheep2':('pukupuku','t00','pukupuku','swim',G),'cheepcheep':('pukupuku','t00','pukupuku','swim',G,1),
 'bobomb':('bombhei','t00','bombhei','walk',G),'star':('I_star','I_star','I_star','wait2',0),
}
K=('nokonokoA','t00');S=K+('nokonoko_shell',None,0);A_=K+('nokonokoA','flyA',G)
D.update({'koopa_fly':A_,'koopa_b_fly':A_,'koopa_red_fly':A_+(2,),'koopa_red_b_fly':A_+(2,),'shell_b':S,'shell_red_b':S+(2,),'shell_deads':S,'shell_red_deads':S+(2,),
 'buzzybeetle_wings':D['buzzybeetle'],'buzzybeetle_b_wings':D['buzzybeetle'],'spiny_wings':D['spiny'],'spiny_dead':('togezo','t00','togezo_shell',None,0),'shell_buzzy':('met','t00','met_shell',None,0),'shell_buzzy_b':('met','t00','met_shell',None,0),'shell_buzzy_deads':('met','t00','met_shell',None,0)})
def sueltos(im):   # fuera los trocitos que quedan en el aire (la punta de la ceja de detrás)
    a=np.asarray(im).copy();v=np.zeros(a.shape[:2],bool);C=[]
    for y,x in np.argwhere(a[...,3]>0):
        if v[y,x]:continue
        v[y,x]=1;c=[(y,x)]
        for q in c:
            for u in range(max(q[0]-1,0),min(q[0]+2,len(a))):
                for w in range(max(q[1]-1,0),min(q[1]+2,a.shape[1])):
                    if a[u,w,3] and not v[u,w]:v[u,w]=1;c.append((u,w))
        C.append(c)
    for c in sorted(C,key=len)[:-1]:
        for q in c:a[q]=0
    return Image.fromarray(a)
def cejas(M,P,A,k):   # el goomba pequeño del mod no trae cejas: las del gigante (kuriboBig, hueso "brow"), a su medida y con su cabeza
    d,g,_=abrir('kuriboBig','t00');B=Modelo(d,g['3DModels(NW4R)']['kuriboBig']);W=B.mundo(None);b=[h['n'] for h in B.huesos].index('brow')
    mal=B.malla(W);cu=next(m for m in mal if 'body' in m[0][0]);nd=next(B.partes[o][3] for m,o in B.pares if 'body' in B.mats[m][0]).reshape(-1,3)
    def de(i):return max(B.mix[i],key=lambda q:q[1])[0] if B.mix.get(i) else i
    s=np.array([any(B.nodo[de(int(i))]==b for i in q) for q in nd]);cl=[[tuple(x) for x in q.round(2)] for q in cu[1]]
    while True:   # la pieza entera: todo lo que esté cosido a ella
        en_={x for q,k_ in zip(cl,s) if k_ for x in q};s2=np.array([any(x in en_ for x in q) for q in cl])
        if (s2==s).all():break
        s=s2
    print('cejas:',s.sum(),'triángulos');v=cu[1][s];no=cu[2][s];uv=cu[3][s];W0=M.mundo(None);c=[h['n'] for h in M.huesos].index('head')
    oj=lambda q:next(m[1] for m in q if 'eye' in m[0][0]).reshape(-1,3)
    e0,e1=oj(mal),oj(M.malla(W0));l0,h0,l1,h1=e0.min(0),e0.max(0),e1.min(0),e1.max(0);f=(h1-l1)/(h0-l0);f[:]=(f[0]+f[1])/2
    v=(v-(l0+h0)/2)*f+(l1+h1)/2;v[...,2]+=h1[2]-((h0[2]-(l0[2]+h0[2])/2)*f[2]+(l1[2]+h1[2])/2)
    for i,q in enumerate(P):
        R=M.mundo(A.en(i*A.n/k) if A else None)[c]@np.linalg.inv(W0[c]);q.append((('cejas',[('kuriboBig_body',cu[0][1][0][1])],0),v@R[:3,:3].T+R[:3,3],no@R[:3,:3].T,uv))
def hacer(n):
    try:
        e=D[n];arc,f,mo,an,gi=e[:5];var=e[5] if len(e)>5 else 0
        d,g,T=abrir(arc,f);T=dict(T);M=Modelo(d,g['3DModels(NW4R)'][mo])
        F=fr('spr_NSMBU_'+n);k=len(F);W,H=F[0].size;b=[q.getbbox() for q in F if q.getbbox()]
        x0,y0,x1,y1=np.median([q[0] for q in b]),np.median([q[1] for q in b]),np.median([q[2] for q in b]),np.median([q[3] for q in b])
        A=Anim(d,g['AnmChr(NW4R)'][an]) if an else None
        P=[M.malla(M.mundo(A.en(i*A.n/k) if A else None)) for i in range(k)]
        # texturas con número: la del material no existe tal cual
        for m in P[0]:
            for ly in m[0][1]:
                t=ly[0]
                if t not in T:
                    c=sorted(q for q in T if q.split('.')[0]==t.split('.')[0]);T[t]=T[c[min(max(var-1,0) if isinstance(var,int) else 0,len(c)-1)]] if c else None
                elif isinstance(var,int) and var and '.' in t:
                    q=t.split('.')[0]+'.'+str(var);T[t]=T.get(q,T[t])
        if 'goomba' in n:cejas(M,P,A,k);T['kuriboBig_body']=abrir('kuriboBig','t00')[2]['kuriboBig_body']
        g_=math.radians(gi);X=[];Y=[]
        for v in P:
            q=np.concatenate([m[1].reshape(-1,3) for m in v if m[0][0]!='cejas']);X.append(q[:,0]*math.cos(g_)+q[:,2]*math.sin(g_));Y.append(q[:,1])
        my0,my1=np.median([y.min() for y in Y]),np.median([y.max() for y in Y]);mx=np.median([(x.min()+x.max())/2 for x in X])
        if n=='star':y0+=3;y1-=3
        es=(y1-y0)/(my1-my0);tam=max(W,H)+ (max(W,H)%2)
        cx=(x0+x1)/2-W/2;L=[]
        an_=np.median([x.max()-x.min() for x in X])*es;cx=min(max(cx,an_/2-W/2),W/2-an_/2) if an_<W else 0   # que no se corte por los lados
        for i,v in enumerate(P):
            gi=e[4]+(360*i/k if 'shell' in e[2] else 0)
            if 'boo' in n:my0,my1=Y[i].min(),Y[i].max()
            im=Image.fromarray(pixel(v,T,tam,(mx-cx/es,my0+(y1-H/2)/es if False else my0+(y1-H/2)/es),es,gi))
            o=Image.new('RGBA',(W,H));o.paste(im,((W-tam)//2,(H-tam)//2));L.append(sueltos(o) if 'goomba' in n else o)
        q=Image.new('RGBA',(W*k,H))
        for i,o in enumerate(L):q.paste(o,(i*W,0))
        q.save(f'D:/Temp/newer_prep/ene/spr_NSMBU_{n}_Strip{k}.png');return n,None,[m[0] for m in P[0]],list(T)
    except Exception as ex:
        import traceback;return n,traceback.format_exc()[-500:],None,None
def tenir():   # Thwomps de colores: el gris de Newer con el tono de los nuestros
    import colorsys
    for de,vs in(('thwomp',('thwomp_rojo','thwomp_hielo','thwomp_morado')),):
        a=np.asarray(Image.open(f'D:/Temp/newer_prep/ene/spr_NSMBU_{de}_Strip3.png')).astype(float)
        for v in vs:
            r=np.concatenate([np.asarray(q)[np.asarray(q)[...,3]>250][:,:3] for q in fr('spr_NSMBU_'+v)]).astype(float);t=r[(r.max(1)-r.min(1))>40];t=(t if len(t)>50 else r).mean(0);t/=t@[.3,.59,.11]
            o=a.copy();g=(a[...,:3]@[.3,.59,.11])[...,None];gris=(a[...,:3].max(-1)-a[...,:3].min(-1)<45)[...,None];o[...,:3]=np.where(gris,np.clip(g*t*.78,0,255),a[...,:3])
            Image.fromarray(o.astype(np.uint8)).save(f'D:/Temp/newer_prep/ene/spr_NSMBU_{v}_Strip3.png')
if __name__=='__main__':
    os.makedirs('D:/Temp/newer_prep/ene',exist_ok=True)
    N=[n for n in D if len(sys.argv)<2 or any(a in n for a in sys.argv[1:])]
    with ProcessPoolExecutor(3) as ex:R=list(ex.map(hacer,N))
    o=Image.new('RGB',(1400,sum(max(fr('spr_NSMBU_'+n)[0].height*2,20)+16 for n in N)),(110,130,170));dr=ImageDraw.Draw(o);y=0
    for n,err,mat,t in R:
        F=fr('spr_NSMBU_'+n);w,h=F[0].size;dr.text((0,y),n)
        if err:print(n,err);y+=max(h*2,20)+16;continue
        print(n,mat);s=Image.open(f'D:/Temp/newer_prep/ene/spr_NSMBU_{n}_Strip{len(F)}.png')
        K=min(len(F),max(1,660//(w*2)))
        for i in range(K):
            j=i*len(F)//K
            for a,q in((0,F[j]),(700,s.crop((j*w,0,j*w+w,h)))):
                q=q.resize((w*2,h*2),0);o.paste(q,(a+i*w*2,y+12),q)
        y+=max(h*2,20)+16
    o.save('D:/Temp/fotos/ene.png')
