import sys,os,subprocess;sys.path.insert(0,'D:/Temp/hd/cin')
import m;from m import *
m.X0.update({0:290,1:511,3:397})
O='D:/Temp/hd/cin/out/';HDD='D:/Temp/hd/ci/'
U=np.array(Image.open('D:/Temp/hd/cin/tsr2/h.png').convert('RGBA'))
YU={'':(50,119,188,321,454),'_off':(592,661,730,863,996),'_on':(1134,1203,1272,1405,1538)}
def baja(a,k):
    a=a.astype(float);a[...,:3]*=a[...,3:]/255;h,w=a.shape[:2];a=a.reshape(h//k,k,w//k,k,4).mean((1,3));al=a[...,3:].copy();a[...,:3]=np.where(al>0,a[...,:3]*255/np.maximum(al,.01),0);al[al<24]=0;a[...,3:]=al;return a.round().clip(0,255).astype(np.uint8)
def u(y,c,p,h):x=5+197*c+64*p;return U[y:y+64*h,x:x+64]
def inc_u(v):
    ya,yf,yi,y1,y2=YU[v];R=[]
    for d,(yy,c0) in enumerate(((y2,4),(y1,0))):    # 0 "\", 1 "/"
        R+=[u(yy,f,p,2) for p in range(3) for f in range(8)]
        R+=[u(yi,c0+(2,3,0,1)[k],p,2) for k in range(4) for p in range(3)]   # izq lenta, izq rápida, der lenta, der rápida
    return R
def inc_h(h,row,nr):
    R=[]
    for d in range(2):
        y=1+17*nr+33*(row+nr*d)
        def c(x):xx=m.X0[h]+17*x;return key(H[h][y:y+32,xx:xx+16])
        R+=[c(12+3*f+p) for p in range(3) for f in range(8)]+[c(3*k+p) for k in range(4) for p in range(3)]
    return R
def guarda(n,L,HD=None,repos=('SMM-WE-HD','SMM-WE-OpenWE')):
    os.makedirs(O+n,exist_ok=True);fs=[]
    for i,a in enumerate(L):Image.fromarray(a).save(O+n+'/%02d.png'%i);fs.append(O+n+'/%02d.png'%i)
    for r in repos:
        q=subprocess.run([sys.executable,'D:/Neizan/SMM_WE 3.5.1 Portable/%s/tools/crear_sprite.py'%r,n,'0','0']+fs,capture_output=True,text=True)
        if q.returncode:print(n,q.stderr[-300:])
    if HD:
        os.makedirs(HDD+n,exist_ok=True)
        for i,a in enumerate(HD):Image.fromarray(a).save(HDD+n+'/%d.png'%i)
if __name__=='__main__':
    N=0
    for h,p,q in((0,'SMB_',(('',0),('_night',1),('_dark',2),('_off',3),('_on',4))),(1,'SMB3_',(('',0),('_night',1),('_dark',2),('_off',3),('_on',4))),(3,'',(('',0),('_off',1),('_on',2)))):
        for v,r in q:guarda('spr_%scinta_inc%s'%(p,v),inc_h(h,r,len(q)));N+=1
    F=[np.concatenate(z,1) for z in zip(*(spr('spr_NSMBU_cinta_'+t)[0] for t in('left','middle','right')))]
    G=[baja(np.concatenate([u(119,f,p,1) for p in range(3)],1),4)[:15] for f in range(8)]
    pm=lambda a:a[...,:3].astype(float)*(a[...,3:]/255)
    for i,a in enumerate(F):print(i,[round(float(np.abs(pm(a)-pm(b)).mean()),1) for b in G])
    for v in YU:
        R=inc_u(v);guarda('spr_NSMBU_cinta_inc'+v,[baja(a,4) for a in R],[baja(a,2) for a in R]);N+=1
        ya,yf=YU[v][:2]
        for p,t in enumerate(('left','middle','right')):
            L=[u(yf,f,p,1) for f in range(8)]
            if v:guarda('spr_NSMBU_cinta%s_%s'%(v,t),[baja(a,4) for a in L],[baja(a,2) for a in L]);N+=1
            else:   # la amarilla ya existe (16x15): solo HD
                F,_=spr('spr_NSMBU_cinta_'+t);print(t,[round(float(np.abs(f.astype(int)-baja(L[i],4)[:15]).mean()),1) for i,f in enumerate(F)])
                d=HDD+'spr_NSMBU_cinta_'+t;os.makedirs(d,exist_ok=True);[Image.fromarray(baja(a,2)[:30]).save(d+'/%d.png'%i) for i,a in enumerate(L)]
    ya=YU['_on'][0]
    for n,l,r in(('spr_NSMBU_cinta_on_res',2,0),('spr_NSMBU_cinta_on_fast_res',3,1)):
        L=[u(ya,l,0,1),u(ya,l,1,1),u(ya,r,1,1),u(ya,r,2,1)];guarda(n,[baja(a,4) for a in L],[baja(a,2) for a in L]);N+=1
    ya=50
    for n,l,r in(('spr_NSMBU_cinta_res',2,0),('spr_NSMBU_cinta_fast_res',3,1)):
        F,_=spr(n);L=[u(ya,c,p,1) for c in(r,l) for p in range(3)];print(n,[round(float(np.abs(f.astype(int)-baja(L[i],4)[:15]).mean()),1) for i,f in enumerate(F)])
        d=HDD+n;os.makedirs(d,exist_ok=True);[Image.fromarray(baja(a,2)[:30]).save(d+'/%d.png'%i) for i,a in enumerate(L)]
    # máscaras en escalera, una por largo e inclinación (origen: arriba a la izquierda de la punta izquierda)
    for inc in(0,1):
        for n in range(3,11):
            H=16*(n-1);a=np.zeros((H,16*n,4),np.uint8)
            for c in range(n):
                t=0 if c==0 else (n-3 if c==n-1 else c-1)
                k=1 if c in(0,n-1) else 2
                if c==n-1:t=n-2
                a[16*t:16*(t+k),16*c:16*c+16]=255
            if inc:a=a[::-1]
            os.makedirs(O+'m',exist_ok=True);f=O+'m/%d_%d.png'%(inc,n);Image.fromarray(a).save(f);nm='spr_cinta_masc%d_%d'%(inc,n)
            for r in('SMM-WE-HD','SMM-WE-OpenWE'):
                b='D:/Neizan/SMM_WE 3.5.1 Portable/%s/'%r
                q=subprocess.run([sys.executable,b+'tools/crear_sprite.py',nm,'0',str(16*(n-2) if inc else 0),f],capture_output=True,text=True)
                if q.returncode:print(nm,q.stderr[-300:])
                y=b+'sprites/%s/%s.yy'%(nm,nm);s=open(y,encoding='utf8').read();s=re.sub(r'"collisionKind":\d',"\"collisionKind\":0",s);open(y,'w',encoding='utf8',newline='').write(s)
    print(N,'sprites')
    o=Image.new('RGBA',(1500,900),(147,187,236,255));x=0
    for i,n in enumerate(('spr_SMB_cinta_inc','spr_SMB3_cinta_inc_on','spr_cinta_inc_off','spr_NSMBU_cinta_inc_on')):
        for d in(0,1):
            for f in(0,5):
                for p in range(3):
                    a=Image.open(O+n+'/%02d.png'%(d*36+p*8+f)).resize((64,128),0);yy=(0 if d==0 else 0);o.paste(a,(x+p*64+(200 if f else 0),i*220+yy),a)
            for k in range(4):
                for p in range(3):
                    a=Image.open(O+n+'/%02d.png'%(d*36+24+k*3+p)).resize((32,64),0);o.paste(a,(x+410+(k%2)*110+p*32,i*220+(k//2)*70),a)
            x+=700
        x=0
    o.save('D:/Temp/hd/v7/cg.png')
