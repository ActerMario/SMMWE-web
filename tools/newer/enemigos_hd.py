# Enemigos de Newer al doble (capa HD): enemigos.py con el doble de escala, colocados sobre el dibujo actual del proyecto
# uso (desde la raíz): python tools/newer/enemigos_hd.py <salida> [filtro]
import sys,os,re
sys.path[:0]=['tools/newer','tools']
s=open('tools/newer/enemigos.py',encoding='utf8').read();s=s[:s.index('def tenir')]
def c(a,b):
    global s
    assert s.count(a)==1,a;s=s.replace(a,b)
c("im=Image.fromarray(pixel(v,T,tam,(mx-cx/es,my0+(y1-H/2)/es if False else my0+(y1-H/2)/es),es,gi))","im=Image.fromarray(pixel(v,T,tam*2,(mx-cx/es,my0+(y1-H/2)/es),es*2,gi,ss=4))")
c("o=Image.new('RGBA',(W,H));o.paste(im,((W-tam)//2,(H-tam)//2))","o=Image.new('RGBA',(W*2,H*2));o.paste(im,(W-tam,H-tam))")
c("q=Image.new('RGBA',(W*k,H))","q=L;return n,q,None,None")
open('tools/newer/_en2.py','w',encoding='utf8').write(s+"\nimport mario_hd as mh\n"+'''
def una(n):
    r=hacer(n)
    if isinstance(r[1],str):return n,None,r[1]
    O=mh.actual('spr_NSMBU_'+n);F=[]
    if len(O)!=len(r[1]):return n,None,'cuadros'
    pe=1
    for o,q in zip(O,r[1]):
        A=np.asarray(q);S=np.repeat(np.repeat(o[...,3]>100,2,0),2,1);B=A[...,3]>100;h,w=S.shape;best=(0,0,0)
        if S.any() and B.any():
            for dy in range(-6,7):
                for dx in range(-6,7):
                    Z=np.zeros_like(B);Z[max(dy,0):h+min(dy,0),max(dx,0):w+min(dx,0)]=B[max(-dy,0):h+min(-dy,0),max(-dx,0):w+min(-dx,0)];u=(Z&S).sum()/max((Z|S).sum(),1)
                    if u>best[0]:best=(u,dy,dx)
        u,dy,dx=best;Z=np.zeros_like(A);Z[max(dy,0):h+min(dy,0),max(dx,0):w+min(dx,0)]=A[max(-dy,0):h+min(-dy,0),max(-dx,0):w+min(-dx,0)];pe=min(pe,u if B.any() else 1);F.append(Z)
    return n,F,round(float(pe),2)
''')
if __name__=='__main__':
    import _en2 as e
    from concurrent.futures import ProcessPoolExecutor
    sal=sys.argv[1];N=[n for n in e.D if os.path.isdir('sprites/snw_spr_NSMBU_'+n) and (len(sys.argv)<3 or sys.argv[2] in n)]
    with ProcessPoolExecutor(3) as ex:
        for n,F,u in ex.map(e.una,N):
            print(n,u,flush=True)
            if F and u>=.6:
                d=sal+'/snw_spr_NSMBU_'+n;os.makedirs(d,exist_ok=True)
                for i,q in enumerate(F):e.Image.fromarray(q).save('%s/%d.png'%(d,i))
